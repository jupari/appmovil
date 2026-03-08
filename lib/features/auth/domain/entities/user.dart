import 'package:equatable/equatable.dart';

/// Entidad de dominio User.
/// Clase pura de Dart — sin dependencias de Flutter, JSON ni base de datos.
class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;
  final List<int> workshopIds;
  final List<String> permissions;
  final String? avatarUrl;
  final bool isActive;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.workshopIds,
    required this.permissions,
    this.avatarUrl,
    this.isActive = true,
  });

  bool hasPermission(String permission) => permissions.contains(permission);

  bool hasWorkshopAccess(int workshopId) => workshopIds.contains(workshopId);

  bool get isCoordinator => role == 'coordinator';

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        workshopIds,
        permissions,
        avatarUrl,
        isActive,
      ];
}
