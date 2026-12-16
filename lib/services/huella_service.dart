import 'package:flutter/foundation.dart' show ValueNotifier, kIsWeb;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 04/12/2026: "Pedir huella al abrir la app".
///
/// Cada usuario lo prende o apaga en Mi perfil. Se guarda en ESE
/// celular (la huella es del teléfono), no en Firebase. Si el teléfono no
/// tiene huella, Android pide el PIN, el dibujo o la contraseña de
/// bloqueo. En la web no existe.
class HuellaService {
  HuellaService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// 10/12/2026: botón "Bloquear". Avisa a PuertaHuella que vuelva a pedir
  /// la huella. La sesión sigue abierta, así que anda sin internet.
  static final ValueNotifier<int> bloqueos = ValueNotifier<int>(0);

  static void bloquear() => bloqueos.value++;

  /// Clave en el celular, una por usuario (si dos personas usan el mismo
  /// teléfono, cada una decide).
  static String clave(String usuarioId) => 'pedir_huella_$usuarioId';

  /// ¿Este dispositivo puede pedir huella o bloqueo de pantalla?
  Future<bool> disponible() async {
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> estaPrendida(String usuarioId) async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(clave(usuarioId)) ?? false;
  }

  Future<void> guardar(String usuarioId, bool prendida) async {
    final p = await SharedPreferences.getInstance();
    if (prendida) {
      await p.setBool(clave(usuarioId), true);
    } else {
      await p.remove(clave(usuarioId));
    }
  }

  /// Pide la huella (o PIN / dibujo). true = confirmó; false = canceló,
  /// falló o el teléfono no pudo.
  Future<bool> pedir() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Confirmá que sos vos para entrar a Agro Fields',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
