import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import 'package:sysworks_talleres/core/constants/app_constants.dart';

/// Captura, comprime y persiste evidencias fotográficas localmente.
///
/// El archivo comprimido se guarda en `<documents>/evidences/` con un UUID
/// como nombre. Se sincroniza al servidor desde el background task de evidencias.
class EvidenceService {
  final ImagePicker _picker = ImagePicker();
  static const _uuid = Uuid();

  /// Captura una foto y retorna la ruta local del archivo comprimido.
  ///
  /// Retorna `null` si el usuario cancela, deniega el permiso o falla
  /// la compresión.
  Future<String?> capturePhoto({bool fromGallery = false}) async {
    // Solicitar permiso antes de abrir la cámara / galería
    final permissionStatus = await _requestPermission(fromGallery);
    if (!permissionStatus) return null;

    final XFile? file = fromGallery
        ? await _picker.pickImage(source: ImageSource.gallery)
        : await _picker.pickImage(source: ImageSource.camera);

    if (file == null) return null;
    return _compressAndSave(file.path);
  }

  Future<bool> _requestPermission(bool fromGallery) async {
    final permission = fromGallery ? Permission.photos : Permission.camera;
    final status = await permission.request();
    return status.isGranted || status.isLimited;
  }

  Future<String?> _compressAndSave(String sourcePath) async {
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final original = img.decodeImage(bytes);
      if (original == null) return null;

      // Redimensionar al lado mayor manteniendo proporción
      final img.Image resized;
      if (original.width >= original.height) {
        resized = img.copyResize(
          original,
          width: AppConstants.imageMaxWidth,
        );
      } else {
        resized = img.copyResize(
          original,
          height: AppConstants.imageMaxHeight,
        );
      }

      final compressed = img.encodeJpg(
        resized,
        quality: AppConstants.imageQuality,
      );

      // Directorio persistente local para evidencias
      final dir = await getApplicationDocumentsDirectory();
      final evidencesDir = Directory(p.join(dir.path, 'evidences'));
      if (!evidencesDir.existsSync()) {
        await evidencesDir.create(recursive: true);
      }

      final filename = '${_uuid.v4()}.jpg';
      final savePath = p.join(evidencesDir.path, filename);
      await File(savePath).writeAsBytes(compressed);

      return savePath;
    } catch (_) {
      return null;
    }
  }

  /// Elimina una evidencia local. No lanza error si el archivo no existe.
  Future<void> deleteEvidence(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }
}
