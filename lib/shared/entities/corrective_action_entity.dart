import 'package:equatable/equatable.dart';

class CorrectiveActionEntity extends Equatable {
  final int? id;
  final int? auditId;
  final String formCode;
  final String formDate;
  final String formRetention;
  final String requestNumber;
  final String requestDate;

  // 1- مصادر حالة عدم المطابقة
  final bool sourceInternalAudit;
  final String sourceInternalAuditNo;
  final bool sourceCustomerComplaints;
  final String sourceCustomerComplaintsNo;
  final bool sourceManagementReview;
  final String sourceManagementReviewNo;
  final bool sourceWorkEnv;
  final bool sourceNonConforming;
  final bool sourceEmployeeNotes;

  // 2- شرح حالة عدم المطابقة
  final String nonConformityDescription;
  final String requesterName;
  final String requesterUsername;
  final String requesterSignature;

  // 3- إجراء لحظي والسبب الجذري
  final String immediateAction;
  final String rootCause;

  // 4- الإجراء التصحيحي المتخذ
  final String correctiveActionTaken;
  final String responsiblePerson;
  final String responsibleSignature;
  final String expectedDate;

  // 5- متابعة الإجراء التصحيحي
  final String followupDate1;
  final String followupDate2;
  final String followupStatus; // 'effective', 'not_effective', 'needs_new', ''
  final String completionDate;
  final String followupPerson;

  // 6- دليل التأكد من الحل
  final String verificationEvidence;

  // 7- رأي مدير النظم المتكاملة
  final String managerOpinion; // 'approved', 'rejected', 'new_action', ''
  final String closingDate;
  final String managerSignature;

  final String notes;
  final String createdAt;
  final String updatedAt;

  const CorrectiveActionEntity({
    this.id,
    this.auditId,
    this.formCode = 'QSE:03 / F: 01',
    this.formDate = '15/08/2018',
    this.formRetention = '2 years',
    required this.requestNumber,
    required this.requestDate,
    this.sourceInternalAudit = false,
    this.sourceInternalAuditNo = '',
    this.sourceCustomerComplaints = false,
    this.sourceCustomerComplaintsNo = '',
    this.sourceManagementReview = false,
    this.sourceManagementReviewNo = '',
    this.sourceWorkEnv = false,
    this.sourceNonConforming = false,
    this.sourceEmployeeNotes = false,
    this.nonConformityDescription = '',
    this.requesterName = '',
    this.requesterUsername = '',
    this.requesterSignature = '',
    this.immediateAction = '',
    this.rootCause = '',
    this.correctiveActionTaken = '',
    this.responsiblePerson = '',
    this.responsibleSignature = '',
    this.expectedDate = '',
    this.followupDate1 = '',
    this.followupDate2 = '',
    this.followupStatus = '',
    this.completionDate = '',
    this.followupPerson = '',
    this.verificationEvidence = '',
    this.managerOpinion = '',
    this.closingDate = '',
    this.managerSignature = '',
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isClosed => closingDate.trim().isNotEmpty;

  CorrectiveActionEntity copyWith({
    int? id,
    int? auditId,
    String? formCode,
    String? formDate,
    String? formRetention,
    String? requestNumber,
    String? requestDate,
    bool? sourceInternalAudit,
    String? sourceInternalAuditNo,
    bool? sourceCustomerComplaints,
    String? sourceCustomerComplaintsNo,
    bool? sourceManagementReview,
    String? sourceManagementReviewNo,
    bool? sourceWorkEnv,
    bool? sourceNonConforming,
    bool? sourceEmployeeNotes,
    String? nonConformityDescription,
    String? requesterName,
    String? requesterUsername,
    String? requesterSignature,
    String? immediateAction,
    String? rootCause,
    String? correctiveActionTaken,
    String? responsiblePerson,
    String? responsibleSignature,
    String? expectedDate,
    String? followupDate1,
    String? followupDate2,
    String? followupStatus,
    String? completionDate,
    String? followupPerson,
    String? verificationEvidence,
    String? managerOpinion,
    String? closingDate,
    String? managerSignature,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return CorrectiveActionEntity(
      id: id ?? this.id,
      auditId: auditId ?? this.auditId,
      formCode: formCode ?? this.formCode,
      formDate: formDate ?? this.formDate,
      formRetention: formRetention ?? this.formRetention,
      requestNumber: requestNumber ?? this.requestNumber,
      requestDate: requestDate ?? this.requestDate,
      sourceInternalAudit: sourceInternalAudit ?? this.sourceInternalAudit,
      sourceInternalAuditNo:
          sourceInternalAuditNo ?? this.sourceInternalAuditNo,
      sourceCustomerComplaints:
          sourceCustomerComplaints ?? this.sourceCustomerComplaints,
      sourceCustomerComplaintsNo:
          sourceCustomerComplaintsNo ?? this.sourceCustomerComplaintsNo,
      sourceManagementReview:
          sourceManagementReview ?? this.sourceManagementReview,
      sourceManagementReviewNo:
          sourceManagementReviewNo ?? this.sourceManagementReviewNo,
      sourceWorkEnv: sourceWorkEnv ?? this.sourceWorkEnv,
      sourceNonConforming: sourceNonConforming ?? this.sourceNonConforming,
      sourceEmployeeNotes: sourceEmployeeNotes ?? this.sourceEmployeeNotes,
      nonConformityDescription:
          nonConformityDescription ?? this.nonConformityDescription,
      requesterName: requesterName ?? this.requesterName,
      requesterUsername: requesterUsername ?? this.requesterUsername,
      requesterSignature: requesterSignature ?? this.requesterSignature,
      immediateAction: immediateAction ?? this.immediateAction,
      rootCause: rootCause ?? this.rootCause,
      correctiveActionTaken:
          correctiveActionTaken ?? this.correctiveActionTaken,
      responsiblePerson: responsiblePerson ?? this.responsiblePerson,
      responsibleSignature: responsibleSignature ?? this.responsibleSignature,
      expectedDate: expectedDate ?? this.expectedDate,
      followupDate1: followupDate1 ?? this.followupDate1,
      followupDate2: followupDate2 ?? this.followupDate2,
      followupStatus: followupStatus ?? this.followupStatus,
      completionDate: completionDate ?? this.completionDate,
      followupPerson: followupPerson ?? this.followupPerson,
      verificationEvidence: verificationEvidence ?? this.verificationEvidence,
      managerOpinion: managerOpinion ?? this.managerOpinion,
      closingDate: closingDate ?? this.closingDate,
      managerSignature: managerSignature ?? this.managerSignature,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    auditId,
    formCode,
    formDate,
    formRetention,
    requestNumber,
    requestDate,
    sourceInternalAudit,
    sourceInternalAuditNo,
    sourceCustomerComplaints,
    sourceCustomerComplaintsNo,
    sourceManagementReview,
    sourceManagementReviewNo,
    sourceWorkEnv,
    sourceNonConforming,
    sourceEmployeeNotes,
    nonConformityDescription,
    requesterName,
    requesterUsername,
    requesterSignature,
    immediateAction,
    rootCause,
    correctiveActionTaken,
    responsiblePerson,
    responsibleSignature,
    expectedDate,
    followupDate1,
    followupDate2,
    followupStatus,
    completionDate,
    followupPerson,
    verificationEvidence,
    managerOpinion,
    closingDate,
    managerSignature,
    notes,
    createdAt,
    updatedAt,
  ];
}
