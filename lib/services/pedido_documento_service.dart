import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../core/audit/audit_type.dart';
import '../core/audit/audit_service.dart';
import '../models/activos/activo_publico_model.dart';
import '../models/pedido_documento_model.dart';
import 'documento_archivo_service.dart';

/// MERC-3C (01/12/2026), parte K: pedidos de documentos del Mercado.
///
/// - El interesado pide un documento que el aviso declara "a pedido".
/// - Quien atiende el aviso responde: lo sube (solo lo ve ese interesado),
///   "se presenta al escriturar" o "no por ahora"; y puede dejar de
///   compartirlo cuando quiera.
///
/// Las reglas de Firebase (firestore.rules y storage.rules) vuelven a
/// revisar todo. No se copian datos del expediente: el archivo se sube
/// en ese momento, para esa persona.
class PedidoDocumentoService {
  static const coleccion = 'pedidos_documento';

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final AuditService _auditoria = AuditService();

  PedidoDocumentoService({FirebaseFirestore? db, FirebaseStorage? storage})
      : _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  /// Ruta del archivo compartido (carpeta propia de cada pedido).
  static String rutaArchivo(String pedidoId, String nombreArchivo,
      {DateTime? ahora}) {
    final marca = (ahora ?? DateTime.now()).millisecondsSinceEpoch;
    return '$coleccion/$pedidoId/'
        '${marca}_${DocumentoArchivoService.limpiarNombre(nombreArchivo)}';
  }

  List<PedidoDocumento> _ordenar(QuerySnapshot<Map<String, dynamic>> q) {
    final lista = [
      for (final d in q.docs) PedidoDocumento.fromMap(d.data(), d.id),
    ];
    // Primero los que esperan respuesta; después, los más nuevos.
    lista.sort((a, b) {
      if (a.pendiente != b.pendiente) return a.pendiente ? -1 : 1;
      return b.fechaCreacion.compareTo(a.fechaCreacion);
    });
    return lista;
  }

  // =====================================================
  // INTERESADO
  // =====================================================

  Future<void> pedir({
    required ActivoPublico campo,
    required String documento,
    required String interesadoId,
    required String interesadoNombre,
  }) async {
    final pedido = PedidoDocumento(
      pedidoId: '',
      campoId: campo.activoId,
      nombreCampo: campo.nombre,
      documento: documento,
      interesadoId: interesadoId,
      interesadoNombre: interesadoNombre,
      responsableId: campo.propietarioId,
      estado: EstadoPedidoDocumento.pedido,
      fechaCreacion: DateTime.now(),
    );
    await _db.collection(coleccion).add(pedido.toMapNuevo());
  }

  /// Los pedidos que hizo el usuario (de todos los campos o de uno).
  Future<List<PedidoDocumento>> misPedidos(String uid,
      {String? campoId}) async {
    Query<Map<String, dynamic>> q =
        _db.collection(coleccion).where('interesadoId', isEqualTo: uid);
    if (campoId != null) q = q.where('campoId', isEqualTo: campoId);
    return _ordenar(await q.get());
  }

  Future<void> cancelar(PedidoDocumento p) async {
    await _db
        .collection(coleccion)
        .doc(p.pedidoId)
        .update({'estado': EstadoPedidoDocumento.cancelado});
  }

  // =====================================================
  // QUIEN ATIENDE EL AVISO (dueño o broker)
  // =====================================================

  Future<List<PedidoDocumento>> pedidosRecibidos(String uid) async {
    final q = await _db
        .collection(coleccion)
        .where('responsableId', isEqualTo: uid)
        .get();
    return _ordenar(q);
  }

  /// "Lo subo yo": primero se sube el archivo a la carpeta del pedido y
  /// después el pedido pasa a "compartido".
  Future<String> compartir({
    required PedidoDocumento p,
    required String usuarioId,
    required String nombreArchivo,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final error = DocumentoArchivoService.validar(
        contentType: contentType, tamanioBytes: bytes.length);
    if (error != null) throw ArgumentError(error);

    final ruta = rutaArchivo(p.pedidoId, nombreArchivo);
    await _storage
        .ref(ruta)
        .putData(bytes, SettableMetadata(contentType: contentType));

    await _db.collection(coleccion).doc(p.pedidoId).update({
      'estado': EstadoPedidoDocumento.compartido,
      'archivoRuta': ruta,
      'fechaRespuesta': Timestamp.now(),
    });
    await _registrar(p, usuarioId, 'compartir_documento',
        EstadoPedidoDocumento.compartido);
    return ruta;
  }

  /// MERC-MAPA: comparte el punto exacto del campo (solo para el pedido
  /// de "Ubicación exacta").
  Future<void> compartirUbicacion({
    required PedidoDocumento p,
    required String usuarioId,
    required double lat,
    required double lng,
  }) async {
    await _db.collection(coleccion).doc(p.pedidoId).update({
      'estado': EstadoPedidoDocumento.compartido,
      'punto': {'lat': lat, 'lng': lng},
      'fechaRespuesta': Timestamp.now(),
    });
    await _registrar(p, usuarioId, 'compartir_ubicacion',
        EstadoPedidoDocumento.compartido);
  }

  /// "Se presenta al escriturar" o "No por ahora".
  Future<void> responder({
    required PedidoDocumento p,
    required String usuarioId,
    required String estado,
  }) async {
    if (estado != EstadoPedidoDocumento.alEscriturar &&
        estado != EstadoPedidoDocumento.rechazado) {
      throw ArgumentError('Respuesta no válida');
    }
    await _db.collection(coleccion).doc(p.pedidoId).update({
      'estado': estado,
      'fechaRespuesta': Timestamp.now(),
    });
    await _registrar(p, usuarioId, 'responder_pedido_documento', estado);
  }

  /// Deja de compartir: el interesado ya no puede abrir el archivo (queda
  /// guardado como registro).
  Future<void> dejarDeCompartir({
    required PedidoDocumento p,
    required String usuarioId,
  }) async {
    await _db.collection(coleccion).doc(p.pedidoId).update({
      'estado': EstadoPedidoDocumento.revocado,
      'fechaRespuesta': Timestamp.now(),
      // MERC-MAPA: el punto se borra (el interesado ya no lo ve).
      if (p.tienePunto) 'punto': FieldValue.delete(),
    });
    await _registrar(p, usuarioId, 'dejar_de_compartir_documento',
        EstadoPedidoDocumento.revocado);
  }

  /// Registro interno de quién compartió qué y cuándo (si la auditoría no
  /// se puede escribir, el pedido igual queda con su estado y fecha).
  Future<void> _registrar(PedidoDocumento p, String usuarioId, String accion,
      String estadoNuevo) async {
    try {
      await _auditoria.registrar(
        activoId: p.campoId,
        usuarioId: usuarioId,
        tipo: AuditType.modificacion,
        modulo: 'mercado',
        accion: accion,
        elementoAfectado: p.pedidoId,
        estadoAnterior: p.estado,
        estadoNuevo: estadoNuevo,
        referencia: p.campoId,
        datos: {
          'documento': p.documento,
          'interesadoId': p.interesadoId,
        },
      );
    } catch (_) {}
  }
}
