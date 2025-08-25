// frontend/lib/widgets/episode_item.dart
// 修复 EpisodeItem 播放按钮

import 'package:flutter/material.dart';
import '../models/episode.dart';
import '../utils/time_utils.dart';

class EpisodeItem extends StatelessWidget {
  final Episode episode;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;
  final VoidCallback? onFavorite;

  const EpisodeItem({
    super.key,
    required this.episode,
    this.onTap,
    this.onPlay,
    this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题和操作按钮
              Row(
                children: [
                  Expanded(
                    child: Text(
                      episode.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (onPlay != null)
                    IconButton(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: onPlay, // 修复：确保 onPlay 回调被调用
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // 描述
              if (episode.description != null && episode.description!.isNotEmpty)
                Text(
                  episode.description!,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

              const SizedBox(height: 12),

              // 底部信息
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 发布时间
                  if (episode.publishDate != null)
                    Text(
                      TimeUtils.getRelativeTime(episode.publishDate!),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),

                  // 时长
                  if (episode.duration != null && episode.duration! > 0)
                    Text(
                      TimeUtils.formatDuration(episode.duration!),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),

                  // 收藏按钮
                  if (onFavorite != null)
                    IconButton(
                      icon: Icon(
                        episode.isFavorite == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: episode.isFavorite == true
                            ? Colors.red
                            : Colors.grey,
                        size: 20,
                      ),
                      onPressed: onFavorite,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}