import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/device_status.dart';

abstract interface class WorkshopsRepository {
  /// Retorna los talleres accesibles por el usuario autenticado.
  /// [forceRefresh] true para forzar llamada al API ignorando la caché.
  Future<Either<Failure, List<Workshop>>> getWorkshops({
    bool forceRefresh = false,
  });

  /// Retorna el detalle de un taller específico.
  Future<Either<Failure, Workshop>> getWorkshopDetail(int workshopId);

  /// Vincula el dispositivo actual a un taller usando token QR.
  Future<Either<Failure, void>> pairDeviceByToken(String pairingToken);

  /// Consulta el estado de enrolamiento del dispositivo actual en el servidor.
  /// No requiere contexto de taller — solo el header X-Device-UUID.
  Future<Either<Failure, DeviceStatus>> checkDeviceStatus();
}
