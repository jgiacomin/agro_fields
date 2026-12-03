/// AF-139 (03/12/2026): plan de emergencia del campo, armado ANTES de la
/// emergencia (caso El Niño 2026-2027, Concepto 25.17).
///
/// Vive en el expediente del campo (privado del dueño o de quien lo
/// publica). Nunca se copia al Mercado ni a la web. No pronostica nada:
/// solo deja anotado qué hacer y a quién llamar.
class ContactoEmergencia {
  /// Roles sugeridos para elegir tocando.
  static const List<String> roles = [
    'veterinario',
    'transportista',
    'vecino',
    'municipio',
    'defensa_civil',
    'otro',
  ];

  final String nombre;
  final String telefono;
  final String rol;

  const ContactoEmergencia({
    required this.nombre,
    required this.telefono,
    this.rol = 'otro',
  });

  bool get vacio => nombre.trim().isEmpty && telefono.trim().isEmpty;

  static String nombreRol(String rol) {
    switch (rol) {
      case 'veterinario':
        return 'Veterinario';
      case 'transportista':
        return 'Transportista';
      case 'vecino':
        return 'Vecino';
      case 'municipio':
        return 'Municipio';
      case 'defensa_civil':
        return 'Defensa Civil';
    }
    return 'Otro';
  }

  /// Solo números y el "+" del principio, para llamar.
  String get telefonoParaLlamar {
    final t = telefono.trim();
    final digitos = t.replaceAll(RegExp(r'[^0-9]'), '');
    return t.startsWith('+') ? '+$digitos' : digitos;
  }

  static ContactoEmergencia? desde(dynamic valor) {
    if (valor is! Map) return null;
    final nombre = valor['nombre'] is String ? valor['nombre'] as String : '';
    final telefono =
        valor['telefono'] is String ? valor['telefono'] as String : '';
    final rol = roles.contains(valor['rol']) ? valor['rol'] as String : 'otro';
    final c = ContactoEmergencia(
        nombre: _corto(nombre, 80), telefono: _corto(telefono, 30), rol: rol);
    return c.vacio ? null : c;
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre.trim(),
        'telefono': telefono.trim(),
        'rol': rol,
      };
}

class PlanEmergencia {
  /// Máximo de contactos (que entre en una pantalla).
  static const int maxContactos = 8;

  /// IDs de los potreros o corrales altos/seguros para mover los animales.
  final List<String> lugaresSeguros;

  /// Otro lugar seguro escrito a mano (ej.: "la loma del fondo").
  final String otroLugarSeguro;

  /// Caminos que se cortan (ej.: "El camino al puesto se corta con 80 mm").
  final String caminosQueSeCortan;

  final List<ContactoEmergencia> contactos;

  /// Vecino que puede recibir los animales.
  final ContactoEmergencia? vecinoQueRecibe;
  final String notaVecino;

  final DateTime? fechaActualizacion;

  const PlanEmergencia({
    this.lugaresSeguros = const [],
    this.otroLugarSeguro = '',
    this.caminosQueSeCortan = '',
    this.contactos = const [],
    this.vecinoQueRecibe,
    this.notaVecino = '',
    this.fechaActualizacion,
  });

  /// ¿Tiene algo cargado?
  bool get vacio =>
      lugaresSeguros.isEmpty &&
      otroLugarSeguro.trim().isEmpty &&
      caminosQueSeCortan.trim().isEmpty &&
      contactos.isEmpty &&
      vecinoQueRecibe == null;

  /// Destinos para proponer al trasladar animales: los lugares seguros
  /// (con su nombre) y el vecino que puede recibir.
  List<String> destinosSugeridos(Map<String, String> nombresDeLugares) {
    final r = <String>[
      for (final id in lugaresSeguros)
        if ((nombresDeLugares[id] ?? '').trim().isNotEmpty)
          nombresDeLugares[id]!.trim(),
      if (otroLugarSeguro.trim().isNotEmpty) otroLugarSeguro.trim(),
      if (vecinoQueRecibe != null && vecinoQueRecibe!.nombre.trim().isNotEmpty)
        'Campo de ${vecinoQueRecibe!.nombre.trim()} (vecino)',
    ];
    return r.toSet().toList();
  }

  factory PlanEmergencia.fromMap(Map<String, dynamic> map) {
    final lugares = (map['lugaresSeguros'] is List
            ? (map['lugaresSeguros'] as List).whereType<String>()
            : const <String>[])
        .where((s) => s.trim().isNotEmpty)
        .toSet()
        .toList();
    final contactos = (map['contactos'] is List
            ? (map['contactos'] as List)
            : const [])
        .map(ContactoEmergencia.desde)
        .whereType<ContactoEmergencia>()
        .take(maxContactos)
        .toList();
    return PlanEmergencia(
      lugaresSeguros: lugares,
      otroLugarSeguro: _texto(map['otroLugarSeguro'], 120),
      caminosQueSeCortan: _texto(map['caminosQueSeCortan'], 500),
      contactos: contactos,
      vecinoQueRecibe: ContactoEmergencia.desde(map['vecinoQueRecibe']),
      notaVecino: _texto(map['notaVecino'], 300),
      fechaActualizacion: map['fechaActualizacion'] is String
          ? DateTime.tryParse(map['fechaActualizacion'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'lugaresSeguros': lugaresSeguros,
        'otroLugarSeguro': otroLugarSeguro.trim(),
        'caminosQueSeCortan': caminosQueSeCortan.trim(),
        'contactos': [
          for (final c in contactos.where((c) => !c.vacio).take(maxContactos))
            c.toMap(),
        ],
        'vecinoQueRecibe':
            vecinoQueRecibe == null || vecinoQueRecibe!.vacio
                ? null
                : vecinoQueRecibe!.toMap(),
        'notaVecino': notaVecino.trim(),
        'fechaActualizacion': fechaActualizacion?.toIso8601String(),
      };

  static String _texto(dynamic v, int max) =>
      v is String ? _corto(v.trim(), max) : '';
}

String _corto(String s, int max) => s.length > max ? s.substring(0, max) : s;
