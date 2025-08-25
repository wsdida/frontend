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
  double _dragPosition = 0.0;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, playerProvider, child) {
        if (!playerProvider.hasEpisode || playerProvider.currentEpisode == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('播放器'),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.pop();
                },
              ),
            ),
            body: const Center(
              child: Text('暂无播放内容', style: TextStyle(color: Colors.white)),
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

                // 播放控制（移除底部导航栏）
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
              onPressed: () {
                context.pop();
              },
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
              onPressed: () {
                // 更多选项
                _showMoreOptions(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // 修复：移除底部导航栏，只保留播放控制按钮
  Widget _buildPlaybackControls(PlayerProvider playerProvider, PlayerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: Column(
        children: [
          // 播放控制按钮行（不包含底部导航）
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 播放模式切换按钮
              _buildPlaybackModeButton(playerProvider, state),

              // 上一首
              IconButton(
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                iconSize: 48,
                onPressed: () {
                  // 上一首功能
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('上一首功能待实现')),
                  );
                },
              ),

              // 播放/暂停按钮（加大）
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: IconButton(
                  icon: Icon(
                    state.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.black,
                    size: 40,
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
                icon: const Icon(Icons.skip_next, color: Colors.white),
                iconSize: 48,
                onPressed: () {
                  // 下一首功能
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('下一首功能待实现')),
                  );
                },
              ),

              // 音频设置按钮
              _buildAudioSettingsButton(playerProvider),
            ],
          ),

          const SizedBox(height: 24),

          // 额外的控制按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.repeat, color: Colors.white),
                onPressed: () {
                  // 循环播放
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('循环播放功能待实现')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.shuffle, color: Colors.white),
                onPressed: () {
                  // 随机播放
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('随机播放功能待实现')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.queue_music, color: Colors.white),
                onPressed: () {
                  // 播放列表
                  context.push('/playlists');
                },
              ),
              IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.white),
                onPressed: () {
                  // 收藏
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('收藏功能待实现')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 创建播放模式切换按钮
  Widget _buildPlaybackModeButton(PlayerProvider playerProvider, PlayerState state) {
    // 确定当前模式图标和颜色
    IconData iconData;
    Color iconColor;
    String tooltipText;

    switch (state.repeatMode) {
      case 'off':
        iconData = Icons.shuffle;
        iconColor = Colors.white;
        tooltipText = '随机播放';
        break;
      case 'one':
        iconData = Icons.repeat_one;
        iconColor = Theme.of(context).primaryColor;
        tooltipText = '单曲循环';
        break;
      case 'all':
        iconData = Icons.repeat;
        iconColor = Theme.of(context).primaryColor;
        tooltipText = '列表循环';
        break;
      default:
        iconData = Icons.shuffle;
        iconColor = Colors.white;
        tooltipText = '随机播放';
    }

    return Tooltip(
      message: tooltipText,
      child: IconButton(
        icon: Icon(iconData, color: iconColor),
        iconSize: 32,
        onPressed: () {
          // 切换播放模式
          String nextMode;
          switch (state.repeatMode) {
            case 'off':
              nextMode = 'one';
              break;
            case 'one':
              nextMode = 'all';
              break;
            case 'all':
              nextMode = 'off';
              break;
            default:
              nextMode = 'off';
          }

          playerProvider.setState((state) => state.copyWith(repeatMode: nextMode));

          // 显示切换提示
          String modeName;
          switch (nextMode) {
            case 'off':
              modeName = '随机播放';
              break;
            case 'one':
              modeName = '单曲循环';
              break;
            case 'all':
              modeName = '列表循环';
              break;
            default:
              modeName = '未知模式';
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已切换到 $modeName'),
                duration: const Duration(seconds: 1),
              ),
            );
          }
        },
      ),
    );
  }

  // 创建音频设置按钮
  Widget _buildAudioSettingsButton(PlayerProvider playerProvider) {
    return Tooltip(
      message: '音频设置',
      child: IconButton(
        icon: const Icon(Icons.equalizer, color: Colors.white),
        iconSize: 32,
        onPressed: () {
          // 打开音频设置弹窗
          _showAnimatedAudioSettingsBottomSheet(context, playerProvider);
        },
      ),
    );
  }

  // 从下方弹出音频设置，添加动画效果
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
                  // 拖拽指示器
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[600],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // 标题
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

                  // 音量控制
                  _buildVolumeControl(playerProvider, setState),

                  // 播放速度
                  _buildSpeedControl(playerProvider, setState),

                  // 音质选择
                  _buildQualityControl(playerProvider, setState),

                  // 音效设置
                  _buildEqualizerControl(playerProvider, setState),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 音量控制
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

  // 播放速度控制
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

  // 音质控制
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
              _buildQualityButton(playerProvider, '低音质', false, setState),
              _buildQualityButton(playerProvider, '中音质', false, setState),
              _buildQualityButton(playerProvider, '高音质', true, setState),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQualityButton(PlayerProvider playerProvider, String label, bool isSelected, StateSetter setState) {
    return ElevatedButton(
      onPressed: () {
        // 模拟音质选择逻辑，更新状态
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

  // 音效控制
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
              _buildEqualizerButton(playerProvider, '默认', true, setState),
              _buildEqualizerButton(playerProvider, '音乐', false, setState),
              _buildEqualizerButton(playerProvider, '播客', false, setState),
              _buildEqualizerButton(playerProvider, '电影', false, setState),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEqualizerButton(PlayerProvider playerProvider, String label, bool isSelected, StateSetter setState) {
    return ElevatedButton(
      onPressed: () {
        // 模拟音效选择逻辑，更新状态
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
                onTap: () {
                  Navigator.pop(context);
                },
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
}