import 'package:equatable/equatable.dart';

abstract class DamageRegistrationEvent extends Equatable {
  const DamageRegistrationEvent();

  @override
  List<Object?> get props => [];
}

/// Carga los tipos de daño del catálogo.
class LoadDamageTypesEvent extends DamageRegistrationEvent {
  final int workshopId;
  final int orderId;

  const LoadDamageTypesEvent({
    required this.workshopId,
    required this.orderId,
  });

  @override
  List<Object?> get props => [workshopId, orderId];
}

/// Inicia la captura de una foto desde cámara o galería.
class TakePhotoEvent extends DamageRegistrationEvent {
  final bool fromGallery;

  const TakePhotoEvent({this.fromGallery = false});

  @override
  List<Object?> get props => [fromGallery];
}

/// Elimina la foto actual (si hubo una capturada previamente).
class RemovePhotoEvent extends DamageRegistrationEvent {
  const RemovePhotoEvent();
}

/// Registra la prenda dañada en la cola de sync.
class SubmitDamageEvent extends DamageRegistrationEvent {
  final int damageTypeId;
  final int quantity;
  final String? notes;

  const SubmitDamageEvent({
    required this.damageTypeId,
    required this.quantity,
    this.notes,
  });

  @override
  List<Object?> get props => [damageTypeId, quantity, notes];
}
