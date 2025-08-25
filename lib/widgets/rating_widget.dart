// frontend/lib/widgets/rating_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rating.dart';
import '../providers/interaction_provider.dart';

class RatingWidget extends StatelessWidget {
  final int podcastId;
  final double averageRating;
  final int ratingCount;
  final Rating? userRating;

  const RatingWidget({
    super.key,
    required this.podcastId,
    required this.averageRating,
    required this.ratingCount,
    this.userRating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, color: Colors.orange, size: 20),
            const SizedBox(width: 4),
            Text(
              averageRating.toStringAsFixed(1),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '($ratingCount 评分)',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildStarRating(averageRating),
        const SizedBox(height: 8),
        if (userRating == null)
          ElevatedButton(
            onPressed: () => _showRatingDialog(context),
            child: const Text('评分'),
          )
        else
          Row(
            children: [
              Text(
                '您的评分: ',
                style: TextStyle(color: Colors.grey[600]),
              ),
              _buildStarRating(userRating!.rating.toDouble()),
              TextButton(
                onPressed: () => _showRatingDialog(context, userRating),
                child: const Text('修改'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStarRating(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star :
          index < rating + 0.5 ? Icons.star_half : Icons.star_border,
          color: Colors.orange,
          size: 16,
        );
      }),
    );
  }

  void _showRatingDialog(BuildContext context, [Rating? existingRating]) {
    final TextEditingController controller = TextEditingController(
      text: existingRating?.review ?? '',
    );
    int selectedRating = existingRating?.rating ?? 0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(existingRating == null ? '评分' : '修改评分'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.orange,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedRating = index + 1;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: '写下您的评价...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: selectedRating > 0
                      ? () async {
                    try {
                      final interactionProvider =
                      Provider.of<InteractionProvider>(context, listen: false);

                      await interactionProvider.submitRating(
                        podcastId: podcastId,
                        rating: selectedRating,
                        review: controller.text,
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('评分成功')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('评分失败: ${e.toString()}')),
                        );
                      }
                    }
                  }
                      : null,
                  child: const Text('提交'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}