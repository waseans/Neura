// TODO Implement this library.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:iconsax/iconsax.dart';

import '../cubits/publish_cubit.dart';

/// A self-contained button that handles the logic for publishing a note.
/// It has its own [PublishCubit] and shows loading/success/error feedback.
import '../../domain/repositories/note_repository.dart';

class PublishButton extends StatelessWidget {
  final int noteId;
  const PublishButton({super.key, required this.noteId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PublishCubit(
        // ✨ SIMPLIFIED: Just read the already-provided repository.
        noteRepository: context.read<NoteRepository>(),
      ),
      child: BlocConsumer<PublishCubit, PublishState>(
        listener: (context, state) {
          if (state is PublishSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Note published successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
          }
          if (state is PublishFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Failed to publish: ${state.error}'),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        builder: (context, state) {
          // If the cubit is in the 'in progress' state, show a loading spinner.
          if (state is PublishInProgress) {
            return const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          }
          // Otherwise, show the normal icon button.
          return IconButton(
            icon: const Icon(Iconsax.global_edit),
            color: Colors.blueGrey,
            tooltip: 'Publish Note',
            onPressed: () {
              // Dispatch the event to the cubit to start the publishing process.
              context.read<PublishCubit>().publishNote(noteId: noteId);
            },
          );
        },
      ),
    );
  }
}
