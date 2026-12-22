import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'pdf_actions_helper.dart';

/// Describes a generated PDF document and exposes the shared preview, export
/// and print actions for it.
class PdfDocument {
  final String title;
  final String fileName;
  final Future<Uint8List> Function() buildBytes;

  const PdfDocument({
    required this.title,
    required this.fileName,
    required this.buildBytes,
  });

  Future<void> preview(BuildContext context) {
    return PdfActionsHelper.preview(
      context,
      title: title,
      fileName: fileName,
      buildBytes: buildBytes,
    );
  }

  Future<void> export(BuildContext context) {
    return PdfActionsHelper.exportWithDialog(
      context,
      suggestedName: fileName,
      buildBytes: buildBytes,
    );
  }

  Future<void> print() {
    return PdfActionsHelper.printDirect(name: fileName, buildBytes: buildBytes);
  }
}
