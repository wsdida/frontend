// frontend/lib/widgets/custom_app_bar.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../routes/app_routes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false, // 默认显示返回按钮
    this.actions,
    this.onBack,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      leading: showBackButton
          ? IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBack ?? () {
          // 检查是否是Tab导航页面
          final isTabPage = ModalRoute.of(context)?.settings.name == '/';
          
          if (isTabPage) {
            // 如果在Tab页面且当前不在首页Tab，则返回首页Tab
            if (tabIndexNotifier.value != 0) {
              tabIndexNotifier.value = 0;
            } else {
              // 如果已经在首页Tab，则尝试退出应用
              Navigator.maybePop(context);
            }
          } else {
            // 如果不是Tab页面，则正常返回
            Navigator.maybePop(context);
          }
        },
      )
          : null,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: actions,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}