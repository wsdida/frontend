// frontend/lib/widgets/mini_player.dart
// 更新 MiniPlayer 组件

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/player_provider.dart';
import '../providers/show_mini_player_provider.dart'; // 添加导入

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlayerProvider, ShowMiniPlayerProvider>(
      builder: (context, playerProvider, showMiniPlayerProvider, child) {
        // 只有在有播放内容且显示播放器时才显示
        if (!showMiniPlayerProvider.show ||
            !playerProvider.hasEpisode ||
            playerProvider.state.episodeId == null) {
          return const SizedBox.shrink();
        }

        final episode = playerProvider.currentEpisode;
        if (episode == null) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 60,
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
          child: Row(
            children: [
              // 专辑封面
              Container(
                width: 60,
                height: 60,
                color: Colors.white.withOpacity(0.2),
                child: episode.imageUrl != null && episode.imageUrl!.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    episode.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.music_note, size: 30, color: Colors.white);
                    },
                  ),
                )
                    : const Icon(Icons.music_note, size: 30, color: Colors.white),
              ),

              // 播放信息
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        episode.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (episode.podcastTitle != null)
                        Text(
                          episode.podcastTitle!,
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
              ),

              // 播放控制按钮
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      playerProvider.state.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (playerProvider.state.isPlaying) {
                        playerProvider.pause();
                      } else {
                        playerProvider.play();
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next, color: Colors.white),
                    onPressed: () {
                      // 下一首功能（如果需要）
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('下一首功能待实现')),
                      );
                    },
                  ),
                ],
              ),

              // 跳转到完整播放器
              IconButton(
                icon: const Icon(Icons.expand_more, color: Colors.white),
                onPressed: () {
                  context.push('/player');
                },
              ),

              // 隐藏播放器按钮
              IconButton(
                icon: const Icon(Icons.expand_less, color: Colors.white),
                onPressed: () {
                  showMiniPlayerProvider.hidePlayer();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}