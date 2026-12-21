import '../models/activos/unidad_productiva_model.dart';

/// AF-126 (03/12/2026): carga animal por potrero.
///
/// Pasa los animales a EV (equivalente vaca) con valores ORIENTATIVOS y
/// los compara con la receptividad que declara el productor (EV/ha).
/// No usa Firebase: se puede probar sin conexión.
///
/// Agro Fields no recomienda cuántos animales tener: solo muestra la
/// cuenta con los datos del productor.

/// Valores orientativos de EV por categoría (1 EV = una vaca de cría).
const Map<String, double> evPorCategoria = {
  'vaca': 1.0,
  'toro': 1.3,
  'novillo': 0.9,
  'vaquillona': 0.8,
  'novillito': 0.7,
  'ternero': 0.5,
  'ternera': 0.5,
};

/// Una categoría que no está en la tabla se cuenta como 1 EV (y se avisa).
const double evSinTabla = 1.0;

/// Hasta el 90 % de lo que aguanta: bien. Hasta el 110 %: justo.
const double limiteBien = 0.9;
const double limiteJusto = 1.1;

enum EstadoCarga { bien, justo, pasado, sinReceptividad, sinHectareas }

class CargaPotrero {
  final UnidadProductiva unidad;
  final int cabezas;
  final double ev;

  /// Categorías que no estaban en la tabla (se contaron como 1 EV).
  final Set<String> categoriasSinTabla;

  /// 21/12/2026: true si en el potrero hay solo vacas (cabezas = EV).
  final bool soloVacas;

  const CargaPotrero({
    required this.unidad,
    required this.cabezas,
    required this.ev,
    this.categoriasSinTabla = const {},
    this.soloVacas = false,
  });

  double? get hectareas =>
      (unidad.superficieHa ?? 0) > 0 ? unidad.superficieHa : null;

  double? get receptividad =>
      (unidad.receptividadEvHa ?? 0) > 0 ? unidad.receptividadEvHa : null;

  /// EV por hectárea. null si no hay hectáreas.
  double? get evPorHa => hectareas == null ? null : ev / hectareas!;

  /// Cuántos EV aguanta el potrero. null si falta algún dato.
  double? get evQueAguanta => hectareas == null || receptividad == null
      ? null
      : hectareas! * receptividad!;

  /// Carga sobre receptividad (1 = justo lo que aguanta).
  double? get proporcion =>
      evPorHa == null || receptividad == null ? null : evPorHa! / receptividad!;

  EstadoCarga get estado {
    if (hectareas == null) return EstadoCarga.sinHectareas;
    if (receptividad == null) return EstadoCarga.sinReceptividad;
    final p = proporcion!;
    if (p <= limiteBien) return EstadoCarga.bien;
    if (p <= limiteJusto) return EstadoCarga.justo;
    return EstadoCarga.pasado;
  }
}

class ResultadoCarga {
  final List<CargaPotrero> potreros;

  /// Animales que no dicen en qué potrero están.
  final int cabezasSinUbicacion;

  const ResultadoCarga({required this.potreros, this.cabezasSinUbicacion = 0});

  Set<String> get categoriasSinTabla =>
      {for (final p in potreros) ...p.categoriasSinTabla};

  bool get hayPasados => potreros.any((p) => p.estado == EstadoCarga.pasado);
}

double evDeCategoria(String categoria) =>
    evPorCategoria[categoria.trim().toLowerCase()] ?? evSinTabla;

bool categoriaEnTabla(String categoria) =>
    evPorCategoria.containsKey(categoria.trim().toLowerCase());

/// Calcula la carga de cada potrero.
///
/// [existenciasPorUnidad] es la suma de los rodeos de GANADERÍA:
/// unidadId -> categoría -> cabezas (lo que da calcularExistencias).
/// Las cantidades negativas (errores de carga) no se cuentan.
ResultadoCarga calcularCarga({
  required List<UnidadProductiva> unidades,
  required Map<String, Map<String, int>> existenciasPorUnidad,
}) {
  final porId = {for (final u in unidades) u.unidadId: u};
  final potreros = <CargaPotrero>[];
  var sinUbicacion = 0;

  existenciasPorUnidad.forEach((unidadId, categorias) {
    var cabezas = 0;
    var ev = 0.0;
    final sinTabla = <String>{};
    var soloVacas = true;
    categorias.forEach((categoria, cantidad) {
      if (cantidad <= 0) return;
      cabezas += cantidad;
      ev += cantidad * evDeCategoria(categoria);
      if (!categoriaEnTabla(categoria)) sinTabla.add(categoria);
      if (categoria.trim().toLowerCase() != 'vaca') soloVacas = false;
    });
    if (cabezas == 0) return;
    final unidad = porId[unidadId];
    if (unidad == null || unidad.estaArchivada) {
      sinUbicacion += cabezas;
      return;
    }
    potreros.add(CargaPotrero(
        unidad: unidad,
        cabezas: cabezas,
        ev: ev,
        categoriasSinTabla: sinTabla,
        soloVacas: soloVacas));
  });

  potreros.sort((a, b) =>
      a.unidad.nombre.toLowerCase().compareTo(b.unidad.nombre.toLowerCase()));
  return ResultadoCarga(potreros: potreros, cabezasSinUbicacion: sinUbicacion);
}

/// Suma las existencias de varios rodeos (unidad -> categoría -> cabezas).
Map<String, Map<String, int>> sumarExistencias(
    Iterable<Map<String, Map<String, int>>> rodeos) {
  final total = <String, Map<String, int>>{};
  for (final r in rodeos) {
    r.forEach((unidad, categorias) {
      final t = total.putIfAbsent(unidad, () => <String, int>{});
      categorias.forEach((c, n) => t[c] = (t[c] ?? 0) + n);
    });
  }
  return total;
}

// -----------------------------------------------------------------
// 21/12/2026: la carga dicha en vacas (decidido por el usuario el
// 16/12/2026). Muestra la cuenta; no dice qué hacer con los animales.
// -----------------------------------------------------------------

/// Pone los puntos de los miles a un número ya escrito: "1200,5" -> "1.200,5".
String conPuntosDeMiles(String numero) {
  final partes = numero.split(',');
  final entero = partes.first
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return [entero, ...partes.skip(1)].join(',');
}

String _vacas(int n) =>
    n == 1 ? '1 vaca' : '${conPuntosDeMiles('$n')} vacas';

/// Lo que se lee en grande de cada potrero.
///
/// [cuenta]: cuánto hay y para cuánto da. [remate]: cuántas entran, cuántas
/// hay de más o qué dato falta.
({String cuenta, String remate}) textoCargaEnVacas(CargaPotrero p) {
  // Se redondea para no prometer lugar que no hay: lo que hay, para
  // arriba; lo que aguanta, para abajo.
  final hay = (p.ev - 0.000001).ceil();
  final cabezas = p.cabezas == 1
      ? '1 cabeza'
      : '${conPuntosDeMiles('${p.cabezas}')} cabezas';
  final tenes = p.soloVacas
      ? 'Tenés ${_vacas(p.cabezas)}.'
      : 'Tenés $cabezas, el equivalente a ${_vacas(hay)}.';

  if (p.hectareas == null) {
    return (
      cuenta: tenes,
      remate: 'Faltan las hectáreas. Tocá acá para cargarlas.'
    );
  }
  final aguanta = p.evQueAguanta;
  if (aguanta == null) {
    return (
      cuenta: tenes,
      remate: 'Falta cuántas vacas por hectárea da. Tocá acá para cargarlo.'
    );
  }
  final daPara = (aguanta + 0.000001).floor();
  final diferencia = daPara - hay;
  final remate = diferencia == 0
      ? 'Está justo.'
      : diferencia > 0
          ? (diferencia == 1
              ? 'Entra 1 vaca más.'
              : 'Entran ${_vacas(diferencia)} más.')
          : (diferencia == -1
              ? 'Hay 1 vaca de más.'
              : 'Hay ${_vacas(-diferencia)} de más.');
  return (cuenta: '$tenes Da para ${_vacas(daPara)}.', remate: remate);
}
