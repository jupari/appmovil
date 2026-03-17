import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_remote_datasource.dart';
import 'package:sysworks_talleres/features/workshops/data/models/workshop_model.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop_status.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/device_status.dart';

/// Mock de WorkshopsRemoteDataSource para desarrollo sin backend.
final class WorkshopsRemoteDataSourceMock
    implements WorkshopsRemoteDataSource {
  static final _workshops = [
    const WorkshopModel(
      id: 1,
      name: 'Taller Confecciones Norte',
      code: 'TCN-001',
      address: 'Av. Principal #123, Bogotá',
      coordinatorName: 'Roberto Pérez',
      coordinatorPhone: '+57 300 123 4567',
      status: WorkshopStatus.active,
      activeOrdersCount: 12,
      totalOperatorsCount: 25,
      operatorIds: [1, 2, 3, 4, 5],
      lastSyncAt: null,
    ),
    const WorkshopModel(
      id: 2,
      name: 'Taller Textil Sur',
      code: 'TTS-002',
      address: 'Calle 45 #67-89, Medellín',
      coordinatorName: 'Ana García',
      coordinatorPhone: '+57 300 987 6543',
      status: WorkshopStatus.active,
      activeOrdersCount: 8,
      totalOperatorsCount: 18,
      operatorIds: [6, 7, 8],
      lastSyncAt: null,
    ),
    const WorkshopModel(
      id: 3,
      name: 'Taller Acabados Premium',
      code: 'TAP-003',
      address: 'Carrera 10 #20-30, Cali',
      coordinatorName: 'Carlos Martínez',
      coordinatorPhone: '+57 300 555 1234',
      status: WorkshopStatus.active,
      activeOrdersCount: 15,
      totalOperatorsCount: 30,
      operatorIds: [1, 2, 3, 4, 5, 6, 7, 8],
      lastSyncAt: null,
    ),
  ];

  @override
  Future<List<WorkshopModel>> getWorkshops() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _workshops;
  }

  @override
  Future<WorkshopModel> getWorkshopDetail(int workshopId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _workshops.firstWhere((w) => w.id == workshopId);
    } catch (_) {
      throw Exception('Taller con ID $workshopId no encontrado');
    }
  }

  @override
  Future<void> pairDevice({
    required String pairingToken,
    required String deviceUuid,
    String? deviceName,
    required String platform,
    String? appVersion,
    String? osVersion,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (pairingToken.trim().isEmpty) {
      throw Exception('Token inválido');
    }
  }

  @override
  Future<DeviceStatus> checkDeviceStatus() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const DeviceStatus(enrolled: true, active: true, status: 'active');
  }
}
