import 'package:cloud_firestore/cloud_firestore.dart';

import '../pedido_documento_model.dart';
import 'activo_agro_model_v2.dart';
import 'economia_activo_model.dart';

/// MERC-3D (01/12/2026): lo que aprendimos del aviso de Ischilín. Marcas
/// de la operación y mejoras del campo que se tocan para marcar. Las mismas
/// claves están en firestore.rules.
class AvisoExtras {
  static const condiciones = [
    ('negociable', 'Se escucha oferta'),
    ('financiacion', 'Acepta financiación'),
    ('tranqueraCerrada', 'Venta a tranquera cerrada'),
  ];

  static const mejoras = [
    ('casco', 'Casco'),
    ('galpones', 'Galpones'),
    ('agua', 'Perforaciones / agua'),
    ('maquinaria', 'Maquinaria'),
    ('luz', 'Luz'),
    ('pista', 'Pista'),
    ('alambrados', 'Alambrados'),
    ('corrales', 'Corrales'),
    ('silos', 'Silos'),
  ];

  /// AF-169 (02/12/2026): situación del título que declara quien publica
  /// (se elige una sola o ninguna). Las mismas claves están en
  /// firestore.rules. La explicación es orientativa: Agro Fields informa,
  /// no garantiza.
  static const titulos = [
    ('escriturado', 'Escriturado'),
    ('adjudicado', 'Adjudicado'),
    ('sucesion', 'En sucesión'),
    ('posesion', 'Solo posesión'),
  ];

  static String explicacionTitulo(String clave) {
    switch (clave) {
      case 'escriturado':
        return 'Tiene escritura a nombre de quien vende.';
      case 'adjudicado':
        return 'El campo fue adjudicado (por ejemplo, por una colonización '
            'o el Estado) y la escritura todavía no está hecha.';
      case 'sucesion':
        return 'El dueño falleció y la herencia está en trámite.';
      case 'posesion':
        return 'Se ocupa el campo, pero no hay título a nombre de quien vende.';
    }
    return '';
  }

  /// Lee la situación guardada: solo una clave conocida, o vacío.
  static String leerTitulo(dynamic valor) =>
      titulos.any((t) => t.$1 == valor) ? valor as String : '';

  static String nombre(String clave) {
    for (final (c, n) in [...condiciones, ...mejoras, ...titulos]) {
      if (c == clave) return n;
    }
    return clave;
  }

  /// Lee una lista guardada: solo claves conocidas, sin repetir y en el
  /// orden de la lista.
  static List<String> leer(dynamic valor, List<(String, String)> validas) {
    if (valor is! List) return const [];
    return [
      for (final (c, _) in validas)
        if (valor.contains(c)) c,
    ];
  }
}

/// MERC-MAPA (01/12/2026): el mapa del aviso. Por defecto se muestra la
/// zona (un círculo de 5 km) y no el punto exacto: el centro se redondea a
/// una grilla de 0,05° (unos 5,5 km), así el campo siempre queda dentro
/// del círculo pero no se puede ubicar el punto.
class MapaAviso {
  static const double radioZonaMetros = 5000;
  static const double paso = 0.05;

  static double redondear(double v) =>
      double.parse(((v / paso).round() * paso).toStringAsFixed(4));
}

/// Resumen público de un Activo Agro.
///
/// Es lo único que lee el marketplace (colección `activos_publicos`).
/// El ID del documento es el mismo `activoId` del expediente privado.
///
/// Regla: acá NO va nada privado (economía, documentos, suelo,
/// historial, participantes ni datos personales). Si se agrega un dato,
/// primero se decide si es publicable y se suma su prueba.
class ActivoPublico {

  final String activoId;
  final String nombre;
  final String descripcion;
  final String tipoActivo;

  final String pais;
  final String provincia;
  final String localidad;
  final double superficie;

  /// Solo el número general, sin el detalle de la evaluación.
  final int nivelConfianza;

  /// Solo el porcentaje, sin la lista de faltantes.
  final double madurezPorcentaje;

  /// Solo el nombre de cada actividad (ej: "Gallinas ponedoras").
  final List<String> producciones;

  final String propietarioId;

  /// borrador | pendienteRevision | publicado | pausado
  final String estadoPublicacion;

  /// Solo el administrador lo pone en true al aprobar.
  final bool visible;

  final DateTime ultimaActualizacion;

  /// GAP-MERC-01 Parte A: qué se ofrece y a qué precio (dato publicable
  /// que elige el dueño al publicar).
  final List<OfertaMercado> ofertas;

  /// GAP-MERC-01 Parte B: rutas de las fotos en la carpeta pública del
  /// campo (la primera es la portada). Son de la publicación.
  final List<String> fotos;

  /// PUB-DIRECTO (27/11/2026): el último cambio bajó el precio (el Mercado
  /// muestra "Bajó de precio").
  final bool bajoDePrecio;

  /// PUB-DIRECTO: quién hizo el último cambio del aviso (uid).
  final String ultimoCambioPor;

  /// AF-146 (27/11/2026): "¿Cómo están las hectáreas?" (declarado; 0 = sin dato).
  final double haLimpias;
  final double haAgricolas;
  final double haGanaderas;
  final double haMonte;

  /// MERC-3C (01/12/2026), parte L: qué documentos y datos declara el
  /// aviso (clave -> 'aPedido' o 'sinInfo'). Solo la declaración: ningún
  /// archivo. Ver DocumentoMercado.
  final Map<String, String> documentos;

  /// MERC-3D: marcas de la operación (ver AvisoExtras.condiciones).
  final List<String> condiciones;

  /// MERC-3D: mejoras del campo (ver AvisoExtras.mejoras).
  final List<String> mejoras;

  /// AF-169: situación del título declarada (ver AvisoExtras.titulos);
  /// vacío = sin informar.
  final String situacionTitulo;

  /// MERC-MAPA: centro del mapa del aviso (null = sin marcar). Si no es
  /// exacto, es el centro redondeado de la zona (ver MapaAviso).
  final double? mapaLat;
  final double? mapaLng;
  final bool mapaExacto;

  bool get tieneMapa => mapaLat != null && mapaLng != null;

  bool get tieneDistribucion =>
      haLimpias > 0 || haAgricolas > 0 || haGanaderas > 0 || haMonte > 0;

  const ActivoPublico({
    required this.activoId,
    required this.nombre,
    required this.descripcion,
    required this.tipoActivo,
    required this.pais,
    required this.provincia,
    required this.localidad,
    required this.superficie,
    required this.nivelConfianza,
    required this.madurezPorcentaje,
    required this.producciones,
    required this.propietarioId,
    required this.estadoPublicacion,
    required this.visible,
    required this.ultimaActualizacion,
    this.ofertas = const [],
    this.fotos = const [],
    this.bajoDePrecio = false,
    this.ultimoCambioPor = '',
    this.haLimpias = 0,
    this.haAgricolas = 0,
    this.haGanaderas = 0,
    this.haMonte = 0,
    this.documentos = const {},
    this.condiciones = const [],
    this.mejoras = const [],
    this.situacionTitulo = '',
    this.mapaLat,
    this.mapaLng,
    this.mapaExacto = false,
  });

  /// Arma el resumen a partir del expediente, copiando solo lo publicable.
  /// Siempre nace pendiente de revisión y no visible.
  /// GAP-MERC-01 Parte D: [actividades] son las actividades reales del
  /// campo; si no vienen, se usan las del expediente (como antes).
  factory ActivoPublico.desdeActivo(ActivoAgroV2 activo,
      {List<String> fotos = const [],
      List<String>? actividades,
      bool directo = false,
      bool bajoDePrecio = false,
      String ultimoCambioPor = '',
      Map<String, String> documentos = const {},
      List<String> condiciones = const [],
      List<String> mejoras = const [],
      String situacionTitulo = '',
      bool mapaExacto = false}) {
    final u = activo.ubicacion;
    final conMapa = u.tieneCoordenadas;
    return ActivoPublico(
      activoId: activo.activoId,
      nombre: activo.nombre,
      descripcion: activo.descripcion,
      tipoActivo: activo.tipoActivo.name,
      pais: activo.ubicacion.pais,
      provincia: activo.ubicacion.provincia,
      localidad: activo.ubicacion.localidad,
      superficie: activo.ubicacion.superficie,
      nivelConfianza: activo.confianza.nivelGeneral,
      madurezPorcentaje: activo.madurez.porcentaje,
      producciones: actividades ??
          activo.producciones.map((p) => p.actividad).toList(),
      // GAP-BROKER-01: quien atiende las consultas (dueño o broker).
      propietarioId: activo.contactoMercadoId,
      // PUB-DIRECTO: quien está habilitado publica directo.
      estadoPublicacion: directo ? 'publicado' : 'pendienteRevision',
      visible: directo,
      ultimaActualizacion: DateTime.now(),
      ofertas: activo.economia.ofertas,
      fotos: fotos,
      bajoDePrecio: bajoDePrecio,
      ultimoCambioPor: ultimoCambioPor,
      haLimpias: activo.ubicacion.haLimpias,
      haAgricolas: activo.ubicacion.haAgricolas,
      haGanaderas: activo.ubicacion.haGanaderas,
      haMonte: activo.ubicacion.haMonte,
      documentos: DocumentoMercado.leer(documentos),
      condiciones: AvisoExtras.leer(condiciones, AvisoExtras.condiciones),
      mejoras: AvisoExtras.leer(mejoras, AvisoExtras.mejoras),
      situacionTitulo: AvisoExtras.leerTitulo(situacionTitulo),
      mapaLat: !conMapa
          ? null
          : mapaExacto
              ? u.latitud
              : MapaAviso.redondear(u.latitud),
      mapaLng: !conMapa
          ? null
          : mapaExacto
              ? u.longitud
              : MapaAviso.redondear(u.longitud),
      mapaExacto: conMapa && mapaExacto,
    );
  }

  factory ActivoPublico.fromMap(Map<String, dynamic> map, String id) {
    return ActivoPublico(
      activoId: id,
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      tipoActivo: map['tipoActivo'] ?? '',
      pais: map['pais'] ?? '',
      provincia: map['provincia'] ?? '',
      localidad: map['localidad'] ?? '',
      superficie: (map['superficie'] as num?)?.toDouble() ?? 0,
      nivelConfianza: (map['nivelConfianza'] as num?)?.toInt() ?? 0,
      madurezPorcentaje:
          (map['madurezPorcentaje'] as num?)?.toDouble() ?? 0,
      producciones: List<String>.from(map['producciones'] ?? const []),
      propietarioId: map['propietarioId'] ?? '',
      estadoPublicacion: map['estadoPublicacion'] ?? 'borrador',
      visible: map['visible'] == true,
      ultimaActualizacion: _leerFecha(map['ultimaActualizacion']),
      ofertas: OfertaMercado.listaDesde(map['ofertas']),
      fotos: map['fotos'] is List
          ? List<String>.from((map['fotos'] as List).whereType<String>())
          : const [],
      bajoDePrecio: map['bajoDePrecio'] == true,
      haLimpias: _ha(map['hectareas'], 'limpias'),
      haAgricolas: _ha(map['hectareas'], 'agricolas'),
      haGanaderas: _ha(map['hectareas'], 'ganaderas'),
      haMonte: _ha(map['hectareas'], 'monte'),
      ultimoCambioPor: map['ultimoCambioPor'] is String
          ? map['ultimoCambioPor'] as String
          : '',
      documentos: DocumentoMercado.leer(map['documentos']),
      condiciones:
          AvisoExtras.leer(map['condiciones'], AvisoExtras.condiciones),
      mejoras: AvisoExtras.leer(map['mejoras'], AvisoExtras.mejoras),
      situacionTitulo: AvisoExtras.leerTitulo(map['situacionTitulo']),
      mapaLat: _mapa(map['mapa'], 'lat'),
      mapaLng: _mapa(map['mapa'], 'lng'),
      mapaExacto: map['mapa'] is Map && map['mapa']['exacta'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'activoId': activoId,
      'nombre': nombre,
      'descripcion': descripcion,
      'tipoActivo': tipoActivo,
      'pais': pais,
      'provincia': provincia,
      'localidad': localidad,
      'superficie': superficie,
      'nivelConfianza': nivelConfianza,
      'madurezPorcentaje': madurezPorcentaje,
      'producciones': producciones,
      'propietarioId': propietarioId,
      'estadoPublicacion': estadoPublicacion,
      'visible': visible,
      'ultimaActualizacion': Timestamp.fromDate(ultimaActualizacion),
      'ofertas': ofertas.map((o) => o.toMap()).toList(),
      'fotos': fotos,
      'bajoDePrecio': bajoDePrecio,
      if (ultimoCambioPor.isNotEmpty) 'ultimoCambioPor': ultimoCambioPor,
      if (tieneDistribucion)
        'hectareas': {
          if (haLimpias > 0) 'limpias': haLimpias,
          if (haAgricolas > 0) 'agricolas': haAgricolas,
          if (haGanaderas > 0) 'ganaderas': haGanaderas,
          if (haMonte > 0) 'monte': haMonte,
        },
      if (documentos.isNotEmpty) 'documentos': documentos,
      if (condiciones.isNotEmpty) 'condiciones': condiciones,
      if (mejoras.isNotEmpty) 'mejoras': mejoras,
      if (situacionTitulo.isNotEmpty) 'situacionTitulo': situacionTitulo,
      if (tieneMapa)
        'mapa': {'lat': mapaLat, 'lng': mapaLng, 'exacta': mapaExacto},
    };
  }

  static double? _mapa(dynamic mapa, String clave) {
    if (mapa is! Map) return null;
    final v = mapa[clave];
    return v is num ? v.toDouble() : null;
  }

  static double _ha(dynamic mapa, String clave) {
    if (mapa is! Map) return 0;
    final v = mapa[clave];
    return v is num ? v.toDouble() : 0;
  }

  static DateTime _leerFecha(dynamic valor) {
    if (valor is Timestamp) {
      return valor.toDate();
    }
    if (valor is DateTime) {
      return valor;
    }
    if (valor is String) {
      return DateTime.tryParse(valor) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
