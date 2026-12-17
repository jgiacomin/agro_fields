import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'core/auth/auth_gate.dart';
import 'core/theme/agro_tema.dart';
import 'widgets/cartel_sin_senal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // GAP-OFF-01 (16/11/2026): copia local de los datos en el teléfono (y en
  // Chrome, donde venía apagada), sin límite de tamaño. Así se puede cargar
  // sin señal y Firebase manda todo solo cuando vuelve la conexión.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  //if (kDebugMode) {
    //FirebaseFirestore.instance.useFirestoreEmulator(
      //'127.0.0.1',
      //8080,
    //);
 // }

  runApp(const AgroApp());
}

/// Ancho máximo de la app en pantallas grandes (12/11/2026).
const double anchoMaximoApp = 860;

class AgroApp extends StatelessWidget {
  const AgroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agro Fields',
      theme: AgroTema.tema,
      // En pantallas grandes (compu), toda la app queda centrada con un
      // ancho máximo, como una tablet. En el celular no cambia nada.
      // Diseño V8 campo (13/11/2026): fondo común con el campo de trigo
      // abajo, suave y desvanecido; las pantallas lo dejan ver.
      // 10/12/2026: los 3 botones de abajo del celular, en oscuro (eran
      // blancos sobre fondo claro y casi no se veían).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          systemNavigationBarIconBrightness: Brightness.dark,
          // Hora y batería oscuras donde arriba hay fondo claro (Inicio e
          // ingreso). Las pantallas con BarraCampo las siguen poniendo
          // blancas.
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: ColoredBox(
          color: AgroTema.crema,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: anchoMaximoApp),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const _FondoCampo(),
                  // 03/12/2026: ningún botón queda tapado por los 3 botones
                  // del teléfono (Android nuevo dibuja la app hasta abajo).
                  SafeArea(
                    top: false,
                    left: false,
                    right: false,
                    // 16/12/2026: cartel "Sin señal" arriba de todo.
                    child: CartelSinSenal(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// Franja del campo de trigo abajo de todas las pantallas (Pixabay, uso
/// libre). Se desvanece hacia arriba para no tapar el contenido.
class _FondoCampo extends StatelessWidget {
  const _FondoCampo();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 240,
        width: double.infinity,
        // 10/12/2026: más suave todavía (antes 0.25) para que se lean los textos
        // que quedan encima de la foto.
        child: Opacity(
          opacity: 0.12,
          child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
              stops: [0.0, 0.7],
            ).createShader(r),
            blendMode: BlendMode.dstIn,
            child: Image.asset(
              'assets/fondo_campo.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}