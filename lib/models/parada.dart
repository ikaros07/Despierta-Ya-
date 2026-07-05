import 'package:latlong2/latlong.dart';

/// Una parada de transporte urbano. Compatible con el formato GTFS (stops.txt):
/// stop_id, stop_name, stop_lat, stop_lon.
class Parada {
  final String id;
  final String nombre;
  final double lat;
  final double lon;

  const Parada({
    required this.id,
    required this.nombre,
    required this.lat,
    required this.lon,
  });

  LatLng get punto => LatLng(lat, lon);

  factory Parada.fromGtfsRow(Map<String, String> row) {
    return Parada(
      id: row['stop_id'] ?? '',
      nombre: row['stop_name'] ?? 'Parada',
      lat: double.tryParse(row['stop_lat'] ?? '') ?? 0,
      lon: double.tryParse(row['stop_lon'] ?? '') ?? 0,
    );
  }
}
