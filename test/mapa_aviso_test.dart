import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/activo_agro_test_data.dart';
import 'package:agro_fields/models/activos/activo_publico_model.dart';

/// MERC-MAPA (01/12/2026): el mapa del aviso.
void main() {
  test('la zona redondea a la grilla de 0,05 grados', () {
    expect(MapaAviso.redondear(-27.4123), -27.4);
    expect(MapaAviso.redondear(-27.4389), -27.45);
    expect(MapaAviso.redondear(-59.1234), -59.1);
  });

  test('el campo siempre queda dentro del círculo de 5 km', () {
    // Lo más lejos que puede quedar el campo del centro redondeado es
    // media grilla en cada sentido: unos 3,9 km (menos que 5 km).
    const mediaGrillaKm = 0.025 * 111.32;
    final diagonal = mediaGrillaKm * 1.4143;
    expect(diagonal * 1000, lessThan(MapaAviso.radioZonaMetros));
  });

  test('sin punto marcado, el aviso no lleva mapa', () {
    final activo = ActivoAgroTestData.crearGranjaAvicola();
    final conMapa = activo.ubicacion.tieneCoordenadas;
    final mapa = ActivoPublico.desdeActivo(activo).toMap();
    expect(mapa.containsKey('mapa'), conMapa);
  });

  test('ida y vuelta del mapa por Firestore', () {
    final leido = ActivoPublico.fromMap({
      'mapa': {'lat': -27.45, 'lng': -59.1, 'exacta': false},
    }, 'a1');
    expect(leido.tieneMapa, isTrue);
    expect(leido.mapaLat, -27.45);
    expect(leido.mapaExacto, isFalse);
    expect(leido.toMap()['mapa'], {'lat': -27.45, 'lng': -59.1, 'exacta': false});
  });
}
