import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/widgets/barra_campo.dart';

/// VOLVER-INICIO (01/12/2026): la casita vuelve directo al Inicio.
Widget _pantalla(String nombre, {bool confirmar = false, Widget? siguiente}) {
  return Builder(
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: Text(nombre),
        actions: [BotonVolverInicio(confirmar: confirmar)],
      ),
      body: siguiente == null
          ? Text('pantalla $nombre')
          : TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => siguiente)),
              child: Text('ir desde $nombre'),
            ),
    ),
  );
}

void main() {
  testWidgets('En el Inicio no aparece la casita', (tester) async {
    await tester.pumpWidget(MaterialApp(home: _pantalla('Inicio')));
    expect(find.byIcon(Icons.home_outlined), findsNothing);
  });

  testWidgets('Desde 2 pantallas adentro, la casita vuelve al Inicio',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: _pantalla('Inicio',
          siguiente: _pantalla('Ficha', siguiente: _pantalla('Lista'))),
    ));
    await tester.tap(find.text('ir desde Inicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ir desde Ficha'));
    await tester.pumpAndSettle();
    expect(find.text('pantalla Lista'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('ir desde Inicio'), findsOneWidget);
  });

  testWidgets('En una pantalla de carga pregunta antes de volver',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: _pantalla('Inicio',
          siguiente: _pantalla('Nuevo gasto', confirmar: true)),
    ));
    await tester.tap(find.text('ir desde Inicio'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('¿Volver al Inicio?'), findsOneWidget);

    // "Quedarme": sigue en la pantalla de carga.
    await tester.tap(find.text('Quedarme'));
    await tester.pumpAndSettle();
    expect(find.text('pantalla Nuevo gasto'), findsOneWidget);

    // "Volver al Inicio": vuelve.
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver al Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('ir desde Inicio'), findsOneWidget);
  });
}
