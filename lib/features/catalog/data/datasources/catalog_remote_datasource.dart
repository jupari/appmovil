import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/core/network/api_client.dart';

import 'package:sysworks_talleres/features/catalog/data/models/activity_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/damage_type_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/workshop_operator_model.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<ActivityModel>> getActivities();
  Future<List<WorkshopOperatorModel>> getOperators();
  Future<List<DamageTypeModel>> getDamageTypes();
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  final ApiClient _apiClient;

  const CatalogRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<ActivityModel>> getActivities() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.activities,
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WorkshopOperatorModel>> getOperators() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.operators,
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => WorkshopOperatorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<DamageTypeModel>> getDamageTypes() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.damageCatalog,
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => DamageTypeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
