import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/user_model.dart';
import 'package:akia/provider/auth_provider.dart';
import 'package:akia/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controllers para makuha ang text mula sa UI
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool agreeToTerms = false;
  bool isLoading = false;

  // Main Registration Logic
  void _register() async {
    // 1. Basic Validations
    if (!agreeToTerms) {
      _showSnackBar("Dapat kang pumayag sa Terms & Conditions.");
      return;
    }

    if (_email.text.isEmpty ||
        _password.text.isEmpty ||
        _firstName.text.isEmpty) {
      _showSnackBar("Pakisagutan ang lahat ng required fields.");
      return;
    }

    if (_password.text.length < 6) {
      _showSnackBar("Ang password ay dapat hindi bababa sa 6 characters.");
      return;
    }

    setState(() => isLoading = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);

      // 2. Firebase Auth Registration
      // Ginagawa nating lowercase ang email para consistent sa login
      bool success = await auth.register(
        _email.text.trim().toLowerCase(),
        _password.text.trim(),
        _firstName.text.trim(),
      );

      if (success) {
        // 3. Hive Syncing (Local Storage)
        // Kapag pumasok na sa Firebase, i-save din ang profile details sa Hive
        User newUser = User(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim().toLowerCase(),
          phoneNumber: _phone.text.trim(),
          password: _password.text.trim(), // Optional: for local validation
        );

        var box = Hive.box(userHiveBox);
        await box.put(newUser.email, newUser.toMap());

        if (mounted) {
          _showSnackBar("Account Created Successfully!");
          // Balik sa Login screen pagkatapos ng registration
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } else {
        _showSnackBar("Registration Failed. Baka gamit na ang email na ito.");
      }
    } catch (e) {
      debugPrint("Error during registration: $e");
      _showSnackBar("May error na naganap. Pakisubukang muli.");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    // Linisin ang memory
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB59996), // Coquette aesthetic background
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Join AKIA to master your day",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 30),

                  // Input Fields
                  _labelField("First Name", _firstName),
                  _labelField("Last Name", _lastName),
                  _labelField(
                    "Email Address",
                    _email,
                    type: TextInputType.emailAddress,
                  ),
                  _labelField(
                    "Phone Number",
                    _phone,
                    type: TextInputType.phone,
                  ),
                  _labelField("Password", _password, isPass: true),

                  // Terms and Conditions
                  Row(
                    children: [
                      Checkbox(
                        value: agreeToTerms,
                        onChanged: (v) => setState(() => agreeToTerms = v!),
                        activeColor: const Color(0xFF635351),
                      ),
                      const Expanded(
                        child: Text(
                          "I agree with the Terms & Conditions",
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Sign Up Button
                  _fullButton("Sign Up", _register),

                  // Navigation back to Login
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginScreen()),
                        );
                      },
                      child: const Text(
                        "I'm Already a Member! Login",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Loading Overlay para hindi ma-double click ang button
          if (isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // Reusable Component para sa TextFields
  Widget _labelField(
    String label,
    TextEditingController ctrl, {
    bool isPass = false,
    TextInputType type = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          obscureText: isPass,
          keyboardType: type,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  // Reusable Component para sa Buttons
  Widget _fullButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B5ED7), // Purple theme button
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        onPressed: isLoading ? null : action,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}