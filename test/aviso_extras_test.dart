import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/activo_agro_test_data.dart';
import 'package:agro_fields/models/activos/activo_publico_model.dart';

/// MERC-3D (01/12/2026): condiciones y mejoras del aviso (caso Ischilín).
void main() {
  test('las claves coinciden con las reglas', () {
    expect([for (final (c, _) in AvisoExtras.condiciones) c],
        ['negociable', 'financiacion', 'tranqueraCerrada']);
    expect([for (final (c, _) in AvisoExtras.mejoras) c], [
      'casco', 'galpones', 'agua', 'maquinaria', 'luz', 'pista',
      'alambrados', 'corrales', 'silos',
    ]);
  });

  test('leer descarta lo inventado, no repite y respeta el orden', () {
    expect(
        AvisoExtras.leer(['silos', 'pileta', 'casco', 'casco'],
            AvisoExtras.mejoras),
        ['casco', 'silos']);
    expect(AvisoExtras.leer('casco', AvisoExtras.mejoras), isEmpty);
    expect(AvisoExtras.leer(null, AvisoExtras.condiciones), isEmpty);
  });

  test('nombre para mostrar', () {
    expect(AvisoExtras.nombre('tranqueraCerrada'), 'Venta a tranquera cerrada');
    expect(AvisoExtras.nombre('agua'), 'Perforaciones / agua');
  });

  test('sin marcas, el aviso no lleva las claves; con marcas, sí', () {
    final activo = ActivoAgroTestData.crearGranjaAvicola();
    final vacio = ActivoPublico.desdeActivo(activo).toMap();
    expect(vacio.containsKey('condiciones'), isFalse);
    expect(vacio.containsKey('mejoras'), isFalse);

    final mapa = ActivoPublico.desdeActivo(activo,
        condiciones: ['financiacion', 'otra'],
        mejoras: ['luz', 'galpones']).toMap();
    expect(mapa['condiciones'], ['financiacion']);
    expect(mapa['mejoras'], ['galpones', 'luz']);

    final leido = ActivoPublico.fromMap(mapa, activo.activoId);
    expect(leido.condiciones, ['financiacion']);
    expect(leido.mejoras, ['galpones', 'luz']);
  });
}
