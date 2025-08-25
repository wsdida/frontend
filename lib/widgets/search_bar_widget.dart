// frontend/lib/widgets/search_bar_widget.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/search_provider.dart';

class SearchBarWidget extends StatefulWidget {
  final VoidCallback? onSearch;
  final bool showSuggestions;

  const SearchBarWidget({
    super.key,
    this.onSearch,
    this.showSuggestions = true,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel();
    _hideSuggestions();
    super.dispose();
  }

  void _onTextChanged() {
    if (!widget.showSuggestions) return;

    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    if (_controller.text.isNotEmpty) {
      // 添加防抖处理
      _debounce(() {
        searchProvider.getSuggestions(_controller.text);
        _showSuggestions();
      }, Duration(milliseconds: 300));
    } else {
      searchProvider.clearSuggestions();
      _hideSuggestions();
    }
  }

  // 防抖函数
  void _debounce(VoidCallback action, Duration delay) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, action);
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && _controller.text.isNotEmpty) {
      _showSuggestions();
    } else {
      // 延迟隐藏，避免点击建议时立即消失
      Future.delayed(Duration(milliseconds: 100), () {
        _hideSuggestions();
      });
    }
  }

  void _showSuggestions() {
    if (_overlayEntry != null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _overlayEntry = _createOverlayEntry();
        Overlay.of(context).insert(_overlayEntry!);
      }
    });
  }

  void _hideSuggestions() {
    _debounceTimer?.cancel();
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          // 点击外部隐藏建议 - 使用 GestureDetector 包裹整个区域
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                // 点击外部时，隐藏建议并清除焦点
                _hideSuggestions();
                FocusScope.of(context).unfocus();
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            left: offset.dx,
            top: offset.dy + size.height + 5,
            width: size.width,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  // 如果没有建议或正在加载，显示相应状态
                  if (searchProvider.isLoadingSuggestions) {
                    return Container(
                      height: 50,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }

                  if (searchProvider.suggestions.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: searchProvider.suggestions.map((suggestion) {
                        return ListTile(
                          title: Text(
                            suggestion,
                            style: const TextStyle(fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          onTap: () {
                            // 设置搜索文本
                            _controller.text = suggestion;
                            // 确保光标位置正确
                            _controller.selection = TextSelection.fromPosition(
                              TextPosition(offset: _controller.text.length),
                            );
                            // 触发搜索
                            widget.onSearch?.call();
                            // 移除焦点以隐藏键盘和建议
                            FocusScope.of(context).unfocus();
                            // 强制刷新搜索框
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              final searchProvider = Provider.of<SearchProvider>(context, listen: false);
                              searchProvider.clearSuggestions();
                            });
                          },
                          horizontalTitleGap: 0,
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _performSearch() {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    if (_controller.text.isNotEmpty) {
      searchProvider.search(keyword: _controller.text);
      widget.onSearch?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        hintText: '搜索播客或单集...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            _controller.clear();
            final searchProvider = Provider.of<SearchProvider>(context, listen: false);
            searchProvider.clearSuggestions();
            _hideSuggestions();
            FocusScope.of(context).unfocus();
          },
        )
            : null,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(25)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      onSubmitted: (value) {
        _performSearch();
        _hideSuggestions();
        FocusScope.of(context).unfocus();
      },
    );
  }
}