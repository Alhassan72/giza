import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../widgets/pdf_preview_dialog.dart';
import 'app_theme.dart';
import 'arabic_pdf_service.dart';

class PdfActionsHelper {
  PdfActionsHelper._();

  static Future<void> preview(
    BuildContext context, {
    required String title,
    required String fileName,
    required Future<Uint8List> Function() buildBytes,
  }) {
    return PdfPreviewDialog.show(
      context,
      title: title,
      fileName: fileName,
      buildBytes: buildBytes,
    );
  }

  static Future<void> exportWithDialog(
    BuildContext context, {
    required String suggestedName,
    required Future<Uint8List> Function() buildBytes,
  }) async {
    final savedPath = await ArabicPdfService.savePdfWithDialog(
      suggestedName: suggestedName,
      buildBytes: buildBytes,
    );
    if (savedPath != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ ملف PDF في: $savedPath'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  static Future<void> printDirect({
    required String name,
    required Future<Uint8List> Function() buildBytes,
  }) {
    return Printing.layoutPdf(name: name, onLayout: (_) => buildBytes());
  }
}
