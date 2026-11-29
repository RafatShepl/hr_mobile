import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final _service = TaskService();

  List<Task> _tasks = [];
  bool _loading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get loading => _loading;
  String? get error => _error;

  List<Task> get inProgress => _tasks.where((t) => t.status == 'in_progress').toList();
  List<Task> get pending => _tasks.where((t) => t.status == 'todo').toList();
  List<Task> get completed => _tasks.where((t) => t.status == 'done').toList();

  Future<void> loadToday() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _tasks = await _service.myToday();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _tasks = await _service.list();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> startTask(int id, {double? lat, double? lng}) async {
    final updated = await _service.start(id, latitude: lat, longitude: lng);
    _replace(updated);
  }

  Future<void> pauseTask(int id, {double? lat, double? lng}) async {
    final updated = await _service.pause(id, latitude: lat, longitude: lng);
    _replace(updated);
  }

  Future<void> completeTask(int id, {String? notes}) async {
    final updated = await _service.complete(id, notes: notes);
    _replace(updated);
  }

  void _replace(Task updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index >= 0) _tasks[index] = updated;
    notifyListeners();
  }
}
