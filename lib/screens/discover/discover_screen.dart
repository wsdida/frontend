// frontend/lib/screens/discover/discover_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/discover_provider.dart';
import '../../models/podcast.dart';
import '../../widgets/custom_app_bar.dart';
import '../../routes/app_routes.dart';

class DiscoverScreen extends StatefulWidget {
  final bool showBackButton;
  
  const DiscoverScreen({super.key, this.showBackButton = false});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final discoverProvider = Provider.of<DiscoverProvider>(context, listen: false);
      discoverProvider.refreshCategories();
      debugPrint('DiscoverScreen: 刷新分类成功');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '发现播客',
        showBackButton: widget.showBackButton,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              context.push('/search');
            },
          ),
        ],
      ),
      body: Consumer<DiscoverProvider>(
        builder: (context, discoverProvider, child) {
          return Column(
            children: [
              // 分类选择
              _buildCategorySelector(discoverProvider),

              // 播客列表
              Expanded(
                child: _buildPodcastList(discoverProvider),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildCategorySelector(DiscoverProvider discoverProvider) {
    if (discoverProvider.isLoadingCategories) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (discoverProvider.categoriesError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('加载失败: ${discoverProvider.categoriesError}'),
            ElevatedButton(
              onPressed: discoverProvider.refreshCategories,
              child: const Text('重新加载'),
            ),
          ],
        ),
      );
    }

    if (discoverProvider.categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: discoverProvider.categories.map((category) {
          final isSelected = discoverProvider.selectedCategoryId == category.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category.name),
              selected: isSelected,
              selectedColor: Theme.of(context).primaryColor,
              backgroundColor: Colors.grey[200],
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
              ),
              onSelected: (selected) {
                if (selected) {
                  discoverProvider.selectCategory(category.id);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPodcastList(DiscoverProvider discoverProvider) {
    final categoryId = discoverProvider.selectedCategoryId;
    final podcasts = discoverProvider.getPodcastsByCategory(categoryId);
    final isLoading = discoverProvider.isLoadingPodcasts(categoryId);
    final error = discoverProvider.getPodcastsError(categoryId);

    if (isLoading && podcasts == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null && podcasts == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('加载失败: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => discoverProvider.loadPodcastsByCategory(categoryId),
              child: const Text('重新加载'),
            ),
          ],
        ),
      );
    }

    if (podcasts == null || podcasts.content.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.podcasts, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无播客'),
            SizedBox(height: 8),
            Text('该分类下还没有播客', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await discoverProvider.loadPodcastsByCategory(categoryId, page: 0, size: 20);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.pixels == notification.metrics.maxScrollExtent) {
            discoverProvider.loadMorePodcasts();
            return true;
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: podcasts.content.length + (podcasts.last ? 0 : 1),
          itemBuilder: (context, index) {
            if (index == podcasts.content.length) {
              // 加载更多指示器
              return discoverProvider.isLoadingPodcasts(categoryId)
                  ? const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
                  : const SizedBox.shrink();
            }

            final podcast = podcasts.content[index];
            return _buildPodcastItem(podcast);
          },
        ),
      ),
    );
  }

  Widget _buildPodcastItem(Podcast podcast) {
    return GestureDetector(
      onTap: () {
        context.push('/podcast/${podcast.id}');
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 播客封面
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[300],
              ),
              child: podcast.imageUrl != null && podcast.imageUrl!.isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  podcast.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.podcasts, size: 40, color: Colors.grey);
                  },
                ),
              )
                  : const Icon(Icons.podcasts, size: 40, color: Colors.grey),
            ),
            const SizedBox(width: 12),

            // 播客信息
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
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
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          Text(
                            '${podcast.subscriberCount} 订阅',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (podcast.description != null && podcast.description!.isNotEmpty)
                      Text(
                        podcast.description!,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}