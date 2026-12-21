import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/colmena_model.dart';
import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/colmena_service.dart';
import '../../services/etiquetas_colmena.dart';
import '../../services/produccion_service.dart';
import 'escanear_colmena_screen.dart';
import 'ficha_colmena_screen.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';

/// Concepto 25.64 y AF-190 (18/12/2026): "Colmenas una por una".
/// Cada colmena del lote con su número de Agro Fields (por ejemplo
/// "MONTE-07"), para escribirlo o marcarlo en la cámara de cría.
/// Más adelante: etiqueta con QR (2b) y revisión de cada colmena (2c).
/// La categoría con más colmenas del lote ("colmenas" o "núcleos"), para
/// anotar la salida al archivar. Si no hay, "colmenas".
String categoriaPrincipal(Map<String, int> porCategoria) {
  if (porCategoria.isEmpty) return 'colmenas';
  return porCategoria.entries
      .reduce((a, b) => b.value > a.value ? b : a)
      .key;
}

class ColmenasScreen extends StatefulWidget {
  final GrupoProductivo grupo;
  final List<UnidadProductiva> unidades;

  /// El apiario donde están (para el prefijo y la ubicación). null = no se
  /// sabe.
  final String? unidadId;

  /// Cuántas colmenas tiene el lote según lo cargado (para sugerir).
  final int totalColmenas;

  /// 18/12/2026: la categoría con la que se cuentan ("colmenas" o
  /// "núcleos"), para anotar la salida al archivar.
  final String categoria;

  const ColmenasScreen({
    super.key,
    required this.grupo,
    required this.unidades,
    required this.unidadId,
    required this.totalColmenas,
    this.categoria = 'colmenas',
  });

  @override
  State<ColmenasScreen> createState() => _ColmenasScreenState();
}

class _ColmenasScreenState extends State<ColmenasScreen> {
  final ColmenaService _servicio = ColmenaService();
  final ProduccionService _produccion = ProduccionService();

  /// true si se anotó algo que cambia el total del lote (para que la
  /// pantalla anterior se recargue al volver).
  bool huboCambios = false;

  bool cargando = true;
  String? error;
  List<Colmena> colmenas = [];

  List<Colmena> get activas => colmenas.where((c) => !c.estaArchivada).toList();
  int get archivadas => colmenas.length - activas.length;

  String get _nombreApiario => widget.unidades
      .where((u) => u.unidadId == widget.unidadId)
      .map((u) => u.nombre)
      .firstWhere((_) => true, orElse: () => '');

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
      final lista = await _servicio.colmenasDeGrupo(
          widget.grupo.activoAgroId, widget.grupo.grupoId);
      if (!mounted) return;
      setState(() {
        colmenas = lista;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cargando = false;
        error = 'No se pudieron leer las colmenas (¿hay señal?).';
      });
    }
  }

  /// Ventana para numerar: prefijo, cuántas y desde qué número.
  Future<void> numerar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // El siguiente número libre (aunque haya archivadas, no se repite).
    final siguiente = colmenas.isEmpty
        ? 1
        : colmenas.map((c) => c.numero).reduce((a, b) => a > b ? a : b) + 1;
    final faltan = widget.totalColmenas - activas.length;
    final prefijoInicial = colmenas.isNotEmpty
        ? colmenas.first.codigo.split('-').first
        : prefijoDeApiario(_nombreApiario);

    final prefijo = TextEditingController(text: prefijoInicial);
    final cantidad =
        TextEditingController(text: faltan > 0 ? '$faltan' : '');
    final desde = TextEditingController(text: '$siguiente');

    final confirmado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EstiloProduccion.fondo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refrescar) {
          final n = int.tryParse(cantidad.text.trim()) ?? 0;
          final d = int.tryParse(desde.text.trim()) ?? 0;
          final p = limpiarPrefijo(prefijo.text);
          final vista = n > 0 && d > 0
              ? (n == 1
                  ? 'Va a quedar: ${codigoColmena(p, d)}'
                  : 'Van a quedar: ${codigoColmena(p, d)} a '
                      '${codigoColmena(p, d + n - 1)}')
              : 'Poné cuántas y desde qué número.';
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, 16 + MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Numerar colmenas',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const EtiquetaCampo('Nombre corto del apiario (sin número)'),
                  TextField(
                    controller: prefijo,
                    textCapitalization: TextCapitalization.characters,
                    decoration: decoracionCampo(
                        ayuda: 'Ej.: MONTE. El número lo pone la app'),
                    onChanged: (_) => refrescar(() {}),
                  ),
                  const EtiquetaCampo('¿Cuántas colmenas?'),
                  TextField(
                    controller: cantidad,
                    keyboardType: TextInputType.number,
                    decoration: decoracionCampo(ayuda: 'Ej.: 20'),
                    onChanged: (_) => refrescar(() {}),
                  ),
                  const EtiquetaCampo('Empieza en el número'),
                  TextField(
                    controller: desde,
                    keyboardType: TextInputType.number,
                    decoration: decoracionCampo(ayuda: 'Ej.: 1'),
                    onChanged: (_) => refrescar(() {}),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    vista,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  BotonGrande(
                    texto: 'Numerar',
                    onPressed: n > 0 && d > 0
                        ? () => Navigator.of(ctx).pop(true)
                        : null,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    final n = int.tryParse(cantidad.text.trim()) ?? 0;
    final d = int.tryParse(desde.text.trim()) ?? 0;
    final p = limpiarPrefijo(prefijo.text);
    if (confirmado != true || !mounted) return;

    // Que no se repita un código que ya existe.
    final usados = colmenas.map((c) => c.codigo).toSet();
    final repetidos = [
      for (var i = 0; i < n; i++)
        if (usados.contains(codigoColmena(p, d + i))) codigoColmena(p, d + i)
    ];
    if (repetidos.isNotEmpty) {
      _avisar('Ya existe ${repetidos.first}. Empezá desde otro número.');
      return;
    }

    final mensajero = ScaffoldMessenger.of(context);
    try {
      final r = await _servicio.numerar(
        activoAgroId: widget.grupo.activoAgroId,
        grupoId: widget.grupo.grupoId,
        unidadId: widget.unidadId,
        prefijo: p,
        desde: d,
        cantidad: n,
        creadoPor: uid,
      );
      avisarGuardado(mensajero, r);
      await cargar();
    } catch (e) {
      _avisar(mensajeDeError('No se pudo guardar', e));
    }
  }

  /// AF-190 (2c, 18/12/2026): al tocar una colmena se abre su ficha, con
  /// el anotador y su historia. Si ahí toca "Archivar", se archiva acá.
  Future<void> abrirColmena(Colmena c) async {
    final apiario = widget.unidades
        .where((u) => u.unidadId == (c.unidadId ?? widget.unidadId))
        .map((u) => u.nombre)
        .firstWhere((_) => true, orElse: () => 'Sin apiario');
    final quiereArchivar = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FichaColmenaScreen(colmena: c, nombreApiario: apiario),
      ),
    );
    if (quiereArchivar == true) await archivar(c);
  }

  /// 18/12/2026: al archivar se pregunta por qué y se anota sola la
  /// salida ("Se perdieron · 1 colmena"), así el total del lote baja y
  /// queda en la historia. No se borra nada.
  Future<void> archivar(Colmena c) async {
    final motivo = await showDialog<MotivoBaja>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Por qué archivás ${c.codigo}?'),
        content: const Text(
          'No se borra: queda en la historia y su número no se vuelve a '
          'usar. Se anota la salida de 1 colmena.',
        ),
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          for (final (m, texto) in const [
            (MotivoBaja.muerte, 'Se perdió (muerta o vacía)'),
            (MotivoBaja.venta, 'La vendí'),
            (MotivoBaja.otro, 'Otro motivo'),
          ])
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(m),
              child: Text(texto),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    if (motivo == null || !mounted) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final ahora = DateTime.now();
      final salida = EventoProductivo(
        eventoId: _produccion.nuevoIdEvento(),
        activoAgroId: widget.grupo.activoAgroId,
        grupoId: widget.grupo.grupoId,
        tipo: TipoEventoProductivo.baja,
        fechaHecho: ahora,
        fechaCarga: ahora,
        cargadoPor: uid,
        unidadId: c.unidadId ?? widget.unidadId,
        cantidad: 1,
        categoria: widget.categoria,
        motivo: motivo,
        observaciones: 'Colmena ${c.codigo} archivada',
      );
      final errores = salida.validar();
      if (errores.isNotEmpty) {
        _avisar(errores.join(' '));
        return;
      }
      await _servicio.archivar(c.colmenaId);
      avisarGuardado(mensajero, await _produccion.registrarEvento(salida));
      huboCambios = true;
      await cargar();
    } catch (e) {
      _avisar(mensajeDeError('No se pudo archivar', e));
    }
  }

  /// AF-190 (18/12/2026): escanear el QR de la etiqueta y abrir la ficha
  /// de esa colmena, para anotar en el apiario sin buscarla en la lista.
  Future<void> escanear() async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const EscanearColmenaScreen()),
    );
    if (id == null || !mounted) return;
    final encontrada = colmenas.where((c) => c.colmenaId == id).toList();
    if (encontrada.isEmpty) {
      _avisar('Esa colmena no es de este lote. Entrá al lote donde está y '
          'escaneala de nuevo.');
      return;
    }
    final c = encontrada.first;
    if (c.estaArchivada) {
      _avisar('${c.codigo} está archivada.');
      return;
    }
    await abrirColmena(c);
  }

  /// AF-190 (2b): arma la hoja de etiquetas con QR de las colmenas
  /// activas y abre la ventana de imprimir (o guardar como PDF).
  Future<void> imprimirEtiquetas() async {
    if (activas.isEmpty) return;
    final seguir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Etiquetas con QR'),
        content: Text(
          'Se arman ${activas.length} etiquetas (24 por hoja).\n\n'
          'Para que aguanten el sol y la lluvia:\n'
          '• Imprimilas en impresora láser, sobre etiqueta de vinilo o '
          'poliéster (el papel común se deshace).\n'
          '• O llevá el PDF a una casa de etiquetas que imprima por calor '
          '(transferencia térmica), que es lo que más dura.\n'
          '• Igual marcá el número a fuego o con pintura en la cámara de '
          'cría, por si se borra la etiqueta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Armar etiquetas'),
          ),
        ],
      ),
    );
    if (seguir != true || !mounted) return;
    try {
      final bytes = await hojaEtiquetasColmenas(
        colmenas: activas,
        nombreApiario: _nombreApiario.isEmpty ? 'Apiario' : _nombreApiario,
      );
      await Printing.layoutPdf(
        name: 'Etiquetas ${widget.grupo.nombre}',
        onLayout: (_) async => bytes,
      );
    } catch (e) {
      _avisar(mensajeDeError('No se pudieron armar las etiquetas', e));
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(huboCambios);
      },
      child: Scaffold(
      appBar: BarraCampo(title: const Text('Colmenas una por una')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(error!, textAlign: TextAlign.center),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Text(
                        widget.grupo.nombre,
                        style: const TextStyle(
                            fontSize: 16, color: EstiloProduccion.textoSuave),
                      ),
                      const SizedBox(height: 12),
                      const EstadoVacio(
                        icono: Icons.info_outline,
                        texto: 'Cada colmena tiene su número de Agro Fields '
                            '(no es un número oficial del SENASA ni del '
                            'RENAPA). Escribilo o marcalo a fuego en la '
                            'cámara de cría, el cajón de abajo donde está la '
                            'reina: las alzas van y vienen.',
                      ),
                      const SizedBox(height: 16),
                      TituloSeccion(
                        activas.isEmpty
                            ? 'Todavía sin numerar'
                            : '${activas.length} '
                                '${activas.length == 1 ? 'colmena numerada' : 'colmenas numeradas'}',
                        icono: Icons.hive,
                      ),
                      if (activas.isEmpty)
                        EstadoVacio(
                          icono: Icons.hive,
                          texto: widget.totalColmenas > 0
                              ? 'Tenés ${widget.totalColmenas} colmenas '
                                  'cargadas. Tocá "Numerar colmenas" y la app '
                                  'les pone un número a cada una.'
                              : 'Tocá "Numerar colmenas" para ponerle un '
                                  'número a cada una.',
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final c in activas)
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => abrirColmena(c),
                                onLongPress: () => archivar(c),
                                child: Container(
                                  width: 120,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: EstiloProduccion.borde),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(Icons.hive,
                                          color: EstiloProduccion.terracota),
                                      const SizedBox(height: 4),
                                      Text(
                                        c.codigo,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      if (activas.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        // AF-190: escanear la etiqueta y abrir la colmena.
                        BotonGrande(
                          texto: 'Escanear QR de una colmena',
                          icono: Icons.qr_code_scanner,
                          onPressed: escanear,
                        ),
                        const SizedBox(height: 10),
                        // AF-190 (2b): etiquetas con QR para imprimir.
                        BotonGrande(
                          texto: 'Imprimir etiquetas con QR',
                          icono: Icons.qr_code_2,
                          contorno: true,
                          onPressed: imprimirEtiquetas,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tocá una colmena para ver su ficha.',
                          style: TextStyle(
                              fontSize: 14, color: EstiloProduccion.textoSuave),
                        ),
                      ],
                      if (archivadas > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          '$archivadas archivada${archivadas == 1 ? '' : 's'} '
                          '(quedan en la historia).',
                          style: const TextStyle(
                              fontSize: 14, color: EstiloProduccion.textoSuave),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Gratis hasta 30 colmenas. Durante la prueba no se '
                        'cobra nada.',
                        style: TextStyle(
                            fontSize: 14, color: EstiloProduccion.textoSuave),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: activas.isEmpty
                ? 'Numerar colmenas'
                : '+ Numerar más colmenas',
            icono: Icons.hive,
            onPressed: cargando || error != null ? null : numerar,
          ),
        ),
      ),
      ),
    );
  }
}
