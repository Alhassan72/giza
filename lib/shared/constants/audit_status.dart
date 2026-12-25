/// Shared audit workflow status constants and helpers.
class AuditStatus {
  AuditStatus._();

  static const String inProgress = 'قيد التنفيذ';
  static const String checklistInProgress = 'قائمة الأسئلة قيد التنفيذ';
  static const String checklistCompleted = 'قائمة الأسئلة مكتملة';
  static const String reportInProgress = 'تقرير المراجعة قيد التنفيذ';
  static const String pendingApproval = 'تحت الانتظار';
  static const String needsRevision = 'تحتاج إعادة نظر';
  static const String reopened = 'مفتوحة للتعديل';
  static const String approved = 'تمت الموافقة';
  static const String completed = 'مكتملة';

  static const Set<String> lockingStatuses = {
    inProgress,
    checklistInProgress,
    checklistCompleted,
    reportInProgress,
    pendingApproval,
    needsRevision,
    approved,
    completed,
  };

  static bool isApproved(String status) =>
      status == approved || status == completed;

  static bool isRevision(String status) => status == needsRevision;

  static int progressFor(String status, {int questionsCount = 0}) {
    switch (status) {
      case approved:
      case completed:
        return 100;
      case pendingApproval:
        return 90;
      case reportInProgress:
        return 75;
      case needsRevision:
      case reopened:
        return 60;
      case checklistCompleted:
        return 50;
      case checklistInProgress:
        return questionsCount > 0 ? 30 : 15;
      case inProgress:
        return 15;
      default:
        return 0;
    }
  }
}
