import 'package:equatable/equatable.dart';

/// Entidad de dominio para una actividad del catálogo de producción.
/// Ejemplo: "Costura manga", "Bordado logo", etc.
class Activity extends Equatable {
  final int id;
  final String code;
  final String name;
  final String? description;
  final double unitPrice;
  final bool isActive;

  const Activity({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.unitPrice = 0.0,
    this.isActive = true,
  });

  String get displayName =>
      code.isNotEmpty ? '$code — $name' : name;

  @override
  List<Object?> get props => [id, code, name, description, unitPrice, isActive];
}
