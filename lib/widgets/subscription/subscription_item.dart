// frontend/lib/widgets/subscription/subscription_item.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/subscription.dart';
import '../../providers/subscription_provider.dart';
import '../../utils/time_utils.dart';

class SubscriptionItem extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback? onUnsubscribe;

  const SubscriptionItem({
    super.key,
    required this.subscription,
    this.onUnsubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Dismissible(
        key: Key('subscription_${subscription.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          onUnsubscribe?.call();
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[300],
            ),
            child: subscription.podcast.imageUrl != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                subscription.podcast.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.podcasts, size: 30, color: Colors.grey);
                },
              ),
            )
                : const Icon(Icons.podcasts, size: 30, color: Colors.grey),
          ),
          title: Text(
            subscription.podcast.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subscription.podcast.author != null)
                Text(
                  subscription.podcast.author!,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (subscription.podcast.episodeCount != null)
                    Text(
                      '${subscription.podcast.episodeCount} 单集',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  if (subscription.podcast.subscriberCount != null)
                    Text(
                      '${subscription.podcast.subscriberCount} 订阅',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                TimeUtils.getRelativeTime(subscription.createdAt),
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 11,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.notifications_active, color: Colors.blue),
            onPressed: () {
              // 取消订阅
              _showUnsubscribeDialog(context);
            },
          ),
          onTap: () {
            // 跳转到播客详情
            context.push('/podcast/${subscription.podcast.id}');
          },
        ),
      ),
    );
  }

  void _showUnsubscribeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('取消订阅'),
          content: Text('确定要取消订阅 "${subscription.podcast.title}" 吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onUnsubscribe?.call();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('取消订阅'),
            ),
          ],
        );
      },
    );
  }
}