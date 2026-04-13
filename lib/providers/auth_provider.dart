import 'package:flutter/material.dart';
import '../core/storage/auth_storage.dart';
import '../models/auth_response_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final AuthStorage _authStorage = AuthStorage();

  bool isLoading = false;
  bool isLoggedIn = false;
  String? token;
  AuthResponseModel? user;

  Future<void> init() async {
    token = await _authStorage.getToken();
    isLoggedIn = token != null && token!.isNotEmpty;
    notifyListeners();
  }

  Future<bool> login(String phone, String password) async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await _authService.login(phone: phone, password: password);
      token = response.token;
      user = response;

      await _authStorage.saveToken(response.token);

      isLoggedIn = true;
      return true;
    } catch (e) {
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authStorage.clearToken();
    token = null;
    user = null;
    isLoggedIn = false;
    notifyListeners();
  }
}