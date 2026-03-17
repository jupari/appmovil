// ─── Endpoints de la API REST (Laravel 10) ───────────────────────────────────
// La URL base se lee desde AppConfig, que a su vez usa --dart-define.
// No modificar este archivo para cambiar el servidor — usar dart-define.*.json.

import 'package:sysworks_talleres/core/config/app_config.dart';

abstract final class ApiEndpoints {
  // ─── Base ─────────────────────────────────────────────────────────────────
  static String get baseUrl => AppConfig.apiBaseUrl;

  // ─── Auth ─────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';

  // ─── Talleres ─────────────────────────────────────────────────────────────
  static const String workshops = '/workshops';
  static const String workshopsPair = '/workshops/pair';
  static String workshopDetail(int id) => '/workshops/$id';
  static String workshopOperators(int id) => '/workshops/$id/operators';
  static String workshopOrders(int id) => '/workshops/$id/orders';
  static String workshopAuthorize(int id) => '/workshops/$id/authorize';

  // ─── Órdenes de producción ────────────────────────────────────────────────
  static const String productionOrders = '/production-orders';
  static String orderDetail(int id) => '/production-orders/$id';
  static String orderActivities(int id) => '/production-orders/$id/activities';
  static String orderStatus(int id) => '/production-orders/$id/status';

  // ─── Operaciones ──────────────────────────────────────────────────────────
  static const String operations = '/operations';
  static String operationDetail(String localId) => '/operations/$localId';
  static const String operationsBulk = '/operations/bulk';

  // ─── Prendas dañadas ──────────────────────────────────────────────────────
  static const String damagedGarments = '/damaged-garments';
  static const String damagedGarmentsBulk = '/damaged-garments/bulk';

  // ─── Evidencias fotográficas ──────────────────────────────────────────────
  static const String evidences = '/evidences';
  static String evidenceDetail(String id) => '/evidences/$id';

  // ─── Catálogos (se cachean localmente) ────────────────────────────────────
  static const String activities = '/catalog/activities';
  static const String operators = '/catalog/operators';
  static const String garmentReferences = '/catalog/garment-references';
  static const String damageCatalog = '/catalog/damage-types';

  // ─── Dispositivo ──────────────────────────────────────────────────────────
  static const String deviceStatus = '/device/status';

  // ─── Perfil ───────────────────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String accountStatus = '/profile/account-status';
  static const String syncStatus = '/profile/sync-status';
}
