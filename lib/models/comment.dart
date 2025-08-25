// frontend/lib/models/comment.dart
import 'user.dart';

class Comment {
  final int id;
  final int userId;
  final User user;
  final int episodeId;
  final int? parentId;
  final String content;
  final bool isApproved;
  final int likesCount;
  final List<Comment> replies;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.userId,
    required this.user,
    required this.episodeId,
    this.parentId,
    required this.content,
    required this.isApproved,
    required this.likesCount,
    required this.replies,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      userId: json['userId'] as int,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      episodeId: json['episodeId'] as int,
      parentId: json['parentId'] as int?,
      content: json['content'] as String,
      isApproved: json['isApproved'] as bool? ?? true,
      likesCount: json['likesCount'] as int? ?? 0,
      replies: (json['replies'] as List?)
          ?.map((item) => Comment.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'user': user.toJson(),
      'episodeId': episodeId,
      'parentId': parentId,
      'content': content,
      'isApproved': isApproved,
      'likesCount': likesCount,
      'replies': replies.map((reply) => reply.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}