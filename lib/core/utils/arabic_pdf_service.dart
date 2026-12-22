import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

import '../../shared/entities/audit_report_entity.dart';
import '../../shared/entities/corrective_action_entity.dart';
import '../../shared/entities/audit_entity.dart';
import '../../shared/entities/question_item_entity.dart';
import 'pdf/audit_report_pdf_builder.dart';
import 'pdf/checklist_pdf_builder.dart';
import 'pdf/corrective_action_pdf_builder.dart';
import 'pdf/corrective_actions_log_pdf_builder.dart';

class ArabicPdfService {
  ArabicPdfService._();

  static pw.ThemeData? _cachedTheme;
  static Future<pw.ThemeData>? _themeLoadingFuture;
  static Uint8List? _cachedLogoBytes;

  /// Preloads and caches Arabic TTF fonts and company logo once.
  static Future<pw.ThemeData> getArabicTheme() {
    if (_cachedTheme != null) return Future.value(_cachedTheme!);
    return _themeLoadingFuture ??= _loadTheme();
  }

  static Future<Uint8List?> getLogoBytes() async {
    if (_cachedLogoBytes != null) return _cachedLogoBytes;
    try {
      final data = await rootBundle.load('assets/images/giza_logo.png');
      _cachedLogoBytes = data.buffer.asUint8List();
    } catch (_) {
      _cachedLogoBytes = null;
    }
    return _cachedLogoBytes;
  }

  static Future<pw.ThemeData> _loadTheme() async {
    final regularData = await rootBundle.load('assets/fonts/tahoma.ttf');
    final boldData = await rootBundle.load('assets/fonts/tahomabd.ttf');
    await getLogoBytes();
    _cachedTheme = pw.ThemeData.withFont(
      base: pw.Font.ttf(regularData),
      bold: pw.Font.ttf(boldData),
    );
    return _cachedTheme!;
  }

  static Future<String?> savePdfWithDialog({
    required String suggestedName,
    required Future<Uint8List> Function() buildBytes,
  }) async {
    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'PDF', extensions: ['pdf']),
      ],
    );
    if (location == null) return null;

    var path = location.path;
    if (!path.toLowerCase().endsWith('.pdf')) {
      path = '$path.pdf';
    }
    final bytes = await buildBytes();
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  static Future<Uint8List> generateChecklistPdf({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  }) async {
    final theme = await getArabicTheme();
    final logoBytes = await getLogoBytes();
    return ChecklistPdfBuilder.build(
      theme: theme,
      audit: audit,
      items: items,
      logoBytes: logoBytes,
    );
  }

  static Future<Uint8List> generateAuditReportPdf({
    required AuditEntity audit,
    required AuditReportEntity report,
  }) async {
    final theme = await getArabicTheme();
    final logoBytes = await getLogoBytes();
    return AuditReportPdfBuilder.build(
      theme: theme,
      audit: audit,
      report: report,
      logoBytes: logoBytes,
    );
  }

  static Future<Uint8List> generateCorrectiveActionPdf({
    required CorrectiveActionEntity request,
  }) async {
    final theme = await getArabicTheme();
    final logoBytes = await getLogoBytes();
    return CorrectiveActionPdfBuilder.build(
      theme: theme,
      request: request,
      logoBytes: logoBytes,
    );
  }

  static Future<Uint8List> generateCorrectiveActionsLogPdf({
    required List<CorrectiveActionEntity> requests,
  }) async {
    final theme = await getArabicTheme();
    final logoBytes = await getLogoBytes();
    return CorrectiveActionsLogPdfBuilder.build(
      theme: theme,
      requests: requests,
      logoBytes: logoBytes,
    );
  }
}
