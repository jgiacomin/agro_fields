import 'package:cloud_firestore/cloud_firestore.dart';

import 'autorizacion_activo_model.dart';
import 'permisos_encargado.dart';

/// AF-171 (02/12/2026): invitación del dueño a un encargado o profesional.
///
/// Se guarda en "invitaciones" con el código de 8 letras como nombre.
/// Sirve de dos formas: por Gmail (la persona entra con ese mail y la ve
/// sola) o por código (lo pega en "Tengo un código de mi campo").
/// Sirve una sola vez y vence en 7 días. Quien la acepta crea sus propios
/// permisos, con motivo "invitacion:<código>" (lo comprueban las reglas).
class Invitacion {
  static const String rolEncargado = 'encargado';
  static const String rolProfesional = 'profesional';

  final String codigo;
  final String activoId;
  final String nombreCampo;
  final String creadoPor;
  final String rol;

  /// "permiso__ambito", por ejemplo "crear__produccion".
  final List<String> permisos;

  /// Gmail en minúsculas, o vacío si es solo por código.
  final String email;
  final DateTime fecha;
  final DateTime vence;
  final String usadoPor;

  const Invitacion({
    required this.codigo,
    required this.activoId,
    required this.nombreCampo,
    required this.creadoPor,
    required this.rol,
    required this.permisos,
    required this.email,
    required this.fecha,
    required this.vence,
    this.usadoPor = '',
  });

  bool get esProfesional => rol == rolProfesional;
  bool get usada => usadoPor.isNotEmpty;
  bool get vencida => vence.isBefore(DateTime.now());
  bool get pendiente => !usada && !vencida;

  /// Para crear (sin usadoPor: lo pone quien la acepta).
  Map<String, dynamic> toMap() => {
        'activoId': activoId,
        'nombreCampo': nombreCampo,
        'creadoPor': creadoPor,
        'rol': rol,
        'permisos': permisos,
        'email': email,
        'fecha': Timestamp.fromDate(fecha),
        'vence': Timestamp.fromDate(vence),
      };

  factory Invitacion.fromMap(String codigo, Map<String, dynamic> m) {
    DateTime fechaDe(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();
    return Invitacion(
      codigo: codigo,
      activoId: (m['activoId'] ?? '').toString(),
      nombreCampo: (m['nombreCampo'] ?? 'Campo').toString(),
      creadoPor: (m['creadoPor'] ?? '').toString(),
      rol: (m['rol'] ?? rolEncargado).toString(),
      permisos: List<String>.from(m['permisos'] ?? const []),
      email: (m['email'] ?? '').toString(),
      fecha: fechaDe(m['fecha']),
      vence: fechaDe(m['vence']),
      usadoPor: (m['usadoPor'] ?? '').toString(),
    );
  }

  /// Permisos del profesional (los mismos de AF-093).
  static const List<String> permisosProfesional = [
    'crear__expedienteProductivo',
  ];

  /// Permisos del encargado según las áreas tildadas (GAP-ENC-01).
  static List<String> permisosDeAreas(Set<AreaEncargado> areas) => [
        for (final area in AreaEncargado.values)
          if (areas.contains(area))
            for (final (permiso, ambito) in permisosPorArea[area]!)
              '${permiso.name}__${ambito.name}',
      ];

  /// Áreas que quedan habilitadas (para mostrarlas al aceptar).
  Set<AreaEncargado> get areas {
    final lista = permisos.toSet();
    return {
      for (final e in permisosPorArea.entries)
        if (e.value.every((p) => lista.contains('${p.$1.name}__${p.$2.name}')))
          e.key,
    };
  }

  /// "crear__produccion" → (crear, produccion). Null si no se reconoce.
  static (PermisoAutorizacion, TipoAmbitoAutorizacion)? separar(String texto) {
    final partes = texto.split('__');
    if (partes.length != 2) return null;
    final permiso =
        PermisoAutorizacion.values.where((p) => p.name == partes[0]).firstOrNull;
    final ambito = TipoAmbitoAutorizacion.values
        .where((a) => a.name == partes[1])
        .firstOrNull;
    if (permiso == null || ambito == null) return null;
    return (permiso, ambito);
  }
}
