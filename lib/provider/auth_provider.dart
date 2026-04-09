import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // DAGDAG: Para sa Database
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth; // DAGDAG: Para sa Authentication
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  // Instance ng Firebase
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  /// LOGIN LOGIC: Ngayon ay may Firebase Auth din
  Future<bool> login(String email, String password) async {
    try {
      // 1. Firebase Login Attempt
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      // 2. Hive Check (Existing Logic)
      Box box = Hive.box(userHiveBox);
      final userData = box.get(email);

      if (userData != null && userData['password'] == password) {
        _currentUser = email;
        _firstName = userData['firstName'];
        _isLoggedIn = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', email);
        await prefs.setString('firstName', _firstName ?? "");

        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Login Error: $e");
    }
    return false;
  }

  Future<void> logout() async {
    await _auth.signOut(); // I-sign out din sa Firebase
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');
    await prefs.remove('firstName');

    _currentUser = null;
    _firstName = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// REGISTER LOGIC: Dito isasave sa Firestore ang email
  Future<bool> register(String email, String password, String firstName) async {
    try {
      // 1. Firebase Auth Registration
      firebase_auth.UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // 2. SAVE SA FIRESTORE (Dito papasok yung email sa database mo)
      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'email': email,
          'firstName': firstName,
          'createdAt':
              FieldValue.serverTimestamp(), // Para alam kung kailan ginawa
        });
      }

      // 3. Hive Saving (Existing Local Logic)
      Box box = Hive.box(userHiveBox);
      if (box.containsKey(email)) {
        return false;
      }

      await box.put(email, {
        'email': email,
        'password': password,
        'firstName': firstName,
      });

      print("Registration Success for Firebase & Hive: $email");
      return true;
    } catch (e) {
      print("Registration Error: $e");
      return false;
    }
  }
}
