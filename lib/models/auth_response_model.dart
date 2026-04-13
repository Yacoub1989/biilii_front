class AuthResponseModel {
  final String token;
  final int userId;
  final String fullName;
  final String phone;
  final String role;

  AuthResponseModel({
    required this.token,
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.role,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? 0,
      fullName: json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
    );
  }
}