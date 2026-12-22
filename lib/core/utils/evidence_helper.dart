import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../sync/api_client.dart';
import '../sync/server_config_sync.dart';
import 'pdf_actions_helper.dart';

class EvidenceData {
  final String text;
  final List<String> files;

  const EvidenceData({required this.text, this.files = const []});

  bool get hasFile => files.isNotEmpty;

  String? get filePath => files.isNotEmpty ? files.first : null;

  String get fileName =>
      hasFile ? EvidenceHelper.fileNameFor(files.first) : '';

  bool get isImage => hasFile && EvidenceHelper.isImagePath(files.first);

  bool get isPdf => hasFile && EvidenceHelper.isPdfPath(files.first);
}

class EvidenceHelper {
  EvidenceHelper._();

  static const String serverPrefix = 'server://';

  static bool isServerFile(String path) => path.startsWith(serverPrefix);

  static String serverFileName(String path) =>
      isServerFile(path) ? path.substring(serverPrefix.length) : '';

  static String fileNameFor(String path) =>
      p.basename(isServerFile(path) ? serverFileName(path) : path);

  static bool isImagePath(String path) {
    final ext = p.extension(fileNameFor(path)).toLowerCase();
    return ['.png', '.jpg', '.jpeg', '.webp', '.bmp', '.gif'].contains(ext);
  }

  static bool isPdfPath(String path) =>
      p.extension(fileNameFor(path)).toLowerCase() == '.pdf';

  static EvidenceData parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final map = jsonDecode(trimmed);
        if (map is Map<String, dynamic> && map.containsKey('text')) {
          final text = (map['text'] as String?) ?? '';
          final rawFiles = map['files'];
          if (rawFiles is List) {
            final files = rawFiles
                .whereType<String>()
                .where((f) => f.trim().isNotEmpty)
                .toList();
            return EvidenceData(text: text, files: files);
          }
          final singleFile = map['file'] as String?;
          return EvidenceData(
            text: text,
            files: (singleFile != null && singleFile.trim().isNotEmpty)
                ? [singleFile]
                : const [],
          );
        }
      } catch (_) {}
    }
    return EvidenceData(text: raw);
  }

  static String encode({
    required String text,
    List<String> files = const [],
  }) {
    final cleaned = files.where((f) => f.trim().isNotEmpty).toList();
    if (cleaned.isEmpty) return text;
    return jsonEncode({'text': text, 'files': cleaned});
  }

  static String displayText(String raw) {
    final data = parse(raw);
    if (!data.hasFile) return data.text;
    final names = data.files.map(fileNameFor).join('، ');
    final fileLabel = data.files.length == 1 ? 'مرفق: $names' : 'مرفقات: $names';
    if (data.text.trim().isEmpty) return fileLabel;
    return '${data.text.trim()}\n($fileLabel)';
  }

  static Future<String> copyAttachment(String sourcePath) async {
    final dir = await getApplicationSupportDirectory();
    final attachDir = Directory(p.join(dir.path, 'evidence_attachments'));
    if (!await attachDir.exists()) {
      await attachDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath);
    final base = p.basenameWithoutExtension(sourcePath);
    final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$base$ext';
    final destPath = p.join(attachDir.path, uniqueName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  /// Uploads any local evidence attachments to the server if they aren't
  /// already `server://` references, returning the updated encoded evidence.
  static Future<String> uploadIfLocal(
    String rawEvidence, {
    required String serverUrl,
    String? folderPath,
  }) async {
    final data = parse(rawEvidence);
    if (!data.hasFile) return rawEvidence;

    var changed = false;
    final updatedFiles = <String>[];
    for (final filePath in data.files) {
      if (isServerFile(filePath)) {
        updatedFiles.add(filePath);
        continue;
      }
      final localFile = File(filePath);
      if (!await localFile.exists()) {
        updatedFiles.add(filePath);
        continue;
      }
      final serverRef = await ApiClient.instance.uploadFile(
        serverUrl,
        filePath,
        folderPath: folderPath,
      );
      if (serverRef != null) {
        updatedFiles.add(serverRef);
        changed = true;
      } else {
        updatedFiles.add(filePath);
      }
    }

    if (!changed) return rawEvidence;
    return encode(text: data.text, files: updatedFiles);
  }

  static Future<String?> _resolveLocalFile(String filePath) async {
    if (!isServerFile(filePath)) {
      return await File(filePath).exists() ? filePath : null;
    }

    final relPath = serverFileName(filePath);
    if (relPath.isEmpty) return null;

    final dir = await getApplicationSupportDirectory();
    final cacheRoot = p.join(dir.path, 'evidence_cache');
    final segments = relPath.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;

    final cachedFile = File(p.joinAll([cacheRoot, ...segments]));
    if (await cachedFile.exists()) return cachedFile.path;
    await cachedFile.parent.create(recursive: true);

    final serverUrl = await ServerConfigSync(AppDatabase.instance).getServerUrl();
    final bytes = await ApiClient.instance.downloadFile(serverUrl, relPath);
    if (bytes == null || bytes.isEmpty) return null;

    await cachedFile.writeAsBytes(bytes, flush: true);
    return cachedFile.path;
  }

  static Future<void> openAttachment(
    BuildContext context,
    String filePath,
  ) async {
    final resolvedPath = await _resolveLocalFile(filePath);
    if (resolvedPath == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر العثور على الملف المرفق أو تنزيله من السيرفر'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final file = File(resolvedPath);
    final name = fileNameFor(resolvedPath);
    if (isImagePath(resolvedPath) && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: Text(name, style: const TextStyle(fontSize: 14)),
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                Flexible(
                  child: InteractiveViewer(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.file(file, fit: BoxFit.contain),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    if (isPdfPath(resolvedPath) && context.mounted) {
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      await PdfActionsHelper.preview(
        context,
        title: name,
        fileName: name,
        buildBytes: () async => bytes,
      );
      return;
    }

    if (Platform.isWindows) {
      await Process.run('cmd', ['/c', 'start', '', resolvedPath]);
    } else if (Platform.isMacOS) {
      await Process.run('open', [resolvedPath]);
    } else {
      await Process.run('xdg-open', [resolvedPath]);
    }
  }
}
