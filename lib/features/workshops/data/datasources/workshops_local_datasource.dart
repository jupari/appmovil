import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/core/storage/local_cache_service.dart';
import 'package:sysworks_talleres/features/workshops/data/models/workshop_model.dart';

abstract interface class WorkshopsLocalDataSource {
  List<WorkshopModel>? getCachedWorkshops();
  WorkshopModel? getCachedWorkshopDetail(int workshopId);
  Future<void> cacheWorkshops(List<WorkshopModel> workshops);
  Future<void> cacheWorkshopDetail(WorkshopModel workshop);
  Future<void> clearWorkshopsCache();
}

class WorkshopsLocalDataSourceImpl implements WorkshopsLocalDataSource {
  final LocalCacheService _cache;

  static const String _workshopsKey = '${AppConstants.cachePrefix}workshops_list';
  static String _detailKey(int id) => '${AppConstants.cachePrefix}workshop_$id';

  const WorkshopsLocalDataSourceImpl(this._cache);

  @override
  List<WorkshopModel>? getCachedWorkshops() {
    final list = _cache.getJsonList(_workshopsKey);
    if (list == null) return null;
    return list
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  WorkshopModel? getCachedWorkshopDetail(int workshopId) {
    final data = _cache.getJson(_detailKey(workshopId));
    if (data == null) return null;
    return WorkshopModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> cacheWorkshops(List<WorkshopModel> workshops) =>
      _cache.setJsonList(
        _workshopsKey,
        workshops.map((w) => w.toJson()).toList(),
      );

  @override
  Future<void> cacheWorkshopDetail(WorkshopModel workshop) =>
      _cache.setJson(_detailKey(workshop.id), workshop.toJson());

  @override
  Future<void> clearWorkshopsCache() =>
      _cache.removeByPrefix('${AppConstants.cachePrefix}workshop');
}
