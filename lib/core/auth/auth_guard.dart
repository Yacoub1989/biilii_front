import 'package:flutter/material.dart';

import '../../core/storage/token_storage.dart';
import '../../services/auth_api.dart';
import '../../screens/auth/phone_login_screen.dart';

class AuthGuard {
  static final TokenStorage _tokenStorage = TokenStorage();

  static Future<void> requireLogin({
    required BuildContext context,
    required Widget destination,
    required AuthApi authApi,
  }) async {
    final isLoggedIn = await _tokenStorage.isLoggedIn();

    if (!context.mounted) return;

    if (isLoggedIn) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => destination),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PhoneLoginScreen(
            authApi: authApi,
            redirectAfterLogin: destination,
          ),
        ),
      );
    }
  }
}