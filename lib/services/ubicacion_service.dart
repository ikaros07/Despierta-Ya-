import 'package:geolocator/geolocator.dart';

/// Encapsula el acceso al GPS: permisos y stream de posicion en vivo.
class UbicacionService {
  /// Pide permisos y verifica que el GPS este activo.
  /// Devuelve true si se puede usar la ubicacion.
  Future<bool> asegurarPermisos() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  Future<Position?> posicionActual() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  /// Stream de posiciones. Emite cuando el usuario se mueve [distanciaMin] metros.
  Stream<Position> stream({int distanciaMin = 10}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanciaMin,
      ),
    );
  }

  /// Distancia en metros entre dos puntos.
  static double metros(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}
