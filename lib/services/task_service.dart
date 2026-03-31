import 'package:hive_flutter/hive_flutter.dart';

class TaskService {
  final Box taskBox = Hive.box('tasks');

  List getTasks() {
    return taskBox.values.toList();
  }

  void addTask(Map task) {
    taskBox.add(task);
  }

  void deleteTask(int index) {
    taskBox.deleteAt(index);
  }
}