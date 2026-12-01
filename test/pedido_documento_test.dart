import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/activo_agro_test_data.dart';
import 'package:agro_fields/models/activos/activo_publico_model.dart';
import 'package:agro_fields/models/pedido_documento_model.dart';
import 'package:agro_fields/services/pedido_documento_service.dart';

/// MERC-3C (01/12/2026): documentos a pedido en el Mercado.
void main() {
  group('DocumentoMercado - lo que declara el aviso', () {
    test('la lista tiene las 11 claves de las reglas', () {
      expect(DocumentoMercado.claves, {
        'ubicacion', 'escritura', 'mensura', 'catastro', 'suelo', 'agua', 'otbn',
        'territorio', 'historial', 'emergencias', 'certificaciones',
      });
    });

    test('leer descarta claves raras y valores no válidos', () {
      final leido = DocumentoMercado.leer({
        'escritura': 'aPedido',
        'agua': 'sinInfo',
        'contrato': 'aPedido',
        'mensura': 'https://link',
        'suelo': 3,
      });
      expect(leido, {'escritura': 'aPedido', 'agua': 'sinInfo'});
      expect(DocumentoMercado.leer(null), isEmpty);
      expect(DocumentoMercado.leer('todo'), isEmpty);
    });

    test('nombre para mostrar', () {
      expect(DocumentoMercado.nombreDe('otbn'), 'Bosque nativo (OTBN)');
      expect(DocumentoMercado.nombreDe('otra'), 'otra');
    });
  });

  group('ActivoPublico - documentos declarados', () {
    test('sin documentos, el aviso no lleva la clave', () {
      final activo = ActivoAgroTestData.crearGranjaAvicola();
      final mapa = ActivoPublico.desdeActivo(activo).toMap();
      expect(mapa.containsKey('documentos'), isFalse);
    });

    test('con documentos, va solo la declaración (sin archivos)', () {
      final activo = ActivoAgroTestData.crearGranjaAvicola();
      final mapa = ActivoPublico.desdeActivo(activo, documentos: {
        'escritura': 'aPedido',
        'agua': 'sinInfo',
        'privado': 'aPedido',
      }).toMap();
      expect(mapa['documentos'], {'escritura': 'aPedido', 'agua': 'sinInfo'});
    });

    test('ida y vuelta por Firestore', () {
      final activo = ActivoAgroTestData.crearGranjaAvicola();
      final mapa = ActivoPublico.desdeActivo(activo,
          documentos: {'mensura': 'aPedido'}).toMap();
      final leido = ActivoPublico.fromMap(mapa, activo.activoId);
      expect(leido.documentos, {'mensura': 'aPedido'});
    });
  });

  group('PedidoDocumento', () {
    final nuevo = PedidoDocumento(
      pedidoId: '',
      campoId: 'a1',
      nombreCampo: 'La Tortuga',
      documento: 'escritura',
      interesadoId: 'comprador',
      interesadoNombre: 'Juan',
      responsableId: 'dueno',
      estado: EstadoPedidoDocumento.compartido,
      archivoRuta: 'pedidos_documento/x/a.pdf',
      fechaCreacion: DateTime(2026, 12, 1),
    );

    test('al crearlo siempre nace "pedido", sin archivo ni respuesta', () {
      final m = nuevo.toMapNuevo();
      expect(m['estado'], 'pedido');
      expect(m['archivoRuta'], isNull);
      expect(m['fechaRespuesta'], isNull);
      expect(m['fechaCreacion'], isA<Timestamp>());
      expect(m.keys.toSet(), {
        'campoId', 'nombreCampo', 'documento', 'interesadoId',
        'interesadoNombre', 'responsableId', 'estado', 'archivoRuta',
        'fechaCreacion', 'fechaRespuesta',
      });
    });

    test('fromMap lee lo guardado', () {
      final p = PedidoDocumento.fromMap({
        ...nuevo.toMapNuevo(),
        'estado': 'alEscriturar',
        'fechaRespuesta': Timestamp.fromDate(DateTime(2026, 12, 2)),
      }, 'pd1');
      expect(p.pedidoId, 'pd1');
      expect(p.estado, EstadoPedidoDocumento.alEscriturar);
      expect(p.activo, isTrue);
      expect(p.pendiente, isFalse);
      expect(p.fechaRespuesta, DateTime(2026, 12, 2));
      expect(p.nombreDocumento, 'Escritura');
      expect(p.textoParaInteresado, 'Se presenta al escriturar');
    });

    test('rechazado, revocado o cancelado: se puede volver a pedir', () {
      for (final e in [
        EstadoPedidoDocumento.rechazado,
        EstadoPedidoDocumento.revocado,
        EstadoPedidoDocumento.cancelado,
      ]) {
        final p = PedidoDocumento.fromMap(
            {...nuevo.toMapNuevo(), 'estado': e}, 'x');
        expect(p.activo, isFalse, reason: e);
      }
    });

    test('MERC-MAPA: lee el punto compartido', () {
      final p = PedidoDocumento.fromMap({
        ...nuevo.toMapNuevo(),
        'documento': 'ubicacion',
        'estado': 'compartido',
        'punto': {'lat': -27.4, 'lng': -59.1},
      }, 'pu1');
      expect(p.esUbicacion, isTrue);
      expect(p.tienePunto, isTrue);
      expect(p.puntoLat, -27.4);
      expect(p.nombreDocumento, 'Ubicación exacta');
      expect(nuevo.tienePunto, isFalse);
    });

    test('el archivo va a la carpeta de ese pedido, con nombre limpio', () {
      final ruta = PedidoDocumentoService.rutaArchivo(
          'pd1', 'mi escritura (1).pdf',
          ahora: DateTime.fromMillisecondsSinceEpoch(1234567));
      expect(ruta, 'pedidos_documento/pd1/1234567_mi_escritura__1_.pdf');
    });
  });
}
