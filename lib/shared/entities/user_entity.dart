import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final int id;
  final String username;
  final String fullName;
  final String role;
  final String title;

  const UserEntity({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.title,
  });

  bool get isManager => role == 'manager';

  @override
  List<Object?> get props => [id, username, fullName, role, title];
}
