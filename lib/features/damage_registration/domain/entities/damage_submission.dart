import 'dart:convert';
import 'package:equatable/equatable.dart';

/// Datos de una prenda dañada lista para enviar al servidor.
class DamageSubmission extends Equatable {
  final int workshopId;
  final int orderId;
  final int damageTypeId;
  final int quantity;
  final String? notes;

  /// Ruta local de la foto comprimida (subida por el background task).
  final String? localImagePath;
  final DateTime registeredAt;

  const DamageSubmission({
    required this.workshopId,
    required this.orderId,
    required this.damageTypeId,
    required this.quantity,
    this.notes,
    this.localImagePath,
    required this.registeredAt,
  });

  Map<String, dynamic> toJson() => {
        'workshop_id': workshopId,
        'order_id': orderId,
        'damage_type_id': damageTypeId,
        'quantity': quantity,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
        if (localImagePath != null) 'local_image_path': localImagePath,
        'registered_at': registeredAt.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  @override
  List<Object?> get props => [
        workshopId,
        orderId,
        damageTypeId,
        quantity,
        notes,
        localImagePath,
        registeredAt,
      ];
}
