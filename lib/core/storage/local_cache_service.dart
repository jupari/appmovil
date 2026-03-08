import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Caché local de datos no sensibles (listas de talleres, órdenes, catálogos).
/// Usa [SharedPreferences] para almacenar JSON serializable.
/// Para datos sensibles (tokens, credenciales) usar [SecureStorageService].
class LocalCacheService {
  static const Duration _defaultTtl = Duration(hours: 6);

  final SharedPreferences _prefs;

  LocalCacheService(this._prefs);

  // ─── Escritura ─────────────────────────────────────────────────────────────

  Future<void> setJson(String key, dynamic value, {Duration? ttl}) async {
    final entry = _CacheEntry(
      data: value,
      expiresAt: DateTime.now().add(ttl ?? _defaultTtl),
    );
    await _prefs.setString(key, jsonEncode(entry.toJson()));
  }

  Future<void> setJsonList(
    String key,
    List<dynamic> value, {
    Duration? ttl,
  }) =>
      setJson(key, value, ttl: ttl);

  // ─── Lectura ───────────────────────────────────────────────────────────────

  /// Retorna el valor cacheado o null si no existe / está expirado.
  dynamic getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;

    try {
      final entry =
          _CacheEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (entry.isExpired) {
        _prefs.remove(key);
        return null;
      }
      return entry.data;
    } catch (_) {
      _prefs.remove(key);
      return null;
    }
  }

  List<dynamic>? getJsonList(String key) {
    final data = getJson(key);
    if (data is List) return data;
    return null;
  }

  bool hasValid(String key) => getJson(key) != null;

  // ─── Invalidación ──────────────────────────────────────────────────────────

  Future<void> remove(String key) => _prefs.remove(key);

  Future<void> removeAll(Iterable<String> keys) async {
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  /// Elimina todas las claves que empiezan con [prefix].
  Future<void> removeByPrefix(String prefix) async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(prefix)).toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  Future<void> clear() async {
    for (final key in _prefs.getKeys().toList()) {
      await _prefs.remove(key);
    }
  }
}

// ─── Modelo interno de entrada de caché ──────────────────────────────────────

class _CacheEntry {
  final dynamic data;
  final DateTime expiresAt;

  const _CacheEntry({required this.data, required this.expiresAt});

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toJson() => {
        'data': data,
        'expires_at': expiresAt.toIso8601String(),
      };

  factory _CacheEntry.fromJson(Map<String, dynamic> json) => _CacheEntry(
        data: json['data'],
        expiresAt: DateTime.parse(json['expires_at'] as String),
      );
}
