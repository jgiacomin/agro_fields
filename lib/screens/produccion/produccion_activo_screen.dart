import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../models/activos/evento_productivo_model.dart';
import '../../services/calculo_agricola.dart';
import '../../services/calculo_carga.dart';
import '../../services/calculo_existencias.dart';
import '../../services/produccion_service.dart';
import 'cultivos_textos.dart';
import 'detalle_cultivo_screen.dart';
import 'detalle_rodeo_screen.dart';
import 'nuevo_cultivo_screen.dart';
import 'nuevo_potrero_screen.dart';
import 'nuevo_rodeo_screen.dart';
import '../../core/theme/agro_tema.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';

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
    default:
      return actividad.isEmpty
          ? 'Producción'
          : actividad[0].toUpperCase() + actividad.substring(1);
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
  /// Los lugares se ven siempre porque son de todo el campo.
  final String? actividad;

  const ProduccionActivoScreen({
    super.key,
    required this.activoAgroId,
    required this.nombreActivo,
    this.enfoque = EnfoqueProduccion.normal,
    this.actividad,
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
      final grupos = (resultados[1] as List<GrupoProductivo>)
          .where((g) => g.estado == EstadoGrupoProductivo.activo)
          // Ficha por actividades: solo la actividad elegida, si hay una.
          .where((g) =>
              widget.actividad == null ||
              actividadDeGrupo(g) == widget.actividad)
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
        error = 'No se pudo cargar la producción: $e';
        cargando = false;
      });
    }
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
    final palabraTotal = soloGanaderia
        ? (totalCabezas == 1 ? 'cabeza' : 'cabezas')
        : (totalCabezas == 1 ? 'animal' : 'animales');
    // Ficha por actividades: qué partes se muestran.
    final verAnimales = widget.actividad != 'agricultura';
    final verCultivos =
        widget.actividad == null || widget.actividad == 'agricultura';
    // 15/12/2026: en Agricultura se muestran y se suman solo los lotes
    // (y los invernaderos). Antes sumaba también los potreros de ganadería.
    final esAgricultura = widget.actividad == 'agricultura';
    final lugaresVisibles = esAgricultura
        ? unidades
            .where((u) =>
                u.tipo == TipoUnidadProductiva.lote ||
                u.tipo == TipoUnidadProductiva.invernadero)
            .toList()
        : unidades;
    final haVisibles =
        lugaresVisibles.fold<double>(0, (s, u) => s + (u.superficieHa ?? 0));

    return Scaffold(
      appBar: BarraCampo(
        title: Text(widget.actividad == null
            ? 'Producción'
            : nombreActividad(widget.actividad!)),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _mensajeError()
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        [
                          widget.nombreActivo,
                          if (rodeos.isNotEmpty)
                            totalNegativo
                                ? 'cuentas para revisar'
                                : '$totalCabezas $palabraTotal',
                          if (cultivos.isNotEmpty)
                            '${cultivos.length} '
                                '${cultivos.length == 1 ? 'cultivo' : 'cultivos'}',
                        ].join(' · '),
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
                          Icons.pets,
                          EstiloProduccion.terracota,
                        ),
                        if (verCultivos)
                        (
                          '${cultivos.length}',
                          cultivos.length == 1 ? 'cultivo' : 'cultivos',
                          Icons.grass,
                          EstiloProduccion.verde,
                        ),
                        (
                          numeroAgro(haVisibles),
                          esAgricultura ? 'ha en lotes' : 'ha cargadas',
                          Icons.crop_square,
                          AgroTema.azul,
                        ),
                      ]),
                      const SizedBox(height: 20),
                      if (verAnimales) ...[
                      TituloSeccion(soloGanaderia ? 'Rodeos' : 'Animales',
                          icono: Icons.pets),
                      if (rodeos.isEmpty)
                        const EstadoVacio(
                          icono: Icons.pets,
                          texto: 'Todavía no hay animales. Primero cargá tus '
                              'lugares. Después tocá "+ Cargar" → Animales '
                              'para crear un rodeo o un lote, y adentro '
                              '"Registrar evento" → Entrada para sumar los '
                              'animales.',
                        ),
                      ...rodeos.map(_tarjetaRodeo),
                      // AF-126: carga animal por potrero (solo ganadería).
                      if (rodeos.any((r) => r.grupo.esGanadero)) ...[
                        const SizedBox(height: 8),
                        _tarjetaCarga(),
                      ],
                      const SizedBox(height: 24),
                      ],
                      if (verCultivos) ...[
                      const TituloSeccion('Cultivos', icono: Icons.grass),
                      if (cultivos.isEmpty)
                        const EstadoVacio(
                          icono: Icons.grass,
                          texto: 'Todavía no hay cultivos. Cargá un lote y '
                              'después tocá "+ Cargar" → Cultivo.',
                        ),
                      ...cultivos.map(_tarjetaCultivo),
                      const SizedBox(height: 24),
                      ],
                      TituloSeccion(
                          esAgricultura ? 'Lotes' : 'Lotes, potreros y corrales',
                          icono: Icons.crop_square),
                      if (lugaresVisibles.isEmpty)
                        EstadoVacio(
                          icono: Icons.crop_square,
                          texto: esAgricultura
                              ? 'Todavía no hay lotes cargados. Tocá '
                                  '${widget.enfoque == EnfoqueProduccion.lugares ? '"+ Lote o potrero"' : '"+ Cargar" → Lugar'}'
                                  ' y elegí "Lote".'
                              : 'Empezá por acá: tocá '
                                  '${widget.enfoque == EnfoqueProduccion.lugares ? '"+ Lote o potrero"' : '"+ Cargar" → Lugar'}'
                                  ' y cargá tus potreros, lotes, corrales, '
                                  'galpones o estanques.',
                        )
                      else
                        TarjetaBlanca(
                          child: Column(
                            children: [
                              for (var i = 0; i < lugaresVisibles.length; i++)
                                _filaUnidad(lugaresVisibles[i],
                                    ultima: i == lugaresVisibles.length - 1),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: _botonesAbajo(),
        ),
      ),
    );
  }

  /// QA 20/11/2026: un solo botón abajo.
  /// - Desde el paso "lugares": "+ Lote o potrero" (como antes).
  /// - Desde el paso "animales": "+ Cargar" con animales o cultivo.
  /// - Normal: "+ Cargar" con lugar, animales o cultivo.
  /// Mientras carga la pantalla el botón espera, para no abrir las
  /// pantallas sin la lista de lugares.
  Widget _botonesAbajo() {
    if (widget.enfoque == EnfoqueProduccion.lugares) {
      return BotonGrande(
        texto: '+ Lote o potrero',
        onPressed: () => abrir(NuevoPotreroScreen(
          activoAgroId: widget.activoAgroId,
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
                  'Potrero, lote, corral, galpón o estanque',
                ),
              // Ficha por actividades: en Agricultura no se ofrecen animales.
              if (widget.actividad != 'agricultura')
              _opcionCargar(
                ctx,
                _QueCargar.animales,
                Icons.pets,
                EstiloProduccion.terracota,
                'Animales',
                'Rodeo o lote de animales',
              ),
              // Ficha por actividades: en una actividad con animales no se
              // ofrece cultivo.
              if (widget.actividad == null ||
                  widget.actividad == 'agricultura')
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

  /// GAP-PROD-02: ícono según la especie del lote.
  IconData _iconoActividad(String actividad) {
    switch (actividad) {
      case 'avicultura':
        return Icons.egg_outlined;
      case 'piscicultura':
        return Icons.set_meal;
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
          child: Row(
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
                      '${existencias.totalCabezas < 0 ? 'Revisar las cuentas' : '${existencias.totalCabezas} ${rodeo.grupo.esGanadero ? 'cabezas' : 'animales'}'}'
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
          child: Row(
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
              'Tocá un potrero para cargar sus hectáreas y cuántos EV por '
              'hectárea aguanta.',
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
              'EV orientativos: vaca 1 · toro 1,3 · novillo 0,9 · vaquillona '
              '0,8 · novillito 0,7 · ternero/a 0,5. Agro Fields no recomienda '
              'cuántos animales tener: hacé la cuenta con tu ingeniero.',
              style: TextStyle(
                  fontSize: 12, height: 1.4, color: EstiloProduccion.textoSuave),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaCarga(CargaPotrero p) {
    final (color, fondo, texto) = switch (p.estado) {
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
          EstiloProduccion.textoSuave,
          const Color(0xFFF1EFEA),
          'Sin información'
        ),
    };
    final detalle = <String>[
      '${p.cabezas} cab. = ${_dec(p.ev)} EV',
      if (p.hectareas != null) 'en ${_dec(p.hectareas!)} ha',
      if (p.evPorHa != null) '${_dec(p.evPorHa!, decimales: 2)} EV/ha',
      if (p.receptividad != null)
        'aguanta ${_dec(p.receptividad!, decimales: 2)} EV/ha'
      else if (p.hectareas != null)
        'falta cuánto aguanta'
      else
        'faltan las hectáreas',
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
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.unidad.nombre,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(detalle,
                      style: const TextStyle(
                          fontSize: 13, color: EstiloProduccion.textoSuave)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.edit_outlined,
                size: 20, color: EstiloProduccion.terracota),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: fondo,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color),
              ),
              child: Text(texto,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: color)),
            ),
          ],
        ),
      ),
    );
  }

  /// Ventanita para cargar hectáreas y receptividad (EV/ha) del potrero.
  Future<void> _editarCarga(UnidadProductiva u) async {
    final ha = TextEditingController(
        text: u.superficieHa == null ? '' : _dec(u.superficieHa!, decimales: 2));
    final rec = TextEditingController(
        text: u.receptividadEvHa == null
            ? ''
            : _dec(u.receptividadEvHa!, decimales: 2));
    double? leer(TextEditingController c) {
      final t = c.text.trim().replaceAll(',', '.');
      return t.isEmpty ? null : double.tryParse(t);
    }

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(u.nombre),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EtiquetaCampo('Hectáreas'),
              TextField(
                controller: ha,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracionCampo(ayuda: 'Ej.: 50'),
              ),
              const EtiquetaCampo('¿Cuántos EV por hectárea aguanta?'),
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
                    fontSize: 13, height: 1.4, color: EstiloProduccion.textoSuave),
              ),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ha.dispose();
      rec.dispose();
    });
    if (guardar != true || !mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    if ((textoHa.isNotEmpty && (nuevaHa == null || nuevaHa <= 0)) ||
        (textoRec.isNotEmpty &&
            (nuevaRec == null || nuevaRec <= 0 || nuevaRec > 10))) {
      mensajero.showSnackBar(const SnackBar(
          content: Text('Revisá los números: hectáreas más que 0 y '
              'receptividad entre 0 y 10 EV/ha.')));
      return;
    }
    try {
      final resultado = await _servicio.actualizarDatosUnidad(u.unidadId,
          superficieHa: nuevaHa, receptividadEvHa: nuevaRec);
      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      await cargar();
    } catch (e) {
      mensajero.showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
    }
  }

  Widget _filaUnidad(UnidadProductiva unidad, {required bool ultima}) {
    final ha = unidad.superficieHa != null
        ? '${unidad.superficieHa!.toStringAsFixed(unidad.superficieHa! % 1 == 0 ? 0 : 1)} ha'
        : null;
    // QA T1-07 (18/11/2026): se muestra la capacidad si está cargada.
    final cap =
        unidad.capacidad != null ? 'capacidad ${unidad.capacidad}' : null;
    // AF-126: la receptividad, si está cargada.
    final rec = unidad.receptividadEvHa != null
        ? 'aguanta ${_dec(unidad.receptividadEvHa!, decimales: 2)} EV/ha'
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

    // AF-126: tocar un potrero o corral abre la ventanita de hectáreas y
    // receptividad (también sin animales).
    final conCarga = unidad.tipo == TipoUnidadProductiva.potrero ||
        unidad.tipo == TipoUnidadProductiva.corral ||
        unidad.tipo == TipoUnidadProductiva.lote;
    return InkWell(
      onTap: conCarga ? () => _editarCarga(unidad) : null,
      hoverColor: const Color(0x3DD96A2B),
      mouseCursor:
          conCarga ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: ultima
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFEEF0EA))),
      ),
      child: Row(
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
          if (conCarga) ...[
            const SizedBox(width: 8),
            const Icon(Icons.edit_outlined,
                size: 20, color: EstiloProduccion.terracota),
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
