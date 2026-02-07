import 'package:akia/constants/hive_constant.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _currentUser;
  String? _firstName;

  String? get currentUser => _currentUser;
  String? get firstName => _firstName;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _currentUser = prefs.getString('userEmail');
    _firstName = prefs.getString('firstName');
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    Box box = Hive.box(userHiveBox);
    final userData = box.get(email);

    print(userData);

    if (userData != null && userData['password'] == password) {
      _currentUser = email;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', email);
      _firstName = userData['firstName'];
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }

    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = null;
    await prefs.clear();
    _isLoggedIn = false;
    notifyListeners();
  }
}
