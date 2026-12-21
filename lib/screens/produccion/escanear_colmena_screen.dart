import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';

/// AF-190 (18/12/2026): lector del QR de la etiqueta de una colmena.
/// Lee el texto "Agro Fields · Colmena MONTE-07 · id:XXXX" y devuelve el
/// id de la colmena (o null si se cerró sin leer nada).
/// No guarda nada: solo lee.
String? idDeQrColmena(String? texto) {
  if (texto == null) return null;
  final m = RegExp(r'id:([A-Za-z0-9]+)').firstMatch(texto);
  if (m == null || !texto.contains('Agro Fields')) return null;
  return m.group(1);
}

class EscanearColmenaScreen extends StatefulWidget {
  const EscanearColmenaScreen({super.key});

  @override
  State<EscanearColmenaScreen> createState() => _EscanearColmenaScreenState();
}

class _EscanearColmenaScreenState extends State<EscanearColmenaScreen> {
  bool listo = false;
  String? aviso;

  void _alLeer(BarcodeCapture captura) {
    if (listo) return;
    for (final codigo in captura.barcodes) {
      final id = idDeQrColmena(codigo.rawValue);
      if (id != null) {
        listo = true;
        Navigator.of(context).pop(id);
        return;
      }
    }
    // Leyó un QR que no es de una colmena de Agro Fields.
    if (aviso == null) {
      setState(() => aviso =
          'Ese código no es una etiqueta de colmena de Agro Fields.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(title: const Text('Escanear colmena')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: _alLeer,
              errorBuilder: (context, error) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No se pudo abrir la cámara. Fijate que la app tenga '
                    'permiso para usarla (en los ajustes del celular).',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: EstiloProduccion.fondo,
            padding: const EdgeInsets.all(18),
            child: Text(
              aviso ??
                  'Apuntá la cámara al QR de la etiqueta de la colmena.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: aviso == null
                    ? EstiloProduccion.texto
                    : EstiloProduccion.rojo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
