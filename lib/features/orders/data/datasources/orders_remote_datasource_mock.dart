import 'package:sysworks_talleres/features/catalog/data/models/workshop_operator_model.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sysworks_talleres/features/orders/data/models/production_order_model.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/order_status.dart';

/// Mock de OrdersRemoteDataSource para desarrollo sin backend.
final class OrdersRemoteDataSourceMock implements OrdersRemoteDataSource {
  static final _orders = {
    1: [
      // Órdenes del taller 1
      ProductionOrderModel(
        id: 101,
        workshopId: 1,
        orderCode: 'ORD-2024-001',
        garmentType: 'Camiseta Polo Cuello V',
        color: 'Azul Navy',
        totalUnits: 200,
        completedUnits: 145,
        costPerUnit: 14500,
        status: OrderStatus.inProgress,
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        deadline: DateTime.now().add(const Duration(days: 3)),
      ),
      ProductionOrderModel(
        id: 102,
        workshopId: 1,
        orderCode: 'ORD-2024-002',
        garmentType: 'Pantalón Jean Slim Fit',
        color: 'Negro',
        totalUnits: 150,
        completedUnits: 150,
        costPerUnit: 30000,
        status: OrderStatus.completed,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ProductionOrderModel(
        id: 103,
        workshopId: 1,
        orderCode: 'ORD-2024-003',
        garmentType: 'Sudadera con Capucha',
        color: 'Gris Jaspe',
        totalUnits: 100,
        completedUnits: 25,
        costPerUnit: 35000,
        status: OrderStatus.inProgress,
        startDate: DateTime.now().subtract(const Duration(days: 2)),
        deadline: DateTime.now().add(const Duration(days: 8)),
      ),
      ProductionOrderModel(
        id: 104,
        workshopId: 1,
        orderCode: 'ORD-2024-004',
        garmentType: 'Chaqueta Deportiva',
        color: 'Rojo',
        totalUnits: 80,
        completedUnits: 0,
        costPerUnit: 50000,
        status: OrderStatus.pending,
        startDate: DateTime.now().add(const Duration(days: 1)),
        deadline: DateTime.now().add(const Duration(days: 15)),
      ),
    ],
    2: [
      // Órdenes del taller 2
      ProductionOrderModel(
        id: 201,
        workshopId: 2,
        orderCode: 'ORD-2024-010',
        garmentType: 'Camisa Manga Larga',
        color: 'Blanco',
        totalUnits: 120,
        completedUnits: 90,
        costPerUnit: 20000,
        status: OrderStatus.inProgress,
        startDate: DateTime.now().subtract(const Duration(days: 4)),
        deadline: DateTime.now().add(const Duration(days: 2)),
      ),
      ProductionOrderModel(
        id: 202,
        workshopId: 2,
        orderCode: 'ORD-2024-011',
        garmentType: 'Falda Plisada',
        color: 'Verde Oliva',
        totalUnits: 60,
        completedUnits: 10,
        costPerUnit: 30000,
        status: OrderStatus.inProgress,
        startDate: DateTime.now().subtract(const Duration(days: 1)),
        deadline: DateTime.now().add(const Duration(days: 6)),
      ),
    ],
    3: [
      // Órdenes del taller 3
      ProductionOrderModel(
        id: 301,
        workshopId: 3,
        orderCode: 'ORD-2024-020',
        garmentType: 'Vestido Casual',
        color: 'Beige',
        totalUnits: 50,
        completedUnits: 50,
        costPerUnit: 50000,
        status: OrderStatus.completed,
        startDate: DateTime.now().subtract(const Duration(days: 15)),
        deadline: DateTime.now().subtract(const Duration(days: 2)),
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ],
  };

  @override
  Future<List<ProductionOrderModel>> getOrdersByWorkshop(int workshopId) async {
    await Future.delayed(const Duration(milliseconds: 700));
    return _orders[workshopId] ?? [];
  }

  @override
  Future<ProductionOrderModel> getOrderDetail(int orderId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    for (final workshopOrders in _orders.values) {
      try {
        return workshopOrders.firstWhere((o) => o.id == orderId);
      } catch (_) {
        continue;
      }
    }
    throw Exception('Orden $orderId no encontrada');
  }

  @override
  Future<ProductionOrderModel> updateStatus(int orderId, String status) async {
    await Future.delayed(const Duration(milliseconds: 400));
    // En mock simplemente retornamos el detalle sin cambiar nada
    return getOrderDetail(orderId);
  }

  @override
  Future<List<WorkshopOperatorModel>> getWorkshopOperators(int workshopId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final mockOperators = {
      1: [
        const WorkshopOperatorModel(id: 1, name: 'Juan Pérez', code: 'OP-001'),
        const WorkshopOperatorModel(id: 2, name: 'María García', code: 'OP-002'),
        const WorkshopOperatorModel(id: 3, name: 'Carlos López', code: 'OP-003'),
      ],
      2: [
        const WorkshopOperatorModel(id: 4, name: 'Ana Rodríguez', code: 'OP-004'),
        const WorkshopOperatorModel(id: 5, name: 'Pedro Martínez', code: 'OP-005'),
      ],
      3: [
        const WorkshopOperatorModel(id: 6, name: 'Laura Sánchez', code: 'OP-006'),
      ],
    };
    return mockOperators[workshopId] ?? [];
  }
}
