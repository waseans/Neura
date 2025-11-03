import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../domain/repositories/note_repository.dart';
import '../cubits/share_cubit.dart';

/// A self-contained button that handles the entire UI and logic for sharing a note.
class ShareButton extends StatelessWidget {
  final int noteId;

  const ShareButton({super.key, required this.noteId});

  /// ✨ NEW: Shows a dialog to get usernames from the user.
  Future<void> _showShareDialog(BuildContext context, ShareCubit cubit) async {
    final controller = TextEditingController();
    return showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Share Note'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter usernames, separated by commas',
              label: Text('Usernames'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Split the input text by commas, trim whitespace, and filter out empty strings.
                final usernames = controller.text
                    .split(',')
                    .map((u) => u.trim())
                    .where((u) => u.isNotEmpty)
                    .toList();
                
                // Call the cubit's method to perform the share action.
                cubit.shareNote(noteId: noteId, usernames: usernames);
                Navigator.pop(dialogContext);
              },
              child: const Text('Share'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // We provide a local instance of ShareCubit, reading the global repository.
    return BlocProvider(
      create: (context) => ShareCubit(
        noteRepository: context.read<NoteRepository>(),
      ),
      child: BlocConsumer<ShareCubit, ShareState>(
        listener: (context, state) {
          if (state is ShareSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                    content: Text('Note shared successfully!'),
                    backgroundColor: Colors.green),
              );
          }
          if (state is ShareFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                    content: Text('Failed to share: ${state.error}'),
                    backgroundColor: Colors.red),
              );
          }
        },
        builder: (context, state) {
          // Show a loading spinner while the API call is in progress.
          if (state is ShareInProgress) {
            return const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2));
          }
          // Otherwise, show the normal icon button.
          return IconButton(
            icon: const Icon(Iconsax.share),
            color: Colors.blueGrey,
            tooltip: 'Share Note',
            onPressed: () => _showShareDialog(context, context.read<ShareCubit>()),
          );
        },
      ),
    );
  }
}