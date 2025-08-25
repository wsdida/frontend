// frontend/lib/screens/interaction/favorite_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/interaction_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/time_utils.dart';

class FavoriteListScreen extends StatefulWidget {
  const FavoriteListScreen({super.key});

  @override
  State<FavoriteListScreen> createState() => _FavoriteListScreenState();
}

class _FavoriteListScreenState extends State<FavoriteListScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final interactionProvider = Provider.of<InteractionProvider>(context, listen: false);
      await interactionProvider.loadUserFavorites();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载收藏列表失败: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '我的收藏',
        showBackButton: true,
      ),
      body: Consumer<InteractionProvider>(
        builder: (context, interactionProvider, child) {
          final favorites = interactionProvider.favorites;

          if (favorites == null && _isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (favorites == null || favorites.content.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('暂无收藏', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  const Text('收藏喜欢的单集，它们会显示在这里',
                      style: TextStyle(color: Colors.grey)),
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

          return RefreshIndicator(
            onRefresh: _loadFavorites,
            child: ListView.builder(
              itemCount: favorites.content.length,
              itemBuilder: (context, index) {
                final favorite = favorites.content[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[300],
                      ),
                      child: favorite.episode.imageUrl != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          favorite.episode.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.music_note, size: 25, color: Colors.grey);
                          },
                        ),
                      )
                          : const Icon(Icons.music_note, size: 25, color: Colors.grey),
                    ),
                    title: Text(
                      favorite.episode.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (favorite.episode.podcastTitle != null)
                          Text(
                            favorite.episode.podcastTitle!,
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
                              TimeUtils.getRelativeTime(favorite.createdAt),
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 11,
                              ),
                            ),
                            if (favorite.episode.duration != null)
                              Text(
                                TimeUtils.formatDuration(favorite.episode.duration!),
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () {
                        // 取消收藏
                        _removeFavorite(favorite.episode.id);
                      },
                    ),
                    onTap: () {
                      // 跳转到播客详情
                      context.push('/podcast/${favorite.episode.podcastId}');
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _removeFavorite(int episodeId) async {
    try {
      final interactionProvider = Provider.of<InteractionProvider>(context, listen: false);
      await interactionProvider.removeFavorite(episodeId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已取消收藏')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('取消收藏失败: ${e.toString()}')),
        );
      }
    }
  }
}