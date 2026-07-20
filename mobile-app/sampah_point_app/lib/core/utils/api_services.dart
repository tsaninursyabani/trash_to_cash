import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sampah_point_app/core/constants/app_strings.dart';

class ApiService {
  static const String _baseUrl = 'http://192.168.18.218:5000/api';

  // GET
  static Future<dynamic> get(String endpoint, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$endpoint'),
        headers: _buildHeaders(token),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // POST
  static Future<dynamic> post(String endpoint, dynamic body, {String? token}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/$endpoint'),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // PUT
  static Future<dynamic> put(String endpoint, dynamic body, {String? token}) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/$endpoint'),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // DELETE
  static Future<dynamic> delete(String endpoint, {String? token}) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/$endpoint'),
        headers: _buildHeaders(token),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // PATCH
  static Future<dynamic> patch(String endpoint, dynamic body, {String? token}) async {
    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/$endpoint'),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // Helper Methods
  static Map<String, String> _buildHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
  

  static dynamic _handleResponse(http.Response response) {
    final responseData = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      final errorMessage = responseData['message'] ?? AppStrings.serverError;
      throw Exception(errorMessage);
    }
  }

  static Exception _handleException(dynamic e) {
    if (e is http.ClientException) {
      return Exception(AppStrings.networkError);
    } else {
      return Exception(e.toString());
    }
  }
}