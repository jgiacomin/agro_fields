import 'package:flutter/material.dart';

import '../../core/theme/agro_tema.dart';
import '../../models/activos/activo_agro_model_v2.dart';
import '../produccion/produccion_estilo.dart';

/// QA Grupo B (18/11/2026): "Primeros pasos" en la ficha del campo.
///
/// En el QA se vio que sin ayuda cuesta saber por dónde empezar. Esta
/// tarjeta muestra 5 pasos que se tildan solos con datos que ya existen,
/// y cada renglón lleva directo a su pantalla. Desaparece cuando están
/// los 5. No guarda nada nuevo.
///
/// 21/12/2026 (testers): primero lo del campo (lugares y animales o
/// cultivos), después el mapa, y al final papeles y suelo.
enum PasoInicial { lugares, animalesOCultivos, mapa, documento, suelo }

class EstadoPrimerosPasos {
  final Set<PasoInicial> hechos;

  const EstadoPrimerosPasos(this.hechos);

  /// Calcula qué pasos están hechos. No usa Firebase: recibe los datos.
  factory EstadoPrimerosPasos.calcular({
    required bool tieneMapa,
    required int documentos,
    required String estadoSuelo,
    required int lugares,
    required int animalesOCultivos,
  }) {
    return EstadoPrimerosPasos({
      if (tieneMapa) PasoInicial.mapa,
      if (documentos > 0) PasoInicial.documento,
      if (estadoSuelo.isNotEmpty && estadoSuelo != 'sin_evaluar')
        PasoInicial.suelo,
      if (lugares > 0) PasoInicial.lugares,
      if (animalesOCultivos > 0) PasoInicial.animalesOCultivos,
    });
  }

  factory EstadoPrimerosPasos.desdeActivo(
    ActivoAgroV2 activo, {
    required int lugares,
    required int animalesOCultivos,
  }) {
    return EstadoPrimerosPasos.calcular(
      tieneMapa: activo.ubicacion.tieneCoordenadas,
      // QA Grupo C: los documentos archivados no cuentan.
      documentos: activo.documentacion.documentosEstructurados
          .where((d) => !d.archivado)
          .length,
      estadoSuelo: activo.suelo.estado,
      lugares: lugares,
      animalesOCultivos: animalesOCultivos,
    );
  }

  bool hecho(PasoInicial paso) => hechos.contains(paso);

  int get cantidadHechos => hechos.length;

  bool get completos => hechos.length == PasoInicial.values.length;
}

/// 18/12/2026 ("cada uno ve lo suyo"): las palabras según las
/// actividades del campo. Sin actividades, el texto de siempre.
const Map<String, (String, String)> _palabrasActividad = {
  'ganaderia': ('potreros', 'animales'),
  'agricultura': ('lotes', 'cultivos'),
  'avicultura': ('galpones', 'aves'),
  'piscicultura': ('estanques', 'peces'),
  'apicultura': ('apiarios', 'colmenas'),
};

String _unirConO(List<String> palabras) {
  final p = palabras.toSet().toList();
  if (p.length == 1) return p.first;
  return '${p.sublist(0, p.length - 1).join(', ')} o ${p.last}';
}

String textoPaso(PasoInicial paso, {List<String> actividades = const []}) {
  final conocidas =
      actividades.where(_palabrasActividad.containsKey).toList();
  if (conocidas.isNotEmpty) {
    if (paso == PasoInicial.lugares) {
      return 'Cargá tus '
          '${_unirConO([for (final a in conocidas) _palabrasActividad[a]!.$1])}';
    }
    if (paso == PasoInicial.animalesOCultivos) {
      return 'Cargá tus '
          '${_unirConO([for (final a in conocidas) _palabrasActividad[a]!.$2])}';
    }
  }
  switch (paso) {
    case PasoInicial.mapa:
      return 'Marcá el campo en el mapa';
    case PasoInicial.documento:
      return 'Cargá un documento';
    case PasoInicial.suelo:
      return 'Cargá los datos del suelo';
    case PasoInicial.lugares:
      return 'Cargá tus potreros, lotes o galpones';
    case PasoInicial.animalesOCultivos:
      return 'Cargá tus animales o cultivos';
  }
}

String ayudaPaso(PasoInicial paso, {List<String> actividades = const []}) {
  if (actividades.length == 1 && actividades.first == 'apicultura') {
    if (paso == PasoInicial.lugares) {
      return 'En Producción → "+ Cargar apiario"';
    }
    if (paso == PasoInicial.animalesOCultivos) {
      return 'En el apiario → "¿Cuántas colmenas hay acá?"';
    }
  }
  switch (paso) {
    case PasoInicial.mapa:
      return 'Buscá el pueblo o pegá las coordenadas';
    case PasoInicial.documento:
      return 'Cuando quieras: escritura, permiso...';
    case PasoInicial.suelo:
      return 'Si tenés un análisis. Si no, dejalo para después';
    case PasoInicial.lugares:
      return 'Tocá acá para empezar';
    case PasoInicial.animalesOCultivos:
      return 'Primero cargá el lugar donde están';
  }
}

/// La tarjeta: título con el avance y un renglón por paso.
class TarjetaPrimerosPasos extends StatelessWidget {
  final EstadoPrimerosPasos estado;
  final void Function(PasoInicial paso) alTocar;

  /// 18/12/2026: actividades del campo, para hablar de lo suyo.
  final List<String> actividades;

  const TarjetaPrimerosPasos({
    super.key,
    required this.estado,
    required this.alTocar,
    this.actividades = const [],
  });

  @override
  Widget build(BuildContext context) {
    return TarjetaBlanca(
      colorBorde: AgroTema.terracota,
      colorFondo: AgroTema.terracotaClaro,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconoCirculo(Icons.flag,
                    color: AgroTema.terracota, tamano: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Primeros pasos · ${estado.cantidadHechos} de '
                    '${PasoInicial.values.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AgroTema.pizarra,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final paso in PasoInicial.values) _renglon(paso),
          ],
        ),
      ),
    );
  }

  Widget _renglon(PasoInicial paso) {
    final hecho = estado.hecho(paso);
    return InkWell(
      onTap: () => alTocar(paso),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              hecho ? Icons.check_circle : Icons.radio_button_unchecked,
              color: hecho ? AgroTema.verde : AgroTema.pizarraSuave,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textoPaso(paso, actividades: actividades),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: hecho ? FontWeight.w400 : FontWeight.w600,
                      color: hecho ? AgroTema.pizarraSuave : AgroTema.pizarra,
                      decoration: hecho ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (!hecho)
                    Text(
                      ayudaPaso(paso, actividades: actividades),
                      style: const TextStyle(
                          fontSize: 14, color: AgroTema.pizarraSuave),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AgroTema.pizarraSuave),
          ],
        ),
      ),
    );
  }
}
