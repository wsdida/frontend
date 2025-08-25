// frontend/lib/screens/podcast/podcast_list_screen.dart
import 'package:flutter/material.dart';
import '../../models/podcast.dart';
import '../../models/pagination.dart';
import '../../services/podcast_service.dart';
import '../../services/api_service.dart';
import '../../widgets/podcast_card.dart';
import '../../widgets/custom_app_bar.dart';
import 'podcast_detail_screen.dart';

class PodcastListScreen extends StatefulWidget {
  final String? categoryId;
  final String? title;

  const PodcastListScreen({
    super.key,
    this.categoryId,
    this.title = '播客列表',
  });

  @override
  State<PodcastListScreen> createState() => _PodcastListScreenState();
}

class _PodcastListScreenState extends State<PodcastListScreen> {
  late PodcastService _podcastService;
  Pagination<Podcast>? _podcasts;
  bool _isLoading = false;
  int _currentPage = 0;
  final int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _podcastService = PodcastService();
    _loadPodcasts();
  }

  Future<void> _loadPodcasts() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      Pagination<Podcast>? result;

      if (widget.categoryId != null) {
        result = await _podcastService.getPodcastsByCategory(
          categoryId:int.parse(widget.categoryId!),
          page: _currentPage,
          size: _pageSize,
        );
      } else {
        result = await _podcastService.getAllPodcasts(
          page: _currentPage,
          size: _pageSize,
        );
      }

      setState(() {
        if (_currentPage == 0) {
          _podcasts = result as Pagination<Podcast>;
        } else {
         final podcast=result as Pagination<Podcast>;
          _podcasts = Pagination<Podcast>(
            content: <Podcast>[..._podcasts!.content, ...podcast.content],
            page: podcast.page,
            size: podcast.size,
            totalElements: podcast.totalElements,
            totalPages: podcast.totalPages,
            first: podcast.first,
            last: podcast.last,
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
          SnackBar(content: Text('加载失败: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _refresh() async {
    _currentPage = 0;
    await _loadPodcasts();
  }

  Future<void> _loadMore() async {
    if (_podcasts != null && !_podcasts!.last && !_isLoading) {
      _currentPage++;
      await _loadPodcasts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.title ?? '播客列表',
        showBackButton: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _podcasts == null
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
          itemCount: _podcasts!.content.length + (_podcasts!.last ? 0 : 1),
          itemBuilder: (context, index) {
            if (index == _podcasts!.content.length) {
              // 加载更多指示器
              _loadMore();
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final podcast = _podcasts!.content[index];
            return PodcastCard(
              podcast: podcast,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PodcastDetailScreen(
                      podcastId: podcast.id,
                    ),
                  ),
                );
              },
              onSubscribe: () {
                // 处理订阅逻辑
              },
            );
          },
        ),
      ),
    );
  }
}