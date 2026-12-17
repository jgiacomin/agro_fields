import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/theme/agro_tema.dart';

/// GAP-OFF-03 (16/12/2026): cartel "Sin señal" arriba de todas las pantallas.
///
/// Le avisa al productor que puede seguir cargando: lo que carga se guarda
/// en el celu y Firebase lo sube solo cuando vuelve la señal. El cartel se
/// va solo cuando vuelve la señal.
///
/// Cómo sabe si hay señal: cada 10 segundos pide una dirección muy chiquita
/// (en el celu, la de Google que usa Android para lo mismo; en la compu, el
/// iconito de la propia página). Si no contesta dos veces seguidas, muestra
/// el cartel.
///
/// Para después (🟢): al tocar el cartel, el jueguito escondido de la
/// vaquita que salta alambrados.
class CartelSinSenal extends StatefulWidget {
  final Widget child;

  const CartelSinSenal({super.key, required this.child});

  @override
  State<CartelSinSenal> createState() => _CartelSinSenalState();
}

class _CartelSinSenalState extends State<CartelSinSenal>
    with WidgetsBindingObserver {
  bool sinSenal = false;
  bool revisando = false;
  int fallas = 0;
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _revisar();
    _reloj = Timer.periodic(const Duration(seconds: 10), (_) => _revisar());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reloj?.cancel();
    super.dispose();
  }

  /// Al volver a la app (por ejemplo, después de sacar el modo avión),
  /// revisa enseguida.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _revisar();
  }

  Uri get _direccion {
    if (kIsWeb) {
      return Uri.base.resolve('favicon.png').replace(
        queryParameters: {'t': '${DateTime.now().millisecondsSinceEpoch}'},
      );
    }
    return Uri.parse('https://www.gstatic.com/generate_204');
  }

  Future<void> _revisar() async {
    if (revisando) return;
    revisando = true;
    var hay = false;
    try {
      // Cualquier respuesta sirve: si el servidor contesta, hay señal.
      await http.get(_direccion).timeout(const Duration(seconds: 6));
      hay = true;
    } catch (_) {
      hay = false;
    } finally {
      revisando = false;
    }
    if (!mounted) return;
    if (hay) {
      fallas = 0;
      if (sinSenal) setState(() => sinSenal = false);
    } else {
      fallas++;
      if (fallas >= 2) {
        if (!sinSenal) setState(() => sinSenal = true);
      } else {
        // Primera falla: se confirma rápido, sin esperar los 10 segundos.
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) _revisar();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top;
    // La forma de la pantalla es siempre la misma (con o sin cartel), así
    // la app no se reinicia cuando aparece o se va el cartel.
    return Column(
      children: [
        if (sinSenal)
          Material(
            color: const Color(0xFFFFF4E0),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(14, arriba + 8, 14, 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AgroTema.dorado)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.cloud_off_outlined, color: AgroTema.pizarra),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sin señal: lo que cargues se guarda en el celu y se '
                      'sube solo cuando vuelva.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        color: AgroTema.pizarra,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: sinSenal,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
