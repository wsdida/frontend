// frontend/lib/widgets/playlist_item_widget.dart
import 'package:flutter/material.dart';
import '../models/playlist_item.dart';
import '../utils/time_utils.dart';

class PlaylistItemWidget extends StatelessWidget {
  final PlaylistItem item;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final VoidCallback? onPlay;

  const PlaylistItemWidget({
    super.key,
    required this.item,
    required this.index,
    this.onTap,
    this.onRemove,
    this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Dismissible(
        key: Key('${item.id}_${item.episode.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          onRemove?.call();
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Colors.red,
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[300],
            ),
            child: item.episode.imageUrl != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.episode.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.music_note, size: 25, color: Colors.grey);
                },
              ),
            )
                : const Icon(Icons.music_note, size: 25, color: Colors.grey),
          ),
          title: Text(
            item.episode.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.episode.podcastTitle ?? '未知播客',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    TimeUtils.getRelativeTime(item.addedAt),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                  if (item.episode.duration != null && item.episode.duration! > 0)
                    Text(
                      TimeUtils.formatDuration(item.episode.duration!),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.play_arrow, size: 24),
                onPressed: onPlay,
              ),
              Text(
                '${index + 1}',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}