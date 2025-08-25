// frontend/lib/models/search_history.dart
class SearchHistory {
  final int id;
  final int? userId;
  final String keyword;
  final int searchCount;
  final DateTime lastSearched;
  final DateTime createdAt;

  SearchHistory({
    required this.id,
    this.userId,
    required this.keyword,
    required this.searchCount,
    required this.lastSearched,
    required this.createdAt,
  });

  factory SearchHistory.fromJson(Map<String, dynamic> json) {
    return SearchHistory(
      id: json['id'] as int,
      userId: json['userId'] as int?,
      keyword: json['keyword'] as String,
      searchCount: json['searchCount'] as int,
      lastSearched: DateTime.parse(json['lastSearched'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'keyword': keyword,
      'searchCount': searchCount,
      'lastSearched': lastSearched.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}