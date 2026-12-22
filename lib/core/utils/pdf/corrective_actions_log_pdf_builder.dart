import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/entities/corrective_action_entity.dart';
import 'pdf_shared_widgets.dart';

class CorrectiveActionsLogPdfBuilder {
  CorrectiveActionsLogPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required List<CorrectiveActionEntity> requests,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);

    final padded = PdfSharedWidgets.padRows<CorrectiveActionEntity>(
      requests,
      12,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        textDirection: pw.TextDirection.rtl,
        header: (_) => _buildHeader(logoBytes),
        build: (_) => [_buildDataTable(padded)],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(Uint8List? logoBytes) {
    return PdfSharedWidgets.buildFormHeading(
      formCode: 'QSE:03 / F: 02',
      dated: 'Dated: 18/8/2018',
      retention: 'Updated',
      title: 'سجل متابعة طلبات الأعمال التصحيحية',
      titleFontSize: 14,
      logoBytes: logoBytes,
      children: [_buildTableHeader()],
    );
  }

  static pw.Widget _buildTableHeader() {
    // Left -> Right order for RTL visual layout (رقم الطلب on far RIGHT):
    return pw.Table(
      border: PdfSharedWidgets.outlinedTableBorder(),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.4), // ملاحظات
        1: pw.FlexColumnWidth(1.1), // تاريخ غلق الطلب
        2: pw.FlexColumnWidth(2.0), // تاريخ المتابعة (الثانية | الأولى)
        3: pw.FlexColumnWidth(1.2), // التاريخ المخطط للتنفيذ
        4: pw.FlexColumnWidth(1.4), // مسئول الحل
        5: pw.FlexColumnWidth(2.8), // ملخص الموضوع
        6: pw.FlexColumnWidth(1.1), // تاريخ الطلب
        7: pw.FlexColumnWidth(0.9), // رقم الطلب
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            PdfSharedWidgets.tableHeaderCell(
              'ملاحظات',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.tableHeaderCell(
              'تاريخ غلق\nالطلب',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.splitTableHeaderCell(
              title: 'تاريخ المتابعة',
              titleFontSize: 8.5,
              cells: [
                pw.Text(
                  'الثانية',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'الأولى',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            PdfSharedWidgets.tableHeaderCell(
              'التاريخ المخطط\nللتنفيذ',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.tableHeaderCell(
              'مسئول الحل',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.tableHeaderCell(
              'ملخص الموضوع',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.tableHeaderCell(
              'تاريخ الطلب',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
            PdfSharedWidgets.tableHeaderCell(
              'رقم\nالطلب',
              fontSize: 8.5,
              horizontalPadding: 4,
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<CorrectiveActionEntity?> rows) {
    pw.Widget dCell(String text, {pw.TextAlign align = pw.TextAlign.right}) {
      return PdfSharedWidgets.tableDataCell(
        text,
        align: align,
        fontSize: 8.5,
        horizontalPadding: 5,
        verticalPadding: 4,
      );
    }

    return pw.Table(
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      border: PdfSharedWidgets.dataTableBorder,
      columnWidths: const {
        0: pw.FlexColumnWidth(1.4), // ملاحظات
        1: pw.FlexColumnWidth(1.1), // تاريخ غلق الطلب
        2: pw.FlexColumnWidth(1.0), // الثانية
        3: pw.FlexColumnWidth(1.0), // الأولى
        4: pw.FlexColumnWidth(1.2), // التاريخ المخطط للتنفيذ
        5: pw.FlexColumnWidth(1.4), // مسئول الحل
        6: pw.FlexColumnWidth(2.8), // ملخص الموضوع
        7: pw.FlexColumnWidth(1.1), // تاريخ الطلب
        8: pw.FlexColumnWidth(0.9), // رقم الطلب
      },
      children: [
        for (final r in rows)
          pw.TableRow(
            children: [
              dCell(
                r == null
                    ? ''
                    : (r.notes.isNotEmpty
                          ? r.notes
                          : (r.isClosed ? 'مغلق' : 'مفتوح')),
                align: pw.TextAlign.center,
              ),
              dCell(r?.closingDate ?? '', align: pw.TextAlign.center),
              dCell(r?.followupDate2 ?? '', align: pw.TextAlign.center),
              dCell(r?.followupDate1 ?? '', align: pw.TextAlign.center),
              dCell(r?.expectedDate ?? '', align: pw.TextAlign.center),
              dCell(r?.responsiblePerson ?? ''),
              dCell(r?.nonConformityDescription ?? ''),
              dCell(r?.requestDate ?? '', align: pw.TextAlign.center),
              dCell(r?.requestNumber ?? '', align: pw.TextAlign.center),
            ],
          ),
      ],
    );
  }
}
