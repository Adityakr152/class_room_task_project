import 'package:flutter/material.dart';
import '../core/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  bool isLoading = false;
  String errorMessage = "";
  Map<String, dynamic>? currentUser;

  DatabaseHelper dbHelper = DatabaseHelper();

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();
      return false;
    }

    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      errorMessage = "Password must be at least 6 characters";
      notifyListeners();
      return false;
    }

    if (password != confirmPassword) {
      errorMessage = "Passwords do not match";
      notifyListeners();
      return false;
    }

    try {
      isLoading = true;
      errorMessage = "";
      notifyListeners();

      await dbHelper.registerUser({
        "name": name.trim(),
        "email": email.trim(),
        "password": password.trim(),
        "role": "Teacher",
        "createdAt": DateTime.now().toString(),
      });

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = "Email already exists";
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage = "Email and password required";
      notifyListeners();
      return false;
    }

    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      errorMessage = "Password must be at least 6 characters";
      notifyListeners();
      return false;
    }

    try {
      isLoading = true;
      errorMessage = "";
      notifyListeners();

      var result = await dbHelper.loginUser(email.trim(), password.trim());

      isLoading = false;

      if (result.isNotEmpty) {
        currentUser = result.first;
        notifyListeners();
        return true;
      } else {
        errorMessage = "Invalid email or password";
        notifyListeners();
        return false;
      }
    } catch (e) {
      isLoading = false;
      errorMessage = "Something went wrong";
      notifyListeners();
      return false;
    }
  }
  void clearError() {
    errorMessage = "";
    notifyListeners();
  }
  void logout() {
    currentUser = null;
    errorMessage = "";
    notifyListeners();
  }
}
