import '../entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required super.role,
    required super.title,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int,
      username: map['username'] as String,
      fullName: map['full_name'] as String,
      role: map['role'] as String,
      title: map['title'] as String,
    );
  }
}
