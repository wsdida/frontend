// frontend/lib/screens/player/playlist_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/playlist.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/playlist_card.dart';

class PlaylistListScreen extends StatefulWidget {
  const PlaylistListScreen({super.key});

  @override
  State<PlaylistListScreen> createState() => _PlaylistListScreenState();
}

class _PlaylistListScreenState extends State<PlaylistListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
      playlistProvider.loadUserPlaylists();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '播放列表',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreatePlaylistDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
          await playlistProvider.refreshAll();
        },
        child: Consumer<PlaylistProvider>(
          builder: (context, playlistProvider, child) {
            if (playlistProvider.isLoadingPlaylists) {
              return const Center(child: CircularProgressIndicator());
            }

            if (playlistProvider.playlistsError != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('加载失败: ${playlistProvider.playlistsError}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        playlistProvider.loadUserPlaylists();
                      },
                      child: const Text('重新加载'),
                    ),
                  ],
                ),
              );
            }

            if (playlistProvider.playlists == null ||
                playlistProvider.playlists!.content.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              itemCount: playlistProvider.playlists!.content.length,
              itemBuilder: (context, index) {
                final playlist = playlistProvider.playlists!.content[index];
                return PlaylistCard(
                  playlist: playlist,
                  onTap: () {
                    context.push('/playlists/${playlist.id}');
                  },
                  onEdit: () {
                    _showEditPlaylistDialog(playlist);
                  },
                  onDelete: () {
                    _showDeleteConfirmation(playlist);
                  },
                  onPlay: () {
                    _playPlaylist(playlist);
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePlaylistDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.queue_music, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            '暂无播放列表',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            '创建播放列表来管理您喜欢的播客单集',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _showCreatePlaylistDialog,
            child: const Text('创建播放列表'),
          ),
        ],
      ),
    );
  }

  void _playPlaylist(Playlist playlist) {
    if (playlist.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('播放列表为空')),
      );
      return;
    }

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final episodes = playlist.items.map((item) => item.episode).toList();
    
    playerProvider.playPlaylist(episodes, startIndex: 0);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('开始播放: ${playlist.name}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showCreatePlaylistDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    bool isPublic = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('创建播放列表'),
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
                    final playlist = await playlistProvider.createPlaylist(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      isPublic: isPublic,
                    );

                    if (playlist != null) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('播放列表创建成功')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('创建失败，请重试')),
                      );
                    }
                  },
                  child: const Text('创建'),
                ),
              ],
            );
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('播放列表已删除')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('删除失败，请重试')),
                  );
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
}