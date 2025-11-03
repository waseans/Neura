import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../bloc/capture_bloc.dart';

class ActiveRecordingView extends StatelessWidget {
  const ActiveRecordingView({super.key, this.recorderController});
  final RecorderController? recorderController;

  @override
  Widget build(BuildContext context) {
    if (recorderController == null) {
      return const Center(child: Text('Recording not supported.'));
    }
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AudioWaveforms(
            size: Size(MediaQuery.of(context).size.width, 200.0),
            recorderController: recorderController!,
            waveStyle: WaveStyle(
              waveColor: Theme.of(context).colorScheme.primary,
              showDurationLabel: true,
              durationLinesColor: Theme.of(context).colorScheme.secondary,
              durationStyle: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () =>
                context.read<CaptureBloc>().add(CaptureRecordingStopped()),
            icon: const Icon(Iconsax.stop, color: Colors.white),
            label: Text('Stop', style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}
