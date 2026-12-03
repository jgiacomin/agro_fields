import 'package:flutter_test/flutter_test.dart';

import 'package:agro_fields/models/activos/plan_emergencia_model.dart';

/// AF-139 (03/12/2026): plan de emergencia del campo.
void main() {
  group('PlanEmergencia', () {
    test('vacío cuando no tiene nada', () {
      expect(const PlanEmergencia().vacio, isTrue);
      expect(const PlanEmergencia(caminosQueSeCortan: 'Ruta 3').vacio, isFalse);
    });

    test('ida y vuelta (toMap → fromMap)', () {
      final p = PlanEmergencia(
        lugaresSeguros: const ['u1', 'u2'],
        otroLugarSeguro: 'La loma del fondo',
        caminosQueSeCortan: 'El camino al puesto se corta con 80 mm',
        contactos: const [
          ContactoEmergencia(
              nombre: 'Dr. Pérez', telefono: '+54 9 3624 123456', rol: 'veterinario'),
        ],
        vecinoQueRecibe:
            const ContactoEmergencia(nombre: 'Juan', telefono: '3624 555', rol: 'vecino'),
        notaVecino: 'Hasta 200 cabezas',
        fechaActualizacion: DateTime(2026, 12, 3),
      );
      final q = PlanEmergencia.fromMap(p.toMap());
      expect(q.lugaresSeguros, ['u1', 'u2']);
      expect(q.otroLugarSeguro, 'La loma del fondo');
      expect(q.caminosQueSeCortan, startsWith('El camino'));
      expect(q.contactos.single.rol, 'veterinario');
      expect(q.vecinoQueRecibe!.nombre, 'Juan');
      expect(q.notaVecino, 'Hasta 200 cabezas');
      expect(q.fechaActualizacion, DateTime(2026, 12, 3));
    });

    test('fromMap limpia datos raros', () {
      final q = PlanEmergencia.fromMap({
        'lugaresSeguros': ['u1', 'u1', '', 5, null],
        'otroLugarSeguro': 123,
        'contactos': [
          {'nombre': 'Ana', 'telefono': '111', 'rol': 'piloto'},
          {'nombre': '', 'telefono': ''},
          'no es un mapa',
          for (var i = 0; i < 12; i++) {'nombre': 'C$i', 'telefono': '$i'},
        ],
        'vecinoQueRecibe': {'nombre': '', 'telefono': ''},
      });
      expect(q.lugaresSeguros, ['u1']);
      expect(q.otroLugarSeguro, '');
      expect(q.contactos.first.rol, 'otro');
      expect(q.contactos.length, PlanEmergencia.maxContactos);
      expect(q.vecinoQueRecibe, isNull);
    });

    test('textos largos se recortan', () {
      final q = PlanEmergencia.fromMap({'caminosQueSeCortan': 'x' * 900});
      expect(q.caminosQueSeCortan.length, 500);
    });

    test('destinos sugeridos: lugares con nombre, otro lugar y vecino', () {
      const p = PlanEmergencia(
        lugaresSeguros: ['u1', 'u9'],
        otroLugarSeguro: 'La loma',
        vecinoQueRecibe: ContactoEmergencia(nombre: 'Juan', telefono: '1'),
      );
      expect(p.destinosSugeridos({'u1': 'Potrero Alto'}),
          ['Potrero Alto', 'La loma', 'Campo de Juan (vecino)']);
    });
  });

  group('ContactoEmergencia', () {
    test('teléfono para llamar: solo números y el +', () {
      const c = ContactoEmergencia(nombre: 'A', telefono: '+54 (362) 412-3456');
      expect(c.telefonoParaLlamar, '+543624123456');
      const d = ContactoEmergencia(nombre: 'B', telefono: '0362 15 412');
      expect(d.telefonoParaLlamar, '036215412');
    });

    test('nombres de rol', () {
      expect(ContactoEmergencia.nombreRol('defensa_civil'), 'Defensa Civil');
      expect(ContactoEmergencia.nombreRol('cualquiera'), 'Otro');
    });
  });
}
