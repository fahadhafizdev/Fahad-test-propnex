import 'dart:async' as async;
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

/// Wrapper HTTP client yang dapat digunakan ulang dengan dukungan JSON, timeout, dan pemetaan error.
class ApiService {
  ApiService({
    required this._client,
    required String baseUrl,
    this._timeout = ApiConstants.defaultTimeout,
    Map<String, String>? defaultHeaders,
  }) : _baseUri = Uri.parse(baseUrl),
       _defaultHeaders = Map<String, String>.unmodifiable(
         defaultHeaders ?? const <String, String>{},
       );

  final http.Client _client;
  final Uri _baseUri;
  final Duration _timeout;
  final Map<String, String> _defaultHeaders;

  /// Mengirim permintaan HTTP GET ke [path] dan mengembalikan JSON hasil decode atau null.
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  /// Mengirim permintaan HTTP POST ke [path] dengan [body] JSON opsional.
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'POST',
      path: path,
      queryParameters: queryParameters,
      body: body,
      headers: headers,
    );
  }

  /// Mengirim permintaan HTTP PUT ke [path] dengan [body] JSON opsional.
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      queryParameters: queryParameters,
      body: body,
      headers: headers,
    );
  }

  /// Mengirim permintaan HTTP DELETE ke [path] dengan [body] JSON opsional.
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      queryParameters: queryParameters,
      body: body,
      headers: headers,
    );
  }

  /// Mengirim permintaan POST multipart/form-data dengan [fields] dan [files].
  Future<dynamic> postMultipart(
    String path, {
    Map<String, String>? fields,
    List<http.MultipartFile> files = const [],
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _sendMultipart(
      method: 'POST',
      path: path,
      fields: fields,
      files: files,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  /// Mengirim permintaan PUT multipart/form-data dengan [fields] dan [files].
  Future<dynamic> putMultipart(
    String path, {
    Map<String, String>? fields,
    List<http.MultipartFile> files = const [],
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _sendMultipart(
      method: 'PUT',
      path: path,
      fields: fields,
      files: files,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  /// Membebaskan resource HTTP client yang digunakan.
  void dispose() {
    _client.close();
  }

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final mergedHeaders = _mergeHeaders(headers, hasBody: body != null);
    final encodedBody = _encodeBody(body);

    try {
      final response = await _execute(
        method: method,
        uri: uri,
        headers: mergedHeaders,
        encodedBody: encodedBody,
      ).timeout(_timeout);

      return _handleResponse(response);
    } on AppException {
      rethrow;
    } on async.TimeoutException catch (e) {
      throw TimeoutException(
        'Request timed out after ${_timeout.inSeconds} seconds.',
        cause: e,
      );
    } on SocketException catch (e) {
      throw NetworkException(
        'Unable to reach the server. Check your internet connection.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw NetworkException('Network request failed: ${e.message}', cause: e);
    }
  }

  Future<dynamic> _sendMultipart({
    required String method,
    required String path,
    Map<String, String>? fields,
    List<http.MultipartFile> files = const [],
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    // Jangan set Content-Type manual agar MultipartRequest mengisi boundary multipart/form-data.
    final mergedHeaders = _mergeHeaders(headers, hasBody: false)
      ..removeWhere((key, _) => key.toLowerCase() == 'content-type');

    final request = http.MultipartRequest(method, uri)
      ..headers.addAll(mergedHeaders);

    if (fields != null) {
      request.fields.addAll(fields);
    }
    if (files.isNotEmpty) {
      request.files.addAll(files);
    }

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed).timeout(
        _timeout,
      );
      return _handleResponse(response);
    } on AppException {
      rethrow;
    } on async.TimeoutException catch (e) {
      throw TimeoutException(
        'Request timed out after ${_timeout.inSeconds} seconds.',
        cause: e,
      );
    } on SocketException catch (e) {
      throw NetworkException(
        'Unable to reach the server. Check your internet connection.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw NetworkException('Network request failed: ${e.message}', cause: e);
    }
  }

  Future<http.Response> _execute({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? encodedBody,
  }) {
    switch (method) {
      case 'GET':
        return _client.get(uri, headers: headers);
      case 'POST':
        return _client.post(uri, headers: headers, body: encodedBody);
      case 'PUT':
        return _client.put(uri, headers: headers, body: encodedBody);
      case 'DELETE':
        return _client.delete(uri, headers: headers, body: encodedBody);
      default:
        throw ArgumentError.value(method, 'method', 'Unsupported HTTP method');
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final basePath = _baseUri.path.endsWith('/')
        ? _baseUri.path.substring(0, _baseUri.path.length - 1)
        : _baseUri.path;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final combinedPath = path.isEmpty ? _baseUri.path : '$basePath$cleanPath';

    final mergedQuery = <String, dynamic>{..._baseUri.queryParametersAll};
    if (queryParameters != null) {
      for (final entry in queryParameters.entries) {
        final value = entry.value;
        if (value == null) continue;
        if (value is Iterable) {
          mergedQuery[entry.key] = value
              .map((item) => item.toString())
              .toList();
        } else {
          mergedQuery[entry.key] = value.toString();
        }
      }
    }

    return _baseUri.replace(
      path: combinedPath,
      queryParameters: mergedQuery.isEmpty ? null : mergedQuery,
    );
  }

  Map<String, String> _mergeHeaders(
    Map<String, String>? headers, {
    required bool hasBody,
  }) {
    final merged = <String, String>{
      'Accept': 'application/json',
      ..._defaultHeaders,
      ...?headers,
    };

    if (hasBody) {
      final hasContentType = merged.keys.any(
        (key) => key.toLowerCase() == 'content-type',
      );
      if (!hasContentType) {
        merged['Content-Type'] = 'application/json; charset=utf-8';
      }
    }

    return merged;
  }

  String? _encodeBody(Object? body) {
    if (body == null) return null;
    if (body is String) return body;

    try {
      return jsonEncode(body);
    } on JsonUnsupportedObjectError catch (e) {
      throw ParseException('Failed to encode request body as JSON.', cause: e);
    } on FormatException catch (e) {
      throw ParseException('Failed to encode request body as JSON.', cause: e);
    }
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode < 200 || statusCode >= 300) {
      final serverMessage = _extractErrorMessage(response.body);
      throw ServerException(
        serverMessage ?? 'Request failed with status $statusCode.',
        statusCode: statusCode,
        responseBody: response.body.isEmpty ? null : response.body,
      );
    }

    if (statusCode == 204 || response.body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw ParseException(
        'Failed to parse server response as JSON.',
        statusCode: statusCode,
        cause: e,
      );
    }
  }

  String? _extractErrorMessage(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final rawMessage = decoded['message'] ?? decoded['error'];
        if (rawMessage is String && rawMessage.trim().isNotEmpty) {
          return rawMessage.trim();
        }
      }
    } on FormatException {
      // Body error non-JSON akan memakai pesan kode status bawaan.
    }
    return null;
  }
}
