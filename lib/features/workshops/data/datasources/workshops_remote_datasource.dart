import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/features/workshops/data/models/workshop_model.dart';

abstract interface class WorkshopsRemoteDataSource {
  Future<List<WorkshopModel>> getWorkshops();
  Future<WorkshopModel> getWorkshopDetail(int workshopId);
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
}
