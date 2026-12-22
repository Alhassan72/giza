import 'package:flutter_test/flutter_test.dart';
import 'package:review/core/utils/arabic_pdf_service.dart';
import 'package:review/shared/entities/audit_report_entity.dart';
import 'package:review/shared/entities/corrective_action_entity.dart';
import 'package:review/shared/entities/audit_entity.dart';
import 'package:review/shared/entities/question_item_entity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ArabicPdfService generates valid non-empty PDF bytes', () async {
    const audit = AuditEntity(
      id: 1,
      auditNumber: 'IA-2026-001',
      auditorId: 1,
      auditorName: 'م. أحمد محمود عبد الله',
      departmentId: 1,
      departmentName: 'النظم المتكاملة',
      processId: 1,
      processName: 'مراقبة الوثائق',
      processCode: 'QSE:04 / P:01',
      plannedDate: '2026/12/18',
      actualDate: '2026/12/18',
      auditeeName: 'م. حسن علي',
      status: 'قائمة الأسئلة قيد التنفيذ',
      createdAt: '2026-12-18',
      updatedAt: '2026-12-18',
    );

    const items = [
      QuestionItemEntity(
        itemNumber: 1,
        requirement: 'التحقق من وجود قائمة رئيسية محدثة لجميع الوثائق المعتمدة',
        isCompliant: true,
        physicalEvidence: 'تم الاطلاع على سجل الوثائق الرئيسي رقم QSE-ML-01',
      ),
      QuestionItemEntity(
        itemNumber: 2,
        requirement: 'التأكد من سحب الوثائق الملغاة من مواقع العمل',
        isCompliant: false,
        physicalEvidence: 'تم العثور على نسخة قديمة في صالة الغزل',
      ),
    ];

    final bytes = await ArabicPdfService.generateChecklistPdf(
      audit: audit,
      items: items,
    );

    expect(bytes, isNotEmpty);
    // PDF header starts with %PDF-
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('ArabicPdfService generates valid Audit Report PDF bytes', () async {
    const audit = AuditEntity(
      id: 1,
      auditNumber: 'IA-2026-001',
      auditorId: 1,
      auditorName: 'م. أحمد محمود عبد الله',
      departmentId: 1,
      departmentName: 'إدارة النظم المتكاملة',
      processId: 1,
      processName: 'مراقبة الوثائق',
      processCode: 'QSE:04 / P:01',
      plannedDate: '2026/12/18',
      actualDate: '2026/12/18',
      auditeeName: 'م. خالد مصطفى عبد الرحمن',
      status: 'تقرير المراجعة قيد التنفيذ',
      createdAt: '2026-12-18',
      updatedAt: '2026-12-18',
    );

    const report = AuditReportEntity(
      id: 1,
      auditId: 1,
      processName: 'مراقبة الوثائق',
      departmentName: 'إدارة النظم المتكاملة',
      auditTeam: 'م. طارق حسن إبراهيم، م. أحمد محمود عبد الله',
      openingAttendees: 'أ. سارة محمد علي، م. خالد مصطفى',
      closingAttendees: 'أ. سارة محمد علي، م. خالد مصطفى',
      processOwner: 'م. خالد مصطفى عبد الرحمن',
      processOwnerTitle: 'مسؤول الوثائق',
      nonConformitiesCount: 1,
      summary: 'تم تنفيذ المراجعة الداخلية على عملية مراقبة الوثائق.',
      positiveNotes: 'تعاون فريق العمل وسرعة استخراج السجلات.',
      strengths: 'انتظام التحديث السنوي لقائمة الوثائق الرئيسية.',
      improvementOpportunities: 'إجراء جولة تحقق شهرية على محطات العمل.',
      updatedAt: '2026-12-18',
    );

    final bytes = await ArabicPdfService.generateAuditReportPdf(
      audit: audit,
      report: report,
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test(
    'ArabicPdfService generates valid Corrective Action & Log PDFs',
    () async {
      const car = CorrectiveActionEntity(
        id: 1,
        auditId: 1,
        requestNumber: '1001',
        requestDate: '2026/12/19',
        sourceInternalAudit: true,
        sourceInternalAuditNo: 'IA-2026-001',
        nonConformityDescription: 'عدم مطابقة أحد متطلبات الجودة',
        requesterName: 'م. أحمد محمود عبد الله',
        responsiblePerson: 'مسؤول إدارة الإنتاج',
        expectedDate: '2026/12/28',
        followupDate1: '2026/12/26',
        followupStatus: 'effective',
        managerOpinion: 'approved',
        createdAt: '2026-12-19',
        updatedAt: '2026-12-19',
      );

      final carBytes = await ArabicPdfService.generateCorrectiveActionPdf(
        request: car,
      );
      expect(carBytes, isNotEmpty);
      expect(String.fromCharCodes(carBytes.take(5)), '%PDF-');

      final logBytes = await ArabicPdfService.generateCorrectiveActionsLogPdf(
        requests: const [car],
      );
      expect(logBytes, isNotEmpty);
      expect(String.fromCharCodes(logBytes.take(5)), '%PDF-');
    },
  );
}
