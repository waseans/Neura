import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/audio_player_widget.dart';
import '../../../core/widgets/delete_button.dart';
import '../../../core/widgets/publish_button.dart';
import '../../../core/widgets/share_button.dart';
import '../../../data/models/note_model.dart';
import '../bloc/note_detail_bloc.dart';

class NoteDetailView extends StatelessWidget {
  const NoteDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<NoteDetailBloc, NoteDetailState>(
        builder: (context, state) {
          if (state is NoteDetailLoadInProgress || state is NoteDetailInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NoteDetailLoadFailure) {
            return Center(child: Text('Error: ${state.error}'));
          }
          if (state is NoteDetailLoadSuccess) {
            return _NoteDetailContent(note: state.note);
          }
          return const Center(child: Text('Something went wrong.'));
        },
      ),
    );
  }
}

class _NoteDetailContent extends StatelessWidget {
  const _NoteDetailContent({required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Text(note.title, overflow: TextOverflow.ellipsis),
          actions: [
            PublishButton(noteId: note.id),
            ShareButton(noteId: note.id),
            IconButton(icon: const Icon(Iconsax.edit), onPressed: () {}),
            // ✨ NEW: The DeleteButton is now included.
            DeleteButton(
              noteId: note.id,
              onSuccess: () {
                // When deletion is successful, go back to the previous screen.
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16.0),
          sliver: SliverList(
            delegate: SliverChildListDelegate.fixed([
              _HeaderSection(title: note.title, date: note.dateCreated),
              const _Divider(),
              if (note.keywords?.isNotEmpty ?? false) ...[
                _SectionWrapper(
                  title: 'Keywords',
                  icon: Iconsax.tag,
                  child: _KeywordsSection(keywords: note.keywords!),
                ),
                const _Divider(),
              ],
              if (note.smartSummary?.isNotEmpty ?? false) ...[
                _SectionWrapper(
                  title: 'Smart Summary',
                  icon: Iconsax.document_text,
                  child: Text(
                    note.smartSummary!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const _Divider(),
              ],
              _SectionWrapper(
                title: 'Content',
                icon: note.noteFormat == 'audio'
                    ? Iconsax.audio_square
                    : Iconsax.text,
                child: _ContentSection(note: note),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

// --- Helper Widgets --- //

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.title, required this.date});
  final String title;
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Created on ${DateFormat.yMMMMd().add_jm().format(date)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _KeywordsSection extends StatelessWidget {
  const _KeywordsSection({required this.keywords});
  final List<String> keywords;
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: keywords.map((keyword) => Chip(label: Text(keyword))).toList(),
    );
  }
}

class _ContentSection extends StatelessWidget {
  const _ContentSection({required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    if (note.noteFormat == 'audio') {
      final source = note.rawTranscription as String?;
      if (source != null) {
        return AudioPlayerWidget(source: source);
      }
    }
    // Handle the case where the transcription is a String or other types
    if (note.rawTranscription != null) {
      return SelectableText(
        // ✨ FIX: Added a fallback '?? ''' to handle the case where transcription is null.
        note.rawTranscription.toString(),
        style: Theme.of(context).textTheme.bodyLarge,
      );
    }
    return const Text('Content not available in a displayable format.');
  }
}

class _SectionWrapper extends StatelessWidget {
  const _SectionWrapper({
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Divider(height: 32);
}
