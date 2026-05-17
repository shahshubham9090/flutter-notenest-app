import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _loginPasswordVisible = false;
  bool _signupPasswordVisible = false;
  bool _signupConfirmPasswordVisible = false;

  // Getters
  bool get loginPasswordVisible => _loginPasswordVisible;
  bool get signupPasswordVisible => _signupPasswordVisible;
  bool get signupConfirmPasswordVisible => _signupConfirmPasswordVisible;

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
