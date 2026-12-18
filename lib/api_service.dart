// lib/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'https://jsonplaceholder.typicode.com';

  // GET: Retrieve a post
  Future<http.Response> getPost() async {
    return await http.get(
      Uri.parse('$baseUrl/posts/1'),
    );
  }

  // POST: Create a post
  Future<http.Response> createPost() async {
    return await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': 'SmartStudy',
        'body': 'My study planner application',
        'userId': 1,
      }),
    );
  }

  // PUT: Update a post
  Future<http.Response> updatePost() async {
    return await http.put(
      Uri.parse('$baseUrl/posts/1'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': 1,
        'title': 'Updated SmartStudy',
        'body': 'Updated study information',
        'userId': 1,
      }),
    );
  }

  // DELETE: Delete a post
  Future<http.Response> deletePost() async {
    return await http.delete(
      Uri.parse('$baseUrl/posts/1'),
    );
  }

  // Test HTTP 400 and 500 responses
  Future<http.Response> testStatusCode(int code) async {
    if (code != 400 && code != 500) {
      throw ArgumentError('Only 400 and 500 are supported here.');
    }
    return await http.get(
      Uri.parse('https://httpbin.org/status/$code'),
    );
  }

  // Display HTTP status messages
  String getStatusMessage(int code) {
    switch (code) {
      case 100:
        return '100 Continue - Informational response (simulated).';
      case 200:
        return '200 OK - Request completed successfully.';
      case 400:
        return '400 Bad Request - Invalid request.';
      case 500:
        return '500 Internal Server Error - Server problem.';
      default:
        return 'Unexpected HTTP status code: $code';
    }
  }
}