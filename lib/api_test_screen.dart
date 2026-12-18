import 'dart:convert';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final ApiService apiService = ApiService();

  String result = 'Select an API operation to start testing.';
  bool isLoading = false;

Future<void> runApiTest(String operation,
  Future<dynamic> Function() apiCall,) async {
  setState(() {
    isLoading = true;
    result = 'Sending $operation request...';
  });

  try {
    final response = await apiCall().timeout(
      const Duration(seconds: 15),);

    final statusCode = response.statusCode;

    String statusMessage;

    if (statusCode >= 200 && statusCode < 300) {
      statusMessage = 'Request successful';
    } else if (statusCode >= 400 && statusCode < 500) {
      statusMessage = 'Client error: Check the request';
    } else if (statusCode >= 500) {
      statusMessage = 'Server error: Please try again later';
    } else {
      statusMessage = 'Received HTTP status: $statusCode';
    }

    final responseData = response.body.isEmpty
        ? 'Empty response'
        : _decodeResponse(response.body);

    if (!mounted) return;

    setState(() {
      result = '''
Operation: $operation
HTTP Status: $statusCode
Message: $statusMessage

Response:
${const JsonEncoder.withIndent('  ').convert(responseData)}
''';
    });
  } 
    on TimeoutException {
      if (!mounted) return;
      setState(() {
        result = 'Network timeout. Please check your connection.'; });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        result = 'API or network error: $e';});
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
}

  dynamic _decodeResponse(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  void testStatus100() {
    setState(() {
      result = apiService.getStatusMessage(100);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Testing'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'REST API Operations',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'GET',
                      apiService.getPost,
                    ),
            icon: const Icon(Icons.download),
            label: const Text('GET - Retrieve Data'),
          ),

          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'POST',
                      apiService.createPost,
                    ),
            icon: const Icon(Icons.add),
            label: const Text('POST - Create Data'),
          ),

          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'PUT',
                      apiService.updatePost,
                    ),
            icon: const Icon(Icons.edit),
            label: const Text('PUT - Update Data'),
          ),

          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'DELETE',
                      apiService.deletePost,
                    ),
            icon: const Icon(Icons.delete),
            label: const Text('DELETE - Delete Data'),
          ),

          const SizedBox(height: 25),

          const Text(
            'HTTP Status Code Testing',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton(
            onPressed: isLoading ? null : testStatus100,
            child: const Text('Test 100 - Continue (Simulation)'),
          ),

          ElevatedButton(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'HTTP 200',
                      apiService.getPost,
                    ),
            child: const Text('Test 200 - OK'),
          ),

          ElevatedButton(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'HTTP 400',
                      () => apiService.testStatusCode(400),
                    ),
            child: const Text('Test 400 - Bad Request'),
          ),

          ElevatedButton(
            onPressed: isLoading
                ? null
                : () => runApiTest(
                      'HTTP 500',
                      () => apiService.testStatusCode(500),
                    ),
            child: const Text('Test 500 - Server Error'),
          ),

          const SizedBox(height: 25),

          const Text(
            'API Response',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : SelectableText(
                      result,
                      style: const TextStyle(fontSize: 14),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}