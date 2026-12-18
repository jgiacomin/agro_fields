import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/guardado_offline.dart';
import '../models/activos/colmena_model.dart';
import '../models/activos/cosecha_miel_model.dart';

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

  // ---------------------------------------------------------------
  // ANOTADOR DE LA COLMENA (AF-190, 2c)
  // ---------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _notas =>
      _db.collection(NotaColmena.coleccion);

  String nuevoIdNota() => _notas.doc().id;

  /// La historia de una colmena, de lo más nuevo a lo más viejo.
  Future<List<NotaColmena>> notasDeColmena(
      String activoAgroId, String colmenaId) async {
    final snapshot = await _notas
        .where('activoAgroId', isEqualTo: activoAgroId)
        .where('colmenaId', isEqualTo: colmenaId)
        .get();
    return snapshot.docs
        .map((d) => NotaColmena.fromMap(d.data(), d.id))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  /// Guarda una nota. Sin señal queda en el teléfono.
  Future<ResultadoGuardado> anotar(NotaColmena nota) {
    if (nota.marcas.isEmpty && (nota.texto == null || nota.texto!.isEmpty)) {
      throw ArgumentError('Tocá algún botón o escribí algo.');
    }
    if ((nota.texto ?? '').length > 500) {
      throw ArgumentError('La nota es muy larga (hasta 500 letras).');
    }
    return guardarSinEsperar(_notas.doc(nota.notaId).set(nota.toMap()));
  }

  // ---------------------------------------------------------------
  // COSECHA DE MIEL (AF-199)
  // ---------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _cosechas =>
      _db.collection(CosechaMiel.coleccion);

  String nuevoIdCosecha() => _cosechas.doc().id;

  /// Las cosechas de un lote de colmenas, de la más nueva a la más vieja.
  Future<List<CosechaMiel>> cosechasDeGrupo(
      String activoAgroId, String grupoId) async {
    final snapshot = await _cosechas
        .where('activoAgroId', isEqualTo: activoAgroId)
        .where('grupoId', isEqualTo: grupoId)
        .get();
    return snapshot.docs
        .map((d) => CosechaMiel.fromMap(d.data(), d.id))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  /// Guarda una cosecha. Sin señal queda en el teléfono.
  Future<ResultadoGuardado> registrarCosecha(CosechaMiel cosecha) {
    final errores = cosecha.validar();
    if (errores.isNotEmpty) throw ArgumentError(errores.join(' '));
    return guardarSinEsperar(
        _cosechas.doc(cosecha.cosechaId).set(cosecha.toMap()));
  }

  /// Archivar no es borrar: la colmena y su historia quedan.
  Future<ResultadoGuardado> archivar(String colmenaId) =>
      guardarSinEsperar(_col.doc(colmenaId).update({
        'estado': EstadoColmena.archivada.name,
      }));
}
