import 'package:akia/enums/enums.dart';

class Task {
  String title;
  DateTime dueDate;
  String descriptions;
  String duration;
  Status status;

  Task({
    required this.title,
    required this.dueDate,
    required this.descriptions,
    required this.duration,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'descriptions': descriptions,
      'duration': duration,
      'status': status.index,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      title: map['title'] ?? '',
      dueDate: DateTime.parse(map['dueDate']),
      descriptions: map['descriptions'] ?? '',
      duration: map['duration'] ?? '',
      status: Status.values[map['status'] ?? 0],
    );
  }
}
