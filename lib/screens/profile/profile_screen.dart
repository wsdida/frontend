// frontend/lib/screens/profile/profile_screen.dart
// 移除AppBar的leading

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/profile/profile_header.dart';
import '../../widgets/profile/profile_stats_card.dart';
import '../../widgets/profile/profile_menu_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      profileProvider.refreshAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('个人中心'),
        centerTitle: true,
        /*actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/settings');
            },
          ),
        ],*/
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
          await profileProvider.refreshAll();
        },
        child: ListView(
          children: [
            const ProfileHeader(),
            const ProfileStatsCard(),
            const SizedBox(height: 16),
            _buildFunctionMenu(),
            const SizedBox(height: 24),
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFunctionMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            '我的功能',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ProfileMenuItem(
          icon: Icons.history,
          title: '播放历史',
          subtitle: '查看收听记录',
          onTap: () {
            context.push('/player/history');
          },
        ),

        ProfileMenuItem(
          icon: Icons.subscriptions,
          title: '我的订阅',
          subtitle: '管理订阅的播客',
          onTap: () {
            context.push('/subscriptions');
          },
        ),

        ProfileMenuItem(
          icon: Icons.favorite,
          title: '我的收藏',
          subtitle: '查看收藏的单集',
          onTap: () {
            context.push('/favorites');
          },
        ),

        ProfileMenuItem(
          icon: Icons.queue_music,
          title: '播放列表',
          subtitle: '管理自定义播放列表',
          onTap: () {
            context.push('/playlists');
          },
        ),

        ProfileMenuItem(
          icon: Icons.star,
          title: '会员中心',
          subtitle: '查看会员权益和升级',
          onTap: () {
            context.push('/membership');
          },
        ),

        ProfileMenuItem(
          icon: Icons.settings,
          title: '设置',
          subtitle: '应用设置和偏好',
          onTap: () {
            context.push('/settings');
          },
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _showLogoutDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.white),
            SizedBox(width: 8),
            Text(
              '退出登录',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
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
                Navigator.pop(context);
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                authProvider.logout();
                context.go('/login');
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('退出'),
            ),
          ],
        );
      },
    );
  }
}