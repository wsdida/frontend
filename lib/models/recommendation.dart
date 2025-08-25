// frontend/lib/models/recommendation.dart
import 'package:podcast_frontend/models/podcast.dart';

import 'episode.dart';

class Recommendation {
  final List<Podcast> popularPodcasts;
  final List<Podcast> recommendedPodcasts;
  final List<Episode> latestEpisodes;
  final List<Episode> continueListening;

  Recommendation({
    required this.popularPodcasts,
    required this.recommendedPodcasts,
    required this.latestEpisodes,
    required this.continueListening,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      popularPodcasts: (json['popularPodcasts'] as List)
          .map((item) => Podcast.fromJson(item as Map<String, dynamic>))
          .toList(),
      recommendedPodcasts: (json['recommendedPodcasts'] as List)
          .map((item) => Podcast.fromJson(item as Map<String, dynamic>))
          .toList(),
      latestEpisodes: (json['latestEpisodes'] as List)
          .map((item) => Episode.fromJson(item as Map<String, dynamic>))
          .toList(),
      continueListening: (json['continueListening'] as List)
          .map((item) => Episode.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}