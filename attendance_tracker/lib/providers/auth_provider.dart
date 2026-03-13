import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String _errorMsg = '';

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String get errorMsg => _errorMsg;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMsg = '';
    notifyListeners();

    final result = await AuthService().login(email, password);

    if (result != null) {
      _user = result;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result.token);
      await prefs.setString('role', result.role);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMsg = 'Invalid email or password!';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}