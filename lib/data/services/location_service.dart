import 'package:geolocator/geolocator.dart';

import '../../core/errors/app_exception.dart';

/// Recurso do dispositivo: GPS.
class LocationService {
  /// Pede permissão (se precisar) e devolve a posição atual.
  Future<({double latitude, double longitude})> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException(
        'O GPS está desligado. Ative a localização do aparelho.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const AppException('Permissão de localização negada.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
        'Permissão de localização bloqueada. Libere nas configurações do app.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } catch (_) {
      // Se demorar demais, tenta a última posição conhecida.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) {
        throw const AppException(
          'Não foi possível obter sua localização. Tente de novo.',
        );
      }
      return (latitude: last.latitude, longitude: last.longitude);
    }
  }
}
