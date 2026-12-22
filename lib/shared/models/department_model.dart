import '../entities/department_entity.dart';
import 'process_model.dart';

class DepartmentModel extends DepartmentEntity {
  const DepartmentModel({
    required super.id,
    required super.name,
    required super.iconKey,
    required super.processes,
  });

  factory DepartmentModel.fromMap(
    Map<String, dynamic> map,
    List<ProcessModel> processes,
  ) {
    return DepartmentModel(
      id: map['id'] as int,
      name: map['name'] as String,
      iconKey: map['icon_key'] as String,
      processes: processes,
    );
  }
}
