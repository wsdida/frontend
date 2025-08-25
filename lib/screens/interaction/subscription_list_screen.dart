// frontend/lib/screens/interaction/subscription_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/interaction_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/subscription/subscription_item.dart';
// frontend/lib/screens/subscription/subscription_list_screen.dart
// 确保页面正确实现

class SubscriptionListScreen extends StatefulWidget {
  const SubscriptionListScreen({super.key});

  @override
  State<SubscriptionListScreen> createState() => _SubscriptionListScreenState();
}

class _SubscriptionListScreenState extends State<SubscriptionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);
      subscriptionProvider.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的订阅'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<SubscriptionProvider>(
        builder: (context, subscriptionProvider, child) {
          if (subscriptionProvider.isLoading && subscriptionProvider.subscriptions == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (subscriptionProvider.error != null && subscriptionProvider.subscriptions == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('加载失败: ${subscriptionProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: subscriptionProvider.refresh,
                    child: const Text('重新加载'),
                  ),
                ],
              ),
            );
          }

          if (subscriptionProvider.subscriptions == null ||
              subscriptionProvider.subscriptions!.content.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await subscriptionProvider.refresh();
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification notification) {
                if (notification.metrics.pixels == notification.metrics.maxScrollExtent) {
                  subscriptionProvider.loadMore();
                  return true;
                }
                return false;
              },
              child: ListView.builder(
                itemCount: subscriptionProvider.subscriptions!.content.length +
                    (subscriptionProvider.hasNextPage ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == subscriptionProvider.subscriptions!.content.length) {
                    // 加载更多指示器
                    return subscriptionProvider.isLoadingMore
                        ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                        : const SizedBox.shrink();
                  }

                  final subscription = subscriptionProvider.subscriptions!.content[index];
                  return SubscriptionItem(
                    subscription: subscription,
                    onUnsubscribe: () {
                      _unsubscribePodcast(subscription.podcast.id, subscription.podcast.title);
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.subscriptions, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            '暂无订阅',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            '订阅喜欢的播客，它们会显示在这里',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.push('/discover');
            },
            child: const Text('去发现播客'),
          ),
        ],
      ),
    );
  }

  void _unsubscribePodcast(int podcastId, String podcastTitle) {
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('取消订阅'),
          content: Text('确定要取消订阅 "$podcastTitle" 吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await subscriptionProvider.unsubscribePodcast(podcastId);

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已取消订阅')),
                  );
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('取消订阅失败')),
                  );
                }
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