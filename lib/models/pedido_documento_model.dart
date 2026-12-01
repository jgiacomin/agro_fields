import 'package:cloud_firestore/cloud_firestore.dart';

/// MERC-3C (01/12/2026), parte L: lista fija de documentos y datos que un
/// aviso del Mercado puede declarar. Cada uno queda "a pedido" (existe, se
/// muestra solo a quien lo pide y el responsable acepta) o "sin
/// información". Las mismas claves están en firestore.rules.
class DocumentoMercado {
  final String clave;
  final String nombre;

  const DocumentoMercado(this.clave, this.nombre);

  static const aPedido = 'aPedido';
  static const sinInfo = 'sinInfo';

  /// MERC-MAPA: la ubicación exacta se comparte con el punto del mapa
  /// (no con un archivo).
  static const ubicacion = 'ubicacion';

  static const lista = [
    DocumentoMercado(ubicacion, 'Ubicación exacta'),
    DocumentoMercado('escritura', 'Escritura'),
    DocumentoMercado('mensura', 'Plano de mensura'),
    DocumentoMercado('catastro', 'Catastro / impuesto inmobiliario'),
    DocumentoMercado('suelo', 'Clase de suelo'),
    DocumentoMercado('agua', 'Agua'),
    DocumentoMercado('otbn', 'Bosque nativo (OTBN)'),
    DocumentoMercado('territorio', 'Desmonte e historia del territorio'),
    DocumentoMercado('historial', 'Historial productivo'),
    DocumentoMercado('emergencias', 'Emergencias'),
    DocumentoMercado('certificaciones', 'Certificaciones'),
  ];

  static final Set<String> claves = {for (final d in lista) d.clave};

  static String nombreDe(String clave) {
    for (final d in lista) {
      if (d.clave == clave) return d.nombre;
    }
    return clave;
  }

  /// Lee la declaración guardada: solo claves conocidas y valores válidos
  /// (lo demás se descarta).
  static Map<String, String> leer(dynamic valor) {
    if (valor is! Map) return const {};
    return {
      for (final e in valor.entries)
        if (claves.contains(e.key) &&
            (e.value == aPedido || e.value == sinInfo))
          e.key.toString(): e.value as String,
    };
  }
}

/// MERC-3C, parte K: estados de un pedido de documento.
class EstadoPedidoDocumento {
  static const pedido = 'pedido';
  static const compartido = 'compartido';
  static const alEscriturar = 'alEscriturar';
  static const rechazado = 'rechazado';
  static const revocado = 'revocado';
  static const cancelado = 'cancelado';

  /// Mientras está en uno de estos, no se vuelve a pedir lo mismo.
  static const activos = [pedido, compartido, alEscriturar];
}

/// MERC-3C, parte K: un interesado pide un documento declarado "a pedido".
/// Colección `pedidos_documento`. El archivo (si se comparte) va a
/// Storage en `pedidos_documento/{pedidoId}/...` y lo ve solo ese
/// interesado mientras el pedido esté "compartido".
class PedidoDocumento {
  final String pedidoId;
  final String campoId;
  final String nombreCampo;
  final String documento;
  final String interesadoId;
  final String interesadoNombre;

  /// Quien atiende el aviso (dueño o broker) cuando se hizo el pedido.
  final String responsableId;
  final String estado;
  final String? archivoRuta;

  /// MERC-MAPA: el punto exacto, cuando se comparte la ubicación.
  final double? puntoLat;
  final double? puntoLng;
  final DateTime fechaCreacion;
  final DateTime? fechaRespuesta;

  const PedidoDocumento({
    required this.pedidoId,
    required this.campoId,
    required this.nombreCampo,
    required this.documento,
    required this.interesadoId,
    required this.interesadoNombre,
    required this.responsableId,
    required this.estado,
    this.archivoRuta,
    this.puntoLat,
    this.puntoLng,
    required this.fechaCreacion,
    this.fechaRespuesta,
  });

  String get nombreDocumento => DocumentoMercado.nombreDe(documento);

  bool get activo => EstadoPedidoDocumento.activos.contains(estado);

  bool get pendiente => estado == EstadoPedidoDocumento.pedido;

  bool get esUbicacion => documento == DocumentoMercado.ubicacion;

  bool get tienePunto => puntoLat != null && puntoLng != null;

  /// Lo que ve el interesado.
  String get textoParaInteresado => switch (estado) {
        EstadoPedidoDocumento.pedido => 'Pedido · esperando respuesta',
        EstadoPedidoDocumento.compartido => 'Compartido con vos',
        EstadoPedidoDocumento.alEscriturar => 'Se presenta al escriturar',
        EstadoPedidoDocumento.rechazado => 'No por ahora',
        EstadoPedidoDocumento.revocado => 'Ya no está compartido',
        EstadoPedidoDocumento.cancelado => 'Cancelaste el pedido',
        _ => estado,
      };

  /// Lo que ve quien atiende el aviso.
  String get textoParaResponsable => switch (estado) {
        EstadoPedidoDocumento.pedido => 'Esperando tu respuesta',
        EstadoPedidoDocumento.compartido => 'Lo compartiste',
        EstadoPedidoDocumento.alEscriturar => 'Se presenta al escriturar',
        EstadoPedidoDocumento.rechazado => 'Respondiste "No por ahora"',
        EstadoPedidoDocumento.revocado => 'Dejaste de compartirlo',
        EstadoPedidoDocumento.cancelado => 'El interesado lo canceló',
        _ => estado,
      };

  factory PedidoDocumento.fromMap(Map<String, dynamic> map, String id) {
    return PedidoDocumento(
      pedidoId: id,
      campoId: map['campoId'] as String? ?? '',
      nombreCampo: map['nombreCampo'] as String? ?? '',
      documento: map['documento'] as String? ?? '',
      interesadoId: map['interesadoId'] as String? ?? '',
      interesadoNombre: map['interesadoNombre'] as String? ?? '',
      responsableId: map['responsableId'] as String? ?? '',
      estado: map['estado'] as String? ?? EstadoPedidoDocumento.pedido,
      archivoRuta: map['archivoRuta'] as String?,
      puntoLat: _num(map['punto'], 'lat'),
      puntoLng: _num(map['punto'], 'lng'),
      fechaCreacion: _fecha(map['fechaCreacion']) ?? DateTime.now(),
      fechaRespuesta: _fecha(map['fechaRespuesta']),
    );
  }

  /// Lo que se guarda al crear el pedido (siempre nace "pedido", sin
  /// archivo ni respuesta).
  Map<String, dynamic> toMapNuevo() => {
        'campoId': campoId,
        'nombreCampo': nombreCampo,
        'documento': documento,
        'interesadoId': interesadoId,
        'interesadoNombre': interesadoNombre,
        'responsableId': responsableId,
        'estado': EstadoPedidoDocumento.pedido,
        'archivoRuta': null,
        'fechaCreacion': Timestamp.fromDate(fechaCreacion),
        'fechaRespuesta': null,
      };

  static double? _num(dynamic m, String clave) {
    if (m is! Map) return null;
    final v = m[clave];
    return v is num ? v.toDouble() : null;
  }

  static DateTime? _fecha(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
  }
}
