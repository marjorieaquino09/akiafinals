import 'package:akia/constants/hive_constant.dart';
import 'package:akia/provider/auth_provider.dart';
import 'package:akia/provider/task_provider.dart';
import 'package:akia/screens/home_screen.dart';
import 'package:akia/screens/splash_screen.dart';
import 'package:akia/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  // Siguraduhing initialized ang lahat bago tumawag ng asynchronous methods
  WidgetsFlutterBinding.ensureInitialized();

  // FIX: Mas matibay na Firebase check para iwas [core/duplicate-app]
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyCYS-vQxM0cZ1PLQDMyVWALxvmgnNw4TIo",
          authDomain: "akia-02.firebaseapp.com",
          projectId: "akia-02",
          storageBucket: "akia-02.firebasestorage.app",
          messagingSenderId: "626244137123",
          appId: "1:626244137123:web:546f63e85434e6b68bcf16",
          measurementId: "G-YBXHHDZ48L",
        ),
      );
    }
  } catch (e) {
    debugPrint("Firebase already initialized: $e");
  }

  // Initialize Local Databases (Hive)
  await Hive.initFlutter();
  await Hive.openBox(userHiveBox);
  await Hive.openBox(taskHiveBox);

  // Pagkuha ng instance ng SharedPreferences
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool isFirstTime = prefs.getBool('isFirstTime') ?? true;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..checkLoginStatus(),
        ),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: AkiaApp(isFirstTime: isFirstTime),
    ),
  );
}

class AkiaApp extends StatelessWidget {
  final bool isFirstTime;
  const AkiaApp({super.key, required this.isFirstTime});

  @override
  Widget build(BuildContext context) {
    // context.watch para mag-rebuild ang UI kapag nag-login o logout ang user
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AKIA',
      // DITO ANG PAGBABAGO:
      home: isFirstTime
          ? const SplashScreen() // Pag bago, Splash (kung saan mo iseset ang isFirstTime = false)
          : auth.isLoggedIn
          ? const HomeScreen() // Pag login na, Home agad
          : const SplashScreen(), // Pag hindi login at hindi first time, diretso LoginScreen
    );
  }
}
