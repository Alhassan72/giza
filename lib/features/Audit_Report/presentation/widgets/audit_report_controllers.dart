import 'package:flutter/material.dart';

import '../../../../shared/entities/audit_report_entity.dart';

class AuditReportControllers {
  final auditNumber = TextEditingController();
  final auditDate = TextEditingController();
  final processName = TextEditingController();
  final departmentName = TextEditingController();
  final List<TextEditingController> auditTeam = [];
  final List<TextEditingController> openingAttendees = [];
  final List<TextEditingController> closingAttendees = [];
  final processOwner = TextEditingController();
  final processOwnerTitle = TextEditingController();
  final summary = TextEditingController();
  final positiveNotes = TextEditingController();
  final strengths = TextEditingController();
  final improvement = TextEditingController();

  int? _hydratedId;

  void _hydrateList(List<TextEditingController> target, String raw) {
    for (final c in target) {
      c.dispose();
    }
    target.clear();
    final lines = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      target.add(TextEditingController());
    } else {
      target.addAll(lines.map((l) => TextEditingController(text: l)));
    }
  }

  void hydrateIfNeeded(AuditReportEntity report) {
    if (_hydratedId == report.auditId) return;
    _hydratedId = report.auditId;
    auditNumber.text = report.auditNumber;
    auditDate.text = report.auditDate;
    processName.text = report.processName;
    departmentName.text = report.departmentName;
    processOwner.text = report.processOwner;
    processOwnerTitle.text = report.processOwnerTitle;
    summary.text = report.summary;
    positiveNotes.text = report.positiveNotes;
    strengths.text = report.strengths;
    improvement.text = report.improvementOpportunities;

    _hydrateList(auditTeam, report.auditTeam);
    _hydrateList(openingAttendees, report.openingAttendees);
    _hydrateList(closingAttendees, report.closingAttendees);
  }

  String _joinList(List<TextEditingController> list) =>
      list.map((c) => c.text.trim()).where((t) => t.isNotEmpty).join('\n');

  AuditReportEntity applyTo(AuditReportEntity current) {
    return current.copyWith(
      auditNumber: auditNumber.text,
      auditDate: auditDate.text,
      processName: processName.text,
      departmentName: departmentName.text,
      auditTeam: _joinList(auditTeam),
      openingAttendees: _joinList(openingAttendees),
      closingAttendees: _joinList(closingAttendees),
      processOwner: processOwner.text,
      processOwnerTitle: processOwnerTitle.text,
      summary: summary.text,
      positiveNotes: positiveNotes.text,
      strengths: strengths.text,
      improvementOpportunities: improvement.text,
    );
  }

  void dispose() {
    for (final c in [
      auditNumber,
      auditDate,
      processName,
      departmentName,
      ...auditTeam,
      ...openingAttendees,
      ...closingAttendees,
      processOwner,
      processOwnerTitle,
      summary,
      positiveNotes,
      strengths,
      improvement,
    ]) {
      c.dispose();
    }
  }
}
