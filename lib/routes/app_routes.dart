// frontend/lib/routes/app_routes.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/show_mini_player_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/discover/discover_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/player/PlaylistListScreen.dart';
import '../screens/player/full_player_screen.dart';
import '../screens/subscription/subscription_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/podcast/podcast_detail_screen.dart';
import '../screens/podcast/podcast_list_screen.dart';
import '../screens/player/play_history_screen.dart';
import '../screens/interaction/favorite_list_screen.dart';
import '../screens/membership/membership_screen.dart';
import '../screens/playlist/playlist_detail_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/mini_player.dart'; // 添加导入
// 创建全局的Tab索引控制器
final ValueNotifier<int> tabIndexNotifier = ValueNotifier<int>(0);

class AppRoutes {
  static final GoRouter router = GoRouter(
    routes: [
      // 主页路由（使用Tab导航）
      GoRoute(
        path: '/',
        builder: (context, state) => const MainTabNavigator(),
      ),

      // 认证路由
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // 主要功能路由
      GoRoute(
        path: '/discover',
        builder: (context, state) {
          // 检查是否有查询参数
          final showBackButton = state.uri.queryParameters['showBackButton'] != 'false';
          return DiscoverScreen(showBackButton: showBackButton);
        },
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/podcast/:id',
        builder: (context, state) => PodcastDetailScreen(
          podcastId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/category/:id',
        builder: (context, state) => PodcastListScreen(
          categoryId: state.pathParameters['id'],
          title: '分类播客',
        ),
      ),
      GoRoute(
        path: '/podcasts',
        builder: (context, state) => const PodcastListScreen(),
      ),

      // 用户功能路由
      GoRoute(
        path: '/player/history',
        builder: (context, state) => const PlayHistoryScreen(),
      ),
      GoRoute(
        path: '/playlists',
        builder: (context, state) => const PlaylistListScreen(),
      ),
      // 添加播放列表详情路由
      GoRoute(
        path: '/playlists/:id',
        builder: (context, state) => PlaylistDetailScreen(
          playlistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/subscriptions',
        builder: (context, state) => const SubscriptionListScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoriteListScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/membership',
        builder: (context, state) => const MembershipScreen(),
      ),  // 播放器路由
      GoRoute(
        path: '/player', // 完整播放器页面
        builder: (context, state) => const FullPlayerScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const Placeholder(child: Center(child: Text('设置页面'))),
      ),
    ],
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isAuthenticated;
      final currentPath = state.fullPath;

      // 如果访问根路径 '/' 且未认证，则重定向到登录页
      if (currentPath == '/' && !isLoggedIn) {
        return '/login';
      }

      // 如果已认证且试图访问登录页，则重定向到首页
      if ((currentPath == '/login' || currentPath == '/register') && isLoggedIn) {
        return '/';
      }

      return null;
    },
    initialLocation: '/login',
  );
}

class MainTabNavigator extends StatefulWidget {
  const MainTabNavigator({super.key});

  @override
  State<MainTabNavigator> createState() => _MainTabNavigatorState();
}

class _MainTabNavigatorState extends State<MainTabNavigator> {
  final List<Widget> _pages = [
    const HomeScreen(),
    const DiscoverScreen(),
    const SubscriptionListScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndexNotifier,
      builder: (context, currentIndex, child) {
        return PopScope(
          canPop: currentIndex == 0,
          onPopInvoked: (bool didPop) {
            if (!didPop && currentIndex != 0) {
              tabIndexNotifier.value = 0;
            }
          },
          child: Scaffold(
            body: Column(
              children: [
                // 主要内容
                Expanded(
                  child: IndexedStack(
                    index: currentIndex,
                    children: _pages,
                  ),
                ),

                // 迷你播放器（可隐藏）
                Consumer<ShowMiniPlayerProvider>(
                  builder: (context, showMiniPlayerProvider, child) {
                    return AnimatedContainer(
                      height: showMiniPlayerProvider.show ? 60 : 0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: showMiniPlayerProvider.show ? const MiniPlayer() : null,
                    );
                  },
                ),
              ],
            ),
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: currentIndex,
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor: Colors.grey,
              onTap: (index) {
                tabIndexNotifier.value = index;
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: '首页',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.explore),
                  label: '发现',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.subscriptions),
                  label: '订阅',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

