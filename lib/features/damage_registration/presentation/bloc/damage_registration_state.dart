import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';

sealed class DamageRegistrationState extends Equatable {
  const DamageRegistrationState();

  @override
  List<Object?> get props => [];
}

final class DamageRegistrationInitial extends DamageRegistrationState {
  const DamageRegistrationInitial();
}

final class DamageRegistrationLoading extends DamageRegistrationState {
  const DamageRegistrationLoading();
}

/// Catálogo cargado y listo para completar el formulario.
///
/// El estado de la foto se gestiona aquí para dar feedback inmediato:
/// [isCapturingPhoto] = true mientras el picker está activo.
/// [localImagePath]   = ruta de la foto ya comprimida y guardada.
final class DamageRegistrationReady extends DamageRegistrationState {
  final int workshopId;
  final int orderId;
  final List<DamageType> damageTypes;
  final String? localImagePath;
  final bool isCapturingPhoto;
  final bool isSubmitting;

  const DamageRegistrationReady({
    required this.workshopId,
    required this.orderId,
    required this.damageTypes,
    this.localImagePath,
    this.isCapturingPhoto = false,
    this.isSubmitting = false,
  });

  DamageRegistrationReady copyWith({
    String? localImagePath,
    bool clearImage = false,
    bool? isCapturingPhoto,
    bool? isSubmitting,
  }) =>
      DamageRegistrationReady(
        workshopId: workshopId,
        orderId: orderId,
        damageTypes: damageTypes,
        localImagePath: clearImage ? null : (localImagePath ?? this.localImagePath),
        isCapturingPhoto: isCapturingPhoto ?? this.isCapturingPhoto,
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );

  @override
  List<Object?> get props => [
        workshopId,
        orderId,
        damageTypes,
        localImagePath,
        isCapturingPhoto,
        isSubmitting,
      ];
}

final class DamageRegistrationSuccess extends DamageRegistrationState {
  final bool wasOffline;

  const DamageRegistrationSuccess({this.wasOffline = false});

  @override
  List<Object?> get props => [wasOffline];
}

final class DamageRegistrationError extends DamageRegistrationState {
  final String message;

  const DamageRegistrationError(this.message);

  @override
  List<Object?> get props => [message];
}

final class DamageRegistrationEnrollmentRequired
    extends DamageRegistrationState {
  final int workshopId;
  final String message;

  const DamageRegistrationEnrollmentRequired({
    required this.workshopId,
    this.message =
        'Este dispositivo no está enrolado. Escanea el QR de vinculación para continuar.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}

final class DamageRegistrationDeviceRevoked extends DamageRegistrationState {
  final int workshopId;
  final String message;

  const DamageRegistrationDeviceRevoked({
    required this.workshopId,
    this.message =
        'Dispositivo revocado o inactivo. Contacta a tu administrador para reactivar el acceso.',
  });

  @override
  List<Object?> get props => [workshopId, message];
}
