import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/activo_publico_model.dart';
import 'package:agro_fields/services/novedades_mercado_service.dart';

/// AF-161 (01/12/2026): campanita del Mercado.
ActivoPublico _campo(String id,
    {String dueno = 'otro',
    String cambio = '',
    required DateTime fecha,
    bool bajo = false,
    String operacion = 'venta'}) {
  return ActivoPublico.fromMap({
    'nombre': 'Campo $id',
    'propietarioId': dueno,
    'ultimoCambioPor': cambio,
    'estadoPublicacion': 'publicado',
    'visible': true,
    'ultimaActualizacion': fecha,
    'bajoDePrecio': bajo,
    'ofertas': [
      {'operacion': operacion, 'precio': 100, 'moneda': 'USD', 'precioPor': 'total'},
    ],
  }, id);
}

void main() {
  final ahora = DateTime(2026, 12, 1, 12);
  final visto = DateTime(2026, 11, 30);

  test('avisa lo nuevo desde la última vez, el más nuevo primero', () {
    final lista = NovedadesMercadoService.calcular([
      _campo('a', fecha: DateTime(2026, 11, 29)),
      _campo('b', fecha: DateTime(2026, 11, 30, 10)),
      _campo('c', fecha: DateTime(2026, 12, 1, 9), bajo: true),
    ], uid: 'yo', desde: visto, ahora: ahora);
    expect([for (final n in lista) n.campo.activoId], ['c', 'b']);
    expect(lista.first.etiqueta, 'Bajó de precio');
    expect(lista.last.etiqueta, 'Nuevo o con cambios');
  });

  test('no avisa de mis avisos ni de lo que cambié yo', () {
    final lista = NovedadesMercadoService.calcular([
      _campo('a', dueno: 'yo', fecha: DateTime(2026, 12, 1)),
      _campo('b', cambio: 'yo', fecha: DateTime(2026, 12, 1)),
      _campo('c', fecha: DateTime(2026, 12, 1)),
    ], uid: 'yo', desde: visto, ahora: ahora);
    expect([for (final n in lista) n.campo.activoId], ['c']);
  });

  test('con intereses, solo esas operaciones', () {
    final lista = NovedadesMercadoService.calcular([
      _campo('a', fecha: DateTime(2026, 12, 1), operacion: 'venta'),
      _campo('b', fecha: DateTime(2026, 12, 1), operacion: 'alquiler'),
    ], uid: 'yo', desde: visto, intereses: {'alquiler'}, ahora: ahora);
    expect([for (final n in lista) n.campo.activoId], ['b']);
  });

  test('la primera vez muestra los últimos 7 días', () {
    final lista = NovedadesMercadoService.calcular([
      _campo('a', fecha: DateTime(2026, 11, 20)),
      _campo('b', fecha: DateTime(2026, 11, 28)),
    ], uid: 'yo', desde: null, ahora: ahora);
    expect([for (final n in lista) n.campo.activoId], ['b']);
  });
}
