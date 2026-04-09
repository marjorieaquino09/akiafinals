import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/user_model.dart';
import 'package:akia/screens/register_screen.dart';
import 'package:akia/screens/home_screen.dart'; // DAGDAG: Import para sa HomeScreen
import 'package:akia/provider/auth_provider.dart'; // DAGDAG: Import para sa AuthProvider
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart'; // DAGDAG: Import para sa Provider

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  void _login() async {
    String email = _email.text.trim().toLowerCase();
    String password = _password.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError("Pakisagutan ang lahat ng fields.");
      return;
    }

    var box = Hive.box(userHiveBox);
    var userData = box.get(email);

    if (userData != null) {
      User user = User.fromMap(Map<String, dynamic>.from(userData));

      if (user.password == password) {
        // SUCCESS LOGIN
        
        // --- DAGDAG NA SYNC LOGIC ---
        // 1. I-set ang email sa AuthProvider para ma-load ang tasks sa HomeScreen
        context.read<AuthProvider>().login(email, password); 
        
        _showError("Login Successful!");

        // 2. Navigator papunta sa HomeScreen (pushReplacement para hindi na makabalik sa login)
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
        // ----------------------------

      } else {
        _showError("Mali ang iyong password.");
      }
    } else {
      _showError("Hindi mahanap ang account na ito.");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB59996),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 32, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white
                ),
              ),
              const SizedBox(height: 40),
              _labelField("Email Address", _email),
              _labelField("Password", _password, isPass: true),
              const SizedBox(height: 20),
              _fullButton("Login", _login),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    "No account? Sign Up here",
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labelField(String label, TextEditingController ctrl, {bool isPass = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          obscureText: isPass,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _fullButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B5ED7),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        onPressed: action,
        child: Text(
          text, 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
      ),
    );
  }
}