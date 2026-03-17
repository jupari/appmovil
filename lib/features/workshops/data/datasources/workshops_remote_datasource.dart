import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/features/workshops/data/models/workshop_model.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/device_status.dart';

abstract interface class WorkshopsRemoteDataSource {
  Future<List<WorkshopModel>> getWorkshops();
  Future<WorkshopModel> getWorkshopDetail(int workshopId);
  Future<void> pairDevice({
    required String pairingToken,
    required String deviceUuid,
    String? deviceName,
    required String platform,
    String? appVersion,
    String? osVersion,
  });
  Future<DeviceStatus> checkDeviceStatus();
}

class WorkshopsRemoteDataSourceImpl implements WorkshopsRemoteDataSource {
  final ApiClient _apiClient;

  const WorkshopsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<WorkshopModel>> getWorkshops() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.workshops,
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<WorkshopModel> getWorkshopDetail(int workshopId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.workshopDetail(workshopId),
    );
    final data = response.data?['data'] as Map<String, dynamic>? ??
        response.data as Map<String, dynamic>;
    return WorkshopModel.fromJson(data);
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
    await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.workshopsPair,
      data: {
        'pairing_token': pairingToken,
        'device_uuid': deviceUuid,
        'device_name': deviceName,
        'platform': platform,
        'app_version': appVersion,
        'os_version': osVersion,
      },
    );
  }

  @override
  Future<DeviceStatus> checkDeviceStatus() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.deviceStatus,
    );
    final data = response.data?['data'] as Map<String, dynamic>? ?? {};
    return DeviceStatus(
      enrolled: data['enrolled'] as bool? ?? false,
      active: data['active'] as bool? ?? false,
      status: data['status'] as String?,
    );
  }
}
