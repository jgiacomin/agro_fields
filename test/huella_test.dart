import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:agro_fields/services/huella_service.dart';

/// 04/12/2026: "Pedir huella al abrir la app" (lo que se puede probar sin
/// teléfono: el interruptor guardado por usuario).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('apagada por defecto', () async {
    expect(await HuellaService().estaPrendida('u1'), isFalse);
  });

  test('prender y apagar', () async {
    final h = HuellaService();
    await h.guardar('u1', true);
    expect(await h.estaPrendida('u1'), isTrue);
    await h.guardar('u1', false);
    expect(await h.estaPrendida('u1'), isFalse);
  });

  test('cada usuario decide en el mismo celular', () async {
    final h = HuellaService();
    await h.guardar('u1', true);
    expect(await h.estaPrendida('u2'), isFalse);
  });

  test('sin teléfono (pruebas) no está disponible y pedir da false', () async {
    final h = HuellaService();
    expect(await h.disponible(), isFalse);
    expect(await h.pedir(), isFalse);
  });

  test('clave por usuario', () {
    expect(HuellaService.clave('abc'), 'pedir_huella_abc');
  });
}
