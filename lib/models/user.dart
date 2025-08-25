class User {
  final int id;
  final String username;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final int memberLevel;
  final bool emailVerified;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.bio,
    required this.memberLevel,
    required this.emailVerified,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      bio: json['bio'] as String?,
      memberLevel: json['memberLevel'] as int? ?? 0,
      emailVerified: json['emailVerified'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'memberLevel': memberLevel,
      'emailVerified': emailVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}