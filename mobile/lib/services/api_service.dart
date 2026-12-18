
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Android Emulator: 10.0.2.2
  // Chrome / Windows: 127.0.0.1
  // يمكن تغيير العنوان باستعمال --dart-define=API_BASE_URL=...
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const Duration requestTimeout = Duration(seconds: 30);

  static String? token;

  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null && token!.isNotEmpty)
      'Authorization': 'Bearer $token',
  };

  static Uri _buildUri(String endpoint) {
    final cleanBaseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanEndpoint = endpoint.replaceAll(RegExp(r'^/+'), '');

    return Uri.parse('$cleanBaseUrl/$cleanEndpoint');
  }

  // GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(
        _buildUri(endpoint),
        headers: headers,
      )
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // POST
  static Future<Map<String, dynamic>> post(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    try {
      final response = await http
          .post(
        _buildUri(endpoint),
        headers: headers,
        body: jsonEncode(body),
      )
          .timeout(requestTimeout);

      final result = _handleResponse(response);

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map) {
          final receivedToken =
              data['token'] ?? data['access_token'];

          if (receivedToken != null) {
            token = receivedToken.toString();
          }
        }
      }

      return result;
    } catch (e) {
      return _connectionError();
    }
  }

  // PUT
  static Future<Map<String, dynamic>> put(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    try {
      final response = await http
          .put(
        _buildUri(endpoint),
        headers: headers,
        body: jsonEncode(body),
      )
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // DELETE
  static Future<Map<String, dynamic>> delete(
      String endpoint,
      ) async {
    try {
      final response = await http
          .delete(
        _buildUri(endpoint),
        headers: headers,
      )
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // معالجة أخطاء الاتصال
  static Map<String, dynamic> _connectionError() {
    return {
      'success': false,
      'message': 'Impossible de contacter le serveur.',
    };
  }

  // Traitement des réponses Laravel
  static Map<String, dynamic> _handleResponse(
      http.Response response,
      ) {
    // بعض الطلبات يمكن أن ترجع بدون محتوى (204).
    if (response.body.trim().isEmpty) {
      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': true,
          'data': <String, dynamic>{},
        };
      }

      return {
        'success': false,
        'message': 'Une erreur est survenue.',
        'errors': <String, dynamic>{},
        'statusCode': response.statusCode,
      };
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Réponse invalide du serveur.',
        'statusCode': response.statusCode,
      };
    }

    if (decoded is! Map) {
      return {
        'success': false,
        'message': 'Réponse invalide du serveur.',
        'statusCode': response.statusCode,
      };
    }

    final data = Map<String, dynamic>.from(decoded);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return {
        'success': true,
        'data': data,
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Une erreur est survenue.',
      'errors': data['errors'] ?? <String, dynamic>{},
      'statusCode': response.statusCode,
    };
  }
}
