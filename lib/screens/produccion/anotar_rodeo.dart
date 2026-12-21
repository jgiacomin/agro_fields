import 'package:flutter/material.dart';

import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/calculo_existencias.dart';
import '../economia/nuevo_gasto_screen.dart';
import 'cosecha_miel_screen.dart';
import 'produccion_estilo.dart';
import 'registrar_evento_screen.dart';

/// Carga fácil (16/12/2026): "+ Anotar lo que hiciste" en un rodeo o lote
/// de animales. Botones grandes con lo que pasa en el campo; cada uno abre
/// la pantalla de eventos que ya existía, con el tipo ya elegido.
/// Devuelve true si se guardó algo.
class _Opcion {
  final String titulo;
  final String ayuda;
  final IconData icono;
  final TipoEventoProductivo tipo;
  final OrigenAlta? origen;
  final MotivoBaja? motivo;

  /// 21/12/2026: abre "Nuevo gasto" (no es un evento: [tipo] no se usa).
  final bool esGasto;

  const _Opcion(this.titulo, this.ayuda, this.icono, this.tipo,
      {this.origen, this.motivo, this.esGasto = false});
}

const _opciones = [
  _Opcion('Entraron', 'compra o llegada', Icons.login,
      TipoEventoProductivo.alta),
  _Opcion('Nacieron', 'terneros nuevos', Icons.child_friendly_outlined,
      TipoEventoProductivo.alta,
      origen: OrigenAlta.nacimiento),
  _Opcion('Salieron', 'venta o envío', Icons.logout,
      TipoEventoProductivo.baja),
  _Opcion('Murieron', 'cuántos', Icons.remove_circle_outline,
      TipoEventoProductivo.baja,
      motivo: MotivoBaja.muerte),
  _Opcion('Vacuna', 'sanidad', Icons.vaccines_outlined,
      TipoEventoProductivo.sanidad),
  _Opcion('Pesada', 'kilos', Icons.monitor_weight_outlined,
      TipoEventoProductivo.pesaje),
  _Opcion('Traslado', 'a otro potrero', Icons.swap_horiz,
      TipoEventoProductivo.movimiento),
  _Opcion('Cambio de categoría', 'ej.: ternero a novillito',
      Icons.trending_up, TipoEventoProductivo.cambioCategoria),
  _Opcion('Gasto', 'lo que pagaste', Icons.payments_outlined,
      TipoEventoProductivo.alta,
      esGasto: true),
];

/// Concepto 25.64 (18/12/2026): lo que pasa en las colmenas, en palabras
/// del apicultor. Usa los mismos eventos (sin pesada).
const _opcionesColmenas = [
  // AF-199 (18/12/2026): abre la pantalla propia de la cosecha de miel.
  // 21/12/2026: va primera (abajo de todo no se encontraba).
  _Opcion('Cosecha de miel', 'kilos y sala', Icons.water_drop_outlined,
      TipoEventoProductivo.cosecha),
  _Opcion('Entraron', 'colmenas compradas o traídas', Icons.login,
      TipoEventoProductivo.alta),
  _Opcion('Armé divisiones', 'núcleos nuevos', Icons.call_split,
      TipoEventoProductivo.alta,
      origen: OrigenAlta.nacimiento),
  _Opcion('Salieron', 'venta o envío', Icons.logout,
      TipoEventoProductivo.baja),
  _Opcion('Se perdieron', 'muertas o vacías', Icons.remove_circle_outline,
      TipoEventoProductivo.baja,
      motivo: MotivoBaja.muerte),
  _Opcion('Tratamiento', 'varroa u otro', Icons.medication_outlined,
      TipoEventoProductivo.sanidad),
  _Opcion('Mudanza', 'a otro apiario', Icons.local_shipping_outlined,
      TipoEventoProductivo.movimiento),
  _Opcion('Núcleo a colmena', 'el núcleo ya creció', Icons.trending_up,
      TipoEventoProductivo.cambioCategoria),
  _Opcion('Gasto', 'lo que pagaste', Icons.payments_outlined,
      TipoEventoProductivo.alta,
      esGasto: true),
];

Future<bool> anotarLoQueHicisteRodeo(
  BuildContext context, {
  required GrupoProductivo grupo,
  required List<UnidadProductiva> unidades,
  required ResultadoExistencias existencias,
}) async {
  final opciones = grupo.esApicola ? _opcionesColmenas : _opciones;
  final eleccion = await showModalBottomSheet<_Opcion>(
    context: context,
    backgroundColor: EstiloProduccion.fondo,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Qué pasó?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: EstiloProduccion.texto,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              grupo.nombre,
              style: const TextStyle(
                  fontSize: 16, color: EstiloProduccion.textoSuave),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < opciones.length; i += 2) ...[
              Row(children: [
                _boton(ctx, opciones[i]),
                const SizedBox(width: 10),
                // Si quedan impares, el último va solo, del mismo ancho.
                if (i + 1 < opciones.length)
                  _boton(ctx, opciones[i + 1])
                else
                  const Expanded(child: SizedBox()),
              ]),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    ),
  );

  if (eleccion == null || !context.mounted) return false;
  // 21/12/2026: el gasto, con la actividad ya elegida. Aves y peces no
  // tienen actividad propia en los gastos: van como "General del campo".
  if (eleccion.esGasto) {
    final actividad = grupo.esApicola
        ? 'apicultura'
        : grupo.esGanadero
            ? 'ganaderia'
            : 'general';
    final guardoGasto = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NuevoGastoScreen(
          activoAgroId: grupo.activoAgroId,
          actividadInicial: actividad,
          grupoInicialId: actividad == 'general' ? null : grupo.grupoId,
        ),
      ),
    );
    return guardoGasto == true;
  }
  // AF-199: la cosecha de miel tiene su propia pantalla (sin hectáreas).
  if (grupo.esApicola && eleccion.tipo == TipoEventoProductivo.cosecha) {
    return abrirCosechaMiel(context,
        grupo: grupo, unidades: unidades, existencias: existencias);
  }
  final guardo = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => RegistrarEventoScreen(
        grupo: grupo,
        unidades: unidades,
        existencias: existencias,
        tipoInicial: eleccion.tipo,
        origenInicial: eleccion.origen,
        motivoInicial: eleccion.motivo,
      ),
    ),
  );
  return guardo == true;
}

/// Abre la cosecha de miel. La usan "+ Anotar lo que hiciste" y el botón
/// "Cosecha de miel" de la tarjeta de colmenas (21/12/2026).
Future<bool> abrirCosechaMiel(
  BuildContext context, {
  required GrupoProductivo grupo,
  required List<UnidadProductiva> unidades,
  required ResultadoExistencias existencias,
}) async {
  final guardo = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => CosechaMielScreen(
        grupo: grupo,
        unidades: unidades,
        unidadId: existencias.porUnidad.keys.isNotEmpty
            ? existencias.porUnidad.keys.first
            : grupo.unidadInicialId,
        totalColmenas: existencias.totalCabezas,
      ),
    ),
  );
  return guardo == true;
}

Widget _boton(BuildContext ctx, _Opcion opcion) {
  return Expanded(
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EstiloProduccion.borde),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(ctx).pop(opcion),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(opcion.icono, size: 28, color: EstiloProduccion.verde),
              const SizedBox(height: 6),
              Text(
                opcion.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: EstiloProduccion.texto,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                opcion.ayuda,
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
