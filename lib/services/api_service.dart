
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 30);

  // Header untuk request API.
  static Map<String, String> _headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET: mengambil data dari Laravel.
  static Future<dynamic> get(
    String endpoint, {
    String? token,
  }) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: _headers(token: token),
        )
        .timeout(_timeout);

    return _handleResponse(response);
  }

  // POST: mengirim data ke Laravel.
  static Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: _headers(token: token),
          body: jsonEncode(body ?? {}),
        )
        .timeout(_timeout);

    return _handleResponse(response);
  }

  // PUT: memperbarui data di Laravel.
  static Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: _headers(token: token),
          body: jsonEncode(body ?? {}),
        )
        .timeout(_timeout);

    return _handleResponse(response);
  }

  // DELETE: menghapus data dari Laravel.
  static Future<dynamic> delete(
    String endpoint, {
    String? token,
  }) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: _headers(token: token),
        )
        .timeout(_timeout);

    return _handleResponse(response);
  }

  // Memeriksa hasil response Laravel.
  static dynamic _handleResponse(http.Response response) {
    final dynamic data = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final message = data is Map
        ? data['message']?.toString() ?? 'Terjadi kesalahan pada server.'
        : 'Terjadi kesalahan pada server.';

    throw Exception(message);
  }
}
