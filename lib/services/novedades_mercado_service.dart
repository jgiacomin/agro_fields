import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/activos/activo_publico_model.dart';

/// AF-161 (01/12/2026): una novedad de la campanita del Mercado.
class NovedadMercado {
  final ActivoPublico campo;
  final bool bajoDePrecio;

  const NovedadMercado(this.campo, {this.bajoDePrecio = false});

  String get etiqueta => bajoDePrecio ? 'Bajó de precio' : 'Nuevo o con cambios';
}

/// AF-161 (01/12/2026): campanita del Mercado (versión chica). Avisa de
/// los campos publicados que son nuevos o cambiaron (por ejemplo, bajaron
/// de precio) desde la última vez que el usuario la miró. Usa lo que ya
/// existe: los avisos publicados y el documento del usuario (lo que ya vio
/// y qué operaciones le interesan). No crea colecciones ni reglas nuevas.
///
/// Se habla de "novedades", no de "oportunidades de inversión" (cautela
/// de la CNV).
class NovedadesMercadoService {
  static const claveVisto = 'mercado_novedades';

  /// La primera vez que se abre, se muestran las novedades de esta
  /// cantidad de días.
  static const diasPrimeraVez = 7;

  final FirebaseFirestore _db;

  NovedadesMercadoService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  /// Calcula las novedades (sin leer nada: se puede probar solo).
  /// - No avisa de los avisos propios ni de los que cambió uno mismo.
  /// - Con [intereses] vacío avisa de todo; si no, solo de esas operaciones.
  static List<NovedadMercado> calcular(
    List<ActivoPublico> publicados, {
    required String uid,
    required DateTime? desde,
    Set<String> intereses = const {},
    DateTime? ahora,
  }) {
    final limite = desde ??
        (ahora ?? DateTime.now())
            .subtract(const Duration(days: diasPrimeraVez));
    final lista = <NovedadMercado>[
      for (final c in publicados)
        if (c.propietarioId != uid &&
            c.ultimoCambioPor != uid &&
            c.ultimaActualizacion.isAfter(limite) &&
            (intereses.isEmpty ||
                c.ofertas.any((o) => intereses.contains(o.operacion))))
          NovedadMercado(c, bajoDePrecio: c.bajoDePrecio),
    ];
    lista.sort((a, b) =>
        b.campo.ultimaActualizacion.compareTo(a.campo.ultimaActualizacion));
    return lista;
  }

  Future<Map<String, dynamic>> _usuario(String uid) async {
    final d = await _db.collection('usuarios').doc(uid).get();
    return d.data() ?? const {};
  }

  /// Cuándo miró la campanita por última vez y qué le interesa.
  Future<(DateTime?, Set<String>)> preferencias(String uid) async {
    final u = await _usuario(uid);
    final vistos = u['avisosVistos'];
    final visto = vistos is Map ? vistos[claveVisto] : null;
    final intereses = u['interesesMercado'];
    return (
      visto is Timestamp ? visto.toDate() : null,
      intereses is List
          ? intereses.whereType<String>().toSet()
          : <String>{},
    );
  }

  Future<void> marcarVisto(String uid) async {
    await _db
        .collection('usuarios')
        .doc(uid)
        .update({'avisosVistos.$claveVisto': Timestamp.now()});
  }

  Future<void> guardarIntereses(String uid, Set<String> intereses) async {
    await _db.collection('usuarios').doc(uid).update({
      'interesesMercado': [
        for (final op in const ['venta', 'alquiler', 'arrendamiento'])
          if (intereses.contains(op)) op,
      ],
    });
  }
}
