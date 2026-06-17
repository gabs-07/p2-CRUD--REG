import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../models/task.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class TaskService {
  Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.instance.token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<Task>> getTasks() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/tasks'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw ApiException(_extractError(response.body, 'No se pudieron obtener las tareas'));
    }

    final body = jsonDecode(response.body);
    final List tasksJson = body['tasks'];
    return tasksJson.map((t) => Task.fromJson(t)).toList();
  }

  Future<Task> createTask({required String title, String? description}) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/tasks'),
      headers: await _authHeaders(),
      body: jsonEncode({'title': title, 'description': description}),
    );

    if (response.statusCode != 201) {
      throw ApiException(_extractError(response.body, 'No se pudo crear la tarea'));
    }

    final body = jsonDecode(response.body);
    return Task.fromJson(body['task']);
  }

  Future<Task> updateTask(Task task) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/tasks/${task.id}'),
      headers: await _authHeaders(),
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode != 200) {
      throw ApiException(_extractError(response.body, 'No se pudo actualizar la tarea'));
    }

    final body = jsonDecode(response.body);
    return Task.fromJson(body['task']);
  }

  Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/tasks/$id'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw ApiException(_extractError(response.body, 'No se pudo eliminar la tarea'));
    }
  }

  String _extractError(String responseBody, String fallback) {
    try {
      final decoded = jsonDecode(responseBody);
      return decoded['error'] ?? fallback;
    } catch (_) {
      return fallback;
    }
  }
}
