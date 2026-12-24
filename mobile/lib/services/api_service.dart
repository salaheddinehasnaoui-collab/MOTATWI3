import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/activity_image_selection.dart';

class ApiService {
  // Android Emulator: 10.0.2.2
  // Physical Android phone: PC IPv4 address
  // Chrome / Windows: 127.0.0.1

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.20.10.2:8000/api',
  );

  static const Duration requestTimeout = Duration(seconds: 30);

  static String? token;

  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  static Uri _buildUri(String endpoint) {
    final cleanBaseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanEndpoint = endpoint.replaceAll(RegExp(r'^/+'), '');

    return Uri.parse('$cleanBaseUrl/$cleanEndpoint');
  }

  static String? resolvePublicStorageUrl(String? filePath) {
    if (filePath == null || filePath.trim().isEmpty) return null;

    final value = filePath.trim();
    final fileUri = Uri.tryParse(value);

    if (fileUri != null &&
        (fileUri.scheme == 'http' || fileUri.scheme == 'https')) {
      return value;
    }

    final apiUri = Uri.tryParse(baseUrl);
    if (apiUri == null || apiUri.host.isEmpty) return null;

    var storagePath = value
        .replaceAll('\\', '/')
        .replaceFirst(RegExp(r'^/+'), '');
    if (storagePath.startsWith('storage/')) {
      storagePath = storagePath.substring('storage/'.length);
    }

    return apiUri
        .replace(path: '/storage/$storagePath', query: null, fragment: null)
        .toString();
  }

  // GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(_buildUri(endpoint), headers: headers)
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // POST JSON
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(_buildUri(endpoint), headers: headers, body: jsonEncode(body))
          .timeout(requestTimeout);

      final result = _handleResponse(response);

      _updateToken(result);

      return result;
    } catch (e) {
      return _connectionError();
    }
  }

  // PUT JSON
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .put(_buildUri(endpoint), headers: headers, body: jsonEncode(body))
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // POST / PUT WITH IMAGE
  //
  // For Laravel file uploads:
  // - POST: sends a normal multipart request.
  // - PUT: sends POST with _method=PUT.
  //
  // fileField is normally "image".
  static Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    Map<String, dynamic> body,
    ActivityImageSelection image, {
    String fileField = 'image',
    String method = 'POST',
  }) async {
    try {
      final normalizedMethod = method.toUpperCase();

      final request = http.MultipartRequest('POST', _buildUri(endpoint));

      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      });

      // Laravel supports method spoofing for multipart uploads.
      if (normalizedMethod == 'PUT' || normalizedMethod == 'PATCH') {
        request.fields['_method'] = normalizedMethod;
      }

      // Convert all body values to strings.
      body.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // Attach the selected image.
      if (kIsWeb) {
        final bytes = image.webBytes;
        if (bytes == null) {
          return {
            'success': false,
            'message': 'Impossible de lire le fichier sélectionné.',
          };
        }

        request.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            bytes,
            filename: image.file.name,
          ),
        );
      } else {
        final localFile = File(image.file.path);

        if (!await localFile.exists()) {
          return {
            'success': false,
            'message': 'Le fichier sélectionné est introuvable.',
          };
        }

        request.files.add(
          await http.MultipartFile.fromPath(fileField, image.file.path),
        );
      }

      final streamedResponse = await request.send().timeout(requestTimeout);

      final response = await http.Response.fromStream(streamedResponse);

      final result = _handleResponse(response);

      _updateToken(result);

      return result;
    } catch (e) {
      return _connectionError();
    }
  }

  // DELETE
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http
          .delete(_buildUri(endpoint), headers: headers)
          .timeout(requestTimeout);

      return _handleResponse(response);
    } catch (e) {
      return _connectionError();
    }
  }

  // Update token if the server returns one.
  static void _updateToken(Map<String, dynamic> result) {
    if (result['success'] != true) return;

    final data = result['data'];

    if (data is Map) {
      final receivedToken = data['token'] ?? data['access_token'];

      if (receivedToken != null) {
        token = receivedToken.toString();
      }
    }
  }

  static Map<String, dynamic> _connectionError() {
    return {'success': false, 'message': 'Impossible de contacter le serveur.'};
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.body.trim().isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'data': <String, dynamic>{}};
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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return {'success': true, 'data': data};
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Une erreur est survenue.',
      'errors': data['errors'] ?? <String, dynamic>{},
      'statusCode': response.statusCode,
    };
  }
}
