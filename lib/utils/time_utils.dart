// frontend/lib/utils/time_utils.dart
class TimeUtils {
  /// 格式化日期时间
  static String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      // 今天
      return '今天 ${_formatTime(dateTime)}';
    } else if (difference.inDays == 1) {
      // 昨天
      return '昨天 ${_formatTime(dateTime)}';
    } else if (difference.inDays < 7) {
      // 本周
      return '${_getWeekday(dateTime)} ${_formatTime(dateTime)}';
    } else {
      // 具体日期
      return '${dateTime.year}-${_twoDigits(dateTime.month)}-${_twoDigits(dateTime.day)}';
    }
  }

  /// 格式化时长（秒）
  static String formatDuration(int seconds) {
    if (seconds < 0) return '00:00';

    final Duration duration = Duration(seconds: seconds);
    return formatDurationFromDuration(duration);
  }

  /// 格式化Duration
  static String formatDurationFromDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  /// 格式化毫秒时长
  static String formatDurationFromMilliseconds(int milliseconds) {
    return formatDuration((milliseconds / 1000).round());
  }

  /// 获取相对时间描述
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}天前';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).round()}个月前';
    } else {
      return '${(difference.inDays / 365).round()}年前';
    }
  }

  /// 格式化时间（HH:mm）
  static String _formatTime(DateTime dateTime) {
    return '${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}';
  }

  /// 获取星期几
  static String _getWeekday(DateTime dateTime) {
    const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return weekdays[dateTime.weekday - 1];
  }

  /// 两位数格式化
  static String _twoDigits(int n) {
    return n.toString().padLeft(2, '0');
  }

  /// 格式化播放进度
  static String formatProgress(int current, int total) {
    return '${formatDuration(current)} / ${formatDuration(total)}';
  }

  /// 将秒数转换为分钟和秒数的描述
  static String secondsToMinutesDescription(int seconds) {
    if (seconds < 60) {
      return '$seconds秒';
    } else {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      if (remainingSeconds == 0) {
        return '$minutes分钟';
      } else {
        return '$minutes分钟$remainingSeconds秒';
      }
    }
  }
}