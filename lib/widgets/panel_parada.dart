import 'package:flutter/material.dart';
import '../models/parada.dart';
import '../theme.dart';

class PanelParada extends StatefulWidget {
  final List<Parada> paradas;
  final Parada? seleccionada;
  final int radio;
  final bool alarmaActiva;
  final double? distanciaActual;
  final ValueChanged<Parada> onElegir;
  final ValueChanged<int> onRadio;
  final VoidCallback onActivar;
  final VoidCallback onCancelar;

  const PanelParada({
    super.key,
    required this.paradas,
    required this.seleccionada,
    required this.radio,
    required this.alarmaActiva,
    required this.distanciaActual,
    required this.onElegir,
    required this.onRadio,
    required this.onActivar,
    required this.onCancelar,
  });

  @override
  State<PanelParada> createState() => _PanelParadaState();
}

class _PanelParadaState extends State<PanelParada> {
  final _buscar = TextEditingController();
  bool _abriendoLista = false;

  List<Parada> get _filtradas {
    final q = _buscar.text.trim().toLowerCase();
    if (q.isEmpty) return widget.paradas;
    return widget.paradas
        .where((p) => p.nombre.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      decoration: const BoxDecoration(
        color: AppTheme.carbonAlto,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.cremaTenue.withOpacity(0.4),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            _buscador(),
            if (_abriendoLista) _listaParadas(),
            if (widget.seleccionada != null && !_abriendoLista) ...[
              const SizedBox(height: 16),
              _destinoElegido(),
              const SizedBox(height: 18),
              _controlRadio(),
              const SizedBox(height: 18),
              _boton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buscador() {
    return TextField(
      controller: _buscar,
      onTap: () => setState(() => _abriendoLista = true),
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: AppTheme.crema),
      decoration: InputDecoration(
        hintText: 'Buscar tu parada de bajada',
        hintStyle: const TextStyle(color: AppTheme.cremaTenue),
        prefixIcon: const Icon(Icons.search, color: AppTheme.cremaTenue),
        suffixIcon: _abriendoLista
            ? IconButton(
                icon: const Icon(Icons.close, color: AppTheme.cremaTenue),
                onPressed: () {
                  _buscar.clear();
                  setState(() => _abriendoLista = false);
                  FocusScope.of(context).unfocus();
                },
              )
            : null,
        filled: true,
        fillColor: AppTheme.carbon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _listaParadas() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 260),
      margin: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _filtradas.length,
        itemBuilder: (_, i) {
          final p = _filtradas[i];
          return ListTile(
            leading: const Icon(Icons.place, color: AppTheme.ambar),
            title: Text(p.nombre,
                style: const TextStyle(
                    color: AppTheme.crema, fontWeight: FontWeight.w600)),
            onTap: () {
              widget.onElegir(p);
              _buscar.text = p.nombre;
              setState(() => _abriendoLista = false);
              FocusScope.of(context).unfocus();
            },
          );
        },
      ),
    );
  }

  Widget _destinoElegido() {
    final d = widget.distanciaActual;
    return Row(
      children: [
        const Icon(Icons.flag, color: AppTheme.coral),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.seleccionada!.nombre,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800)),
              if (d != null)
                Text('A ${d.round()} m de tu parada',
                    style: const TextStyle(
                        color: AppTheme.cremaTenue, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _controlRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Avisame a',
                style: TextStyle(fontWeight: FontWeight.w700)),
            Text('${widget.radio} m antes',
                style: const TextStyle(
                    color: AppTheme.ambar, fontWeight: FontWeight.w800)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.ambar,
            inactiveTrackColor: AppTheme.carbon,
            thumbColor: AppTheme.ambar,
            overlayColor: AppTheme.ambar.withOpacity(0.2),
          ),
          child: Slider(
            value: widget.radio.toDouble(),
            min: 100,
            max: 1000,
            divisions: 18,
            onChanged: widget.alarmaActiva
                ? null
                : (v) => widget.onRadio(v.round()),
          ),
        ),
      ],
    );
  }

  Widget _boton() {
    if (widget.alarmaActiva) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coral),
          onPressed: widget.onCancelar,
          icon: const Icon(Icons.stop_circle, color: Colors.white),
          label: const Text('Cancelar alarma',
              style: TextStyle(color: Colors.white)),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: widget.onActivar,
        icon: const Icon(Icons.notifications_active),
        label: const Text('Activar alarma'),
      ),
    );
  }
}
