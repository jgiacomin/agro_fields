import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// MERC-MAPA (01/12/2026): abre el punto exacto del campo en Google Maps
/// (en el celular, la app de mapas; en la compu, una pestaña nueva).
class VerPuntoBoton extends StatelessWidget {
  final double lat;
  final double lng;
  final String texto;

  const VerPuntoBoton({
    super.key,
    required this.lat,
    required this.lng,
    this.texto = 'Ver en el mapa',
  });

  static Uri enlace(double lat, double lng) => Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng');

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          visualDensity: VisualDensity.compact,
        ),
        icon: const Icon(Icons.map_outlined, size: 18),
        label: Text(texto),
        onPressed: () async {
          final mensajero = ScaffoldMessenger.of(context);
          final ok = await launchUrl(enlace(lat, lng),
              mode: LaunchMode.externalApplication);
          if (!ok) {
            mensajero.showSnackBar(const SnackBar(
                content: Text('No se pudo abrir el mapa.')));
          }
        },
      ),
    );
  }
}
