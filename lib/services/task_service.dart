import '../config/api.dart';
import '../models/task.dart';
import 'api_client.dart';

class TaskService {
  final _api = ApiClient.instance;

  Future<List<Task>> myToday() async {
    final resp = await _api.dio.get(ApiConfig.tasksMyToday);
    final list = resp.data is List ? resp.data : (resp.data['results'] ?? []);
    return (list as List).map((j) => Task.fromJson(j)).toList();
  }

  Future<List<Task>> list({String? status}) async {
    final resp = await _api.dio.get(ApiConfig.tasks, queryParameters: {
      if (status != null) 'status': status,
    });
    final list = resp.data is List ? resp.data : (resp.data['results'] ?? []);
    return (list as List).map((j) => Task.fromJson(j)).toList();
  }

  Future<Task> get(int id) async {
    final resp = await _api.dio.get('${ApiConfig.tasks}$id/');
    return Task.fromJson(resp.data);
  }

  Future<Task> start(int id, {double? latitude, double? longitude}) async {
    final resp = await _api.dio.post('${ApiConfig.tasks}$id/start/', data: {
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
    return Task.fromJson(resp.data);
  }

  Future<Task> pause(int id, {double? latitude, double? longitude}) async {
    final resp = await _api.dio.post('${ApiConfig.tasks}$id/pause/', data: {
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
    return Task.fromJson(resp.data);
  }

  Future<Task> complete(int id, {String? notes}) async {
    final resp = await _api.dio.post('${ApiConfig.tasks}$id/complete/', data: {
      if (notes != null) 'notes': notes,
    });
    return Task.fromJson(resp.data);
  }
}
