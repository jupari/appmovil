import 'package:flutter/material.dart';

/// Paleta de colores SysWorks-Talleres.
/// Diseñada para entornos industriales: alto contraste,
/// legibilidad con luz solar y soporte full para modo oscuro.
abstract final class AppColors {
  // ─── Primario: Azul Industrial ─────────────────────────────────────────────
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF5E92F3);
  static const Color primaryDark = Color(0xFF003C8F);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ─── Secundario: Naranja Operacional ──────────────────────────────────────
  static const Color secondary = Color(0xFFE65100);
  static const Color secondaryLight = Color(0xFFFF833A);
  static const Color secondaryDark = Color(0xFFAC1900);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // ─── Superficies (Light) ──────────────────────────────────────────────────
  static const Color surface = Color(0xFFF8F9FA);
  static const Color surfaceVariant = Color(0xFFE8EAF6);
  static const Color background = Color(0xFFF1F3F4);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onBackground = Color(0xFF1C1B1F);

  // ─── Superficies (Dark) ───────────────────────────────────────────────────
  static const Color surfaceDark = Color(0xFF1E1E2E);
  static const Color surfaceVariantDark = Color(0xFF2A2A3E);
  static const Color backgroundDark = Color(0xFF12121C);
  static const Color onSurfaceDark = Color(0xFFE6E1E5);

  // ─── Estados operacionales ────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF01579B);
  static const Color infoLight = Color(0xFFE1F5FE);

  // ─── Estado de sincronización ─────────────────────────────────────────────
  static const Color syncPending = Color(0xFFF57F17);
  static const Color syncOk = Color(0xFF2E7D32);
  static const Color syncFailed = Color(0xFFC62828);
  static const Color offline = Color(0xFF757575);

  // ─── Estados de órdenes de producción ────────────────────────────────────
  static const Color orderPending = Color(0xFF9E9E9E);
  static const Color orderInProgress = Color(0xFF1565C0);
  static const Color orderCompleted = Color(0xFF2E7D32);
  static const Color orderPaused = Color(0xFFF57F17);
  static const Color orderCancelled = Color(0xFFC62828);

  // ─── Neutros ──────────────────────────────────────────────────────────────
  static const Color neutral100 = Color(0xFFFFFFFF);
  static const Color neutral200 = Color(0xFFF5F5F5);
  static const Color neutral300 = Color(0xFFE0E0E0);
  static const Color neutral400 = Color(0xFFBDBDBD);
  static const Color neutral500 = Color(0xFF9E9E9E);
  static const Color neutral600 = Color(0xFF757575);
  static const Color neutral700 = Color(0xFF616161);
  static const Color neutral800 = Color(0xFF424242);
  static const Color neutral900 = Color(0xFF212121);
}
