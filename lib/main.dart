import 'package:akia/constants/hive_constant.dart';
import 'package:akia/provider/auth_provider.dart';
import 'package:akia/provider/task_provider.dart';
import 'package:akia/screens/home_screen.dart';
import 'package:akia/screens/login_screen.dart';
import 'package:akia/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(userHiveBox);
  await Hive.openBox(taskHiveBox);
  final prefs = await SharedPreferences.getInstance();
  final bool isFirstTime = prefs.getBool('isFirstTime') ?? true;

  // Flush Boxes
  // await Hive.deleteBoxFromDisk(taskHiveBox);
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
    final auth = Provider.of<AuthProvider>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isFirstTime
          ? SplashScreen()
          : auth.isLoggedIn
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}
