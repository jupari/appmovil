import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/features/orders/data/models/production_order_model.dart';

abstract interface class OrdersRemoteDataSource {
  Future<List<ProductionOrderModel>> getOrdersByWorkshop(int workshopId);
  Future<ProductionOrderModel> getOrderDetail(int orderId);
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final ApiClient _apiClient;

  const OrdersRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<ProductionOrderModel>> getOrdersByWorkshop(int workshopId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.workshopOrders(workshopId),
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => ProductionOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductionOrderModel> getOrderDetail(int orderId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.orderDetail(orderId),
    );
    final data = response.data?['data'] as Map<String, dynamic>? ??
        response.data as Map<String, dynamic>;
    return ProductionOrderModel.fromJson(data);
  }
}
