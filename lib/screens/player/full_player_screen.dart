import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/player_state.dart';
import '../../providers/player_provider.dart';
import '../../models/episode.dart';

class FullPlayerScreen extends StatefulWidget {
  const FullPlayerScreen({super.key});

  @override
  State<FullPlayerScreen> createState() => _FullPlayerScreenState();
}

class _FullPlayerScreenState extends State<FullPlayerScreen> {
  bool _isDragging = false;
  double _dragPosition = 0.0;
  bool _isPlaylistInitialized = false; // 跟踪播放列表初始化状态

  @override
  void initState() {
    super.initState();
    // 在页面加载后初始化播放列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playerProvider = context.read<PlayerProvider>();
      _initializePlaylistIfNeeded(playerProvider);
    });
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, playerProvider, child) {
        // 显示错误消息并提供重试选项
        if (playerProvider.state.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(playerProvider.state.errorMessage!),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: '重试',
                  onPressed: () {
                    playerProvider.clearErrorMessage();
                    _isPlaylistInitialized = false; // 重置初始化标志
                    _initializePlaylistIfNeeded(playerProvider);
                  },
                ),
              ),
            );
          });
        }

        // 显示加载状态
        if (playerProvider.isLoadingPodcastEpisodes) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('播放器'),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('正在加载播放列表...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          );
        }

        if (!playerProvider.hasEpisode || playerProvider.currentEpisode == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('播放器'),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('暂无播放内容', style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _isPlaylistInitialized = false;
                      _initializePlaylistIfNeeded(playerProvider);
                    },
                    child: const Text('重试加载'),
                  ),
                ],
              ),
            ),
          );
        }

        final episode = playerProvider.currentEpisode!;
        final state = playerProvider.state;

        return Scaffold(
          body: Container(
            color: Colors.black,
            child: Column(
              children: [
                // 顶部控制栏
                _buildTopBar(context),

                // 专辑封面
                _buildAlbumArt(episode),

                // 播放信息
                _buildTrackInfo(episode),

                // 进度控制
                _buildProgressControl(state, playerProvider),

                // 播放控制
                _buildPlaybackControls(playerProvider, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
              onPressed: () => context.pop(),
            ),
            const Text(
              '正在播放',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onPressed: () => _showMoreOptions(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumArt(Episode episode) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: episode.imageUrl != null && episode.imageUrl!.isNotEmpty
                ? ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                episode.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[800],
                    child: const Icon(Icons.music_note, size: 100, color: Colors.white),
                  );
                },
              ),
            )
                : Container(
              color: Colors.grey[800],
              child: const Icon(Icons.music_note, size: 100, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackInfo(Episode episode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            episode.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          if (episode.podcastTitle != null)
            Text(
              episode.podcastTitle!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 8),
          if (episode.description != null)
            Text(
              episode.description!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  Widget _buildProgressControl(PlayerState state, PlayerProvider playerProvider) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white.withOpacity(0.3),
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              trackHeight: 4,
            ),
            child: Slider(
              value: _isDragging ? _dragPosition : state.progress.toDouble(),
              min: 0,
              max: (state.duration ?? 1).toDouble(),
              onChanged: (value) {
                setState(() {
                  _isDragging = true;
                  _dragPosition = value;
                });
              },
              onChangeEnd: (value) {
                setState(() {
                  _isDragging = false;
                });
                playerProvider.seekTo(Duration(seconds: value.toInt()));
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTime(_isDragging ? _dragPosition.toInt() : state.progress),
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              Text(
                _formatTime(state.duration ?? 0),
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final Duration duration = Duration(seconds: seconds);
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(secs)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(secs)}';
    }
  }

  Widget _buildPlayModeButton(PlayerProvider playerProvider, PlayerState state) {
    return IconButton(
      icon: _getPlayModeIcon(state),
      color: _getPlayModeColor(state),
      iconSize: 32,
      onPressed: () => _cyclePlayMode(playerProvider, state),
    );
  }

  Widget _getPlayModeIcon(PlayerState state) {
    if (state.isShuffle) {
      return const Icon(Icons.shuffle);
    }
    switch (state.repeatMode) {
      case 'one':
        return const Icon(Icons.repeat_one);
      case 'all':
        return const Icon(Icons.repeat);
      default:
        return const Icon(Icons.repeat);
    }
  }

  Color _getPlayModeColor(PlayerState state) {
    if (state.isShuffle || state.repeatMode != 'off') {
      return Theme.of(context).primaryColor;
    }
    return Colors.white;
  }

  void _cyclePlayMode(PlayerProvider playerProvider, PlayerState state) {
    if (!state.isShuffle && state.repeatMode == 'off') {
      playerProvider.toggleShuffle();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已开启随机播放'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else if (state.isShuffle && state.repeatMode == 'off') {
      playerProvider.toggleShuffle();
      playerProvider.setRepeatMode('one');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已开启单曲循环'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else if (!state.isShuffle && state.repeatMode == 'one') {
      playerProvider.setRepeatMode('all');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已开启列表循环'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      playerProvider.setRepeatMode('off');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已关闭所有播放模式'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _showAnimatedAudioSettingsBottomSheet(BuildContext context, PlayerProvider playerProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context).overlay!,
        duration: const Duration(milliseconds: 300),
      )..forward(),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[600],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      '音频设置',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildVolumeControl(playerProvider, setState),
                  _buildSpeedControl(playerProvider, setState),
                  _buildQualityControl(playerProvider, setState),
                  _buildEqualizerControl(playerProvider, setState),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildVolumeControl(PlayerProvider playerProvider, StateSetter setState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '音量',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.volume_down, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white.withOpacity(0.3),
                    thumbColor: Colors.white,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: playerProvider.state.volume,
                    min: 0,
                    max: 1,
                    onChanged: (value) {
                      setState(() {});
                      playerProvider.setVolume(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.volume_up, color: Colors.white),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(playerProvider.state.volume * 100).toInt()}%',
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              TextButton(
                onPressed: () {
                  playerProvider.setVolume(0.0);
                  setState(() {});
                },
                child: const Text('静音', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedControl(PlayerProvider playerProvider, StateSetter setState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '播放速度',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSpeedButton(playerProvider, 0.5, '0.5x', setState),
              _buildSpeedButton(playerProvider, 0.75, '0.75x', setState),
              _buildSpeedButton(playerProvider, 1.0, '1.0x', setState),
              _buildSpeedButton(playerProvider, 1.25, '1.25x', setState),
              _buildSpeedButton(playerProvider, 1.5, '1.5x', setState),
              _buildSpeedButton(playerProvider, 2.0, '2.0x', setState),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedButton(PlayerProvider playerProvider, double speed, String label, StateSetter setState) {
    final isSelected = playerProvider.state.speed == speed;
    return ElevatedButton(
      onPressed: () {
        playerProvider.setSpeed(speed);
        setState(() {});
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Theme.of(context).primaryColor : Colors.grey[800],
        foregroundColor: isSelected ? Colors.white : Colors.white,
        minimumSize: const Size(50, 36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildQualityControl(PlayerProvider playerProvider, StateSetter setState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '音质',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQualityButton(playerProvider, '低音质', setState),
              _buildQualityButton(playerProvider, '中音质', setState),
              _buildQualityButton(playerProvider, '高音质', setState),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQualityButton(PlayerProvider playerProvider, String label, StateSetter setState) {
    return ElevatedButton(
      onPressed: () {
        playerProvider.setState((state) => state.copyWith(quality: label));
        setState(() {});
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('已选择 $label')),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: playerProvider.state.quality == label ? Theme.of(context).primaryColor : Colors.grey[800],
        foregroundColor: playerProvider.state.quality == label ? Colors.white : Colors.white,
        minimumSize: const Size(80, 36),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildEqualizerControl(PlayerProvider playerProvider, StateSetter setState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '音效',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildEqualizerButton(playerProvider, '默认', setState),
              _buildEqualizerButton(playerProvider, '音乐', setState),
              _buildEqualizerButton(playerProvider, '播客', setState),
              _buildEqualizerButton(playerProvider, '电影', setState),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEqualizerButton(PlayerProvider playerProvider, String label, StateSetter setState) {
    return ElevatedButton(
      onPressed: () {
        playerProvider.setState((state) => state.copyWith(equalizer: label));
        setState(() {});
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('已选择 $label 音效')),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: playerProvider.state.equalizer == label ? Theme.of(context).primaryColor : Colors.grey[800],
        foregroundColor: playerProvider.state.equalizer == label ? Colors.white : Colors.white,
        minimumSize: const Size(60, 36),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.timer, color: Colors.white),
                title: const Text('睡眠定时', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _showSleepTimerDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.download, color: Colors.white),
                title: const Text('下载单集', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('下载功能待实现')),
                  );
                },
              ),
              const Divider(color: Colors.grey),
              ListTile(
                leading: const Icon(Icons.close, color: Colors.red),
                title: const Text('关闭', style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('睡眠定时', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('15分钟', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已设置15分钟睡眠定时')),
                  );
                },
              ),
              ListTile(
                title: const Text('30分钟', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已设置30分钟睡眠定时')),
                  );
                },
              ),
              ListTile(
                title: const Text('45分钟', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已设置45分钟睡眠定时')),
                  );
                },
              ),
              ListTile(
                title: const Text('60分钟', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已设置60分钟睡眠定时')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlaylistBottomSheet(BuildContext context, PlayerProvider playerProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                playerProvider.state.currentEpisode?.podcastTitle ?? '播客剧集',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${playerProvider.currentPodcastEpisodes.length} 个剧集',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, thickness: 1),
                  Flexible(
                    child: Consumer<PlayerProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoadingPodcastEpisodes) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (provider.currentPodcastEpisodes.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                '暂无剧集',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: provider.currentPodcastEpisodes.length,
                          itemBuilder: (context, index) {
                            final episode = provider.currentPodcastEpisodes[index];
                            final isCurrent = provider.state.episodeId == episode.id;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey[100],
                                ),
                                child: episode.imageUrl != null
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
                                style: TextStyle(
                                  color: isCurrent ? Theme.of(context).primaryColor : Colors.black,
                                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                episode.description ?? '',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: isCurrent
                                  ? const Icon(Icons.play_arrow, color: Colors.blue, size: 20)
                                  : null,
                              onTap: () {
                                playerProvider.playEpisodeFromPodcast(episode);
                                Navigator.pop(context);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _initializePlaylistIfNeeded(PlayerProvider playerProvider) async {
    if (_isPlaylistInitialized) return; // 避免重复初始化

    try {
      if (playerProvider.currentEpisode != null) {
        _isPlaylistInitialized = true; // 标记初始化开始
        final currentEpisode = playerProvider.currentEpisode!;

        // 设置加载状态
        playerProvider.setState((state) => state.copyWith(errorMessage: null));
        await playerProvider.loadCurrentPodcastEpisodes();

        if (playerProvider.currentPodcastEpisodes.isNotEmpty) {
          // 查找当前剧集在列表中的索引
          int currentIndex = playerProvider.currentPodcastEpisodes
              .indexWhere((episode) => episode.id == currentEpisode.id);

          if (currentIndex == -1) {
            // 如果未找到当前剧集，添加到列表开头
            final episodes = [currentEpisode, ...playerProvider.currentPodcastEpisodes];
            playerProvider.setPlaylist(episodes, 0);
          } else {
            // 使用加载的剧集列表，并设置当前播放索引
            playerProvider.setPlaylist(playerProvider.currentPodcastEpisodes, currentIndex);
          }
        } else {
          // 如果无法加载剧集，创建只包含当前剧集的播放列表
          playerProvider.initializeSingleEpisodePlaylist(currentEpisode);
        }

        // 初始化完成后，自动播放当前剧集
        if (playerProvider.hasEpisode && !playerProvider.state.isPlaying) {
          await playerProvider.play();
        }
      } else {
        playerProvider.setState((state) => state.copyWith(errorMessage: '无当前剧集'));
      }
    } catch (e) {
      playerProvider.setState((state) => state.copyWith(errorMessage: '初始化播放列表失败: $e'));
    }
    // 移除 notifyListeners()，通过 playerProvider.setState 触发
  }

  Widget _buildPlaybackControls(PlayerProvider playerProvider, PlayerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 播放模式按钮
              _buildPlayModeButton(playerProvider, state),

              // 上一首
              IconButton(
                icon: Icon(
                  Icons.skip_previous,
                  color: (state.hasPrevious || state.repeatMode == 'all' || state.isShuffle)
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                ),
                iconSize: 40,
                onPressed: (state.hasPrevious || state.repeatMode == 'all' || state.isShuffle) &&
                    !playerProvider.isLoadingPodcastEpisodes
                    ? () {
                  playerProvider.playPrevious();
                  debugPrint('Pressed previous button');
                }
                    : null,
                tooltip: state.hasPrevious || state.repeatMode == 'all' || state.isShuffle
                    ? '上一首'
                    : '无上一首',
              ),

              // 播放/暂停按钮
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: IconButton(
                  icon: Icon(
                    state.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.black,
                    size: 32,
                  ),
                  onPressed: () {
                    if (state.isPlaying) {
                      playerProvider.pause();
                    } else {
                      playerProvider.play();
                    }
                  },
                ),
              ),

              // 下一首
              IconButton(
                icon: Icon(
                  Icons.skip_next,
                  color: (state.hasNext || state.repeatMode == 'all' || state.isShuffle)
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                ),
                iconSize: 40,
                onPressed: (state.hasNext || state.repeatMode == 'all' || state.isShuffle) &&
                    !playerProvider.isLoadingPodcastEpisodes
                    ? () {
                  playerProvider.playNext();
                  debugPrint('Pressed next button');
                }
                    : null,
                tooltip: state.hasNext || state.repeatMode == 'all' || state.isShuffle
                    ? '下一首'
                    : '无下一首',
              ),

              // 播放列表按钮
              IconButton(
                icon: const Icon(Icons.queue_music, color: Colors.white),
                iconSize: 32,
                onPressed: () => _showPlaylistBottomSheet(context, playerProvider),
              ),

              // 音频设置按钮
              IconButton(
                icon: const Icon(Icons.equalizer, color: Colors.white),
                iconSize: 32,
                onPressed: () => _showAnimatedAudioSettingsBottomSheet(context, playerProvider),
              ),
            ],
          ),
        ],
      ),
    );
  }

}