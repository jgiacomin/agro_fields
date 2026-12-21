import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/activos/disponibilidad_recepcion_model.dart';
import '../../models/activos/evento_afectacion_model.dart';
import '../../models/activos/plan_emergencia_model.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/produccion_service.dart';
import '../traslados/nuevo_traslado_screen.dart';
import 'plan_emergencia_screen.dart';
import '../produccion/produccion_estilo.dart';
import 'emergencias_textos.dart';
import 'registrar_emergencia_screen.dart';
import '../../widgets/barra_campo.dart';
import '../../widgets/guia_clima.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-092: emergencias del campo ("de la alerta a la acción").
/// Arriba, la marca voluntaria "Mi campo puede recibir en una emergencia";
/// abajo, las emergencias registradas (las más recientes primero).
class EmergenciasActivoScreen extends StatefulWidget {
  final String activoAgroId;
  final String nombreActivo;

  const EmergenciasActivoScreen({
    super.key,
    required this.activoAgroId,
    required this.nombreActivo,
  });

  @override
  State<EmergenciasActivoScreen> createState() =>
      _EmergenciasActivoScreenState();
}

class _EmergenciasActivoScreenState extends State<EmergenciasActivoScreen> {
  final ActivoAgroServiceV2 _activos = ActivoAgroServiceV2();
  final TextEditingController _capacidad = TextEditingController();

  bool cargando = true;
  bool guardandoMarca = false;
  String? error;
  List<EventoAfectacion> eventos = [];

  /// AF-111: país del campo, para el botón de alertas oficiales.
  String? pais;

  bool disponible = false;

  /// 21/12/2026: "Guardar" aparece solo si cambió algo de la marca.
  bool marcaCambio = false;
  Set<String> recursos = {};

  /// AF-139: plan de emergencia del campo y nombres de sus lugares.
  PlanEmergencia? plan;
  Map<String, String> nombresLugares = {};

  @override
  void initState() {
    super.initState();
    cargar();
  }

  @override
  void dispose() {
    _capacidad.dispose();
    super.dispose();
  }

  Future<void> cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final activo = await _activos.obtenerActivoPorId(widget.activoAgroId);
      final lista = await _activos.listarEventosAfectacion(widget.activoAgroId);
      // AF-139: nombres de potreros para mostrar los lugares seguros. Si
      // no se pueden leer, el plan se muestra igual.
      var nombres = <String, String>{};
      if (activo?.planEmergencia?.lugaresSeguros.isNotEmpty ?? false) {
        try {
          final u = await ProduccionService()
              .unidadesDeActivo(widget.activoAgroId);
          nombres = {for (final x in u) x.unidadId: x.nombre};
        } catch (_) {}
      }
      if (!mounted) return;
      final d = activo?.disponibleParaRecibir;
      setState(() {
        eventos = lista;
        plan = activo?.planEmergencia;
        nombresLugares = nombres;
        pais = activo?.ubicacion.pais;
        disponible = d?.activa ?? false;
        recursos = {...?d?.recursos};
        _capacidad.text = d?.capacidad ?? '';
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = mensajeDeError('No se pudieron cargar las emergencias', e);
        cargando = false;
      });
    }
  }

  Future<void> _guardarMarca() async {
    setState(() => guardandoMarca = true);
    try {
      final capacidad = _capacidad.text.trim();
      await _activos.actualizarDisponibilidadRecepcion(
        widget.activoAgroId,
        DisponibilidadRecepcion(
          activa: disponible,
          recursos: disponible
              ? DisponibilidadRecepcion.recursosPosibles
                  .where(recursos.contains)
                  .toList()
              : const [],
          capacidad: disponible && capacidad.isNotEmpty ? capacidad : null,
          fechaActualizacion: DateTime.now(),
        ),
      );
      if (!mounted) return;
      setState(() => marcaCambio = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guardado.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeDeError('No se pudo guardar', e))),
      );
    } finally {
      if (mounted) setState(() => guardandoMarca = false);
    }
  }

  Future<void> _editarPlan() async {
    final guardo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlanEmergenciaScreen(
            activoAgroId: widget.activoAgroId, plan: plan),
      ),
    );
    if (guardo == true) await cargar();
  }

  /// AF-139: desde una emergencia, el traslado propone los lugares seguros
  /// y el vecino del plan.
  Future<void> _trasladar(EventoAfectacion e) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NuevoTrasladoScreen(
          activoAgroId: widget.activoAgroId,
          destinosSugeridos:
              plan?.destinosSugeridos(nombresLugares) ?? const [],
          notaInicial:
              'Por la emergencia: ${nombreTipoEmergencia(e.subtipoEvento)} '
              '(${fechaCorta(e.fechaInicio)})',
        ),
      ),
    );
  }

  Future<void> _llamar(String telefono) async {
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(Uri(scheme: 'tel', path: telefono));
      if (!ok) throw StateError('no se pudo');
    } catch (_) {
      mensajero.showSnackBar(
          SnackBar(content: Text('No se pudo llamar. El número es $telefono')));
    }
  }

  Future<void> _registrar() async {
    final guardo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RegistrarEmergenciaScreen(activoAgroId: widget.activoAgroId),
      ),
    );
    if (guardo == true) await cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(
        title: const Text('Emergencias'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        BotonGrande(texto: 'Reintentar', onPressed: cargar),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        widget.nombreActivo,
                        style: const TextStyle(
                          fontSize: 14,
                          color: EstiloProduccion.textoSuave,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _botonAlertasOficiales(),
                      const SizedBox(height: 12),
                      // AF-183 (10/12/2026): guía para denunciar los daños.
                      BotonGrande(
                        texto: '¿Te dañó el clima? Qué hacer',
                        contorno: true,
                        onPressed: () => abrirGuiaClima(context),
                      ),
                      const SizedBox(height: 12),
                      _tarjetaPlan(),
                      const SizedBox(height: 12),
                      _tarjetaDisponible(),
                      const SizedBox(height: 24),
                      const TituloSeccion('Emergencias registradas', icono: Icons.warning_amber_rounded),
                      if (eventos.isEmpty)
                        const Text(
                          'No hay emergencias registradas. Si pasa algo '
                          '(inundación, sequía, incendio...), registralo: '
                          'queda en la historia del campo.',
                          style: TextStyle(
                            color: EstiloProduccion.textoSuave,
                            height: 1.4,
                          ),
                        ),
                      ...eventos.map(_tarjetaEvento),
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: '+ Registrar emergencia',
            onPressed: cargando ? null : _registrar,
          ),
        ),
      ),
    );
  }

  /// AF-111 (18/11/2026): abre la página oficial de alertas del país del
  /// campo. No guarda nada ni toca reglas.
  Widget _botonAlertasOficiales() {
    final alerta = alertaOficialPara(pais);
    if (alerta == null) return const SizedBox.shrink();
    return BotonGrande(
      texto: 'Ver alertas oficiales',
      contorno: true,
      onPressed: () async {
        final mensajero = ScaffoldMessenger.of(context);
        try {
          final ok = await launchUrl(Uri.parse(alerta.url),
              mode: LaunchMode.externalApplication);
          if (!ok) throw StateError('no se pudo abrir');
        } catch (_) {
          mensajero.showSnackBar(SnackBar(
            content: Text('No se pudo abrir la página de ${alerta.organismo}. '
                '¿Hay señal?'),
          ));
        }
      },
    );
  }

  /// AF-139: "Mi plan de emergencia" (resumen y botón para armarlo).
  Widget _tarjetaPlan() {
    final p = plan ?? const PlanEmergencia();
    final vacio = p.vacio;
    final lugares = [
      for (final id in p.lugaresSeguros)
        if (nombresLugares[id] != null) nombresLugares[id]!,
      if (p.otroLugarSeguro.isNotEmpty) p.otroLugarSeguro,
    ];
    final contactos = [
      if (p.vecinoQueRecibe != null) p.vecinoQueRecibe!,
      ...p.contactos,
    ];
    return TarjetaBlanca(
      colorBorde: vacio ? EstiloProduccion.terracota : EstiloProduccion.borde,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.shield_outlined, color: EstiloProduccion.verde),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Mi plan de emergencia',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (vacio)
              const Text(
                'Armalo antes de la lluvia: a dónde mover los animales, qué '
                'caminos se cortan y a quién llamar.',
                style: TextStyle(color: EstiloProduccion.textoSuave, height: 1.4),
              )
            else ...[
              if (lugares.isNotEmpty)
                _linea(Icons.terrain, 'Lugares seguros: ${lugares.join(', ')}'),
              if (p.caminosQueSeCortan.isNotEmpty)
                _linea(Icons.alt_route, p.caminosQueSeCortan),
              if (p.vecinoQueRecibe != null && p.notaVecino.isNotEmpty)
                _linea(Icons.home_work_outlined,
                    'Vecino: ${p.vecinoQueRecibe!.nombre}. ${p.notaVecino}'),
              for (final c in contactos)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone, color: EstiloProduccion.verde),
                  title: Text(c.nombre.isEmpty ? c.telefono : c.nombre),
                  subtitle: Text([
                    ContactoEmergencia.nombreRol(c.rol),
                    if (c.telefono.isNotEmpty) c.telefono,
                  ].join(' · ')),
                  onTap: c.telefonoParaLlamar.isEmpty
                      ? null
                      : () => _llamar(c.telefonoParaLlamar),
                ),
            ],
            const SizedBox(height: 10),
            BotonGrande(
              texto: vacio ? 'Armar mi plan' : 'Editar plan',
              contorno: !vacio,
              onPressed: _editarPlan,
            ),
          ],
        ),
      ),
    );
  }

  Widget _linea(IconData icono, String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, size: 18, color: EstiloProduccion.textoSuave),
            const SizedBox(width: 8),
            Expanded(child: Text(texto, style: const TextStyle(height: 1.35))),
          ],
        ),
      );

  Widget _tarjetaDisponible() {
    return TarjetaBlanca(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Mi campo puede recibir en una emergencia',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                  'Es voluntario. Por ahora solo lo ves vos.'),
              value: disponible,
              onChanged: (v) => setState(() {
                disponible = v;
                marcaCambio = true;
              }),
            ),
            if (disponible) ...[
              const EtiquetaCampo('¿Qué puede recibir?'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in DisponibilidadRecepcion.recursosPosibles)
                    FilterChip(
                      label: Text(nombreRecurso(r)),
                      selected: recursos.contains(r),
                      onSelected: (s) => setState(() {
                        marcaCambio = true;
                        s ? recursos.add(r) : recursos.remove(r);
                      }),
                    ),
                ],
              ),
              const EtiquetaCampo('Capacidad (opcional)'),
              TextField(
                controller: _capacidad,
                onChanged: (_) => setState(() => marcaCambio = true),
                textCapitalization: TextCapitalization.sentences,
                decoration: decoracionCampo(
                    ayuda: 'Ej.: 300 cabezas, 2 potreros con agua'),
              ),
            ],
            if (marcaCambio) ...[
              const SizedBox(height: 12),
              BotonGrande(
                texto: 'Guardar',
                contorno: true,
                ocupado: guardandoMarca,
                onPressed: _guardarMarca,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tarjetaEvento(EventoAfectacion e) {
    final a = e.afectaciones.isNotEmpty ? e.afectaciones.first : null;
    final detalle = [
      'Desde el ${fechaCorta(e.fechaInicio)}',
      if (a != null) 'Gravedad ${nombreGravedad(a.nivel).toLowerCase()}',
      if (a?.superficieAfectada != null) '${'${a!.superficieAfectada}'.replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',')} ha',
      'declarado',
    ].join(' · ');
    final grave = a?.nivel == 'grave';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TarjetaBlanca(
        colorBorde: grave ? EstiloProduccion.rojo : EstiloProduccion.borde,
        child: FilaConIcono(
          icono: Icons.warning_amber_rounded,
          color: grave ? EstiloProduccion.rojo : EstiloProduccion.terracota,
          child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nombreTipoEmergencia(e.subtipoEvento),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                detalle,
                style: const TextStyle(
                    fontSize: 14, color: EstiloProduccion.textoSuave),
              ),
              if (e.descripcion != nombreTipoEmergencia(e.subtipoEvento)) ...[
                const SizedBox(height: 6),
                Text(e.descripcion, style: const TextStyle(height: 1.4)),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                // 03/12/2026: botón relleno naranja para que se note.
                child: ElevatedButton.icon(
                  onPressed: () => _trasladar(e),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text(
                    'Trasladar animales',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
