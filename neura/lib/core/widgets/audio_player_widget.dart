import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:io'; // Needed for File

/// A self-contained audio player widget.
class AudioPlayerWidget extends StatefulWidget {
  /// The local file path or remote URL of the audio file.
  final String source;

  const AudioPlayerWidget({super.key, required this.source});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  // The audio player instance from the just_audio package.
  late final AudioPlayer _player;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  /// Initializes the player with the audio source.
  Future<void> _initPlayer() async {
    try {
      // Check if the source is a local file path or a network URL.
      if (widget.source.startsWith('http')) {
        await _player.setUrl(widget.source);
      } else {
        await _player.setAudioSource(AudioSource.file(widget.source));
      }
    } catch (e) {
      print("Error loading audio source: $e");
      // Handle error, maybe show a message
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    // It's crucial to dispose of the player to free up resources.
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // A StreamBuilder to reactively update the play/pause button icon.
          StreamBuilder<PlayerState>(
            stream: _player.playerStateStream,
            builder: (context, snapshot) {
              final playerState = snapshot.data;
              final processingState = playerState?.processingState;
              final playing = playerState?.playing;
              if (processingState == ProcessingState.loading ||
                  processingState == ProcessingState.buffering) {
                return const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(),
                );
              } else if (playing != true) {
                return IconButton(
                  icon: const Icon(Iconsax.play),
                  iconSize: 32,
                  onPressed: _player.play,
                );
              } else if (processingState != ProcessingState.completed) {
                return IconButton(
                  icon: const Icon(Iconsax.pause),
                  iconSize: 32,
                  onPressed: _player.pause,
                );
              } else {
                // When finished, show a replay button
                return IconButton(
                  icon: const Icon(Iconsax.repeat),
                  iconSize: 32,
                  onPressed: () => _player.seek(Duration.zero),
                );
              }
            },
          ),
          // A StreamBuilder to reactively update the progress slider.
          Expanded(
            child: StreamBuilder<Duration?>(
              stream: _player.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final duration = _player.duration ?? Duration.zero;
                return Slider(
                  value: position.inMilliseconds.toDouble().clamp(
                    0.0,
                    duration.inMilliseconds.toDouble(),
                  ),
                  max: duration.inMilliseconds.toDouble(),
                  onChanged: (value) {
                    _player.seek(Duration(milliseconds: value.toInt()));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
