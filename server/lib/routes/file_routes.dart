import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../db/server_database.dart';
import '../utils/json_response.dart';

const int _maxUploadBytes = 25 * 1024 * 1024; // 25 MB

const Map<String, String> _mimeTypes = {
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.bmp': 'image/bmp',
  '.gif': 'image/gif',
  '.pdf': 'application/pdf',
  '.doc': 'application/msword',
  '.docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
};

String _sanitizeSegment(String raw, {String fallback = 'item'}) {
  final cleaned = raw.trim().replaceAll(RegExp(r'[^\w\.\-\u0600-\u06FF ]'), '_');
  if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') return fallback;
  return cleaned;
}

List<String> _sanitizeFolderSegments(String? rawFolder) {
  if (rawFolder == null || rawFolder.trim().isEmpty) return const [];
  return rawFolder
      .split(RegExp(r'[/\\]+'))
      .map((s) => _sanitizeSegment(s, fallback: ''))
      .where((s) => s.isNotEmpty)
      .toList();
}

Router fileRoutes(ServerDatabase serverDb) {
  final router = Router();

  router.post('/api/files/upload', (Request request) async {
    final rawName = request.headers['x-file-name'] ??
        request.url.queryParameters['name'] ??
        'attachment.bin';
    final safeName = _sanitizeSegment(
      p.basename(Uri.decodeComponent(rawName)),
      fallback: 'attachment.bin',
    );
    final ext = p.extension(safeName).toLowerCase();
    if (!_mimeTypes.containsKey(ext)) {
      return jsonError('Unsupported file extension: $ext', status: 400);
    }

    final rawFolder = request.headers['x-folder-path'];
    final folderSegments = _sanitizeFolderSegments(
      rawFolder != null ? Uri.decodeComponent(rawFolder) : null,
    );

    final chunks = <int>[];
    await for (final chunk in request.read()) {
      chunks.addAll(chunk);
      if (chunks.length > _maxUploadBytes) {
        return jsonError('File exceeds 25 MB limit', status: 413);
      }
    }
    if (chunks.isEmpty) {
      return jsonError('Empty file payload', status: 400);
    }

    final storedName = '${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final targetDir = folderSegments.isEmpty
        ? serverDb.uploadsDir
        : Directory(p.joinAll([serverDb.uploadsDir.path, ...folderSegments]));
    await targetDir.create(recursive: true);

    final destFile = File(p.join(targetDir.path, storedName));
    await destFile.writeAsBytes(chunks, flush: true);

    final relativeRef = folderSegments.isEmpty
        ? storedName
        : '${folderSegments.join('/')}/$storedName';

    return jsonOk({
      'file_name': storedName,
      'server_ref': 'server://$relativeRef',
      'size': chunks.length,
    }, status: 201);
  });

  router.get('/api/files/<path|.*>', (Request request, String path) async {
    final decoded = Uri.decodeComponent(path);
    final segments = _sanitizeFolderSegments(decoded);
    if (segments.isEmpty) {
      return jsonError('Invalid file path', status: 400);
    }

    final uploadsRoot = p.normalize(serverDb.uploadsDir.path);
    final candidatePath = p.normalize(p.joinAll([uploadsRoot, ...segments]));
    if (!p.isWithin(uploadsRoot, candidatePath)) {
      return jsonError('Forbidden path', status: 403);
    }

    final file = File(candidatePath);
    if (!await file.exists()) {
      return jsonError('File not found', status: 404);
    }

    final ext = p.extension(candidatePath).toLowerCase();
    final contentType = _mimeTypes[ext] ?? 'application/octet-stream';
    final bytes = await file.readAsBytes();
    return Response.ok(
      bytes,
      headers: {
        'Content-Type': contentType,
        'Content-Length': '${bytes.length}',
      },
    );
  });

  return router;
}
