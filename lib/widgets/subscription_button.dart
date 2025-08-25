// frontend/lib/widgets/subscription_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/interaction_provider.dart';

class SubscriptionButton extends StatelessWidget {
  final int podcastId;
  final bool isSubscribed;
  final VoidCallback? onSubscribeChanged;

  const SubscriptionButton({
    super.key,
    required this.podcastId,
    required this.isSubscribed,
    this.onSubscribeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final interactionProvider = Provider.of<InteractionProvider>(context);

    return ElevatedButton.icon(
      onPressed: () async {
        try {
          if (isSubscribed) {
            await interactionProvider.unsubscribePodcast(podcastId);
          } else {
            await interactionProvider.subscribePodcast(podcastId);
          }
          onSubscribeChanged?.call();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString())),
            );
          }
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSubscribed ? Colors.grey[300] : Theme.of(context).primaryColor,
        foregroundColor: isSubscribed ? Colors.black87 : Colors.white,
      ),
      icon: Icon(
        isSubscribed ? Icons.notifications_active : Icons.notifications_none,
      ),
      label: Text(isSubscribed ? '已订阅' : '订阅'),
    );
  }
}