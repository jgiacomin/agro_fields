import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/auth/admin.dart';
import '../../core/theme/agro_tema.dart';
import '../../models/activos/activo_publico_model.dart';
import '../../models/pedido_documento_model.dart';
import '../../models/solicitud_contacto_model.dart';
import '../../services/pedido_documento_service.dart';
import '../../services/solicitud_contacto_service.dart';
import '../../services/foto_mercado_service.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../enums/solicitud_estado.dart';
import '../../widgets/barra_campo.dart';
import '../../widgets/ver_archivo_boton.dart';
import '../../widgets/ver_punto_boton.dart';
import '../produccion/produccion_activo_screen.dart' show nombreActividad;
import '../produccion/produccion_estilo.dart';
import 'campos_screen.dart' show hectareasTexto;
import 'detalle_activo_agro_screen.dart' show emojiActividad;
import 'publicar_campo_screen.dart';
import '../../core/utils/mensaje_error.dart';

/// Detalle de un campo del Mercado (lo ve el comprador o arrendatario).
/// GAP-MERC-01 Parte D (24/11/2026): diseño nuevo: fotos arriba con
/// flechas y puntitos (en la PC también), precio grande, tarjetas y el
/// botón "Me interesa" fijo abajo. Fondo liso para que se lea todo.
class DetalleCampoScreen extends StatefulWidget {
  final ActivoPublico activo;

  const DetalleCampoScreen({
    super.key,
    required this.activo,
  });

  @override
  State<DetalleCampoScreen> createState() => _DetalleCampoScreenState();
}

class _DetalleCampoScreenState extends State<DetalleCampoScreen> {
  final SolicitudContactoService solicitudService =
      SolicitudContactoService();

  final PageController _paginas = PageController();
  int _fotoActual = 0;

  /// MERC-3C (01/12/2026), parte K: lo que ya pedí de este campo.
  final PedidoDocumentoService _pedidos = PedidoDocumentoService();
  List<PedidoDocumento> _misPedidos = [];
  String? _pidiendo;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  bool get _esMio => _uid.isNotEmpty && _uid == widget.activo.propietarioId;

  @override
  void initState() {
    super.initState();
    _cargarMisPedidos();
  }

  Future<void> _cargarMisPedidos() async {
    if (_uid.isEmpty || _esMio || widget.activo.documentos.isEmpty) return;
    try {
      final lista =
          await _pedidos.misPedidos(_uid, campoId: widget.activo.activoId);
      if (mounted) setState(() => _misPedidos = lista);
    } catch (_) {
      // Sin señal: se muestra "Pedir" y la regla evita repetir de más.
    }
  }

  /// El pedido que sigue en curso para ese documento (el más nuevo).
  PedidoDocumento? _pedidoDe(String clave) {
    for (final p in _misPedidos) {
      if (p.documento == clave && p.activo) return p;
    }
    return null;
  }

  Future<String?> _pedirNombre(String inicial) {
    final c = TextEditingController(text: inicial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cómo te llamás?'),
        content: TextField(
          controller: c,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              helperText: 'Lo ve quien atiende el aviso.'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(c.text.trim()),
              child: const Text('Seguir')),
        ],
      ),
    );
  }

  Future<void> _pedirDocumento(String clave) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final mensajero = ScaffoldMessenger.of(context);
    if (widget.activo.estadoPublicacion != 'publicado') {
      mensajero.showSnackBar(const SnackBar(
          content: Text('Este campo todavía no está publicado')));
      return;
    }
    var nombre = (user.displayName ?? '').trim();
    if (nombre.isEmpty) {
      nombre = (await _pedirNombre('')) ?? '';
      if (nombre.isEmpty) return;
    }
    setState(() => _pidiendo = clave);
    try {
      await _pedidos.pedir(
        campo: widget.activo,
        documento: clave,
        interesadoId: user.uid,
        interesadoNombre: nombre,
      );
      mensajero.showSnackBar(SnackBar(
          content: Text(
              'Listo: pediste "${DocumentoMercado.nombreDe(clave)}". '
              'Te avisamos en la campanita cuando respondan.')));
      await _cargarMisPedidos();
    } catch (e) {
      mensajero.showSnackBar(SnackBar(content: Text(mensajeDeError('No se pudo pedir', e))));
    } finally {
      if (mounted) setState(() => _pidiendo = null);
    }
  }

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  /// GAP-MERC-01 Parte C: antes de enviar, el interesado elige qué datos
  /// comparte con el dueño (nombre, teléfono, qué le interesa, mensaje).
  Future<void> enviarSolicitud() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    if (user.uid == widget.activo.propietarioId) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Este campo es tuyo: no podés pedir contacto."),
        ),
      );
      return;
    }

    final datos = await showModalBottomSheet<_DatosInteres>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AgroTema.crema,
      showDragHandle: true,
      builder: (_) => _FormularioInteres(
        nombreInicial: user.displayName ?? '',
        operaciones: [
          for (final o in widget.activo.ofertas) o.operacion,
        ],
      ),
    );
    if (datos == null || !mounted) return;

    final solicitud = SolicitudContacto(
      solicitudId: '',
      campoId: widget.activo.activoId,
      interesadoId: user.uid,
      propietarioId: widget.activo.propietarioId,
      tipoInteres: datos.interes,
      estado: SolicitudEstado.pendiente,
      fechaCreacion: DateTime.now(),
      interesadoNombre: datos.nombre,
      interesadoTelefono: datos.telefono,
      mensaje: datos.mensaje,
    );

    try {
      await solicitudService.crearSolicitud(solicitud);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              "Listo: le avisamos al dueño que te interesa este campo 🚜"),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeDeError('No se pudo enviar', e))),
      );
    }
  }

  void _irAFoto(int i) {
    _paginas.animateToPage(i,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  Future<void> _editarComoAdmin() async {
    final completo = await ActivoAgroServiceV2()
        .obtenerActivoPorId(widget.activo.activoId);
    if (!mounted) return;
    if (completo == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se pudo abrir el campo')));
      return;
    }
    final guardo = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => PublicarCampoScreen(activo: completo)));
    // Al guardar, se vuelve al Mercado para ver el aviso actualizado.
    if (guardo == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final activo = widget.activo;
    final publicado = activo.estadoPublicacion == 'publicado';

    return Scaffold(
      backgroundColor: AgroTema.crema,
      appBar: BarraCampo(
        title: Text(activo.nombre),
        // AF-158 (27/11/2026): el admin puede editar cualquier aviso desde
        // el Mercado (antes solo llegaba a los campos propios).
        actions: [
          if (esAdminPorUid(FirebaseAuth.instance.currentUser?.uid))
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: 'Editar (administrador)',
              onPressed: _editarComoAdmin,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (activo.fotos.isNotEmpty) _fotos(activo.fotos),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activo.nombre,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AgroTema.pizarra,
                  ),
                ),
                const SizedBox(height: 8),
                if (activo.ofertas.isEmpty)
                  const Text(
                    "Precio: consultar al dueño",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AgroTema.terracota,
                    ),
                  ),
                for (final o in activo.ofertas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      o.texto,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AgroTema.terracota,
                      ),
                    ),
                  ),
                // MERC-3D: marcas de la operación.
                if (activo.condiciones.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in activo.condiciones)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AgroTema.terracotaClaro,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(AvisoExtras.nombre(c),
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AgroTema.terracotaOscuro)),
                        ),
                    ],
                  ),
                ],
                // AF-169 (02/12/2026): situación del título declarada.
                if (activo.situacionTitulo.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AgroTema.borde),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Título: ${AvisoExtras.nombre(activo.situacionTitulo)}',
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AgroTema.pizarra)),
                        const SizedBox(height: 4),
                        Text(
                            AvisoExtras.explicacionTitulo(
                                activo.situacionTitulo),
                            style: const TextStyle(
                                fontSize: 13, color: AgroTema.pizarra)),
                        const SizedBox(height: 4),
                        const Text(
                            'Es lo que declara quien publica. Pedí el papel '
                            'en "Documentos y datos" y consultá con un '
                            'escribano.',
                            style: TextStyle(
                                fontSize: 12, color: AgroTema.pizarraSuave)),
                      ],
                    ),
                  ),
                ],
                // GAP-MERC-01 H (25/11/2026): fecha de publicación.
                if (publicado) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Publicado el ${fechaCorta(activo.ultimaActualizacion)}',
                    style: const TextStyle(
                        fontSize: 13, color: AgroTema.pizarraSuave),
                  ),
                ],
                const SizedBox(height: 14),
                ResumenNumeros([
                  (
                    activo.superficie > 0
                        ? hectareasTexto(activo.superficie)
                        : '—',
                    'hectáreas',
                    Icons.straighten,
                    AgroTema.azul,
                  ),
                  (
                    '${activo.nivelConfianza}%',
                    'confianza',
                    Icons.verified,
                    AgroTema.verde,
                  ),
                ]),
                const SizedBox(height: 16),
                _tarjeta(Icons.place, AgroTema.terracota, "Ubicación", [
                  Text(
                    [activo.localidad, activo.provincia, activo.pais]
                        .where((x) => x.trim().isNotEmpty)
                        .join(', '),
                    style:
                        const TextStyle(fontSize: 15, color: AgroTema.pizarra),
                  ),
                  const SizedBox(height: 4),
                  if (activo.tieneMapa) ...[
                    const SizedBox(height: 6),
                    _mapa(activo),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    !activo.tieneMapa
                        ? "Ubicación aproximada. La exacta la comparte el dueño."
                        : activo.mapaExacto
                            ? "Ubicación marcada por quien publica."
                            : "Zona aproximada: el campo está dentro del "
                                "círculo (5 km). La ubicación exacta se pide "
                                "en \"Documentos y datos\".",
                    style: const TextStyle(
                        fontSize: 13, color: AgroTema.pizarraSuave),
                  ),
                ]),
                if (activo.producciones.isNotEmpty)
                  _tarjeta(Icons.agriculture, AgroTema.verde, "Producción", [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in activo.producciones)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AgroTema.verdeClaro,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${emojiActividad(a)} ${nombreActividad(a)}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AgroTema.verde,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ]),
                // MERC-3D: mejoras del campo.
                if (activo.mejoras.isNotEmpty)
                  _tarjeta(Icons.home_work_outlined, AgroTema.verde,
                      "Mejoras", [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in activo.mejoras)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AgroTema.verdeClaro,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text("✓ ${AvisoExtras.nombre(m)}",
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AgroTema.verde)),
                          ),
                      ],
                    ),
                  ]),
                if (activo.descripcion.trim().isNotEmpty)
                  _tarjeta(Icons.notes, AgroTema.azul, "Descripción", [
                    Text(
                      activo.descripcion,
                      style: const TextStyle(
                          fontSize: 15, height: 1.4, color: AgroTema.pizarra),
                    ),
                  ]),
                if (activo.documentos.isNotEmpty) _tarjetaDocumentos(activo),
                _tarjeta(Icons.verified_user, AgroTema.pizarra,
                    "Confianza del expediente", [
                  _barra("Expediente completo", activo.madurezPorcentaje),
                  const SizedBox(height: 8),
                  _barra("Confianza de los datos",
                      activo.nivelConfianza.toDouble()),
                  const SizedBox(height: 8),
                  const Text(
                    "Muestra cuánta información cargó el dueño y cuánta tiene "
                    "documento o verificación. Agro Fields conecta, no "
                    "garantiza: la decisión y el riesgo son de las partes.",
                    style: TextStyle(
                        fontSize: 13, height: 1.35, color: AgroTema.pizarraSuave),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: BotonGrande(
            texto: "Me interesa",
            icono: Icons.handshake,
            onPressed: publicado
                ? enviarSolicitud
                : () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Este campo todavía no está publicado"),
                      ),
                    );
                  },
          ),
        ),
      ),
    );
  }

  /// Fotos arriba, a todo lo ancho: se pasan con las flechas, con los
  /// puntitos o arrastrando (dedo en el celular y mouse en la PC).
  Widget _fotos(List<String> fotos) {
    final varias = fotos.length > 1;
    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          ScrollConfiguration(
            // Flutter no arrastra con el mouse por defecto: se habilita.
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: PageView(
              controller: _paginas,
              onPageChanged: (i) => setState(() => _fotoActual = i),
              children: [
                for (final ruta in fotos) FotoDelMercado(ruta: ruta, alto: 260),
              ],
            ),
          ),
          if (varias) ...[
            if (_fotoActual > 0)
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _flecha(Icons.chevron_left,
                      () => _irAFoto(_fotoActual - 1)),
                ),
              ),
            if (_fotoActual < fotos.length - 1)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _flecha(Icons.chevron_right,
                      () => _irAFoto(_fotoActual + 1)),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < fotos.length; i++)
                    GestureDetector(
                      onTap: () => _irAFoto(i),
                      child: Container(
                        width: i == _fotoActual ? 12 : 8,
                        height: i == _fotoActual ? 12 : 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _fotoActual
                              ? Colors.white
                              : Colors.white54,
                          border: Border.all(color: Colors.black26),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_fotoActual + 1} / ${fotos.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _flecha(IconData icono, VoidCallback alTocar) {
    return Material(
      color: Colors.black45,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icono, color: Colors.white, size: 30),
        onPressed: alTocar,
      ),
    );
  }

  Widget _tarjeta(
      IconData icono, Color color, String titulo, List<Widget> hijos) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaBlanca(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconoCirculo(icono, color: color, tamano: 38),
                  const SizedBox(width: 10),
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AgroTema.pizarra,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...hijos,
            ],
          ),
        ),
      ),
    );
  }

  /// MERC-3C, partes L y K: la lista de documentos y datos que declara
  /// el aviso. Lo que está "a pedido" se pide con un botón; el archivo lo
  /// ve solo quien lo pidió, si quien atiende el aviso acepta.
  Widget _tarjetaDocumentos(ActivoPublico activo) {
    final filas = <Widget>[];
    for (final d in DocumentoMercado.lista) {
      final valor = activo.documentos[d.clave];
      if (valor == null) continue;
      filas.add(_filaDocumento(d, valor));
    }
    return _tarjeta(Icons.folder_shared_outlined, AgroTema.azul,
        "Documentos y datos", [
      ...filas,
      const SizedBox(height: 4),
      Text(
        _esMio
            ? "Así lo ven los interesados. Los pedidos te llegan a la "
                "campanita."
            : "Declarado por quien publica. Pedí lo que necesites: si "
                "lo comparte, lo ves solo vos.",
        style: const TextStyle(fontSize: 13, color: AgroTema.pizarraSuave),
      ),
    ]);
  }

  Widget _filaDocumento(DocumentoMercado d, String valor) {
    final aPedido = valor == DocumentoMercado.aPedido;
    final pedido = aPedido ? _pedidoDe(d.clave) : null;

    Widget derecha;
    if (!aPedido) {
      derecha = const Text("Sin información",
          style: TextStyle(fontSize: 13, color: AgroTema.pizarraSuave));
    } else if (_esMio || _uid.isEmpty) {
      derecha = const Text("A pedido",
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AgroTema.verde));
    } else if (pedido != null) {
      derecha = Text(pedido.textoParaInteresado,
          textAlign: TextAlign.right,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AgroTema.verde));
    } else {
      derecha = OutlinedButton(
        onPressed: _pidiendo == null ? () => _pedirDocumento(d.clave) : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AgroTema.terracota,
          side: const BorderSide(color: AgroTema.terracota),
          visualDensity: VisualDensity.compact,
        ),
        child: _pidiendo == d.clave
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Text("Pedir"),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(aPedido ? Icons.check_circle : Icons.remove_circle_outline,
                  size: 20,
                  color: aPedido ? AgroTema.verde : AgroTema.pizarraSuave),
              const SizedBox(width: 8),
              Expanded(
                child: Text(d.nombre,
                    style: const TextStyle(
                        fontSize: 15, color: AgroTema.pizarra)),
              ),
              const SizedBox(width: 8),
              Flexible(child: derecha),
            ],
          ),
          if (pedido != null &&
              pedido.estado == EstadoPedidoDocumento.compartido &&
              pedido.archivoRuta != null)
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: VerArchivoBoton(
                  ruta: pedido.archivoRuta!, texto: "Ver documento"),
            ),
          if (pedido != null &&
              pedido.estado == EstadoPedidoDocumento.compartido &&
              pedido.tienePunto)
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: VerPuntoBoton(
                  lat: pedido.puntoLat!, lng: pedido.puntoLng!),
            ),
        ],
      ),
    );
  }

  /// MERC-MAPA (01/12/2026): mapa del aviso. Zona aproximada (círculo de
  /// 5 km) o el punto, si quien publica eligió mostrarlo exacto.
  Widget _mapa(ActivoPublico activo) {
    final centro = LatLng(activo.mapaLat!, activo.mapaLng!);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 220,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: centro,
            initialZoom: activo.mapaExacto ? 13 : 11,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.drag |
                  InteractiveFlag.pinchZoom |
                  InteractiveFlag.doubleTapZoom,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.agrofields.app',
            ),
            if (activo.mapaExacto)
              MarkerLayer(markers: [
                Marker(
                  point: centro,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_on,
                      size: 44, color: AgroTema.terracota),
                ),
              ])
            else
              CircleLayer(circles: [
                CircleMarker(
                  point: centro,
                  radius: MapaAviso.radioZonaMetros,
                  useRadiusInMeter: true,
                  color: const Color(0x33D96A2B),
                  borderColor: AgroTema.terracota,
                  borderStrokeWidth: 2,
                ),
              ]),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _barra(String texto, double porcentaje) {
    final p = porcentaje.clamp(0, 100).toDouble();
    return Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(texto,
              style:
                  const TextStyle(fontSize: 14, color: AgroTema.pizarraSuave)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: p / 100,
              minHeight: 8,
              backgroundColor: AgroTema.borde,
              color: AgroTema.verde,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('${p.round()}%',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AgroTema.pizarra)),
      ],
    );
  }
}

/// GAP-MERC-01 Parte C: lo que completa el interesado.
class _DatosInteres {
  final String nombre;
  final String? telefono;
  final String interes;
  final String? mensaje;

  const _DatosInteres({
    required this.nombre,
    required this.telefono,
    required this.interes,
    required this.mensaje,
  });
}

class _FormularioInteres extends StatefulWidget {
  final String nombreInicial;

  /// Operaciones que ofrece el campo ('venta', 'alquiler', ...).
  final List<String> operaciones;

  const _FormularioInteres({
    required this.nombreInicial,
    required this.operaciones,
  });

  @override
  State<_FormularioInteres> createState() => _FormularioInteresState();
}

class _FormularioInteresState extends State<_FormularioInteres> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre =
      TextEditingController(text: widget.nombreInicial);
  final TextEditingController _telefono = TextEditingController();
  final TextEditingController _mensaje = TextEditingController();
  late String _interes =
      widget.operaciones.isEmpty ? 'consulta' : widget.operaciones.first;

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _mensaje.dispose();
    super.dispose();
  }

  static String _nombreInteres(String op) => switch (op) {
        'venta' => 'Comprar',
        'alquiler' => 'Alquilar',
        'arrendamiento' => 'Arrendar',
        _ => 'Saber más',
      };

  InputDecoration _decoracion(String etiqueta, {String? ayuda}) {
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AgroTema.borde),
    );
    return InputDecoration(
      labelText: etiqueta,
      hintText: ayuda,
      filled: true,
      fillColor: Colors.white,
      border: borde,
      enabledBorder: borde,
      focusedBorder: borde.copyWith(
          borderSide: const BorderSide(color: AgroTema.terracota, width: 2)),
    );
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    String? opcional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    Navigator.of(context).pop(_DatosInteres(
      nombre: _nombre.text.trim(),
      telefono: opcional(_telefono),
      interes: _interes,
      mensaje: opcional(_mensaje),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final opciones = widget.operaciones.isEmpty
        ? const ['consulta']
        : widget.operaciones;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Me interesa este campo",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AgroTema.pizarra,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "El dueño va a ver estos datos para contactarte.",
                style: TextStyle(fontSize: 14, color: AgroTema.pizarraSuave),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombre,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                decoration: _decoracion("Tu nombre"),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? "Escribí tu nombre"
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _telefono,
                maxLength: 30,
                keyboardType: TextInputType.phone,
                decoration: _decoracion("Teléfono o WhatsApp (opcional)",
                    ayuda: "+54 9 11 1234-5678"),
              ),
              const SizedBox(height: 8),
              const Text(
                "¿Qué te interesa?",
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AgroTema.pizarra),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final op in opciones)
                    ChoiceChip(
                      label: Text(_nombreInteres(op)),
                      selected: _interes == op,
                      showCheckmark: false,
                      selectedColor: AgroTema.verde,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AgroTema.borde),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color:
                            _interes == op ? Colors.white : AgroTema.pizarra,
                      ),
                      onSelected: (_) => setState(() => _interes = op),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mensaje,
                maxLength: 500,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoracion("Mensaje (opcional)",
                    ayuda: "¿Se puede visitar el campo?"),
              ),
              const SizedBox(height: 12),
              BotonGrande(
                texto: "Enviar",
                icono: Icons.send,
                onPressed: _enviar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
