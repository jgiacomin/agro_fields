import 'package:agro_fields/core/utils/leer_numero.dart';
import 'package:flutter_test/flutter_test.dart';

/// 21/12/2026 (testers): los números se leen igual en todas las pantallas.
void main() {
  test('NUM-T1. Punto de miles y coma decimal', () {
    expect(leerNumeroCampo('1.200'), 1200);
    expect(leerNumeroCampo('2.390,5'), 2390.5);
    expect(leerNumeroCampo('6.000.000'), 6000000);
    expect(leerNumeroCampo('6,5'), 6.5);
    expect(leerNumeroCampo('1,200.50'), 1200.5);
  });

  test('NUM-T2. Punto decimal', () {
    expect(leerNumeroCampo('150.5'), 150.5);
    expect(leerNumeroCampo('0.8'), 0.8);
    expect(leerNumeroCampo('0.350'), 0.35);
  });

  test('NUM-T3. Con la unidad, espacios o el signo de pesos', () {
    expect(leerNumeroCampo('150 ha'), 150);
    expect(leerNumeroCampo('2.390 hectáreas'), 2390);
    expect(leerNumeroCampo(' 15 000 '), 15000);
    expect(leerNumeroCampo(r'$ 2500'), 2500);
    expect(leerPrimerNumero('22 km/h'), 22);
    expect(leerPrimerNumero('1.200 l'), 1200);
    expect(leerPrimerNumero('65%'), 65);
  });

  test('NUM-T4. Lo que no es un número', () {
    expect(leerNumeroCampo(''), isNull);
    expect(leerNumeroCampo('mucho'), isNull);
    expect(leerNumeroCampo('10 a 20'), isNull);
    expect(leerPrimerNumero('mucho'), isNull);
  });

  test('NUM-T5. Enteros (animales, colmenas)', () {
    expect(leerEnteroCampo('60'), 60);
    expect(leerEnteroCampo('1.200'), 1200);
    expect(leerEnteroCampo('2,5'), isNull);
    expect(leerEnteroCampo(''), isNull);
  });
}
