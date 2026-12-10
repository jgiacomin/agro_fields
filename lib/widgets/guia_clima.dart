import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// AF-183 (10/12/2026): guía "Te cayó piedra: qué hacer". Es una página de la
/// web, así se pueden corregir los plazos sin actualizar la app.
const String urlGuiaClima = 'https://agrofields.web.app/granizo.html';

Future<void> abrirGuiaClima(BuildContext context) async {
  final mensajero = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(Uri.parse(urlGuiaClima),
        mode: LaunchMode.externalApplication);
    if (!ok) throw StateError('no se pudo abrir');
  } catch (_) {
    mensajero.showSnackBar(const SnackBar(
      content: Text('No se pudo abrir la guía. ¿Hay señal?'),
    ));
  }
}
