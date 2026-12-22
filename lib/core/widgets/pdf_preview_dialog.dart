import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../utils/app_theme.dart';

class PdfPreviewDialog extends StatefulWidget {
  final String title;
  final String fileName;
  final Future<Uint8List> Function() buildBytes;

  const PdfPreviewDialog({
    super.key,
    required this.title,
    required this.fileName,
    required this.buildBytes,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String fileName,
    required Future<Uint8List> Function() buildBytes,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => PdfPreviewDialog(
        title: title,
        fileName: fileName,
        buildBytes: buildBytes,
      ),
    );
  }

  @override
  State<PdfPreviewDialog> createState() => _PdfPreviewDialogState();
}

class _PdfPreviewDialogState extends State<PdfPreviewDialog> {
  late final Future<Uint8List> _cachedBytesFuture;

  @override
  void initState() {
    super.initState();
    // Generate PDF once when dialog opens instead of regenerating on every rebuild.
    _cachedBytesFuture = widget.buildBytes();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: SizedBox(
        width: 900,
        height: 760,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.primaryMaroon,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<Uint8List>(
                future: _cachedBytesFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'حدث خطأ أثناء تجهيز معاينة الملف:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final bytes = snapshot.data!;
                  return PdfPreview(
                    useActions: false,
                    allowPrinting: false,
                    allowSharing: false,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    pdfFileName: widget.fileName,
                    build: (_) async => bytes,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
