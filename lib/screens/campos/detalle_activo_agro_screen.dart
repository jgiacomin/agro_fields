import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/auth/admin.dart';
import '../../core/theme/agro_tema.dart';
import '../../models/activos/activo_agro_model_v2.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/avisos_service.dart';
import '../../services/posesion_service.dart';
import '../../services/produccion_service.dart';
import '../documentos/documentos_activo_screen.dart';
import '../emergencias/emergencias_activo_screen.dart';
import '../encargados/encargados_activo_screen.dart';
import '../profesionales/profesionales_activo_screen.dart';
import '../traslados/traslados_activo_screen.dart';
import '../operaciones/operaciones_activo_screen.dart';
import '../produccion/produccion_activo_screen.dart';
import '../economia/economia_activo_screen.dart';
import '../stock/stock_activo_screen.dart';
import '../territorio/historia_territorio_screen.dart';
import 'primeros_pasos.dart';
import 'campos_screen.dart' show distribucionTexto;
import 'publicar_campo_screen.dart';
import 'suelo_activo_screen.dart';
import 'ubicacion_activo_screen.dart';
import '../../widgets/barra_campo.dart';
import '../produccion/actividades_campo.dart';
import '../produccion/produccion_estilo.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-135 (24/11/2026): actividades marcadas al crear el campo.
/// Solo cuentan las del formulario nuevo (datos['declarada'] == true): los
/// campos viejos tienen "agricultura" guardado por error y no se muestran.
List<String> actividadesDeclaradas(ActivoAgroV2 a) => [
      for (final p in a.producciones)
        if (p.datos['declarada'] == true && p.actividad.isNotEmpty)
          p.actividad,
    ];

/// GAP-MERC-01 Parte D (24/11/2026): un dibujito por actividad, para los
/// chips de la ficha y del Mercado.
String emojiActividad(String actividad) => switch (actividad) {
      'ganaderia' => '🐄',
      'agricultura' => '🌾',
      'avicultura' => '🐔',
      'piscicultura' => '🐟',
      'apicultura' => '🐝',
      _ => '🌱',
    };

class DetalleActivoAgroScreen extends StatefulWidget {
  final ActivoAgroV2 activo;

  const DetalleActivoAgroScreen({super.key, required this.activo});

  @override
  State<DetalleActivoAgroScreen> createState() =>
      _DetalleActivoAgroScreenState();
}

class _DetalleActivoAgroScreenState extends State<DetalleActivoAgroScreen> {
  final ActivoAgroServiceV2 _activoService = ActivoAgroServiceV2();
  final ProduccionService _produccion = ProduccionService();

  /// QA Grupo B: cuántos lugares y cuántos rodeos/lotes/cultivos tiene el
  /// campo (para "Primeros pasos"). null = todavía no se sabe.
  int? _lugares;
  int? _animalesOCultivos;

  /// Ficha por actividades (24/11/2026): cuántos rodeos, cultivos o lotes
  /// hay de cada actividad. null = no se pudo saber (se muestra Producción
  /// como antes).
  Map<String, int>? _porActividad;

  late ActivoAgroV2 activo;

  bool evaluando = false;
  Future<void> evaluarActivo() async {
    if (evaluando) {
      return;
    }

    setState(() {
      evaluando = true;
    });

    try {
      await _activoService.evaluarActivo(activo.activoId);

      final actualizado = await _activoService.obtenerActivoPorId(
        activo.activoId,
      );

      if (actualizado == null) {
        throw Exception('No se pudo recuperar el activo actualizado');
      }

      if (!mounted) {
        return;
      }

      setState(() {
        activo = actualizado;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evaluación de confianza realizada correctamente'),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(mensajeDeError('No se pudo hacer la evaluación', e))));
    } finally {
      if (mounted) {
        setState(() {
          evaluando = false;
        });
      }
    }
  }

  /// AF-090: abre el mapa; si se guardó, relee el campo.
  Future<void> _abrirMapa() async {
    final guardo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UbicacionActivoScreen(activo: activo),
      ),
    );
    if (guardo != true) return;
    final actualizado =
        await _activoService.obtenerActivoPorId(activo.activoId);
    if (!mounted || actualizado == null) return;
    setState(() => activo = actualizado);
  }

  /// GAP-SUELO-01: abre la carga del suelo; si se guardó, relee el campo.
  Future<void> _abrirSuelo() async {
    final guardo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SueloActivoScreen(activo: activo),
      ),
    );
    if (guardo != true) return;
    final actualizado =
        await _activoService.obtenerActivoPorId(activo.activoId);
    if (!mounted || actualizado == null) return;
    setState(() => activo = actualizado);
  }

  @override
  void initState() {
    super.initState();

    activo = widget.activo;
    _cargarProduccion();
    _cargarParaAtender();
  }

  // =====================================================
  // FICHA-V2 (01/12/2026): diseño aprobado. Arriba el resumen, "Para
  // atender" solo si hay algo urgente, 4 botones grandes que se abren ahí
  // mismo (Producción, El campo, Papeles y plata, Personas), la banda del
  // Mercado y el expediente plegado. No se quitó ningún botón: se juntaron.
  // =====================================================

  /// Lo urgente de este campo (documentos y cheques).
  List<Aviso> _paraAtender = [];

  /// El botón grande que está abierto (null = ninguno).
  String? _grupoAbierto;

  /// "Más datos del expediente" abierto o cerrado.
  bool _verExpediente = false;

  Future<void> _cargarParaAtender() async {
    try {
      final lista = await AvisosService().avisosDelCampo(activo);
      if (mounted) setState(() => _paraAtender = lista);
    } catch (_) {}
  }

  bool get _esDueno =>
      FirebaseAuth.instance.currentUser?.uid == activo.propietarioId;

  /// GAP-BROKER-01 (26/11/2026): lo mira quien cargó el campo sin ser el
  /// dueño (broker o inmobiliaria). Ve solo lo que sirve para el aviso;
  /// la gestión del dueño queda escondida (y las reglas tampoco la dejan).
  bool get _modoBroker =>
      !_esDueno &&
      FirebaseAuth.instance.currentUser?.uid == activo.publicadorId;

  /// GAP-BROKER-01: los botones que ve el broker.
  List<(IconData, String, String, Color, VoidCallback?)> _serviciosBroker() {
    const paraElAviso = [
      'Marcar en el mapa', 'Mapa', 'Suelo', 'Documentos', 'Mercado'
    ];
    return _servicios().where((s) => paraElAviso.contains(s.$2)).toList();
  }

  Widget _avisoBroker() {
    final dueno = activo.sinDueno
        ? (activo.duenoDeclarado == null
            ? 'Dueño: pendiente (todavía no se sumó)'
            : 'Dueño declarado: ${activo.duenoDeclarado} (todavía no se sumó)')
        : 'El dueño ya tomó posesión del campo.';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AgroTema.azul.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.handshake_outlined, color: AgroTema.azul),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cargaste este campo para un cliente.\n$dueno',
                  style:
                      const TextStyle(fontSize: 14, color: AgroTema.pizarra),
                ),
                // AF-038 F (27/11/2026): código para que el dueño tome
                // posesión del campo.
                if (activo.sinDueno)
                  TextButton.icon(
                    onPressed: _pasarAlDueno,
                    icon: const Icon(Icons.key_outlined, size: 18),
                    label: const Text('Pasarle el campo al dueño'),
                    style: TextButton.styleFrom(
                        foregroundColor: AgroTema.azul,
                        padding: EdgeInsets.zero),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// MERC-3A (30/11/2026): "El dueño manda". Tarjeta para el dueño de un
  /// campo que cargó un broker: le dice qué puede hacer el broker y le da
  /// el botón para quitárselo.
  Widget _avisoDuenoConBroker() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AgroTema.azul.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.handshake_outlined, color: AgroTema.azul),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Este campo lo cargó un broker o inmobiliaria.\n'
                  'Todavía puede editar el campo y el aviso del Mercado. '
                  'Tu gestión (producción, stock, gastos, operaciones) '
                  'no la ve.',
                  style: TextStyle(fontSize: 14, color: AgroTema.pizarra),
                ),
                TextButton.icon(
                  onPressed: _quitarBroker,
                  icon: const Icon(Icons.person_remove_outlined, size: 18),
                  label: const Text('Quitar al broker'),
                  style: TextButton.styleFrom(
                      foregroundColor: AgroTema.rojo,
                      padding: EdgeInsets.zero),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _quitarBroker() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final seguro = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Quitar al broker?'),
        content: const Text(
          'El broker deja de ver y de editar este campo.\n\n'
          '• Las consultas del Mercado te llegan a vos.\n'
          '• El aviso sigue publicado, a tu nombre.\n'
          '• Las conversaciones que ya tuvo quedan en su chat.\n'
          '• Le llega un aviso a su campanita.\n\n'
          'Desde la app no se puede volver atrás.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AgroTema.rojo),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;
    try {
      await PosesionService().quitarBroker(activo, uid);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeDeError('No se pudo quitar al broker', e))));
      return;
    }
    await _recargar();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Listo: el broker ya no tiene acceso a este campo.')));
  }

  Future<void> _pasarAlDueno() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    String codigo;
    try {
      codigo = await PosesionService().generar(activo, uid);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeDeError('No se pudo generar el código', e))));
      return;
    }
    if (!mounted) return;
    final visible = PosesionService.mostrar(codigo);
    final mensaje = 'Hola. Cargué tu campo "${activo.nombre}" en Agro Fields. '
        'Para que quede a tu nombre, entrá a la app, andá a Menú → '
        '"Tengo un código de mi campo" y pegá este código: $visible '
        '(vence en 7 días).';
    await _mostrarCodigo(
      titulo: 'Código para el dueño',
      visible: visible,
      mensaje: mensaje,
      pie: 'Sirve una sola vez y vence en 7 días. Cuando el dueño lo use, '
          'te llega un aviso a la campanita.',
    );
  }

  /// MERC-3B (30/11/2026): el dueño que vende el campo genera un código
  /// para el comprador. Antes se le explica qué va a pasar.
  Future<void> _pasarAOtroDueno() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final seguro = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pasar el campo a otro dueño'),
        content: const Text(
          'Usalo cuando vendiste el campo.\n\n'
          'Te damos un código para el comprador. Cuando lo use:\n'
          '• El campo pasa a su nombre, con toda su historia.\n'
          '• Vos dejás de ver los datos privados del campo.\n'
          '• Tus encargados y profesionales pierden el acceso.\n'
          '• Si hay un broker trabajando el campo, sigue.\n\n'
          'El código sirve una sola vez y vence en 7 días. Mientras nadie '
          'lo use, el campo sigue siendo tuyo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Generar código'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;
    String codigo;
    try {
      codigo = await PosesionService().generarCambioDueno(activo, uid);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeDeError('No se pudo generar el código', e))));
      return;
    }
    if (!mounted) return;
    final visible = PosesionService.mostrar(codigo);
    final mensaje = 'Hola. Te paso el campo "${activo.nombre}" en Agro '
        'Fields, con toda su historia. Entrá a la app, andá a Menú → '
        '"Tengo un código de mi campo" y pegá este código: $visible '
        '(vence en 7 días).';
    await _mostrarCodigo(
      titulo: 'Código para el nuevo dueño',
      visible: visible,
      mensaje: mensaje,
      pie: 'Sirve una sola vez y vence en 7 días. Cuando el comprador lo '
          'use, el campo pasa a su nombre y te llega un aviso.',
    );
  }

  /// El cartel con el código (broker → dueño y dueño → nuevo dueño).
  Future<void> _mostrarCodigo({
    required String titulo,
    required String visible,
    required String mensaje,
    required String pie,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MERC-3A (30/11/2026): tocar el código copia solo el código.
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: visible));
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Código copiado')));
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(visible,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: AgroTema.pizarra)),
                  const SizedBox(width: 8),
                  const Icon(Icons.copy, size: 20, color: AgroTema.azul),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text('Tocá el código para copiar solo el código.',
                style: TextStyle(fontSize: 12, color: AgroTema.azul)),
            const SizedBox(height: 8),
            Text(pie),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: mensaje));
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Mensaje copiado')));
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar mensaje'),
          ),
          FilledButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(
                  'https://wa.me/?text=${Uri.encodeComponent(mensaje)}'),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.send),
            label: const Text('WhatsApp'),
          ),
        ],
      ),
    );
  }

  /// QA Grupo B: lugares y grupos para "Primeros pasos" (lo ve el dueño).
  /// Ficha por actividades (24/11/2026): también cuenta los grupos por
  /// actividad para la tarjeta "Actividades".
  Future<void> _cargarProduccion() async {
    try {
      final unidades = await _produccion.unidadesDeActivo(activo.activoId);
      final grupos = await _produccion.gruposDeActivo(activo.activoId);
      final porActividad = <String, int>{};
      for (final g in grupos
          .where((g) => g.estado == EstadoGrupoProductivo.activo)) {
        final a = actividadDeGrupo(g);
        porActividad[a] = (porActividad[a] ?? 0) + 1;
      }
      // 18/12/2026: en Apicultura se cuentan los apiarios (aunque todavía
      // no tengan colmenas), porque el botón dice "apiarios".
      final apiarios = unidades
          .where((u) =>
              !u.estaArchivada && u.tipo == TipoUnidadProductiva.apiario)
          .length;
      if (apiarios > 0) porActividad['apicultura'] = apiarios;
      if (!mounted) return;
      setState(() {
        _lugares = unidades.length;
        _animalesOCultivos = grupos.length;
        _porActividad = porActividad;
      });
    } catch (_) {
      // Sin señal o sin permiso: "Primeros pasos" no se muestra y en
      // Actividades queda el botón Producción como antes.
    }
  }

  /// Al volver de otra pantalla: relee el campo y lo de Producción, así
  /// las tildes de "Primeros pasos" se actualizan solas.
  Future<void> _recargar() async {
    try {
      final actualizado =
          await _activoService.obtenerActivoPorId(activo.activoId);
      if (mounted && actualizado != null) {
        setState(() => activo = actualizado);
      }
    } catch (_) {}
    await _cargarProduccion();
    await _cargarParaAtender();
  }

  EstadoPrimerosPasos? get _primerosPasos {
    final lugares = _lugares;
    final animales = _animalesOCultivos;
    if (!_esDueno || lugares == null || animales == null) return null;
    final estado = EstadoPrimerosPasos.desdeActivo(activo,
        lugares: lugares, animalesOCultivos: animales);
    return estado.completos ? null : estado;
  }

  void _abrirPaso(PasoInicial paso) {
    final id = activo.activoId;
    final nombre = activo.nombre;
    switch (paso) {
      case PasoInicial.mapa:
        _abrirMapa();
        break;
      case PasoInicial.documento:
        _abrir(DocumentosActivoScreen(activoAgroId: id, nombreActivo: nombre));
        break;
      case PasoInicial.suelo:
        _abrirSuelo();
        break;
      // 18/12/2026: con una sola actividad, directo a ella (al apicultor,
      // Apicultura con "+ Cargar apiario").
      case PasoInicial.lugares:
      case PasoInicial.animalesOCultivos:
        final presentes = _actividadesPresentes;
        if (presentes.length == 1) {
          _abrir(ProduccionActivoScreen(
              activoAgroId: id,
              nombreActivo: nombre,
              actividad: presentes.first,
              actividadesCampo: presentes));
        } else {
          _abrir(ProduccionActivoScreen(
              activoAgroId: id,
              nombreActivo: nombre,
              enfoque: paso == PasoInicial.lugares
                  ? EnfoqueProduccion.lugares
                  : EnfoqueProduccion.animales,
              actividadesCampo: presentes.isEmpty ? null : presentes));
        }
        break;
    }
  }

  // =====================================================
  // DISEÑO DE LA FICHA (12/11/2026): mismo estilo que el Inicio.
  // Arriba el resumen, después los módulos en columnas y abajo el
  // detalle en secciones que se abren. No se quitó ningún dato.
  // =====================================================

  /// "sin_evaluar" -> "Sin evaluar" (nombres internos a texto claro).
  String _claro(String? valor, {String vacio = 'Sin información'}) {
    final v = (valor ?? '').trim();
    if (v.isEmpty) return vacio;
    final t = v.replaceAll('_', ' ');
    return t[0].toUpperCase() + t.substring(1);
  }

  /// Decimales con coma, como se escribe en la región (6,5).
  String _numero(num v) => v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toString().replaceAll('.', ',');

  /// GAP-MERC-01: el dueño o quien cargó el campo (broker) puede publicar.
  /// INICIO-BOTONES (27/11/2026): el admin también puede editar (las reglas
  /// de Firebase ya lo dejaban; cada cambio queda en la auditoría con su uid).
  bool get _puedePublicar {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null &&
        (uid == activo.propietarioId ||
            uid == activo.publicadorId ||
            esAdminPorUid(uid));
  }

  String get _textoMercado {
    // QA 26/11/2026: el estado de la publicación (el que cambia el admin).
    switch (activo.estadoPublicacion) {
      case 'publicado':
        return 'Publicado · tocá para editar';
      case 'pendienteRevision':
        return 'En revisión · tocá para editar';
      default:
        return 'Publicar con precio y fotos';
    }
  }

  /// GAP-MERC-01 (26/11/2026): abre "Editar campo" (precio, fotos y el
  /// interruptor "Mostrar en el Mercado"). PUB-DIRECTO (27/11/2026): ahí
  /// mismo se avisa si el cambio va a revisión.
  Future<void> _abrirMercado() async {
    await _abrir(PublicarCampoScreen(activo: activo));
  }

  Future<void> _abrir(Widget pantalla) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => pantalla));
    // QA Grupo B: al volver se actualizan las tildes de "Primeros pasos".
    await _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(
        title: Text(activo.nombre),
        // GAP-EDITAR-01 (26/11/2026): el mismo ✏️ que en el Inicio.
        actions: [
          if (_puedePublicar)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: 'Editar campo',
              onPressed: () => _abrir(PublicarCampoScreen(activo: activo)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _resumen(),
          // GAP-BROKER-01: ficha en modo broker (solo lo del aviso).
          if (_modoBroker) ...[
            const SizedBox(height: 12),
            _avisoBroker(),
            const SizedBox(height: 20),
            const TituloSeccion('Para el aviso', icono: Icons.storefront),
            _grilla(_serviciosBroker()),
            const SizedBox(height: 22),
            const TituloSeccion('Información del expediente',
                icono: Icons.folder_open),
            _secciones(),
          ] else ...[
          // MERC-3A (30/11/2026): el dueño ve que hay un broker y puede
          // quitárselo.
          if (_esDueno && activo.tieneBroker) ...[
            const SizedBox(height: 12),
            _avisoDuenoConBroker(),
          ],
          // QA Grupo B: mientras falten primeros pasos, se muestran ellos
          // en vez del "Próximo paso" (una pantalla, una pregunta).
          if (_primerosPasos != null) ...[
            const SizedBox(height: 12),
            TarjetaPrimerosPasos(
                estado: _primerosPasos!,
                alTocar: _abrirPaso,
                actividades: _actividadesPresentes),
          ] else if (activo.madurez.faltantes.isNotEmpty) ...[
            const SizedBox(height: 12),
            _proximoPaso(),
          ],
          // FICHA-V2: lo urgente, solo si hay algo.
          if (_paraAtender.isNotEmpty) ...[
            const SizedBox(height: 12),
            _tarjetaParaAtender(),
          ],
          const SizedBox(height: 16),
          // FICHA-V2: 4 botones grandes que se abren ahí mismo.
          _botonesGrandes(),
          const SizedBox(height: 12),
          _bandaMercado(),
          const SizedBox(height: 16),
          // FICHA-V2: el expediente, plegado.
          _botonExpediente(),
          if (_verExpediente) ...[
            const SizedBox(height: 10),
            _secciones(),
          ],
          ],
        ],
      ),
    );
  }

  // ---------------- FICHA-V2 ----------------

  /// Los 4 grupos: nombre, ayuda, ícono y sus botones de siempre.
  List<(String, String, IconData, List<(IconData, String, String, Color, VoidCallback?)>)>
      _grupos() {
    final servicios = _servicios();
    final admin = _administracion();
    List<(IconData, String, String, Color, VoidCallback?)> de(
            List<(IconData, String, String, Color, VoidCallback?)> lista,
            List<String> nombres) =>
        lista.where((m) => nombres.contains(m.$2)).toList();
    return [
      ('Producción', _subtituloProduccion, _iconoProduccion, _actividades()),
      (
        'El campo',
        'Mapa, suelo, traslados',
        Icons.map_outlined,
        de(servicios, [
          'Mapa', 'Marcar en el mapa', 'Suelo', 'Historia del territorio',
          'Emergencias', 'Traslados',
        ]),
      ),
      (
        'Papeles y plata',
        'Documentos, gastos, cheques',
        Icons.request_quote_outlined,
        [
          ...de(servicios, ['Documentos']),
          ...de(admin, [
            'Economía', 'Operaciones protegidas', 'Stock e insumos',
            'Pasar a otro dueño',
          ]),
        ],
      ),
      (
        'Personas',
        'Encargados, profesionales',
        Icons.groups_outlined,
        de(admin, ['Encargados', 'Profesionales']),
      ),
    ];
  }

  /// 18/12/2026 ("cada uno ve lo suyo"): qué dice el botón Producción
  /// según las actividades del campo.
  String get _subtituloProduccion {
    final a = _actividadesPresentes;
    if (a.isEmpty) return 'Rodeos, lotes, cultivos';
    const textos = {
      'ganaderia': 'rodeos',
      'agricultura': 'lotes y cultivos',
      'avicultura': 'aves',
      'piscicultura': 'peces',
      'apicultura': 'apiarios y colmenas',
    };
    final partes = [for (final x in a) textos[x] ?? x];
    final t = partes.join(', ');
    return t[0].toUpperCase() + t.substring(1);
  }

  IconData get _iconoProduccion {
    final a = _actividadesPresentes;
    if (a.length == 1 && a.first == 'apicultura') return Icons.hive;
    if (a.length == 1 && a.first == 'ganaderia') return Icons.pets;
    return Icons.grass;
  }

  /// 10/12/2026: con una sola actividad (o ninguna) el botón Producción
  /// entra directo. Adentro se ve todo y se pueden sumar actividades.
  bool get _produccionDirecta => _actividadesPresentes.length <= 1;

  /// 18/12/2026 ("cada uno ve lo suyo"): con una sola actividad entra
  /// directo a ella (el apicultor ve apiarios y colmenas, sin cultivos).
  void _abrirProduccion() {
    final presentes = _actividadesPresentes;
    _abrir(ProduccionActivoScreen(
      activoAgroId: activo.activoId,
      nombreActivo: activo.nombre,
      actividad: presentes.length == 1 ? presentes.first : null,
      actividadesCampo: presentes,
    ));
  }

  /// 10/12/2026: lo que se abre va justo debajo del botón que se tocó.
  Widget _botonesGrandes() {
    final grupos = _grupos();
    // 03/12/2026: en el celular, uno por fila (de a 2 no entraban y se
    // cortaban las palabras); en la compu, de a 2.
    final columnas = MediaQuery.sizeOf(context).width > 600 ? 2 : 1;
    final hijos = <Widget>[];
    for (var i = 0; i < grupos.length; i += columnas) {
      final fila = grupos.skip(i).take(columnas).toList();
      if (i > 0) hijos.add(const SizedBox(height: 10));
      // 21/12/2026: alto mínimo, no fijo: con varias actividades (o la
      // letra agrandada) el texto no entraba y se cortaba.
      hijos.add(ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 92),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < fila.length; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(
                  child: _botonGrupo(fila[c].$1, fila[c].$2, fila[c].$3),
                ),
              ],
            ],
          ),
        ),
      ));
      for (final g in fila) {
        final esProduccion = g.$1 == 'Producción';
        if (g.$1 != _grupoAbierto || (esProduccion && _produccionDirecta)) {
          continue;
        }
        hijos.add(const SizedBox(height: 12));
        if (g.$4.isNotEmpty) hijos.add(_grilla(g.$4));
        if (esProduccion) hijos.add(_pieActividades());
        hijos.add(const SizedBox(height: 8));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: hijos,
    );
  }

  Widget _botonGrupo(String nombre, String ayuda, IconData icono) {
    final directo = nombre == 'Producción' && _produccionDirecta;
    final elegido = !directo && nombre == _grupoAbierto;
    return Material(
      color: elegido ? AgroTema.verde : AgroTema.verdeClaro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: elegido ? AgroTema.verde : const Color(0xFFC9DDD0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: directo
            ? _abrirProduccion
            : () => setState(
                () => _grupoAbierto = elegido ? null : nombre),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icono,
                  size: 34,
                  color: elegido ? Colors.white : AgroTema.verde),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: elegido
                                ? Colors.white
                                : AgroTema.verde)),
                    const SizedBox(height: 2),
                    Text(ayuda,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 15,
                            color: elegido
                                ? Colors.white70
                                : AgroTema.pizarraSuave)),
                  ],
                ),
              ),
              Icon(
                  directo
                      ? Icons.chevron_right
                      : elegido
                          ? Icons.expand_less
                          : Icons.expand_more,
                  color: elegido ? Colors.white : AgroTema.verde),
            ],
          ),
        ),
      ),
    );
  }

  /// FICHA-V2: "Para atender" (documentos y cheques de este campo).
  Widget _tarjetaParaAtender() {
    return Container(
      decoration: BoxDecoration(
        color: AgroTema.terracotaClaro,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0B48C)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.error_outline, color: AgroTema.terracotaOscuro),
              SizedBox(width: 8),
              Text('Para atender',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AgroTema.terracotaOscuro)),
            ],
          ),
          for (final a in _paraAtender.take(4))
            InkWell(
              onTap: () => _abrir(a.destino()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(a.icono, size: 20, color: a.color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(a.titulo,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AgroTema.pizarra)),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AgroTema.terracotaOscuro),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// FICHA-V2: una sola banda para el Mercado (estado y precio).
  Widget _bandaMercado() {
    final ofertas = activo.economia.ofertas;
    final precio = ofertas.isEmpty ? null : ofertas.first.texto;
    return TarjetaBlanca(
      onTap: _puedePublicar ? _abrirMercado : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const IconoCirculo(Icons.storefront, color: AgroTema.azul, tamano: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mercado',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AgroTema.pizarra)),
                  Text(
                    [_textoMercado, if (precio != null) precio].join(' · '),
                    style: const TextStyle(
                        fontSize: 13, color: AgroTema.pizarraSuave),
                  ),
                ],
              ),
            ),
            if (_puedePublicar)
              const Icon(Icons.chevron_right, color: AgroTema.terracota),
          ],
        ),
      ),
    );
  }

  /// FICHA-V2: "Más datos del expediente", plegado.
  Widget _botonExpediente() {
    return OutlinedButton.icon(
      onPressed: () => setState(() => _verExpediente = !_verExpediente),
      icon: Icon(_verExpediente ? Icons.expand_less : Icons.expand_more,
          size: 26),
      label: Text(
        _verExpediente
            ? 'Ocultar datos del expediente'
            : 'Más datos del expediente (suelo, economía, historial...)',
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AgroTema.pizarra,
        minimumSize: const Size.fromHeight(54),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        side: const BorderSide(color: AgroTema.borde),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // ---------------- RESUMEN ----------------

  /// Diseño V8 (16/11/2026): tarjeta crema con nombre y lugar, chips y los
  /// números de colores (como el resumen de Producción), en dos filas para
  /// que entren en el celular.
  Widget _resumen() {
    final u = activo.ubicacion;
    final lugar = [u.localidad, u.provincia, u.pais]
        .where((x) => x.trim().isNotEmpty)
        .join(', ');
    // Las actividades reales (declaradas al crear o cargadas en
    // Producción), no la vieja "actividad principal", que en los campos
    // viejos quedaba siempre "agricultura".
    final presentes = _actividadesPresentes;
    final actividad = presentes.isEmpty
        ? null
        : presentes
            .map((a) => '${emojiActividad(a)} ${nombreActividad(a)}')
            .join(' · ');
    return TarjetaBlanca(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconoCirculo(Icons.grass,
                    color: AgroTema.verde, tamano: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activo.nombre,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AgroTema.pizarra,
                        ),
                      ),
                      if (activo.descripcion.trim().isNotEmpty)
                        Text(
                          activo.descripcion,
                          style: const TextStyle(
                              fontSize: 14, color: AgroTema.pizarraSuave),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.place, size: 18, color: AgroTema.terracota),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lugar.isEmpty ? 'Ubicación sin información' : lugar,
                    style: const TextStyle(
                        fontSize: 14, color: AgroTema.pizarra),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(Icons.agriculture, actividad ?? 'Sin actividad cargada',
                    color: AgroTema.verde),
                _chip(
                  u.tieneCoordenadas ? Icons.location_on : Icons.location_off,
                  u.tieneCoordenadas ? 'En el mapa' : 'Sin marcar en el mapa',
                  color: u.tieneCoordenadas
                      ? AgroTema.azul
                      : AgroTema.terracota,
                ),
              ],
            ),
            // AF-146 (27/11/2026): cómo están las hectáreas.
            if (u.tieneDistribucion) ...[
              const SizedBox(height: 10),
              Text(
                'Hectáreas: ${distribucionTexto(u.haLimpias, u.haAgricolas, u.haGanaderas, u.haMonte)} (declarado)',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AgroTema.verde),
              ),
            ],
            const SizedBox(height: 14),
            ResumenNumeros([
              (
                u.superficie > 0 ? _numero(u.superficie) : '—',
                'hectáreas',
                Icons.straighten,
                AgroTema.azul,
              ),
              (
                '${activo.confianza.cantidadEvidencias}',
                'evidencias',
                Icons.photo_library,
                AgroTema.terracota,
              ),
            ]),
            const SizedBox(height: 10),
            ResumenNumeros([
              (
                '${_numero(activo.madurez.porcentaje)}%',
                'expediente',
                Icons.trending_up,
                AgroTema.verde,
              ),
              (
                '${activo.confianza.nivelGeneral}%',
                'confianza',
                Icons.verified,
                AgroTema.pizarra,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icono, String texto, {required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: color),
          const SizedBox(width: 6),
          Text(texto,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  /// Un solo próximo paso (regla de diseño: una pantalla, una pregunta).
  Widget _proximoPaso() {
    final faltantes = activo.madurez.faltantes;
    // Diseño V8: destacado con borde naranja e ícono en círculo.
    return TarjetaBlanca(
      colorBorde: AgroTema.terracota,
      colorFondo: AgroTema.terracotaClaro,
      child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const IconoCirculo(Icons.flag,
              color: AgroTema.terracota, tamano: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Próximo paso',
                  style: TextStyle(
                      fontSize: 12, color: AgroTema.pizarraSuave),
                ),
                Text(
                  _claro(faltantes.first),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AgroTema.pizarra,
                  ),
                ),
                if (faltantes.length > 1)
                  Text(
                    'Y ${faltantes.length - 1} '
                    '${faltantes.length - 1 == 1 ? 'pendiente más' : 'pendientes más'} '
                    '(ver "Avance del expediente")',
                    style: const TextStyle(
                        fontSize: 12, color: AgroTema.pizarraSuave),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  // ---------------- MÓDULOS (dos columnas) ----------------
  // Ficha por actividades (24/11/2026): tres grupos de botones.
  // Un botón con alTocar == null se ve gris ("Próximamente").

  /// Botón de una actividad del campo (abre Producción solo con ella).
  /// AF-135: con 0 cargados invita a empezar; null = no se pudo contar.
  (IconData, String, String, Color, VoidCallback?) _botonActividad(
      String actividad, int? cantidad) {
    final (IconData icono, Color color, String uno, String varios) =
        switch (actividad) {
      'agricultura' => (Icons.grass, AgroTema.verde, 'cultivo', 'cultivos'),
      'avicultura' => (Icons.egg_outlined, AgroTema.terracota, 'lote', 'lotes'),
      'piscicultura' => (Icons.set_meal, AgroTema.azul, 'lote', 'lotes'),
      'apicultura' => (Icons.hive, AgroTema.terracota, 'apiario', 'apiarios'),
      'ganaderia' => (Icons.pets, AgroTema.terracota, 'rodeo', 'rodeos'),
      _ => (Icons.pets, AgroTema.pizarra, 'lote', 'lotes'),
    };
    return (
      icono,
      nombreActividad(actividad),
      cantidad == null
          ? 'Tocá para ver'
          : cantidad == 0
              ? 'Empezá cargando tu $uno'
              : '$cantidad ${cantidad == 1 ? uno : varios}',
      color,
      () => _abrir(ProduccionActivoScreen(
          activoAgroId: activo.activoId,
          nombreActivo: activo.nombre,
          actividad: actividad)),
    );
  }

  List<(IconData, String, String, Color, VoidCallback?)> _actividades() {
    final id = activo.activoId;
    final nombre = activo.nombre;
    final porActividad = _porActividad;
    final presentes = _actividadesPresentes;
    return [
      for (final a in presentes)
        _botonActividad(
            a, porActividad == null ? null : (porActividad[a] ?? 0)),
      // Sin actividades todavía: un solo botón para empezar.
      if (presentes.isEmpty)
        (
          Icons.pets,
          'Producción',
          'Lugares, animales y cultivos',
          AgroTema.verde,
          () => _abrir(ProduccionActivoScreen(
              activoAgroId: id, nombreActivo: nombre)),
        ),
    ];
  }

  /// AF-135: actividades declaradas al crear el campo + las que tienen
  /// algo cargado en Producción, en un orden fijo.
  List<String> get _actividadesPresentes {
    return actividadesDelCampo(
      declaradas: actividadesDeclaradas(activo),
      conCarga: _porActividad?.keys ?? const <String>[],
      lugares: const [],
    );
  }

  /// Retoque de diseño (24/11/2026): "Sumar actividad" como botón naranja
  /// y lo que viene, en un renglón chico (no ocupa lugar en la grilla).
  Widget _pieActividades() {
    final presentes = _actividadesPresentes;
    // 18/12/2026: pregunta cuál sumar y entra directo a esa.
    final puedeSumar = presentes.isNotEmpty &&
        ordenActividades.any((a) => !presentes.contains(a));
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (puedeSumar)
            BotonGrande(
              texto: 'Sumar actividad',
              icono: Icons.add,
              onPressed: () async {
                final nueva = await elegirActividadNueva(context, presentes);
                if (nueva == null || !mounted) return;
                _abrir(ProduccionActivoScreen(
                  activoAgroId: activo.activoId,
                  nombreActivo: activo.nombre,
                  actividad: nueva,
                ));
              },
            ),
          const SizedBox(height: 8),
          const Text(
            'Próximamente: Frutales',
            style: TextStyle(fontSize: 15, color: AgroTema.pizarra),
          ),
        ],
      ),
    );
  }

  List<(IconData, String, String, Color, VoidCallback?)> _servicios() {
    final id = activo.activoId;
    final nombre = activo.nombre;
    return [
      (
        activo.ubicacion.tieneCoordenadas
            ? Icons.location_on
            : Icons.add_location_alt,
        activo.ubicacion.tieneCoordenadas ? 'Mapa' : 'Marcar en el mapa',
        'Dónde está el campo (privado)',
        AgroTema.azul,
        _abrirMapa,
      ),
      // QA T1-06 (18/11/2026): el suelo estaba escondido abajo.
      (
        Icons.terrain,
        'Suelo',
        'Textura, pH, materia orgánica',
        AgroTema.terracota,
        _abrirSuelo,
      ),
      (
        Icons.landscape,
        'Historia del territorio',
        'Desmontes, canales, caminos...',
        AgroTema.verde,
        () => _abrir(HistoriaTerritorioScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.warning_amber,
        'Emergencias',
        'Inundación, sequía, incendio...',
        AgroTema.rojo,
        () => _abrir(EmergenciasActivoScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.local_shipping,
        'Traslados',
        'Salidas de hacienda, granos y más',
        const Color(0xFFE8893A),
        () => _abrir(
            TrasladosActivoScreen(activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.description,
        'Documentos',
        'Escrituras, permisos, certificaciones',
        AgroTema.terracota,
        () => _abrir(DocumentosActivoScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      // GAP-MERC-01 (26/11/2026): publicar desde la ficha, igual que en
      // "Mis campos" (antes decía "Próximamente" y confundía).
      (
        Icons.storefront,
        'Mercado',
        _textoMercado,
        AgroTema.azul,
        _puedePublicar ? _abrirMercado : null,
      ),
    ];
  }

  List<(IconData, String, String, Color, VoidCallback?)> _administracion() {
    final id = activo.activoId;
    final nombre = activo.nombre;
    return [
      (
        Icons.inventory_2,
        'Stock e insumos',
        'Semillas, productos, combustible',
        AgroTema.verde,
        () => _abrir(
            StockActivoScreen(activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.payments_outlined,
        'Economía',
        'Gastos del mes por categoría',
        AgroTema.terracota,
        () => _abrir(
            EconomiaActivoScreen(activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.verified_user,
        'Operaciones protegidas',
        'Ventas, cheques y garantías',
        AgroTema.pizarra,
        () => _abrir(OperacionesActivoScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.engineering,
        'Encargados',
        'Quién trabaja el campo y qué carga',
        AgroTema.pizarra,
        () => _abrir(EncargadosActivoScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      (
        Icons.badge,
        'Profesionales',
        'Agrónomos, veterinarios, técnicos',
        AgroTema.azul,
        () => _abrir(ProfesionalesActivoScreen(
            activoAgroId: id, nombreActivo: nombre)),
      ),
      // MERC-3B (30/11/2026): solo el dueño, cuando vende el campo.
      if (_esDueno)
        (
          Icons.key_outlined,
          'Pasar a otro dueño',
          'Si vendiste el campo',
          AgroTema.terracota,
          _pasarAOtroDueno,
        ),
    ];
  }

  Widget _grilla(
      List<(IconData, String, String, Color, VoidCallback?)> modulos) {
    // 23/12/2026: con la letra del teléfono en grande, tarjetas más anchas
    // y más altas, para que el texto no se corte.
    final escala = (MediaQuery.textScalerOf(context).scale(14) / 14)
        .clamp(1.0, 1.5)
        .toDouble();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: modulos.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: escala > 1.2 ? 520 : 280,
        mainAxisExtent: 94 * escala,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final (icono, texto, ayuda, color, alTocar) = modulos[i];
        final pronto = alTocar == null;
        // Diseño V8: tarjeta crema con el ícono en círculo. Sin flecha y con
        // el nombre en hasta 2 renglones, para que no se corte en el celular.
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: TarjetaBlanca(
            onTap: alTocar,
            colorFondo:
                pronto ? const Color(0xFFF3EEE5) : const Color(0xFFFFFAF2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconoCirculo(icono,
                      color: pronto ? AgroTema.pizarraSuave : color,
                      tamano: 44),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          texto,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: pronto
                                ? AgroTema.pizarraSuave
                                : AgroTema.pizarra,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ayuda,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              color: AgroTema.pizarraSuave),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------- SECCIONES QUE SE ABREN ----------------

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(etiqueta,
                style: const TextStyle(
                    fontSize: 14, color: AgroTema.pizarraSuave)),
          ),
          Expanded(
            child: Text(valor,
                style: const TextStyle(fontSize: 14, color: AgroTema.pizarra)),
          ),
        ],
      ),
    );
  }

  Widget _seccion(IconData icono, String titulo, List<Widget> contenido,
      {String? resumen}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      // Diseño V8: tarjeta crema con sombra e ícono en círculo.
      child: Material(
        color: const Color(0xFFFFFAF2),
        elevation: 1.5,
        shadowColor: const Color(0x22000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE6D6BC)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          leading:
              IconoCirculo(icono, color: AgroTema.terracota, tamano: 40),
          title: Text(titulo,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AgroTema.pizarra)),
          subtitle: resumen == null
              ? null
              : Text(resumen,
                  style: const TextStyle(
                      fontSize: 13, color: AgroTema.pizarraSuave)),
          shape: const Border(),
          collapsedShape: const Border(),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: contenido,
        ),
      ),
    );
  }

  Widget _secciones() {
    final s = activo.suelo;
    final e = activo.economia;
    final ev = activo.evaluacion;
    final p = activo.produccionPrincipal;

    return Column(
      children: [
        _seccion(Icons.landscape, 'Suelo', [
          _fila('Estado', _claro(s.estado)),
          _fila('Textura', _claro(s.textura)),
          _fila('Drenaje', _claro(s.drenaje)),
          _fila('pH', s.ph == null ? 'Sin información' : _numero(s.ph!)),
          _fila('Materia orgánica',
              s.materiaOrganica == null ? 'Sin información' : _numero(s.materiaOrganica!)),
          // GAP-SUELO-01: se muestran solo si están cargados.
          if (s.profundidad != null) _fila('Profundidad', _claro(s.profundidad)),
          if (s.salinidad != null) _fila('Salinidad', _claro(s.salinidad)),
          if (s.erosion != null) _fila('Erosión', _claro(s.erosion)),
          if (s.clase != null) _fila('Capacidad de uso', 'Clase ${s.clase}'),
          if (s.limitaciones != null && s.limitaciones!.isNotEmpty)
            _fila('Limitaciones', s.limitaciones!),
          _fila('Evidencias', '${s.evidencias.length}'),
          if (s.observaciones != null && s.observaciones!.isNotEmpty)
            _fila('Observaciones', s.observaciones!),
          if (s.fechaEvaluacion != null)
            _fila('Evaluado el', fechaCortaFicha(s.fechaEvaluacion!)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _abrirSuelo,
              icon: const Icon(Icons.edit, size: 18),
              label: Text(s.estado == 'sin_evaluar'
                  ? 'Cargar suelo'
                  : 'Editar suelo'),
            ),
          ),
        ], resumen: _claro(s.estado)),
        // GAP-BROKER-01: el broker no ve producción ni economía del dueño.
        if (!_modoBroker)
        _seccion(Icons.category, 'Clasificación y producción', [
          _fila('Tipo de campo', _claro(activo.tipoActivo.name)),
          _fila('Categorías',
              activo.categorias.isEmpty ? 'Sin información' : activo.categorias.map(_claro).join(', ')),
          _fila('Actividad principal', p == null ? 'Sin producción registrada' : _claro(p.actividad)),
          if (p != null && p.descripcion.trim().isNotEmpty)
            _fila('Descripción', p.descripcion),
        ], resumen: p == null ? 'Sin producción registrada' : _claro(p.actividad)),
        if (!_modoBroker)
        _seccion(Icons.payments, 'Economía', [
          _fila('Valor solicitado', '${e.valorSolicitado} ${e.moneda}'),
          _fila('Tipo de operación', _claro(e.tipoOperacion)),
          _fila('Capital requerido', '${e.capitalRequerido} ${e.moneda}'),
          _fila('Inversión esperada', '${e.inversionEsperada} ${e.moneda}'),
          _fila('Período de evaluación', _claro(e.periodoEvaluacion)),
          if (e.objetivoProyecto.isNotEmpty) _fila('Objetivo', e.objetivoProyecto),
          if (e.etapaProyecto.isNotEmpty) _fila('Etapa', e.etapaProyecto),
          if (e.capacidadActual.isNotEmpty) _fila('Capacidad actual', e.capacidadActual),
          if (e.capacidadProyectada.isNotEmpty) _fila('Capacidad proyectada', e.capacidadProyectada),
          if (e.ingresosEstimados.isNotEmpty) _fila('Ingresos estimados', e.ingresosEstimados),
          if (e.costosEstimados.isNotEmpty) _fila('Costos estimados', e.costosEstimados),
          if (e.rentabilidadDeclarada.isNotEmpty) _fila('Rentabilidad declarada', e.rentabilidadDeclarada),
          if (e.riesgosIdentificados.isNotEmpty) _fila('Riesgos identificados', e.riesgosIdentificados),
          if (e.datosEconomicos.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Text('Datos económicos trazables',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final dato in e.datosEconomicos)
              _fila(dato.nombreDato,
                  '${dato.valor} · ${_claro(dato.tipoTemporal.name)} · ${dato.periodo}'
                  '${dato.escenarioId != null && dato.escenarioId!.isNotEmpty ? ' · Escenario ${dato.escenarioId}' : ''}'),
          ],
        ]),
        _seccion(Icons.warehouse, 'Infraestructura', [
          if (activo.infraestructura.isEmpty)
            const Text('Sin infraestructura registrada',
                style: TextStyle(color: AgroTema.pizarraSuave))
          else
            for (final inf in activo.infraestructura) ...[
              Text(inf.nombre.isEmpty ? _claro(inf.tipo) : inf.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              _fila('Tipo', _claro(inf.tipo)),
              if (inf.descripcion.isNotEmpty) _fila('Descripción', inf.descripcion),
              _fila('Cantidad', '${inf.cantidad}'),
              _fila('Estado', _claro(inf.estado)),
              if (inf.moduloProduccionId != null && inf.moduloProduccionId!.isNotEmpty)
                _fila('Producción relacionada', inf.moduloProduccionId!),
              const SizedBox(height: 6),
            ],
        ], resumen: '${activo.infraestructura.length} registrada(s)'),
        _seccion(Icons.verified, 'Confianza', [
          _fila('Nivel general', '${activo.confianza.nivelGeneral}%'),
          _fila('Evaluación', '${ev.nivelGeneral}%'),
          _fila('Documental', '${_claro(ev.documental.estado)} (${ev.documental.nivel}%)'),
          _fila('Productivo', '${_claro(ev.productivo.estado)} (${ev.productivo.nivel}%)'),
          _fila('Económico', '${_claro(ev.economico.estado)} (${ev.economico.nivel}%)'),
          _fila('Legal', '${_claro(ev.legal.estado)} (${ev.legal.nivel}%)'),
          _fila('Profesional', '${_claro(ev.profesional.estado)} (${ev.profesional.nivel}%)'),
          _fila('Evidencias', '${activo.confianza.cantidadEvidencias}'),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: evaluando ? null : evaluarActivo,
              icon: evaluando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.analytics),
              label: Text(evaluando ? 'Evaluando...' : 'Evaluar confianza'),
            ),
          ),
        ], resumen: '${activo.confianza.nivelGeneral}%'),
        _seccion(Icons.trending_up, 'Avance del expediente', [
          _fila('Completo', '${_numero(activo.madurez.porcentaje)}%'),
          if (activo.madurez.faltantes.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Pendientes:',
                style: TextStyle(fontWeight: FontWeight.w700)),
            for (final f in activo.madurez.faltantes)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('• ${_claro(f)}'),
              ),
          ],
        ], resumen: '${_numero(activo.madurez.porcentaje)}%'),
        _seccion(Icons.history, 'Historial del campo', [
          if (activo.historial.isEmpty)
            const Text('Todavía no hay movimientos registrados.',
                style: TextStyle(color: AgroTema.pizarraSuave))
          else
            for (final h in ([...activo.historial]
                  ..sort((a, b) => b.fecha.compareTo(a.fecha)))
                .take(15))
              _fila(fechaCortaFicha(h.fecha), h.descripcion),
          if (activo.historial.length > 15)
            Text('Se muestran los últimos 15 de ${activo.historial.length}.',
                style: const TextStyle(
                    fontSize: 12, color: AgroTema.pizarraSuave)),
        ], resumen: activo.historial.isEmpty
            ? 'Sin movimientos'
            : '${activo.historial.length} registro(s)'),
        _seccion(Icons.group, 'Participantes y publicación', [
          if (activo.participantes.isEmpty)
            const Text('Sin participantes registrados',
                style: TextStyle(color: AgroTema.pizarraSuave))
          else
            for (final pa in activo.participantes)
              _fila(_claro(pa.rol), pa.usuarioId),
          const SizedBox(height: 6),
          _fila('Estado interno', _claro(activo.estado.name)),
          _fila('Publicación', _claro(activo.estadoPublicacion)),
          _fila('Visibilidad',
              activo.visible ? 'Visible públicamente' : 'No visible públicamente'),
        ]),
      ],
    );
  }
}

/// Fecha corta para el historial (dd/mm/aaaa).
String fechaCortaFicha(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';
