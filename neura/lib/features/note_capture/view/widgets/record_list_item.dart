import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../data/models/note_model.dart';
import '../../../../data/models/recording_model.dart';
import '../../../note_detail/view/note_detail_page.dart';
import '../../bloc/capture_bloc.dart';

/// A widget for a single row in the recent records list.
class RecordListItem extends StatelessWidget {
  const RecordListItem({super.key, required this.recording});
  final RecordingModel recording;

  @override
  Widget build(BuildContext context) {
    final bool isTextNote = recording.filePath.startsWith('text://');

    return ListTile(
      leading: Icon(
        // Show a different icon for text notes vs. audio notes.
        isTextNote ? Iconsax.document_text_1 : Iconsax.microphone_2,
      ),
      title: Text(
        recording.userTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        'Recorded on ${DateFormat.yMd().format(recording.createdAt)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusChip(status: recording.status),

          // --- Conditionally show an upload button or loading spinner --- //
          if (recording.status == RecordingStatus.pending)
            IconButton(
              icon: const Icon(Iconsax.export_1),
              color: Theme.of(context).colorScheme.primary,
              tooltip: 'Upload for Processing',
              onPressed: () {
                context.read<CaptureBloc>().add(
                  CaptureUploadRecordingRequested(recording: recording),
                );
              },
            )
          else if (recording.status == RecordingStatus.processing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

          IconButton(
            icon: Icon(Iconsax.trash, color: Colors.red.shade300),
            onPressed: () => _showDeleteConfirmation(context, recording.id),
          ),
        ],
      ),
      // --- This "smart" onTap navigates based on the record's status --- //
      onTap: () {
        if (recording.status == RecordingStatus.processed &&
            recording.remoteId != null) {
          // If the note is processed and has a remote ID, navigate to the
          // detail page and let it fetch the full, rich data from the backend.
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteDetailPage(noteId: recording.remoteId!),
            ),
          );
        } else {
          // Otherwise (for pending, failed, or processing), show the local preview version.
          final noteForDetailPage = NoteModel(
            id: recording.id.hashCode,
            user: 'local_user',
            title: recording.userTitle,
            dateCreated: recording.createdAt,
            lastUpdated: recording.createdAt,
            rawTranscription: isTextNote
                ? recording.filePath.replaceFirst('text://', '')
                : recording.filePath, // Pass the real file path for the player
            status: recording.status.name,
            tags: [isTextNote ? 'text' : 'audio', 'local'],
            isPublic: false,
            sharedWith: [],
            isDownloadable: false,
            noteFormat: isTextNote ? 'text' : 'audio',
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteDetailPage(note: noteForDetailPage),
            ),
          );
        }
      },
    );
  }

  /// Shows a confirmation dialog before deleting a recording.
  void _showDeleteConfirmation(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Recording?'),
        content: const Text(
          'Are you sure you want to delete this recording? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<CaptureBloc>().add(
                CaptureRecordingDeleted(recordingId: id),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// A small chip to visually represent the status of a recording.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final RecordingStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(status.name),
      labelStyle: TextStyle(fontSize: 12, color: theme.colorScheme.onPrimary),
      backgroundColor: _getColorForStatus(status, theme),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      side: BorderSide.none,
    );
  }

  Color _getColorForStatus(RecordingStatus status, ThemeData theme) {
    switch (status) {
      case RecordingStatus.processed:
        return Colors.green.shade400;
      case RecordingStatus.pending:
        return Colors.orange.shade400;
      case RecordingStatus.processing:
        return Colors.blue.shade400;
      case RecordingStatus.failed:
        return Colors.red.shade400;
    }
  }
}
