/// Calculadora de costos de producción.
/// Lógica de negocio pura — sin dependencias de Flutter.
abstract final class CostCalculator {
  /// Costo de operaciones = cantidad × costo_unitario
  static double operationCost({
    required int quantity,
    required double unitCost,
  }) {
    assert(quantity >= 0, 'La cantidad no puede ser negativa');
    assert(unitCost >= 0, 'El costo unitario no puede ser negativo');
    return quantity * unitCost;
  }

  /// Costo de prenda dañada = cantidad × precio_unitario_prenda
  static double damagedGarmentCost({
    required int quantity,
    required double garmentUnitPrice,
  }) {
    assert(quantity >= 0);
    assert(garmentUnitPrice >= 0);
    return quantity * garmentUnitPrice;
  }

  /// Costo total de una orden = suma de costos de operaciones + costo de dañadas
  static double orderTotalCost({
    required double operationsCost,
    required double damagedCost,
  }) =>
      operationsCost + damagedCost;

  /// Costo neto facturable = total - costo de prendas dañadas
  static double billableCost({
    required double totalOperationsCost,
    required double damagedCost,
  }) {
    final result = totalOperationsCost - damagedCost;
    return result < 0 ? 0 : result;
  }

  /// Porcentaje de desperdicio
  static double wastePercentage({
    required int damagedCount,
    required int totalProduced,
  }) {
    if (totalProduced == 0) return 0;
    return (damagedCount / totalProduced) * 100;
  }

  /// Formato de moneda colombiana (COP)
  static String formatCurrency(double amount) {
    final formatted = amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return '\$$formatted';
  }
}
