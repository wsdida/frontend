// frontend/lib/widgets/favorite_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/interaction_provider.dart';

class FavoriteButton extends StatelessWidget {
  final int episodeId;
  final bool isFavorite;
  final VoidCallback? onFavoriteChanged;

  const FavoriteButton({
    super.key,
    required this.episodeId,
    required this.isFavorite,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final interactionProvider = Provider.of<InteractionProvider>(context);

    return IconButton(
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : Colors.grey,
      ),
      onPressed: () async {
        try {
          if (isFavorite) {
            await interactionProvider.removeFavorite(episodeId);
          } else {
            await interactionProvider.addFavorite(episodeId);
          }
          onFavoriteChanged?.call();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString())),
            );
          }
        }
      },
    );
  }
}