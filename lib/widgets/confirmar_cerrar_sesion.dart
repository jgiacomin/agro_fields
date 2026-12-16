import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// 10/12/2026: pregunta antes de cerrar sesión y avisa que para volver a
/// entrar hace falta internet. true = quiere cerrar sesión.
Future<bool> confirmarCerrarSesion(BuildContext context) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      title: const Text('¿Cerrar sesión?'),
      content: const Text(
        kIsWeb
            ? 'Para volver a entrar vas a necesitar internet.'
            : 'Para volver a entrar vas a necesitar internet.\n\n'
                'Si vas a estar sin señal, usá "Bloquear": después entrás '
                'solo con la huella.',
        style: TextStyle(fontSize: 17, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  return respuesta == true;
}
