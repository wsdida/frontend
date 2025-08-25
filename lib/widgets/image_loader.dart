// frontend/lib/widgets/image_loader.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageLoader extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? placeholderColor;
  final Color? errorColor;
  final bool useDirectLoad;

  const ImageLoader({
    super.key,
    this.imageUrl,
    required this.width,
    required this.height,
    required this.fit,
    this.borderRadius,
    this.placeholderColor,
    this.errorColor,
    this.useDirectLoad = false,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty || !_isValidImageUrl(imageUrl!)) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: errorColor ?? Colors.grey[200],
          borderRadius: borderRadius,
        ),
        child: const Icon(Icons.podcasts, size: 40, color: Colors.grey),
      );
    }

    final headers = {
      'Accept': 'image/*',
      "Origin": "http://localhost",
      'Range': 'bytes=0-', // 强制完整请求，绕过 206
    };

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: useDirectLoad
          ? Image.network(
        imageUrl!,
        width: width,
        height: height,
        fit: fit,
        headers: headers,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('ImageLoader 错误: $imageUrl, 错误: $error, 堆栈: $stackTrace');
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: errorColor ?? Colors.grey[200],
              borderRadius: borderRadius,
            ),
            child: const Icon(Icons.error, color: Colors.red),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: placeholderColor ?? Colors.grey[300],
              borderRadius: borderRadius,
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        },
      )
          : CachedNetworkImage(
        imageUrl: imageUrl!,
        width: width,
        height: height,
        fit: fit,
        httpHeaders: headers,
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: placeholderColor ?? Colors.grey[300],
            borderRadius: borderRadius,
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) {
          debugPrint('CachedNetworkImage 错误: $url, 错误: $error');
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: errorColor ?? Colors.grey[200],
              borderRadius: borderRadius,
            ),
            child: const Icon(Icons.error, color: Colors.red),
          );
        },
      ),
    );
  }

  bool _isValidImageUrl(String url) {
    try {
      final trimmedUrl = url.trim();
      if (trimmedUrl.isEmpty) return false;
      final uri = Uri.parse(trimmedUrl);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      debugPrint('URL 验证失败: $url, 错误: $e');
      return false;
    }
  }
}