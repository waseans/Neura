import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../domain/repositories/note_repository.dart';
import '../cubits/delete_cubit.dart';

/// A self-contained button that handles the entire UI and logic for deleting a note.
class DeleteButton extends StatelessWidget {
  final int noteId;

  /// A callback that runs after the deletion is successful.
  /// Used to trigger navigation or a list refresh.
  final VoidCallback onSuccess;

  const DeleteButton({
    super.key,
    required this.noteId,
    required this.onSuccess,
  });

  /// Shows a confirmation dialog before deleting.
  Future<void> _showDeleteConfirmation(
    BuildContext context,
    DeleteCubit cubit,
  ) async {
    return showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Note?'),
        content: const Text(
          'Are you sure you want to permanently delete this note?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              cubit.deleteNote(noteId);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DeleteCubit(noteRepository: context.read<NoteRepository>()),
      child: BlocConsumer<DeleteCubit, DeleteState>(
        listener: (context, state) {
          if (state is DeleteSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Note deleted successfully!')),
              );
            // Run the success callback provided by the parent widget.
            onSuccess();
          }
          if (state is DeleteFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text('Failed to delete: ${state.error}')),
              );
          }
        },
        builder: (context, state) {
          if (state is DeleteInProgress) {
            return const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          return IconButton(
            icon: const Icon(Iconsax.trash),
            color: Colors.red.shade400,
            tooltip: 'Delete Note',
            onPressed: () =>
                _showDeleteConfirmation(context, context.read<DeleteCubit>()),
          );
        },
      ),
    );
  }
}
