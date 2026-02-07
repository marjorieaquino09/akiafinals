import 'package:akia/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  @override
  void initState() {
    initPrefs();
    super.initState();
  }

  bool? isLoggedIn = false;

  Future<void> initPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final log = prefs.getBool('isLoggedIn');

    setState(() {
      isLoggedIn = log;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB59996),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Hey there!", style: TextStyle(fontSize: 18)),
                const Text(
                  "Let's Get\nStarted!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                _iconField(
                  hint: "Email",
                  icon: Icons.email,
                  controller: _emailController,
                ),
                const SizedBox(height: 15),
                _iconField(
                  hint: "Password",
                  icon: Icons.lock,
                  controller: _passController,
                  isPass: true,
                ),
                const SizedBox(height: 30),
                _fullButton("Create Account", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreen(),
                    ),
                  );
                }),
                const Padding(padding: EdgeInsets.all(8.0), child: Text("Or")),
                _fullButton("Log in", () async {
                  final auth = Provider.of<AuthProvider>(
                    context,
                    listen: false,
                  );
                  bool success = await auth.login(
                    _emailController.text,
                    _passController.text,
                  );

                  if (!success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Invalid Credentials (Not found in Hive)",
                        ),
                      ),
                    );
                  }
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isPass = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black),
        filled: true,
        fillColor: Colors.white.withOpacity(0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _fullButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B5ED7),
          shape: StadiumBorder(),
        ),
        onPressed: action,
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
