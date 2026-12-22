import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/entities/corrective_action_entity.dart';
import '../evidence_helper.dart';
import 'pdf_shared_widgets.dart';

class CorrectiveActionPdfBuilder {
  CorrectiveActionPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required CorrectiveActionEntity request,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textDirection: pw.TextDirection.rtl,
        build: (_) => [
          PdfSharedWidgets.buildOfficialFormHeader(
            formCode: 'QSE:03 / F: 01',
            dated: 'Dated: 18/8/2018',
            retention: '2 years',
            logoBytes: logoBytes,
          ),
          pw.SizedBox(height: 6),
          _buildTitleRow(request),
          pw.SizedBox(height: 6),
          _buildSection1Sources(request),
          _buildSection2Description(request),
          _buildSection3ImmediateAndRoot(request),
          _buildSection4CorrectiveAction(request),
          _buildSection5Followup(request),
          _buildSection6Evidence(request),
          _buildSection7ManagerOpinion(request),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildTitleRow(CorrectiveActionEntity r) {
    return pw.Center(
      child: pw.Text(
        'طلب إجراء تصحيحي رقم: ${r.requestNumber}   —   بتاريخ : ${r.requestDate}',
        style: pw.TextStyle(
          fontSize: 12.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfSharedWidgets.maroon,
        ),
      ),
    );
  }

  static pw.Widget _buildSection1Sources(CorrectiveActionEntity r) {
    return _borderedBox(
      topBorder: true,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('1- مصدر حالة عدم المطابقة:'),
          pw.SizedBox(height: 4),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _checkRow(
                      r.sourceInternalAudit,
                      'المراجعة الداخلية / جهة مانحة للأيزو رقم (${r.sourceInternalAuditNo.isEmpty ? '........' : r.sourceInternalAuditNo})',
                    ),
                    _checkRow(
                      r.sourceCustomerComplaints,
                      'شكاوى الزبائن رقم (${r.sourceCustomerComplaintsNo.isEmpty ? '........' : r.sourceCustomerComplaintsNo})',
                    ),
                    _checkRow(
                      r.sourceManagementReview,
                      'مراجعة الإدارة رقم (${r.sourceManagementReviewNo.isEmpty ? '........' : r.sourceManagementReviewNo})',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _plainLine('بيئة العمل / البنية الأساسية.'),
                    _plainLine('المنتجات غير المطابقة.'),
                    _plainLine('ملاحظات العاملين.'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection2Description(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('2- شرح حالة عدم المطابقة:'),
          pw.SizedBox(height: 4),
          pw.Container(
            constraints: const pw.BoxConstraints(minHeight: 54),
            child: pw.Text(
              r.nonConformityDescription.isEmpty
                  ? '—'
                  : r.nonConformityDescription,
              style: const pw.TextStyle(fontSize: 9, lineSpacing: 2.5),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  'إسم صاحب الطلب: ${r.requesterName}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'التوقيع: ${r.requesterSignature.isEmpty ? '................' : r.requesterSignature}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection3ImmediateAndRoot(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('3- إجراء لحظى :'),
          pw.SizedBox(height: 3),
          pw.Container(
            constraints: const pw.BoxConstraints(minHeight: 34),
            child: pw.Text(
              r.immediateAction.isEmpty ? '—' : r.immediateAction,
              style: const pw.TextStyle(fontSize: 9, lineSpacing: 2.5),
            ),
          ),
          pw.SizedBox(height: 4),
          _sectionTitle('السبب الجذرى للمشكلة:'),
          pw.SizedBox(height: 3),
          pw.Container(
            constraints: const pw.BoxConstraints(minHeight: 34),
            child: pw.Text(
              r.rootCause.isEmpty ? '—' : r.rootCause,
              style: const pw.TextStyle(fontSize: 9, lineSpacing: 2.5),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection4CorrectiveAction(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(
            '4- الإجراء التصحيحي المتخذ لمنع حصول المشكلة مرة أخرى:',
          ),
          pw.SizedBox(height: 4),
          pw.Container(
            constraints: const pw.BoxConstraints(minHeight: 46),
            child: pw.Text(
              r.correctiveActionTaken.isEmpty ? '—' : r.correctiveActionTaken,
              style: const pw.TextStyle(fontSize: 9, lineSpacing: 2.5),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  'الشخص المسئول عن اتخاذ الإجراء : ${r.responsiblePerson}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'التوقيع: ${r.responsibleSignature.isEmpty ? '...........' : r.responsibleSignature}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'التاريخ المتوقع للتنفيذ : ${r.expectedDate.isEmpty ? '   /   / 20' : r.expectedDate}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection5Followup(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            children: [
              _sectionTitle('5- متابعة الإجراء التصحيحي:  '),
              pw.Text(
                'بتاريخ : ${r.followupDate1.isEmpty ? '   /   / 20' : r.followupDate1}   &   بتاريخ : ${r.followupDate2.isEmpty ? '   /   / 20' : r.followupDate2}',
                style: const pw.TextStyle(fontSize: 8.5),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          _checkRow(r.followupStatus == 'effective', 'إنتهى وفعال ومرضى.'),
          _checkRow(r.followupStatus == 'not_effective', 'لم ينتهى وغير مرضى.'),
          _checkRow(r.followupStatus == 'needs_new', 'يحتاج اجراء جديد.'),
          pw.SizedBox(height: 4),
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  'تاريخ الإنتهاء من الاجراء: ${r.completionDate.isEmpty ? '   /   / 20' : r.completionDate}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
              pw.Expanded(
                child: pw.Text(
                  'الشخص المسئول عن المتابعة : ${r.followupPerson}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection6Evidence(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('6- دليل (أدلة) التأكد من الحل :'),
          pw.SizedBox(height: 3),
          pw.Container(
            constraints: const pw.BoxConstraints(minHeight: 28),
            child: pw.Text(
              r.verificationEvidence.isEmpty
                  ? '—'
                  : EvidenceHelper.displayText(r.verificationEvidence),
              style: const pw.TextStyle(fontSize: 9, lineSpacing: 2.5),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection7ManagerOpinion(CorrectiveActionEntity r) {
    return _borderedBox(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            children: [
              _sectionTitle('7- رأى مدير النظم المتكاملة:   '),
              _inlineCheck(r.managerOpinion == 'approved', 'موافق'),
              pw.SizedBox(width: 14),
              _inlineCheck(r.managerOpinion == 'rejected', 'غير موافق'),
              pw.SizedBox(width: 14),
              _inlineCheck(r.managerOpinion == 'new_action', 'إجراء جديد.'),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  'تاريخ الإغلاق: ${r.closingDate.isEmpty ? '   /   / 20' : r.closingDate}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
              pw.Expanded(
                child: pw.Text(
                  'توقيع مدير النظم المتكاملة: ( ${r.managerSignature.isEmpty ? '............' : r.managerSignature} )',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _borderedBox({
    required pw.Widget child,
    bool topBorder = false,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          top: topBorder
              ? const pw.BorderSide(color: PdfColors.black, width: 0.9)
              : pw.BorderSide.none,
          left: const pw.BorderSide(color: PdfColors.black, width: 0.9),
          right: const pw.BorderSide(color: PdfColors.black, width: 0.9),
          bottom: const pw.BorderSide(color: PdfColors.black, width: 0.9),
        ),
      ),
      child: child,
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 9.5,
        fontWeight: pw.FontWeight.bold,
        color: PdfSharedWidgets.maroon,
      ),
    );
  }

  static pw.Widget _plainLine(String label) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Text(label, style: const pw.TextStyle(fontSize: 8.5)),
    );
  }

  static pw.Widget _checkRow(bool checked, String label) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        children: [
          _checkBox(checked),
          pw.SizedBox(width: 6),
          pw.Expanded(
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 8.5)),
          ),
        ],
      ),
    );
  }

  static pw.Widget _inlineCheck(bool checked, String label) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        _checkBox(checked),
        pw.SizedBox(width: 4),
        pw.Text(label, style: const pw.TextStyle(fontSize: 8.5)),
      ],
    );
  }

  static pw.Widget _checkBox(bool checked) {
    return pw.Container(
      width: 10,
      height: 10,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.black, width: 0.8),
      ),
      child: checked
          ? PdfSharedWidgets.checkMarkPainter(color: PdfSharedWidgets.maroon)
          : pw.SizedBox(),
    );
  }
}
