
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/playlist.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/playlist_item_widget.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final int playlistId;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
      playlistProvider.loadPlaylist(widget.playlistId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '播放列表详情',
        showBackButton: true,
        actions: [
          Consumer<PlaylistProvider>(
            builder: (context, playlistProvider, child) {
              if (playlistProvider.currentPlaylist != null) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showEditPlaylistDialog(playlistProvider.currentPlaylist!);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(playlistProvider.currentPlaylist!);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('编辑'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('删除'),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<PlaylistProvider>(
        builder: (context, playlistProvider, child) {
          if (playlistProvider.isLoadingPlaylist) {
            return const Center(child: CircularProgressIndicator());
          }

          if (playlistProvider.playlistError != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('加载失败: ${playlistProvider.playlistError}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      playlistProvider.loadPlaylist(widget.playlistId);
                    },
                    child: const Text('重新加载'),
                  ),
                ],
              ),
            );
          }

          if (playlistProvider.currentPlaylist == null) {
            return const Center(child: Text('播放列表不存在'));
          }

          final playlist = playlistProvider.currentPlaylist!;

          return Column(
            children: [
              // 播放列表头部信息
              _buildPlaylistHeader(playlist),

              const SizedBox(height: 16),

              // 操作按钮
              _buildActionButtons(playlist),

              const SizedBox(height: 16),

              // 单集列表
              Expanded(
                child: playlist.items.isEmpty
                    ? _buildEmptyItemsState()
                    : _buildItemsList(playlist),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlaylistHeader(Playlist playlist) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  playlist.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (playlist.isPublic)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '公开',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          if (playlist.description != null && playlist.description!.isNotEmpty)
            Text(
              playlist.description!,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),

          const SizedBox(height: 12),

          Row(
            children: [
              Text(
                '${playlist.itemsCount} 个单集',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${playlist.playCount} 次播放',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Playlist playlist) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // 播放整个播放列表
                _playEntirePlaylist(playlist);
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('播放全部'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // 分享播放列表
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('分享功能待实现')),
                );
              },
              icon: const Icon(Icons.share),
              label: const Text('分享'),
            ),
          ),
        ],
      ),
    );
  }

  void _playEpisodeFromPlaylist(Playlist playlist, int index) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final episodes = playlist.items.map((item) => item.episode).toList();
    
    playerProvider.playPlaylist(episodes, startIndex: index);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('开始播放: ${playlist.items[index].episode.title}'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _playEntirePlaylist(Playlist playlist) {
    if (playlist.items.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('播放列表为空')),
        );
      }
      return;
    }

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final episodes = playlist.items.map((item) => item.episode).toList();
    
    playerProvider.playPlaylist(episodes, startIndex: 0);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('开始顺序播放: ${playlist.name}'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _playShuffledPlaylist(Playlist playlist) {
    if (playlist.items.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('播放列表为空')),
        );
      }
      return;
    }

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final episodes = playlist.items.map((item) => item.episode).toList();
    
    // 随机播放实现
    playerProvider.playPlaylist(episodes, startIndex: 0);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('开始随机播放: ${playlist.name}'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _buildEmptyItemsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.music_note, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            '播放列表为空',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            '添加喜欢的播客单集到此播放列表',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(Playlist playlist) {
    return ListView.builder(
      itemCount: playlist.items.length,
      itemBuilder: (context, index) {
        final item = playlist.items[index];
        return PlaylistItemWidget(
          item: item,
          index: index,
          onTap: () {
            // 跳转到单集详情
            context.push('/podcast/${item.episode.podcastId}');
          },
          onPlay: () {
            // 播放单集
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('播放: ${item.episode.title}')),
            );
          },
          onRemove: () {
            _showRemoveItemConfirmation(playlist.id, item.episode.id, item.episode.title);
          },
        );
      },
    );
  }

  void _showEditPlaylistDialog(Playlist playlist) {
    final nameController = TextEditingController(text: playlist.name);
    final descriptionController = TextEditingController(text: playlist.description);
    bool isPublic = playlist.isPublic;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('编辑播放列表'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: '播放列表名称',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: '描述（可选）',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Checkbox(
                        value: isPublic,
                        onChanged: (value) {
                          setState(() {
                            isPublic = value ?? false;
                          });
                        },
                      ),
                      const Text('设为公开'),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('请输入播放列表名称')),
                      );
                      return;
                    }

                    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
                    final updatedPlaylist = await playlistProvider.updatePlaylist(
                      id: playlist.id,
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      isPublic: isPublic,
                    );

                    if (updatedPlaylist != null) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('播放列表更新成功')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('更新失败，请重试')),
                      );
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation(Playlist playlist) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: Text('确定要删除播放列表 "${playlist.name}" 吗？此操作不可恢复。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
                final success = await playlistProvider.deletePlaylist(playlist.id);

                if (success) {
                  if (context.mounted) {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('播放列表已删除')),
                    );
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('删除失败，请重试')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
  }

  void _showRemoveItemConfirmation(int playlistId, int episodeId, String episodeTitle) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认移除'),
          content: Text('确定要从播放列表中移除 "$episodeTitle" 吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
                final success = await playlistProvider.removeEpisode(
                  playlistId: playlistId,
                  episodeId: episodeId,
                );

                if (success) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('单集已移除')),
                    );
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('移除失败，请重试')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('移除'),
            ),
          ],
        );
      },
    );
  }
}