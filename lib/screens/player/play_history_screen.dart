// frontend/lib/screens/player/play_history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/player_provider.dart';
import '../../models/play_history.dart';
import '../../models/pagination.dart';
import '../../services/player_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/time_utils.dart';

class PlayHistoryScreen extends StatefulWidget {
  const PlayHistoryScreen({super.key});

  @override
  State<PlayHistoryScreen> createState() => _PlayHistoryScreenState();
}

class _PlayHistoryScreenState extends State<PlayHistoryScreen> {
  late PlayerService _playerService;
  Pagination<PlayHistory>? _history;
  bool _isLoading = false;
  int _currentPage = 0;
  final int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _playerService = PlayerService(ApiService());
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final history = await _playerService.getPlayHistory(
        page: _currentPage,
        size: _pageSize,
      );

      setState(() {
        if (_currentPage == 0) {
          _history = history;
        } else {
          _history = Pagination<PlayHistory>(
            content: [..._history!.content, ...history.content],
            page: history.page,
            size: history.size,
            totalElements: history.totalElements,
            totalPages: history.totalPages,
            first: history.first,
            last: history.last,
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
          SnackBar(content: Text('加载播放历史失败: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _refresh() async {
    _currentPage = 0;
    await _loadHistory();
  }

  Future<void> _deleteHistory(int historyId) async {
    try {
      await _playerService.deletePlayHistory(historyId);

      // 从列表中移除
      setState(() {
        if (_history != null) {
          _history = Pagination<PlayHistory>(
            content: _history!.content.where((item) => item.id != historyId).toList(),
            page: _history!.page,
            size: _history!.size,
            totalElements: _history!.totalElements - 1,
            totalPages: _history!.totalPages,
            first: _history!.first,
            last: _history!.last,
          );
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('播放历史已删除')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '播放历史',
        showBackButton: true,
        actions: [
          if (_history != null && _history!.content.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                _showClearHistoryDialog();
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_history == null && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history == null) {
      return const Center(child: Text('暂无播放历史'));
    }

    if (_history!.content.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('暂无播放历史', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('开始播放播客单集，记录会显示在这里',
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

    return ListView.builder(
      itemCount: _history!.content.length + (_history!.last ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == _history!.content.length) {
          // 加载更多
          if (!_isLoading) {
            _currentPage++;
            _loadHistory();
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final history = _history!.content[index];
        return _buildHistoryItem(context, history);
      },
    );
  }

  Widget _buildHistoryItem(BuildContext context, PlayHistory history) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Dismissible(
        key: Key(history.id.toString()),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          _deleteHistory(history.id);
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
            child: history.episode.imageUrl != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                history.episode.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.music_note, size: 25, color: Colors.grey);
                },
              ),
            )
                : const Icon(Icons.music_note, size: 25, color: Colors.grey),
          ),
          title: Text(
            history.episode.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                history.podcastTitle,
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
                    TimeUtils.getRelativeTime(history.playedAt),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                  if (history.duration != null && history.duration! > 0)
                    Text(
                      '${(history.progressPercent * 100).round()}%',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              // 进度条
              LinearProgressIndicator(
                value: history.progressPercent.clamp(0.0, 1.0),
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  history.isCompleted
                      ? Colors.green
                      : Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.play_arrow, size: 28),
            onPressed: () {
              // 播放该单集
              final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
              playerProvider.playEpisode(history.episode);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('开始播放: ${history.episode.title}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
          ),
          onTap: () {
            // 跳转到播客详情页面
            context.push('/podcast/${history.episode.podcastId}');
          },
        ),
      ),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('清空播放历史'),
          content: const Text('确定要清空所有播放历史记录吗？此操作不可恢复。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _clearAllHistory();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('清空'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearAllHistory() async {
    try {
      // 这里需要实现清空所有历史的API
      // 暂时清空本地列表
      setState(() {
        _history = Pagination<PlayHistory>(
          content: [],
          page: 0,
          size: _pageSize,
          totalElements: 0,
          totalPages: 0,
          first: true,
          last: true,
        );
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('播放历史已清空')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('清空失败: ${e.toString()}')),
        );
      }
    }
  }
}