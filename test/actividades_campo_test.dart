import 'package:agro_fields/models/activos/unidad_productiva_model.dart';
import 'package:agro_fields/screens/produccion/actividades_campo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UnidadProductiva lugar(String id, TipoUnidadProductiva tipo) =>
      UnidadProductiva(
        unidadId: id,
        activoAgroId: 'a1',
        tipo: tipo,
        nombre: id,
        creadoPor: 'dueno',
        fechaCreacion: DateTime(2026, 12, 18),
      );

  final potrero = lugar('potrero', TipoUnidadProductiva.potrero);
  final lote = lugar('lote', TipoUnidadProductiva.lote);
  final apiario = lugar('apiario', TipoUnidadProductiva.apiario);
  final campo = [potrero, lote, apiario];

  List<String> lugaresDe(String actividad, {Set<String> carga = const {}}) => [
        for (final u in campo)
          if (esLugarDeActividad(u, actividad, lugaresConCarga: carga))
            u.unidadId,
      ];

  group('Campo mixto con apicultura', () {
    test('cada actividad muestra solo sus lugares', () {
      expect(lugaresDe('ganaderia'), ['potrero']);
      expect(lugaresDe('agricultura'), ['lote']);
      expect(lugaresDe('apicultura'), ['apiario']);
    });

    test('si hay vacas en un lote, el lote se ve en Ganaderia', () {
      expect(lugaresDe('ganaderia', carga: {'lote'}), ['potrero', 'lote']);
    });

    test('un apiario cargado suma Apicultura, en el orden de siempre', () {
      expect(
        actividadesDelCampo(
          declaradas: ['agricultura', 'ganaderia'],
          conCarga: ['ganaderia'],
          lugares: campo,
        ),
        ['ganaderia', 'agricultura', 'apicultura'],
      );
    });

    test('un apiario archivado no suma Apicultura', () {
      expect(
        actividadesDelCampo(
          declaradas: ['ganaderia'],
          conCarga: const [],
          lugares: [apiario.archivar()],
        ),
        ['ganaderia'],
      );
    });

    test('un campo solo apicola sigue con una sola actividad', () {
      expect(
        actividadesDelCampo(
          declaradas: ['apicultura'],
          conCarga: const [],
          lugares: [apiario],
        ),
        ['apicultura'],
      );
    });
  });
}
