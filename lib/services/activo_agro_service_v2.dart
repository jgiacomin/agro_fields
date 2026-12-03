import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/audit/audit_service.dart';
import '../core/utils/guardado_offline.dart';
import '../core/audit/audit_type.dart';
import 'dart:convert';

import 'package:agro_fields/models/activos/relacion_juridica_model.dart';
import '../models/activos/activo_agro_model_v2.dart';
import '../models/activos/activo_publico_model.dart';
import '../models/pedido_documento_model.dart';
import '../models/activos/suelo_activo_model.dart';
import '../models/activos/confianza_activo_model.dart';
import '../models/activos/evaluacion_confianza_model.dart';
import '../models/activos/historial_activo_model.dart';
import '../models/activos/estado_activo.dart';
import '../models/activos/evidencia_model.dart'; 
import '../models/activos/modulo_produccion_model.dart';
import '../models/activos/ciclo_productivo_model.dart';
import '../models/activos/documentacion_activo_model.dart';
import '../models/activos/economia_activo_model.dart';
import '../models/activos/derecho_activo_model.dart';
import '../models/activos/evento_afectacion_model.dart';
import '../models/activos/disponibilidad_recepcion_model.dart';
import '../models/activos/plan_emergencia_model.dart';
import 'evidencia_service.dart';
import 'confianza_activo_service.dart';

class ActivoAgroServiceV2 {

  final FirebaseFirestore _db =
      FirebaseFirestore.instance;


  final String coleccion =
      'activos_agro';

  // Resumen publico: lo unico que lee el marketplace.
  final String coleccionPublica =
      'activos_publicos';

final ConfianzaActivoService _confianzaService =
      ConfianzaActivoService();

      final AuditService _auditService =
      AuditService();

    final EvidenciaService _evidenciaService =
     EvidenciaService();
// =====================================================
// GENERAR EVENTO DE HISTORIAL
// =====================================================

HistorialActivo _crearEventoHistorial({
  required String tipoEvento,
  required String descripcion,
  required String usuarioId,
  required String moduloOrigen,
}) {

  return HistorialActivo(

    eventoId:
    DateTime.now()
        .millisecondsSinceEpoch
        .toString(),

    tipoEvento:
    tipoEvento,

    descripcion:
    descripcion,

    usuarioId:
    usuarioId,

    moduloOrigen:
    moduloOrigen,

    fecha:
    DateTime.now(),

  );

}

// =====================================================
// CREAR ACTIVO
// =====================================================

Future<String> crearActivo(
  ActivoAgroV2 activo,
) async {

  final hashSeguro =
      base64Url.encode(
        utf8.encode(activo.hashActivo),
      );

  final hashRef = _db
      .collection('hashes_activos')
      .doc(hashSeguro);

  final doc = _db
      .collection(coleccion)
      .doc(activo.activoId);

  final produccionesNormalizadas =
      activo.producciones.map((modulo) {

    final moduloId =
        modulo.id ?? _db.collection(coleccion).doc().id;

    return modulo.copyWith(
      id: moduloId,
      activoAgroId:
          modulo.activoAgroId ?? activo.activoId,
    );

  })
  .toList();

  final historialInicial = _crearEventoHistorial(

    tipoEvento:
    'creacion_activo',

    descripcion:
    'Creación inicial del Activo Agro',

    usuarioId:
    activo.creadorId,

    moduloOrigen:
    'activo',

  );

  final activoConHistorial = activo.copyWith(
    producciones: produccionesNormalizadas,
    historial: [
      ...activo.historial,
      historialInicial,
    ],
  );

  await _db.runTransaction((transaction) async {

    final hashSnapshot =
        await transaction.get(hashRef);

    if (hashSnapshot.exists) {

      throw Exception(
        'Ya existe un activo similar registrado',
      );

    }

    transaction.set(
      hashRef,
      {
        'creadoPor': activo.creadorId,
        'fecha': FieldValue.serverTimestamp(),
      },
    );

    transaction.set(
      doc,
      activoConHistorial.toMap(),
    );
  });

  await _auditService.registrar(
    activoId: activo.activoId,
    usuarioId: activo.creadorId,
    tipo: AuditType.creacion,
    modulo: 'activo',
    accion: 'crear_activo',
    elementoAfectado: activo.activoId,
    referencia: doc.id,
    datos: {
      'nombre': activo.nombre,
      'tipoActivo': activo.tipoActivo.name,
      'hashActivo': activo.hashActivo,
      'modeloVersion': ActivoAgroV2.modeloVersion,
    },
  );

  return doc.id;

}

// =====================================================
// OBTENER ACTIVO POR ID
// =====================================================

Future<ActivoAgroV2?> obtenerActivoPorId(
    String id,
) async {

  final snapshot =
      await _db
          .collection(coleccion)
          .doc(id)
          .get();

  if(!snapshot.exists){

    return null;

  }

  return ActivoAgroV2.fromMap(
    snapshot.data()!,
    snapshot.id,
  );

}

// =====================================================
// OBTENER TODOS LOS ACTIVOS
// =====================================================

Future<List<ActivoAgroV2>> obtenerActivos() async {

  final snapshot =
      await _db
          .collection(coleccion)
          .get();

  return snapshot.docs
      .map(

        (doc)=>

        ActivoAgroV2.fromMap(
          doc.data(),
          doc.id,
        ),

  )
      .toList();

}

// =====================================================
// ACTIVOS PUBLICADOS (MARKETPLACE)
// Lee solo el resumen publico aprobado, nunca el expediente.
// =====================================================

Future<List<ActivoPublico>> obtenerActivosPublicados() async {

  final snapshot =
      await _db
          .collection(coleccionPublica)
          .where(
            'estadoPublicacion',
            isEqualTo: 'publicado',
          )
          .where(
            'visible',
            isEqualTo: true,
          )
          .get();

  return snapshot.docs
      .map(
        (doc) => ActivoPublico.fromMap(
          doc.data(),
          doc.id,
        ),
      )
      .toList();

}

// =====================================================
// ACTIVOS DEL PROPIETARIO
// =====================================================

Future<List<ActivoAgroV2>> buscarPorPropietario(
    String propietarioId,
) async {

  final snapshot =
      await _db
          .collection(coleccion)
          .where(
            'propietarioId',
            isEqualTo: propietarioId,
          )
          .get();

  return snapshot.docs
      .map(

        (doc)=>

        ActivoAgroV2.fromMap(
          doc.data(),
          doc.id,
        ),

  )
      .toList();

}

// =====================================================
// ACTIVOS PUBLICADOS POR INTERMEDIARIO
// =====================================================

Future<List<ActivoAgroV2>> buscarPorPublicador(
    String publicadorId,
) async {

  final snapshot =
      await _db
          .collection(coleccion)
          .where(
            'publicadorId',
            isEqualTo: publicadorId,
          )
          .get();

  return snapshot.docs
      .map(

        (doc)=>

        ActivoAgroV2.fromMap(
          doc.data(),
          doc.id,
        ),

  )
      .toList();
}

/// GAP-EDITAR-01 (26/11/2026): "Editar campo": guarda los datos básicos
/// (nombre, descripción, provincia, localidad, hectáreas y dueño
/// declarado). Edición simple: NO cambia la identidad del campo (el hash
/// queda igual) ni llena el historial; deja un registro interno mínimo en
/// la auditoría (quién, cuándo y qué cambió). El aviso del Mercado no
/// cambia solo: se actualiza al volver a publicar.
Future<void> actualizarDatosCampo({
  required ActivoAgroV2 activo,
  required String usuarioId,
  required String nombre,
  required String descripcion,
  required String provincia,
  required String localidad,
  required double superficie,
  String? duenoDeclarado,
  // AF-146: "¿Cómo están las hectáreas?" (null = no se toca).
  double? haLimpias,
  double? haAgricolas,
  double? haGanaderas,
  double? haMonte,
}) async {
  final u = activo.ubicacion;
  final cambios = <String, Object?>{};
  final antes = <String, Object?>{};
  void anotar(String clave, Object? viejo, Object? nuevo) {
    if (viejo != nuevo) {
      cambios[clave] = nuevo;
      antes[clave] = viejo;
    }
  }

  anotar('nombre', activo.nombre, nombre);
  anotar('descripcion', activo.descripcion, descripcion);
  anotar('ubicacion.provincia', u.provincia, provincia);
  anotar('ubicacion.localidad', u.localidad, localidad);
  anotar('ubicacion.superficie', u.superficie, superficie);
  if (haLimpias != null) anotar('ubicacion.haLimpias', u.haLimpias, haLimpias);
  if (haAgricolas != null) {
    anotar('ubicacion.haAgricolas', u.haAgricolas, haAgricolas);
  }
  if (haGanaderas != null) {
    anotar('ubicacion.haGanaderas', u.haGanaderas, haGanaderas);
  }
  if (haMonte != null) anotar('ubicacion.haMonte', u.haMonte, haMonte);
  if (activo.sinDueno) {
    anotar('duenoDeclarado', activo.duenoDeclarado, duenoDeclarado);
  }
  if (cambios.isEmpty) return;

  await _db.collection(coleccion).doc(activo.activoId).update({
    ...cambios,
    'ultimaActualizacion': Timestamp.now(),
  });

  await _auditService.registrar(
    activoId: activo.activoId,
    usuarioId: usuarioId,
    tipo: AuditType.modificacion,
    modulo: 'activo',
    accion: 'editar_datos_campo',
    elementoAfectado: activo.activoId,
    referencia: activo.activoId,
    datos: {'antes': antes, 'despues': cambios},
  );
}

/// INICIO-BOTONES (27/11/2026), paso 2 de GAP-EDITAR-01: "Guardar" en
/// "Editar campo" también guarda la operación y el precio en el expediente
/// (Inicio y "Mis campos" lo muestran al instante). El aviso público del
/// Mercado no se toca acá: se actualiza al volver a publicar.
Future<void> guardarOfertas({
  required ActivoAgroV2 activo,
  required List<OfertaMercado> ofertas,
  required String usuarioId,
}) async {
  if (ofertas.isEmpty) return;
  final antes = activo.economia.ofertas.map((o) => o.toMap()).toList();
  final despues = ofertas.map((o) => o.toMap()).toList();
  final economia = EconomiaActivo.fromMap({
    ...activo.economia.toMap(),
    'ofertas': despues,
    'tipoOperacion': ofertas.first.operacion,
    'valorSolicitado': ofertas.first.precio ?? 0,
    'moneda': ofertas.first.moneda,
    'fechaActualizacion': DateTime.now(),
  });

  await _db.collection(coleccion).doc(activo.activoId).update({
    'economia': economia.toMap(),
    'ultimaActualizacion': Timestamp.now(),
  });

  await _auditService.registrar(
    activoId: activo.activoId,
    usuarioId: usuarioId,
    tipo: AuditType.modificacion,
    modulo: 'economia',
    accion: 'guardar_ofertas',
    elementoAfectado: activo.activoId,
    referencia: activo.activoId,
    datos: {'antes': antes, 'despues': despues},
  );
}

/// GAP-BROKER-01 (26/11/2026): los campos del usuario: los que es dueño
/// y los que cargó (por ejemplo, como broker para un cliente), sin repetir.
Future<List<ActivoAgroV2>> buscarMisCampos(String uid) async {
  final propios = await buscarPorPropietario(uid);
  final cargados = await buscarPorPublicador(uid);
  final ids = propios.map((a) => a.activoId).toSet();
  return [
    ...propios,
    ...cargados.where((a) => !ids.contains(a.activoId)),
  ];
}

// =====================================================
// PUBLICAR ACTIVO
// =====================================================

/// GAP-MERC-01 Parte A (24/11/2026): [ofertas] es lo que el dueño ofrece
/// (operación y precio). Se guarda en la Economía del expediente y se copia
/// al resumen público. Sin ofertas se publica como antes.
/// GAP-MERC-01 Parte B: [fotos] son las rutas de las fotos públicas (la
/// primera es la portada). Si no vienen, se conservan las que ya tenía.
/// PUB-DIRECTO (27/11/2026): con [directo] (admin o usuario habilitado)
/// el aviso queda publicado al instante, sin revisión. [usuarioId] es quien
/// hace el cambio (queda en el aviso como último cambio).
/// MERC-3C (01/12/2026): [documentos] es lo que declara el aviso ("a
/// pedido" o "sin información"). Si no viene, se conserva lo que tenía.
/// MERC-3D: [condiciones] y [mejoras] del aviso, igual.
/// AF-169: [situacionTitulo] del aviso, igual ('' = sin informar).
Future<void> publicarActivo(
  String activoId, {
  List<OfertaMercado>? ofertas,
  List<String>? fotos,
  Map<String, String>? documentos,
  List<String>? condiciones,
  List<String>? mejoras,
  String? situacionTitulo,
  bool? mapaExacto,
  List<String>? actividades,
  bool directo = false,
  String usuarioId = '',
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // EVALUAR CONFIANZA Y MADUREZ ANTES DE PUBLICAR
  // =====================================================

  await evaluarActivo(activoId);

  final activoEvaluado =
      await obtenerActivoPorId(activoId);

  if (activoEvaluado == null) {
    throw Exception(
      'No se pudo recuperar el activo evaluado',
    );
  }

  // =====================================================
  // EVENTO DE HISTORIAL — PUBLICAR ACTIVO
  // =====================================================

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'publicacion_activo',
    descripcion:
        'El Activo Agro fue enviado a revisión para publicarse',
    usuarioId:
        activoEvaluado.publicadorId,
    moduloOrigen:
        'activo',
  );

  // =====================================================
  // PUBLICAR ACTIVO — PEDIR REVISION
  // El expediente queda privado (visible: false) y se arma el
  // resumen publico como pendiente. Solo el administrador lo
  // aprueba (estadoPublicacion 'publicado' y visible true).
  // =====================================================

  // GAP-MERC-01: la primera oferta también llena los campos de siempre
  // (operación, precio y moneda) para no romper lo que ya los usa.
  final economia = ofertas == null || ofertas.isEmpty
      ? activoEvaluado.economia
      : EconomiaActivo.fromMap({
          ...activoEvaluado.economia.toMap(),
          'ofertas': ofertas.map((o) => o.toMap()).toList(),
          'tipoOperacion': ofertas.first.operacion,
          'valorSolicitado': ofertas.first.precio ?? 0,
          'moneda': ofertas.first.moneda,
          'fechaActualizacion': DateTime.now(),
        });

  final activoActualizado =
      activoEvaluado.copyWith(
    economia:
        economia,
    estado:
        directo ? EstadoActivo.publicado : EstadoActivo.pendienteRevision,
    estadoPublicacion:
        directo ? 'publicado' : 'pendienteRevision',
    visible:
        directo,
    historial: [
      ...activoEvaluado.historial,
      evento,
    ],
  );

  // GAP-MERC-01 Parte B: fotos de la publicación (las nuevas o las que
  // ya tenía el resumen).
  // PUB-DIRECTO: el aviso anterior (fotos y precio de antes).
  Map<String, dynamic>? datosAnteriores;
  try {
    final anterior =
        await _db.collection(coleccionPublica).doc(activoId).get();
    datosAnteriores = anterior.data();
  } catch (_) {
    datosAnteriores = null;
  }

  var fotosResumen = fotos;
  if (fotosResumen == null) {
    final guardadas = datosAnteriores?['fotos'];
    fotosResumen =
        guardadas is List ? guardadas.whereType<String>().toList() : const [];
  }

  // MERC-3C: documentos declarados (los nuevos o los que ya tenía).
  final documentosResumen = documentos ??
      DocumentoMercado.leer(datosAnteriores?['documentos']);
  // MERC-3D: marcas y mejoras (las nuevas o las que ya tenía).
  final condicionesResumen = condiciones ??
      AvisoExtras.leer(
          datosAnteriores?['condiciones'], AvisoExtras.condiciones);
  final mejorasResumen = mejoras ??
      AvisoExtras.leer(datosAnteriores?['mejoras'], AvisoExtras.mejoras);
  // AF-169: situación del título (la nueva o la que ya tenía).
  final tituloResumen = situacionTitulo ??
      AvisoExtras.leerTitulo(datosAnteriores?['situacionTitulo']);
  // MERC-MAPA: zona aproximada salvo que se elija la ubicación exacta.
  final mapaAnterior = datosAnteriores?['mapa'];
  final mapaExactoResumen = mapaExacto ??
      (mapaAnterior is Map && mapaAnterior['exacta'] == true);

  final resumen =
      ActivoPublico.desdeActivo(activoActualizado,
          fotos: fotosResumen,
          documentos: documentosResumen,
          condiciones: condicionesResumen,
          mejoras: mejorasResumen,
          situacionTitulo: tituloResumen,
          mapaExacto: mapaExactoResumen,
          actividades: actividades,
          directo: directo,
          bajoDePrecio: _bajoDePrecio(datosAnteriores, economia.ofertas),
          ultimoCambioPor: usuarioId);

  final batch = _db.batch();

  batch.update(
    _db.collection(coleccion).doc(activoId),
    activoActualizado.toMap(),
  );

  batch.set(
    _db.collection(coleccionPublica).doc(activoId),
    resumen.toMap(),
  );

  await batch.commit();

  // =====================================================
  // AUDITORIA — PUBLICAR ACTIVO
  // =====================================================

  await _auditService.registrar(
    activoId: activoId,
    // AF-158: quien hizo el cambio (antes quedaba siempre el publicador).
    usuarioId:
        usuarioId.isNotEmpty ? usuarioId : activoEvaluado.publicadorId,
    tipo:
        AuditType.publicacion,
    modulo:
        'activo',
    accion:
        'publicar_activo',
    elementoAfectado:
        activoId,
    estadoAnterior:
        activoEvaluado.estadoPublicacion,
    estadoNuevo:
        directo ? 'publicado' : 'pendienteRevision',
    referencia:
        activoId,
  );
}

/// PUB-DIRECTO: ¿el precio nuevo es más bajo que el del aviso anterior?
/// Se compara la misma operación (venta con venta, alquiler con alquiler).
/// Si subió, se apaga; si no cambió, queda como estaba.
bool _bajoDePrecio(
    Map<String, dynamic>? anterior, List<OfertaMercado> nuevas) {
  if (anterior == null || nuevas.isEmpty) return false;
  final antes = OfertaMercado.listaDesde(anterior['ofertas']);
  final seguia = anterior['bajoDePrecio'] == true;
  var bajo = false;
  var subio = false;
  for (final n in nuevas) {
    if (n.precio == null) continue;
    for (final a in antes) {
      if (a.operacion != n.operacion || a.precio == null) continue;
      if (a.moneda != n.moneda) continue;
      if (n.precio! < a.precio!) bajo = true;
      if (n.precio! > a.precio!) subio = true;
    }
  }
  if (bajo) return true;
  if (subio) return false;
  return seguia;
}

// =====================================================
// PAUSAR ACTIVO
// =====================================================

Future<void> pausarActivo(
  String activoId,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'pausa_activo',
    descripcion:
        'El Activo Agro fue pausado',
    usuarioId:
        activo.publicadorId,
    moduloOrigen:
        'activo',
  );

  final activoActualizado =
      activo.copyWith(
    estado:
        EstadoActivo.pausado,
    estadoPublicacion:
        'pausado',
    visible:
        false,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  // Si ya tiene resumen publico, tambien se pausa y deja de verse.
  final resumenRef =
      _db.collection(coleccionPublica).doc(activoId);

  final resumenDoc = await resumenRef.get();

  final batch = _db.batch();

  batch.update(
    _db.collection(coleccion).doc(activoId),
    activoActualizado.toMap(),
  );

  if (resumenDoc.exists) {
    batch.update(
      resumenRef,
      {
        'estadoPublicacion': 'pausado',
        'visible': false,
        'ultimaActualizacion': Timestamp.now(),
      },
    );
  }

  await batch.commit();

  // =====================================================
  // AUDITORIA — PAUSAR ACTIVO
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.publicadorId,
    tipo:
        AuditType.pausa,
    modulo:
        'activo',
    accion:
        'pausar_activo',
    elementoAfectado:
        activoId,
    estadoAnterior:
        activo.estadoPublicacion,
    estadoNuevo:
        'pausado',
    referencia:
        activoId,
  );
}

// =====================================================
// ACTUALIZAR ACTIVO COMPLETO
// =====================================================

Future<void> actualizarActivo(
  ActivoAgroV2 activo,
) async {

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_activo',
    descripcion:
        'Actualización general del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'activo',
  );

  final activoActualizado =
      activo.copyWith(
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activo.activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — ACTUALIZAR ACTIVO COMPLETO
  // =====================================================

  await _auditService.registrar(
    activoId:
        activo.activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'activo',
    accion:
        'actualizar_activo',
    elementoAfectado:
        activo.activoId,
    referencia:
        activo.activoId,
  );
}

// =====================================================
// REGISTRAR DERECHO / CARGA JURIDICA
// =====================================================

Future<void> registrarDerechoActivo(
  String activoId,
  DerechoActivo derecho, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // VALIDAR VINCULO DEL DERECHO CON EL ACTIVO
  // =====================================================

  if (derecho.activoAgroId != activoId) {
    throw ArgumentError(
      'El DerechoActivo no corresponde al activo indicado.',
    );
  }

  // =====================================================
  // EVITAR DUPLICACIÓN DEL DERECHO
  // =====================================================

  final existeDerecho =
      activo.derechos.any(
    (item) =>
        item.derechoId ==
        derecho.derechoId,
  );

  if (existeDerecho) {
    throw Exception(
      'El DerechoActivo ya está registrado en el activo.',
    );
  }

  // =====================================================
  // EVIDENCIA OPCIONAL — DERECHO ACTIVO
  // =====================================================

  String? evidenciaId;

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    evidenciaId =
        await _evidenciaService.crearEvidencia(
      evidencia: evidencia,
      usuarioId: activo.creadorId,
    );
  }

  // =====================================================
  // HISTORIAL — DERECHO ACTIVO
  // =====================================================

  final eventoId =
      DateTime.now()
          .millisecondsSinceEpoch
          .toString();

  final evento = HistorialActivo(
    eventoId:
        eventoId,
    tipoEvento:
        'registro_derecho_activo',
    descripcion:
        'Registro de un derecho o carga jurídica asociada al Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'derecho',
    fecha:
        DateTime.now(),
    entidadRelacionada:
        'DerechoActivo',
    referenciaId:
        derecho.derechoId,
    datosEvento: {
      'derechoId':
          derecho.derechoId,
      'tipoDerecho':
          derecho.tipoDerecho,
      'tipoObjeto':
          derecho.tipoObjeto,
      'descripcionObjeto':
          derecho.descripcionObjeto,
      'tipoInstrumento':
          derecho.tipoInstrumento,
      'identificadorInstrumento':
          derecho.identificadorInstrumento,
      'estado':
          derecho.estado,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — DERECHO ACTIVO
  // =====================================================

  final derechosActualizados =
      <DerechoActivo>[
    ...activo.derechos,
    derecho,
  ];

  final activoActualizado =
      activo.copyWith(
    derechos:
        derechosActualizados,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — DERECHO ACTIVO
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'derecho',
    accion:
        'registrar_derecho_activo',
    elementoAfectado:
        derecho.derechoId,
    referencia:
        activoId,
    estadoAnterior:
        'sin_derecho_registrado',
    estadoNuevo:
        derecho.estado,
    datos: {
      'derechoId':
          derecho.derechoId,
      'tipoDerecho':
          derecho.tipoDerecho,
      'tipoObjeto':
          derecho.tipoObjeto,
      'descripcionObjeto':
          derecho.descripcionObjeto,
      'tipoInstrumento':
          derecho.tipoInstrumento,
      'identificadorInstrumento':
          derecho.identificadorInstrumento,
      'estado':
          derecho.estado,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );
}

// =====================================================
// REGISTRAR RELACIÓN JURIDICA / OBLIGACIÓN
// =====================================================

Future<void> registrarRelacionJuridica(
  String activoId,
  RelacionJuridica relacion, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // VALIDAR VINCULO DE LA RELACIÓN CON EL ACTIVO
  // =====================================================

  final derechoExiste =
      activo.derechos.any(
    (derecho) =>
        derecho.derechoId == relacion.derechoId,
  );

  if (!derechoExiste) {
    throw ArgumentError(
      'La relación jurídica referencia un derecho que no existe en el activo.',
    );
  }

  // =====================================================
  // EVITAR DUPLICADOS — RELACIÓN JURÍDICA
  // =====================================================

  final relacionDuplicada =
      activo.relacionesJuridicas.any(
    (relacionExistente) =>
        relacionExistente.relacionId ==
        relacion.relacionId,
  );

  if (relacionDuplicada) {
    throw Exception(
      'La relación jurídica ya existe en el activo.',
    );
  }

  // =====================================================
  // EVIDENCIA — RELACIÓN JURÍDICA
  // =====================================================

  String? evidenciaId;

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    evidenciaId =
        await _evidenciaService.crearEvidencia(
      evidencia: evidencia,
      usuarioId: activo.creadorId,
    );
  }

  // =====================================================
  // AGREGAR RELACIÓN JURÍDICA
  // =====================================================

  final relacionesActualizadas = [
    ...activo.relacionesJuridicas,
    relacion,
  ];

  final activoActualizado = activo.copyWith(
    relacionesJuridicas:
        relacionesActualizadas,
  );

  // =====================================================
  // HISTORIAL — RELACIÓN JURÍDICA
  // =====================================================

  final eventoId =
      DateTime.now()
          .millisecondsSinceEpoch
          .toString();

  final evento = HistorialActivo(
    eventoId: eventoId,
    tipoEvento:
        'registro_relacion_juridica',
    descripcion:
        'Registro de una relación jurídica asociada a un derecho del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'derecho',
    fecha:
        DateTime.now(),
    entidadRelacionada:
        'RelacionJuridica',
    referenciaId:
        relacion.relacionId,
    datosEvento: {
      'relacionId':
          relacion.relacionId,
      'derechoId':
          relacion.derechoId,
      'sujetoId':
          relacion.sujetoId,
      'tipoSujeto':
          relacion.tipoSujeto,
      'rol':
          relacion.rol,
      'estado':
          relacion.estado,
      'tieneEvidencia':
          evidenciaId != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );

  final historialActualizado = [
    ...activoActualizado.historial,
    evento,
  ];

  final activoConHistorial =
      activoActualizado.copyWith(
    historial:
        historialActualizado,
  );

  // =====================================================
  // PERSISTENCIA — RELACIÓN JURÍDICA
  // =====================================================

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoConHistorial.toMap(),
  );

  // =====================================================
  // AUDITORIA — RELACIÓN JURÍDICA
  // =====================================================

  await _auditService.registrar(
    activoId: activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'derecho',
    accion:
        'registrar_relacion_juridica',
    elementoAfectado:
        relacion.relacionId,
    referencia:
        activoId,
    estadoAnterior:
        'sin_relacion_registrada',
    estadoNuevo:
        relacion.estado,
    datos: {
      'relacionId':
          relacion.relacionId,
      'derechoId':
          relacion.derechoId,
      'sujetoId':
          relacion.sujetoId,
      'tipoSujeto':
          relacion.tipoSujeto,
      'rol':
          relacion.rol,
      'tieneEvidencia':
          evidenciaId != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );
}

// =====================================================
// ACTUALIZAR SUELO
// =====================================================

Future<void> actualizarSuelo(
  String activoId,
  SueloActivo suelo, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // EVIDENCIA OPCIONAL DEL SUELO
  // =====================================================

  var sueloGuardar = suelo;

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    final evidenciaId =
        await _evidenciaService.crearEvidencia(
      evidencia:
          evidencia,
      usuarioId:
          activo.creadorId,
    );

    sueloGuardar =
        suelo.copyWith(
      evidencias: [
        ...suelo.evidencias,
        evidenciaId,
      ],
    );
  }

  // =====================================================
  // HISTORIAL — SUELO
  // =====================================================

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_suelo',
    descripcion:
        'Actualización de información del suelo',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'suelo',
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — SUELO
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    suelo:
        sueloGuardar,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — SUELO
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'suelo',
    accion:
        'actualizar_suelo',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// ACTUALIZAR UBICACIÓN EN EL MAPA (AF-090, 12/11/2026)
// Mismo camino que actualizarSuelo: historial + auditoría.
// La ubicación exacta es privada: no va a activos_publicos.
// =====================================================

Future<void> actualizarUbicacion(
  String activoId,
  double latitud,
  double longitud,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // Lanza error si las coordenadas no son posibles.
  final ubicacionNueva =
      activo.ubicacion.conCoordenadas(
    latitud,
    longitud,
  );

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_ubicacion',
    descripcion:
        'Ubicación marcada en el mapa',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'ubicacion',
  );

  final activoActualizado =
      activo.copyWith(
    ubicacion:
        ubicacionNueva,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'ubicacion',
    accion:
        'actualizar_ubicacion',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// ACTUALIZAR DOCUMENTACIÓN
// =====================================================

Future<void> actualizarDocumentacion(
  String activoId,
  DocumentacionActivo documentacion, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // TRAZABILIDAD DOCUMENTAL: ESTADO ANTERIOR / NUEVO
  // =====================================================

  final documentacionAnterior =
      activo.documentacion.toMap();

  final documentacionNueva =
      documentacion.toMap();

  // =====================================================
  // EVIDENCIA OPCIONAL DE LA DOCUMENTACIÓN
  // =====================================================

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    await _evidenciaService.crearEvidencia(
      evidencia: evidencia,
      usuarioId: activo.creadorId,
    );
  }

  // =====================================================
  // HISTORIAL — DOCUMENTACIÓN
  // =====================================================

  final eventoId =
      DateTime.now()
          .millisecondsSinceEpoch
          .toString();

  final evento = HistorialActivo(
    eventoId: eventoId,
    tipoEvento:
        'actualizacion_documentacion',
    descripcion:
        'Actualización de la documentación del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'documentacion',
    fecha:
        DateTime.now(),
    entidadRelacionada:
        'documentacion',
    referenciaId:
        activoId,
    datosEvento: {
      'documentacionAnterior':
          documentacionAnterior,
      'documentacionNueva':
          documentacionNueva,
      'tieneEvidencia':
          evidencia != null,
      if (evidencia != null)
        'evidenciaId':
            evidencia.evidenciaId,
    },
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — DOCUMENTACIÓN
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    documentacion:
        documentacion,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — DOCUMENTACIÓN
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'documentacion',
    accion:
        'actualizar_documentacion',
    elementoAfectado:
        activoId,
    estadoAnterior:
        'documentacion_registrada',
    estadoNuevo:
        'documentacion_actualizada',
    referencia:
        activoId,
    datos: {
      'documentacionAnterior':
          documentacionAnterior,
      'documentacionNueva':
          documentacionNueva,
      'documentacionCompleta':
          documentacion.documentacionCompleta,
      'tieneEvidencia':
          evidencia != null,
      if (evidencia != null)
        'evidenciaId':
            evidencia.evidenciaId,
    },
  );
}

// =====================================================
// ACTUALIZAR ECONOMIA
// =====================================================

Future<void> actualizarEconomia(
  String activoId,
  EconomiaActivo economia, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final economiaAnterior =
      activo.economia.toMap();

  final economiaNueva =
      economia.toMap();

  // =====================================================
  // EVIDENCIA OPCIONAL DE LA ECONOMIA
  // =====================================================

  String? evidenciaId;

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    evidenciaId =
        await _evidenciaService.crearEvidencia(
      evidencia: evidencia,
      usuarioId: activo.creadorId,
    );
  }

  // =====================================================
  // HISTORIAL — ECONOMIA
  // =====================================================

  final eventoId =
      DateTime.now()
          .millisecondsSinceEpoch
          .toString();

  final evento = HistorialActivo(
    eventoId: eventoId,
    tipoEvento:
        'actualizacion_economia',
    descripcion:
        'Actualización de la información económica del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'economia',
    fecha:
        DateTime.now(),
    entidadRelacionada:
        'economia',
    referenciaId:
        activoId,
    datosEvento: {
      'economiaAnterior':
          economiaAnterior,
      'economiaNueva':
          economiaNueva,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — ECONOMIA
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    economia:
        economia,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — ECONOMIA
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'economia',
    accion:
        'actualizar_economia',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
    datos: {
      'economiaAnterior':
          economiaAnterior,
      'economiaNueva':
          economiaNueva,
      'valorSolicitado':
          economia.valorSolicitado,
      'capitalRequerido':
          economia.capitalRequerido,
      'inversionEsperada':
          economia.inversionEsperada,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );
}

// GAP-OFF-01 (16/11/2026): funciona sin señal. Las tres escrituras
// (evento, historial del Activo y auditoría) se lanzan juntas y no se
// espera al servidor más de 2 segundos: quedan en el teléfono y se mandan
// solas cuando vuelve la señal.
Future<ResultadoGuardado> registrarEventoAfectacion(
  String activoId,
  EventoAfectacion evento, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  // =====================================================
  // VALIDAR VINCULO DEL EVENTO CON EL ACTIVO
  // =====================================================

  if (evento.activoAgroId != activoId) {
    throw ArgumentError(
      'El EventoAfectacion no corresponde al activo indicado.',
    );
  }

  // =====================================================
  // EVITAR DUPLICACION DEL EVENTO
  // =====================================================

  // GAP-OFF-01: sin señal esta consulta no se puede hacer y se saltea.
  // No hay riesgo de duplicar: el ID del evento se arma en el teléfono al
  // abrir la pantalla.
  bool yaRegistrado = false;
  try {
    final eventoExistente = await _db
        .collection('eventos_afectacion')
        .doc(evento.eventoId)
        .get()
        .timeout(esperaServidor);
    yaRegistrado = eventoExistente.exists;
  } catch (e) {
    if (!esErrorSinSenal(e)) rethrow;
  }

  if (yaRegistrado) {
    throw Exception(
      'El EventoAfectacion ya está registrado.',
    );
  }

  // =====================================================
// EVIDENCIA OPCIONAL — EVENTO AFECTACION
// =====================================================

String? evidenciaId;

if (evidencia != null) {

  if (evidencia.activoAgroId != activoId) {
    throw ArgumentError(
      'La evidencia no corresponde al activo indicado.',
    );
  }

  if (evidencia.elementoTipo != 'EventoAfectacion') {
    throw ArgumentError(
      'La evidencia debe estar vinculada a un EventoAfectacion.',
    );
  }

  if (evidencia.elementoId != evento.eventoId) {
    throw ArgumentError(
      'La evidencia no corresponde al EventoAfectacion indicado.',
    );
  }

  evidenciaId =
      await _evidenciaService.crearEvidencia(
    evidencia: evidencia,
    usuarioId: activo.creadorId,
  );
}

// =====================================================
// PERSISTIR EVENTO — EVENTO AFECTACION
// =====================================================

  final escrituraEvento = _db
      .collection('eventos_afectacion')
      .doc(evento.eventoId)
      .set(
    evento.toMap(),
  );

  // =====================================================
  // HISTORIAL — EVENTO AFECTACION
  // =====================================================

  final historialEvento =
      HistorialActivo(
    eventoId:
        DateTime.now()
            .millisecondsSinceEpoch
            .toString(),
    tipoEvento:
        'registro_evento_afectacion',
    descripcion:
        'Registro de un evento de afectación del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'afectacion',
    fecha:
        DateTime.now(),
    entidadRelacionada:
        'EventoAfectacion',
    referenciaId:
        evento.eventoId,
    datosEvento: {
      'eventoId':
          evento.eventoId,
      'tipoEvento':
          evento.tipoEvento,
      'subtipoEvento':
          evento.subtipoEvento,
      'origen':
          evento.origen,
      'estado':
          evento.estado,
      'cantidadAfectaciones':
          evento.afectaciones.length,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );

  // =====================================================
  // ACTUALIZAR HISTORIAL DEL ACTIVO — EVENTO AFECTACION
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    historial: [
      ...activo.historial,
      historialEvento,
    ],
  );

  final escrituraHistorial = _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — EVENTO AFECTACION
  // =====================================================

  final escrituraAuditoria = _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'afectacion',
    accion:
        'registrar_evento_afectacion',
    elementoAfectado:
        evento.eventoId,
    referencia:
        activoId,
    datos: {
      'eventoId':
          evento.eventoId,
      'tipoEvento':
          evento.tipoEvento,
      'subtipoEvento':
          evento.subtipoEvento,
      'origen':
          evento.origen,
      'estado':
          evento.estado,
      'cantidadAfectaciones':
          evento.afectaciones.length,
      'tieneEvidencia':
          evidencia != null,
      if (evidenciaId != null)
        'evidenciaId':
            evidenciaId,
    },
  );

  return guardarSinEsperar(Future.wait<Object?>([
    escrituraEvento,
    escrituraHistorial,
    escrituraAuditoria,
  ]));
}

// =====================================================
// LISTAR EVENTOS DE AFECTACIÓN / EMERGENCIAS (AF-092)
// Los más recientes primero. La regla de eventos_afectacion
// solo deja leer los eventos de los propios campos.
// =====================================================

Future<List<EventoAfectacion>> listarEventosAfectacion(
  String activoId,
) async {
  final consulta = await _db
      .collection('eventos_afectacion')
      .where('activoAgroId', isEqualTo: activoId)
      .get();

  final eventos = consulta.docs
      .map((d) => EventoAfectacion.fromMap(d.data()))
      .toList()
    ..sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));

  return eventos;
}

// =====================================================
// DISPONIBLE PARA RECIBIR EN UNA EMERGENCIA (AF-092)
// Marca voluntaria del dueño; historial + auditoría.
// =====================================================

Future<void> actualizarDisponibilidadRecepcion(
  String activoId,
  DisponibilidadRecepcion disponibilidad,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_disponibilidad_recepcion',
    descripcion:
        disponibilidad.activa
            ? 'El campo se marcó como disponible para recibir'
            : 'El campo dejó de estar disponible para recibir',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'emergencias',
  );

  final activoActualizado =
      activo.copyWith(
    disponibleParaRecibir:
        disponibilidad,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'emergencias',
    accion:
        'actualizar_disponibilidad_recepcion',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// PLAN DE EMERGENCIA DEL CAMPO (AF-139)
// Lo arma el dueño antes de la emergencia; historial + auditoría.
// Privado: no se copia a activos_publicos.
// =====================================================

Future<void> actualizarPlanEmergencia(
  String activoId,
  PlanEmergencia plan,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_plan_emergencia',
    descripcion:
        'Se actualizó el plan de emergencia del campo',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'emergencias',
  );

  final activoActualizado =
      activo.copyWith(
    planEmergencia:
        plan,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'emergencias',
    accion:
        'actualizar_plan_emergencia',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// REGISTRAR CICLO PRODUCTIVO
// =====================================================

Future<void> registrarCicloProductivo(
  String activoId,
  String moduloProduccionId,
  CicloProductivo ciclo, {
  Evidencia? evidencia,
}) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final indiceModulo =
      activo.producciones.indexWhere(
    (modulo) =>
        modulo.id == moduloProduccionId,
  );

  if (indiceModulo == -1) {
    throw Exception(
      'Módulo de producción no encontrado',
    );
  }

  if (ciclo.activoAgroId != null &&
      ciclo.activoAgroId != activoId) {
    throw ArgumentError(
      'El ciclo no corresponde al activo indicado.',
    );
  }

  if (ciclo.moduloProduccionId != null &&
      ciclo.moduloProduccionId !=
          moduloProduccionId) {
    throw ArgumentError(
      'El ciclo no corresponde al módulo indicado.',
    );
  }

  // =====================================================
  // EVIDENCIA OPCIONAL — CICLO PRODUCTIVO
  // =====================================================

  if (evidencia != null) {

    if (evidencia.activoAgroId != activoId) {
      throw ArgumentError(
        'La evidencia no corresponde al activo indicado.',
      );
    }

    await _evidenciaService.crearEvidencia(
      evidencia: evidencia,
      usuarioId: activo.creadorId,
    );
  }

  // =====================================================
  // CICLO NORMALIZADO
  // =====================================================

  final cicloGuardar =
      CicloProductivo(
    cicloId:
        ciclo.cicloId,
    activoAgroId:
        activoId,
    moduloProduccionId:
        moduloProduccionId,
    fechaInicio:
        ciclo.fechaInicio,
    fechaFin:
        ciclo.fechaFin,
    campania:
        ciclo.campania,
    produccionObtenida:
        ciclo.produccionObtenida,
    unidadProduccion:
        ciclo.unidadProduccion,
    observaciones:
        ciclo.observaciones,
  );

  // =====================================================
  // ACTUALIZAR MÓDULO — CICLO PRODUCTIVO
  // =====================================================

  final moduloActual =
      activo.producciones[indiceModulo];

  final moduloActualizado =
      ModuloProduccion(
    id: moduloActual.id,
    activoAgroId:
        moduloActual.activoAgroId ?? activoId,
    dominio:
        moduloActual.dominio,
    actividad:
        moduloActual.actividad,
    descripcion:
        moduloActual.descripcion,
    superficie:
        moduloActual.superficie,
    unidad:
        moduloActual.unidad,
    capacidadActual:
        moduloActual.capacidadActual,
    capacidadMaxima:
        moduloActual.capacidadMaxima,
    activo:
        moduloActual.activo,
    datos:
        moduloActual.datos,
    ciclos: [
      ...moduloActual.ciclos,
      cicloGuardar,
    ],
  );

  final produccionesActualizadas =
      List<ModuloProduccion>.from(
    activo.producciones,
  );

  produccionesActualizadas[indiceModulo] =
      moduloActualizado;

  // =====================================================
  // HISTORIAL — CICLO PRODUCTIVO
  // =====================================================

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'registro_ciclo_productivo',
    descripcion:
        'Registro de un nuevo ciclo productivo',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'produccion',
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — CICLO PRODUCTIVO
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    producciones:
        produccionesActualizadas,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — CICLO PRODUCTIVO
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.modificacion,
    modulo:
        'produccion',
    accion:
        'registrar_ciclo_productivo',
    elementoAfectado:
        cicloGuardar.cicloId,
    referencia:
        activoId,
    datos: {
      'moduloProduccionId':
          moduloProduccionId,
      'cicloId':
          cicloGuardar.cicloId,
      'campania':
          cicloGuardar.campania,
      'produccionObtenida':
          cicloGuardar.produccionObtenida,
      'unidadProduccion':
          cicloGuardar.unidadProduccion,
      'tieneEvidencia':
          evidencia != null,
    },
  );
}

// =====================================================
// ACTUALIZAR SISTEMA DE CONFIANZA
// =====================================================

Future<void> actualizarConfianza(
  String activoId,
  ConfianzaActivo confianza,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'actualizacion_confianza',
    descripcion:
        'Se actualizó el sistema de confianza del Activo Agro',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'confianza',
  );

  final activoActualizado =
      activo.copyWith(
    confianza:
        confianza,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — ACTUALIZAR SISTEMA DE CONFIANZA
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.actualizacionConfianza,
    modulo:
        'confianza',
    accion:
        'actualizar_confianza',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// ACTUALIZAR EVALUACIÓN DE CONFIANZA
// =====================================================

Future<void> actualizarEvaluacionConfianza(
  String activoId,
  EvaluacionConfianza evaluacion,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evento =
      _crearEventoHistorial(
    tipoEvento:
        'evaluacion_confianza',
    descripcion:
        'Se actualizó la evaluación de confianza',
    usuarioId:
        activo.creadorId,
    moduloOrigen:
        'confianza',
  );

  final confianzaActualizada =
      activo.confianza.copyWith(
    nivelGeneral:
        evaluacion.nivelGeneral,
    ultimaVerificacion:
        DateTime.now(),
    ultimaEvaluacion:
        evaluacion.fechaEvaluacion,
  );

  // =====================================================
  // CALCULAR MADUREZ
  // =====================================================

  final madurezActualizada =
      _confianzaService.calcularMadurez(
    activo,
  );

  // =====================================================
  // ACTUALIZAR ACTIVO — EVALUACIÓN DE CONFIANZA
  // =====================================================

  final activoActualizado =
      activo.copyWith(
    evaluacion:
        evaluacion,
    confianza:
        confianzaActualizada,
    madurez:
        madurezActualizada,
    historial: [
      ...activo.historial,
      evento,
    ],
  );

  await _db
      .collection(coleccion)
      .doc(activoId)
      .update(
    activoActualizado.toMap(),
  );

  // =====================================================
  // AUDITORIA — EVALUACIÓN DE CONFIANZA
  // =====================================================

  await _auditService.registrar(
    activoId:
        activoId,
    usuarioId:
        activo.creadorId,
    tipo:
        AuditType.evaluacionConfianza,
    modulo:
        'confianza',
    accion:
        'evaluar_confianza',
    elementoAfectado:
        activoId,
    referencia:
        activoId,
  );
}

// =====================================================
// EVALUAR ACTIVO AGRO
// =====================================================

Future<void> evaluarActivo(
  String activoId,
) async {

  final activo =
      await obtenerActivoPorId(activoId);

  if (activo == null) {
    throw Exception(
      'Activo no encontrado',
    );
  }

  final evaluacion =
      _confianzaService.generarEvaluacion(
    activo,
  );

  await actualizarEvaluacionConfianza(
    activoId,
    evaluacion,
  );
}

}
