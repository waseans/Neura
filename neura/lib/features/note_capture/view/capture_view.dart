import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:permission_handler/permission_handler.dart';

import '../bloc/capture_bloc.dart';
import '../../text_note/view/text_note_page.dart';
import 'widgets/active_recording_view.dart';
import 'widgets/recent_records_list.dart';

class CaptureView extends StatelessWidget {
  const CaptureView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CaptureBloc, CaptureState>(
      listener: (context, state) {
        if (state.status == CaptureStatus.recordingStopped) {
          if (state.finishedRecordingPath != null) {
            _showSaveDialog(context, state.finishedRecordingPath!);
          }
        }
        if (state.status == CaptureStatus.uploading) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Uploading file...')));
        }
        if (state.status == CaptureStatus.failure && state.error != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('An error occurred: ${state.error}')),
            );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'New Note',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<CaptureBloc, CaptureState>(
                builder: (context, state) {
                  if (state.status == CaptureStatus.loading ||
                      state.status == CaptureStatus.initial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.status == CaptureStatus.recordingInProgress) {
                    return ActiveRecordingView(
                      recorderController: context
                          .read<CaptureBloc>()
                          .recorderController,
                    );
                  }
                  return RecentRecordsList(recordings: state.recentRecordings);
                },
              ),
            ),
            const _ActionButtonsBar(),
          ],
        ),
      ),
    );
  }

  Future<void> _showSaveDialog(BuildContext context, String filePath) {
    final titleController = TextEditingController();
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Save Recording'),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter note title...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text;
                if (title.isNotEmpty) {
                  context.read<CaptureBloc>().add(
                    CaptureRecordingSaved(userTitle: title, filePath: filePath),
                  );
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

class _ActionButtonsBar extends StatelessWidget {
  const _ActionButtonsBar();

  Future<void> _handleCapture(BuildContext context) async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      context.read<CaptureBloc>().add(CaptureRecordingStarted());
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required.')),
      );
    }
  }

  Future<void> _handleUpload(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      if (context.mounted) {
        final title = await _showGetTitleDialog(context);
        if (title != null && title.isNotEmpty) {
          context.read<CaptureBloc>().add(
            CaptureFileUploaded(file: file, userTitle: title),
          );
        }
      }
    }
  }

  Future<String?> _showGetTitleDialog(BuildContext context) {
    final titleController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Name Your Note'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter title for the upload...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, titleController.text),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionButton(
            icon: Iconsax.microphone_2,
            label: 'Capture',
            onTap: () => _handleCapture(context),
          ),
          _ActionButton(
            icon: Iconsax.document_upload,
            label: 'Upload',
            onTap: () => _handleUpload(context),
          ),
          _ActionButton(
            icon: Iconsax.edit,
            label: 'Type',
            onTap: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  // We provide the CaptureBloc to the next screen so it can be refreshed.
                  builder: (_) => BlocProvider.value(
                    value: context.read<CaptureBloc>(),
                    child: const TextNotePage(),
                  ),
                ),
              );
              // After returning, if a note was saved, refresh the list.
              if (result == true && context.mounted) {
                context.read<CaptureBloc>().add(
                  CaptureRecentRecordingsFetched(),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 8),
            Text(label),
          ],
        ),
      ),
    );
  }
}
