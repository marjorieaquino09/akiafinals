import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'task_setup_screen.dart'; // Siguraduhin na tama ang path

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  String selectedCategory = "";
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();

  // Date Picker Logic
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(), // Hindi pwede pumili ng past dates
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Time Picker Logic
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB59996),
      body: Stack(
        children: [
          _buildCircle(top: -50, right: -50, size: 250),
          _buildCircle(bottom: -80, left: -20, size: 300),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  const Text(
                    "Select Category",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // DATE AND TIME BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _dateTimeTile(
                        icon: Icons.calendar_today,
                        label: DateFormat('MMM dd, yyyy').format(selectedDate),
                        onTap: () => _selectDate(context),
                      ),
                      _dateTimeTile(
                        icon: Icons.access_time,
                        label: selectedTime.format(context),
                        onTap: () => _selectTime(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView(
                      children: [
                        _categoryButton("Study", "📚"),
                        _categoryButton("Health", "❤️"),
                        _categoryButton("Self-Care", "🧘"),
                        _categoryButton("Creative", "🎨"),
                        _categoryButton("Custom", "🛒"),
                      ],
                    ),
                  ),

                  SizedBox(
                    width: 200,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: selectedCategory.isEmpty
                          ? null
                          : () {
                              final finalDateTime = DateTime(
                                selectedDate.year,
                                selectedDate.month,
                                selectedDate.day,
                                selectedTime.hour,
                                selectedTime.minute,
                              );

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TaskSetupScreen(
                                    categoryName: selectedCategory,
                                    selectedDateTime:
                                        finalDateTime, // Ipasa ang buong DateTime object
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A6A68),
                        disabledBackgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        "CONTINUE",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateTimeTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white30),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryButton(String title, String emoji) {
    bool isSelected = selectedCategory == title;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        height: 65,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF7A6A68)
              : Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 30),
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircle({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double size,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFA37772).withOpacity(0.4),
        ),
      ),
    );
  }
}
