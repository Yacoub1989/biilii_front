import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/otp_request.dart';
import '../models/otp_verify_request.dart';
import '../models/auth_response.dart';

class AuthApi {
  final String baseUrl;

  AuthApi({required this.baseUrl});

  Future<void> sendOtp(OtpRequest request) async {
    final url = Uri.parse('$baseUrl/api/auth/request-otp');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erreur envoi OTP: ${response.body}');
    }
  }

  Future<AuthResponse> verifyOtp(OtpVerifyRequest request) async {
    final url = Uri.parse('$baseUrl/api/auth/verify-otp');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erreur vérification OTP: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return AuthResponse.fromJson(data);
  }
}