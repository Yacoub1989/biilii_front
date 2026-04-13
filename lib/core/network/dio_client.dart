import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../storage/auth_storage.dart';

class DioClient {
  final AuthStorage _authStorage = AuthStorage();

  Future<Dio> getDio() async {
    final token = await _authStorage.getToken();

    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    return dio;
  }
}