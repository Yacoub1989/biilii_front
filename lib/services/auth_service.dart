import '../core/network/dio_client.dart';
import '../models/auth_response_model.dart';

class AuthService {
  final DioClient _dioClient = DioClient();

  Future<AuthResponseModel> login({
    required String phone,
    required String password,
  }) async {
    final dio = await _dioClient.getDio();

    final response = await dio.post(
      '/api/auth/login',
      data: {
        'phone': phone,
        'password': password,
      },
    );

    return AuthResponseModel.fromJson(response.data);
  }

  Future<AuthResponseModel> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    String preferredLanguage = 'fr',
  }) async {
    final dio = await _dioClient.getDio();

    final response = await dio.post(
      '/api/auth/register',
      data: {
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'password': password,
        'preferredLanguage': preferredLanguage,
      },
    );

    return AuthResponseModel.fromJson(response.data);
  }
}