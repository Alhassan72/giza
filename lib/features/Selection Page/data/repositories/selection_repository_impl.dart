import '../../../../shared/entities/department_entity.dart';
import '../../domain/repositories/selection_repository.dart';
import '../data_sources/selection_local_data_source.dart';

class SelectionRepositoryImpl implements SelectionRepository {
  final SelectionLocalDataSource localDataSource;

  const SelectionRepositoryImpl(this.localDataSource);

  @override
  Future<List<DepartmentEntity>> getDepartmentsWithProcesses() {
    return localDataSource.getDepartmentsWithProcesses();
  }
}
