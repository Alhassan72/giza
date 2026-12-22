import 'package:equatable/equatable.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../shared/entities/department_entity.dart';
import '../../../../shared/entities/process_entity.dart';

abstract class SelectionState extends Equatable {
  const SelectionState();

  @override
  List<Object?> get props => [];
}

class SelectionInitial extends SelectionState {
  const SelectionInitial();
}

class SelectionLoading extends SelectionState {
  const SelectionLoading();
}

class SelectionLoaded extends SelectionState {
  final List<DepartmentEntity> departments;
  final DepartmentEntity? selectedDepartment;
  final ProcessEntity? selectedProcess;
  final Map<int, LockedProcessInfo> lockedProcesses;
  final String plannedDate;
  final String searchQuery;

  const SelectionLoaded({
    required this.departments,
    required this.selectedDepartment,
    required this.selectedProcess,
    this.lockedProcesses = const {},
    required this.plannedDate,
    this.searchQuery = '',
  });

  List<DepartmentEntity> get filteredDepartments {
    if (searchQuery.trim().isEmpty) return departments;
    final q = searchQuery.trim();
    return departments.where((d) {
      if (d.name.contains(q)) return true;
      return d.processes.any((p) => p.name.contains(q));
    }).toList();
  }

  SelectionLoaded copyWith({
    List<DepartmentEntity>? departments,
    DepartmentEntity? selectedDepartment,
    ProcessEntity? selectedProcess,
    Map<int, LockedProcessInfo>? lockedProcesses,
    bool clearProcess = false,
    String? plannedDate,
    String? searchQuery,
  }) {
    return SelectionLoaded(
      departments: departments ?? this.departments,
      selectedDepartment: selectedDepartment ?? this.selectedDepartment,
      selectedProcess: clearProcess
          ? null
          : (selectedProcess ?? this.selectedProcess),
      lockedProcesses: lockedProcesses ?? this.lockedProcesses,
      plannedDate: plannedDate ?? this.plannedDate,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    departments,
    selectedDepartment,
    selectedProcess,
    lockedProcesses,
    plannedDate,
    searchQuery,
  ];
}

class SelectionError extends SelectionState {
  final String message;

  const SelectionError(this.message);

  @override
  List<Object?> get props => [message];
}
