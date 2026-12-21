import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/utils/guardado_offline.dart';

import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/recurso_agro_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/calculo_existencias.dart';
import '../../services/produccion_service.dart';
import '../../services/recurso_service.dart';
import 'produccion_estilo.dart';
import '../operaciones/operaciones_textos.dart' show Aviso;
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';
import '../../core/utils/leer_numero.dart';

/// Pantallas 4a y 4b (paso 6a, GAP-PROD-01): registrar un evento.
/// Paso 1: ¿que paso? (cinco botones grandes).
/// Paso 2: solo los datos de ese tipo.
/// El evento queda "declarado" y no se borra: un error se corrige con otro.
class RegistrarEventoScreen extends StatefulWidget {
  final GrupoProductivo grupo;
  final List<UnidadProductiva> unidades;
  final ResultadoExistencias existencias;

  /// Carga fácil (16/12/2026): si se eligió en "+ Anotar lo que hiciste",
  /// se saltea el paso 1 y ya viene marcado (por ejemplo, Nacieron).
  final TipoEventoProductivo? tipoInicial;
  final OrigenAlta? origenInicial;
  final MotivoBaja? motivoInicial;

  const RegistrarEventoScreen({
    super.key,
    required this.grupo,
    required this.unidades,
    required this.existencias,
    this.tipoInicial,
    this.origenInicial,
    this.motivoInicial,
  });

  @override
  State<RegistrarEventoScreen> createState() => _RegistrarEventoScreenState();
}

class _RegistrarEventoScreenState extends State<RegistrarEventoScreen> {
  final ProduccionService _servicio = ProduccionService();
  final TextEditingController _cantidad = TextEditingController();
  final TextEditingController _tratamiento = TextEditingController();
  final TextEditingController _dosis = TextEditingController();
  final TextEditingController _cantidadInsumo = TextEditingController();
  final TextEditingController _observaciones = TextEditingController();
  // GAP-PESO-01: peso promedio por animal (kg).
  final TextEditingController _peso = TextEditingController();

  /// ID armado al abrir la pantalla: si se toca "Guardar" dos veces, o se
  /// reintenta sin senal, no se duplica el evento.
  late final String eventoId = _servicio.nuevoIdEvento();

  TipoEventoProductivo? tipo;
  String? categoria;
  String? categoriaNueva;
  OrigenAlta? origen;
  MotivoBaja? motivo;
  String? unidadId;
  String? unidadDestinoId;
  DateTime fecha = DateTime.now();

  bool usaStock = false;
  bool cargandoRecursos = false;
  List<RecursoAgro> recursos = [];
  RecursoAgro? recurso;

  bool guardando = false;

  static const opciones = [
    (TipoEventoProductivo.alta, 'Nacimiento, compra, capitalización u hotelería'),
    (TipoEventoProductivo.baja, 'Venta, muerte, consumo o traslado'),
    (TipoEventoProductivo.movimiento, 'Mover animales de un lugar a otro'),
    (TipoEventoProductivo.cambioCategoria, 'Por ejemplo, de ternero a novillito'),
    (TipoEventoProductivo.sanidad, 'Puede descontar el producto del stock'),
    (TipoEventoProductivo.pesaje, 'Peso promedio de los animales'),
  ];

  /// 21/12/2026 (testers): entró desde un botón ("Nacieron", "Vacuna"...):
  /// ya se sabe qué pasó y no se pregunta de nuevo.
  bool get _yaElegido => widget.tipoInicial != null;

  Map<String, int> get existentes => widget.existencias.porCategoria;

  /// Concepto 25.64 (18/12/2026): con colmenas se habla como el apicultor.
  String get _actividad => widget.grupo.actividad;
  bool get _esColmena => widget.grupo.esApicola;
  String get _lugar => palabraLugar(_actividad);

  /// Con colmenas, solo los apiarios (y "otro"); si no hay, todos.
  List<UnidadProductiva> get _unidades {
    if (!_esColmena) return widget.unidades;
    final apiarios = widget.unidades
        .where((u) =>
            u.tipo == TipoUnidadProductiva.apiario ||
            u.tipo == TipoUnidadProductiva.otro)
        .toList();
    return apiarios.isEmpty ? widget.unidades : apiarios;
  }

  /// Paso 1: con colmenas no hay pesaje.
  List<(TipoEventoProductivo, String)> get _opcionesTipo => _esColmena
      ? const [
          (TipoEventoProductivo.alta, 'Compradas, divisiones o enjambre'),
          (TipoEventoProductivo.baja, 'Venta o colmenas perdidas'),
          (TipoEventoProductivo.movimiento, 'Llevar colmenas a otro apiario'),
          (TipoEventoProductivo.cambioCategoria, 'Un núcleo que ya es colmena'),
          (TipoEventoProductivo.sanidad, 'Por ejemplo, contra la varroa'),
        ]
      : opciones;

  /// GAP-PROD-02 (18/11/2026): categorias sugeridas segun la especie
  /// del lote (vacas, aves o peces).
  List<String> get _categoriasBase => categoriasBasePara(widget.grupo.actividad);

  /// Para una entrada se ofrecen todas; para lo demas, las que hay.
  List<String> get categoriasPosibles {
    // 21/12/2026: "Nacieron" ofrece solo terneros y terneras.
    if (widget.grupo.esGanadero &&
        widget.origenInicial == OrigenAlta.nacimiento) {
      return const ['ternero', 'ternera'];
    }
    if (tipo == TipoEventoProductivo.alta || existentes.isEmpty) {
      return {..._categoriasBase, ...existentes.keys}.toList();
    }
    return existentes.keys.toList();
  }

  @override
  void initState() {
    super.initState();
    unidadId = widget.grupo.unidadInicialId ??
        (_unidades.isNotEmpty ? _unidades.first.unidadId : null);
    tipo = widget.tipoInicial;
    origen = widget.origenInicial;
    motivo = widget.motivoInicial;
  }

  @override
  void dispose() {
    _cantidad.dispose();
    _tratamiento.dispose();
    _dosis.dispose();
    _cantidadInsumo.dispose();
    _observaciones.dispose();
    _peso.dispose();
    super.dispose();
  }

  void elegirTipo(TipoEventoProductivo elegido) {
    setState(() {
      tipo = elegido;
      categoria = null;
      categoriaNueva = null;
    });
  }

  Future<void> cargarRecursos() async {
    setState(() => cargandoRecursos = true);
    try {
      final lista = await RecursoService()
          .obtenerRecursosPorActivo(widget.grupo.activoAgroId);
      if (!mounted) return;
      setState(() {
        recursos = lista;
        cargandoRecursos = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cargandoRecursos = false;
        usaStock = false;
      });
      _avisar(mensajeDeError('No se pudo leer el stock', e));
    }
  }

  Future<void> elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: fecha,
      firstDate: DateTime(hoy.year - 5),
      lastDate: hoy,
      helpText: '¿Cuándo pasó?',
    );
    if (elegida == null) return;

    final esHoy = elegida.year == hoy.year &&
        elegida.month == hoy.month &&
        elegida.day == hoy.day;
    setState(() => fecha = esHoy ? hoy : elegida);
  }

  Future<void> guardar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _avisar('Tenés que iniciar sesión.');
      return;
    }

    final textoCantidad = _cantidad.text.trim();
    final cantidad = textoCantidad.isEmpty ? null : leerEnteroCampo(textoCantidad);
    if (textoCantidad.isNotEmpty && cantidad == null) {
      _avisar('La cantidad tiene que ser un número entero.');
      return;
    }

    final esMovimiento = tipo == TipoEventoProductivo.movimiento;
    final esSanidad = tipo == TipoEventoProductivo.sanidad;
    final esPesaje = tipo == TipoEventoProductivo.pesaje;
    double? peso;
    if (esPesaje) {
      peso = leerNumeroCampo(_peso.text);
      if (peso == null) {
        _avisar('Poné el peso promedio por animal, en kg.');
        return;
      }
    }
    final ahora = DateTime.now();

    final evento = EventoProductivo(
      eventoId: eventoId,
      activoAgroId: widget.grupo.activoAgroId,
      grupoId: widget.grupo.grupoId,
      tipo: tipo!,
      fechaHecho: fecha.isAfter(ahora) ? ahora : fecha,
      fechaCarga: ahora,
      cargadoPor: uid,
      unidadId: esMovimiento ? null : unidadId,
      cantidad: cantidad,
      categoria: esSanidad ? null : categoria,
      categoriaNueva: categoriaNueva,
      origen: tipo == TipoEventoProductivo.alta ? origen : null,
      motivo: tipo == TipoEventoProductivo.baja ? motivo : null,
      unidadOrigenId: esMovimiento ? unidadId : null,
      unidadDestinoId: esMovimiento ? unidadDestinoId : null,
      tratamiento: esSanidad ? _tratamiento.text.trim() : null,
      dosis: esSanidad && _dosis.text.trim().isNotEmpty
          ? _dosis.text.trim()
          : null,
      pesoPromedioKg: esPesaje ? peso : null,
      observaciones: _observaciones.text.trim().isEmpty
          ? null
          : _observaciones.text.trim(),
    );

    final errores = evento.validar();
    if (errores.isNotEmpty) {
      _avisar(errores.join(' '));
      return;
    }

    double? cantidadInsumo;
    if (esSanidad && usaStock) {
      if (recurso == null) {
        _avisar('Elegí el producto del stock, o apagá "Descontar del stock".');
        return;
      }
      cantidadInsumo =
          leerNumeroCampo(_cantidadInsumo.text);
      if (cantidadInsumo == null || cantidadInsumo <= 0) {
        _avisar('Poné cuánto producto se usó (mayor a cero).');
        return;
      }
    }

    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      ResultadoGuardado resultado;
      if (esSanidad && usaStock) {
        try {
          await _servicio.registrarSanidadConStock(
            evento: evento,
            recursoId: recurso!.recursoId,
            cantidadInsumo: cantidadInsumo!,
            unidadInsumo: recurso!.unidad,
            usuarioId: uid,
          );
          resultado = ResultadoGuardado.enviado;
        } on SinSenalException {
          // GAP-OFF-01 (opción A): sin señal no se descuenta el stock.
          if (!mounted) return;
          final sinDescontar = await preguntarGuardarSinDescontar(context);
          if (!sinDescontar) {
            if (mounted) setState(() => guardando = false);
            return;
          }
          resultado = await _servicio.registrarEvento(evento);
        }
      } else {
        resultado = await _servicio.registrarEvento(evento);
      }
      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar(mensajeDeError('No se pudo guardar', e));
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final elegido = tipo;

    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: elegido == null || _yaElegido ? 'Volver' : 'Cambiar qué pasó',
          onPressed: () {
            if (elegido == null || _yaElegido) {
              Navigator.of(context).pop(false);
            } else {
              setState(() => tipo = null);
            }
          },
        ),
        title: Text(elegido == null
            ? '¿Qué pasó?'
            : nombreTipoEventoPara(_actividad, elegido)),
        // 21/12/2026: si ya tocó qué pasó, no hay "paso 1".
        bottom: _yaElegido ? null : PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Padding(
            padding: const EdgeInsets.only(left: 72, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                elegido == null ? 'Paso 1 de 2' : 'Paso 2 de 2',
                // 03/12/2026: blanco, para que se lea sobre la foto.
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: [Shadow(color: Color(0x99000000), blurRadius: 4)],
                ),
              ),
            ),
          ),
        ),
      ),
      body: elegido == null ? _paso1() : _paso2(elegido),
      bottomNavigationBar: elegido == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: BotonGrande(
                  texto: 'Guardar '
                      '${nombreTipoEventoPara(_actividad, elegido).toLowerCase()}',
                  ocupado: guardando,
                  onPressed: guardar,
                ),
              ),
            ),
    );
  }

  Widget _paso1() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final (opcion, explicacion) in _opcionesTipo)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TarjetaBlanca(
              onTap: () => elegirTipo(opcion),
              child: Container(
                constraints: const BoxConstraints(minHeight: 76),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            nombreTipoEventoPara(_actividad, opcion),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            explicacion,
                            style: const TextStyle(
                              fontSize: 14,
                              color: EstiloProduccion.textoSuave,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: EstiloProduccion.textoSuave),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _paso2(TipoEventoProductivo elegido) {
    final esSanidad = elegido == TipoEventoProductivo.sanidad;
    final esMovimiento = elegido == TipoEventoProductivo.movimiento;
    final esCambio = elegido == TipoEventoProductivo.cambioCategoria;
    final esPesaje = elegido == TipoEventoProductivo.pesaje;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (esPesaje) ...[
          const EtiquetaCampo('Peso promedio por animal (kg)'),
          TextField(
            controller: _peso,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: decoracionCampo(ayuda: 'Ej.: 320'),
          ),
        ],
        if (esSanidad) ...[
          EtiquetaCampo(_esColmena ? 'Tratamiento' : 'Vacuna o tratamiento'),
          TextField(
            controller: _tratamiento,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: _esColmena
                    ? 'Ej.: tratamiento para varroa'
                    : 'Ej.: Aftosa'),
          ),
        ],
        EtiquetaCampo(_esColmena
            ? (esSanidad
                ? '¿A cuántas colmenas? (opcional)'
                : 'Cantidad de colmenas (cajones)')
            : esSanidad
                ? '¿A cuántos animales? (opcional)'
                : esPesaje
                    ? '¿Cuántos se pesaron? (opcional)'
                    : 'Cantidad de animales'),
        TextField(
          controller: _cantidad,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          decoration: decoracionCampo(ayuda: 'Ej.: 10'),
        ),
        if (!esSanidad) ...[
          EtiquetaCampo(esCambio
              ? (_esColmena ? '¿Qué eran antes?' : 'Categoría de antes')
              : _esColmena
                  ? '¿Colmenas o núcleos?'
              : esPesaje
                  ? 'Categoría (opcional, para comparar pesajes)'
                  : 'Categoría'),
          OpcionesTocar<String>(
            opciones: categoriasPosibles,
            elegida: categoria,
            etiqueta: (c) => existentes.containsKey(c) &&
                    elegido != TipoEventoProductivo.alta
                ? '${nombreCategoria(c)} (${existentes[c]})'
                : nombreCategoria(c),
            alElegir: (c) => setState(() => categoria = c),
          ),
        ],
        if (esCambio) ...[
          EtiquetaCampo(_esColmena ? '¿Qué son ahora?' : 'Categoría nueva'),
          OpcionesTocar<String>(
            opciones: {..._categoriasBase, ...existentes.keys}
                .where((c) => c != categoria)
                .toList(),
            elegida: categoriaNueva,
            etiqueta: nombreCategoria,
            alElegir: (c) => setState(() => categoriaNueva = c),
          ),
        ],
        if (elegido == TipoEventoProductivo.alta &&
            widget.origenInicial == null) ...[
          const EtiquetaCampo('¿De dónde vienen?'),
          OpcionesTocar<OrigenAlta>(
            opciones: origenesPara(_actividad),
            elegida: origen,
            etiqueta: (o) => nombreOrigenPara(_actividad, o),
            alElegir: (o) => setState(() => origen = o),
          ),
        ],
        if (elegido == TipoEventoProductivo.baja &&
            widget.motivoInicial == null) ...[
          const EtiquetaCampo('Motivo'),
          OpcionesTocar<MotivoBaja>(
            opciones: motivosPara(_actividad),
            elegida: motivo,
            etiqueta: (m) => nombreMotivoPara(_actividad, m),
            alElegir: (m) => setState(() => motivo = m),
          ),
        ],
        if (_unidades.isNotEmpty) ...[
          EtiquetaCampo(esMovimiento
              ? '¿Desde qué $_lugar?'
              : elegido == TipoEventoProductivo.alta
                  ? '¿A qué $_lugar entran?'
                  : '¿En qué $_lugar?'),
          _elegirUnidad(unidadId, (id) => setState(() => unidadId = id)),
        ],
        // QA T4-03 (20/11/2026): sin potreros cargados, la entrada queda
        // "Sin ubicación". Se avisa, sin frenar la carga.
        if (_unidades.isEmpty &&
            elegido == TipoEventoProductivo.alta)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Aviso(_esColmena
                ? 'Este campo todavía no tiene apiarios cargados: las '
                    'colmenas quedan "Sin ubicación". Podés cargar el apiario '
                    'después en Apicultura → "+ Cargar apiario".'
                : 'Este campo todavía no tiene potreros cargados: los '
                    'animales quedan "Sin ubicación". Podés cargar los '
                    'potreros después en Producción → "+ Cargar" → Lugar.'),
          ),
        if (esMovimiento && _unidades.isNotEmpty) ...[
          EtiquetaCampo('¿Hacia qué $_lugar?'),
          _elegirUnidad(
            unidadDestinoId,
            (id) => setState(() => unidadDestinoId = id),
            excepto: unidadId,
          ),
        ],
        if (esMovimiento && _unidades.length < 2)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _esColmena
                  ? 'Para la mudanza hacen falta al menos dos apiarios '
                      'cargados.'
                  : 'Para mover animales hacen falta al menos dos potreros '
                      'cargados.',
              style: TextStyle(color: EstiloProduccion.rojo),
            ),
          ),
        if (esSanidad) ..._camposStock(),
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
        const EtiquetaCampo('Notas (opcional)'),
        TextField(
          controller: _observaciones,
          maxLines: 2,
          decoration: decoracionCampo(),
        ),
        const SizedBox(height: 18),
        const Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: EstiloProduccion.textoSuave,
            ),
            children: [
              TextSpan(text: 'Queda como '),
              TextSpan(
                text: 'declarado',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: '. Si después algo está mal, se corrige con otro '
                    'evento: este no se borra.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _elegirUnidad(
    String? elegida,
    ValueChanged<String> alElegir, {
    String? excepto,
  }) {
    final posibles =
        _unidades.where((u) => u.unidadId != excepto).toList();
    return OpcionesTocar<String>(
      opciones: posibles.map((u) => u.unidadId).toList(),
      elegida: elegida,
      etiqueta: (id) => posibles.firstWhere((u) => u.unidadId == id).nombre,
      alElegir: alElegir,
    );
  }

  List<Widget> _camposStock() {
    return [
      const EtiquetaCampo('Dosis (opcional)'),
      TextField(
        controller: _dosis,
        // 18/12/2026: con colmenas, el ejemplo es por colmena. Lo que va
        // es lo que dice el prospecto o el técnico: la app no lo sugiere.
        decoration: decoracionCampo(
            ayuda: _esColmena
                ? 'Lo que dice el prospecto. Ej.: 2 tiras por colmena'
                : 'Ej.: 2 ml por animal'),
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'Descontar del stock',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('Resta el producto usado de tu inventario'),
        value: usaStock,
        onChanged: (valor) {
          setState(() => usaStock = valor);
          if (valor && recursos.isEmpty) cargarRecursos();
        },
      ),
      if (usaStock && cargandoRecursos)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (usaStock && !cargandoRecursos && recursos.isEmpty)
        const Text(
          'No hay productos cargados en el stock de este campo.',
          style: TextStyle(color: EstiloProduccion.textoSuave),
        ),
      if (usaStock && recursos.isNotEmpty) ...[
        const EtiquetaCampo('Producto'),
        OpcionesTocar<RecursoAgro>(
          opciones: recursos,
          elegida: recurso,
          etiqueta: (r) =>
              '${r.nombre} (${_numero(r.cantidadActual)} ${r.unidad})',
          alElegir: (r) => setState(() => recurso = r),
        ),
        EtiquetaCampo(recurso == null
            ? '¿Cuánto se usó?'
            : '¿Cuánto se usó? (en ${recurso!.unidad})'),
        TextField(
          controller: _cantidadInsumo,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: decoracionCampo(ayuda: 'Ej.: 168'),
        ),
      ],
    ];
  }

  String _numero(double valor) =>
      valor % 1 == 0 ? valor.toStringAsFixed(0) : valor.toStringAsFixed(1);
}
