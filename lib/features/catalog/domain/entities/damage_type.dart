import 'package:equatable/equatable.dart';

/// Entidad de dominio para un tipo de daño en prenda.
class DamageType extends Equatable {
  final int id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;

  const DamageType({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
  });

  String get displayName => code.isNotEmpty ? '$code — $name' : name;

  @override
  List<Object?> get props => [id, code, name, description, isActive];
}
