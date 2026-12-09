import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/audit/audit_event.dart';
import '../core/audit/audit_service.dart';
import '../core/auth/admin.dart';
import '../core/theme/agro_tema.dart';
import '../models/activos/activo_agro_model_v2.dart';
import '../models/activos/documento_activo_model.dart';
import '../models/activos/operacion_protegida_model.dart';
import '../models/pedido_documento_model.dart';
import '../screens/admin/admin_screen.dart';
import '../models/activos/activo_publico_model.dart';
import '../screens/campos/campos_screen.dart';
import '../screens/campos/detalle_campo_screen.dart';
import '../screens/campos/detalle_activo_agro_screen.dart';
import '../screens/documentos/documentos_activo_screen.dart';
import '../screens/operaciones/operaciones_activo_screen.dart';
import '../screens/solicitudes/pedidos_documentos_screen.dart';
import '../screens/solicitudes/solicitudes_recibidas_screen.dart';
import 'activo_agro_service_v2.dart';
import 'admin_service.dart';
import 'control_operacion.dart';
import 'operacion_service.dart';
import 'pedido_documento_service.dart';
import 'solicitud_contacto_service.dart';

/// AF-145 (26/11/2026): un aviso de la campanita del Inicio.
class Aviso {
  final IconData icono;
  final Color color;
  final String titulo;
  final String detalle;

  /// La pantalla a la que lleva el aviso.
  final Widget Function() destino;

  /// Avisos de "algo que pasó" (27/11/2026): al tocarlos quedan vistos y
  /// desaparecen hasta que pase algo nuevo. Los de "algo pendiente"
  /// (documentos, consultas, cheques) no tienen clave: quedan hasta
  /// resolverlos.
  final String? claveVisto;
  final DateTime? fecha;

  const Aviso({
    required this.icono,
    required this.color,
    required this.titulo,
    required this.detalle,
    required this.destino,
    this.claveVisto,
    this.fecha,
  });
}

/// AF-145 (26/11/2026): junta en un solo lugar los avisos que la app ya
/// calcula en otras pantallas. No crea datos ni colecciones nuevas: solo
/// lee lo que el usuario ya puede ver (las reglas de Firebase protegen).
///
/// - Admin: publicaciones para aprobar.
/// - Dueño o broker: consultas nuevas del Mercado.
/// - Por cada campo propio: documentos vencidos o por vencer (30 días) y
///   cheques/pagos por vencer (7 días), vencidos o rechazados.
///
/// Si una parte no se puede leer (sin señal o sin permiso), se saltea y se
/// muestran las demás.
class AvisosService {
  final AdminService _admin = AdminService();
  final SolicitudContactoService _solicitudes = SolicitudContactoService();
  final OperacionService _operaciones = OperacionService();
  final AuditService _auditoria = AuditService();

  /// Lo que el usuario ya vio (se guarda en su documento de usuario, así
  /// vale en el celular y en la compu).
  Future<Map<String, DateTime>> _vistos(String uid) async {
    try {
      final d = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .get();
      final m = d.data()?['avisosVistos'];
      if (m is! Map) return {};
      return {
        for (final e in m.entries)
          if (e.value is Timestamp)
            e.key.toString(): (e.value as Timestamp).toDate(),
      };
    } catch (_) {
      return {};
    }
  }

  /// Al tocar un aviso de "algo que pasó", queda visto.
  Future<void> marcarVisto(Aviso a) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final clave = a.claveVisto;
    final fecha = a.fecha;
    if (uid == null || clave == null || fecha == null) return;
    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(uid).update(
          {'avisosVistos.$clave': Timestamp.fromDate(fecha)});
    } catch (_) {}
  }

  static bool _nuevo(DateTime fecha, DateTime? visto) =>
      visto == null || fecha.isAfter(visto);

  Future<List<Aviso>> avisos(List<ActivoAgroV2> campos) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    final lista = <Aviso>[];
    final vistos = await _vistos(uid);

    // 03/12/2026: antes se consultaba todo uno detrás de otro y con
    // muchos campos la campanita tardaba mucho. Ahora cada parte (y
    // cada campo) se consulta al mismo tiempo; el orden no cambia.
    Future<List<Aviso>> parte1() async {
      final l = <Aviso>[];
      // 1. Admin: publicaciones para aprobar.
      if (esAdminPorUid(uid)) {
        try {
          final n = (await _admin.publicacionesPendientes()).length;
          if (n > 0) {
            l.add(Aviso(
              icono: Icons.fact_check_outlined,
              color: AgroTema.terracota,
              titulo: n == 1
                  ? 'Tenés 1 publicación para aprobar'
                  : 'Tenés $n publicaciones para aprobar',
              detalle: 'Administración',
              destino: () => const AdminScreen(),
            ));
          }
        } catch (_) {}
      }
      return l;
    }

    Future<List<Aviso>> parte2() async {
      final l = <Aviso>[];
      // 1b. AF-158 (27/11/2026): avisos del Mercado cambiados hoy por otros.
      if (esAdminPorUid(uid)) {
        try {
          final hoy = DateTime.now();
          final clave =
              'mercado_${hoy.year}${hoy.month.toString().padLeft(2, '0')}${hoy.day.toString().padLeft(2, '0')}';
          final publicados =
              await ActivoAgroServiceV2().obtenerActivosPublicados();
          final cambiados = publicados.where((p) {
            final f = p.ultimaActualizacion;
            return p.ultimoCambioPor.isNotEmpty &&
                !esAdminPorUid(p.ultimoCambioPor) &&
                f.year == hoy.year &&
                f.month == hoy.month &&
                f.day == hoy.day &&
                _nuevo(f, vistos[clave]);
          }).toList();
          final n = cambiados.length;
          if (n > 0) {
            final ultima = cambiados
                .map((p) => p.ultimaActualizacion)
                .reduce((a, b) => a.isAfter(b) ? a : b);
            l.add(Aviso(
              claveVisto: clave,
              fecha: ultima,
              icono: Icons.storefront,
              color: AgroTema.azul,
              titulo: n == 1
                  ? 'Hoy se cambió 1 aviso del Mercado'
                  : 'Hoy se cambiaron $n avisos del Mercado',
              detalle: 'Mirar y pausar si hace falta',
              destino: () => const CamposScreen(),
            ));
          }
        } catch (_) {}
      }
      return l;
    }

    Future<List<Aviso>> parte3() async {
      final l = <Aviso>[];
      // 2. Consultas nuevas del Mercado (las que todavía no se respondieron).
      try {
        final recibidas =
            await _solicitudes.obtenerSolicitudesPropietario(uid).first;
        final nuevas = recibidas
            .where((s) => s.estado.name == 'pendiente' || s.estado.name == 'vista')
            .length;
        if (nuevas > 0) {
          l.add(Aviso(
            icono: Icons.mark_email_unread_outlined,
            color: AgroTema.azul,
            titulo: nuevas == 1
                ? '1 consulta nueva en el Mercado'
                : '$nuevas consultas nuevas en el Mercado',
            detalle: 'Solicitudes recibidas',
            destino: () => SolicitudesRecibidasScreen(),
          ));
        }
      } catch (_) {}
      return l;
    }

    Future<List<Aviso>> parte4() async {
      final l = <Aviso>[];
      // 2a. MERC-3C (01/12/2026): documentos que te pidieron en tus avisos
      // (quedan hasta responderlos) y respuestas a lo que pediste vos (se
      // van al tocarlas). Se muestran 30 días.
      try {
        final pedidos = PedidoDocumentoService();
        final recibidos = (await pedidos.pedidosRecibidos(uid))
            .where((p) => p.pendiente)
            .toList();
        if (recibidos.isNotEmpty) {
          final n = recibidos.length;
          l.add(Aviso(
            icono: Icons.folder_shared_outlined,
            color: AgroTema.terracota,
            titulo: n == 1
                ? '${recibidos.first.interesadoNombre} pide '
                    '${recibidos.first.nombreDocumento}'
                : 'Te pidieron $n documentos',
            detalle: n == 1
                ? '${recibidos.first.nombreCampo} · tocá para responder'
                : 'Tocá para responder',
            destino: () => const PedidosDocumentosScreen(),
          ));
        }
        final desde = DateTime.now().subtract(const Duration(days: 30));
        for (final p in await pedidos.misPedidos(uid)) {
          final f = p.fechaRespuesta;
          if (f == null || f.isBefore(desde)) continue;
          if (p.estado == EstadoPedidoDocumento.pedido ||
              p.estado == EstadoPedidoDocumento.cancelado) {
            continue;
          }
          final clave = 'pedidodoc_${p.pedidoId}';
          if (!_nuevo(f, vistos[clave])) continue;
          final compartido = p.estado == EstadoPedidoDocumento.compartido;
          l.add(Aviso(
            claveVisto: clave,
            fecha: f,
            icono: compartido
                ? Icons.mark_email_read_outlined
                : Icons.description_outlined,
            color: compartido ? AgroTema.verde : AgroTema.azul,
            titulo: compartido
                ? 'Te compartieron: ${p.nombreDocumento}'
                : '${p.nombreDocumento}: ${p.textoParaInteresado}',
            detalle: '${p.nombreCampo} · ${_cuando(f)}',
            destino: () => const PedidosDocumentosScreen(pestana: 1),
          ));
        }
      } catch (_) {}
      return l;
    }

    Future<List<Aviso>> parte5() async {
      final l = <Aviso>[];
      // 2b. MERC-3A (30/11/2026): avisos guardados para este usuario. Hoy:
      // el dueño le quitó un campo al broker (el broker ya no puede leer el
      // campo, por eso el aviso se guarda aparte). Se muestran 30 días.
      try {
        final desde = DateTime.now().subtract(const Duration(days: 30));
        final q = await FirebaseFirestore.instance
            .collection('avisos_usuario')
            .where('para', isEqualTo: uid)
            .get();
        for (final d in q.docs) {
          final m = d.data();
          final f = m['fecha'];
          final tipo = m['tipo'];
          if ((tipo != 'broker_quitado' && tipo != 'campo_vendido') ||
              f is! Timestamp) {
            continue;
          }
          final vendido = tipo == 'campo_vendido';
          final fecha = f.toDate();
          final clave =
              '${vendido ? 'vendido' : 'quitado'}_${m['activoId'] ?? d.id}';
          if (fecha.isBefore(desde) || !_nuevo(fecha, vistos[clave])) continue;
          final nombre = (m['nombreCampo'] ?? 'un campo').toString();
          // Si el campo sigue publicado, el aviso abre su ficha del Mercado
          // (lo que ve cualquiera); si no, abre el Mercado.
          ActivoPublico? enMercado;
          try {
            final p = await FirebaseFirestore.instance
                .collection('activos_publicos')
                .doc((m['activoId'] ?? '').toString())
                .get();
            final dp = p.data();
            if (p.exists &&
                dp != null &&
                dp['estadoPublicacion'] == 'publicado' &&
                dp['visible'] == true) {
              enMercado = ActivoPublico.fromMap(dp, p.id);
            }
          } catch (_) {}
          final pub = enMercado;
          l.add(Aviso(
            claveVisto: clave,
            fecha: fecha,
            icono: vendido
                ? Icons.key_outlined
                : Icons.person_remove_outlined,
            color: AgroTema.dorado,
            // MERC-3B: el campo pasó a su dueño nuevo.
            titulo: vendido
                ? '$nombre ya es de su nuevo dueño'
                : 'El dueño de $nombre te quitó el campo',
            detalle: vendido
                ? 'El comprador usó tu código. Ya no lo ves en Mis campos; '
                    'la historia quedó con el campo · ${_cuando(fecha)}'
                : pub != null
                    ? 'Ahora lo maneja el dueño. Tocá para verlo en el '
                        'Mercado · ${_cuando(fecha)}'
                    : 'Ya no lo ves en Mis campos y las consultas le llegan '
                        'al dueño · ${_cuando(fecha)}',
            destino: pub != null
                ? () => DetalleCampoScreen(activo: pub)
                : () => const CamposScreen(),
          ));
        }
      } catch (_) {}
      return l;
    }

    // 3 y 4. Por cada campo propio: documentos y cheques.
    Future<List<Aviso>> delCampo(ActivoAgroV2 campo) async {
      final l = <Aviso>[];
      // AF-158: lo que otros cambiaron en los campos del responsable (7
      // días): el dueño, o el broker que lo cargó si todavía no hay dueño.
      if (campo.contactoMercadoId == uid) {
        try {
          final c = await _avisoDeCambios(campo, uid, vistos);
          if (c != null) l.add(c);
        } catch (_) {}
      }
      // AF-038 F: al broker, cuando el dueño toma posesión del campo.
      if (campo.publicadorId == uid &&
          campo.propietarioId.isNotEmpty &&
          campo.propietarioId != uid) {
        try {
          final p = await _avisoDePosesion(campo, uid, vistos);
          if (p != null) l.add(p);
        } catch (_) {}
      }
      l.addAll(_avisosDeDocumentos(campo));
      try {
        l.addAll(await _avisosDeCheques(campo));
      } catch (_) {}
      return l;
    }

    final partes = await Future.wait<List<Aviso>>([
      parte1(),
      parte2(),
      parte3(),
      parte4(),
      parte5(),
      for (final campo in campos) delCampo(campo),
    ]);
    for (final p in partes) {
      lista.addAll(p);
    }
    return lista;
  }

  /// FICHA-V2 (01/12/2026): lo urgente de UN campo (documentos vencidos o
  /// por vencer y cheques), para la tarjeta "Para atender" de la ficha.
  Future<List<Aviso>> avisosDelCampo(ActivoAgroV2 campo) async {
    final lista = <Aviso>[..._avisosDeDocumentos(campo)];
    try {
      lista.addAll(await _avisosDeCheques(campo));
    } catch (_) {}
    return lista;
  }

  /// AF-158 (27/11/2026): el último cambio que hizo otra persona (broker,
  /// admin, profesional o encargado) en los últimos 7 días. Lee el registro
  /// del campo (auditoría), que el dueño ya puede leer.
  static const _noSonCambios = {
    'generar_codigo_posesion',
    'tomar_posesion',
    'quitar_broker',
    'generar_codigo_cambio_dueno',
    'cambio_dueno',
  };

  Future<Aviso?> _avisoDeCambios(
      ActivoAgroV2 campo, String uid, Map<String, DateTime> vistos) async {
    final desde = DateTime.now().subtract(const Duration(days: 7));
    final clave = 'cambios_${campo.activoId}';
    final eventos = (await _auditoria.obtenerPorActivo(campo.activoId))
        .where((e) =>
            e.usuarioId.isNotEmpty &&
            e.usuarioId != uid &&
            !_noSonCambios.contains(e.accion) &&
            e.fecha.isAfter(desde) &&
            _nuevo(e.fecha, vistos[clave]))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    if (eventos.isEmpty) return null;
    final ultimo = eventos.first;
    final mas = eventos.length - 1;
    return Aviso(
      claveVisto: clave,
      fecha: ultimo.fecha,
      icono: Icons.edit_note,
      color: AgroTema.terracota,
      titulo: '${_quien(ultimo, campo)} ${_queHizo(ultimo.accion)}',
      detalle: [
        campo.nombre,
        _cuando(ultimo.fecha),
        if (mas == 1) '1 cambio más',
        if (mas > 1) '$mas cambios más',
      ].join(' · '),
      destino: () => DetalleActivoAgroScreen(activo: campo),
    );
  }

  Future<Aviso?> _avisoDePosesion(
      ActivoAgroV2 campo, String uid, Map<String, DateTime> vistos) async {
    final desde = DateTime.now().subtract(const Duration(days: 7));
    final clave = 'posesion_${campo.activoId}';
    final eventos = (await _auditoria.obtenerPorActivo(campo.activoId))
        .where((e) =>
            e.accion == 'tomar_posesion' &&
            e.fecha.isAfter(desde) &&
            _nuevo(e.fecha, vistos[clave]))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    if (eventos.isEmpty) return null;
    final e = eventos.first;
    final nombre = e.datos?['quien'];
    final quien = nombre is String && nombre.trim().isNotEmpty
        ? nombre.trim()
        : 'El dueño';
    return Aviso(
      icono: Icons.key_outlined,
      color: AgroTema.verde,
      titulo: '$quien tomó posesión de ${campo.nombre}',
      detalle: 'Ahora las consultas le llegan al dueño · ${_cuando(e.fecha)}',
      destino: () => DetalleActivoAgroScreen(activo: campo),
      claveVisto: clave,
      fecha: e.fecha,
    );
  }

  static String _quien(AuditEvent e, ActivoAgroV2 campo) {
    final rol = esAdminPorUid(e.usuarioId)
        ? 'administrador'
        : e.usuarioId == campo.publicadorId
            ? 'broker'
            : '';
    final nombre = e.datos?['quien'];
    if (nombre is String && nombre.trim().isNotEmpty) {
      return rol.isEmpty ? nombre.trim() : '${nombre.trim()} ($rol)';
    }
    if (rol == 'administrador') return 'El administrador';
    if (rol == 'broker') return 'El broker';
    return 'Un profesional o encargado';
  }

  static String _queHizo(String accion) {
    switch (accion) {
      case 'guardar_ofertas':
        return 'cambió el precio';
      case 'editar_datos_campo':
        return 'editó los datos del campo';
      case 'publicar_activo':
        return 'cambió el aviso del Mercado';
      default:
        return 'hizo un cambio';
    }
  }

  static String _cuando(DateTime f) {
    final hoy = DateTime.now();
    final dia = DateTime(f.year, f.month, f.day);
    final dias = DateTime(hoy.year, hoy.month, hoy.day).difference(dia).inDays;
    if (dias <= 0) return 'hoy';
    if (dias == 1) return 'ayer';
    return 'hace $dias días';
  }

  List<Aviso> _avisosDeDocumentos(ActivoAgroV2 campo) {
    var vencidos = 0;
    var porVencer = 0;
    for (final d in campo.documentacion.documentosEstructurados) {
      if (d.archivado) continue; // los archivados no avisan
      final e = d.estadoVigencia();
      if (e == EstadoVigenciaDocumento.vencido) vencidos++;
      if (e == EstadoVigenciaDocumento.porVencer) porVencer++;
    }
    final r = <Aviso>[];
    Widget pantalla() => DocumentosActivoScreen(
        activoAgroId: campo.activoId, nombreActivo: campo.nombre);
    if (vencidos > 0) {
      r.add(Aviso(
        icono: Icons.description_outlined,
        color: AgroTema.rojo,
        titulo: vencidos == 1
            ? '1 documento vencido'
            : '$vencidos documentos vencidos',
        detalle: campo.nombre,
        destino: pantalla,
      ));
    }
    if (porVencer > 0) {
      r.add(Aviso(
        icono: Icons.description_outlined,
        color: AgroTema.dorado,
        titulo: porVencer == 1
            ? '1 documento por vencer'
            : '$porVencer documentos por vencer',
        detalle: campo.nombre,
        destino: pantalla,
      ));
    }
    return r;
  }

  Future<List<Aviso>> _avisosDeCheques(ActivoAgroV2 campo) async {
    final ops = await _operaciones.operacionesDeActivo(campo.activoId);
    var porVencer = 0;
    var vencidos = 0;
    var rechazados = 0;
    for (final op in ops) {
      // Solo las operaciones que siguen abiertas.
      if (op.estado == EstadoOperacion.cumplida ||
          op.estado == EstadoOperacion.cancelada) {
        continue;
      }
      final resultado = await _operaciones.resumenDeOperacion(op);
      for (final p in resultado.pagos) {
        if (p.estado == EstadoPago.porVencer) porVencer++;
        if (p.estado == EstadoPago.vencido) vencidos++;
        if (p.estado == EstadoPago.rechazado) rechazados++;
      }
    }
    final r = <Aviso>[];
    Widget pantalla() => OperacionesActivoScreen(
        activoAgroId: campo.activoId, nombreActivo: campo.nombre);
    if (rechazados > 0) {
      r.add(Aviso(
        icono: Icons.money_off,
        color: AgroTema.rojo,
        titulo: rechazados == 1
            ? '1 cheque rechazado'
            : '$rechazados cheques rechazados',
        detalle: campo.nombre,
        destino: pantalla,
      ));
    }
    if (vencidos > 0) {
      r.add(Aviso(
        icono: Icons.payments_outlined,
        color: AgroTema.rojo,
        titulo: vencidos == 1
            ? '1 pago vencido sin cobrar'
            : '$vencidos pagos vencidos sin cobrar',
        detalle: campo.nombre,
        destino: pantalla,
      ));
    }
    if (porVencer > 0) {
      r.add(Aviso(
        icono: Icons.payments_outlined,
        color: AgroTema.dorado,
        titulo: porVencer == 1
            ? '1 cheque o pago por vencer (7 días)'
            : '$porVencer cheques o pagos por vencer (7 días)',
        detalle: campo.nombre,
        destino: pantalla,
      ));
    }
    return r;
  }
}
