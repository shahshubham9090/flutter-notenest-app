import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userNameKey = 'userName';
  static const String _userEmailKey = 'userEmail';

  bool _loginPasswordVisible = false;
  bool _signupPasswordVisible = false;
  bool _signupConfirmPasswordVisible = false;
  bool _isLoggedIn = false;
  String? _userName;
  String? _userEmail;
  Future<void>? _initFuture;

  // Getters
  bool get loginPasswordVisible => _loginPasswordVisible;
  bool get signupPasswordVisible => _signupPasswordVisible;
  bool get signupConfirmPasswordVisible => _signupConfirmPasswordVisible;
  bool get isLoggedIn => _isLoggedIn;
  String? get userName => _userName;
  String? get userEmail => _userEmail;

  Future<void> initialize() {
    return _initFuture ??= _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    _userName = prefs.getString(_userNameKey);
    _userEmail = prefs.getString(_userEmailKey);
    notifyListeners();
  }

  Future<void> login({required String email}) async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = true;
    _userEmail = email.trim();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userEmailKey, _userEmail!);
    notifyListeners();
  }

  Future<void> signup({required String name, required String email}) async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = true;
    _userName = name.trim();
    _userEmail = email.trim();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userNameKey, _userName!);
    await prefs.setString(_userEmailKey, _userEmail!);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = false;
    await prefs.setBool(_isLoggedInKey, false);
    notifyListeners();
  }

  void toggleLoginPasswordVisibility() {
    _loginPasswordVisible = !_loginPasswordVisible;
    notifyListeners();
  }

  void toggleSignupPasswordVisibility() {
    _signupPasswordVisible = !_signupPasswordVisible;
    notifyListeners();
  }

  void toggleSignupConfirmPasswordVisibility() {
    _signupConfirmPasswordVisible = !_signupConfirmPasswordVisible;
    notifyListeners();
  }

  // Validators
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!value.contains(RegExp(r'[A-Za-z]'))) {
      return 'Password must contain at least one letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }
}
