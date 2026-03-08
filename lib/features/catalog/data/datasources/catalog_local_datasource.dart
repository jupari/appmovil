import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/core/storage/local_cache_service.dart';

import 'package:sysworks_talleres/features/catalog/data/models/activity_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/damage_type_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/workshop_operator_model.dart';

abstract interface class CatalogLocalDataSource {
  List<ActivityModel>? getCachedActivities();
  List<WorkshopOperatorModel>? getCachedOperators();
  List<DamageTypeModel>? getCachedDamageTypes();
  Future<void> cacheActivities(List<ActivityModel> activities);
  Future<void> cacheOperators(List<WorkshopOperatorModel> operators);
  Future<void> cacheDamageTypes(List<DamageTypeModel> types);
  Future<void> clearCache();
}

class CatalogLocalDataSourceImpl implements CatalogLocalDataSource {
  static const _activitiesKey =
      '${AppConstants.cachePrefix}catalog_activities';
  static const _operatorsKey = '${AppConstants.cachePrefix}catalog_operators';
  static const _damageTypesKey =
      '${AppConstants.cachePrefix}catalog_damage_types';
  static const _cacheTtl =
      Duration(days: AppConstants.operationsCacheDays);

  final LocalCacheService _cache;

  const CatalogLocalDataSourceImpl(this._cache);

  @override
  List<ActivityModel>? getCachedActivities() {
    final data = _cache.getJsonList(_activitiesKey);
    if (data == null) return null;
    return data
        .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  List<WorkshopOperatorModel>? getCachedOperators() {
    final data = _cache.getJsonList(_operatorsKey);
    if (data == null) return null;
    return data
        .map((e) => WorkshopOperatorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  List<DamageTypeModel>? getCachedDamageTypes() {
    final data = _cache.getJsonList(_damageTypesKey);
    if (data == null) return null;
    return data
        .map((e) => DamageTypeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheActivities(List<ActivityModel> activities) =>
      _cache.setJsonList(
        _activitiesKey,
        activities.map((a) => a.toJson()).toList(),
        ttl: _cacheTtl,
      );

  @override
  Future<void> cacheOperators(List<WorkshopOperatorModel> operators) =>
      _cache.setJsonList(
        _operatorsKey,
        operators.map((o) => o.toJson()).toList(),
        ttl: _cacheTtl,
      );

  @override
  Future<void> cacheDamageTypes(List<DamageTypeModel> types) =>
      _cache.setJsonList(
        _damageTypesKey,
        types.map((t) => t.toJson()).toList(),
        ttl: _cacheTtl,
      );

  @override
  Future<void> clearCache() =>
      _cache.removeAll([_activitiesKey, _operatorsKey, _damageTypesKey]);
}
