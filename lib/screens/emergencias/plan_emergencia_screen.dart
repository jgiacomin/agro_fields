import 'package:flutter/material.dart';

import '../../models/activos/plan_emergencia_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/produccion_service.dart';
import '../../widgets/barra_campo.dart';
import '../produccion/produccion_estilo.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-139 (03/12/2026): armar el plan de emergencia del campo ANTES de
/// que pase algo: lugares seguros, caminos que se cortan, contactos y
/// vecino que puede recibir. Es privado: no va al Mercado ni a la web.
class PlanEmergenciaScreen extends StatefulWidget {
  final String activoAgroId;
  final PlanEmergencia? plan;

  const PlanEmergenciaScreen({super.key, required this.activoAgroId, this.plan});

  @override
  State<PlanEmergenciaScreen> createState() => _PlanEmergenciaScreenState();
}

class _FilaContacto {
  final TextEditingController nombre;
  final TextEditingController telefono;
  String rol;

  _FilaContacto({String nombre = '', String telefono = '', this.rol = 'otro'})
      : nombre = TextEditingController(text: nombre),
        telefono = TextEditingController(text: telefono);

  void dispose() {
    nombre.dispose();
    telefono.dispose();
  }

  ContactoEmergencia get contacto => ContactoEmergencia(
      nombre: nombre.text.trim(), telefono: telefono.text.trim(), rol: rol);
}

class _PlanEmergenciaScreenState extends State<PlanEmergenciaScreen> {
  final ActivoAgroServiceV2 _activos = ActivoAgroServiceV2();
  final ProduccionService _produccion = ProduccionService();

  final _otroLugar = TextEditingController();
  final _caminos = TextEditingController();
  final _vecinoNombre = TextEditingController();
  final _vecinoTelefono = TextEditingController();
  final _notaVecino = TextEditingController();
  final List<_FilaContacto> _contactos = [];

  List<UnidadProductiva> lugares = [];
  Set<String> seguros = {};
  bool cargandoLugares = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.plan ?? const PlanEmergencia();
    seguros = {...p.lugaresSeguros};
    _otroLugar.text = p.otroLugarSeguro;
    _caminos.text = p.caminosQueSeCortan;
    _vecinoNombre.text = p.vecinoQueRecibe?.nombre ?? '';
    _vecinoTelefono.text = p.vecinoQueRecibe?.telefono ?? '';
    _notaVecino.text = p.notaVecino;
    for (final c in p.contactos) {
      _contactos.add(
          _FilaContacto(nombre: c.nombre, telefono: c.telefono, rol: c.rol));
    }
    _cargarLugares();
  }

  Future<void> _cargarLugares() async {
    try {
      final u = await _produccion.unidadesDeActivo(widget.activoAgroId);
      if (!mounted) return;
      setState(() {
        lugares = u.where((x) => !x.estaArchivada).toList()
          ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
        cargandoLugares = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => cargandoLugares = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_otroLugar, _caminos, _vecinoNombre, _vecinoTelefono, _notaVecino]) {
      c.dispose();
    }
    for (final f in _contactos) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    final vecino = ContactoEmergencia(
        nombre: _vecinoNombre.text.trim(),
        telefono: _vecinoTelefono.text.trim(),
        rol: 'vecino');
    final idsValidos = {for (final l in lugares) l.unidadId};
    final plan = PlanEmergencia(
      // Si no se pudieron leer los lugares, se conservan los marcados.
      lugaresSeguros: (cargandoLugares || lugares.isEmpty)
          ? seguros.toList()
          : seguros.where(idsValidos.contains).toList(),
      otroLugarSeguro: _otroLugar.text.trim(),
      caminosQueSeCortan: _caminos.text.trim(),
      contactos: _contactos
          .map((f) => f.contacto)
          .where((c) => !c.vacio)
          .take(PlanEmergencia.maxContactos)
          .toList(),
      vecinoQueRecibe: vecino.vacio ? null : vecino,
      notaVecino: _notaVecino.text.trim(),
      fechaActualizacion: DateTime.now(),
    );
    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await _activos.actualizarPlanEmergencia(widget.activoAgroId, plan);
      if (!mounted) return;
      mensajero.showSnackBar(
          const SnackBar(content: Text('Plan de emergencia guardado.')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      mensajero.showSnackBar(SnackBar(content: Text(mensajeDeError('No se pudo guardar', e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(
        confirmarAlSalir: true,
        title: const Text('Mi plan de emergencia'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'Armalo con tiempo, antes de la lluvia. Si pasa algo, vas a '
            'tener a mano a dónde mover los animales y a quién llamar.',
            style: TextStyle(height: 1.4, color: EstiloProduccion.textoSuave),
          ),
          const EtiquetaCampo('Lugares seguros para mover los animales'),
          if (cargandoLugares)
            const Padding(
              padding: EdgeInsets.all(8),
              child: LinearProgressIndicator(),
            )
          else if (lugares.isEmpty)
            const Text(
              'Todavía no cargaste potreros. Podés cargarlos en Producción, '
              'o escribir el lugar acá abajo.',
              style: TextStyle(color: EstiloProduccion.textoSuave, height: 1.4),
            )
          else ...[
            const Text('Tocá los potreros o corrales altos, que no se inundan.',
                style: TextStyle(fontSize: 14, color: EstiloProduccion.textoSuave)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in lugares)
                  FilterChip(
                    label: Text(l.superficieHa != null
                        ? '${l.nombre} (${_ha(l.superficieHa!)} ha)'
                        : l.nombre),
                    selected: seguros.contains(l.unidadId),
                    onSelected: (s) => setState(() =>
                        s ? seguros.add(l.unidadId) : seguros.remove(l.unidadId)),
                  ),
              ],
            ),
          ],
          const EtiquetaCampo('Otro lugar seguro (opcional)'),
          TextField(
            controller: _otroLugar,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(ayuda: 'Ej.: La loma del fondo'),
          ),
          const EtiquetaCampo('Caminos que se cortan (opcional)'),
          TextField(
            controller: _caminos,
            maxLines: 3,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: 'Ej.: El camino al puesto se corta con 80 mm. '
                    'Salir por la ruta 3.'),
          ),
          const EtiquetaCampo('Contactos de emergencia'),
          for (var i = 0; i < _contactos.length; i++) _filaContacto(i),
          if (_contactos.length < PlanEmergencia.maxContactos)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _contactos.add(_FilaContacto())),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Agregar contacto'),
              ),
            ),
          const EtiquetaCampo('Vecino que puede recibir los animales (opcional)'),
          TextField(
            controller: _vecinoNombre,
            textCapitalization: TextCapitalization.words,
            decoration: decoracionCampo(ayuda: 'Nombre'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _vecinoTelefono,
            keyboardType: TextInputType.phone,
            decoration: decoracionCampo(ayuda: 'Teléfono'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notaVecino,
            maxLines: 2,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: 'Ej.: Puede recibir hasta 200 cabezas, tiene agua'),
          ),
          const SizedBox(height: 8),
          const Text(
            'El plan es privado: no se muestra en el Mercado ni en la web. '
            'Agro Fields no pronostica el tiempo: mirá siempre las alertas '
            'oficiales.',
            style: TextStyle(
                fontSize: 14, height: 1.5, color: EstiloProduccion.textoSuave),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: 'Guardar plan',
            ocupado: guardando,
            onPressed: _guardar,
          ),
        ),
      ),
    );
  }

  Widget _filaContacto(int i) {
    final f = _contactos[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaBlanca(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: f.nombre,
                      textCapitalization: TextCapitalization.words,
                      decoration: decoracionCampo(ayuda: 'Nombre'),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quitar contacto',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      final quitada = _contactos[i];
                      setState(() => _contactos.removeAt(i));
                      // Se libera después de redibujar (el campo ya no lo usa).
                      WidgetsBinding.instance
                          .addPostFrameCallback((_) => quitada.dispose());
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: f.telefono,
                keyboardType: TextInputType.phone,
                decoration: decoracionCampo(ayuda: 'Teléfono'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final r in ContactoEmergencia.roles)
                    ChoiceChip(
                      label: Text(ContactoEmergencia.nombreRol(r)),
                      selected: f.rol == r,
                      onSelected: (_) => setState(() => f.rol = r),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _ha(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}
