// frontend/lib/widgets/podcast_card.dart
import 'package:flutter/material.dart';
import '../models/podcast.dart';

class PodcastCard extends StatelessWidget {
  final Podcast podcast;
  final VoidCallback onTap;
  final VoidCallback? onSubscribe;

  const PodcastCard({
    super.key,
    required this.podcast,
    required this.onTap,
    this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 播客封面
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child: podcast.imageUrl != null
                      ? Image.network(
                    podcast.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.podcasts, size: 30);
                    },
                  )
                      : const Icon(Icons.podcasts, size: 30),
                ),
              ),
              const SizedBox(width: 12),

              // 播客信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      podcast.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (podcast.author != null)
                      Text(
                        podcast.author!,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (podcast.episodeCount != null)
                          Text(
                            '${podcast.episodeCount} 单集',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        if (podcast.subscriberCount != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '${podcast.subscriberCount} 订阅',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // 订阅按钮
              if (onSubscribe != null)
                IconButton(
                  icon: Icon(
                    podcast.isSubscribed == true
                        ? Icons.notifications_active
                        : Icons.notifications_none,
                    color: podcast.isSubscribed == true
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                  ),
                  onPressed: onSubscribe,
                ),
            ],
          ),
        ),
      ),
    );
  }
}