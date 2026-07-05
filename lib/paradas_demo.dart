import 'models/parada.dart';

/// Paradas de DEMO ubicadas sobre puntos reales del centro de Cordoba capital
/// (plazas, avenidas y esquinas conocidas). Sirven para probar la app sin
/// descargar el GTFS completo. Para usar todas las paradas oficiales, activa
/// la carga del GTFS en Ajustes (ver GtfsService).
const List<Parada> paradasDemo = [
  Parada(id: 'demo-1', nombre: 'Plaza San Martin', lat: -31.41871, lon: -64.18102),
  Parada(id: 'demo-2', nombre: 'Catedral - Independencia', lat: -31.42010, lon: -64.18170),
  Parada(id: 'demo-3', nombre: 'Patio Olmos', lat: -31.42383, lon: -64.18452),
  Parada(id: 'demo-4', nombre: 'Plaza Velez Sarsfield', lat: -31.42560, lon: -64.18712),
  Parada(id: 'demo-5', nombre: 'Nueva Cordoba - Chacabuco', lat: -31.42910, lon: -64.18860),
  Parada(id: 'demo-6', nombre: 'Ciudad Universitaria', lat: -31.43860, lon: -64.19120),
  Parada(id: 'demo-7', nombre: 'Terminal de Omnibus', lat: -31.41940, lon: -64.17070),
  Parada(id: 'demo-8', nombre: 'Mercado Norte', lat: -31.41290, lon: -64.18280),
  Parada(id: 'demo-9', nombre: 'Plaza Colon', lat: -31.41190, lon: -64.19010),
  Parada(id: 'demo-10', nombre: 'Alta Cordoba - Estacion Mitre', lat: -31.40560, lon: -64.17960),
  Parada(id: 'demo-11', nombre: 'General Paz - 25 de Mayo', lat: -31.41680, lon: -64.17540),
  Parada(id: 'demo-12', nombre: 'Barrio Guemes - Paseo', lat: -31.42760, lon: -64.19260),
];
