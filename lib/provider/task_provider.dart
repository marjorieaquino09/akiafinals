import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // DAGDAG: Para sa Firebase

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> loadTasks(String email) async {
    final box = Hive.box(taskHiveBox);
    final List<dynamic>? rawData = box.get(email);

    if (rawData != null) {
      _tasks = rawData
          .map((item) => Task.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } else {
      _tasks = [];
    }
    notifyListeners();
  }

  Future<void> addTask(String email, Map<String, dynamic> taskMap) async {
    // 1. SAVE TO HIVE (Local)
    final box = Hive.box(taskHiveBox);
    final dynamic currentData = box.get(email);

    List<Map<String, dynamic>> taskList = [];

    if (currentData != null) {
      taskList = List<Map<String, dynamic>>.from(
        (currentData as List).map((item) => Map<String, dynamic>.from(item)),
      );
    }

    taskList.add(taskMap);
    await box.put(email, taskList);

    // 2. SAVE TO FIREBASE (Cloud) - Para hindi mawala kahit ma-delete ang app
    try {
      await _firestore
          .collection('users')
          .doc(email)
          .collection('tasks')
          .add(taskMap);
    } catch (e) {
      debugPrint("Firebase Sync Error: $e");
    }

    await loadTasks(email);
  }

  Future<void> deleteTask(String email, int index) async {
    final box = Hive.box(taskHiveBox);
    final dynamic currentData = box.get(email);

    if (currentData != null) {
      List<Map<String, dynamic>> taskList = List<Map<String, dynamic>>.from(
        (currentData as List).map((item) => Map<String, dynamic>.from(item)),
      );

      if (index >= 0 && index < taskList.length) {
        // Kunin muna natin ang task info bago i-delete para sa Firebase logic (optional)
        // var taskToDelete = taskList[index]; 

        taskList.removeAt(index);
        await box.put(email, taskList);

        // Note: Ang pag-delete sa Firebase ay mas mainam kung may unique ID ang bawat task.
        // Sa ngayon, ang focus ay ang hindi mawala ang notes mo (Syncing).

        await loadTasks(email);
      }
    }
  }
}