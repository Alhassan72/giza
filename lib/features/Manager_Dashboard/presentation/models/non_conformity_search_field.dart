import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/evidence_helper.dart';

/// Fields available for filtering non-conformity items.
enum NonConformitySearchField {
  all('الكل'),
  itemNumber('رقم البند'),
  department('الإدارة / القسم'),
  process('العملية'),
  requirement('المتطلب'),
  auditNumber('رقم المراجعة'),
  auditor('المراجع');

  final String label;
  const NonConformitySearchField(this.label);

  bool matches(NonConformityItemSummary item, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    switch (this) {
      case NonConformitySearchField.itemNumber:
        return '${item.itemNumber}'.contains(q);
      case NonConformitySearchField.department:
        return item.departmentName.toLowerCase().contains(q);
      case NonConformitySearchField.process:
        return item.processName.toLowerCase().contains(q);
      case NonConformitySearchField.requirement:
        return item.requirement.toLowerCase().contains(q);
      case NonConformitySearchField.auditNumber:
        return item.auditNumber.toLowerCase().contains(q);
      case NonConformitySearchField.auditor:
        return item.auditorName.toLowerCase().contains(q);
      case NonConformitySearchField.all:
        return '${item.itemNumber}'.contains(q) ||
            item.departmentName.toLowerCase().contains(q) ||
            item.processName.toLowerCase().contains(q) ||
            item.requirement.toLowerCase().contains(q) ||
            item.auditNumber.toLowerCase().contains(q) ||
            item.auditorName.toLowerCase().contains(q) ||
            EvidenceHelper.displayText(item.physicalEvidence)
                .toLowerCase()
                .contains(q);
    }
  }
}
