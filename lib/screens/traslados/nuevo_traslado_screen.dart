import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/utils/guardado_offline.dart';

import '../../models/activos/movimiento_model.dart';
import '../../services/movimiento_service.dart';
import '../produccion/produccion_estilo.dart';
import 'traslados_textos.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';
import '../../core/utils/leer_numero.dart';

/// AF-089: cargar un traslado simple. Una pantalla, preguntas simples.
class NuevoTrasladoScreen extends StatefulWidget {
  final String activoAgroId;

  /// AF-139: destinos para elegir tocando (lugares seguros del plan de
  /// emergencia y vecino que puede recibir).
  final List<String> destinosSugeridos;

  /// AF-139: nota que se propone (ej.: "Por la emergencia: Inundación").
  final String? notaInicial;

  const NuevoTrasladoScreen({
    super.key,
    required this.activoAgroId,
    this.destinosSugeridos = const [],
    this.notaInicial,
  });

  @override
  State<NuevoTrasladoScreen> createState() => _NuevoTrasladoScreenState();
}

class _NuevoTrasladoScreenState extends State<NuevoTrasladoScreen> {
  final MovimientoService _servicio = MovimientoService();
  final _carga = TextEditingController();
  final _cantidad = TextEditingController();
  final _destino = TextEditingController();
  final _transportista = TextEditingController();
  final _patente = TextEditingController();
  final _guia = TextEditingController();
  final _observaciones = TextEditingController();

  /// ID armado al abrir: tocar "Guardar" dos veces no lo duplica.
  late final String movimientoId =
      'mov_${DateTime.now().millisecondsSinceEpoch}';

  String actividad = 'ganaderia';
  String unidad = 'cabezas';
  DateTime fechaSalida = DateTime.now();
  bool yaSalio = false;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.notaInicial != null) _observaciones.text = widget.notaInicial!;
  }

  @override
  void dispose() {
    for (final c in [
      _carga,
      _cantidad,
      _destino,
      _transportista,
      _patente,
      _guia,
      _observaciones
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _texto(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _guardar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final cantidad = leerNumeroCampo(_cantidad.text) ?? 0;
    final m = Movimiento(
      movimientoId: movimientoId,
      activoAgroId: widget.activoAgroId,
      actividad: actividad,
      destinoDescripcion: _destino.text.trim(),
      carga: _carga.text.trim(),
      cantidadDeclarada: cantidad,
      unidad: unidad,
      transportista: _texto(_transportista),
      patente: _texto(_patente)?.toUpperCase(),
      guia: _texto(_guia),
      fechaSalida: fechaSalida,
      estado: yaSalio ? EstadoMovimiento.enCamino : EstadoMovimiento.programado,
      observaciones: _texto(_observaciones),
      cargadoPor: uid,
      fechaCarga: DateTime.now(),
    );
    final errores = m.validar();
    if (errores.isNotEmpty) {
      _avisar(errores.first);
      return;
    }
    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final resultado = await _servicio.registrar(m);
      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar(mensajeDeError('No se pudo guardar', e));
    }
  }

  void _avisar(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    final unidades = Movimiento.unidadesPorActividad[actividad]!;
    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        title: const Text('Nuevo traslado'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const EtiquetaCampo('¿De qué actividad?'),
          OpcionesTocar<String>(
            opciones: Movimiento.actividades,
            elegida: actividad,
            etiqueta: nombreActividad,
            alElegir: (a) => setState(() {
              actividad = a;
              unidad = Movimiento.unidadesPorActividad[a]!.first;
            }),
          ),
          const EtiquetaCampo('¿Qué llevás?'),
          TextField(
            controller: _carga,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: actividad == 'ganaderia'
                    ? 'Ej.: Novillos, vacas, terneros'
                    : 'Ej.: Soja, maíz, colmenas'),
          ),
          const EtiquetaCampo('¿Cuánto?'),
          TextField(
            controller: _cantidad,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: decoracionCampo(ayuda: 'Ej.: 50'),
          ),
          if (unidades.length > 1) ...[
            const EtiquetaCampo('Unidad'),
            OpcionesTocar<String>(
              opciones: unidades,
              elegida: unidad,
              etiqueta: (u) => u,
              alElegir: (u) => setState(() => unidad = u),
            ),
          ],
          const EtiquetaCampo('¿A dónde va?'),
          if (widget.destinosSugeridos.isNotEmpty) ...[
            const Text('De tu plan de emergencia:',
                style: TextStyle(
                    fontSize: 14, color: EstiloProduccion.textoSuave)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in widget.destinosSugeridos)
                  Builder(builder: (_) {
                    final activo = _destino.text.trim() == d;
                    return ChoiceChip(
                      avatar: Icon(
                          activo ? Icons.check_circle : Icons.shield_outlined,
                          size: 18,
                          color: activo
                              ? EstiloProduccion.verde
                              : EstiloProduccion.terracota),
                      label: Text(d),
                      selected: activo,
                      showCheckmark: false,
                      selectedColor: EstiloProduccion.verdeClaro,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontWeight:
                            activo ? FontWeight.w600 : FontWeight.w400,
                        color: activo
                            ? const Color(0xFF1F4A27)
                            : EstiloProduccion.texto,
                      ),
                      side: BorderSide(
                        color: activo
                            ? EstiloProduccion.verde
                            : const Color(0xFFC9CFC2),
                        width: activo ? 2 : 1,
                      ),
                      onSelected: (_) => setState(() => _destino.text = d),
                    );
                  }),
              ],
            ),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: _destino,
            // AF-139: al escribir a mano se actualiza qué destino queda marcado.
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: 'Ej.: Feedlot Los Aromos'),
          ),
          const EtiquetaCampo('Fecha de salida'),
          OutlinedButton.icon(
            onPressed: () async {
              final hoy = DateTime.now();
              final f = await showDatePicker(
                context: context,
                initialDate: fechaSalida,
                firstDate: DateTime(hoy.year - 1),
                lastDate: DateTime(hoy.year + 1),
              );
              if (f != null) setState(() => fechaSalida = f);
            },
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(fechaCorta(fechaSalida)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              alignment: Alignment.centerLeft,
              // 10/12/2026: blanco y con borde, como los demás casilleros.
              backgroundColor: Colors.white,
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ya salió (está en camino)'),
            value: yaSalio,
            onChanged: (v) => setState(() => yaSalio = v),
          ),
          // 21/12/2026 (testers): lo opcional, plegado.
          Theme(
            data: Theme.of(context)
                .copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: const Text(
                'Más datos (opcional): transportista, patente, guía',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              children: [
              const EtiquetaCampo('Transportista (opcional)'),
              TextField(
                controller: _transportista,
                textCapitalization: TextCapitalization.words,
                decoration: decoracionCampo(ayuda: 'Nombre o empresa'),
              ),
              const EtiquetaCampo('Patente (opcional)'),
              TextField(
                controller: _patente,
                textCapitalization: TextCapitalization.characters,
                decoration: decoracionCampo(ayuda: 'Ej.: AB123CD'),
              ),
              const EtiquetaCampo('Número de guía o DTe (opcional)'),
              TextField(controller: _guia, decoration: decoracionCampo()),
              const EtiquetaCampo('Notas (opcional)'),
              TextField(
                controller: _observaciones,
                maxLines: 2,
                decoration: decoracionCampo(),
              ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Queda como declarado. Al llegar, anotás cuánto se recibió y el '
            'sistema avisa si no coincide. El traslado no descuenta los animales: '
            'si se fueron del campo, anotá "Salieron" en Producción. No '
            'reemplaza la guía oficial.',
            style: TextStyle(
                fontSize: 14, height: 1.5, color: EstiloProduccion.textoSuave),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: 'Guardar traslado',
            ocupado: guardando,
            onPressed: _guardar,
          ),
        ),
      ),
    );
  }
}
