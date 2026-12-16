import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/legal/terminos_screen.dart';
import '../../services/legal_service.dart';
import '../../services/huella_service.dart';
import '../../widgets/confirmar_cerrar_sesion.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          // GAP-LEGAL-01: antes del Inicio, revisar que haya aceptado la
          // versión vigente de los Términos y la Política de privacidad.
          return PuertaLegal(
            key: ValueKey(snapshot.data!.uid),
            usuarioId: snapshot.data!.uid,
          );
        }

        return LoginScreen();
      },
    );
  }
}

/// GAP-LEGAL-01: muestra la pantalla de aceptación si falta aceptar la
/// versión vigente. Sin señal (no se puede saber) deja pasar y vuelve a
/// revisar la próxima vez que se abra la app.
class PuertaLegal extends StatefulWidget {
  final String usuarioId;
  const PuertaLegal({super.key, required this.usuarioId});

  @override
  State<PuertaLegal> createState() => _PuertaLegalState();
}

class _PuertaLegalState extends State<PuertaLegal> {
  bool? acepto;
  bool revisando = true;

  @override
  void initState() {
    super.initState();
    _revisar();
  }

  Future<void> _revisar() async {
    bool? resultado;
    try {
      resultado = await LegalService().aceptoVersionVigente(widget.usuarioId);
    } catch (_) {
      // Error inesperado: no trabar al usuario; se revisa la próxima vez.
      resultado = null;
    }
    if (!mounted) return;
    setState(() {
      acepto = resultado;
      revisando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (revisando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (acepto == false) {
      return TerminosScreen(
        pedirAceptacion: true,
        alAceptar: () => setState(() => acepto = true),
      );
    }
    // 04/12/2026: si el usuario prendió "Pedir huella al abrir la app".
    return PuertaHuella(
      usuarioId: widget.usuarioId,
      child: const DashboardScreen(),
    );
  }
}

/// 04/12/2026: pide la huella (o PIN / dibujo) antes del Inicio si el
/// usuario lo prendió en Mi perfil y el celular puede. Si falla, deja
/// probar de nuevo o cerrar sesión: nunca queda trabado.
class PuertaHuella extends StatefulWidget {
  final String usuarioId;
  final Widget child;
  const PuertaHuella({super.key, required this.usuarioId, required this.child});

  @override
  State<PuertaHuella> createState() => _PuertaHuellaState();
}

class _PuertaHuellaState extends State<PuertaHuella> {
  final HuellaService _huella = HuellaService();
  bool revisando = true;
  bool pasa = false;

  @override
  void initState() {
    super.initState();
    HuellaService.bloqueos.addListener(_alBloquear);
    _revisar();
  }

  @override
  void dispose() {
    HuellaService.bloqueos.removeListener(_alBloquear);
    super.dispose();
  }

  /// 10/12/2026: el usuario tocó "Bloquear": se cierra lo que haya abierto
  /// encima y queda esta pantalla hasta que ponga la huella.
  void _alBloquear() {
    if (!mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
    setState(() {
      pasa = false;
      revisando = false;
    });
  }

  Future<void> _cerrarSesion() async {
    if (await confirmarCerrarSesion(context)) {
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _revisar() async {
    var ok = true;
    try {
      if (await _huella.estaPrendida(widget.usuarioId) &&
          await _huella.disponible()) {
        ok = await _huella.pedir();
      }
    } catch (_) {
      ok = true; // Error inesperado: no trabar al usuario.
    }
    if (!mounted) return;
    setState(() {
      pasa = ok;
      revisando = false;
    });
  }

  Future<void> _probarDeNuevo() async {
    setState(() => revisando = true);
    final ok = await _huella.pedir();
    if (!mounted) return;
    setState(() {
      pasa = ok;
      revisando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pasa) return widget.child;
    if (revisando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fingerprint, size: 96, color: Color(0xFFD96A2B)),
                const SizedBox(height: 16),
                const Text(
                  'Confirmá que sos vos',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Usá tu huella, o el PIN o dibujo del celular, para entrar '
                  'a Agro Fields.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _probarDeNuevo,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Entrar con huella',
                        style: TextStyle(fontSize: 17)),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _cerrarSesion,
                  child: const Text('Cerrar sesión',
                      style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
