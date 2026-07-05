import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/parada.dart';
import '../services/alarma_service.dart';
import '../services/gtfs_service.dart';
import '../services/ubicacion_service.dart';
import '../theme.dart';
import '../widgets/panel_parada.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final _mapa = MapController();
  final _gtfs = GtfsService();
  final _ubic = UbicacionService();
  final _alarma = AlarmaService();

  List<Parada> _paradas = [];
  Parada? _seleccionada;
  LatLng? _miPosicion;
  StreamSubscription<Position>? _sub;

  int _radio = 300;        // metros para disparar la alarma
  bool _alarmaActiva = false;
  bool _sonando = false;
  double? _distanciaActual;

  static const _centroCba = LatLng(-31.4201, -64.1888);

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    await _alarma.init();
    await _alarma.pedirPermisos();
    final paradas = _gtfs.cargarDemo();
    setState(() => _paradas = paradas);

    if (await _ubic.asegurarPermisos()) {
      final pos = await _ubic.posicionActual();
      if (pos != null && mounted) {
        setState(() => _miPosicion = LatLng(pos.latitude, pos.longitude));
        _mapa.move(_miPosicion!, 14);
      }
    }
  }

  void _elegirParada(Parada p) {
    setState(() => _seleccionada = p);
    _mapa.move(p.punto, 15);
  }

  Future<void> _activarAlarma() async {
    if (_seleccionada == null) return;
    if (!await _ubic.asegurarPermisos()) {
      _aviso('Necesito permiso de ubicacion y el GPS activo para avisarte.');
      return;
    }
    setState(() => _alarmaActiva = true);

    _sub?.cancel();
    _sub = _ubic.stream(distanciaMin: 10).listen((pos) {
      final yo = LatLng(pos.latitude, pos.longitude);
      final d = UbicacionService.metros(
        yo.latitude, yo.longitude,
        _seleccionada!.lat, _seleccionada!.lon,
      );
      setState(() {
        _miPosicion = yo;
        _distanciaActual = d;
      });
      if (d <= _radio && !_sonando) {
        _sonando = true;
        _alarma.disparar(_seleccionada!.nombre);
      }
    });
  }

  Future<void> _cancelarAlarma() async {
    await _sub?.cancel();
    await _alarma.detener();
    setState(() {
      _alarmaActiva = false;
      _sonando = false;
      _distanciaActual = null;
    });
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: AppTheme.carbonAlto),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _construirMapa(),
          _encabezado(),
          if (_sonando) _bannerSonando(),
          Align(
            alignment: Alignment.bottomCenter,
            child: PanelParada(
              paradas: _paradas,
              seleccionada: _seleccionada,
              radio: _radio,
              alarmaActiva: _alarmaActiva,
              distanciaActual: _distanciaActual,
              onElegir: _elegirParada,
              onRadio: (v) => setState(() => _radio = v),
              onActivar: _activarAlarma,
              onCancelar: _cancelarAlarma,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirMapa() {
    return FlutterMap(
      mapController: _mapa,
      options: const MapOptions(
        initialCenter: _centroCba,
        initialZoom: 13,
        minZoom: 10,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'net.orqo.paraya',
          tileBuilder: (context, child, tile) {
            // Filtro oscuro para que el mapa combine con la identidad carbon.
            return ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                -0.7, 0, 0, 0, 235,
                0, -0.7, 0, 0, 210,
                0, 0, -0.7, 0, 175,
                0, 0, 0, 1, 0,
              ]),
              child: child,
            );
          },
        ),
        MarkerLayer(markers: _marcadores()),
        if (_miPosicion != null)
          MarkerLayer(markers: [
            Marker(
              point: _miPosicion!,
              width: 26,
              height: 26,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.ambar,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.carbon, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.ambar.withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ]),
      ],
    );
  }

  List<Marker> _marcadores() {
    return _paradas.map((p) {
      final sel = p.id == _seleccionada?.id;
      return Marker(
        point: p.punto,
        width: sel ? 44 : 30,
        height: sel ? 44 : 30,
        child: GestureDetector(
          onTap: () => _elegirParada(p),
          child: Icon(
            Icons.place,
            color: sel ? AppTheme.coral : AppTheme.cremaTenue,
            size: sel ? 44 : 30,
          ),
        ),
      );
    }).toList();
  }

  Widget _encabezado() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppTheme.ambar,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.notifications_active,
                  color: AppTheme.carbon, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('ParaYa',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.carbonAlto,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('Cordoba',
                  style: TextStyle(
                      color: AppTheme.cremaTenue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bannerSonando() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.only(top: 70),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.coral,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.directions_run, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Baja en ${_seleccionada?.nombre ?? ''}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
