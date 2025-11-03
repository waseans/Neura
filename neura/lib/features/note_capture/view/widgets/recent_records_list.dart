import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../data/models/recording_model.dart';
import '../../bloc/capture_bloc.dart';
import 'record_list_item.dart';

class RecentRecordsList extends StatelessWidget {
  const RecentRecordsList({super.key, required this.recordings});
  final List<RecordingModel> recordings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _MicrophoneButton(
              onTap: () =>
                  context.read<CaptureBloc>().add(CaptureRecordingStarted()),
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Recent Records',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Expanded(
          child: recordings.isEmpty
              ? const Center(child: Text('No recent recordings found.'))
              : ListView.builder(
                  itemCount: recordings.length,
                  itemBuilder: (context, index) {
                    final recording = recordings[index];
                    return RecordListItem(recording: recording);
                  },
                ),
        ),
      ],
    );
  }
}

class _MicrophoneButton extends StatelessWidget {
  const _MicrophoneButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        splashColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Icon(
            Iconsax.microphone_2,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
