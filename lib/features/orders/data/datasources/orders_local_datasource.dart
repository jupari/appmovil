import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/core/storage/local_cache_service.dart';
import 'package:sysworks_talleres/features/orders/data/models/production_order_model.dart';

abstract interface class OrdersLocalDataSource {
  List<ProductionOrderModel>? getCachedOrders(int workshopId);
  Future<void> cacheOrders(int workshopId, List<ProductionOrderModel> orders);
  Future<void> clearOrdersCache(int workshopId);
}

class OrdersLocalDataSourceImpl implements OrdersLocalDataSource {
  final LocalCacheService _cache;

  static String _ordersKey(int workshopId) =>
      '${AppConstants.cachePrefix}orders_w$workshopId';

  const OrdersLocalDataSourceImpl(this._cache);

  @override
  List<ProductionOrderModel>? getCachedOrders(int workshopId) {
    final list = _cache.getJsonList(_ordersKey(workshopId));
    if (list == null) return null;
    return list
        .map((e) => ProductionOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheOrders(
    int workshopId,
    List<ProductionOrderModel> orders,
  ) =>
      _cache.setJsonList(
        _ordersKey(workshopId),
        orders.map((o) => o.toJson()).toList(),
        ttl: const Duration(days: AppConstants.ordersCacheDays),
      );

  @override
  Future<void> clearOrdersCache(int workshopId) =>
      _cache.remove(_ordersKey(workshopId));
}
