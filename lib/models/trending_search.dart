// frontend/lib/models/trending_search.dart
class TrendingSearch {
  final String keyword;
  final int searchCount;
  final int rank;

  TrendingSearch({
    required this.keyword,
    required this.searchCount,
    required this.rank,
  });

  factory TrendingSearch.fromJson(Map<String, dynamic> json) {
    return TrendingSearch(
      keyword: json['keyword'] as String,
      searchCount: json['searchCount'] as int,
      rank: json['rank'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'keyword': keyword,
      'searchCount': searchCount,
      'rank': rank,
    };
  }
}