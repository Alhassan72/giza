import 'package:equatable/equatable.dart';

class AuditReportEntity extends Equatable {
  final int? id;
  final int auditId;
  final String formCode;
  final String formDate;
  final String formRetention;
  final String auditNumber;
  final String auditDate;
  final String processName;
  final String departmentName;
  final String auditTeam;
  final String openingAttendees;
  final String closingAttendees;
  final String processOwner;
  final String processOwnerTitle;
  final int nonConformitiesCount;
  final String summary;
  final String positiveNotes;
  final String strengths;
  final String improvementOpportunities;
  final String updatedAt;

  const AuditReportEntity({
    this.id,
    required this.auditId,
    this.formCode = 'QSE:04 / F:10',
    this.formDate = '15/08/2018',
    this.formRetention = '2 Years',
    this.auditNumber = '',
    this.auditDate = '',
    required this.processName,
    required this.departmentName,
    required this.auditTeam,
    required this.openingAttendees,
    required this.closingAttendees,
    required this.processOwner,
    required this.processOwnerTitle,
    required this.nonConformitiesCount,
    required this.summary,
    required this.positiveNotes,
    required this.strengths,
    required this.improvementOpportunities,
    required this.updatedAt,
  });

  AuditReportEntity copyWith({
    int? id,
    int? auditId,
    String? formCode,
    String? formDate,
    String? formRetention,
    String? auditNumber,
    String? auditDate,
    String? processName,
    String? departmentName,
    String? auditTeam,
    String? openingAttendees,
    String? closingAttendees,
    String? processOwner,
    String? processOwnerTitle,
    int? nonConformitiesCount,
    String? summary,
    String? positiveNotes,
    String? strengths,
    String? improvementOpportunities,
    String? updatedAt,
  }) {
    return AuditReportEntity(
      id: id ?? this.id,
      auditId: auditId ?? this.auditId,
      formCode: formCode ?? this.formCode,
      formDate: formDate ?? this.formDate,
      formRetention: formRetention ?? this.formRetention,
      auditNumber: auditNumber ?? this.auditNumber,
      auditDate: auditDate ?? this.auditDate,
      processName: processName ?? this.processName,
      departmentName: departmentName ?? this.departmentName,
      auditTeam: auditTeam ?? this.auditTeam,
      openingAttendees: openingAttendees ?? this.openingAttendees,
      closingAttendees: closingAttendees ?? this.closingAttendees,
      processOwner: processOwner ?? this.processOwner,
      processOwnerTitle: processOwnerTitle ?? this.processOwnerTitle,
      nonConformitiesCount: nonConformitiesCount ?? this.nonConformitiesCount,
      summary: summary ?? this.summary,
      positiveNotes: positiveNotes ?? this.positiveNotes,
      strengths: strengths ?? this.strengths,
      improvementOpportunities:
          improvementOpportunities ?? this.improvementOpportunities,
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
    auditNumber,
    auditDate,
    processName,
    departmentName,
    auditTeam,
    openingAttendees,
    closingAttendees,
    processOwner,
    processOwnerTitle,
    nonConformitiesCount,
    summary,
    positiveNotes,
    strengths,
    improvementOpportunities,
    updatedAt,
  ];
}
