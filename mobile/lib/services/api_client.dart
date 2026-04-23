import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/core/config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = _buildUri(path);
    final headers = _headers(token: token);
    final encodedBody = jsonEncode(body ?? <String, dynamic>{});
    _logRequest(
      method: 'POST',
      uri: uri,
      headers: headers,
      body: encodedBody,
    );

    final response = await _httpClient.post(
      uri,
      headers: headers,
      body: encodedBody,
    );

    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> get(String path, {String? token}) async {
    final uri = _buildUri(path);
    final headers = _headers(token: token);
    _logRequest(method: 'GET', uri: uri, headers: headers);

    final response = await _httpClient.get(
      uri,
      headers: headers,
    );

    return _parseResponse(response);
  }

  Uri _buildUri(String path) {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final normalized = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$base$normalized');
  }

  Map<String, String> _headers({String? token}) {
    return <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-App-Platform': Platform.isIOS ? 'ios' : 'android',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  void _logRequest({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) {
    if (!kDebugMode) {
      return;
    }

    debugPrint('API request method: $method');
    debugPrint('API request url: $uri');
    debugPrint('API request headers: $headers');
    if (body != null) {
      debugPrint('API request body: $body');
    }
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    if (kDebugMode) {
      debugPrint('API status code: ${response.statusCode}');
      debugPrint('API response body: ${response.body}');
    }

    Map<String, dynamic> json = <String, dynamic>{};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          json = decoded;
        }
      } catch (_) {
        // Preserve the raw body for downstream error messages.
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json;
    }

    final message =
        (json['message'] as String?) ??
        ((kDebugMode && response.body.isNotEmpty) ? response.body : null) ??
        'Request failed.';
    throw ApiException(message, statusCode: response.statusCode);
  }
}
