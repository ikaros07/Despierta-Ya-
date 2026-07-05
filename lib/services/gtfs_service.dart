import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;

import '../models/parada.dart';
import '../paradas_demo.dart';

/// Carga las paradas de la app.
///
/// Por defecto usa las paradas de demo (puntos reales de Cordoba capital) para
/// que la app funcione al instante. Si activas la carga del GTFS oficial, baja
/// el ZIP publicado por la Municipalidad de Cordoba en su portal de Gobierno
/// Abierto (datos abiertos) y parsea stops.txt.
///
/// Reemplaza [gtfsUrl] por la URL directa del ZIP del GTFS oficial cuando la
/// tengas (se obtiene desde el portal de datos abiertos de la ciudad).
class GtfsService {
  /// Pega aqui la URL directa del .zip del GTFS oficial de Cordoba.
  static const String gtfsUrl = '';

  /// Devuelve las paradas de demo (sin red).
  List<Parada> cargarDemo() => List.of(paradasDemo);

  /// Descarga y parsea el GTFS oficial. Devuelve las paradas de stops.txt.
  /// Si algo falla, cae en las paradas de demo para no dejar la app vacia.
  Future<List<Parada>> cargarDesdeGtfs() async {
    if (gtfsUrl.isEmpty) return cargarDemo();
    try {
      final resp = await http.get(Uri.parse(gtfsUrl));
      if (resp.statusCode != 200) return cargarDemo();

      final archive = ZipDecoder().decodeBytes(resp.bodyBytes);
      final stopsFile = archive.files.firstWhere(
        (f) => f.name.toLowerCase().endsWith('stops.txt'),
        orElse: () => throw Exception('stops.txt no encontrado en el GTFS'),
      );

      final content = String.fromCharCodes(stopsFile.content as List<int>);
      final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
          .convert(content);
      if (rows.isEmpty) return cargarDemo();

      final header = rows.first.map((e) => e.toString().trim()).toList();
      final iId = header.indexOf('stop_id');
      final iName = header.indexOf('stop_name');
      final iLat = header.indexOf('stop_lat');
      final iLon = header.indexOf('stop_lon');
      if (iLat < 0 || iLon < 0) return cargarDemo();

      final paradas = <Parada>[];
      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        if (row.length <= iLon) continue;
        paradas.add(Parada(
          id: iId >= 0 ? row[iId].toString() : 'p$r',
          nombre: iName >= 0 ? row[iName].toString() : 'Parada',
          lat: double.tryParse(row[iLat].toString()) ?? 0,
          lon: double.tryParse(row[iLon].toString()) ?? 0,
        ));
      }
      return paradas.isEmpty ? cargarDemo() : paradas;
    } catch (_) {
      return cargarDemo();
    }
  }
}
