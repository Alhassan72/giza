import '../../../../shared/entities/department_entity.dart';
import '../repositories/selection_repository.dart';

class GetDepartmentsWithProcessesUseCase {
  final SelectionRepository repository;

  const GetDepartmentsWithProcessesUseCase(this.repository);

  Future<List<DepartmentEntity>> call() {
    return repository.getDepartmentsWithProcesses();
  }
}
