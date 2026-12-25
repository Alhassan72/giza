import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Lightweight HTTP client for communicating with the GIZA AuditFlow server.
/// Attaches Bearer auth token automatically and tracks live connectivity
/// without triggering false offline screens on transient socket hiccups.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const Duration defaultTimeout = Duration(seconds: 10);
  static const Duration uploadTimeout = Duration(seconds: 60);
  static const int _failureThreshold = 2;

  final http.Client _client = http.Client();
  final ValueNotifier<bool> isServerOffline = ValueNotifier<bool>(false);
  int _consecutiveFailures = 0;
  String? _authToken;

  void setAuthToken(String? token) => _authToken = token;
  void clearAuthToken() => _authToken = null;

  void _recordSuccess() {
    _consecutiveFailures = 0;
    if (isServerOffline.value) isServerOffline.value = false;
  }

  void _recordNetworkFailure() {
    _consecutiveFailures++;
    if (_consecutiveFailures >= _failureThreshold && !isServerOffline.value) {
      isServerOffline.value = true;
    }
  }

  Map<String, String> _authHeaders([Map<String, String>? extra]) => {
    if (_authToken != null && _authToken!.isNotEmpty)
      'Authorization': 'Bearer $_authToken',
    ...?extra,
  };

  static String normalizeBaseUrl(String raw) {
    var url = raw.trim();
    if (url.isEmpty) return '';
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  Uri _uri(String baseUrl, String path) =>
      Uri.parse('${normalizeBaseUrl(baseUrl)}$path');

  Future<bool> checkHealth(String baseUrl) async {
    try {
      final res = await _client
          .get(
            _uri(baseUrl, '/api/health'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(defaultTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded['status'] == 'ok') {
          _recordSuccess();
          return true;
        }
      }
      isServerOffline.value = true;
      return false;
    } catch (_) {
      isServerOffline.value = true;
      return false;
    }
  }

  Future<Map<String, dynamic>?> getJson(String baseUrl, String path) async {
    try {
      final res = await _client
          .get(
            _uri(baseUrl, path),
            headers: _authHeaders({'Accept': 'application/json'}),
          )
          .timeout(defaultTimeout);
      _recordSuccess();
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on SocketException {
      _recordNetworkFailure();
      return null;
    } on TimeoutException {
      _recordNetworkFailure();
      return null;
    } on http.ClientException {
      _recordNetworkFailure();
      return null;
    } catch (_) {
      // Do not mark server offline on non-network errors (e.g. JSON parsing).
      return null;
    }
  }

  Future<Map<String, dynamic>?> postJson(
    String baseUrl,
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await postJsonWithStatus(baseUrl, path, body);
    if (res == null || res.statusCode < 200 || res.statusCode >= 300) {
      return null;
    }
    return res.body;
  }

  Future<({int statusCode, Map<String, dynamic>? body})?> postJsonWithStatus(
    String baseUrl,
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await _client
          .post(
            _uri(baseUrl, path),
            headers: _authHeaders({
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            }),
            body: jsonEncode(body),
          )
          .timeout(defaultTimeout);
      _recordSuccess();
      Map<String, dynamic>? parsed;
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic>) parsed = decoded;
      } catch (_) {}
      return (statusCode: res.statusCode, body: parsed);
    } on SocketException {
      _recordNetworkFailure();
      return null;
    } on TimeoutException {
      _recordNetworkFailure();
      return null;
    } on http.ClientException {
      _recordNetworkFailure();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Uploads a local file to `/api/files/upload` (optionally inside [folderPath])
  /// and returns its `server://...` ref.
  Future<String?> uploadFile(
    String baseUrl,
    String filePath, {
    String? folderPath,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      final headers = _authHeaders({
        'Content-Type': 'application/octet-stream',
        'X-File-Name': Uri.encodeComponent(p.basename(filePath)),
        if (folderPath != null && folderPath.trim().isNotEmpty)
          'X-Folder-Path': Uri.encodeComponent(folderPath.trim()),
      });
      final res = await _client
          .post(_uri(baseUrl, '/api/files/upload'), headers: headers, body: bytes)
          .timeout(uploadTimeout);
      _recordSuccess();
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded['server_ref'] as String?;
      }
      return null;
    } on SocketException {
      _recordNetworkFailure();
      return null;
    } on TimeoutException {
      _recordNetworkFailure();
      return null;
    } on http.ClientException {
      _recordNetworkFailure();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Downloads a file stored on the server by its relative path.
  Future<List<int>?> downloadFile(
    String baseUrl,
    String serverRelativePath,
  ) async {
    try {
      final encodedPath = serverRelativePath
          .split('/')
          .where((s) => s.isNotEmpty)
          .map(Uri.encodeComponent)
          .join('/');
      final res = await _client
          .get(_uri(baseUrl, '/api/files/$encodedPath'), headers: _authHeaders())
          .timeout(uploadTimeout);
      _recordSuccess();
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return res.bodyBytes;
    } on SocketException {
      _recordNetworkFailure();
      return null;
    } on TimeoutException {
      _recordNetworkFailure();
      return null;
    } on http.ClientException {
      _recordNetworkFailure();
      return null;
    } catch (_) {
      return null;
    }
  }
}
