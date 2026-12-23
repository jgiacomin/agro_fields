import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/plan_usuario_model.dart';
import '../../services/plan_service.dart';
import '../../widgets/barra_campo.dart';
import '../produccion/produccion_estilo.dart';

/// GAP-PLAN-01: pantalla "Mi plan". Muestra el plan, qué incluye y, si es
/// Fundador, hasta cuándo es gratis y cuánto pagaría después. Durante la
/// prueba no se cobra (21/12/2026: después sí, con los precios decididos).
class MiPlanScreen extends StatefulWidget {
  const MiPlanScreen({super.key});

  @override
  State<MiPlanScreen> createState() => _MiPlanScreenState();
}

class _MiPlanScreenState extends State<MiPlanScreen> {
  PlanUsuario? plan;
  String? error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final p = await PlanService().planDe(uid);
      if (!mounted) return;
      setState(() => plan = p);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'No se pudo cargar tu plan (¿hay señal?).');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(title: const Text('Mi plan')),
      body: error != null
          ? Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error!, textAlign: TextAlign.center)))
          : plan == null
              ? const Center(child: CircularProgressIndicator())
              : _contenido(plan!),
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(etiqueta,
                style: const TextStyle(fontSize: 16, height: 1.4)),
          ),
          const SizedBox(width: 12),
          Text(valor,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _contenido(PlanUsuario p) {
    final hoy = DateTime.now();
    final efectivo = p.planEfectivo(hoy);
    final precio = textoPrecioUsd(PlanUsuario.precioUsd[efectivo] ?? 0);
    final fundadorPrecio = p.precioFundadorUsd();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TarjetaBlanca(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  efectivo == TipoPlan.esencial
                      ? 'Hoy tenés Esencial'
                      : nombrePlan(efectivo),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                if (p.esFundador && p.vigente(hoy))
                  Text(
                    p.fechaFin == null
                        ? 'Plan Fundador: gratis.'
                        : 'Plan Fundador: gratis hasta el ${fechaCorta(p.fechaFin!)}.',
                    style: const TextStyle(
                        color: EstiloProduccion.verde,
                        fontWeight: FontWeight.w600),
                  )
                else if (efectivo == TipoPlan.esencial)
                  const Text('Gratis para siempre.',
                      style: TextStyle(
                          fontSize: 16, color: EstiloProduccion.verde))
                else
                  Text(PlanUsuario.precioAnualUsd[efectivo] == null
                      ? 'US\$ $precio por mes (referencia).'
                      : 'US\$ $precio por mes o US\$ '
                          '${PlanUsuario.precioAnualUsd[efectivo]} por año '
                          '(referencia).'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const TituloSeccion('Qué incluye', icono: Icons.checklist),
        TarjetaBlanca(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                _fila('Campos, producción y cargar sin señal', 'Sí'),
                _fila('Personas invitadas',
                    textoLimite(PlanUsuario.personasInvitadas[efectivo])),
                _fila('Campos publicados en el Mercado',
                    textoLimite(PlanUsuario.camposPublicados[efectivo])),
                _fila('Espacio para fotos y papeles',
                    PlanUsuario.espacioArchivos[efectivo] ?? '-'),
              ],
            ),
          ),
        ),
        if (p.esFundador && fundadorPrecio != null) ...[
          const SizedBox(height: 16),
          EstadoVacio(
            icono: Icons.workspace_premium,
            texto: 'Gracias por ser Fundador. Tenés 5 años gratis, mientras '
                'uses la app y nos cuentes qué mejorar. Es personal: no se '
                'puede pasar a otro. Cuando terminen podés seguir en Esencial '
                'sin pagar, o quedarte en ${nombrePlan(p.plan)} por '
                'US\$ ${textoPrecioUsd(fundadorPrecio)} por mes (30% menos, el precio de '
                'lanzamiento). No se cobra nada sin avisarte.',
          ),
        ],
        if (!p.esFundador && efectivo == TipoPlan.esencial) ...[
          const SizedBox(height: 8),
          const _ElegirPlan(),
        ],
        const SizedBox(height: 16),
        const Text(
          'Durante la prueba no se cobra nada. Antes de cobrar, te avisamos.',
          style: TextStyle(fontSize: 13, color: EstiloProduccion.textoSuave),
        ),
      ],
    );
  }
}

/// 23/12/2026: cada uno toca a qué se dedica y ve un solo precio, el suyo.
/// Solo informa: todavía no se cobra, por eso no hay botón de pagar.
class _ElegirPlan extends StatefulWidget {
  const _ElegirPlan();

  @override
  State<_ElegirPlan> createState() => _ElegirPlanState();
}

class _ElegirPlanState extends State<_ElegirPlan> {
  TipoPlan _plan = TipoPlan.proProductor;
  bool _anual = false;

  static const _planes = [
    TipoPlan.proProductor,
    TipoPlan.proApicola,
    TipoPlan.proBroker,
    TipoPlan.businessInmobiliaria,
    TipoPlan.business,
  ];

  static String _dedicacion(TipoPlan p) => switch (p) {
        TipoPlan.proApicola => 'Apicultor',
        TipoPlan.proBroker => 'Broker',
        TipoPlan.businessInmobiliaria => 'Inmobiliaria',
        TipoPlan.business => 'Empresa o cooperativa',
        _ => 'Productor',
      };

  /// Los números salen de los límites del plan, para que no se contradigan.
  static List<String> _incluye(TipoPlan p) {
    final personas = PlanUsuario.personasInvitadas[p];
    final campos = PlanUsuario.camposPublicados[p];
    return [
      if (p == TipoPlan.proApicola) ...[
        'Hasta ${PlanUsuario.colmenasEsencial} colmenas es gratis, sin '
            'pagar nada',
        'Con este plan, colmenas sin límite',
      ],
      if (p != TipoPlan.proBroker)
        personas == null
            ? 'Personas invitadas sin límite'
            : 'Hasta $personas personas invitadas',
      if (p != TipoPlan.proApicola)
        campos == null
            ? 'Campos publicados sin límite'
            : 'Hasta $campos campos publicados',
      '${PlanUsuario.espacioArchivos[p]} para fotos y papeles',
      if (p == TipoPlan.proProductor) 'También incluye apicultura',
      if (p == TipoPlan.proBroker || p == TipoPlan.businessInmobiliaria)
        'Sin comisión por venta ni alquiler',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cada = _anual ? 'por año' : 'por mes';
    final precio = textoPrecioUsd((_anual
            ? PlanUsuario.precioAnualUsd[_plan]
            : PlanUsuario.precioUsd[_plan]) ??
        0);
    final lanzamiento = textoPrecioUsd(
        PlanUsuario.precioLanzamientoUsd(_plan, anual: _anual));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EtiquetaCampo('Si necesitás más, ¿a qué te dedicás?'),
        OpcionesTocar<TipoPlan>(
          opciones: _planes,
          elegida: _plan,
          etiqueta: _dedicacion,
          alElegir: (p) => setState(() => _plan = p),
        ),
        const EtiquetaCampo('¿Cómo te conviene pagar?'),
        OpcionesTocar<bool>(
          opciones: const [false, true],
          elegida: _anual,
          etiqueta: (a) => a ? 'Por año' : 'Por mes',
          alElegir: (a) => setState(() => _anual = a),
        ),
        const SizedBox(height: 14),
        TarjetaBlanca(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  nombrePlan(_plan),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    Text(
                      'US\$ $precio',
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: EstiloProduccion.terracota),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        cada,
                        style: const TextStyle(
                            fontSize: 17, color: EstiloProduccion.textoSuave),
                      ),
                    ),
                  ],
                ),
                Text(
                  _anual
                      ? 'Ahorrás US\$ ${PlanUsuario.ahorroAnualUsd(_plan)} '
                          'al año'
                      : 'Primer mes gratis para probar',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: EstiloProduccion.verde),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EstiloProduccion.terracotaClaro,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Los primeros 100 pagan US\$ $lanzamiento $cada, '
                    'mientras sigan suscriptos.',
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                ),
                const SizedBox(height: 6),
                for (final texto in _incluye(_plan))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check,
                            size: 22, color: EstiloProduccion.verde),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(texto,
                              style:
                                  const TextStyle(fontSize: 16, height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                // 23/12/2026: el que tiene campo y abejas paga un solo plan.
                if (_plan == TipoPlan.proApicola) ...[
                  const SizedBox(height: 14),
                  const Text(
                    '¿También tenés vacas o cultivos? Te conviene Pro '
                    'Productor: incluye todo.',
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  BotonGrande(
                    texto: 'Ver Pro Productor',
                    contorno: true,
                    onPressed: () =>
                        setState(() => _plan = TipoPlan.proProductor),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
