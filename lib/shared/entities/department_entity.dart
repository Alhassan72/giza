import 'package:equatable/equatable.dart';

import 'process_entity.dart';

class DepartmentEntity extends Equatable {
  final int id;
  final String name;
  final String iconKey;
  final List<ProcessEntity> processes;

  const DepartmentEntity({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.processes,
  });

  @override
  List<Object?> get props => [id, name, iconKey, processes];
}
