import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/widgets/publish_button.dart';
import '../../../core/widgets/share_button.dart';
import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../bloc/text_note_bloc.dart';

class TextNotePage extends StatelessWidget {
  const TextNotePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TextNoteBloc(
        noteRepository: context.read<NoteRepository>(),
        captureRepository: context.read<CaptureRepository>(),
      ),
      child: const TextNoteView(),
    );
  }
}

class TextNoteView extends StatelessWidget {
  const TextNoteView({super.key});

  Future<void> _pickFiles(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.media,
      );
      if (result != null && result.files.isNotEmpty && context.mounted) {
        context.read<TextNoteBloc>().add(TextNoteFilesAttached(result.files));
      }
    } catch (e) {
      print('Error picking files: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TextNoteBloc, TextNoteState>(
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Note Saved!')));
          // After saving, pop with a 'true' result to notify the previous screen.
          Navigator.of(context).pop(true);
        }
        if (state.status == FormStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New Text Note'),
          actions: [
            IconButton(
              icon: const Icon(Iconsax.attach_square),
              onPressed: () => _pickFiles(context),
            ),
            BlocBuilder<TextNoteBloc, TextNoteState>(
              builder: (context, state) {
                return Row(
                  children: [
                    if (state.status == FormStatus.inProgress)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      )
                    else
                      IconButton(
                        icon: const Icon(Iconsax.save_2),
                        tooltip: 'Save Note',
                        onPressed: () =>
                            context.read<TextNoteBloc>().add(TextNoteSaved()),
                      ),

                    if (state.savedNote != null) ...[
                      ShareButton(noteId: state.savedNote!.id),
                      PublishButton(noteId: state.savedNote!.id),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            onChanged: (content) {
              context.read<TextNoteBloc>().add(TextNoteContentChanged(content));
            },
            decoration: const InputDecoration(
              hintText: 'Start typing...',
              border: InputBorder.none,
            ),
            maxLines: null,
            expands: true,
          ),
        ),
      ),
    );
  }
}
