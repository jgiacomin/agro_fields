/// 21/12/2026 (testers): una sola forma de leer los números que escribe la
/// gente, para todas las pantallas. Antes "1.200" hectáreas se guardaba
/// como 1,2 en unas pantallas, y "150.5" como 1505 en otras.
///
/// - "1.200" y "2.390.000": el punto separa los miles.
/// - "1.200,5" y "6,5": la coma es el decimal.
/// - "150.5" y "0.8": si después del punto no hay 3 cifras, es decimal.
double? _convertir(String numero) {
  var t = numero;
  if (t.contains(',')) {
    if (t.lastIndexOf('.') > t.lastIndexOf(',')) {
      t = t.replaceAll(',', ''); // "1,200.50"
    } else {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    }
  } else if (RegExp(r'^-?[1-9]\d{0,2}(\.\d{3})+$').hasMatch(t)) {
    t = t.replaceAll('.', '');
  }
  return double.tryParse(t);
}

/// Lee un número, aunque termine con la unidad ("150 ha", "320 kg").
/// null = vacío o no es un número.
double? leerNumeroCampo(String texto) {
  final t = texto.replaceAll(RegExp(r'\s'), '');
  final m = RegExp(r'^\$?(-?\d[\d.,]*)[^\d]*$').firstMatch(t);
  return m == null ? null : _convertir(m.group(1)!);
}

/// Igual, pero solo números enteros ("1.200" animales).
int? leerEnteroCampo(String texto) {
  final n = leerNumeroCampo(texto);
  return n == null || n % 1 != 0 ? null : n.toInt();
}

/// El primer número de un texto libre ("22 km/h", "65%", "200 l").
double? leerPrimerNumero(String texto) {
  final m = RegExp(r'-?\d+([.,]\d+)*').firstMatch(texto);
  return m == null ? null : _convertir(m.group(0)!);
}
