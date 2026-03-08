import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:sysworks_talleres/features/catalog/data/models/activity_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/damage_type_model.dart';
import 'package:sysworks_talleres/features/catalog/data/models/workshop_operator_model.dart';

/// Mock de CatalogRemoteDataSource para desarrollo sin backend.
final class CatalogRemoteDataSourceMock implements CatalogRemoteDataSource {
  static final _activities = [
    ActivityModel(
      id: 1,
      code: 'COST-001',
      name: 'Costura básica',
      description: 'Costura recta de piezas simples',
      unitPrice: 1500,
      isActive: true,
    ),
    ActivityModel(
      id: 2,
      code: 'COST-002',
      name: 'Costura overlock',
      description: 'Terminación de bordes con overlock',
      unitPrice: 1200,
      isActive: true,
    ),
    ActivityModel(
      id: 3,
      code: 'PLAN-001',
      name: 'Planchado',
      description: 'Planchado y acabado final',
      unitPrice: 800,
      isActive: true,
    ),
    ActivityModel(
      id: 4,
      code: 'BORD-001',
      name: 'Bordado logo',
      description: 'Bordado de logo en pecho o manga',
      unitPrice: 2500,
      isActive: true,
    ),
    ActivityModel(
      id: 5,
      code: 'CORTE-001',
      name: 'Corte de tela',
      description: 'Corte de piezas según patrón',
      unitPrice: 1000,
      isActive: true,
    ),
    ActivityModel(
      id: 6,
      code: 'ENSAMBL-001',
      name: 'Ensamblaje completo',
      description: 'Unión de todas las piezas de la prenda',
      unitPrice: 3000,
      isActive: true,
    ),
    ActivityModel(
      id: 7,
      code: 'BOTON-001',
      name: 'Colocación de botones',
      description: 'Instalación de botones y ojales',
      unitPrice: 600,
      isActive: true,
    ),
    ActivityModel(
      id: 8,
      code: 'CREMALL-001',
      name: 'Instalación de cremallera',
      description: 'Coser cremallera en pantalones o chaquetas',
      unitPrice: 1800,
      isActive: true,
    ),
  ];

  static final _operators = [
    WorkshopOperatorModel(
      id: 1,
      name: 'Carmen López',
      code: 'OP-001',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 2,
      name: 'Pedro Ramírez',
      code: 'OP-002',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 3,
      name: 'Ana García',
      code: 'OP-003',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 4,
      name: 'Luis Martínez',
      code: 'OP-004',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 5,
      name: 'María Torres',
      code: 'OP-005',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 6,
      name: 'José Hernández',
      code: 'OP-006',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 7,
      name: 'Laura Gómez',
      code: 'OP-007',
      isActive: true,
    ),
    WorkshopOperatorModel(
      id: 8,
      name: 'Carlos Díaz',
      code: 'OP-008',
      isActive: true,
    ),
  ];

  static final _damageTypes = [
    DamageTypeModel(
      id: 1,
      code: 'MANCHA-001',
      name: 'Mancha de tinta',
      description: 'Mancha permanente por tinta o marcador',
      isActive: true,
    ),
    DamageTypeModel(
      id: 2,
      code: 'RASGAD-001',
      name: 'Rasgadura',
      description: 'Rasgadura en tela irreparable',
      isActive: true,
    ),
    DamageTypeModel(
      id: 3,
      code: 'QUEMAD-001',
      name: 'Quemadura',
      description: 'Quemadura por plancha o fricción',
      isActive: true,
    ),
    DamageTypeModel(
      id: 4,
      code: 'DESCOSER-001',
      name: 'Costura deshecha',
      description: 'Descosido grave que compromete la prenda',
      isActive: true,
    ),
    DamageTypeModel(
      id: 5,
      code: 'DESTIÑ-001',
      name: 'Desteñido',
      description: 'Pérdida de color en áreas visibles',
      isActive: true,
    ),
    DamageTypeModel(
      id: 6,
      code: 'CORTE-ERR',
      name: 'Error de corte',
      description: 'Corte incorrecto que inutiliza la pieza',
      isActive: true,
    ),
    DamageTypeModel(
      id: 7,
      code: 'MANCHA-ACEIT',
      name: 'Mancha de aceite',
      description: 'Mancha de aceite de máquina',
      isActive: true,
    ),
  ];

  @override
  Future<List<ActivityModel>> getActivities() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _activities;
  }

  @override
  Future<List<WorkshopOperatorModel>> getOperators() async {
    await Future.delayed(const Duration(milliseconds: 450));
    return _operators;
  }

  @override
  Future<List<DamageTypeModel>> getDamageTypes() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _damageTypes;
  }
}
