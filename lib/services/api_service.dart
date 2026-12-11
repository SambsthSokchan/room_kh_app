import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Typed exception thrown when the RoomKH Spring Boot API returns an error
/// or cannot be reached.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

/// HTTP client wrapper that attaches Bearer JWTs and unwraps `ApiResponseDTO`.
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Map<String, String> _buildHeaders({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Executes an HTTP GET request and returns unwrapped `ApiResponseDTO.data`.
  Future<dynamic> get(
    String path, {
    String? token,
    Map<String, String>? queryParameters,
  }) async {
    return _send(
      () => _client.get(
        _buildUri(path, queryParameters),
        headers: _buildHeaders(token: token),
      ),
    );
  }

  /// Executes an HTTP POST request and returns unwrapped `ApiResponseDTO.data`.
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _send(
      () => _client.post(
        _buildUri(path),
        headers: _buildHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// Executes an HTTP PUT request and returns unwrapped `ApiResponseDTO.data`.
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _send(
      () => _client.put(
        _buildUri(path),
        headers: _buildHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// Executes an HTTP PATCH request and returns unwrapped `ApiResponseDTO.data`.
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _send(
      () => _client.patch(
        _buildUri(path),
        headers: _buildHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// Executes an HTTP DELETE request and returns unwrapped `ApiResponseDTO.data`.
  Future<dynamic> delete(String path, {String? token}) async {
    return _send(
      () => _client.delete(
        _buildUri(path),
        headers: _buildHeaders(token: token),
      ),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(AppConfig.requestTimeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check that the RoomKH server is running.',
      );
    } on SocketException {
      throw ApiException(
        'Unable to reach server at ${AppConfig.apiBaseUrl}. '
        'Verify your backend is running on port 8080.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } on FormatException {
      throw const ApiException('Received an invalid JSON response from server.');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final rawBody = response.body.trim();

    Map<String, dynamic>? decoded;
    if (rawBody.isNotEmpty) {
      final parsed = jsonDecode(rawBody);
      if (parsed is Map<String, dynamic>) {
        decoded = parsed;
      }
    }

    final is2xx = statusCode >= 200 && statusCode < 300;
    final success = decoded?['success'] as bool?;

    if (is2xx && (success == null || success)) {
      if (decoded != null && decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }

    final message = (decoded?['message'] as String?)?.trim().isNotEmpty == true
        ? decoded!['message'] as String
        : 'Request failed with status $statusCode';

    final fieldErrors = _extractFieldErrors(decoded);
    final detailedMessage = fieldErrors.isEmpty
        ? message
        : '$message (${fieldErrors.entries.map((e) => '${e.key}: ${e.value}').join(', ')})';

    throw ApiException(
      detailedMessage,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  Map<String, String> _extractFieldErrors(Map<String, dynamic>? decoded) {
    if (decoded == null) return const {};

    final result = <String, String>{};
    for (final key in const ['fieldErrors', 'errors', 'data']) {
      final candidate = decoded[key];
      if (candidate is Map) {
        candidate.forEach((field, error) {
          if (field != null && error != null) {
            result[field.toString()] = error.toString();
          }
        });
      }
    }
    return result;
  }
}
