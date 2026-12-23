import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../models/activos/evento_productivo_model.dart';
import '../../services/calculo_agricola.dart';
import '../../services/calculo_carga.dart';
import '../../services/calculo_existencias.dart';
import '../../services/produccion_service.dart';
import 'actividades_campo.dart';
import 'anotar_cultivo.dart';
import 'anotar_rodeo.dart';
import 'colmenas_screen.dart';
import 'cultivos_textos.dart';
import 'detalle_cultivo_screen.dart';
import 'detalle_rodeo_screen.dart';
import 'nuevo_cultivo_screen.dart';
import 'nuevo_potrero_screen.dart';
import 'nuevo_rodeo_screen.dart';
import '../../core/theme/agro_tema.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';
import '../../core/utils/leer_numero.dart';

/// QA Grupo B (18/11/2026): desde dónde se entra a Producción.
/// QA 20/11/2026: abajo hay un solo botón. Desde el paso "lugares" es
/// "+ Lote o potrero"; en los demás casos es "+ Cargar", que pregunta qué
/// cargar (desde el paso "animales" solo ofrece animales o cultivo).
enum EnfoqueProduccion { normal, lugares, animales }

/// QA 20/11/2026: opciones del botón "+ Cargar".
enum _QueCargar { lugar, animales, cultivo }

/// Ficha por actividades (24/11/2026): actividad de un lote; los lotes
/// viejos sin actividad son de ganadería (igual que esGanadero).
String actividadDeGrupo(GrupoProductivo g) =>
    g.actividad.isEmpty ? 'ganaderia' : g.actividad;

/// Nombre claro de cada actividad, para títulos y botones.
String nombreActividad(String actividad) {
  switch (actividad) {
    case 'ganaderia':
      return 'Ganadería';
    case 'agricultura':
      return 'Agricultura';
    case 'avicultura':
      return 'Avicultura';
    case 'piscicultura':
      return 'Piscicultura';
    case 'apicultura':
      return 'Apicultura';
    default:
      return actividad.isEmpty
          ? 'Producción'
          : actividad[0].toUpperCase() + actividad.substring(1);
  }
}

IconData iconoDeActividad(String actividad) => switch (actividad) {
      'agricultura' => Icons.grass,
      'avicultura' => Icons.egg_outlined,
      'piscicultura' => Icons.set_meal,
      'apicultura' => Icons.hive,
      _ => Icons.pets,
    };

/// 18/12/2026: "Sumar actividad" pregunta cuál, y ofrece solo las que el
/// campo todavía no tiene. Devuelve null si se cierra sin elegir.
Future<String?> elegirActividadNueva(
    BuildContext context, List<String> yaTiene) {
  const ayudas = {
    'ganaderia': 'Potreros y rodeos',
    'agricultura': 'Lotes y cultivos',
    'avicultura': 'Galpones y aves',
    'piscicultura': 'Estanques y peces',
    'apicultura': 'Apiarios y colmenas',
  };
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: EstiloProduccion.fondo,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '¿Qué más hacés en el campo?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: EstiloProduccion.texto,
              ),
            ),
            const SizedBox(height: 14),
            for (final a in ordenActividades)
              if (!yaTiene.contains(a))
                TarjetaActividad(
                  actividad: a,
                  detalle: ayudas[a] ?? '',
                  onTap: () => Navigator.of(ctx).pop(a),
                ),
          ],
        ),
      ),
    ),
  );
}

/// 18/12/2026: botón grande de una actividad, con letra fácil de leer.
class TarjetaActividad extends StatelessWidget {
  final String actividad;
  final String detalle;
  final VoidCallback onTap;

  const TarjetaActividad({
    super.key,
    required this.actividad,
    required this.detalle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaBlanca(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              IconoCirculo(
                iconoDeActividad(actividad),
                color: actividad == 'agricultura'
                    ? EstiloProduccion.verde
                    : EstiloProduccion.terracota,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombreActividad(actividad),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detalle,
                      style: const TextStyle(
                        fontSize: 16,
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
    );
  }
}

/// Pantalla 1 (paso 6a, GAP-PROD-01): la produccion de un campo.
/// Muestra los rodeos con su total de cabezas y los potreros.
class ProduccionActivoScreen extends StatefulWidget {
  final String activoAgroId;
  final String nombreActivo;
  final EnfoqueProduccion enfoque;

  /// Ficha por actividades (24/11/2026): si viene, se muestra solo esa
  /// actividad ('ganaderia', 'agricultura', 'avicultura', 'piscicultura').
  /// 18/12/2026: también los lugares son solo los de esa actividad.
  final String? actividad;

  /// 18/12/2026 ("cada uno ve lo suyo"): las actividades que el dueño
  /// marcó en el campo. En la vista general se muestra solo lo de esas
  /// actividades (más lo que ya esté cargado). null = no se sabe: se
  /// muestra todo, como antes.
  final List<String>? actividadesCampo;

  const ProduccionActivoScreen({
    super.key,
    required this.activoAgroId,
    required this.nombreActivo,
    this.enfoque = EnfoqueProduccion.normal,
    this.actividad,
    this.actividadesCampo,
  });

  @override
  State<ProduccionActivoScreen> createState() => _ProduccionActivoScreenState();
}

class _RodeoConExistencias {
  final GrupoProductivo grupo;
  final ResultadoExistencias existencias;

  const _RodeoConExistencias(this.grupo, this.existencias);
}

/// GAP-AGRO-01: un cultivo de la campaña con su resumen calculado.
class _CultivoConResumen {
  final GrupoProductivo grupo;
  final ResumenCultivo resumen;

  const _CultivoConResumen(this.grupo, this.resumen);
}

class _ProduccionActivoScreenState extends State<ProduccionActivoScreen> {
  final ProduccionService _servicio = ProduccionService();

  bool cargando = true;
  String? error;
  List<UnidadProductiva> unidades = [];
  List<_RodeoConExistencias> rodeos = [];
  List<_CultivoConResumen> cultivos = [];

  /// 18/12/2026: la actividad que se está mostrando. Arranca con la que
  /// viene; si el campo resulta tener varias, pasa a null y se elige.
  late String? _actividad = widget.actividad;

  /// Las actividades del campo (marcadas o con algo cargado).
  List<String> _presentes = [];

  /// Campo con varias actividades: primero se elige con cuál trabajar, así
  /// no se mezclan vacas con colmenas.
  bool get _elegirActividad => _actividad == null && _presentes.length > 1;

  Map<String, UnidadProductiva> get unidadesPorId =>
      {for (final u in unidades) u.unidadId: u};

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultados = await Future.wait([
        _servicio.unidadesDeActivo(widget.activoAgroId),
        _servicio.gruposDeActivo(widget.activoAgroId),
      ]);

      final todasLasUnidades = resultados[0] as List<UnidadProductiva>;
      final activos = (resultados[1] as List<GrupoProductivo>)
          .where((g) => g.estado == EstadoGrupoProductivo.activo)
          .toList();
      final presentes = actividadesDelCampo(
        declaradas: widget.actividadesCampo ?? const <String>[],
        conCarga: activos.map(actividadDeGrupo),
        lugares: todasLasUnidades,
      );
      // Si quien abre pasó las actividades del campo y hay más de una, se
      // elige. Si entró a una en particular, se queda en esa.
      final actividad =
          widget.actividadesCampo != null && presentes.length > 1
              ? null
              : widget.actividad;
      final grupos = activos
          // Ficha por actividades: solo la actividad elegida, si hay una.
          .where((g) =>
              actividad == null || actividadDeGrupo(g) == actividad)
          .toList()
        ..sort((a, b) => a.nombre.compareTo(b.nombre));

      // GAP-AGRO-01: los cultivos no son rodeos (no tienen cabezas).
      final agricolas = grupos.where((g) => g.esAgricola).toList();
      final conResumen = await Future.wait(agricolas.map((g) async {
        final eventos = await _servicio.eventosDeGrupo(
          activoAgroId: g.activoAgroId,
          grupoId: g.grupoId,
        );
        return _CultivoConResumen(
          g,
          calcularResumenCultivo(
              eventos.where((e) => tiposEventoAgricola.contains(e.tipo))),
        );
      }));

      final conExistencias =
          await Future.wait(grupos.where((g) => !g.esAgricola).map((g) async {
        final existencias = await _servicio.existenciasDeGrupo(g);
        return _RodeoConExistencias(g, existencias);
      }));

      if (!mounted) return;

      setState(() {
        _actividad = actividad;
        _presentes = presentes;
        unidades = todasLasUnidades
            .where((u) => !u.estaArchivada)
            .toList()
          ..sort((a, b) => a.nombre.compareTo(b.nombre));
        rodeos = conExistencias;
        cultivos = conResumen;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = mensajeDeError('No se pudo cargar la producción', e);
        cargando = false;
      });
    }
  }

  /// Entra a una actividad. Al volver se actualizan los números.
  Future<void> _abrirActividad(String actividad) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProduccionActivoScreen(
          activoAgroId: widget.activoAgroId,
          nombreActivo: widget.nombreActivo,
          actividad: actividad,
        ),
      ),
    );
    if (mounted) await cargar();
  }

  Future<void> _sumarActividad() async {
    final nueva = await elegirActividadNueva(context, _presentes);
    if (nueva != null && mounted) await _abrirActividad(nueva);
  }

  /// "120 cabezas", "40 colmenas", "2 cultivos" o por dónde empezar.
  String _resumenActividad(String actividad) {
    if (actividad == 'agricultura') {
      final n = cultivos.length;
      if (n > 0) return '$n ${n == 1 ? 'cultivo' : 'cultivos'}';
    } else {
      final suyos =
          rodeos.where((r) => actividadDeGrupo(r.grupo) == actividad);
      final total =
          suyos.fold<int>(0, (s, r) => s + r.existencias.totalCabezas);
      if (total < 0) return 'Revisar las cuentas';
      if (total > 0) return '$total ${palabraCantidad(actividad, total)}';
    }
    final lugares = unidades
        .where((u) => tiposDeLugar(actividad).contains(u.tipo))
        .length;
    if (lugares > 0) {
      return '$lugares ${_palabraLugar(actividad, lugares)}';
    }
    return 'Empezá cargando tu ${_palabraLugar(actividad, 1)}';
  }

  static String _palabraLugar(String actividad, int cantidad) {
    final (uno, varios) = switch (actividad) {
      'ganaderia' => ('potrero', 'potreros o corrales'),
      'agricultura' => ('lote', 'lotes'),
      'avicultura' => ('galpón', 'galpones'),
      'piscicultura' => ('estanque', 'estanques'),
      'apicultura' => ('apiario', 'apiarios'),
      _ => ('lugar', 'lugares'),
    };
    return cantidad == 1 ? uno : varios;
  }

  /// Lugares que no se ven en ninguna actividad del campo (por ejemplo, un
  /// galpón de herramientas): se muestran aparte para no perder ninguno.
  List<UnidadProductiva> get _otrosLugares {
    // Dentro de una actividad de un campo con varias, los demás lugares
    // están en la pantalla anterior.
    if (_actividad != null && widget.actividadesCampo == null) return [];
    final visibles = _actividad != null ? [_actividad!] : _presentes;
    Set<String> carga(String a) => {
          for (final r in rodeos)
            if (actividadDeGrupo(r.grupo) == a) ...[
              ...r.existencias.porUnidad.keys,
              if (r.grupo.unidadInicialId != null) r.grupo.unidadInicialId!,
            ],
        };
    return unidades
        .where((u) => !visibles.any(
            (a) => esLugarDeActividad(u, a, lugaresConCarga: carga(a))))
        .toList();
  }

  List<Widget> _seccionOtrosLugares() {
    final otros = _otrosLugares;
    if (otros.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      const TituloSeccion('Otros lugares del campo', icono: Icons.crop_square),
      TarjetaBlanca(
        child: Column(
          children: [
            for (var i = 0; i < otros.length; i++)
              _filaUnidad(otros[i], ultima: i == otros.length - 1),
          ],
        ),
      ),
    ];
  }

  /// 18/12/2026: campo mixto, o mixto con apicultura. Un botón grande por
  /// actividad, cada una con sus números.
  Widget _pantallaElegir() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
      children: [
        Text(
          widget.nombreActivo,
          style: const TextStyle(
            fontSize: 16,
            color: EstiloProduccion.textoSuave,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '¿Con qué vas a trabajar?',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: EstiloProduccion.texto,
          ),
        ),
        const SizedBox(height: 16),
        for (final a in _presentes)
          TarjetaActividad(
            actividad: a,
            detalle: _resumenActividad(a),
            onTap: () => _abrirActividad(a),
          ),
        ..._seccionOtrosLugares(),
      ],
    );
  }

  Future<void> abrir(Widget pantalla) async {
    final guardo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => pantalla),
    );
    if (guardo == true) await cargar();
  }

  @override
  Widget build(BuildContext context) {
    final totalCabezas =
        rodeos.fold<int>(0, (suma, r) => suma + r.existencias.totalCabezas);
    // GAP-PROD-02 (18/11/2026): con aves o peces se dice "animales".
    final soloGanaderia = rodeos.every((r) => r.grupo.esGanadero);
    // QA (18/11/2026): un total negativo es un error de carga: se muestra
    // "Revisar" en vez del número.
    final totalNegativo = totalCabezas < 0;
    // Concepto 25.64 (18/12/2026): con abejas se dice "colmenas".
    final soloApicultura =
        rodeos.isNotEmpty && rodeos.every((r) => r.grupo.esApicola);
    // 18/12/2026: también en la vista general, si todo lo cargado son
    // colmenas, se habla de colmenas.
    final esApicultura = _actividad == 'apicultura' || soloApicultura;
    final palabraTotal = soloGanaderia
        ? palabraCantidad('ganaderia', totalCabezas)
        : soloApicultura
            ? palabraCantidad('apicultura', totalCabezas)
            : palabraCantidad('otra', totalCabezas);
    // Ficha por actividades: qué partes se muestran.
    // 18/12/2026 ("cada uno ve lo suyo"): en la vista general, solo las
    // actividades del campo (y lo que ya tenga cargado).
    final declaradas = widget.actividadesCampo;
    final declaraAnimales = declaradas == null ||
        declaradas.isEmpty ||
        declaradas.any((a) => a != 'agricultura');
    final declaraCultivos = declaradas == null ||
        declaradas.isEmpty ||
        declaradas.contains('agricultura');
    final verAnimales = _actividad != null
        ? _actividad != 'agricultura'
        : declaraAnimales || rodeos.isNotEmpty;
    final verCultivos = _actividad != null
        ? _actividad == 'agricultura'
        : declaraCultivos || cultivos.isNotEmpty;
    // 15/12/2026: en Agricultura se muestran y se suman solo los lotes
    // (y los invernaderos). Antes sumaba también los potreros de ganadería.
    final esAgricultura = _actividad == 'agricultura';
    final unaActividad = _actividad;
    // Lugares que ya tienen animales (de esta actividad, si hay una).
    final lugaresConAnimales = <String>{
      for (final r in rodeos) ...r.existencias.porUnidad.keys,
      for (final r in rodeos)
        if (r.grupo.unidadInicialId != null) r.grupo.unidadInicialId!,
    };
    // 18/12/2026: cada actividad ve solo sus lugares (el apicultor, sus
    // apiarios; el ganadero, sus potreros y corrales).
    final lugaresVisibles = unaActividad == null
        ? unidades
        : unidades
            .where((u) => esLugarDeActividad(u, unaActividad,
                lugaresConCarga: lugaresConAnimales))
            .toList();
    final haVisibles =
        lugaresVisibles.fold<double>(0, (s, u) => s + (u.superficieHa ?? 0));
    // En Apicultura, primero el apiario y después las colmenas: un solo
    // camino, sin dos botones que compitan.
    final faltaApiario = _actividad == 'apicultura' &&
        lugaresVisibles.isEmpty &&
        rodeos.isEmpty;
    // Carga fácil (16/12/2026): lotes donde se puede sembrar y los que ya
    // tienen un cultivo, para ofrecer "¿Qué sembraste acá?" en los vacíos.
    final lotesAgricolas = unidades
        .where((u) =>
            u.tipo == TipoUnidadProductiva.lote ||
            u.tipo == TipoUnidadProductiva.invernadero)
        .toList();
    final lotesConCultivo =
        cultivos.map((c) => c.grupo.unidadInicialId).whereType<String>().toSet();
    // 23/12/2026: lotes con algo todavía en pie (o sin sembrar). Si todo lo
    // del lote ya se cosechó, se ofrece "¿Qué sembraste después?".
    final lotesConCultivoEnPie = cultivos
        .where((c) => !_yaCosechado(c.resumen))
        .map((c) => c.grupo.unidadInicialId)
        .whereType<String>()
        .toSet();
    // 23/12/2026: en Ganadería cada potrero sale una sola vez, con sus
    // animales, sus hectáreas y su estado. Lo demás está en su ficha.
    final listaUnica = _actividad == 'ganaderia';
    final carga = listaUnica ? _carga : null;
    final cargaPorLugar = <String, CargaPotrero>{
      if (carga != null)
        for (final p in carga.potreros) p.unidad.unidadId: p,
    };

    return Scaffold(
      appBar: BarraCampo(
        title: Text(_actividad == null
            ? 'Producción'
            : nombreActividad(_actividad!)),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _mensajeError()
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: _elegirActividad
                      ? _pantallaElegir()
                      : ListView(
                    // 16/12/2026: más espacio abajo, para que el botón no
                    // tape el último texto.
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
                    children: [
                      // 16/12/2026: arriba solo el nombre del campo; los
                      // números ya están en los cuadros (antes se repetían).
                      Text(
                        widget.nombreActivo,
                        style: const TextStyle(
                          fontSize: 14,
                          color: EstiloProduccion.textoSuave,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ResumenNumeros([
                        if (verAnimales)
                        (
                          totalNegativo ? 'Revisar' : '$totalCabezas',
                          palabraTotal,
                          esApicultura ? Icons.hive : Icons.pets,
                          EstiloProduccion.terracota,
                        ),
                        if (verCultivos)
                        (
                          '${cultivos.length}',
                          cultivos.length == 1 ? 'cultivo' : 'cultivos',
                          Icons.grass,
                          EstiloProduccion.verde,
                        ),
                        // 18/12/2026: al apicultor las hectáreas no le dicen
                        // nada; en Apicultura no se muestran.
                        if (_actividad != 'apicultura')
                        (
                          numeroAgro(haVisibles),
                          esAgricultura ? 'ha en lotes' : 'ha cargadas',
                          Icons.crop_square,
                          AgroTema.azul,
                        ),
                      ]),
                      const SizedBox(height: 20),
                      if (verAnimales) ...[
                      TituloSeccion(
                          esApicultura
                              ? 'Colmenas'
                              : soloGanaderia
                                  ? 'Rodeos'
                                  : 'Animales',
                          icono: esApicultura ? Icons.hive : Icons.pets),
                      // Carga fácil (16/12/2026): botón directo.
                      if (!faltaApiario) ...[
                      BotonGrande(
                        texto: esApicultura
                            ? '+ Cargar colmenas'
                            : '+ Cargar animales',
                        icono: esApicultura ? Icons.hive : Icons.pets,
                        flecha: true,
                        onPressed: cargando ? null : () => _nuevosAnimales(),
                      ),
                      const SizedBox(height: 12),
                      ],
                      if (rodeos.isEmpty)
                        EstadoVacio(
                          icono: esApicultura ? Icons.hive : Icons.pets,
                          texto: faltaApiario
                              ? 'Primero cargá tu apiario con el botón de '
                                  'abajo. Después te preguntamos cuántas '
                                  'colmenas tiene.'
                              : esApicultura
                              ? 'Todavía no hay colmenas. Tocá "+ Cargar '
                                  'colmenas" y poné cuántas tenés.'
                              : listaUnica
                              ? 'Todavía no hay animales. Tocá "+ Cargar '
                                  'animales" o tocá un potrero de la lista.'
                              : 'Todavía no hay animales. Tocá "+ Cargar '
                                  'animales" o "¿Qué animales hay acá?" en '
                                  'un potrero.',
                        ),
                      ...rodeos.map(_tarjetaRodeo),
                      // AF-126: carga animal por potrero (solo ganadería).
                      // 23/12/2026: en Ganadería va en la lista de potreros.
                      if (!listaUnica &&
                          rodeos.any((r) => r.grupo.esGanadero)) ...[
                        const SizedBox(height: 8),
                        _tarjetaCarga(),
                      ],
                      const SizedBox(height: 24),
                      ],
                      if (verCultivos) ...[
                      const TituloSeccion('Cultivos', icono: Icons.grass),
                      // Carga fácil (16/12/2026): botón directo.
                      if (lotesAgricolas.isNotEmpty) ...[
                        BotonGrande(
                          texto: '+ Cargar cultivo',
                          icono: Icons.grass,
                          flecha: true,
                          onPressed: cargando ? null : () => _nuevoCultivo(),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (cultivos.isEmpty)
                        EstadoVacio(
                          icono: Icons.grass,
                          texto: lotesAgricolas.isEmpty
                              ? 'Para cargar un cultivo, primero cargá un '
                                  'lote: tocá $_ayudaBotonLugar'
                                  '${esAgricultura ? '.' : ' y elegí "Lote".'}'
                              : 'Todavía no hay cultivos. Tocá "+ Cargar '
                                  'cultivo" o "¿Qué sembraste acá?" en un '
                                  'lote.',
                        ),
                      ...cultivos.map(_tarjetaCultivo),
                      const SizedBox(height: 24),
                      ],
                      TituloSeccion(
                          switch (_actividad) {
                            'ganaderia' => 'Potreros y corrales',
                            'agricultura' => 'Lotes',
                            'avicultura' => 'Galpones',
                            'piscicultura' => 'Estanques',
                            'apicultura' => 'Apiarios',
                            _ => 'Lotes, potreros y corrales',
                          },
                          icono: Icons.crop_square),
                      if (lugaresVisibles.isEmpty)
                        EstadoVacio(
                          icono: Icons.crop_square,
                          texto: unaActividad != null
                              ? 'Todavía no hay '
                                  '${_palabraLugar(unaActividad, 2)}. '
                                  'Tocá $_ayudaBotonLugar.'
                              : 'Empezá por acá: tocá '
                                  '$_ayudaBotonLugar'
                                  ' y cargá tus potreros, lotes, corrales, '
                                  'galpones, estanques o apiarios.',
                        )
                      else
                        TarjetaBlanca(
                          child: Column(
                            children: [
                              for (var i = 0; i < lugaresVisibles.length; i++)
                                if (listaUnica)
                                  _filaPotrero(
                                    lugaresVisibles[i],
                                    cargaPorLugar[lugaresVisibles[i].unidadId],
                                    ultima: i == lugaresVisibles.length - 1,
                                  )
                                else
                                _filaUnidad(
                                  lugaresVisibles[i],
                                  ultima: i == lugaresVisibles.length - 1,
                                  // Carga fácil (16/12/2026): en un lugar
                                  // vacío, el botón para empezar.
                                  accion: _accionLugar(
                                    lugaresVisibles[i],
                                    verCultivos: verCultivos,
                                    verAnimales: verAnimales,
                                    esLoteAgricola: lotesAgricolas
                                        .contains(lugaresVisibles[i]),
                                    tieneCultivo: lotesConCultivo
                                        .contains(lugaresVisibles[i].unidadId),
                                    cultivoEnPie: lotesConCultivoEnPie
                                        .contains(lugaresVisibles[i].unidadId),
                                    tieneAnimales: lugaresConAnimales
                                        .contains(lugaresVisibles[i].unidadId),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      if ((carga?.cabezasSinUbicacion ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            '${carga!.cabezasSinUbicacion} cabezas no dicen en '
                            'qué potrero están.',
                            style: const TextStyle(
                                fontSize: 16,
                                height: 1.4,
                                color: EstiloProduccion.texto),
                          ),
                        ),
                      ..._seccionOtrosLugares(),
                    ],
                  ),
                ),
      bottomNavigationBar: _elegirActividad &&
              ordenActividades.every(_presentes.contains)
          ? null
          : SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: _botonesAbajo(),
        ),
      ),
    );
  }

  /// Carga fácil (16/12/2026): abre "¿Qué sembraste?", con el lote ya
  /// elegido si viene.
  Future<void> _nuevoCultivo({String? loteId}) => abrir(NuevoCultivoScreen(
        activoAgroId: widget.activoAgroId,
        unidades: unidades,
        loteInicialId: loteId,
      ));

  /// Carga fácil (16/12/2026): abre "¿Qué animales hay?", con el lugar y
  /// la actividad ya elegidos si vienen.
  Future<void> _nuevosAnimales({String? unidadId, String? actividad}) =>
      abrir(NuevoRodeoScreen(
        activoAgroId: widget.activoAgroId,
        unidades: unidades,
        unidadInicialId: unidadId,
        actividadInicial: actividad ?? _actividad,
      ));

  /// Carga fácil (16/12/2026): el botón grande de un lugar vacío.
  /// Lote vacío: "¿Qué sembraste acá?"; si ya se cosechó, "¿Qué sembraste
  /// después?" (por ejemplo, maíz de segunda después del trigo). Potrero, corral, galpón o
  /// estanque vacío: "¿Qué animales hay acá?".
  Widget? _accionLugar(
    UnidadProductiva u, {
    required bool verCultivos,
    required bool verAnimales,
    required bool esLoteAgricola,
    required bool tieneCultivo,
    required bool cultivoEnPie,
    required bool tieneAnimales,
  }) {
    if (verCultivos && esLoteAgricola && !cultivoEnPie) {
      return BotonGrande(
        texto: tieneCultivo
            ? '¿Qué sembraste después?'
            : '¿Qué sembraste acá?',
        contorno: tieneCultivo,
        onPressed: () => _nuevoCultivo(loteId: u.unidadId),
      );
    }
    final String? actividad = switch (u.tipo) {
      TipoUnidadProductiva.potrero ||
      TipoUnidadProductiva.corral ||
      TipoUnidadProductiva.tambo =>
        'ganaderia',
      TipoUnidadProductiva.galpon => 'avicultura',
      TipoUnidadProductiva.estanque => 'piscicultura',
      // Concepto 25.64 (18/12/2026).
      TipoUnidadProductiva.apiario => 'apicultura',
      _ => null,
    };
    // 18/12/2026: dentro de una actividad se ofrece solo lo de ella.
    final esDeAca = _actividad == null || _actividad == actividad;
    if (verAnimales && actividad != null && esDeAca && !tieneAnimales) {
      return BotonGrande(
        texto: actividad == 'apicultura'
            ? '¿Cuántas colmenas hay acá?'
            : '¿Qué animales hay acá?',
        onPressed: () =>
            _nuevosAnimales(unidadId: u.unidadId, actividad: actividad),
      );
    }
    return null;
  }

  /// QA 20/11/2026: un solo botón abajo.
  /// - Desde el paso "lugares": "+ Lote o potrero" (como antes).
  /// - Desde el paso "animales": "+ Cargar" con animales o cultivo.
  /// - Normal: "+ Cargar" con lugar, animales o cultivo.
  /// Mientras carga la pantalla el botón espera, para no abrir las
  /// pantallas sin la lista de lugares.
  Widget _botonesAbajo() {
    if (_elegirActividad) {
      return BotonGrande(
        texto: 'Sumar otra actividad',
        icono: Icons.add,
        contorno: true,
        onPressed: cargando ? null : _sumarActividad,
      );
    }
    if (widget.enfoque == EnfoqueProduccion.lugares && _actividad == null) {
      return BotonGrande(
        texto: '+ Lote o potrero',
        onPressed: () => abrir(NuevoPotreroScreen(
          activoAgroId: widget.activoAgroId,
        )),
      );
    }
    // 16/12/2026: dentro de una actividad (Ganadería, Agricultura...) ya
    // hay botones grandes para animales y cultivos. Abajo queda solo el
    // de lugares, con su nombre, para no tener dos botones parecidos.
    if (_actividad != null) {
      return BotonGrande(
        texto: _textoBotonLugar,
        onPressed: cargando
            ? null
            : () => abrir(NuevoPotreroScreen(
                  activoAgroId: widget.activoAgroId,
                  // 18/12/2026: solo los tipos de esta actividad (en
                  // Apicultura, directo "Apiario").
                  tiposOfrecidos: tiposDeLugar(_actividad!),
                )),
      );
    }
    return BotonGrande(
      texto: '+ Cargar',
      onPressed: cargando
          ? null
          : () => _elegirQueCargar(
                conLugar: widget.enfoque == EnfoqueProduccion.normal,
              ),
    );
  }

  /// 16/12/2026: texto del botón de abajo dentro de una actividad.
  String get _textoBotonLugar {
    switch (_actividad) {
      case 'agricultura':
        return '+ Cargar lote';
      case 'avicultura':
        return '+ Cargar galpón';
      case 'piscicultura':
        return '+ Cargar estanque';
      case 'apicultura':
        return '+ Cargar apiario';
      default:
        return '+ Cargar potrero o corral';
    }
  }

  /// 16/12/2026: cómo se nombra el botón de lugares en las ayudas.
  String get _ayudaBotonLugar {
    if (widget.enfoque == EnfoqueProduccion.lugares && _actividad == null) {
      return '"+ Lote o potrero"';
    }
    if (_actividad != null) return '"$_textoBotonLugar"';
    return '"+ Cargar" → Lugar';
  }

  /// QA 20/11/2026: menú de abajo que pregunta qué cargar.
  Future<void> _elegirQueCargar({required bool conLugar}) async {
    final eleccion = await showModalBottomSheet<_QueCargar>(
      context: context,
      backgroundColor: EstiloProduccion.fondo,
      showDragHandle: true,
      // QA T4-08 (20/11/2026): en celulares chicos no entraba ("Cultivo"
      // quedaba cortado). Ahora el menú se desliza si no entra.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '¿Qué querés cargar?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: EstiloProduccion.texto,
                ),
              ),
              if (conLugar && unidades.isEmpty) ...[
                const SizedBox(height: 4),
                const Text(
                  'Si es la primera vez, empezá por Lugar.',
                  style: TextStyle(
                    fontSize: 14,
                    color: EstiloProduccion.textoSuave,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (conLugar)
                _opcionCargar(
                  ctx,
                  _QueCargar.lugar,
                  Icons.crop_square,
                  AgroTema.azul,
                  'Lugar',
                  'Potrero, lote, corral, galpón, estanque o apiario',
                ),
              // Ficha por actividades: en Agricultura no se ofrecen animales.
              // 18/12/2026: tampoco en un campo que solo es agrícola.
              if (_actividad != 'agricultura' && _ofrecerAnimales)
              _opcionCargar(
                ctx,
                _QueCargar.animales,
                Icons.pets,
                EstiloProduccion.terracota,
                'Animales',
                'Rodeo, lote de animales o colmenas',
              ),
              // Ficha por actividades: en una actividad con animales no se
              // ofrece cultivo.
              if ((_actividad == null && _ofrecerCultivos) ||
                  _actividad == 'agricultura')
              _opcionCargar(
                ctx,
                _QueCargar.cultivo,
                Icons.grass,
                EstiloProduccion.verde,
                'Cultivo',
                'Siembra en un lote',
              ),
            ],
          ),
        ),
      ),
    );

    if (eleccion == null || !mounted) return;
    switch (eleccion) {
      case _QueCargar.lugar:
        await abrir(NuevoPotreroScreen(activoAgroId: widget.activoAgroId));
        break;
      case _QueCargar.animales:
        await abrir(NuevoRodeoScreen(
          activoAgroId: widget.activoAgroId,
          unidades: unidades,
        ));
        break;
      case _QueCargar.cultivo:
        await abrir(NuevoCultivoScreen(
          activoAgroId: widget.activoAgroId,
          unidades: unidades,
        ));
        break;
    }
  }

  Widget _opcionCargar(
    BuildContext ctx,
    _QueCargar valor,
    IconData icono,
    Color color,
    String titulo,
    String ayuda,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TarjetaBlanca(
        onTap: () => Navigator.of(ctx).pop(valor),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconoCirculo(icono, color: color, tamano: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ayuda,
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
    );
  }

  /// 18/12/2026 ("cada uno ve lo suyo"): qué se ofrece en "+ Cargar"
  /// según las actividades del campo (y lo que ya tenga cargado).
  bool get _ofrecerAnimales {
    final d = widget.actividadesCampo;
    if (d == null || d.isEmpty || rodeos.isNotEmpty) return true;
    return d.any((a) => a != 'agricultura');
  }

  bool get _ofrecerCultivos {
    final d = widget.actividadesCampo;
    if (d == null || d.isEmpty || cultivos.isNotEmpty) return true;
    return d.contains('agricultura');
  }

  /// GAP-PROD-02: ícono según la especie del lote.
  IconData _iconoActividad(String actividad) {
    switch (actividad) {
      case 'avicultura':
        return Icons.egg_outlined;
      case 'piscicultura':
        return Icons.set_meal;
      case 'apicultura':
        return Icons.hive;
      default:
        return Icons.pets;
    }
  }

  Widget _tarjetaRodeo(_RodeoConExistencias rodeo) {
    final existencias = rodeo.existencias;
    final lugares = existencias.porUnidad.keys
        .map((id) => nombreUnidad(id, unidadesPorId))
        .join(' y ');
    final discrepancias = existencias.discrepancias.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TarjetaBlanca(
        onTap: () => abrir(DetalleRodeoScreen(
          grupo: rodeo.grupo,
          unidades: unidades,
        )),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          Row(
            children: [
              IconoCirculo(_iconoActividad(rodeo.grupo.actividad),
                  color: EstiloProduccion.terracota, tamano: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rodeo.grupo.nombre,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${existencias.totalCabezas < 0 ? 'Revisar las cuentas' : '${existencias.totalCabezas} ${palabraCantidad(rodeo.grupo.actividad, existencias.totalCabezas)}'}'
                      '${lugares.isEmpty ? '' : ' · $lugares'}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: EstiloProduccion.textoSuave,
                      ),
                    ),
                    if (discrepancias > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        discrepancias == 1
                            ? '1 cuenta para revisar'
                            : '$discrepancias cuentas para revisar',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: EstiloProduccion.rojo,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: EstiloProduccion.textoSuave),
            ],
          ),
              // Carga fácil (16/12/2026): anotar sin entrar al rodeo.
              const SizedBox(height: 12),
              BotonGrande(
                texto: '+ Anotar lo que hiciste',
                contorno: true,
                onPressed: () async {
                  final guardo = await anotarLoQueHicisteRodeo(
                    context,
                    grupo: rodeo.grupo,
                    unidades: unidades,
                    existencias: rodeo.existencias,
                  );
                  if (guardo) await cargar();
                },
              ),
              // 21/12/2026: la cosecha de miel, a la vista.
              if (rodeo.grupo.esApicola && existencias.totalCabezas > 0) ...[
                const SizedBox(height: 8),
                BotonGrande(
                  texto: 'Cosecha de miel',
                  icono: Icons.water_drop_outlined,
                  contorno: true,
                  onPressed: () async {
                    if (await abrirCosechaMiel(
                      context,
                      grupo: rodeo.grupo,
                      unidades: unidades,
                      existencias: existencias,
                    )) {
                      await cargar();
                    }
                  },
                ),
              ],
              // AF-190 (18/12/2026): las colmenas numeradas, a un toque.
              if (rodeo.grupo.esApicola) ...[
                const SizedBox(height: 8),
                BotonGrande(
                  texto: 'Ver colmenas una por una',
                  icono: Icons.hive,
                  contorno: true,
                  onPressed: () => abrir(ColmenasScreen(
                    grupo: rodeo.grupo,
                    unidades: unidades,
                    unidadId: existencias.porUnidad.keys.isNotEmpty
                        ? existencias.porUnidad.keys.first
                        : rodeo.grupo.unidadInicialId,
                    totalColmenas: existencias.totalCabezas,
                    categoria: categoriaPrincipal(existencias.porCategoria),
                  )),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaCultivo(_CultivoConResumen c) {
    final r = c.resumen;
    final detalle = r.haSembradas == 0 && r.haCosechadas == 0
        ? 'Sin sembrar todavía'
        : r.rendimiento != null
            ? '${numeroAgro(r.haCosechadas)} ha cosechadas · '
                '${numeroAgro(r.toneladas)} tn · '
                '${numeroAgro(r.rendimiento!)}\u00A0tn/\u2060ha'
            : '${numeroAgro(r.haSembradas)} ha sembradas · en curso';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TarjetaBlanca(
        onTap: () => abrir(DetalleCultivoScreen(
          grupo: c.grupo,
          unidades: unidades,
        )),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          Row(
            children: [
              const IconoCirculo(Icons.grass,
                  color: EstiloProduccion.verde, tamano: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.grupo.nombre,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detalle,
                      style: const TextStyle(
                          fontSize: 15, color: EstiloProduccion.textoSuave),
                    ),
                    if (r.cosechaSinSiembraSuficiente) ...[
                      const SizedBox(height: 4),
                      // 03/12/2026: dice qué falta, con los números.
                      Text(
                        r.haSembradas == 0
                            ? 'Revisar: falta cargar la siembra'
                            : 'Revisar: se cosecharon '
                                '${numeroAgro(r.haCosechadas)} ha y figuran '
                                '${numeroAgro(r.haSembradas)} ha sembradas',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: EstiloProduccion.rojo,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: EstiloProduccion.textoSuave),
            ],
          ),
              // Carga fácil (16/12/2026): anotar sin entrar al cultivo.
              const SizedBox(height: 12),
              BotonGrande(
                texto: '+ Anotar lo que hiciste',
                contorno: true,
                onPressed: () async {
                  if (await anotarLoQueHiciste(context, c.grupo)) {
                    await cargar();
                  }
                },
              ),
              // 21/12/2026: la cosecha, a la vista mientras quede algo
              // sembrado sin cosechar (así no se carga dos veces).
              if (r.haSembradas > r.haCosechadas) ...[
                const SizedBox(height: 8),
                BotonGrande(
                  texto: 'Cosecha',
                  icono: Icons.agriculture,
                  contorno: true,
                  onPressed: () async {
                    final guardo = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => RegistrarEventoCultivoScreen(
                          grupo: c.grupo,
                          tipo: TipoEventoProductivo.cosecha,
                        ),
                      ),
                    );
                    if (guardo == true) await cargar();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // AF-126 (03/12/2026): carga animal
  // ---------------------------------------------------------------

  ResultadoCarga get _carga => calcularCarga(
        unidades: unidades,
        existenciasPorUnidad: sumarExistencias(rodeos
            .where((r) => r.grupo.esGanadero)
            .map((r) => r.existencias.porUnidad)),
      );

  static String _dec(double v, {int decimales = 1}) {
    final t = v.toStringAsFixed(decimales);
    final limpio = t.contains('.')
        ? t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
        : t;
    return limpio.replaceAll('.', ',');
  }

  Widget _tarjetaCarga() {
    final carga = _carga;
    return TarjetaBlanca(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.speed, color: EstiloProduccion.terracota),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Carga animal',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Tocá un potrero para cargar sus hectáreas y cuántas vacas por '
              'hectárea da.',
              style: TextStyle(fontSize: 14, color: EstiloProduccion.textoSuave),
            ),
            const SizedBox(height: 8),
            if (carga.potreros.isEmpty)
              const Text(
                'Los animales todavía no están en ningún potrero. Al cargarlos, '
                'elegí en qué potrero están.',
                style: TextStyle(color: EstiloProduccion.textoSuave, height: 1.4),
              ),
            for (final p in carga.potreros) _filaCarga(p),
            if (carga.cabezasSinUbicacion > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${carga.cabezasSinUbicacion} cabezas no dicen en qué potrero '
                  'están: no entran en la cuenta.',
                  style: const TextStyle(
                      fontSize: 13, color: EstiloProduccion.textoSuave),
                ),
              ),
            if (carga.categoriasSinTabla.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${carga.categoriasSinTabla.join(', ')}: se cuenta como 1 EV '
                  'por cabeza.',
                  style: const TextStyle(
                      fontSize: 13, color: EstiloProduccion.textoSuave),
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'EV es "equivalente vaca", y es orientativo: vaca 1 · toro 1,3 · '
              'novillo 0,9 · vaquillona 0,8 · novillito 0,7 · ternero/a 0,5. '
              'Agro Fields no recomienda '
              'cuántos animales tener: hacé la cuenta con tu ingeniero.',
              // 16/12/2026: letra más grande (antes 12, costaba leer).
              style: TextStyle(
                  fontSize: 14, height: 1.4, color: EstiloProduccion.textoSuave),
            ),
          ],
        ),
      ),
    );
  }

  /// Color, fondo y palabra de cada estado de la carga animal.
  static (Color, Color, String) _estiloEstado(EstadoCarga e) => switch (e) {
      EstadoCarga.bien => (
          EstiloProduccion.verde,
          EstiloProduccion.verdeClaro,
          'Bien'
        ),
      EstadoCarga.justo => (
          const Color(0xFF8A6100),
          const Color(0xFFFFF1C7),
          'Justo'
        ),
      EstadoCarga.pasado => (
          EstiloProduccion.rojo,
          EstiloProduccion.rojoFondo,
          'Pasado'
        ),
      _ => (
          EstiloProduccion.terracota,
          AgroTema.terracotaClaro,
          'Falta un dato'
        ),
    };

  Widget _chipEstado(EstadoCarga e) {
    final (color, fondo, texto) = _estiloEstado(e);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(texto,
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700, color: color)),
    );
  }

  /// true si el cultivo ya se cosechó entero.
  static bool _yaCosechado(ResumenCultivo r) =>
      r.haCosechadas > 0 && r.haCosechadas >= r.haSembradas;

  String _textoHa(double ha) => '${conPuntosDeMiles(_dec(ha))}\u00A0ha';

  String _textoCabezas(int n) =>
      '${conPuntosDeMiles('$n')} ${palabraCantidad('ganaderia', n)}';

  /// 23/12/2026: un potrero en un solo renglón: nombre, estado, cabezas y
  /// hectáreas. Al tocarlo se abre su ficha.
  Widget _filaPotrero(UnidadProductiva u, CargaPotrero? p,
      {required bool ultima}) {
    final datos = [
      p == null ? 'Sin animales' : _textoCabezas(p.cabezas),
      if ((u.superficieHa ?? 0) > 0) _textoHa(u.superficieHa!),
    ].join(' · ');
    return InkWell(
      onTap: () => _abrirFichaPotrero(u, p),
      hoverColor: const Color(0x3DD96A2B),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: ultima
              ? null
              : const Border(bottom: BorderSide(color: Color(0xFFEEF0EA))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Con letra grande, el estado baja al otro renglón.
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(u.nombre,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      if (p != null) _chipEstado(p.estado),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(datos,
                      style: const TextStyle(
                          fontSize: 16, color: EstiloProduccion.textoSuave)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                color: EstiloProduccion.textoSuave),
          ],
        ),
      ),
    );
  }

  /// 23/12/2026: la ficha del potrero: qué hay, cuánto entra, un solo
  /// "Editar" y la explicación de la cuenta. Lo que se elige se hace
  /// después de cerrarla.
  Future<void> _abrirFichaPotrero(UnidadProductiva u, CargaPotrero? p) async {
    final rodeosAca = [
      for (final r in rodeos)
        if (r.existencias.porUnidad.containsKey(u.unidadId)) r,
    ];
    final enVacas = p == null ? null : textoCargaEnVacas(p);
    final accion = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      backgroundColor: EstiloProduccion.fondo,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(u.nombre,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700)),
                  if (p != null) _chipEstado(p.estado),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [
                  nombreTipoUnidad(u.tipo),
                  if ((u.superficieHa ?? 0) > 0) _textoHa(u.superficieHa!),
                  if (u.capacidad != null) 'entran ${u.capacidad} animales',
                  if ((u.receptividadEvHa ?? 0) > 0)
                    'da ${_dec(u.receptividadEvHa!, decimales: 2)} vacas por ha',
                ].join(' · '),
                style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: EstiloProduccion.textoSuave),
              ),
              if (p != null && enVacas != null) ...[
                const SizedBox(height: 14),
                Text(enVacas.cuenta,
                    style: const TextStyle(
                        fontSize: 17,
                        height: 1.4,
                        color: EstiloProduccion.texto)),
                Text(
                  // En la ficha no se toca el renglón: se toca "Editar".
                  switch (p.estado) {
                    EstadoCarga.sinHectareas =>
                      'Faltan las hectáreas. Cargalas en "Editar".',
                    EstadoCarga.sinReceptividad =>
                      'Falta cuántas vacas por hectárea da. Cargalo en '
                          '"Editar".',
                    _ => enVacas.remate,
                  },
                  style: TextStyle(
                      fontSize: 18,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: _estiloEstado(p.estado).$1),
                ),
              ],
              const SizedBox(height: 16),
              if (rodeosAca.isEmpty)
                BotonGrande(
                  texto: '¿Qué animales hay acá?',
                  onPressed: () => Navigator.of(ctx).pop(() => _nuevosAnimales(
                      unidadId: u.unidadId, actividad: 'ganaderia')),
                )
              else
                for (final r in rodeosAca)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TarjetaBlanca(
                      onTap: () =>
                          Navigator.of(ctx).pop(() => abrir(DetalleRodeoScreen(
                                grupo: r.grupo,
                                unidades: unidades,
                              ))),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.grupo.nombre,
                                      style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(
                                    _textoAnimales(r.existencias
                                            .porUnidad[u.unidadId] ??
                                        const {}),
                                    style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.4,
                                        color: EstiloProduccion.textoSuave),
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
              const SizedBox(height: 10),
              BotonGrande(
                texto: 'Editar',
                icono: Icons.edit_outlined,
                contorno: true,
                onPressed: () =>
                    Navigator.of(ctx).pop(() => _editarCarga(u)),
              ),
              if (p != null) ...[
                const SizedBox(height: 16),
                Text(
                  [
                    if (p.evPorHa != null && p.receptividad != null)
                      'Hay ${_dec(p.evPorHa!, decimales: 2)} y da para '
                          '${_dec(p.receptividad!, decimales: 2)} vacas por '
                          'hectárea.',
                    if (p.categoriasSinTabla.isNotEmpty)
                      '${p.categoriasSinTabla.join(', ')}: se cuenta como una '
                          'vaca cada uno.',
                    'No todos los animales comen lo mismo. Se cuenta así: '
                        'vaca 1 · toro 1,3 · novillo 0,9 · vaquillona 0,8 · '
                        'novillito 0,7 · ternero/a 0,5. Es orientativo: hacé '
                        'la cuenta con tu ingeniero.',
                  ].join('\n\n'),
                  style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: EstiloProduccion.textoSuave),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (accion != null && mounted) await accion();
  }

  /// "Vacas: 50 · Terneros: 40".
  String _textoAnimales(Map<String, int> categorias) => categorias.entries
      .map((e) => '${nombreCategoria(e.key, cantidad: e.value)}: '
          '${conPuntosDeMiles('${e.value}')}')
      .join(' · ');

  Widget _filaCarga(CargaPotrero p) {
    final (color, fondo, texto) = _estiloEstado(p.estado);
    // 21/12/2026: primero en vacas, que es como lo piensa el productor;
    // la cuenta en EV por hectárea queda abajo, en letra chica.
    // (\u00A0 y \u2060 no dejan partir la línea en "EV/ha").
    const evHa = '\u00A0EV/\u2060ha';
    final enVacas = textoCargaEnVacas(p);
    final detalle = <String>[
      if (p.hectareas != null)
        '${conPuntosDeMiles(_dec(p.hectareas!))}\u00A0ha',
      if (p.evPorHa != null) 'hay ${_dec(p.evPorHa!, decimales: 2)}$evHa',
      if (p.receptividad != null)
        'aguanta ${_dec(p.receptividad!, decimales: 2)}$evHa',
    ].join(' · ');
    return InkWell(
      onTap: () => _editarCarga(p.unidad),
      borderRadius: BorderRadius.circular(10),
      // AF-126: al pasar el mouse se pinta de naranja suave (se nota que
      // se puede tocar).
      hoverColor: const Color(0x3DD96A2B),
      mouseCursor: SystemMouseCursors.click,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(p.unidad.nombre,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.edit_outlined,
                    size: 20, color: EstiloProduccion.terracota),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color),
                  ),
                  child: Text(texto,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: color)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(enVacas.cuenta,
                style: const TextStyle(
                    fontSize: 16, height: 1.4, color: EstiloProduccion.texto)),
            Text(enVacas.remate,
                style: TextStyle(
                    fontSize: 17,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: color)),
            if (detalle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(detalle,
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: EstiloProduccion.textoSuave)),
            ],
          ],
        ),
      ),
    );
  }

  /// Ventanita para corregir un lugar: nombre, hectáreas, cuántas vacas por
  /// hectárea da (EV/ha) y cuánto entra. 23/12/2026: sirve para todos los
  /// lugares y cada uno pregunta solo lo suyo; lo que no se pregunta queda
  /// como estaba.
  Future<void> _editarCarga(UnidadProductiva u) async {
    final esApiario = u.tipo == TipoUnidadProductiva.apiario;
    final pideHa = !esApiario;
    final pideVacas = u.tipo == TipoUnidadProductiva.potrero ||
        u.tipo == TipoUnidadProductiva.corral ||
        u.tipo == TipoUnidadProductiva.lote;
    // En potreros, lotes e invernaderos la capacidad no se pregunta, salvo que ya tengan
    // una cargada (para poder corregirla).
    final pideCapacidad = u.capacidad != null ||
        (u.tipo != TipoUnidadProductiva.potrero &&
            u.tipo != TipoUnidadProductiva.lote &&
            u.tipo != TipoUnidadProductiva.invernadero);
    final nombre = TextEditingController(text: u.nombre);
    final cap = TextEditingController(
        text: u.capacidad == null ? '' : '${u.capacidad}');
    final ha = TextEditingController(
        text: u.superficieHa == null ? '' : _dec(u.superficieHa!, decimales: 2));
    final rec = TextEditingController(
        text: u.receptividadEvHa == null
            ? ''
            : _dec(u.receptividadEvHa!, decimales: 2));
    double? leer(TextEditingController c) => leerNumeroCampo(c.text);

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(u.tipo == TipoUnidadProductiva.otro
            ? 'Corregir lugar'
            : 'Corregir ${nombreTipoUnidad(u.tipo).toLowerCase()}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EtiquetaCampo('Nombre'),
              TextField(
                controller: nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: decoracionCampo(),
              ),
              if (pideHa) ...[
              const EtiquetaCampo('Hectáreas'),
              TextField(
                controller: ha,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracionCampo(ayuda: 'Ej.: 50'),
              ),
              ],
              if (pideCapacidad) ...[
                EtiquetaCampo(esApiario
                    ? '¿Cuántas colmenas entran?'
                    : '¿Cuántos animales entran?'),
                TextField(
                  controller: cap,
                  keyboardType: TextInputType.number,
                  decoration: decoracionCampo(
                      ayuda: esApiario ? 'Ej.: 40' : 'Ej.: 500'),
                ),
              ],
              if (pideVacas) ...[
              const EtiquetaCampo('¿Cuántas vacas por hectárea da?'),
              TextField(
                controller: rec,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracionCampo(ayuda: 'Ej.: 0,8'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ej.: campo natural 0,3 a 0,8; pasturas 1 a 2,5. Depende del '
                'pasto, la zona y el año: lo ideal es que te lo diga tu '
                'ingeniero.',
                style: TextStyle(
                    fontSize: 14, height: 1.4, color: EstiloProduccion.textoSuave),
              ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar')),
        ],
      ),
    );
    final nuevaHa = leer(ha);
    final nuevaRec = leer(rec);
    final textoHa = ha.text.trim();
    final textoRec = rec.text.trim();
    final nuevoNombre = nombre.text.trim();
    final textoCap = cap.text.trim();
    final nuevaCap = leerEnteroCampo(textoCap);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ha.dispose();
      rec.dispose();
      nombre.dispose();
      cap.dispose();
    });
    if (guardar != true || !mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    if (nuevoNombre.isEmpty) {
      mensajero.showSnackBar(
          const SnackBar(content: Text('El nombre no puede quedar vacío.')));
      return;
    }
    if (textoCap.isNotEmpty && (nuevaCap == null || nuevaCap <= 0)) {
      mensajero.showSnackBar(SnackBar(
          content: Text('${esApiario ? 'Las colmenas' : 'Los animales'} que '
              'entran tienen que ser un número entero, más que 0.')));
      return;
    }
    if ((textoHa.isNotEmpty && (nuevaHa == null || nuevaHa <= 0)) ||
        (textoRec.isNotEmpty &&
            (nuevaRec == null || nuevaRec <= 0 || nuevaRec > 10))) {
      mensajero.showSnackBar(const SnackBar(
          content: Text('Revisá los números: hectáreas más que 0 y '
              'vacas por hectárea entre 0 y 10.')));
      return;
    }
    try {
      final resultado = await _servicio.actualizarDatosUnidad(u.unidadId,
          nombre: nuevoNombre,
          superficieHa: pideHa ? nuevaHa : u.superficieHa,
          capacidad: pideCapacidad ? nuevaCap : u.capacidad,
          receptividadEvHa: pideVacas ? nuevaRec : u.receptividadEvHa);
      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      await cargar();
    } catch (e) {
      mensajero.showSnackBar(SnackBar(content: Text(mensajeDeError('No se pudo guardar', e))));
    }
  }

  Widget _filaUnidad(UnidadProductiva unidad,
      {required bool ultima, Widget? accion}) {
    final ha = unidad.superficieHa != null
        ? '${conPuntosDeMiles(_dec(unidad.superficieHa!))} ha'
        : null;
    // QA T1-07 (18/11/2026): se muestra la capacidad si está cargada.
    final cap =
        unidad.capacidad != null ? 'capacidad ${unidad.capacidad}' : null;
    // AF-126: la receptividad, si está cargada.
    final rec = unidad.receptividadEvHa != null
        ? 'da ${_dec(unidad.receptividadEvHa!, decimales: 2)} vacas por ha'
        : null;
    final partes = [
      if (ha != null) ha,
      if (cap != null) cap,
      if (rec != null) rec,
    ];
    final detalle = partes.isNotEmpty
        ? partes.join(' · ')
        : unidad.tipo == TipoUnidadProductiva.potrero
            ? 'Sin información'
            : nombreTipoUnidad(unidad.tipo);

    // AF-126: tocar un lugar abre la ventanita para corregirlo.
    // 23/12/2026: todos los lugares (antes faltaban apiarios, galpones,
    // estanques y tambos).
    return InkWell(
      onTap: () => _editarCarga(unidad),
      hoverColor: const Color(0x3DD96A2B),
      mouseCursor: SystemMouseCursors.click,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: ultima
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFEEF0EA))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
      Row(
        children: [
          IconoCirculo(
            unidad.tipo == TipoUnidadProductiva.lote
                ? Icons.crop_square
                : Icons.fence,
            color: AgroTema.azul,
            tamano: 36,
          ),
          const SizedBox(width: 12),
          // 03/12/2026: nombre arriba y datos abajo. Antes iban en la misma
          // línea y un dato largo dejaba el nombre letra por letra.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(unidad.nombre,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  detalle,
                  style: TextStyle(
                    fontSize: 15,
                    color: EstiloProduccion.textoSuave,
                    fontStyle: detalle == 'Sin información'
                        ? FontStyle.italic
                        : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
          // AF-126: el lápiz muestra que se puede tocar para editar.
          const SizedBox(width: 8),
          const Icon(Icons.edit_outlined,
              size: 20, color: EstiloProduccion.terracota),
        ],
      ),
          if (accion != null) ...[
            const SizedBox(height: 12),
            accion,
          ],
        ],
      ),
    ),
    );
  }

  Widget _mensajeError() {
    return Center(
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
    );
  }
}
