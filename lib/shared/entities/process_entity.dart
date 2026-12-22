import 'package:equatable/equatable.dart';

class ProcessEntity extends Equatable {
  final int id;
  final int departmentId;
  final String name;
  final String code;
  final String description;

  const ProcessEntity({
    required this.id,
    required this.departmentId,
    required this.name,
    required this.code,
    required this.description,
  });

  @override
  List<Object?> get props => [id, departmentId, name, code, description];
}
