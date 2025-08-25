import 'package:podcast_frontend/models/user.dart';

class AuthResponse {
  final String? token;
  final String? refreshToken;
  final int? expiresIn;
  final User? user;

  AuthResponse({
    this.token,
    this.refreshToken,
    this.expiresIn,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?, // 允许为 null
      expiresIn: json['expiresIn'] as int?,
      user: json['user'] != null ? User.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'refreshToken': refreshToken,
      'expiresIn': expiresIn,
      'user': user?.toJson(),
    };
  }
}