// frontend/lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart'; // 添加导入
import '../../models/podcast.dart'; // 添加导入
import '../../providers/player_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart'; // 添加导入
import '../../models/podcast.dart'; // 添加导入
import '../../providers/player_provider.dart';
import '../../widgets/mini_player.dart'; // 添加导入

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
              // 顶部欢迎区域
              _buildWelcomeSection(context, authProvider),

              // 推荐播客
              _buildSectionTitle(context, '推荐播客', '/podcasts'),
              _buildRecommendedPodcasts(context, homeProvider),

              // 最新单集
              _buildSectionTitle(context, '最新单集', '/podcasts'),
              _buildEpisodeList(context),

              // 继续收听
              _buildSectionTitle(context, '继续收听', '/podcasts'),
              _buildContinueListening(context),
            ],
          ),
        ),
      ),
    );
  }

  // 更新 home_screen.dart 添加播放历史入口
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
                  // 跳转到播放历史页面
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
                  // 通过路由跳转到发现页，并传递显示返回按钮的参数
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

  Widget _buildRecommendedPodcastsSection(
      BuildContext context, HomeProvider homeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, '推荐播客', '/podcasts'),
        if (homeProvider.isLoadingRecommended)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (homeProvider.errorRecommended != null)
          Padding(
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
          )
        else if (homeProvider.recommendedPodcasts != null)
            _buildRecommendedPodcastsGrid(
                context, homeProvider.recommendedPodcasts!.content)
          else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('暂无推荐内容')),
            ),
      ],
    );
  }

  Widget _buildRecommendedPodcastsGrid(
      BuildContext context, List<Podcast> podcasts) {
    if (podcasts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('暂无推荐播客')),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: podcasts.length,
        itemBuilder: (context, index) {
          final podcast = podcasts[index];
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
                      borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                      color: Colors.grey[300],
                    ),
                    child: podcast.imageUrl != null && podcast.imageUrl!.isNotEmpty
                        ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: Image.network(
                        podcast.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.podcasts,
                              size: 50, color: Colors.grey);
                        },
                      ),
                    )
                        : const Icon(Icons.podcasts,
                        size: 50, color: Colors.grey),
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

  // frontend/lib/screens/home/home_screen.dart
  // 更新跳转逻辑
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
              // 跳转到对应的页面，而不是切换Tab
              switch (route) {
                case '/podcasts':
                  context.push('/discover'); // 跳转到发现页面
                  break;
                case '/subscriptions':
                  context.push('/subscriptions'); // 跳转到订阅页面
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
              child: _buildEpisodeImage(episode), // 使用修复的图片组件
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
                // 修复播放功能
                _playEpisode(context, episode);
              },
            ),
            onTap: () {
              // 跳转到播客详情页面
              context.push('/podcast/${episode.podcastId}');
            },
          ),
        );
      },
    );
  }

  // 修复的图片显示组件
  Widget _buildEpisodeImage(dynamic episode) {
    // 处理图片URL，优先级：单集图片 > 播客图片 > 默认占位符
    String? imageUrl;

    if (episode.imageUrl != null &&
        episode.imageUrl.toString().trim().isNotEmpty) {
      imageUrl = episode.imageUrl.toString().trim();
    } else if (episode.podcastImageUrl != null &&
        episode.podcastImageUrl.toString().trim().isNotEmpty) {
      imageUrl = episode.podcastImageUrl.toString().trim();
    }

    // 验证URL有效性
    if (imageUrl != null && imageUrl.isNotEmpty && _isValidImageUrl(imageUrl)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            debugPrint('图片加载失败: $imageUrl, 错误: $error');
            return const Icon(Icons.music_note, size: 30, color: Colors.grey);
          },
        ),
      );
    } else {
      return const Icon(Icons.music_note, size: 30, color: Colors.grey);
    }
  }

  // 验证图片URL有效性
  bool _isValidImageUrl(String url) {
    try {
      // 去除URL两端的空白字符
      final trimmedUrl = url.trim();

      // 检查是否为空
      if (trimmedUrl.isEmpty) return false;

      // 检查URL格式
      final uri = Uri.parse(trimmedUrl);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      debugPrint('URL验证失败: $url, 错误: $e');
      return false;
    }
  }

  // 修复的播放功能
  void _playEpisode(BuildContext context, dynamic episode) {
    try {
      // 验证必要字段
      if (episode == null) {
        _showErrorMessage(context, '单集信息为空');
        return;
      }

      final audioUrl = episode.audioUrl?.toString()?.trim();
      if (audioUrl == null || audioUrl.isEmpty) {
        _showErrorMessage(context, '音频地址为空');
        return;
      }

      // 验证音频URL格式
      if (!_isValidAudioUrl(audioUrl)) {
        _showErrorMessage(context, '音频地址格式不正确');
        return;
      }

      // 使用现有的PlayerProvider播放单集
      final playerProvider = Provider.of<PlayerProvider>(context, listen: false);

      playerProvider.playEpisode(episode);

      // 显示播放成功的提示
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

  // 验证音频URL有效性
  bool _isValidAudioUrl(String url) {
    try {
      final trimmedUrl = url.trim();
      if (trimmedUrl.isEmpty) return false;

      final uri = Uri.parse(trimmedUrl);
      final scheme = uri.scheme.toLowerCase();

      // 支持HTTP/HTTPS协议
      if (scheme != 'http' && scheme != 'https') {
        return false;
      }

      // 检查文件扩展名（可选）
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

  // 显示错误消息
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

  // 修复的时间格式化方法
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

  // 修复 _buildRecommendedPodcasts 方法中的图片显示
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
                    child: _buildPodcastImage(podcast), // 使用修复的图片组件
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

  // 修复的播客图片组件
  Widget _buildPodcastImage(dynamic podcast) {
    String? imageUrl;

    if (podcast.imageUrl != null &&
        podcast.imageUrl.toString().trim().isNotEmpty) {
      imageUrl = podcast.imageUrl.toString().trim();
    }

    if (imageUrl != null && imageUrl.isNotEmpty && _isValidImageUrl(imageUrl)) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('播客图片加载失败: $imageUrl, 错误: $error');
            return const Icon(Icons.podcasts, size: 50, color: Colors.grey);
          },
        ),
      );
    } else {
      return const Icon(Icons.podcasts, size: 50, color: Colors.grey);
    }
  }

  // frontend/lib/screens/home/home_screen.dart
  // 更新 _buildContinueListening 方法
  // 修复继续收听组件的布局问题，移除进度条和时间显示
  Widget _buildContinueListening(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, playerProvider, child) {
        // 如果有正在播放的内容，显示播放进度
        if (playerProvider.hasEpisode && playerProvider.currentEpisode != null) {
          final episode = playerProvider.currentEpisode!;
          final state = playerProvider.state;

          return GestureDetector(
            onTap: () {
              // 跳转到完整播放器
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
                    child: episode.imageUrl != null && episode.imageUrl!.isNotEmpty
                        ? ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(12)),
                      child: Image.network(
                        episode.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.podcasts,
                              size: 40, color: Colors.grey);
                        },
                      ),
                    )
                        : const Icon(Icons.podcasts,
                        size: 40, color: Colors.grey),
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
          // 如果没有播放内容，显示默认的继续收听提示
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


}
