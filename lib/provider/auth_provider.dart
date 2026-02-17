import 'package:flutter/material.dart';
import '../core/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  bool isLoading = false;   // true = loading spinner dikhao
  String errorMessage = "";   // Error text store karo
  Map<String, dynamic>? currentUser;   //Login ke baad user ka data ? = null bhi ho sakta hai

  DatabaseHelper dbHelper = DatabaseHelper(); // DB functions use karne ke liye
///Register function
  Future<bool> register({
    required String name,  // required = zaroor dena hoga
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (name.isEmpty ||  // Koi field khaali toh nahi?
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();// UI ko batao error aaya
      return false;
    }
    // Email sahi format mein hai?
    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }
    // Password 6 characters se kam toh nahi?
    if (password.length < 6) {
      errorMessage = "Password must be at least 6 characters";
      notifyListeners();
      return false;
    }
// Dono passwords same hain?
    if (password != confirmPassword) {
      errorMessage = "Passwords do not match";
      notifyListeners();
      return false;
    }
//Database mein save karo:
    try {
      isLoading = true;  // Spinner start
      errorMessage = "";   // Purana error saaf
      notifyListeners();  // UI update

      await dbHelper.registerUser({
        "name": name.trim(),  // trim() = aage peeche spaces hata
        "email": email.trim(),
        "password": password.trim(),
        "role": "Teacher",
        "createdAt": DateTime.now().toString(),// Abhi ka time
      });

      isLoading = false;// Spinner band
      notifyListeners();
      return true;
    } catch (e) {
      // Kuch galat hua — mostly email already exist karta hai
      isLoading = false;
      errorMessage = "Email already exists";
      notifyListeners();
      return false;
    }
  }
///Login Function
  Future<bool> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {//khali filds
      errorMessage = "Email and password required";
      notifyListeners();
      return false;
    }
    // Valid email?
    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }
    // Password length?

    if (password.length < 6) {
      errorMessage = "Password must be at least 6 characters";
      notifyListeners();
      return false;
    }
///Database se check karo:
    try {
      isLoading = true;
      errorMessage = "";
      notifyListeners();
// DB mein email + password match karo
      var result = await dbHelper.loginUser(email.trim(), password.trim());

      isLoading = false;

      if (result.isNotEmpty) { // User mila! Data save karo
        currentUser = result.first;// Pehla result lo
        notifyListeners();
        return true; //login success
      } else {
        errorMessage = "Invalid email or password";//users nahi milega tu error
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
  // Error message saaf karo
  void clearError() {
    errorMessage = "";
    notifyListeners();
  }
  void logout() { //Logout — sab saaf karo
    currentUser = null;// User data delete
    errorMessage = "";
    notifyListeners();
  }
}
