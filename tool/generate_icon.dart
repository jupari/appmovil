// Script Dart para generar el ícono de la app SysWorks Talleres
// Genera app_icon.png (1024x1024) y app_icon_foreground.png (1024x1024)

import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  const primaryR = 0x15, primaryG = 0x65, primaryB = 0xC0;

  // ── 1. App Icon (cuadrado completo) ──────────────────────────────────────
  final icon = img.Image(width: size, height: size);
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      icon.setPixelRgba(x, y, primaryR, primaryG, primaryB, 255);
    }
  }
  _drawSW(icon, size, 255, 255, 255);

  final iconDir = Directory('assets/icons');
  if (!iconDir.existsSync()) iconDir.createSync(recursive: true);
  File('assets/icons/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  print('✓ assets/icons/app_icon.png generado');

  // ── 2. Foreground (letras blancas sobre transparente) ────────────────────
  final fg = img.Image(width: size, height: size);
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      fg.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
  _drawSW(fg, size, 255, 255, 255);
  File('assets/icons/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(fg));
  print('✓ assets/icons/app_icon_foreground.png generado');
}

void _drawSW(img.Image image, int size, int r, int g, int b) {
  // Grilla total: S=7cols, gap=1col, W=9cols = 17 cols de ancho, 8 filas
  // Block size: size * 0.6 / 17 para que ocupe ~60% del canvas
  const totalCols = 17;
  const totalRows = 8;
  final blockSize = (size * 0.55 / totalCols).floor();
  final totalW = totalCols * blockSize;
  final totalH = totalRows * blockSize;
  final offsetX = (size - totalW) ~/ 2;
  final offsetY = (size - totalH) ~/ 2;

  // Letra S (7 columnas)
  final sPattern = [
    [0, 1, 1, 1, 1, 1, 0],
    [1, 1, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 0, 0],
    [0, 1, 1, 1, 1, 0, 0],
    [0, 0, 0, 1, 1, 1, 0],
    [0, 0, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 0],
  ];

  // Letra W (9 columnas)
  final wPattern = [
    [1, 1, 0, 0, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 1, 0, 0, 1, 1],
    [1, 1, 0, 1, 1, 1, 0, 1, 1],
    [1, 1, 1, 1, 0, 1, 1, 1, 1],
    [1, 1, 1, 0, 0, 0, 1, 1, 1],
    [1, 1, 0, 0, 0, 0, 0, 1, 1],
  ];

  _drawPattern(image, sPattern, offsetX, offsetY, blockSize, r, g, b);
  // W offset: 7 cols (S) + 1 col (gap)
  _drawPattern(
      image, wPattern, offsetX + 8 * blockSize, offsetY, blockSize, r, g, b);
}

void _drawPattern(img.Image image, List<List<int>> pattern, int startX,
    int startY, int blockSize, int r, int g, int b) {
  for (int row = 0; row < pattern.length; row++) {
    for (int col = 0; col < pattern[row].length; col++) {
      if (pattern[row][col] == 1) {
        _fillBlock(image, startX + col * blockSize, startY + row * blockSize,
            blockSize, r, g, b);
      }
    }
  }
}

void _fillBlock(
    img.Image image, int x, int y, int blockSize, int r, int g, int b) {
  for (int dy = 0; dy < blockSize; dy++) {
    for (int dx = 0; dx < blockSize; dx++) {
      final px = x + dx;
      final py = y + dy;
      if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
        image.setPixelRgba(px, py, r, g, b, 255);
      }
    }
  }
}
