import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme/agro_tema.dart';
import '../../models/activos/activo_publico_model.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/foto_mercado_service.dart';
import '../../services/novedades_mercado_service.dart';
import '../produccion/produccion_activo_screen.dart' show nombreActividad;
import '../produccion/produccion_estilo.dart';
import 'detalle_activo_agro_screen.dart' show emojiActividad;
import 'crear_activo_agro_screen.dart';
import 'detalle_campo_screen.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';

/// Mercado de campos (lista de campos aprobados).
/// GAP-MERC-01 Parte D (24/11/2026): diseño nuevo con foto, precio sobre
/// la foto, filtro por operación y tarjeta que se toca entera.
class CamposScreen extends StatefulWidget {
  const CamposScreen({super.key});

  @override
  State<CamposScreen> createState() => _CamposScreenState();
}

/// 10/12/2026: en los filtros, arrendamiento cuenta como alquiler.
String _tipo(String operacion) =>
    operacion == 'arrendamiento' ? 'alquiler' : operacion;

class _CamposScreenState extends State<CamposScreen> {
  final ActivoAgroServiceV2 _service = ActivoAgroServiceV2();
  late Future<List<ActivoPublico>> _campos;

  /// null = Todos; si no, 'venta' | 'alquiler' (incluye arrendamiento).
  String? _filtro;

  /// AF-169 (02/12/2026): mostrar solo campos escriturados.
  bool _soloEscriturados = false;

  /// AF-161 (01/12/2026): campanita del Mercado.
  final NovedadesMercadoService _novedadesServicio = NovedadesMercadoService();
  List<NovedadMercado> _novedades = [];
  Set<String> _intereses = {};

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _campos = _service.obtenerActivosPublicados();
    _cargarNovedades();
  }

  Future<void> _recargar() async {
    setState(() => _campos = _service.obtenerActivosPublicados());
    await _campos;
    await _cargarNovedades();
  }

  /// Novedades desde la última vez que se miró la campanita.
  Future<void> _cargarNovedades() async {
    if (_uid.isEmpty) return;
    try {
      final publicados = await _campos;
      final (visto, intereses) = await _novedadesServicio.preferencias(_uid);
      if (!mounted) return;
      setState(() {
        _intereses = intereses;
        _novedades = NovedadesMercadoService.calcular(publicados,
            uid: _uid, desde: visto, intereses: {
          ...intereses,
          // Quien busca alquiler también se entera de los arrendamientos.
          if (intereses.map(_tipo).contains('alquiler')) ...[
            'alquiler',
            'arrendamiento',
          ],
        });
      });
    } catch (_) {
      // Sin señal: la campanita queda sin número.
    }
  }

  Future<void> _abrirNovedades() async {
    final lista = _novedades;
    // Al abrirla queda vista: el número vuelve a cero.
    try {
      await _novedadesServicio.marcarVisto(_uid);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _novedades = []);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AgroTema.crema,
      showDragHandle: true,
      builder: (_) => _HojaNovedades(
        novedades: lista,
        intereses: _intereses,
        alCambiarIntereses: (nuevos) async {
          _intereses = nuevos;
          try {
            await _novedadesServicio.guardarIntereses(_uid, nuevos);
          } catch (_) {}
        },
      ),
    );
  }

  Widget _campanita() {
    final n = _novedades.length;
    return IconButton(
      tooltip: 'Novedades del Mercado',
      onPressed: _uid.isEmpty ? null : _abrirNovedades,
      icon: Badge(
        isLabelVisible: n > 0,
        label: Text(n > 9 ? '9+' : '$n'),
        backgroundColor: AgroTema.terracota,
        child: const Icon(Icons.notifications_none,
            color: Colors.white, size: 28),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AgroTema.crema,
      appBar: BarraCampo(
        title: const Text("Mercado de campos"),
        centerTitle: true,
        // AF-161: campanita de novedades del Mercado.
        actions: [_campanita()],
      ),
      body: FutureBuilder<List<ActivoPublico>>(
        future: _campos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: EstadoVacio(
                icono: Icons.wifi_off,
                texto: mensajeDeError(
                    'No se pudo cargar el Mercado', snapshot.error!),
              ),
            );
          }
          final todos = snapshot.data ?? const <ActivoPublico>[];
          final porOperacion = _filtro == null
              ? todos
              : todos
                  .where((c) => c.ofertas.any((o) => _tipo(o.operacion) == _filtro))
                  .toList();
          // AF-169: "Solo escriturados".
          final filtrados = _soloEscriturados
              ? porOperacion
                  .where((c) => c.situacionTitulo == 'escriturado')
                  .toList()
              : porOperacion;

          return RefreshIndicator(
            onRefresh: _recargar,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                _filtros(),
                // 23/12/2026: aparte y como llave, porque junto a los otros
                // botones parecía que había dos opciones elegidas.
                if (_filtro != 'alquiler') ...[
                  const SizedBox(height: 14),
                  TarjetaBlanca(
                    colorFondo: _soloEscriturados
                        ? AgroTema.verdeClaro
                        : const Color(0xFFFFFAF2),
                    colorBorde: _soloEscriturados
                        ? AgroTema.verde
                        : const Color(0xFFE6D6BC),
                    child: SwitchListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14),
                      secondary: const Icon(Icons.description_outlined,
                          color: AgroTema.verde),
                      title: const Text(
                        'Solo escriturados',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AgroTema.pizarra),
                      ),
                      activeTrackColor: AgroTema.verde,
                      value: _soloEscriturados,
                      onChanged: (v) =>
                          setState(() => _soloEscriturados = v),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // MERC-3D (01/12/2026): publicar arrancando desde el Mercado.
                BotonGrande(
                  texto: 'Publicar un campo',
                  icono: Icons.add_business_outlined,
                  contorno: true,
                  onPressed: () async {
                    // 21/12/2026 (testers): antes arrancaba siempre "para un
                    // cliente" y un dueño podía quedar como broker.
                    final paraCliente = await _preguntarDeQuien();
                    if (paraCliente == null || !context.mounted) return;
                    await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            CrearActivoAgroScreen(paraCliente: paraCliente)));
                    if (mounted) _recargar();
                  },
                ),
                const SizedBox(height: 14),
                if (filtrados.isEmpty)
                  EstadoVacio(
                    icono: Icons.storefront,
                    texto: todos.isEmpty
                        ? "Todavía no hay campos publicados."
                        : "No hay campos con ese filtro.",
                  ),
                for (final campo in filtrados) _TarjetaCampo(campo: campo),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 21/12/2026: ¿el campo es suyo o de un cliente? null = cerró sin elegir.
  Future<bool?> _preguntarDeQuien() => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿De quién es el campo?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BotonGrande(
                texto: 'Es mío',
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              const SizedBox(height: 10),
              BotonGrande(
                texto: 'Es de un cliente',
                contorno: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: 14),
              const Text(
                '¿Ya lo tenés cargado? No lo cargues de nuevo: andá a '
                '"Mis campos" y tocá el lápiz.',
                style: TextStyle(fontSize: 15, height: 1.4),
              ),
            ],
          ),
        ),
      );

  Widget _filtros() {
    const opciones = [
      (null, "Todos"),
      ('venta', "Venta"),
      ('alquiler', "Alquiler"),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (valor, texto) in opciones)
          ChoiceChip(
            label: Text(texto),
            selected: _filtro == valor,
            showCheckmark: false,
            selectedColor: AgroTema.terracota,
            backgroundColor: Colors.white,
            side: const BorderSide(color: AgroTema.borde),
            labelStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _filtro == valor ? Colors.white : AgroTema.pizarra,
            ),
            onSelected: (_) => setState(() {
              _filtro = valor;
              // La escritura importa para comprar: en alquiler no se filtra.
              if (valor == 'alquiler') _soloEscriturados = false;
            }),
          ),
      ],
    );
  }
}

/// AF-161: la lista de novedades y "¿Qué te interesa?".
class _HojaNovedades extends StatefulWidget {
  final List<NovedadMercado> novedades;
  final Set<String> intereses;
  final ValueChanged<Set<String>> alCambiarIntereses;

  const _HojaNovedades({
    required this.novedades,
    required this.intereses,
    required this.alCambiarIntereses,
  });

  @override
  State<_HojaNovedades> createState() => _HojaNovedadesState();
}

class _HojaNovedadesState extends State<_HojaNovedades> {
  late final Set<String> _intereses = widget.intereses.map(_tipo).toSet();

  /// Una sola opción por vez; "Todo" = sin filtro (conjunto vacío).
  static const _opciones = [
    ('', 'Todo'),
    ('venta', 'Venta'),
    ('alquiler', 'Alquiler'),
  ];

  List<NovedadMercado> get _visibles => _intereses.isEmpty
      ? widget.novedades
      : widget.novedades
          .where((n) =>
              n.campo.ofertas.any((o) => _intereses.contains(_tipo(o.operacion))))
          .toList();

  @override
  Widget build(BuildContext context) {
    final visibles = _visibles;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            const Text("Novedades del Mercado",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AgroTema.pizarra)),
            const SizedBox(height: 4),
            const Text(
                "Campos nuevos o con cambios desde la última vez que miraste.",
                style: TextStyle(fontSize: 14, color: AgroTema.pizarraSuave)),
            const SizedBox(height: 14),
            const Text("¿Qué te interesa?",
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AgroTema.pizarra)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (clave, texto) in _opciones)
                  ChoiceChip(
                    label: Text(texto),
                    selected: clave.isEmpty
                        ? _intereses.isEmpty
                        : _intereses.contains(clave),
                    showCheckmark: false,
                    selectedColor: AgroTema.terracota,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AgroTema.borde),
                    labelStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: (clave.isEmpty
                              ? _intereses.isEmpty
                              : _intereses.contains(clave))
                          ? Colors.white
                          : AgroTema.pizarra,
                    ),
                    // Elegir una desmarca la otra.
                    onSelected: (_) {
                      setState(() {
                        _intereses
                          ..clear()
                          ..addAll(clave.isEmpty ? const <String>[] : [clave]);
                      });
                      widget.alCambiarIntereses({..._intereses});
                    },
                  ),
              ],
            ),
            const SizedBox(height: 4),
            const Text("Elegí una. \"Todo\" te avisa de todas.",
                style: TextStyle(fontSize: 12, color: AgroTema.pizarraSuave)),
            const SizedBox(height: 16),
            if (visibles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text("No hay novedades por ahora.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15, color: AgroTema.pizarraSuave)),
              ),
            for (final n in visibles)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TarjetaBlanca(
                  onTap: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(MaterialPageRoute(
                        builder: (_) => DetalleCampoScreen(activo: n.campo)));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        IconoCirculo(
                            n.bajoDePrecio
                                ? Icons.trending_down
                                : Icons.fiber_new_outlined,
                            color: n.bajoDePrecio
                                ? AgroTema.verde
                                : AgroTema.terracota,
                            tamano: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${n.etiqueta}: ${n.campo.nombre}",
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AgroTema.pizarra)),
                              Text(
                                [
                                  [n.campo.localidad, n.campo.provincia]
                                      .where((x) => x.trim().isNotEmpty)
                                      .join(', '),
                                  if (n.campo.ofertas.isNotEmpty)
                                    n.campo.ofertas.first.texto,
                                ].where((x) => x.isNotEmpty).join(' · '),
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AgroTema.pizarraSuave),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AgroTema.terracota),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// GAP-MERC-01 H (25/11/2026): "Publicado hoy", "Publicado ayer",
/// "Publicado hace 5 días", "hace 3 meses"...
String publicadoHace(DateTime fecha, [DateTime? ahora]) {
  final hoy = ahora ?? DateTime.now();
  final dias = DateTime(hoy.year, hoy.month, hoy.day)
      .difference(DateTime(fecha.year, fecha.month, fecha.day))
      .inDays;
  if (dias <= 0) return 'Publicado hoy';
  if (dias == 1) return 'Publicado ayer';
  if (dias < 30) return 'Publicado hace $dias días';
  final meses = dias ~/ 30;
  if (meses < 12) {
    return meses == 1 ? 'Publicado hace 1 mes' : 'Publicado hace $meses meses';
  }
  final anios = dias ~/ 365;
  return anios <= 1 ? 'Publicado hace más de 1 año' : 'Publicado hace $anios años';
}

/// "2.390" o "6,5" (como se escribe en la región).
/// AF-146: "250 limpias · 200 agrícolas · 50 monte" (solo lo cargado).
String distribucionTexto(
    double limpias, double agricolas, double ganaderas, double monte) {
  return [
    if (limpias > 0) '${hectareasTexto(limpias)} limpias',
    if (agricolas > 0) '${hectareasTexto(agricolas)} agrícolas',
    if (ganaderas > 0) '${hectareasTexto(ganaderas)} ganaderas',
    if (monte > 0) '${hectareasTexto(monte)} monte',
  ].join(' · ');
}

String hectareasTexto(double ha) {
  final entero = ha.truncate();
  final s = entero.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  final dec = ((ha - entero) * 10).round();
  return dec > 0 ? '$b,$dec' : '$b';
}

class _TarjetaCampo extends StatelessWidget {
  final ActivoPublico campo;

  const _TarjetaCampo({required this.campo});

  @override
  Widget build(BuildContext context) {
    final lugar = [campo.localidad, campo.provincia]
        .where((x) => x.trim().isNotEmpty)
        .join(', ');
    final precio = campo.ofertas.isEmpty ? null : campo.ofertas.first.texto;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TarjetaBlanca(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalleCampoScreen(activo: campo),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Foto con el precio encima (o un fondo si no tiene fotos).
            Stack(
              children: [
                campo.fotos.isNotEmpty
                    ? FotoDelMercado(ruta: campo.fotos.first, alto: 190)
                    : Container(
                        height: 120,
                        color: AgroTema.verdeClaro,
                        alignment: Alignment.center,
                        child: const Icon(Icons.landscape,
                            size: 48, color: AgroTema.verde),
                      ),
                if (precio != null)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AgroTema.terracota,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        precio,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                // PUB-DIRECTO (27/11/2026): el último cambio bajó el precio.
                if (campo.bajoDePrecio)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AgroTema.verde,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.trending_down,
                              size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Bajó de precio',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (campo.fotos.length > 1)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library,
                              size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text('${campo.fotos.length}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          campo.nombre,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AgroTema.pizarra,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          color: AgroTema.pizarraSuave),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.place,
                          size: 16, color: AgroTema.terracota),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          lugar.isEmpty ? "Ubicación sin información" : lugar,
                          style: const TextStyle(
                              fontSize: 14, color: AgroTema.pizarraSuave),
                        ),
                      ),
                      const Icon(Icons.straighten,
                          size: 16, color: AgroTema.azul),
                      const SizedBox(width: 4),
                      Text(
                        campo.superficie > 0
                            ? "${hectareasTexto(campo.superficie)} ha"
                            : "— ha",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AgroTema.pizarra,
                        ),
                      ),
                    ],
                  ),
                  // AF-146 (27/11/2026): cómo están las hectáreas.
                  if (campo.tieneDistribucion) ...[
                    const SizedBox(height: 4),
                    Text(
                      distribucionTexto(campo.haLimpias, campo.haAgricolas,
                          campo.haGanaderas, campo.haMonte),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AgroTema.verde,
                      ),
                    ),
                  ],
                  // 23/12/2026: así se ve por qué aparece al filtrar.
                  if (campo.situacionTitulo == 'escriturado') ...[
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Icon(Icons.description_outlined,
                            size: 18, color: AgroTema.verde),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Escriturado, según quien publica',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AgroTema.verde,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  // GAP-MERC-01 H (25/11/2026): cuándo se publicó (la fecha
                  // se guarda al aprobar la publicación).
                  const SizedBox(height: 4),
                  Text(
                    publicadoHace(campo.ultimaActualizacion),
                    style: const TextStyle(
                        fontSize: 13, color: AgroTema.pizarraSuave),
                  ),
                  if (campo.ofertas.length > 1) ...[
                    const SizedBox(height: 6),
                    Text(
                      campo.ofertas.skip(1).map((o) => o.texto).join(" · "),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AgroTema.terracota,
                      ),
                    ),
                  ],
                  if (campo.producciones.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final a in campo.producciones)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AgroTema.verdeClaro,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${emojiActividad(a)} ${nombreActividad(a)}",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AgroTema.verde,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
