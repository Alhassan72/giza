import '../entities/question_item_entity.dart';

class QuestionItemModel extends QuestionItemEntity {
  const QuestionItemModel({
    super.id,
    super.auditId,
    required super.itemNumber,
    required super.requirement,
    super.isCompliant,
    required super.physicalEvidence,
  });

  factory QuestionItemModel.fromEntity(QuestionItemEntity entity) {
    return QuestionItemModel(
      id: entity.id,
      auditId: entity.auditId,
      itemNumber: entity.itemNumber,
      requirement: entity.requirement,
      isCompliant: entity.isCompliant,
      physicalEvidence: entity.physicalEvidence,
    );
  }

  factory QuestionItemModel.fromMap(Map<String, dynamic> map) {
    final rawCompliant = map['is_compliant'] as int?;
    return QuestionItemModel(
      id: map['id'] as int?,
      auditId: map['audit_id'] as int?,
      itemNumber: map['item_number'] as int,
      requirement: map['requirement'] as String,
      isCompliant: rawCompliant == null ? null : rawCompliant == 1,
      physicalEvidence: map['physical_evidence'] as String,
    );
  }

  Map<String, dynamic> toMap(int targetAuditId) {
    return {
      'audit_id': targetAuditId,
      'item_number': itemNumber,
      'requirement': requirement,
      'is_compliant': isCompliant == null ? null : (isCompliant! ? 1 : 0),
      'physical_evidence': physicalEvidence,
    };
  }
}
