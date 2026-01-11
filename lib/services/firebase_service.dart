import 'package:firebase_database/firebase_database.dart';
import '../models/task.dart';

class FirebaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref().child('tasks');

  // Get all tasks as a stream
  Stream<List<Task>> getTasks() {
    return _database.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];

      final tasks = <Task>[];
      data.forEach((key, value) {
        final taskData = Map<String, dynamic>.from(value as Map);
        tasks.add(Task.fromMap(taskData, key.toString()));
      });

      // Sort by created date (newest first)
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    });
  }

  // Add a new task
  Future<void> addTask(Task task) async {
    await _database.push().set(task.toMap());
  }

  // Update an existing task
  Future<void> updateTask(Task task) async {
    if (task.id != null) {
      await _database.child(task.id!).update(task.toMap());
    }
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _database.child(taskId).remove();
  }

  // Toggle task completion status
  Future<void> toggleTaskStatus(String taskId, bool currentStatus) async {
    await _database.child(taskId).update({
      'isCompleted': !currentStatus,
    });
  }
}