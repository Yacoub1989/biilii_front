class AuthResponse {
  final String token;
  final String? refreshToken;
  final String? role;

  AuthResponse({
    required this.token,
    this.refreshToken,
    this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      refreshToken: json['refreshToken'],
      role: json['role'],
    );
  }
}