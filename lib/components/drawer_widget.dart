import 'package:akia/provider/auth_provider.dart';
import 'package:akia/screens/add_task_screen.dart';
import 'package:akia/screens/home_screen.dart';
import 'package:akia/screens/statistics_screen.dart';
import 'package:akia/screens/task_reminder_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.firstName ?? "User";
    final userEmail = auth.currentUser ?? "akia@taskmanagement.com";

    return Drawer(
      backgroundColor: const Color(0xFFB59996),
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFA37772)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 32,
                backgroundImage: NetworkImage(
                  'https://img.freepik.com/premium-vector/people-avatars-with-young-people-s-faces-concept-colored-flat-vector-illustration-isolated_612079-3221.jpg?semt=ais_hybrid&w=740&q=80',
                ),
              ),
            ),
            accountName: Text(
              userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              userEmail,
              style: const TextStyle(color: Colors.white70),
            ),
          ),

          _drawerItem(
            icon: Icons.home_rounded,
            text: "Home",
            onTap: () => _navigate(context, const HomeScreen()),
          ),
          _drawerItem(
            icon: Icons.add_task_rounded,
            text: "Add New Task",
            onTap: () => _navigate(context, const AddTaskScreen()),
          ),
          _drawerItem(
            icon: Icons.task_sharp,
            text: "All Tasks",
            onTap: () => _navigate(context, const TaskReminderScreen()),
          ),
          _drawerItem(
            icon: Icons.add_chart,
            text: 'Tasks Stats',
            onTap: () => _navigate(context, const StatisticsScreen()),
          ),

          const Spacer(),

          const Divider(color: Colors.white24, indent: 20, endIndent: 20),

          _drawerItem(
            icon: Icons.logout_rounded,
            text: "Logout",
            textColor: Colors.redAccent,
            onTap: () async {
              await context.read<AuthProvider>().logout();

              if (mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color textColor = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black54),
      title: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }
}
