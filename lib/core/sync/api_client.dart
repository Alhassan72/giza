import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Lightweight HTTP client for communicating with the GIZA AuditFlow server.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const Duration defaultTimeout = Duration(seconds: 10);
  static const Duration uploadTimeout = Duration(seconds: 60);

  final http.Client _client = http.Client();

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
    final data = await getJson(baseUrl, '/api/health');
    return data != null && data['status'] == 'ok';
  }

  Future<Map<String, dynamic>?> getJson(String baseUrl, String path) async {
    try {
      final res = await _client
          .get(_uri(baseUrl, path), headers: {'Accept': 'application/json'})
          .timeout(defaultTimeout);
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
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
            headers: {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(defaultTimeout);
      Map<String, dynamic>? parsed;
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic>) parsed = decoded;
      } catch (_) {}
      return (statusCode: res.statusCode, body: parsed);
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
      final headers = <String, String>{
        'Content-Type': 'application/octet-stream',
        'X-File-Name': Uri.encodeComponent(p.basename(filePath)),
      };
      if (folderPath != null && folderPath.trim().isNotEmpty) {
        headers['X-Folder-Path'] = Uri.encodeComponent(folderPath.trim());
      }
      final res = await _client
          .post(_uri(baseUrl, '/api/files/upload'), headers: headers, body: bytes)
          .timeout(uploadTimeout);
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded['server_ref'] as String?;
      }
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
          .get(_uri(baseUrl, '/api/files/$encodedPath'))
          .timeout(uploadTimeout);
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return res.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
