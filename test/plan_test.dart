import 'package:agro_fields/models/plan_usuario_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// GAP-PLAN-01: plan del usuario (sin Firebase).
void main() {
  final hoy = DateTime(2027, 3, 1);

  test('PLAN-T1. Sin nada cargado, el usuario es Esencial y gratis', () {
    final p = PlanUsuario.esencial('u1');
    expect(p.plan, TipoPlan.esencial);
    expect(p.esFundador, isFalse);
    expect(PlanUsuario.precioUsd[p.planEfectivo(hoy)], 0);
  });

  test('PLAN-T2. Precios decididos: 15, 29, 59, 79 y 4,99 apicola', () {
    expect(PlanUsuario.precioUsd[TipoPlan.proProductor], 15);
    expect(PlanUsuario.precioUsd[TipoPlan.proBroker], 29);
    expect(PlanUsuario.precioUsd[TipoPlan.business], 59);
    expect(PlanUsuario.precioUsd[TipoPlan.businessInmobiliaria], 79);
    expect(PlanUsuario.precioUsd[TipoPlan.proApicola], 4.99);
    expect(PlanUsuario.precioAnualUsd[TipoPlan.proApicola], 49);
    expect(textoPrecioUsd(4.99), '4,99');
    expect(textoPrecioUsd(15), '15');
  });

  test('PLAN-T2b. Pago anual y precio de los primeros 100', () {
    expect(PlanUsuario.precioAnualUsd[TipoPlan.proProductor], 150);
    expect(PlanUsuario.precioAnualUsd[TipoPlan.proBroker], 290);
    expect(PlanUsuario.precioAnualUsd[TipoPlan.business], 590);
    expect(PlanUsuario.precioAnualUsd[TipoPlan.businessInmobiliaria], 790);

    num anual(TipoPlan p) => PlanUsuario.precioLanzamientoUsd(p, anual: true);
    expect(anual(TipoPlan.proProductor), 105);
    expect(anual(TipoPlan.proBroker), 203);
    expect(anual(TipoPlan.business), 413);
    expect(anual(TipoPlan.businessInmobiliaria), 553);
    expect(textoPrecioUsd(anual(TipoPlan.proApicola)), '34,30');

    expect(PlanUsuario.precioLanzamientoUsd(TipoPlan.proProductor), 11);
    expect(PlanUsuario.precioLanzamientoUsd(TipoPlan.proApicola), 3.49);
    expect(PlanUsuario.ahorroAnualUsd(TipoPlan.proProductor), 30);
    expect(PlanUsuario.ahorroAnualUsd(TipoPlan.proApicola), 10);
  });

  test('PLAN-T3. Fundador: 5 años gratis y después 30% de descuento', () {
    final inicio = DateTime(2027, 1, 15);
    final p = PlanUsuario(
      usuarioId: 'u1',
      plan: TipoPlan.proProductor,
      grupoFundador: GrupoFundador.gestion,
      fechaInicio: inicio,
      fechaFin: PlanUsuario.finFundador(inicio),
    );
    expect(p.fechaFin, DateTime(2032, 1, 15));
    expect(p.precioFundadorUsd(), 11);
    final broker = PlanUsuario(
        usuarioId: 'u2', plan: TipoPlan.proBroker, grupoFundador: GrupoFundador.inmobiliaria);
    expect(broker.precioFundadorUsd(), 20);
    final apicultor = PlanUsuario(
        usuarioId: 'u3', plan: TipoPlan.proApicola, grupoFundador: GrupoFundador.gestion);
    expect(apicultor.precioFundadorUsd(), 3.49);
  });

  test('PLAN-T4. Al vencer el período, vuelve a Esencial', () {
    final p = PlanUsuario(
      usuarioId: 'u1',
      plan: TipoPlan.proProductor,
      grupoFundador: GrupoFundador.gestion,
      fechaFin: DateTime(2028, 1, 15),
    );
    expect(p.planEfectivo(DateTime(2027, 6, 1)), TipoPlan.proProductor);
    expect(p.planEfectivo(DateTime(2028, 1, 15)), TipoPlan.proProductor);
    expect(p.planEfectivo(DateTime(2028, 1, 16)), TipoPlan.esencial);
  });

  test('PLAN-T5. Límites del Esencial: 2 personas, 1 campo, 500 MB', () {
    expect(PlanUsuario.personasInvitadas[TipoPlan.esencial], 2);
    expect(PlanUsuario.camposPublicados[TipoPlan.esencial], 1);
    expect(PlanUsuario.espacioArchivos[TipoPlan.esencial], '500 MB');
    expect(textoLimite(null), 'Sin límite');
  });

  test('PLAN-T6. Ida y vuelta y valores raros se leen como Esencial', () {
    final p = PlanUsuario(
        usuarioId: 'u1', plan: TipoPlan.business, fechaInicio: DateTime(2027, 1, 1));
    final m = p.toMap();
    expect(m['fechaInicio'], isA<Timestamp>());
    expect(PlanUsuario.fromMap(m, 'u1').plan, TipoPlan.business);
    final raro = PlanUsuario.fromMap({'plan': 'oro', 'grupoFundador': 'x'}, 'u1');
    expect(raro.plan, TipoPlan.esencial);
    expect(raro.esFundador, isFalse);
  });
}
