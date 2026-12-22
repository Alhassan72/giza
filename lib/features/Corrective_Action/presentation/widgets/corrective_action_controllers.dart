import 'package:flutter/material.dart';

import '../../../../shared/entities/corrective_action_entity.dart';

class CorrectiveActionControllers {
  final requestNo = TextEditingController();
  final requestDate = TextEditingController();
  final internalNo = TextEditingController();
  final complaintsNo = TextEditingController();
  final mgmtNo = TextEditingController();
  final description = TextEditingController();
  final requesterName = TextEditingController();
  final requesterSig = TextEditingController();
  final immediateAction = TextEditingController();
  final rootCause = TextEditingController();
  final correctiveTaken = TextEditingController();
  final responsiblePerson = TextEditingController();
  final responsibleSig = TextEditingController();
  final expectedDate = TextEditingController();
  final followupDate1 = TextEditingController();
  final followupDate2 = TextEditingController();
  final completionDate = TextEditingController();
  final followupPerson = TextEditingController();
  final evidence = TextEditingController();
  final closingDate = TextEditingController();
  final managerSig = TextEditingController();

  int? _hydratedId;

  void hydrateIfNeeded(CorrectiveActionEntity r) {
    if (_hydratedId == r.id) return;
    _hydratedId = r.id;
    requestNo.text = r.requestNumber;
    requestDate.text = r.requestDate;
    internalNo.text = r.sourceInternalAuditNo;
    complaintsNo.text = r.sourceCustomerComplaintsNo;
    mgmtNo.text = r.sourceManagementReviewNo;
    description.text = r.nonConformityDescription;
    requesterName.text = r.requesterName;
    requesterSig.text = r.requesterSignature;
    immediateAction.text = r.immediateAction;
    rootCause.text = r.rootCause;
    correctiveTaken.text = r.correctiveActionTaken;
    responsiblePerson.text = r.responsiblePerson;
    responsibleSig.text = r.responsibleSignature;
    expectedDate.text = r.expectedDate;
    followupDate1.text = r.followupDate1;
    followupDate2.text = r.followupDate2;
    completionDate.text = r.completionDate;
    followupPerson.text = r.followupPerson;
    evidence.text = r.verificationEvidence;
    closingDate.text = r.closingDate;
    managerSig.text = r.managerSignature;
  }

  CorrectiveActionEntity applyTo(CorrectiveActionEntity current) {
    return current.copyWith(
      requestNumber: requestNo.text,
      requestDate: requestDate.text,
      sourceInternalAuditNo: internalNo.text,
      sourceCustomerComplaintsNo: complaintsNo.text,
      sourceManagementReviewNo: mgmtNo.text,
      nonConformityDescription: description.text,
      requesterName: requesterName.text,
      requesterSignature: requesterSig.text,
      immediateAction: immediateAction.text,
      rootCause: rootCause.text,
      correctiveActionTaken: correctiveTaken.text,
      responsiblePerson: responsiblePerson.text,
      responsibleSignature: responsibleSig.text,
      expectedDate: expectedDate.text,
      followupDate1: followupDate1.text,
      followupDate2: followupDate2.text,
      completionDate: completionDate.text,
      followupPerson: followupPerson.text,
      verificationEvidence: evidence.text,
      closingDate: closingDate.text,
      managerSignature: managerSig.text,
    );
  }

  void dispose() {
    for (final c in [
      requestNo,
      requestDate,
      internalNo,
      complaintsNo,
      mgmtNo,
      description,
      requesterName,
      requesterSig,
      immediateAction,
      rootCause,
      correctiveTaken,
      responsiblePerson,
      responsibleSig,
      expectedDate,
      followupDate1,
      followupDate2,
      completionDate,
      followupPerson,
      evidence,
      closingDate,
      managerSig,
    ]) {
      c.dispose();
    }
  }
}
