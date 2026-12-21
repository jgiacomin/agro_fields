import '../../models/activos/unidad_productiva_model.dart';

/// Campo con varias actividades (18/12/2026): cada actividad muestra solo
/// sus lugares y sus números. Son cuentas simples, sin pantalla, para poder
/// probarlas en test/actividades_campo_test.dart.

/// El orden en que se muestran siempre.
const List<String> ordenActividades = [
  'ganaderia',
  'agricultura',
  'avicultura',
  'piscicultura',
  'apicultura',
];

/// Las actividades del campo: las que marcó el dueño, las que tienen algo
/// cargado y, si ya hay un apiario, Apicultura.
List<String> actividadesDelCampo({
  required Iterable<String> declaradas,
  required Iterable<String> conCarga,
  required Iterable<UnidadProductiva> lugares,
}) {
  final todas = {
    ...declaradas,
    ...conCarga,
    if (lugares.any(
        (u) => !u.estaArchivada && u.tipo == TipoUnidadProductiva.apiario))
      'apicultura',
  };
  return [
    ...ordenActividades.where(todas.contains),
    ...todas.where((a) => !ordenActividades.contains(a)),
  ];
}

/// Los tipos de lugar propios de cada actividad. El primero es el que
/// viene elegido al cargar uno nuevo.
List<TipoUnidadProductiva> tiposDeLugar(String actividad) =>
    switch (actividad) {
      'ganaderia' => const [
          TipoUnidadProductiva.potrero,
          TipoUnidadProductiva.corral,
          TipoUnidadProductiva.tambo,
          TipoUnidadProductiva.otro,
        ],
      'agricultura' => const [TipoUnidadProductiva.lote],
      'avicultura' => const [TipoUnidadProductiva.galpon],
      'piscicultura' => const [TipoUnidadProductiva.estanque],
      'apicultura' => const [TipoUnidadProductiva.apiario],
      _ => const [TipoUnidadProductiva.otro],
    };

/// true si el lugar se muestra en esa actividad: porque es de los suyos o
/// porque ya tiene algo de esa actividad (por ejemplo, vacas en un lote).
bool esLugarDeActividad(
  UnidadProductiva u,
  String actividad, {
  Set<String> lugaresConCarga = const {},
}) =>
    tiposDeLugar(actividad).contains(u.tipo) ||
    (actividad == 'agricultura' &&
        u.tipo == TipoUnidadProductiva.invernadero) ||
    lugaresConCarga.contains(u.unidadId);
