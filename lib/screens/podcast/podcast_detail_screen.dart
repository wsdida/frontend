// frontend/lib/screens/podcast/podcast_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/podcast.dart';
import '../../models/episode.dart';
import '../../models/pagination.dart';
import '../../providers/player_provider.dart';
import '../../services/podcast_service.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/time_utils.dart';
import '../../widgets/episode_item.dart';

class PodcastDetailScreen extends StatefulWidget {
  final int podcastId;

  const PodcastDetailScreen({
    super.key,
    required this.podcastId,
  });

  @override
  State<PodcastDetailScreen> createState() => _PodcastDetailScreenState();
}

class _PodcastDetailScreenState extends State<PodcastDetailScreen> {
  late PodcastService _podcastService;
  Podcast? _podcast;
  Pagination<Episode>? _episodes;
  bool _isLoading = false;
  bool _isLoadingPodcast = false;
  String? _error;
  int _currentPage = 0;
  final int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();



  @override
  void initState() {
    super.initState();
    _podcastService = PodcastService();
    _loadPodcast();
    _loadEpisodes();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreEpisodes();
    }
  }



  Future<void> _loadMoreEpisodes() async {
    if (_episodes != null && !_episodes!.last && !_isLoading) {
      _currentPage++;
      await _loadEpisodes();
    }
  }



  Future<void> _loadPodcast() async {
    try {
      final podcast = await _podcastService.getPodcast(widget.podcastId);
      setState(() {
        _podcast = podcast;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载播客信息失败: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _toggleSubscribe() async {
    if (_podcast == null) return;

    try {
      if (_podcast!.isSubscribed == true) {
        await _podcastService.unsubscribePodcast(widget.podcastId);
      } else {
        await _podcastService.subscribePodcast(widget.podcastId);
      }

      setState(() {
        _podcast = Podcast(
          id: _podcast!.id,
          title: _podcast!.title,
          description: _podcast!.description,
          author: _podcast!.author,
          imageUrl: _podcast!.imageUrl,
          rssUrl: _podcast!.rssUrl,
          websiteUrl: _podcast!.websiteUrl,
          language: _podcast!.language,
          explicit: _podcast!.explicit,
          category: _podcast!.category,
          subscriberCount: _podcast!.subscriberCount,
          episodeCount: _podcast!.episodeCount,
          rating: _podcast!.rating,
          isSubscribed: !(_podcast!.isSubscribed ?? false),
          lastSync: _podcast!.lastSync,
          createdAt: _podcast!.createdAt,
        );
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _podcast!.isSubscribed == true ? '订阅成功' : '已取消订阅',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _refresh() async {
    _currentPage = 0;
    await _loadEpisodes();
  }
  Future<void> _loadEpisodes() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final episodes = await _podcastService.getEpisodes(
        widget.podcastId,
        page: _currentPage,
        size: _pageSize,
      );

      setState(() {
        if (_currentPage == 0) {
          _episodes = episodes;
        } else {
          _episodes = Pagination<Episode>(
            content: [..._episodes!.content, ...episodes.content],
            page: episodes.page,
            size: episodes.size,
            totalElements: episodes.totalElements,
            totalPages: episodes.totalPages,
            first: episodes.first,
            last: episodes.last,
          );
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载单集失败: ${e.toString()}')),
        );
      }
    }
  }
  Future<void> _loadMore() async {
    if (_episodes != null && !_episodes!.last && !_isLoading) {
      _currentPage++;
      await _loadEpisodes();
    }
  }

  // 修复播放单集功能
  void _playEpisode(Episode episode) {
    try {
      // 获取 PlayerProvider 并播放单集
      final playerProvider = Provider.of<PlayerProvider>(context, listen: false);

      // 调用播放方法
      playerProvider.playEpisode(episode);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('开始播放: ${episode.title}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('播放失败: ${e.toString()}')),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _podcast?.title ?? '播客详情',
        showBackButton: true,
      ),
      body: _podcast == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: [
            // 播客头部信息
            _buildPodcastHeader(),

            // 操作按钮
            _buildActionButtons(),

            // 单集列表
            _buildEpisodesList(),
          ],
        ),
      ),
    );
  }


  Widget _buildPodcastHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 封面图
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey[300],
                  child: _podcast!.imageUrl != null
                      ? Image.network(
                    _podcast!.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.podcasts, size: 50, color: Colors.grey);
                    },
                  )
                      : const Icon(Icons.podcasts, size: 50, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 16),

              // 播客信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _podcast!.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_podcast!.author != null)
                      Text(
                        _podcast!.author!,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (_podcast!.description != null)
                      Text(
                        _podcast!.description!,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 统计信息
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('单集', _podcast!.episodeCount?.toString() ?? '0'),
              _buildStatItem('订阅', _podcast!.subscriberCount?.toString() ?? '0'),
              _buildStatItem('评分', _podcast!.rating?.toStringAsFixed(1) ?? '0.0'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }
  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // 播放最新单集
                if (_episodes != null && _episodes!.content.isNotEmpty) {
                  _playEpisode(_episodes!.content.first);
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('暂无单集可播放')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('播放最新'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // 分享
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('分享功能待实现')),
                  );
                }
              },
              icon: const Icon(Icons.share),
              label: const Text('分享'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpisodesList() {
    if (_episodes == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '单集列表 (${_episodes!.totalElements})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _episodes!.content.length + (_episodes!.last ? 0 : 1),
          itemBuilder: (context, index) {
            if (index == _episodes!.content.length) {
              // 加载更多指示器
              _loadMore();
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final episode = _episodes!.content[index];
            return EpisodeItem(
              episode: episode,
              onTap: () {
                // 跳转到单集详情（如果需要）
              },
              onPlay: () {
                // 修复：点击播放按钮播放单集
                _playEpisode(episode);
              },
              onFavorite: () {
                // 收藏单集（如果需要）
              },
            );
          },
        ),
      ],
    );
  }


  Widget _buildEpisodeItem(BuildContext context, Episode episode) {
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
          child: episode.imageUrl != null && episode.imageUrl!.isNotEmpty
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              episode.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.music_note, size: 25, color: Colors.grey);
              },
            ),
          )
              : const Icon(Icons.music_note, size: 25, color: Colors.grey),
        ),
        title: Text(
          episode.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (episode.description != null && episode.description!.isNotEmpty)
              Text(
                episode.description!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (episode.publishDate != null)
                  Text(
                    TimeUtils.getRelativeTime(episode.publishDate!),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                if (episode.duration != null && episode.duration! > 0)
                  Text(
                    TimeUtils.formatDuration(episode.duration!),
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
          icon: const Icon(Icons.play_arrow, size: 28),
          onPressed: () {
            // 播放单集
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('播放: ${episode.title}')),
            );
          },
        ),
        onTap: () {
          // 单集详情（如果需要单独的详情页）
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('单集详情: ${episode.title}')),
          );
        },
      ),
    );
  }
}

class _PodcastDescription extends StatefulWidget {
  final String description;

  const _PodcastDescription({required this.description});

  @override
  State<_PodcastDescription> createState() => _PodcastDescriptionState();
}

class _PodcastDescriptionState extends State<_PodcastDescription> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextPainter textPainter = TextPainter(
          text: TextSpan(
            text: widget.description,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              height: 1.5,
            ),
          ),
          maxLines: 5,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        // 检查文本是否超过5行
        final bool isOverflowing = textPainter.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.description,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    maxLines: _isExpanded ? null : 5,
                    overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  ),
                  if (isOverflowing)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _isExpanded = !_isExpanded;
                          });
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          _isExpanded ? '收起' : '展开',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
