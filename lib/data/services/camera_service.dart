import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';

/// Recurso do dispositivo: câmera e galeria de fotos.
class CameraService {
  CameraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Abre a câmera (ou a galeria) e devolve a foto comprimida em Base64.
  /// Retorna `null` se o usuário cancelar.
  Future<String?> pickPhotoBase64({required bool fromCamera}) async {
    try {
      final file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 45,
      );
      if (file == null) return null;

      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > AppConstants.maxPhotoBytes) {
        throw const AppException(
          'A foto ficou muito grande. Tente tirar outra.',
        );
      }
      return base64Encode(bytes);
    } on PlatformException catch (e) {
      if (e.code.contains('denied')) {
        throw const AppException(
          'Permissão negada. Libere o acesso à câmera/fotos nas configurações.',
        );
      }
      throw AppException('Não foi possível obter a foto (${e.code}).');
    }
  }
}
