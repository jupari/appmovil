import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';

/// DTO de User para serialización JSON.
/// Extiende la entidad de dominio agregando fromJson/toJson.
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    required super.workshopIds,
    required super.permissions,
    super.avatarUrl,
    super.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      workshopIds: (json['workshop_ids'] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList(),
      permissions: (json['permissions'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      avatarUrl: json['avatar_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'workshop_ids': workshopIds,
      'permissions': permissions,
      'avatar_url': avatarUrl,
      'is_active': isActive,
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      workshopIds: user.workshopIds,
      permissions: user.permissions,
      avatarUrl: user.avatarUrl,
      isActive: user.isActive,
    );
  }
}
