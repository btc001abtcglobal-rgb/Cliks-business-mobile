import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:btc_business/core/config/env.dart';

import 'package:btc_business/features/public/repositories/auth_repository.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Return Env.baseUrl directly for live production/beta API server usage
  Future<String> get baseUrl async {
    return Env.baseUrl;
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await AuthRepository().getValidToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Performs a GET request
  Future<dynamic> get(String path) async {
    final resolvedBaseUrl = await baseUrl;
    final url = Uri.parse('$resolvedBaseUrl$path');
    _logRequest('GET', url);
    try {
      final headers = await getHeaders();
      final response = await http.get(url, headers: headers);
      return await _processResponse(response, method: 'GET', url: url);
    } catch (e) {
      _logError('GET', url, e);
      rethrow;
    }
  }

  /// Performs a POST request
  Future<dynamic> post(String path, {Object? body}) async {
    final resolvedBaseUrl = await baseUrl;
    final url = Uri.parse('$resolvedBaseUrl$path');
    final stringBody = body != null ? jsonEncode(body) : null;
    _logRequest('POST', url, body: stringBody);
    try {
      final headers = await getHeaders();
      final response = await http.post(
        url,
        headers: headers,
        body: stringBody,
      );
      return await _processResponse(response, method: 'POST', url: url, body: body);
    } catch (e) {
      _logError('POST', url, e);
      rethrow;
    }
  }

  /// Performs a PUT request
  Future<dynamic> put(String path, {Object? body}) async {
    final resolvedBaseUrl = await baseUrl;
    final url = Uri.parse('$resolvedBaseUrl$path');
    final stringBody = body != null ? jsonEncode(body) : null;
    _logRequest('PUT', url, body: stringBody);
    try {
      final headers = await getHeaders();
      final response = await http.put(
        url,
        headers: headers,
        body: stringBody,
      );
      return await _processResponse(response, method: 'PUT', url: url, body: body);
    } catch (e) {
      _logError('PUT', url, e);
      rethrow;
    }
  }

  /// Performs a PATCH request
  Future<dynamic> patch(String path, {Object? body}) async {
    final resolvedBaseUrl = await baseUrl;
    final url = Uri.parse('$resolvedBaseUrl$path');
    final stringBody = body != null ? jsonEncode(body) : null;
    _logRequest('PATCH', url, body: stringBody);
    try {
      final headers = await getHeaders();
      final response = await http.patch(
        url,
        headers: headers,
        body: stringBody,
      );
      return await _processResponse(response, method: 'PATCH', url: url, body: body);
    } catch (e) {
      _logError('PATCH', url, e);
      rethrow;
    }
  }

  /// Performs a DELETE request
  Future<dynamic> delete(String path) async {
    final resolvedBaseUrl = await baseUrl;
    final url = Uri.parse('$resolvedBaseUrl$path');
    _logRequest('DELETE', url);
    try {
      final headers = await getHeaders();
      final response = await http.delete(url, headers: headers);
      return await _processResponse(response, method: 'DELETE', url: url);
    } catch (e) {
      _logError('DELETE', url, e);
      rethrow;
    }
  }

  // --- Response Parsing & Error Handling ---
  Future<dynamic> _processResponse(
    http.Response response, {
    required String method,
    required Uri url,
    Object? body,
    bool isRetry = false,
  }) async {
    _logResponse(response);
    final int status = response.statusCode;

    if (status == 204) {
      return null;
    }

    if (status == 401) {
      if (isRetry) {
        _log('Retry failed with 401. User is not authenticated.');
        await AuthRepository().logout();
        throw const HttpException('Session expired. Please log in again.');
      }
      _log('401 Unauthorized detected. Attempting to refresh token...');
      return await _retryWithFreshToken(method, url, body: body);
    }

    if (status >= 500) {
      throw const HttpException('Server error. Try again later.');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw HttpException('Failed to parse response body as JSON (Status: $status)');
    }

    if (status >= 200 && status < 300) {
      return decoded;
    }

    // Backend error payload extractor
    String errMsg = 'Request failed with status $status';
    if (decoded is Map && decoded.containsKey('message')) {
      errMsg = decoded['message'];
    } else if (decoded is Map && decoded.containsKey('error') && decoded['error'] is Map) {
      errMsg = decoded['error']['message'] ?? errMsg;
    }

    throw HttpException(errMsg);
  }

  /// Automatically requests a fresh token and retries the original HTTP request
  Future<dynamic> _retryWithFreshToken(
    String method,
    Uri url, {
    Object? body,
  }) async {
    try {
      _log('Refreshing active user session token...');
      await AuthRepository().refreshToken();
      _log('Token refresh successful. Retrying original request: $method $url');
      
      final headers = await getHeaders();
      final stringBody = body != null ? jsonEncode(body) : null;
      http.Response response;
      
      switch (method) {
        case 'GET':
          response = await http.get(url, headers: headers);
          break;
        case 'POST':
          response = await http.post(url, headers: headers, body: stringBody);
          break;
        case 'PUT':
          response = await http.put(url, headers: headers, body: stringBody);
          break;
        case 'PATCH':
          response = await http.patch(url, headers: headers, body: stringBody);
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        default:
          throw HttpException('Unsupported retry method: $method');
      }
      
      return await _processResponse(response, method: method, url: url, body: body, isRetry: true);
    } catch (e) {
      _log('Token refresh retry failed: $e. Performing auto logout.');
      // Keep logout propagation clean. AuthRepository.refreshToken() handles logout internally if rejected by backend.
      throw const HttpException('Session expired. Please log in again.');
    }
  }

  // --- Console Logging helpers ---
  void _log(String message) {
    if (kDebugMode) {
      print('🔄 [ApiService] $message');
    }
  }

  void _logRequest(String method, Uri url, {String? body}) {
    if (kDebugMode) {
      print('🚀 [API REQ] $method => $url');
      if (body != null) {
        print('📦 [API BODY] $body');
      }
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      print('✅ [API RES] ${response.statusCode} <= ${response.request?.url}');
      print('📄 [API BODY] ${response.body}');
    }
  }

  void _logError(String method, Uri url, Object error) {
    if (kDebugMode) {
      print('❌ [API ERR] $method => $url | Error: $error');
    }
  }
}
