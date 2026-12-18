import 'package:cloud_firestore/cloud_firestore.dart';

/// AF-199 (Concepto 25.66, 18/12/2026): una cosecha de miel.
/// Del apiario a la sala de extracción: alzas llevadas, kilos de miel y
/// de cera, la sala y el número del DT-e de las alzas (si lo tiene).
/// Agro Fields no emite el DT-e: solo guarda el número.
/// Solo agregar: no se edita ni se borra (un error se corrige con otra).
class CosechaMiel {
  static const String coleccion = 'cosechas_miel';

  final String cosechaId;
  final String activoAgroId;

  /// El lote de colmenas (grupos_productivos).
  final String grupoId;

  /// El apiario de donde salieron las alzas.
  final String? unidadId;

  final DateTime fecha;
  final double kilosMiel;
  final double? kilosCera;
  final int? alzas;
  final int? tambores;
  final String? salaExtraccion;
  final String? numeroDte;
  final String? observaciones;
  final String cargadoPor;

  const CosechaMiel({
    required this.cosechaId,
    required this.activoAgroId,
    required this.grupoId,
    required this.fecha,
    required this.kilosMiel,
    required this.cargadoPor,
    this.unidadId,
    this.kilosCera,
    this.alzas,
    this.tambores,
    this.salaExtraccion,
    this.numeroDte,
    this.observaciones,
  });

  factory CosechaMiel.fromMap(Map<String, dynamic> map, String id) {
    final f = map['fecha'];
    return CosechaMiel(
      cosechaId: id,
      activoAgroId: map['activoAgroId'] as String? ?? '',
      grupoId: map['grupoId'] as String? ?? '',
      unidadId: map['unidadId'] as String?,
      fecha: f is Timestamp ? f.toDate() : DateTime.now(),
      kilosMiel: (map['kilosMiel'] as num?)?.toDouble() ?? 0,
      kilosCera: (map['kilosCera'] as num?)?.toDouble(),
      alzas: (map['alzas'] as num?)?.toInt(),
      tambores: (map['tambores'] as num?)?.toInt(),
      salaExtraccion: map['salaExtraccion'] as String?,
      numeroDte: map['numeroDte'] as String?,
      observaciones: map['observaciones'] as String?,
      cargadoPor: map['cargadoPor'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'cosechaId': cosechaId,
        'activoAgroId': activoAgroId,
        'grupoId': grupoId,
        'unidadId': unidadId,
        'fecha': Timestamp.fromDate(fecha),
        'kilosMiel': kilosMiel,
        'kilosCera': kilosCera,
        'alzas': alzas,
        'tambores': tambores,
        'salaExtraccion': salaExtraccion,
        'numeroDte': numeroDte,
        'observaciones': observaciones,
        'cargadoPor': cargadoPor,
      };

  /// Lo mínimo para guardar. Vacía = está bien.
  List<String> validar() {
    final e = <String>[];
    if (kilosMiel < 0 || kilosMiel > 100000) {
      e.add('Los kilos de miel no parecen correctos.');
    }
    if (kilosCera != null && (kilosCera! < 0 || kilosCera! > 10000)) {
      e.add('Los kilos de cera no parecen correctos.');
    }
    if (alzas != null && (alzas! <= 0 || alzas! > 5000)) {
      e.add('Las alzas tienen que ser un número mayor a cero.');
    }
    if (tambores != null && (tambores! <= 0 || tambores! > 1000)) {
      e.add('Los tambores tienen que ser un número mayor a cero.');
    }
    if ((salaExtraccion ?? '').length > 120) e.add('El nombre de la sala es muy largo.');
    if ((numeroDte ?? '').length > 40) e.add('El número del DT-e es muy largo.');
    if ((observaciones ?? '').length > 500) e.add('La nota es muy larga.');
    return e;
  }
}
