import '../entities/process_entity.dart';

class ProcessModel extends ProcessEntity {
  const ProcessModel({
    required super.id,
    required super.departmentId,
    required super.name,
    required super.code,
    required super.description,
  });

  factory ProcessModel.fromMap(Map<String, dynamic> map) {
    return ProcessModel(
      id: map['id'] as int,
      departmentId: map['department_id'] as int,
      name: map['name'] as String,
      code: map['code'] as String,
      description: map['description'] as String,
    );
  }
}
