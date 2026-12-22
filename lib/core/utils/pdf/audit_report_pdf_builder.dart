import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/entities/audit_report_entity.dart';
import '../../../shared/entities/audit_entity.dart';
import 'pdf_shared_widgets.dart';

class AuditReportPdfBuilder {
  AuditReportPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required AuditEntity audit,
    required AuditReportEntity report,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        textDirection: pw.TextDirection.rtl,
        build: (_) => [
          PdfSharedWidgets.buildOfficialFormHeader(
            formCode: 'QSE:04 / F: 10',
            dated: 'Dated: 18/8/2018',
            retention: '2 years',
            logoBytes: logoBytes,
          ),
          pw.SizedBox(height: 8),
          _buildTitle(),
          pw.SizedBox(height: 8),
          ..._buildBodySections(audit, report),
          _buildSignatureTable(),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildTitle() {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Text(
            'تقرير مراجعة جودة',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
              color: PdfSharedWidgets.maroon,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Audit Report',
            textDirection: pw.TextDirection.ltr,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildBodySections(
    AuditEntity audit,
    AuditReportEntity report,
  ) {
    final dateText = report.auditDate.isNotEmpty
        ? report.auditDate
        : (audit.actualDate.isEmpty ? audit.plannedDate : audit.actualDate);
    final numberText = report.auditNumber.isNotEmpty
        ? report.auditNumber
        : audit.auditNumber;

    return [
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.black, width: 0.9),
        columnWidths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(3),
        },
        children: [
          pw.TableRow(
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.black,
                          width: 0.7,
                        ),
                      ),
                    ),
                    child: pw.Text(
                      'تاريخ المراجعة : $dateText',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    child: pw.Text(
                      'رقم المراجعة : $numberText',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'اسم العمليات المراجع عليها : ${report.processName}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      _boxRow('الإدارة / القسم : ${report.departmentName}'),
      _boxRow('فريق المراجعة : ${report.auditTeam.replaceAll('\n', ' ، ')}'),
      _boxRow(
        'الحاضرين للجلسة الافتتاحية : ${report.openingAttendees.replaceAll('\n', ' ، ')}',
      ),
      _ownerRow(report),
      _boxRow(
        'عدد طلبات الإجراءات التصحيحية : (  ${report.nonConformitiesCount}  )',
        valueColor: report.nonConformitiesCount > 0
            ? PdfSharedWidgets.red
            : PdfColors.black,
      ),
      _sectionBox('ملخص المراجعة :', report.summary, minHeight: 110),
      _closingAttendeesBox(report.closingAttendees),
      _sectionBox('نقاط القوة :', report.strengths, minHeight: 60),
      _sectionBox(
        'فرص التحسين الممكنة / ملاحظات عامة :',
        report.improvementOpportunities,
        minHeight: 65,
      ),
    ];
  }

  static pw.Widget _ownerRow(AuditReportEntity report) {
    return pw.Table(
      border: PdfSharedWidgets.openTopTableBorder,
      columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              child: pw.Text(
                'الوظيفة : ${report.processOwnerTitle}',
                style: const pw.TextStyle(fontSize: 9.5),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              child: pw.Text(
                'مسؤول العملية : ${report.processOwner}',
                style: const pw.TextStyle(fontSize: 9.5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _boxRow(String text, {PdfColor? valueColor}) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: PdfSharedWidgets.stackedBoxDecoration(),
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9.5,
          color: valueColor ?? PdfColors.black,
          fontWeight: valueColor != null
              ? pw.FontWeight.bold
              : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _sectionBox(
    String title,
    String content, {
    required double minHeight,
  }) {
    return pw.Container(
      constraints: pw.BoxConstraints(minHeight: minHeight),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: PdfSharedWidgets.stackedBoxDecoration(),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfSharedWidgets.maroon,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            content.isEmpty ? '—' : content,
            style: const pw.TextStyle(
              fontSize: 9.5,
              lineSpacing: 3,
              color: PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _closingAttendeesBox(String raw) {
    final lines = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final formatted = lines.isEmpty
        ? const ['1-', '2-']
        : [for (var i = 0; i < lines.length; i++) '${i + 1}- ${lines[i]}'];

    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 52),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: PdfSharedWidgets.stackedBoxDecoration(),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'الحاضرين للجلسة الختامية :  ',
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfSharedWidgets.maroon,
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final line in formatted)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 3),
                    child: pw.Text(
                      line,
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSignatureTable() {
    return pw.Table(
      border: PdfSharedWidgets.openTopTableBorder,
      columnWidths: const {
        0: pw.FlexColumnWidth(1.5),
        1: pw.FlexColumnWidth(2.5),
        2: pw.FlexColumnWidth(1.5),
        3: pw.FlexColumnWidth(2.5),
      },
      children: [
        pw.TableRow(
          children: [
            _signatureCell('التاريخ    /    /'),
            _signatureCell(
              '(                    )\nمراجعة : مدير النظم المتكاملة',
            ),
            _signatureCell('التاريخ    /    /'),
            _signatureCell('(                    )\nإعداد : فريق المراجعة'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _signatureCell(String text) {
    return pw.Container(
      height: 44,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }
}
