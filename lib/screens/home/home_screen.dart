// frontend/lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/image_loader.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final homeProvider = Provider.of<HomeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('播客首页'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              context.push('/search');
            },
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Text('个人中心'),
              ),
              const PopupMenuItem<String>(
                value: 'history',
                child: Text('播放历史'),
              ),
              const PopupMenuItem<String>(
                value: 'playlists',
                child: Text('播放列表'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('退出登录'),
              ),
            ].cast<PopupMenuEntry<dynamic>>(),
            onSelected: (value) {
              switch (value) {
                case 'logout':
                  _showLogoutDialog(context, authProvider);
                  break;
                case 'profile':
                  context.push('/profile');
                  break;
                case 'history':
                  context.push('/player/history');
                  break;
                case 'playlists':
                  context.push('/playlists');
                  break;
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await homeProvider.refreshAll();
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context, authProvider),
              _buildSectionTitle(context, '推荐播客', '/podcasts'),
              _buildRecommendedPodcasts(context, homeProvider),
              _buildSectionTitle(context, '最新单集', '/podcasts'),
              _buildEpisodeList(context),
              _buildSectionTitle(context, '继续收听', '/podcasts'),
              _buildContinueListening(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context, AuthProvider authProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '欢迎回来',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            authProvider.user?.username ?? '用户',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/player/history');
                },
                icon: const Icon(Icons.history),
                label: const Text('播放历史'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {
                  context.push('/discover?showBackButton=true');
                },
                icon: const Icon(Icons.explore, color: Colors.white),
                label: const Text('发现更多', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () {
              switch (route) {
                case '/podcasts':
                  context.push('/discover');
                  break;
                case '/subscriptions':
                  context.push('/subscriptions');
                  break;
                default:
                  context.push(route);
              }
            },
            child: const Text('查看更多'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认退出'),
          content: const Text('您确定要退出登录吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                authProvider.logout();
                Navigator.pop(context);
                context.go('/login');
              },
              child: const Text('退出'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecommendedPodcasts(BuildContext context, HomeProvider homeProvider) {
    if (homeProvider.isLoadingRecommended) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (homeProvider.errorRecommended != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('加载失败: ${homeProvider.errorRecommended}'),
            ElevatedButton(
              onPressed: homeProvider.refreshRecommendedPodcasts,
              child: const Text('重新加载'),
            ),
          ],
        ),
      );
    }

    if (homeProvider.recommendedPodcasts == null ||
        homeProvider.recommendedPodcasts!.content.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('暂无推荐内容')),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: homeProvider.recommendedPodcasts!.content.length,
        itemBuilder: (context, index) {
          final podcast = homeProvider.recommendedPodcasts!.content[index];
          return GestureDetector(
            onTap: () {
              context.push('/podcast/${podcast.id}');
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      color: Colors.grey[300],
                    ),
                    child: ImageLoader(
                      imageUrl: podcast.imageUrl,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      placeholderColor: Colors.grey[300],
                      errorColor: Colors.grey[200],
                      useDirectLoad: podcast.imageUrl != null &&
                          (podcast.imageUrl!.contains('amazonaws.com') ||
                              podcast.imageUrl!.contains('cloudfront.net')),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          podcast.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          podcast.author ?? '未知作者',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (podcast.episodeCount != null)
                          Text(
                            '${podcast.episodeCount} 单集',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEpisodeList(BuildContext context) {
    final homeProvider = Provider.of<HomeProvider>(context);

    if (homeProvider.isLoadingLatest) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (homeProvider.errorLatest != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('加载失败: ${homeProvider.errorLatest}'),
            ElevatedButton(
              onPressed: homeProvider.refreshLatestEpisodes,
              child: const Text('重新加载'),
            ),
          ],
        ),
      );
    }

    if (homeProvider.latestEpisodes == null ||
        homeProvider.latestEpisodes!.content.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('暂无单集')),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: homeProvider.latestEpisodes!.content.length > 5
          ? 5
          : homeProvider.latestEpisodes!.content.length,
      itemBuilder: (context, index) {
        final episode = homeProvider.latestEpisodes!.content[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[300],
              ),
              child: _buildEpisodeImage(episode),
            ),
            title: Text(
              episode.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (episode.podcastTitle != null && episode.podcastTitle!.isNotEmpty)
                  Text(
                    episode.podcastTitle!,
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
                    if (episode.publishDate != null)
                      Text(
                        _formatDate(episode.publishDate!),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    if (episode.duration != null && episode.duration! > 0)
                      Text(
                        _formatDuration(episode.duration!),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                _playEpisode(context, episode);
              },
            ),
            onTap: () {
              context.push('/podcast/${episode.podcastId}');
            },
          ),
        );
      },
    );
  }

  Widget _buildEpisodeImage(dynamic episode) {
    String? imageUrl;

    if (episode.imageUrl != null && episode.imageUrl.toString().trim().isNotEmpty) {
      imageUrl = episode.imageUrl.toString().trim();
    } else if (episode.podcastImageUrl != null &&
        episode.podcastImageUrl.toString().trim().isNotEmpty) {
      imageUrl = episode.podcastImageUrl.toString().trim();
    }

    return ImageLoader(
      imageUrl: imageUrl,
      width: 50,
      height: 50,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(8),
      placeholderColor: Colors.grey[300],
      errorColor: Colors.grey[200],
      useDirectLoad: imageUrl != null &&
          (imageUrl.contains('amazonaws.com') || imageUrl.contains('cloudfront.net')),
    );
  }

  void _playEpisode(BuildContext context, dynamic episode) {
    try {
      if (episode == null) {
        _showErrorMessage(context, '单集信息为空');
        return;
      }

      final audioUrl = episode.audioUrl?.toString()?.trim();
      if (audioUrl == null || audioUrl.isEmpty) {
        _showErrorMessage(context, '音频地址为空');
        return;
      }

      if (!_isValidAudioUrl(audioUrl)) {
        _showErrorMessage(context, '音频地址格式不正确');
        return;
      }

      final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
      playerProvider.playEpisode(episode);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('开始播放: ${episode.title}'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('播放失败: $e');
      debugPrint('堆栈信息: $stackTrace');
      _showErrorMessage(context, '播放失败: ${e.toString()}');
    }
  }

  bool _isValidAudioUrl(String url) {
    try {
      final trimmedUrl = url.trim();
      if (trimmedUrl.isEmpty) return false;

      final uri = Uri.parse(trimmedUrl);
      final scheme = uri.scheme.toLowerCase();

      if (scheme != 'http' && scheme != 'https') {
        return false;
      }

      final path = uri.path.toLowerCase();
      final validExtensions = ['.mp3', '.m4a', '.wav', '.aac', '.ogg'];
      return validExtensions.any((ext) => path.endsWith(ext)) ||
          path.contains('/audio/') ||
          path.contains('/podcast/');
    } catch (e) {
      debugPrint('音频URL验证失败: $url, 错误: $e');
      return false;
    }
  }

  void _showErrorMessage(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return '今天';
    } else if (difference.inDays == 1) {
      return '昨天';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return '${date.month}-${date.day}';
    }
  }

  String _formatDuration(int seconds) {
    final Duration duration = Duration(seconds: seconds);
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(secs)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(secs)}';
    }
  }

  Widget _buildContinueListening(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, playerProvider, child) {
        if (playerProvider.hasEpisode && playerProvider.currentEpisode != null) {
          final episode = playerProvider.currentEpisode!;
          return GestureDetector(
            onTap: () {
              context.push('/player');
            },
            child: Container(
              height: 100,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child: Row(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(12)),
                      color: Colors.grey[300],
                    ),
                    child: ImageLoader(
                      imageUrl: episode.imageUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(12)),
                      placeholderColor: Colors.grey[300],
                      errorColor: Colors.grey[200],
                      useDirectLoad: episode.imageUrl != null &&
                          (episode.imageUrl!.contains('amazonaws.com') ||
                              episode.imageUrl!.contains('cloudfront.net')),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            episode.title,
                            style: Theme.of(context).textTheme.titleMedium ??
                                const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          if (episode.podcastTitle != null)
                            Text(
                              episode.podcastTitle!,
                              style: TextStyle(color: Colors.grey[600]),
                              maxLines: 1,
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
        } else {
          return Container(
            height: 100,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
            ),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(12)),
                    color: Colors.grey[300],
                  ),
                  child: const Icon(Icons.podcasts, size: 40, color: Colors.grey),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '继续收听',
                          style: Theme.of(context).textTheme.titleMedium ??
                              const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '暂无播放记录',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('请选择要播放的单集')),
                    );
                  },
                ),
              ],
            ),
          );
        }
      },
    );
  }
}