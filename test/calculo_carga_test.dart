import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/unidad_productiva_model.dart';
import 'package:agro_fields/services/calculo_carga.dart';

/// AF-126 (03/12/2026): carga animal por potrero.
UnidadProductiva potrero(String id, {double? ha, double? rec, bool archivado = false}) =>
    UnidadProductiva(
      unidadId: id,
      activoAgroId: 'a1',
      tipo: TipoUnidadProductiva.potrero,
      nombre: 'Potrero $id',
      creadoPor: 'u',
      fechaCreacion: DateTime(2026, 12, 3),
      superficieHa: ha,
      receptividadEvHa: rec,
      estado: archivado
          ? EstadoUnidadProductiva.archivada
          : EstadoUnidadProductiva.activa,
    );

void main() {
  test('pasa los animales a EV con la tabla', () {
    final r = calcularCarga(unidades: [potrero('1', ha: 100, rec: 1)], existenciasPorUnidad: {
      '1': {'vaca': 40, 'ternero': 20, 'toro': 2},
    });
    final p = r.potreros.single;
    expect(p.cabezas, 62);
    expect(p.ev, closeTo(40 + 10 + 2.6, 0.001));
  });

  test('semáforo: bien, justo y pasado', () {
    CargaPotrero con(int vacas) => calcularCarga(
          unidades: [potrero('1', ha: 50, rec: 1)],
          existenciasPorUnidad: {'1': {'vaca': vacas}},
        ).potreros.single;
    expect(con(40).estado, EstadoCarga.bien); // 0,8 EV/ha
    expect(con(45).estado, EstadoCarga.bien); // 0,9 justo en el límite
    expect(con(50).estado, EstadoCarga.justo); // 1,0
    expect(con(55).estado, EstadoCarga.justo); // 1,1
    expect(con(60).estado, EstadoCarga.pasado); // 1,2
  });

  test('sin receptividad o sin hectáreas: sin información', () {
    final r = calcularCarga(
      unidades: [potrero('1', ha: 50), potrero('2', rec: 1)],
      existenciasPorUnidad: {
        '1': {'vaca': 10},
        '2': {'vaca': 10},
      },
    );
    expect(r.potreros[0].estado, EstadoCarga.sinReceptividad);
    expect(r.potreros[1].estado, EstadoCarga.sinHectareas);
    expect(r.potreros[1].evPorHa, isNull);
  });

  test('categoría propia cuenta como 1 EV y se avisa', () {
    final r = calcularCarga(unidades: [potrero('1', ha: 10, rec: 1)], existenciasPorUnidad: {
      '1': {'Vacas CUT': 4, 'Vaca': 2},
    });
    expect(r.potreros.single.ev, 6);
    expect(r.categoriasSinTabla, {'Vacas CUT'});
  });

  test('negativos no cuentan; sin potrero o archivado va a "sin ubicación"', () {
    final r = calcularCarga(
      unidades: [potrero('1', ha: 10, rec: 1), potrero('9', archivado: true)],
      existenciasPorUnidad: {
        '1': {'vaca': 5, 'toro': -2},
        'sin_ubicacion': {'vaca': 3},
        '9': {'novillo': 4},
      },
    );
    expect(r.potreros.single.cabezas, 5);
    expect(r.cabezasSinUbicacion, 7);
  });

  test('suma varios rodeos en el mismo potrero', () {
    final total = sumarExistencias([
      {'1': {'vaca': 10}},
      {'1': {'vaca': 5, 'toro': 1}, '2': {'novillo': 3}},
    ]);
    expect(total['1'], {'vaca': 15, 'toro': 1});
    expect(total['2'], {'novillo': 3});
  });

  test('cuántos EV aguanta el potrero', () {
    final p = calcularCarga(unidades: [potrero('1', ha: 50, rec: 0.8)], existenciasPorUnidad: {
      '1': {'vaca': 30},
    }).potreros.single;
    expect(p.evQueAguanta, closeTo(40, 0.001));
  });

  // 21/12/2026: la carga dicha en vacas.
  test('en vacas: entran, justo y de más', () {
    ({String cuenta, String remate}) con(int vacas, {double ha = 1200}) =>
        textoCargaEnVacas(calcularCarga(
          unidades: [potrero('1', ha: ha, rec: 0.8)],
          existenciasPorUnidad: {'1': {'vaca': vacas}},
        ).potreros.single);
    expect(con(50).cuenta, 'Tenés 50 vacas. Da para 960 vacas.');
    expect(con(50).remate, 'Entran 910 vacas más.');
    expect(con(959).remate, 'Entra 1 vaca más.');
    expect(con(960).remate, 'Está justo.');
    expect(con(963).remate, 'Hay 3 vacas de más.');
    expect(con(1, ha: 12500).cuenta, 'Tenés 1 vaca. Da para 10.000 vacas.');
  });

  test('en vacas: con otras categorías dice el equivalente', () {
    final t = textoCargaEnVacas(calcularCarga(
      unidades: [potrero('1', ha: 17, rec: 1)],
      existenciasPorUnidad: {
        '1': {'vaca': 10, 'ternero': 20},
      },
    ).potreros.single);
    expect(t.cuenta,
        'Tenés 30 cabezas, el equivalente a 20 vacas. Da para 17 vacas.');
    expect(t.remate, 'Hay 3 vacas de más.');
  });

  test('en vacas: dice qué dato falta', () {
    final r = calcularCarga(
      unidades: [potrero('1', ha: 50), potrero('2', rec: 1)],
      existenciasPorUnidad: {
        '1': {'vaca': 10},
        '2': {'vaca': 10},
      },
    );
    expect(textoCargaEnVacas(r.potreros[0]).remate, contains('vacas por hectárea'));
    expect(textoCargaEnVacas(r.potreros[1]).remate, contains('hectáreas'));
  });

  test('puntos de miles', () {
    expect(conPuntosDeMiles('50'), '50');
    expect(conPuntosDeMiles('1200'), '1.200');
    expect(conPuntosDeMiles('1234567,5'), '1.234.567,5');
  });
}
