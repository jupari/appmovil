import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:sysworks_talleres/core/config/app_config.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';
import 'package:sysworks_talleres/app/router/route_args.dart';
import 'package:sysworks_talleres/app/router/route_guards.dart';

/// Página de escaneo QR / código de barras.
///
/// Recibe [ScannerContext] via [GoRouterState.extra].
/// Al detectar un código navega a [AppRoutes.registerOperation]
/// pasando [RegisterOperationArgs] como extra.
class ScannerPage extends StatefulWidget {
  final ScannerContext? scannerContext;

  const ScannerPage({super.key, this.scannerContext});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  late final MobileScannerController _controller;
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasScanned) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() => _hasScanned = true);
    await _controller.stop();

    final rawValue = barcode!.rawValue!;

    final pairingToken = _extractPairingToken(rawValue);
    if (AppConfig.enableWorkshopPairing && pairingToken != null) {
      await _handlePairing(pairingToken);
      return;
    }

    if (!mounted) return;

    final ctx = widget.scannerContext;

    if (ctx == null) {
      context.pop();
      return;
    }

    // Reemplazar la ruta del scanner por el formulario de registro
    context.pushReplacement(
      AppRoutes.registerOperation,
      extra: RegisterOperationArgs(
        workshopId: ctx.workshopId,
        orderId: ctx.orderId,
        scannedCode: rawValue,
      ),
    );
  }

  String? _extractPairingToken(String rawValue) {
    if (!rawValue.startsWith('swt://pair')) return null;

    final uri = Uri.tryParse(rawValue);
    final token = uri?.queryParameters['token'];
    if (token == null || token.trim().isEmpty) return null;

    return token.trim();
  }

  Future<void> _handlePairing(String pairingToken) async {
    final result = await sl<WorkshopsRepository>().pairDeviceByToken(pairingToken);

    result.fold(
      (failure) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );

        setState(() => _hasScanned = false);
        unawaited(_controller.start());
      },
      (_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dispositivo vinculado correctamente.')),
        );

        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Escanear código'),
        actions: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, value, __) => IconButton(
              icon: Icon(
                value.torchState == TorchState.on
                    ? Icons.flash_off_rounded
                    : Icons.flash_on_rounded,
                color: Colors.white,
              ),
              tooltip: 'Linterna',
              onPressed: _controller.toggleTorch,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Vista de la cámara
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          // Visor de enfoque
          Center(
            child: Container(
              width: 264,
              height: 264,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          // Esquinas decorativas
          Center(
            child: SizedBox(
              width: 264,
              height: 264,
              child: _ScannerCorners(),
            ),
          ),

          // Instrucción inferior
          Positioned(
            bottom: 56,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Apunta al código QR o de barras de la actividad',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decoración de esquinas como overlay del visor.
class _ScannerCorners extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    const length = 24.0;
    const width = 4.0;

    return Stack(
      children: [
        // Esquina superior izquierda
        Positioned(
          top: 0,
          left: 0,
          child: _Corner(
            color: color,
            length: length,
            width: width,
            topLeft: true,
          ),
        ),
        // Esquina superior derecha
        Positioned(
          top: 0,
          right: 0,
          child: _Corner(
            color: color,
            length: length,
            width: width,
            topRight: true,
          ),
        ),
        // Esquina inferior izquierda
        Positioned(
          bottom: 0,
          left: 0,
          child: _Corner(
            color: color,
            length: length,
            width: width,
            bottomLeft: true,
          ),
        ),
        // Esquina inferior derecha
        Positioned(
          bottom: 0,
          right: 0,
          child: _Corner(
            color: color,
            length: length,
            width: width,
            bottomRight: true,
          ),
        ),
      ],
    );
  }
}

class _Corner extends StatelessWidget {
  final Color color;
  final double length;
  final double width;
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  const _Corner({
    required this.color,
    required this.length,
    required this.width,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: length,
      height: length,
      child: CustomPaint(
        painter: _CornerPainter(
          color: color,
          strokeWidth: width,
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  _CornerPainter({
    required this.color,
    required this.strokeWidth,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    if (topLeft) {
      canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
      canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
    }
    if (topRight) {
      canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
      canvas.drawLine(
          Offset(size.width, 0), Offset(size.width, size.height), paint);
    }
    if (bottomLeft) {
      canvas.drawLine(
          Offset(0, size.height), Offset(size.width, size.height), paint);
      canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
    }
    if (bottomRight) {
      canvas.drawLine(
          Offset(0, size.height), Offset(size.width, size.height), paint);
      canvas.drawLine(
          Offset(size.width, 0), Offset(size.width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
