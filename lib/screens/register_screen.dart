import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool agreeToTerms = false;

  void _register() async {
    if (!agreeToTerms) {
      return;
    }

    var box = Hive.box(userHiveBox);

    User newUser = User(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim().toLowerCase(),
      phoneNumber: _phone.text.trim(),
      password: _password.text.trim().toLowerCase(),
    );

    await box.put(newUser.email, newUser.toMap());

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB59996),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _labelField("First Name", _firstName),
              _labelField("Last Name", _lastName),
              _labelField("Email", _email),
              _labelField("Phone Number", _phone),
              _labelField("Password", _password, isPass: true),
              Row(
                children: [
                  Checkbox(
                    value: agreeToTerms,
                    onChanged: (v) => setState(() => agreeToTerms = v!),
                    activeColor: Colors.black,
                  ),
                  const Text(
                    "Agree with Terms & Conditions",
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _fullButton("Sign Up", _register),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "I'm Already a Member!",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labelField(
    String label,
    TextEditingController ctrl, {
    bool isPass = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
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
          shape: StadiumBorder(),
        ),
        onPressed: action,
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
