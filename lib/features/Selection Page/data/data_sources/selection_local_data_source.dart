import '../../../../core/database/app_database.dart';
import '../../../../shared/models/department_model.dart';
import '../../../../shared/models/process_model.dart';

abstract class SelectionLocalDataSource {
  Future<List<DepartmentModel>> getDepartmentsWithProcesses();
}

class SelectionLocalDataSourceImpl implements SelectionLocalDataSource {
  final AppDatabase database;

  const SelectionLocalDataSourceImpl(this.database);

  @override
  Future<List<DepartmentModel>> getDepartmentsWithProcesses() async {
    final db = await database.database;
    final departmentMaps = await db.query('departments', orderBy: 'id ASC');
    final processMaps = await db.query('processes', orderBy: 'id ASC');

    final processesByDept = <int, List<ProcessModel>>{};
    for (final map in processMaps) {
      final proc = ProcessModel.fromMap(map);
      processesByDept.putIfAbsent(proc.departmentId, () => []).add(proc);
    }

    return departmentMaps
        .map(
          (map) => DepartmentModel.fromMap(
            map,
            processesByDept[map['id'] as int] ?? const [],
          ),
        )
        .toList();
  }
}
