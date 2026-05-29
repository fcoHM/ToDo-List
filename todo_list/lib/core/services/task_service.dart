import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:todo_list/core/models/task.dart';
import 'package:todo_list/core/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class TaskService {
  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ── GET /api/tasks/ ─────────────────────────────────────────────────────────
  Future<List<Task>> getTasks() async {
    try {
      final response = await http
          .get(Uri.parse(kBaseUrl), headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((json) => Task.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      throw ApiException(
        'Failed to load tasks',
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ── GET /api/tasks/{id}/ ────────────────────────────────────────────────────
  Future<Task> getTask(int id) async {
    try {
      final response = await http
          .get(Uri.parse('$kBaseUrl$id/'), headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Task.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw ApiException(
        'Task not found',
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ── POST /api/tasks/ ────────────────────────────────────────────────────────
  Future<Task> createTask({
    required String title,
    String? description,
    required int priority,
  }) async {
    try {
      final body = jsonEncode({
        'title': title,
        'description': description ?? '',
        'is_complete': false,
        'priority': priority,
      });

      final response = await http
          .post(Uri.parse(kBaseUrl), headers: _headers, body: body)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return Task.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw ApiException(
        'Failed to create task',
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ── PUT /api/tasks/{id}/ ────────────────────────────────────────────────────
  Future<Task> updateTask(Task task) async {
    try {
      final response = await http
          .put(
            Uri.parse('$kBaseUrl${task.id}/'),
            headers: _headers,
            body: jsonEncode(task.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Task.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw ApiException(
        'Failed to update task',
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ── PATCH /api/tasks/{id}/ ──────────────────────────────────────────────────
  Future<Task> patchTask(int id, Map<String, dynamic> fields) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$kBaseUrl$id/'),
            headers: _headers,
            body: jsonEncode(fields),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Task.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw ApiException(
        'Failed to patch task',
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }

  // ── DELETE /api/tasks/{id}/ ─────────────────────────────────────────────────
  Future<void> deleteTask(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$kBaseUrl$id/'), headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 204) {
        throw ApiException(
          'Failed to delete task',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: ${e.toString()}');
    }
  }
}
