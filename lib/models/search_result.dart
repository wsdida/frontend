// frontend/lib/models/search_result.dart
class SearchResult<T> {
  final List<T> results;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool first;
  final bool last;
  final dynamic facets; // 改为 dynamic 以避免类型问题

  SearchResult({
    required this.results,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.first,
    required this.last,
    this.facets,
  });

  factory SearchResult.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic) fromJsonT,
      ) {
    List<T> resultsList;
    try {
      resultsList = (json['results'] as List)
          .map((item) => fromJsonT(item))
          .toList();
    } catch (e) {
      resultsList = [];
    }

    return SearchResult<T>(
      results: resultsList,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 0,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 0,
      first: json['first'] as bool? ?? true,
      last: json['last'] as bool? ?? true,
      facets: json['facets'], // 保持为 dynamic
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'pageSize': pageSize,
      'first': first,
      'last': last,
      'facets': facets,
    };
  }
}