// frontend/lib/providers/playlist_provider.dart
import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../models/playlist_item.dart';
import '../models/pagination.dart';
import '../services/playlist_service.dart';
import '../services/api_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final PlaylistService _playlistService;

  // 播放列表状态
  Pagination<Playlist>? _playlists;
  bool _isLoadingPlaylists = false;
  String? _playlistsError;

  // 当前播放列表
  Playlist? _currentPlaylist;
  bool _isLoadingPlaylist = false;
  String? _playlistError;

  // 创建播放列表状态
  bool _isCreating = false;
  String? _createError;

  // 更新播放列表状态
  bool _isUpdating = false;
  String? _updateError;

  PlaylistProvider() : _playlistService = PlaylistService(ApiService());

  // Getters
  Pagination<Playlist>? get playlists => _playlists;
  bool get isLoadingPlaylists => _isLoadingPlaylists;
  String? get playlistsError => _playlistsError;

  Playlist? get currentPlaylist => _currentPlaylist;
  bool get isLoadingPlaylist => _isLoadingPlaylist;
  String? get playlistError => _playlistError;

  bool get isCreating => _isCreating;
  String? get createError => _createError;

  bool get isUpdating => _isUpdating;
  String? get updateError => _updateError;

  // 加载用户播放列表
  Future<void> loadUserPlaylists({int page = 0, int size = 20}) async {
    if (_isLoadingPlaylists) return;

    _isLoadingPlaylists = true;
    _playlistsError = null;
    notifyListeners();

    try {
      final result = await _playlistService.getUserPlaylists(
        page: page,
        size: size,
      );
      _playlists = result;
    } catch (e) {
      _playlistsError = e.toString();
      debugPrint('加载播放列表失败: $e');
    } finally {
      _isLoadingPlaylists = false;
      notifyListeners();
    }
  }

  // 创建播放列表
  Future<Playlist?> createPlaylist({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    if (_isCreating) return null;

    _isCreating = true;
    _createError = null;
    notifyListeners();

    try {
      final playlist = await _playlistService.createPlaylist(
        name: name,
        description: description,
        isPublic: isPublic,
      );

      // 刷新播放列表列表
      await loadUserPlaylists();

      return playlist;
    } catch (e) {
      _createError = e.toString();
      debugPrint('创建播放列表失败: $e');
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // 获取播放列表详情
  Future<void> loadPlaylist(int id) async {
    if (_isLoadingPlaylist) return;

    _isLoadingPlaylist = true;
    _playlistError = null;
    notifyListeners();

    try {
      final playlist = await _playlistService.getPlaylist(id);
      _currentPlaylist = playlist;
    } catch (e) {
      _playlistError = e.toString();
      debugPrint('加载播放列表详情失败: $e');
    } finally {
      _isLoadingPlaylist = false;
      notifyListeners();
    }
  }

  // 更新播放列表
  Future<Playlist?> updatePlaylist({
    required int id,
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    if (_isUpdating) return null;

    _isUpdating = true;
    _updateError = null;
    notifyListeners();

    try {
      final playlist = await _playlistService.updatePlaylist(
        id: id,
        name: name,
        description: description,
        isPublic: isPublic,
      );

      // 更新当前播放列表
      if (_currentPlaylist != null && _currentPlaylist!.id == id) {
        _currentPlaylist = playlist;
      }

      // 刷新播放列表列表
      await loadUserPlaylists();

      return playlist;
    } catch (e) {
      _updateError = e.toString();
      debugPrint('更新播放列表失败: $e');
      return null;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // 删除播放列表
  Future<bool> deletePlaylist(int id) async {
    try {
      await _playlistService.deletePlaylist(id);

      // 从列表中移除
      if (_playlists != null) {
        _playlists = Pagination<Playlist>(
          content: _playlists!.content.where((p) => p.id != id).toList(),
          page: _playlists!.page,
          size: _playlists!.size,
          totalElements: _playlists!.totalElements - 1,
          totalPages: _playlists!.totalPages,
          first: _playlists!.first,
          last: _playlists!.last,
        );
      }

      // 清除当前播放列表（如果正在查看被删除的）
      if (_currentPlaylist != null && _currentPlaylist!.id == id) {
        _currentPlaylist = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('删除播放列表失败: $e');
      return false;
    }
  }

  // 添加单集到播放列表
  Future<PlaylistItem?> addEpisode({
    required int playlistId,
    required int episodeId,
  }) async {
    try {
      final item = await _playlistService.addEpisode(
        playlistId: playlistId,
        episodeId: episodeId,
      );

      // 更新播放列表详情
      if (_currentPlaylist != null && _currentPlaylist!.id == playlistId) {
        _currentPlaylist = Playlist(
          id: _currentPlaylist!.id,
          userId: _currentPlaylist!.userId,
          name: _currentPlaylist!.name,
          description: _currentPlaylist!.description,
          isPublic: _currentPlaylist!.isPublic,
          playCount: _currentPlaylist!.playCount,
          itemsCount: _currentPlaylist!.itemsCount + 1,
          items: [..._currentPlaylist!.items, item],
          createdAt: _currentPlaylist!.createdAt,
          updatedAt: _currentPlaylist!.updatedAt,
        );
      }

      notifyListeners();
      return item;
    } catch (e) {
      debugPrint('添加单集失败: $e');
      return null;
    }
  }

  // 从播放列表移除单集
  Future<bool> removeEpisode({
    required int playlistId,
    required int episodeId,
  }) async {
    try {
      await _playlistService.removeEpisode(
        playlistId: playlistId,
        episodeId: episodeId,
      );

      // 更新播放列表详情
      if (_currentPlaylist != null && _currentPlaylist!.id == playlistId) {
        _currentPlaylist = Playlist(
          id: _currentPlaylist!.id,
          userId: _currentPlaylist!.userId,
          name: _currentPlaylist!.name,
          description: _currentPlaylist!.description,
          isPublic: _currentPlaylist!.isPublic,
          playCount: _currentPlaylist!.playCount,
          itemsCount: _currentPlaylist!.itemsCount - 1,
          items: _currentPlaylist!.items
              .where((item) => item.episode.id != episodeId)
              .toList(),
          createdAt: _currentPlaylist!.createdAt,
          updatedAt: _currentPlaylist!.updatedAt,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('移除单集失败: $e');
      return false;
    }
  }

  // 刷新所有数据
  Future<void> refreshAll() async {
    await loadUserPlaylists();
  }

  // 清除当前播放列表
  void clearCurrentPlaylist() {
    _currentPlaylist = null;
    notifyListeners();
  }
}