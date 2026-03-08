import 'package:equatable/equatable.dart';

/// Entidad de dominio para un operario asignado a un taller.
class WorkshopOperator extends Equatable {
  final int id;
  final String name;
  final String? code;
  final bool isActive;

  const WorkshopOperator({
    required this.id,
    required this.name,
    this.code,
    this.isActive = true,
  });

  String get displayName =>
      (code != null && code!.isNotEmpty) ? '$code — $name' : name;

  @override
  List<Object?> get props => [id, name, code, isActive];
}
