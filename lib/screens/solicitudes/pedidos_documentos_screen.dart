import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme/agro_tema.dart';
import '../../models/pedido_documento_model.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/pedido_documento_service.dart';
import '../../widgets/adjuntar_archivo_boton.dart';
import '../../widgets/barra_campo.dart';
import '../../widgets/ver_archivo_boton.dart';
import '../../widgets/ver_punto_boton.dart';
import '../produccion/produccion_estilo.dart';
import '../../core/utils/mensaje_error.dart';

/// MERC-3C (01/12/2026), parte K: pedidos de documentos del Mercado.
///
/// - "Me pidieron": lo que piden los interesados en tus avisos. Elegís
///   "Lo subo yo", "Se presenta al escriturar" o "No por ahora", y podés
///   dejar de compartir cuando quieras.
/// - "Pedí yo": lo que pediste vos y en qué está.
class PedidosDocumentosScreen extends StatefulWidget {
  /// 0 = "Me pidieron", 1 = "Pedí yo".
  final int pestana;

  const PedidosDocumentosScreen({super.key, this.pestana = 0});

  @override
  State<PedidosDocumentosScreen> createState() =>
      _PedidosDocumentosScreenState();
}

class _PedidosDocumentosScreenState extends State<PedidosDocumentosScreen> {
  final PedidoDocumentoService _servicio = PedidoDocumentoService();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  late Future<List<PedidoDocumento>> _recibidos;
  late Future<List<PedidoDocumento>> _mios;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _recibidos = _servicio.pedidosRecibidos(_uid);
    _mios = _servicio.misPedidos(_uid);
  }

  void _recargar() => setState(_cargar);

  Future<void> _hacer(Future<void> Function() accion, String listo) async {
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await accion();
      mensajero.showSnackBar(SnackBar(content: Text(listo)));
    } catch (e) {
      mensajero.showSnackBar(
          SnackBar(content: Text(mensajeDeError('No se pudo guardar', e))));
    }
    if (mounted) _recargar();
  }

  /// MERC-MAPA: comparte el punto que está marcado en el campo.
  Future<void> _compartirUbicacion(PedidoDocumento p) async {
    final mensajero = ScaffoldMessenger.of(context);
    final campo = await ActivoAgroServiceV2().obtenerActivoPorId(p.campoId);
    final u = campo?.ubicacion;
    if (u == null || !u.tieneCoordenadas) {
      mensajero.showSnackBar(const SnackBar(
          content: Text('Primero marcá el campo en el mapa: Editar campo '
              '→ "Marcar en el mapa".')));
      return;
    }
    await _hacer(
      () => _servicio.compartirUbicacion(
          p: p, usuarioId: _uid, lat: u.latitud, lng: u.longitud),
      'Listo: ${p.interesadoNombre} ya ve la ubicación exacta.',
    );
  }

  Future<bool> _confirmar(String titulo, String texto) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Volver')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Sí')),
        ],
      ),
    );
    return si == true;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.pestana.clamp(0, 1),
      child: Scaffold(
        backgroundColor: AgroTema.crema,
        appBar: BarraCampo(
          title: const Text('Documentos pedidos'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'Me pidieron'), Tab(text: 'Pedí yo')],
          ),
        ),
        body: TabBarView(
          children: [
            _lista(_recibidos, recibidos: true),
            _lista(_mios, recibidos: false),
          ],
        ),
      ),
    );
  }

  Widget _lista(Future<List<PedidoDocumento>> futuro,
      {required bool recibidos}) {
    return FutureBuilder<List<PedidoDocumento>>(
      future: futuro,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return const EstadoVacio(
              icono: Icons.wifi_off,
              texto: 'No se pudieron cargar los pedidos (¿hay señal?).');
        }
        final lista = snap.data ?? const [];
        if (lista.isEmpty) {
          return EstadoVacio(
            icono: Icons.folder_open,
            texto: recibidos
                ? 'Nadie te pidió documentos todavía.'
                : 'No pediste documentos todavía. Los pedís desde la ficha '
                    'de un campo del Mercado.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _recargar(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final p in lista)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: recibidos ? _tarjetaRecibido(p) : _tarjetaMio(p),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _encabezado(PedidoDocumento p, String linea, String estado,
      {required bool resaltar}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconoCirculo(Icons.description_outlined,
            color: resaltar ? AgroTema.terracota : AgroTema.azul, tamano: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.nombreDocumento,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AgroTema.pizarra)),
              Text(linea,
                  style: const TextStyle(
                      fontSize: 14, color: AgroTema.pizarraSuave)),
              const SizedBox(height: 4),
              Text(estado,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: resaltar ? AgroTema.terracota : AgroTema.verde)),
            ],
          ),
        ),
      ],
    );
  }

  /// Lo que pidieron en mis avisos.
  Widget _tarjetaRecibido(PedidoDocumento p) {
    final puedeSubir = p.estado == EstadoPedidoDocumento.pedido ||
        p.estado == EstadoPedidoDocumento.alEscriturar;
    return TarjetaBlanca(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _encabezado(
              p,
              '${p.interesadoNombre} · ${p.nombreCampo} · '
              '${fechaCorta(p.fechaCreacion)}',
              p.textoParaResponsable,
              resaltar: p.pendiente,
            ),
            if (puedeSubir && p.esUbicacion) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.place_outlined),
                label: const Text('Compartir la ubicación exacta'),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                onPressed: () => _compartirUbicacion(p),
              ),
              const Text(
                'Le mostramos el punto marcado en el mapa. Lo ve solo esta '
                'persona y podés dejar de compartirlo.',
                style: TextStyle(fontSize: 12, color: AgroTema.pizarraSuave),
              ),
            ],
            if (puedeSubir && !p.esUbicacion) ...[
              const SizedBox(height: 12),
              AdjuntarArchivoBoton(
                texto: 'Lo subo yo (PDF o foto)',
                subir: (nombre, bytes, tipo) => _servicio.compartir(
                  p: p,
                  usuarioId: _uid,
                  nombreArchivo: nombre,
                  bytes: bytes,
                  contentType: tipo,
                ),
                alSubir: (_) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          'Listo: ${p.interesadoNombre} ya puede verlo. '
                          'Solo lo ve esa persona.')));
                  _recargar();
                },
              ),
              const Text(
                'Lo ve solo esta persona. Podés dejar de compartirlo '
                'cuando quieras.',
                style: TextStyle(fontSize: 12, color: AgroTema.pizarraSuave),
              ),
            ],
            if (p.pendiente) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event_note, size: 18),
                    label: const Text('Se presenta al escriturar'),
                    onPressed: () => _hacer(
                      () => _servicio.responder(
                          p: p,
                          usuarioId: _uid,
                          estado: EstadoPedidoDocumento.alEscriturar),
                      'Listo: le avisamos que se presenta al escriturar.',
                    ),
                  ),
                  TextButton(
                    child: const Text('No por ahora'),
                    onPressed: () => _hacer(
                      () => _servicio.responder(
                          p: p,
                          usuarioId: _uid,
                          estado: EstadoPedidoDocumento.rechazado),
                      'Listo: le avisamos "No por ahora".',
                    ),
                  ),
                ],
              ),
            ],
            if (p.estado == EstadoPedidoDocumento.compartido) ...[
              const SizedBox(height: 8),
              if (p.archivoRuta != null)
                VerArchivoBoton(ruta: p.archivoRuta!, texto: 'Ver lo que compartí'),
              if (p.tienePunto)
                VerPuntoBoton(
                    lat: p.puntoLat!,
                    lng: p.puntoLng!,
                    texto: 'Ver lo que compartí'),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.block, size: 18,
                      color: AgroTema.rojo),
                  label: const Text('Dejar de compartir',
                      style: TextStyle(color: AgroTema.rojo)),
                  onPressed: () async {
                    final si = await _confirmar(
                        'Dejar de compartir',
                        '${p.interesadoNombre} ya no va a poder abrir '
                            '"${p.nombreDocumento}". Queda registrado.');
                    if (!si) return;
                    await _hacer(
                      () => _servicio.dejarDeCompartir(p: p, usuarioId: _uid),
                      'Listo: ya no está compartido.',
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Lo que pedí yo.
  Widget _tarjetaMio(PedidoDocumento p) {
    return TarjetaBlanca(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _encabezado(
              p,
              '${p.nombreCampo} · ${fechaCorta(p.fechaCreacion)}',
              p.textoParaInteresado,
              resaltar: p.estado == EstadoPedidoDocumento.compartido,
            ),
            if (p.estado == EstadoPedidoDocumento.compartido &&
                p.archivoRuta != null) ...[
              const SizedBox(height: 8),
              VerArchivoBoton(ruta: p.archivoRuta!, texto: 'Ver documento'),
            ],
            if (p.estado == EstadoPedidoDocumento.compartido &&
                p.tienePunto) ...[
              const SizedBox(height: 8),
              VerPuntoBoton(lat: p.puntoLat!, lng: p.puntoLng!),
            ],
            if (p.pendiente)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  child: const Text('Cancelar pedido'),
                  onPressed: () => _hacer(
                    () => _servicio.cancelar(p),
                    'Pedido cancelado.',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
