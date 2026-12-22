import '../../../../shared/entities/department_entity.dart';

abstract class SelectionRepository {
  Future<List<DepartmentEntity>> getDepartmentsWithProcesses();
}
