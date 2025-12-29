import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'http://sql211.infinityfree.com/';

  Future<List<dynamic>> getTodos() async {
    final response = await http.get(Uri.parse('$baseUrl/get_todos.php'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load todos');
    }
  }

  Future<bool> addTodo(String title, String description) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add_todo.php'),
      body: {
        'title': title,
        'description': description,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['success'];
    } else {
      throw Exception('Failed to add todo');
    }
  }

  Future<bool> updateTodo(
      int id, String title, String description, bool status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/update_todo.php'),
      body: {
        'id': id.toString(),
        'title': title,
        'description': description,
        'status': status ? '1' : '0',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['success'];
    } else {
      throw Exception('Failed to update todo');
    }
  }

  Future<bool> deleteTodo(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/delete_todo.php'),
      body: {
        'id': id.toString(),
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['success'];
    } else {
      throw Exception('Failed to delete todo');
    }
  }
}
