import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:agro_fields/firebase_options.dart';
import 'package:agro_fields/models/activos/trabajo_operacional_model.dart';
import 'package:agro_fields/services/trabajo_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
  });

  test(
    'TrabajoService crea, recupera y audita un trabajo desde Firestore Emulator',
    () async {
      final service = TrabajoService();
      final firestore = FirebaseFirestore.instance;

      final fecha = DateTime(2026, 10, 5, 10, 0);

      final trabajo = TrabajoOperacional(
        trabajoId: '',
        activoAgroId: 'activo-test-trabajo-001',
        moduloProduccionId: 'produccion-test-001',
        cicloId: 'ciclo-test-001',
        familiaActividad: 'PRODUCCIÓN',
        tipoActividad: 'SIEMBRA',
        descripcion: 'Siembra de lote productivo de prueba',
        objetivo: 'Validar persistencia del trabajo operacional',
        fechaInicioPlanificada: fecha,
        fechaFinPlanificada: fecha.add(const Duration(days: 1)),
        estadoTrabajo: TrabajoOperacional.estadoPlanificado,
        fechaInicioReal: null,
        fechaFinReal: null,
        responsableId: 'usuario-test-001',
        objetoTipo: 'PARCELA',
        objetoId: 'parcela-test-001',
        cantidadAlcance: 100,
        unidadAlcance: 'ha',
        observaciones: 'Prueba de integración Firestore Emulator',
        creadoPor: 'usuario-test-001',
        fechaCreacion: fecha,
        ultimaActualizacion: fecha,
      );

      final idCreado = await service.crearTrabajo(
        trabajo: trabajo,
        usuarioId: 'usuario-test-001',
        rol: 'productor',
      );

      expect(idCreado, isNotEmpty);

      final recuperado = await service.obtenerTrabajoPorId(idCreado);

      expect(recuperado, isNotNull);
      expect(recuperado!.trabajoId, idCreado);
      expect(recuperado.activoAgroId, 'activo-test-trabajo-001');
      expect(recuperado.familiaActividad, 'PRODUCCIÓN');
      expect(recuperado.tipoActividad, 'SIEMBRA');
      expect(recuperado.estadoTrabajo, TrabajoOperacional.estadoPlanificado);
      expect(recuperado.cantidadAlcance, 100);
      expect(recuperado.unidadAlcance, 'ha');

      final trabajosDelActivo = await service.obtenerTrabajosPorActivo(
        'activo-test-trabajo-001',
      );

      expect(trabajosDelActivo, isNotEmpty);
      expect(
        trabajosDelActivo.any((item) => item.trabajoId == idCreado),
        isTrue,
      );

      final auditoria = await firestore
          .collection('auditoria_activos')
          .where('activoId', isEqualTo: 'activo-test-trabajo-001')
          .get();

      expect(auditoria.docs, isNotEmpty);

      final eventoAuditoria = auditoria.docs.first.data();

      expect(eventoAuditoria['modulo'], 'trabajo_operacional');
      expect(eventoAuditoria['accion'], 'crear_trabajo');
      expect(eventoAuditoria['elementoAfectado'], idCreado);
      expect(eventoAuditoria['referencia'], idCreado);
    },
  );
}
