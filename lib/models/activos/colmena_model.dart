import 'package:cloud_firestore/cloud_firestore.dart';

/// Concepto 25.64 y AF-190 (18/12/2026): cada colmena con su número de
/// Agro Fields, por ejemplo "MONTE-07".
///
/// - Es un número de Agro Fields: NO es un número oficial del SENASA ni
///   del RENAPA.
/// - Se numera la colmena (la cámara de cría, donde está la reina), no
///   cada alza: las alzas van y vienen entre colmenas.
/// - El código queda fijo desde que se crea: si la colmena se muda a otro
///   apiario, sigue siendo la misma, con su historia.
/// - No se borra: se archiva.
enum EstadoColmena { activa, archivada }

class Colmena {
  static const String coleccion = 'colmenas';

  final String colmenaId;
  final String activoAgroId;

  /// El lote de colmenas al que pertenece (grupos_productivos).
  final String grupoId;

  /// El apiario donde está ahora (unidades_productivas). null = no se sabe.
  final String? unidadId;

  final int numero;

  /// Código que se escribe en la etiqueta, por ejemplo "MONTE-07".
  final String codigo;

  final EstadoColmena estado;
  final String creadoPor;
  final DateTime fechaCreacion;
  final String? observaciones;

  const Colmena({
    required this.colmenaId,
    required this.activoAgroId,
    required this.grupoId,
    required this.numero,
    required this.codigo,
    required this.creadoPor,
    required this.fechaCreacion,
    this.unidadId,
    this.estado = EstadoColmena.activa,
    this.observaciones,
  });

  bool get estaArchivada => estado == EstadoColmena.archivada;

  factory Colmena.fromMap(Map<String, dynamic> map, String id) {
    final fecha = map['fechaCreacion'];
    return Colmena(
      colmenaId: id,
      activoAgroId: map['activoAgroId'] as String? ?? '',
      grupoId: map['grupoId'] as String? ?? '',
      unidadId: map['unidadId'] as String?,
      numero: (map['numero'] as num?)?.toInt() ?? 0,
      codigo: map['codigo'] as String? ?? '',
      estado: map['estado'] == EstadoColmena.archivada.name
          ? EstadoColmena.archivada
          : EstadoColmena.activa,
      creadoPor: map['creadoPor'] as String? ?? '',
      fechaCreacion: fecha is Timestamp ? fecha.toDate() : DateTime.now(),
      observaciones: map['observaciones'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'colmenaId': colmenaId,
        'activoAgroId': activoAgroId,
        'grupoId': grupoId,
        'unidadId': unidadId,
        'numero': numero,
        'codigo': codigo,
        'estado': estado.name,
        'creadoPor': creadoPor,
        'fechaCreacion': Timestamp.fromDate(fechaCreacion),
        'observaciones': observaciones,
      };
}

/// Arma el código de la etiqueta: "MONTE" + número con dos cifras.
String codigoColmena(String prefijo, int numero) =>
    '$prefijo-${numero.toString().padLeft(2, '0')}';

/// Prefijo sugerido a partir del nombre del apiario:
/// "Apiario del monte" -> "MONTE". Sin acentos, en mayúsculas, hasta 8
/// letras. Si no queda nada, "COL".
String prefijoDeApiario(String nombre) {
  const sacar = {'apiario', 'del', 'de', 'la', 'el', 'los', 'las'};
  const acentos = {
    'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n',
  };
  var t = nombre.toLowerCase();
  acentos.forEach((a, b) => t = t.replaceAll(a, b));
  final palabras = t
      .split(RegExp(r'[^a-z0-9]+'))
      .where((p) => p.isNotEmpty && !sacar.contains(p))
      .toList();
  if (palabras.isEmpty) return 'COL';
  final p = palabras.first.toUpperCase();
  return p.length > 8 ? p.substring(0, 8) : p;
}

/// Limpia lo que escribe el apicultor como prefijo: letras y números,
/// en mayúsculas, hasta 8. Si escribió también el número ("MONTE-01"),
/// se saca: el número lo pone la app.
String limpiarPrefijo(String texto) {
  final sinNumero = texto.trim().replaceFirst(RegExp(r'[-\s]+\d+$'), '');
  final p = sinNumero.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (p.isEmpty) return 'COL';
  return p.length > 8 ? p.substring(0, 8) : p;
}
