import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../screens/auth/login_screen.dart';
import '../constants/app_constants.dart';
import '../navigation/app_navigator.dart';
import '../storage/auth_storage.dart';

class DioClient {
  final AuthStorage _authStorage = AuthStorage();
  static bool _isRedirectingToLogin = false;

  Future<Dio> getDio() async {
    final token = await _authStorage.getToken();

    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Temporary debug logs to inspect API behavior on device.
          print(
            '[DIO][REQ] ${options.method} ${options.baseUrl}${options.path} '
            'query=${options.queryParameters} data=${options.data}',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          final data = response.data;
          final summary = data is List
              ? 'list(${data.length})'
              : data is Map
                  ? 'map(${data.keys.join(",")})'
                  : data.toString();
          print(
            '[DIO][RES] ${response.statusCode} ${response.requestOptions.path} $summary',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          print(
            '[DIO][ERR] ${error.response?.statusCode} ${error.requestOptions.path} '
            '${error.message} data=${error.response?.data}',
          );
          _handleAuthError(error);
          handler.next(error);
        },
      ),
    );

    return dio;
  }

  void _handleAuthError(DioException error) {
    final statusCode = error.response?.statusCode;
    final path = error.requestOptions.path;
    final isAuthEndpoint = path.contains('/api/auth/');
    final hasAuthHeader = error.requestOptions.headers['Authorization'] != null;

    if (statusCode == 401 &&
        hasAuthHeader &&
        !isAuthEndpoint &&
        !_isRedirectingToLogin) {
      _isRedirectingToLogin = true;

      _authStorage.clearToken().whenComplete(() {
        final navigator = appNavigatorKey.currentState;
        final context = appNavigatorKey.currentContext;

        navigator?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );

        if (context != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session expirée. Merci de vous reconnecter.'),
            ),
          );
        }

        Future<void>.delayed(const Duration(milliseconds: 300), () {
          _isRedirectingToLogin = false;
        });
      });
    }
  }
}
