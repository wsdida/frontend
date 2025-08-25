// frontend/lib/widgets/audio_player_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../models/episode.dart';
import '../utils/time_utils.dart';

class AudioPlayerWidget extends StatelessWidget {
  final Episode? episode;

  const AudioPlayerWidget({super.key, this.episode});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, playerProvider, child) {
        final state = playerProvider.state;
        final currentEpisode = playerProvider.currentEpisode ?? episode;

        if (currentEpisode == null) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                // 播放信息
                Row(
                  children: [
                    // 专辑封面
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.white.withOpacity(0.2),
                      ),
                      child: currentEpisode.imageUrl != null
                          ? Image.network(
                        currentEpisode.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.music_note, size: 20, color: Colors.white);
                        },
                      )
                          : const Icon(Icons.music_note, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 12),

                    // 标题信息
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentEpisode.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (currentEpisode.description != null)
                            Text(
                              currentEpisode.description!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),

                    // 控制按钮
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            state.isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                          ),
                          onPressed: state.isPlaying
                              ? playerProvider.pause
                              : () => playerProvider.play(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.stop, color: Colors.white),
                          onPressed: playerProvider.stop,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // 进度条
                Row(
                  children: [
                    Text(
                      TimeUtils.formatDuration(state.progress),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                        ),
                        child: Slider(
                          value: playerProvider.progressPercent.clamp(0.0, 1.0).toDouble(),
                          onChanged: (value) {
                            if (state.duration != null) {
                              final newPosition = Duration(
                                seconds: (value * state.duration!).round(),
                              );
                              playerProvider.seekTo(newPosition);
                            }
                          },
                          activeColor: Colors.white,
                          inactiveColor: Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      state.duration != null
                          ? TimeUtils.formatDuration(state.duration!)
                          : '--:--',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}