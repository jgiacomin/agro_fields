import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/guardado_offline.dart';
import '../models/activos/colmena_model.dart';

/// Concepto 25.64 y AF-190 (18/12/2026): guarda y lee las colmenas con su
/// número de Agro Fields. Las reglas de Firestore deciden quién puede:
/// el dueño o quien tenga permiso en "produccion" (igual que los lotes).
/// Las colmenas no se borran: se archivan.
class ColmenaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Cuántas se pueden numerar de una vez (Firestore acepta 500 por lote).
  static const int maximoPorVez = 300;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(Colmena.coleccion);

  /// Las colmenas de un lote, ordenadas por número. Se pide por campo
  /// (activoAgroId), como el resto de Producción, y se filtra el lote acá.
  Future<List<Colmena>> colmenasDeGrupo(
      String activoAgroId, String grupoId) async {
    final snapshot =
        await _col.where('activoAgroId', isEqualTo: activoAgroId).get();
    final lista = snapshot.docs
        .map((d) => Colmena.fromMap(d.data(), d.id))
        .where((c) => c.grupoId == grupoId)
        .toList()
      ..sort((a, b) => a.numero.compareTo(b.numero));
    return lista;
  }

  /// Numera [cantidad] colmenas seguidas, desde [desde], con [prefijo].
  /// Todo en una sola escritura: sin señal queda en el teléfono y se manda
  /// sola cuando vuelve.
  Future<ResultadoGuardado> numerar({
    required String activoAgroId,
    required String grupoId,
    required String? unidadId,
    required String prefijo,
    required int desde,
    required int cantidad,
    required String creadoPor,
  }) async {
    if (cantidad <= 0) {
      throw ArgumentError('Poné cuántas colmenas querés numerar.');
    }
    if (cantidad > maximoPorVez) {
      throw ArgumentError(
          'De a $maximoPorVez como mucho. Numerá el resto en otra tanda.');
    }
    if (desde <= 0) {
      throw ArgumentError('El primer número tiene que ser 1 o más.');
    }
    final ahora = DateTime.now();
    final lote = _db.batch();
    for (var i = 0; i < cantidad; i++) {
      final numero = desde + i;
      final ref = _col.doc();
      lote.set(
        ref,
        Colmena(
          colmenaId: ref.id,
          activoAgroId: activoAgroId,
          grupoId: grupoId,
          unidadId: unidadId,
          numero: numero,
          codigo: codigoColmena(prefijo, numero),
          creadoPor: creadoPor,
          fechaCreacion: ahora,
        ).toMap(),
      );
    }
    return guardarSinEsperar(lote.commit());
  }

  /// Archivar no es borrar: la colmena y su historia quedan.
  Future<ResultadoGuardado> archivar(String colmenaId) =>
      guardarSinEsperar(_col.doc(colmenaId).update({
        'estado': EstadoColmena.archivada.name,
      }));
}
