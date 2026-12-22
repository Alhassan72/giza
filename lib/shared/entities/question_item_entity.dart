import 'package:equatable/equatable.dart';

class QuestionItemEntity extends Equatable {
  final int? id;
  final int? auditId;
  final int itemNumber;
  final String requirement;
  final bool? isCompliant;
  final String physicalEvidence;

  const QuestionItemEntity({
    this.id,
    this.auditId,
    required this.itemNumber,
    required this.requirement,
    this.isCompliant,
    required this.physicalEvidence,
  });

  QuestionItemEntity copyWith({
    int? id,
    int? auditId,
    int? itemNumber,
    String? requirement,
    bool? isCompliant,
    bool clearCompliance = false,
    String? physicalEvidence,
  }) {
    return QuestionItemEntity(
      id: id ?? this.id,
      auditId: auditId ?? this.auditId,
      itemNumber: itemNumber ?? this.itemNumber,
      requirement: requirement ?? this.requirement,
      isCompliant: clearCompliance ? null : (isCompliant ?? this.isCompliant),
      physicalEvidence: physicalEvidence ?? this.physicalEvidence,
    );
  }

  @override
  List<Object?> get props => [
    id,
    auditId,
    itemNumber,
    requirement,
    isCompliant,
    physicalEvidence,
  ];
}
