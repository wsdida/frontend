// frontend/lib/models/search_facets.dart
class SearchFacets {
  final List<CategoryFacet> categories;
  final List<TypeFacet> types;

  SearchFacets({
    required this.categories,
    required this.types,
  });

  factory SearchFacets.fromJson(Map<String, dynamic> json) {
    return SearchFacets(
      categories: (json['categories'] as List)
          .map((item) => CategoryFacet.fromJson(item as Map<String, dynamic>))
          .toList(),
      types: (json['types'] as List)
          .map((item) => TypeFacet.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categories': categories.map((e) => e.toJson()).toList(),
      'types': types.map((e) => e.toJson()).toList(),
    };
  }
}

class CategoryFacet {
  final int id;
  final String name;
  final int count;

  CategoryFacet({
    required this.id,
    required this.name,
    required this.count,
  });

  factory CategoryFacet.fromJson(Map<String, dynamic> json) {
    return CategoryFacet(
      id: json['id'] as int,
      name: json['name'] as String,
      count: json['count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'count': count,
    };
  }
}

class TypeFacet {
  final String type;
  final int count;

  TypeFacet({
    required this.type,
    required this.count,
  });

  factory TypeFacet.fromJson(Map<String, dynamic> json) {
    return TypeFacet(
      type: json['type'] as String,
      count: json['count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'count': count,
    };
  }
}