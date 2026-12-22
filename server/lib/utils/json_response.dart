import 'dart:convert';

import 'package:shelf/shelf.dart';

const _jsonHeaders = {'Content-Type': 'application/json; charset=utf-8'};

Response jsonOk(Object data, {int status = 200}) {
  return Response(status, body: jsonEncode(data), headers: _jsonHeaders);
}

Response jsonError(String message, {int status = 400}) {
  return Response(
    status,
    body: jsonEncode({'error': message}),
    headers: _jsonHeaders,
  );
}

Future<Map<String, dynamic>> readJsonBody(Request request) async {
  final raw = await request.readAsString();
  if (raw.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }
  return decoded;
}

/// Converts an `sqlite3` Row to a mutable JSON-serializable map.
Map<String, dynamic> rowToMap(Map<String, dynamic> row) =>
    Map<String, dynamic>.from(row);
