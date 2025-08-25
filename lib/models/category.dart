// frontend/lib/models/category.dart
// 确保模型完整

class Category {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? iconUrl;
  final int? parentId;
  final int? sortOrder;
  final bool? isActive;
  final int? podcastCount;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.iconUrl,
    this.parentId,
    this.sortOrder,
    this.isActive,
    this.podcastCount,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      iconUrl: json['iconUrl'] as String?,
      parentId: json['parentId'] as int?,
      sortOrder: json['sortOrder'] as int?,
      isActive: json['isActive'] as bool?,
      podcastCount: json['podcastCount'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'iconUrl': iconUrl,
      'parentId': parentId,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'podcastCount': podcastCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}