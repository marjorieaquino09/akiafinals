import 'package:akia/constants/hive_constant.dart';
import 'package:akia/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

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

  Future<void> addTask(String username, Map<String, dynamic> taskMap) async {
    final box = Hive.box(taskHiveBox);
    final dynamic currentData = box.get(username);

    List<Map<String, dynamic>> taskList = [];

    if (currentData != null) {
      taskList = List<Map<String, dynamic>>.from(
        (currentData as List).map((item) => Map<String, dynamic>.from(item)),
      );
    }

    taskList.add(taskMap);
    await box.put(username, taskList);

    await loadTasks(username);
  }

  Future<void> deleteTask(String email, int index) async {
    final box = Hive.box(taskHiveBox);
    final dynamic currentData = box.get(email);

    if (currentData != null) {
      List<Map<String, dynamic>> taskList = List<Map<String, dynamic>>.from(
        (currentData as List).map((item) => Map<String, dynamic>.from(item)),
      );

      if (index >= 0 && index < taskList.length) {
        taskList.removeAt(index);
        await box.put(email, taskList);
        await loadTasks(email);
      }
    }
  }
}
