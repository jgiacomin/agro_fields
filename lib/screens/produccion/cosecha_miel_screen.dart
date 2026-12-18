import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/cosecha_miel_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/colmena_service.dart';
import 'cultivos_textos.dart' show numeroAgro;
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';

/// AF-199 (Concepto 25.66, 18/12/2026): "Cosecha de miel".
/// Del apiario a la sala de extracción: kilos de miel (lo único que se
/// pide), y si quiere, alzas, cera, sala, tambores y número del DT-e.
/// Abajo, las cosechas anteriores del lote y los kilos por colmena.
/// Devuelve true si se guardó.
class CosechaMielScreen extends StatefulWidget {
  final GrupoProductivo grupo;
  final List<UnidadProductiva> unidades;
  final String? unidadId;
  final int totalColmenas;

  const CosechaMielScreen({
    super.key,
    required this.grupo,
    required this.unidades,
    required this.unidadId,
    required this.totalColmenas,
  });

  @override
  State<CosechaMielScreen> createState() => _CosechaMielScreenState();
}

class _CosechaMielScreenState extends State<CosechaMielScreen> {
  final ColmenaService _servicio = ColmenaService();
  late final String cosechaId = _servicio.nuevoIdCosecha();

  final _kilos = TextEditingController();
  final _alzas = TextEditingController();
  final _cera = TextEditingController();
  final _sala = TextEditingController();
  final _tambores = TextEditingController();
  final _dte = TextEditingController();
  final _notas = TextEditingController();

  DateTime fecha = DateTime.now();
  bool guardando = false;
  List<CosechaMiel> anteriores = [];

  String get _apiario => widget.unidades
      .where((u) => u.unidadId == widget.unidadId)
      .map((u) => u.nombre)
      .firstWhere((_) => true, orElse: () => 'Sin apiario');

  @override
  void initState() {
    super.initState();
    _cargarAnteriores();
  }

  @override
  void dispose() {
    for (final c in [_kilos, _alzas, _cera, _sala, _tambores, _dte, _notas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cargarAnteriores() async {
    try {
      final lista = await _servicio.cosechasDeGrupo(
          widget.grupo.activoAgroId, widget.grupo.grupoId);
      if (!mounted) return;
      setState(() => anteriores = lista);
      // La sala de la última vez, para no escribirla de nuevo.
      if (lista.isNotEmpty && (lista.first.salaExtraccion ?? '').isNotEmpty) {
        _sala.text = lista.first.salaExtraccion!;
      }
    } catch (_) {
      // Sin señal: se puede cargar igual; la historia se ve después.
    }
  }

  double? _decimal(TextEditingController c) {
    final t = c.text.trim().replaceAll('.', '').replaceAll(',', '.');
    return t.isEmpty ? null : double.tryParse(t);
  }

  int? _entero(TextEditingController c) {
    final t = c.text.trim().replaceAll('.', '');
    return t.isEmpty ? null : int.tryParse(t);
  }

  String? _texto(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: fecha,
      firstDate: DateTime(hoy.year - 5),
      lastDate: hoy,
      helpText: '¿Cuándo cosechaste?',
    );
    if (elegida == null) return;
    final esHoy = elegida.year == hoy.year &&
        elegida.month == hoy.month &&
        elegida.day == hoy.day;
    setState(() => fecha = esHoy ? hoy : elegida);
  }

  void _avisar(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> guardar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final kilos = _decimal(_kilos);
    if (kilos == null) {
      _avisar('Poné cuántos kilos de miel sacaste.');
      return;
    }
    // Números mal escritos (letras) se avisan, no se pierden en silencio.
    for (final (c, nombre) in [
      (_alzas, 'las alzas'),
      (_tambores, 'los tambores'),
    ]) {
      if (c.text.trim().isNotEmpty && _entero(c) == null) {
        _avisar('Revisá $nombre: tiene que ser un número entero.');
        return;
      }
    }
    if (_cera.text.trim().isNotEmpty && _decimal(_cera) == null) {
      _avisar('Revisá los kilos de cera.');
      return;
    }

    final cosecha = CosechaMiel(
      cosechaId: cosechaId,
      activoAgroId: widget.grupo.activoAgroId,
      grupoId: widget.grupo.grupoId,
      unidadId: widget.unidadId,
      fecha: fecha,
      kilosMiel: kilos,
      kilosCera: _decimal(_cera),
      alzas: _entero(_alzas),
      tambores: _entero(_tambores),
      salaExtraccion: _texto(_sala),
      numeroDte: _texto(_dte),
      observaciones: _texto(_notas),
      cargadoPor: uid,
    );
    final errores = cosecha.validar();
    if (errores.isNotEmpty) {
      _avisar(errores.join(' '));
      return;
    }
    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final r = await _servicio.registrarCosecha(cosecha);
      if (!mounted) return;
      avisarGuardado(mensajero, r);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar('No se pudo guardar: $e');
    }
  }

  String _kg(double v) => numeroAgro(v);

  @override
  Widget build(BuildContext context) {
    final hace12Meses = DateTime.now().subtract(const Duration(days: 365));
    final delAnio = anteriores.where((c) => c.fecha.isAfter(hace12Meses));
    final totalAnio = delAnio.fold<double>(0, (s, c) => s + c.kilosMiel);
    final porColmena =
        widget.totalColmenas > 0 ? totalAnio / widget.totalColmenas : null;

    return Scaffold(
      appBar: BarraCampo(
        confirmarAlSalir: true,
        title: const Text('Cosecha de miel'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Si el nombre del lote ya dice el apiario, no se repite.
          Text(
            widget.grupo.nombre.contains(_apiario)
                ? widget.grupo.nombre
                : '${widget.grupo.nombre} · $_apiario',
            style: const TextStyle(
                fontSize: 16, color: EstiloProduccion.textoSuave),
          ),
          const EtiquetaCampo('¿Cuántos kilos de miel sacaste?'),
          TextField(
            controller: _kilos,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: decoracionCampo(ayuda: 'Ej.: 450'),
          ),
          const EtiquetaCampo('¿Cuándo?'),
          OutlinedButton.icon(
            onPressed: elegirFecha,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(fechaCorta(fecha)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: EstiloProduccion.texto,
              alignment: Alignment.centerLeft,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context)
                .copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text(
                'Más datos (opcional)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Alzas, cera, sala, tambores y DT-e'),
              children: [
                const EtiquetaCampo('¿Cuántas alzas llevaste a la sala?'),
                TextField(
                  controller: _alzas,
                  keyboardType: TextInputType.number,
                  decoration: decoracionCampo(ayuda: 'Ej.: 30'),
                ),
                const EtiquetaCampo('Kilos de cera'),
                TextField(
                  controller: _cera,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: decoracionCampo(ayuda: 'Ej.: 8'),
                ),
                const EtiquetaCampo('Sala de extracción'),
                TextField(
                  controller: _sala,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      decoracionCampo(ayuda: 'Ej.: Sala municipal de San Rafael'),
                ),
                const EtiquetaCampo('Tambores llenados'),
                TextField(
                  controller: _tambores,
                  keyboardType: TextInputType.number,
                  decoration: decoracionCampo(ayuda: 'Ej.: 2'),
                ),
                const EtiquetaCampo('Número del DT-e de las alzas'),
                TextField(
                  controller: _dte,
                  decoration: decoracionCampo(
                      ayuda: 'El que te dio SENASA, si lo tenés'),
                ),
                const EtiquetaCampo('Notas'),
                TextField(
                  controller: _notas,
                  maxLines: 2,
                  decoration: decoracionCampo(ayuda: 'Ej.: miel clara, de trébol'),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Agro Fields no hace el DT-e: eso se hace en el SENASA. '
                  'Acá solo se guarda el número, para tener todo junto.',
                  style: TextStyle(
                      fontSize: 13, color: EstiloProduccion.textoSuave),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const TituloSeccion('Cosechas de este lote', icono: Icons.history),
          if (anteriores.isEmpty)
            const EstadoVacio(
              icono: Icons.history,
              texto: 'Todavía no hay cosechas cargadas en este lote.',
            )
          else ...[
            Text(
              'Últimos 12 meses: ${_kg(totalAnio)} kg'
              '${porColmena == null ? '' : ' · ${_kg(porColmena)} kg por colmena '
                  '(${widget.totalColmenas} colmenas hoy)'}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TarjetaBlanca(
              child: Column(
                children: [
                  for (var i = 0; i < anteriores.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      title: Text(
                        '${_kg(anteriores[i].kilosMiel)} kg de miel'
                        '${anteriores[i].kilosCera == null ? '' : ' · ${_kg(anteriores[i].kilosCera!)} kg de cera'}',
                      ),
                      subtitle: Text([
                        fechaCorta(anteriores[i].fecha),
                        if (anteriores[i].salaExtraccion != null)
                          anteriores[i].salaExtraccion!,
                        if (anteriores[i].numeroDte != null)
                          'DT-e ${anteriores[i].numeroDte}',
                      ].join(' · ')),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            'Queda como declarado. Si algo está mal, se carga otra cosecha '
            'con una nota: esta no se borra.',
            style: TextStyle(fontSize: 14, color: EstiloProduccion.textoSuave),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: 'Guardar cosecha',
            ocupado: guardando,
            onPressed: guardar,
          ),
        ),
      ),
    );
  }
}
