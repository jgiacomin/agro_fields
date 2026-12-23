import 'package:cloud_firestore/cloud_firestore.dart';

/// GAP-PLAN-01 (16/11/2026): el plan de cada usuario.
///
/// Colección `planes_usuarios`, un documento por usuario (ID = usuario).
/// Solo el administrador la escribe (desde la consola de Firebase); cada
/// usuario lee la suya. Si no hay documento, el usuario es Esencial.
/// Durante la prueba no se cobra y los límites solo se informan. En 2027
/// se cobra con los precios de abajo (decidido 21/12/2026).
/// Pro Apícola (18/12/2026, Concepto 25.64): plan para el apicultor.
/// Va al final para no cambiar el orden de los que ya existían.
enum TipoPlan {
  esencial,
  proProductor,
  proBroker,
  business,
  businessInmobiliaria,
  proApicola,
}

/// Grupo de los Fundadores (10 en total, decidido 16/12/2026).
enum GrupoFundador { gestion, inmobiliaria }

class PlanUsuario {
  static const String coleccion = 'planes_usuarios';

  /// Meses de Pro gratis para los Fundadores (5 años, decidido 16/12/2026).
  static const int mesesFundador = 60;

  /// Meses de Pro gratis de prueba para cualquiera.
  static const int mesesPrueba = 1;

  /// Descuento de lanzamiento (16/12/2026): 30% menos para los primeros
  /// 100 que paguen, mientras sigan suscriptos. También para el Fundador
  /// que pasa a pagar al terminar sus 5 años.
  static const double descuentoFundador = 0.30;

  /// Precio de referencia en dólares por mes (decidido 16/12/2026).
  /// Pro Apícola: 4,99 por mes y 49 por año (18/12/2026, antes 10 y 99).
  static const Map<TipoPlan, num> precioUsd = {
    TipoPlan.esencial: 0,
    TipoPlan.proProductor: 15,
    TipoPlan.proBroker: 29,
    TipoPlan.business: 59,
    TipoPlan.businessInmobiliaria: 79,
    TipoPlan.proApicola: 4.99,
  };

  /// Precio por año en dólares: se pagan 10 meses y se usan 12 (decidido
  /// 22/12/2026). Pro Apícola tiene el suyo, porque el apicultor cobra
  /// cuando vende la miel.
  static const Map<TipoPlan, int> precioAnualUsd = {
    TipoPlan.proProductor: 150,
    TipoPlan.proBroker: 290,
    TipoPlan.business: 590,
    TipoPlan.businessInmobiliaria: 790,
    TipoPlan.proApicola: 49,
  };

  /// Lo que pagan los primeros 100, por mes o por año (23/12/2026: el 30%
  /// menos vale también en el pago anual). Se redondea a dólares enteros,
  /// salvo en el plan que tiene centavos (Pro Apícola).
  static num precioLanzamientoUsd(TipoPlan plan, {bool anual = false}) {
    final mensual = precioUsd[plan] ?? 0;
    final base = anual ? (precioAnualUsd[plan] ?? 0) : mensual;
    final conDescuento = base * (1 - descuentoFundador);
    return mensual is int
        ? conDescuento.round()
        : (conDescuento * 100).round() / 100;
  }

  /// Cuánto se ahorra pagando el año junto, en dólares enteros (para abajo,
  /// así nunca se promete de más).
  static int ahorroAnualUsd(TipoPlan plan) =>
      ((precioUsd[plan] ?? 0) * 12 - (precioAnualUsd[plan] ?? 0)).floor();

  /// Colmenas que entran gratis en Esencial (18/12/2026). Durante la
  /// prueba solo se informa.
  static const int colmenasEsencial = 30;

  /// Límites (null = sin límite). Durante la prueba solo se informan.
  static const Map<TipoPlan, int?> personasInvitadas = {
    TipoPlan.esencial: 2,
    TipoPlan.proProductor: 10,
    TipoPlan.proBroker: 1,
    TipoPlan.business: null,
    TipoPlan.businessInmobiliaria: 10,
    TipoPlan.proApicola: 10,
  };

  static const Map<TipoPlan, int?> camposPublicados = {
    TipoPlan.esencial: 1,
    TipoPlan.proProductor: 5,
    TipoPlan.proBroker: 15,
    TipoPlan.business: null,
    TipoPlan.businessInmobiliaria: null,
    TipoPlan.proApicola: 1,
  };

  static const Map<TipoPlan, String> espacioArchivos = {
    TipoPlan.esencial: '500 MB',
    TipoPlan.proProductor: '10 GB',
    TipoPlan.proBroker: '10 GB',
    TipoPlan.business: '50 GB',
    TipoPlan.businessInmobiliaria: '50 GB',
    TipoPlan.proApicola: '10 GB',
  };

  final String usuarioId;
  final TipoPlan plan;
  final GrupoFundador? grupoFundador;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const PlanUsuario({
    required this.usuarioId,
    this.plan = TipoPlan.esencial,
    this.grupoFundador,
    this.fechaInicio,
    this.fechaFin,
  });

  /// Plan por defecto cuando no hay nada cargado.
  factory PlanUsuario.esencial(String usuarioId) =>
      PlanUsuario(usuarioId: usuarioId);

  bool get esFundador => grupoFundador != null;

  /// true si el plan pago (o el período Fundador) sigue vigente hoy.
  bool vigente(DateTime hoy) =>
      plan == TipoPlan.esencial || fechaFin == null || !hoy.isAfter(fechaFin!);

  /// El plan que rige hoy: si venció, vuelve a Esencial.
  TipoPlan planEfectivo(DateTime hoy) =>
      vigente(hoy) ? plan : TipoPlan.esencial;

  /// Lo que pagaría por mes (en dólares) el Fundador al terminar el
  /// período gratis, con su descuento para siempre.
  num? precioFundadorUsd() =>
      esFundador ? precioLanzamientoUsd(plan) : null;

  /// Fin del período Fundador a partir del alta (5 años).
  static DateTime finFundador(DateTime inicio) =>
      DateTime(inicio.year + 5, inicio.month, inicio.day);

  Map<String, dynamic> toMap() => {
        'usuarioId': usuarioId,
        'plan': plan.name,
        'grupoFundador': grupoFundador?.name,
        'fechaInicio': fechaInicio == null ? null : Timestamp.fromDate(fechaInicio!),
        'fechaFin': fechaFin == null ? null : Timestamp.fromDate(fechaFin!),
      };

  /// Un valor desconocido se lee como Esencial (nunca como más).
  factory PlanUsuario.fromMap(Map<String, dynamic> map, String id) {
    TipoPlan plan = TipoPlan.esencial;
    for (final p in TipoPlan.values) {
      if (p.name == map['plan']) plan = p;
    }
    GrupoFundador? grupo;
    for (final g in GrupoFundador.values) {
      if (g.name == map['grupoFundador']) grupo = g;
    }
    return PlanUsuario(
      usuarioId: id,
      plan: plan,
      grupoFundador: grupo,
      fechaInicio: _fecha(map['fechaInicio']),
      fechaFin: _fecha(map['fechaFin']),
    );
  }

  static DateTime? _fecha(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}

String nombrePlan(TipoPlan p) {
  switch (p) {
    case TipoPlan.esencial:
      return 'Esencial (gratis)';
    case TipoPlan.proProductor:
      return 'Pro Productor';
    case TipoPlan.proBroker:
      return 'Pro Broker';
    case TipoPlan.business:
      return 'Business';
    case TipoPlan.businessInmobiliaria:
      return 'Business Inmobiliaria';
    case TipoPlan.proApicola:
      return 'Pro Apícola';
  }
}

/// 15 -> "15"; 4.99 -> "4,99".
String textoPrecioUsd(num n) =>
    n is int ? '$n' : n.toStringAsFixed(2).replaceAll('.', ',');

String textoLimite(int? n) => n == null ? 'Sin límite' : '$n';
