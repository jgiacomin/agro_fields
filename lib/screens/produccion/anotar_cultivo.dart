import 'package:flutter/material.dart';

import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../economia/nuevo_gasto_screen.dart';
import 'detalle_cultivo_screen.dart';
import 'produccion_estilo.dart';
import 'registrar_aplicacion_screen.dart';
import 'registrar_monitoreo_screen.dart';

/// Carga fácil (16/12/2026): "+ Anotar lo que hiciste" en un cultivo.
/// Muestra botones grandes con lo que se hace en el campo y abre la
/// pantalla que ya existía para cada cosa. Devuelve true si se guardó algo.
enum _QueHiciste { siembra, aplicacion, recorrida, cosecha, gasto }

Future<bool> anotarLoQueHiciste(
    BuildContext context, GrupoProductivo cultivo) async {
  final eleccion = await showModalBottomSheet<_QueHiciste>(
    context: context,
    backgroundColor: EstiloProduccion.fondo,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Qué hiciste?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: EstiloProduccion.texto,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              cultivo.nombre,
              style: const TextStyle(
                  fontSize: 16, color: EstiloProduccion.textoSuave),
            ),
            const SizedBox(height: 16),
            Row(children: [
              _boton(ctx, _QueHiciste.siembra, Icons.grass, 'Siembra',
                  'semilla y hectáreas'),
              const SizedBox(width: 10),
              _boton(ctx, _QueHiciste.aplicacion, Icons.water_drop_outlined,
                  'Aplicación', 'producto y dosis'),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _boton(ctx, _QueHiciste.recorrida, Icons.search, 'Recorrida',
                  'cómo lo viste'),
              const SizedBox(width: 10),
              _boton(ctx, _QueHiciste.cosecha, Icons.agriculture, 'Cosecha',
                  'toneladas'),
            ]),
            const SizedBox(height: 10),
            // 21/12/2026: el gasto también se anota desde acá.
            Row(children: [
              _boton(ctx, _QueHiciste.gasto, Icons.payments_outlined, 'Gasto',
                  'lo que pagaste'),
              const SizedBox(width: 10),
              const Expanded(child: SizedBox()),
            ]),
          ],
        ),
      ),
    ),
  );

  if (eleccion == null || !context.mounted) return false;
  final Widget pantalla = switch (eleccion) {
    _QueHiciste.siembra => RegistrarEventoCultivoScreen(
        grupo: cultivo, tipo: TipoEventoProductivo.siembra),
    _QueHiciste.cosecha => RegistrarEventoCultivoScreen(
        grupo: cultivo, tipo: TipoEventoProductivo.cosecha),
    _QueHiciste.aplicacion => RegistrarAplicacionScreen(grupo: cultivo),
    _QueHiciste.recorrida => RegistrarMonitoreoScreen(grupo: cultivo),
    _QueHiciste.gasto => NuevoGastoScreen(
        activoAgroId: cultivo.activoAgroId,
        actividadInicial: 'agricultura',
        grupoInicialId: cultivo.grupoId),
  };
  final guardo = await Navigator.of(context)
      .push<bool>(MaterialPageRoute(builder: (_) => pantalla));
  return guardo == true;
}

Widget _boton(BuildContext ctx, _QueHiciste valor, IconData icono,
    String titulo, String ayuda) {
  return Expanded(
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EstiloProduccion.borde),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(ctx).pop(valor),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icono, size: 30, color: EstiloProduccion.verde),
              const SizedBox(height: 6),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: EstiloProduccion.texto,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                ayuda,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, color: EstiloProduccion.textoSuave),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
