// frontend/lib/services/playlist_service.dart
import 'package:dio/dio.dart';
import '../models/playlist.dart';
import '../models/playlist_item.dart';
import '../models/pagination.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class PlaylistService {
  final ApiService _apiService;

  PlaylistService(this._apiService);

  Future<Pagination<Playlist>> getUserPlaylists({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/playlists', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Playlist.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取播放列表失败');
    }
  }

  Future<Playlist> createPlaylist({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    try {
      final response = await NetworkUtils.post('/playlists', data: {
        'name': name,
        'description': description,
        'isPublic': isPublic,
      });
      return Playlist.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '创建播放列表失败');
    }
  }

  Future<Playlist> getPlaylist(int id) async {
    try {
      final response = await NetworkUtils.get('/playlists/$id');
      return Playlist.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取播放列表详情失败');
    }
  }

  Future<Playlist> updatePlaylist({
    required int id,
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    try {
      final response = await NetworkUtils.put('/playlists/$id', data: {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (isPublic != null) 'isPublic': isPublic,
      });
      return Playlist.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '更新播放列表失败');
    }
  }

  Future<void> deletePlaylist(int id) async {
    try {
      await NetworkUtils.delete('/playlists/$id');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '删除播放列表失败');
    }
  }

  Future<PlaylistItem> addEpisode({
    required int playlistId,
    required int episodeId,
  }) async {
    try {
      final response = await NetworkUtils.post('/playlists/$playlistId/episodes', data: {
        'episodeId': episodeId,
      });
      return PlaylistItem.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '添加单集失败');
    }
  }

  Future<void> removeEpisode({
    required int playlistId,
    required int episodeId,
  }) async {
    try {
      await NetworkUtils.delete('/playlists/$playlistId/episodes/$episodeId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '移除单集失败');
    }
  }
}