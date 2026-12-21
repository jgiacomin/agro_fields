import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'guardado_offline.dart';

/// 21/12/2026 (testers): los carteles de error, en palabras simples. Antes
/// mostraban el texto técnico (en inglés). Ese texto sigue saliendo en la
/// consola, para poder revisar qué pasó.
///
/// [queFallo] va sin punto: "No se pudo guardar".
String mensajeDeError(String queFallo, Object error) {
  debugPrint('$queFallo: $error');
  if (error is SinSenalException) return error.mensaje;
  if (esErrorSinSenal(error)) return _sinSenal(queFallo);
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
      case 'unauthorized':
        return '$queFallo. No tenés permiso en este campo.';
      case 'unauthenticated':
        return '$queFallo. Cerrá la sesión y volvé a entrar.';
      case 'network-request-failed':
      case 'retry-limit-exceeded':
        return _sinSenal(queFallo);
    }
  }
  // Los avisos de la app ("Las hectáreas tienen que ser más que 0.").
  if (error is ArgumentError && error.message is String) {
    return error.message as String;
  }
  final texto = '$error';
  if (texto.contains('por debajo de cero')) {
    return 'No alcanza el stock para ese movimiento.';
  }
  if (texto.contains('activo similar')) {
    return 'Ya hay un campo cargado con ese nombre, lugar y hectáreas. '
        'Buscalo en "Mis campos".';
  }
  return '$queFallo. Probá de nuevo.';
}

String _sinSenal(String queFallo) =>
    '$queFallo. Parece que no hay señal: probá de nuevo cuando vuelva.';
