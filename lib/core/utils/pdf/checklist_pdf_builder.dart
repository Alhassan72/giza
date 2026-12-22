import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/entities/audit_entity.dart';
import '../../../shared/entities/question_item_entity.dart';
import '../evidence_helper.dart';
import 'pdf_shared_widgets.dart';

class ChecklistPdfBuilder {
  ChecklistPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);
    final paddedItems = PdfSharedWidgets.padRows<QuestionItemEntity>(items, 16);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        textDirection: pw.TextDirection.rtl,
        header: (_) => _buildHeader(audit, logoBytes),
        footer: (ctx) => _buildFooter(audit, ctx),
        build: (_) => [_buildDataTable(paddedItems)],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(AuditEntity audit, Uint8List? logoBytes) {
    return PdfSharedWidgets.buildFormHeading(
      formCode: 'QSE:04 / F: 06',
      dated: 'Dated: 18/8/2018',
      retention: '1 year',
      title: 'قائمة الأسئلة',
      logoBytes: logoBytes,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(
              child: pw.Text(
                'رقم المراجعة : ${audit.auditNumber}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.black,
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'التاريخ المخطط : ${audit.plannedDate}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.black,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'إسم المراجع : ${audit.auditorName}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.black,
                ),
                textAlign: pw.TextAlign.left,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 0.9),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  'إسم العملية : ${audit.processName}',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'الكود : ${audit.processCode}',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                'إسم المراجع عليه : ${audit.auditeeName.isEmpty ? '........................' : audit.auditeeName}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.black,
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'الجهة المراجع عليها : ${audit.departmentName}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.black,
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        _buildTableHeader(),
      ],
    );
  }

  static pw.Widget _buildTableHeader() {
    return pw.Table(
      border: PdfSharedWidgets.outlinedTableBorder(),
      columnWidths: const {
        0: pw.FlexColumnWidth(3.3),
        1: pw.FlexColumnWidth(1.3),
        2: pw.FlexColumnWidth(3.5),
        3: pw.FlexColumnWidth(0.9),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            PdfSharedWidgets.tableHeaderCell('الدليل المادي'),
            PdfSharedWidgets.splitTableHeaderCell(
              title: 'المطابقة',
              cells: [
                PdfSharedWidgets.crossMarkPainter(),
                PdfSharedWidgets.checkMarkPainter(),
              ],
            ),
            PdfSharedWidgets.tableHeaderCell('المتطلبات'),
            PdfSharedWidgets.tableHeaderCell('رقم البند'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<QuestionItemEntity?> rows) {
    return pw.Table(
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      border: PdfSharedWidgets.dataTableBorder,
      columnWidths: const {
        0: pw.FlexColumnWidth(3.3),
        1: pw.FlexColumnWidth(0.65),
        2: pw.FlexColumnWidth(0.65),
        3: pw.FlexColumnWidth(3.5),
        4: pw.FlexColumnWidth(0.9),
      },
      children: [
        for (final item in rows)
          pw.TableRow(
            children: [
              PdfSharedWidgets.tableDataCell(
                item == null
                    ? ''
                    : EvidenceHelper.displayText(item.physicalEvidence),
              ),
              pw.Container(
                constraints: const pw.BoxConstraints(minHeight: 24),
                alignment: pw.Alignment.center,
                child: item?.isCompliant == false
                    ? PdfSharedWidgets.crossMarkPainter()
                    : pw.SizedBox(),
              ),
              pw.Container(
                constraints: const pw.BoxConstraints(minHeight: 24),
                alignment: pw.Alignment.center,
                child: item?.isCompliant == true
                    ? PdfSharedWidgets.checkMarkPainter()
                    : pw.SizedBox(),
              ),
              PdfSharedWidgets.tableDataCell(item?.requirement ?? ''),
              PdfSharedWidgets.tableDataCell(
                item == null ? '' : '${item.itemNumber}',
                align: pw.TextAlign.center,
              ),
            ],
          ),
      ],
    );
  }

  static pw.Widget _buildFooter(AuditEntity audit, pw.Context context) {
    final actualDateText = audit.actualDate.isEmpty
        ? '..... / ..... / .....'
        : audit.actualDate;

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'التاريخ الفعلي للمراجعة : $actualDateText',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
              pw.Text(
                'توقيع المراجع : ....................',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
              pw.Text(
                'توقيع رئيس الفريق للمراجعة : ....................',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }
}
