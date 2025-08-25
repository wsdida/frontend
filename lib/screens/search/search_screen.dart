// frontend/lib/screens/search/search_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/episode.dart';
import '../../models/podcast.dart';
import '../../models/search_result.dart';
import '../../providers/search_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/search_bar_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = 'all';
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 确保 SearchProvider 已经正确注册
      final searchProvider = Provider.of<SearchProvider>(context, listen: false);
      searchProvider.refreshAll();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch([String? keyword]) {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    searchProvider.search(
      keyword: keyword ?? _searchController.text,
      type: _selectedType,
      categoryId: _selectedCategoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _performSearch(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              onSearch: () => _performSearch(),
            ),
          ),

          // 搜索类型筛选
          _buildSearchFilters(),

          // 内容区域
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, searchProvider, child) {
                if (searchProvider.searchResult == null &&
                    searchProvider.trendingSearches.isEmpty &&
                    (searchProvider.searchHistory == null || searchProvider.searchHistory!.content.isEmpty)) {
                  return _buildInitialContent(searchProvider);
                }

                if (searchProvider.isSearching) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (searchProvider.searchError != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('搜索失败: ${searchProvider.searchError}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _performSearch(),
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  );
                }

                if (searchProvider.searchResult != null) {
                  return _buildSearchResults(searchProvider.searchResult!);
                }

                return _buildInitialContent(searchProvider);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          DropdownButton<String>(
            value: _selectedType,
            items: const [
              DropdownMenuItem(value: 'all', child: Text('全部')),
              DropdownMenuItem(value: 'podcast', child: Text('播客')),
              DropdownMenuItem(value: 'episode', child: Text('单集')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          const SizedBox(width: 16),
          // 这里可以添加分类筛选
          const Spacer(),
          Consumer<SearchProvider>(
            builder: (context, searchProvider, child) {
              return TextButton(
                onPressed: searchProvider.isSearching ? null : () => _performSearch(),
                child: searchProvider.isSearching
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('搜索'),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, child) {
        if (searchProvider.searchResult == null &&
            searchProvider.trendingSearches.isEmpty &&
            (searchProvider.searchHistory == null || searchProvider.searchHistory!.content.isEmpty)) {
          return _buildInitialContent(searchProvider);
        }

        if (searchProvider.isSearching) {
          return const Center(child: CircularProgressIndicator());
        }

        if (searchProvider.searchError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('搜索失败: ${searchProvider.searchError}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _performSearch(),
                  child: const Text('重试'),
                ),
              ],
            ),
          );
        }

        if (searchProvider.searchResult != null) {
          return _buildSearchResults(searchProvider.searchResult!);
        }

        return _buildInitialContent(searchProvider);
      },
    );
  }

  Widget _buildInitialContent(SearchProvider searchProvider) {
    return RefreshIndicator(
      onRefresh: () async {
        await searchProvider.refreshAll();
      },
      child: ListView(
        children: [
          // 搜索历史
          if (searchProvider.searchHistory != null &&
              searchProvider.searchHistory!.content.isNotEmpty)
            _buildSearchHistorySection(searchProvider),

          // 热门搜索
          if (searchProvider.trendingSearches.isNotEmpty)
            _buildTrendingSearchesSection(searchProvider),
        ],
      ),
    );
  }

  Widget _buildSearchHistorySection(SearchProvider searchProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '搜索历史',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: searchProvider.isLoadingHistory
                    ? null
                    : () => _showClearHistoryDialog(searchProvider),
                child: const Text('清空'),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: searchProvider.searchHistory?.content.length ?? 0,
          itemBuilder: (context, index) {
            final history = searchProvider.searchHistory!.content[index];
            return Dismissible(
              key: Key(history.id.toString()),
              direction: DismissDirection.endToStart,
              onDismissed: (direction) {
                searchProvider.deleteSearchHistoryItem(history.id);
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: Colors.red,
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: ListTile(
                title: Text(history.keyword),
                subtitle: Text('${history.searchCount} 次搜索'),
                trailing: Text(
                  '${history.lastSearched.month}-${history.lastSearched.day}',
                  style: TextStyle(color: Colors.grey[500]),
                ),
                onTap: () {
                  // 设置搜索文本
                  _searchController.text = history.keyword;
                  // 确保光标位置正确
                  _searchController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _searchController.text.length),
                  );
                  // 触发搜索
                  _performSearch(history.keyword);
                  // 移除焦点以隐藏键盘和建议
                  FocusScope.of(context).unfocus();
                  // 强制刷新搜索框
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
                    searchProvider.clearSuggestions();
                  });
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTrendingSearchesSection(SearchProvider searchProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            '热门搜索',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: searchProvider.trendingSearches.length,
          itemBuilder: (context, index) {
            final trending = searchProvider.trendingSearches[index];
            return ListTile(
              leading: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: index < 3
                      ? (index == 0 ? Colors.red :
                  index == 1 ? Colors.orange : Colors.yellow)
                      : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${trending.rank}',
                    style: TextStyle(
                      color: index < 3 ? Colors.white : Colors.grey[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              title: Text(trending.keyword),
              trailing: Text(
                '${trending.searchCount}',
                style: TextStyle(color: Colors.grey[500]),
              ),
              onTap: () {
                // 设置搜索文本
                _searchController.text = trending.keyword;
                // 确保光标位置正确
                _searchController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _searchController.text.length),
                );
                // 触发搜索
                _performSearch(trending.keyword);
                // 移除焦点以隐藏键盘和建议
                FocusScope.of(context).unfocus();
                // 强制刷新搜索框
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final searchProvider = Provider.of<SearchProvider>(context, listen: false);
                  searchProvider.clearSuggestions();
                });
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchResults(SearchResult<dynamic> result) {
    if (result.results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('没有找到相关内容', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('尝试其他关键词', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final searchProvider = Provider.of<SearchProvider>(context, listen: false);
                searchProvider.searchResult = null;
              },
              child: const Text('重新搜索'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: result.results.length,
      itemBuilder: (context, index) {
        final item = result.results[index];

        // 根据实际类型处理结果
        if (item is Podcast) {
          return _buildPodcastItem(item);
        } else if (item is Episode) {
          return _buildEpisodeItem(item);
        } else if (item is Map<String, dynamic>) {
          // 如果是 Map 类型，尝试根据字段判断类型
          if (item.containsKey('podcastId') || item.containsKey('audioUrl')) {
            try {
              final episode = Episode.fromJson(item);
              return _buildEpisodeItem(episode);
            } catch (e) {
              // 如果转换失败，跳过该项
              return const SizedBox.shrink();
            }
          } else if (item.containsKey('rssUrl') || item.containsKey('subscriberCount')) {
            try {
              final podcast = Podcast.fromJson(item);
              return _buildPodcastItem(podcast);
            } catch (e) {
              // 如果转换失败，跳过该项
              return const SizedBox.shrink();
            }
          }
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildPodcastItem(Podcast podcast) {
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
          child: podcast.imageUrl != null && podcast.imageUrl!.isNotEmpty
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              podcast.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.podcasts, size: 25, color: Colors.grey);
              },
            ),
          )
              : const Icon(Icons.podcasts, size: 25, color: Colors.grey),
        ),
        title: Text(
          podcast.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (podcast.author != null && podcast.author!.isNotEmpty)
              Text(
                podcast.author!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Text(
              '${podcast.episodeCount ?? 0} 单集 • ${podcast.subscriberCount ?? 0} 订阅',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 11,
              ),
            ),
          ],
        ),
        onTap: () {
          context.push('/podcast/${podcast.id}');
        },
      ),
    );
  }

  Widget _buildEpisodeItem(Episode episode) {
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
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              episode.podcastTitle ?? '未知播客',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            if (episode.duration != null && episode.duration! > 0)
              Text(
                '${(episode.duration!/60).round()}分钟',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 11,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.play_arrow),
          onPressed: () {
            // 播放单集
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('播放: ${episode.title}')),
            );
          },
        ),
        onTap: () {
          context.push('/podcast/${episode.podcastId}');
        },
      ),
    );
  }

  void _showClearHistoryDialog(SearchProvider searchProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('清空搜索历史'),
          content: const Text('确定要清空所有搜索历史记录吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                searchProvider.clearSearchHistory();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('清空'),
            ),
          ],
        );
      },
    );
  }
}