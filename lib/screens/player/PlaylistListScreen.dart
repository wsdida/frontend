// frontend/lib/screens/player/playlist_list_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/custom_app_bar.dart';

class PlaylistListScreen extends StatelessWidget {
  const PlaylistListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '播放列表',
        showBackButton: true,
      ),
      body: const Center(
        child: Text('播放列表功能开发中...'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 创建新播放列表
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}