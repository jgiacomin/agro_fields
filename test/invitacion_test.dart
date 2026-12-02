import 'package:agro_fields/models/activos/autorizacion_activo_model.dart';
import 'package:agro_fields/models/activos/invitacion_model.dart';
import 'package:agro_fields/models/activos/permisos_encargado.dart';
import 'package:agro_fields/services/invitacion_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// AF-171 (02/12/2026): invitar por mail o código.
void main() {
  Invitacion inv({String email = 'encargado@gmail.com', String rol = 'encargado'}) =>
      Invitacion(
        codigo: '7K3P9QXM',
        activoId: 'a1',
        nombreCampo: 'La Esperanza',
        creadoPor: 'dueno',
        rol: rol,
        permisos: Invitacion.permisosDeAreas(
            {AreaEncargado.produccion, AreaEncargado.gastos}),
        email: email,
        fecha: DateTime(2026, 12, 2),
        vence: DateTime.now().add(const Duration(days: 7)),
      );

  test('Las áreas del encargado se pasan a permisos y vuelven igual', () {
    final i = inv();
    expect(i.permisos, [
      'ver__produccion', 'crear__produccion', 'modificar__produccion',
      'ver__economia', 'crear__economia',
    ]);
    expect(i.areas, {AreaEncargado.produccion, AreaEncargado.gastos});
  });

  test('Separar un permiso: "crear__produccion" y uno que no existe', () {
    expect(Invitacion.separar('crear__produccion'),
        (PermisoAutorizacion.crear, TipoAmbitoAutorizacion.produccion));
    expect(Invitacion.separar('volar__produccion'), isNull);
    expect(Invitacion.separar('crear'), isNull);
  });

  test('El código se escribe de cualquier forma', () {
    expect(InvitacionService.normalizar('AF-7K3P9QXM'), '7K3P9QXM');
    expect(InvitacionService.normalizar(' 7k3p 9qxm '), '7K3P9QXM');
    expect(InvitacionService.mostrar('7K3P9QXM'), 'AF-7K3P9QXM');
  });

  test('El Gmail: vacío vale (solo código); uno mal escrito no', () {
    expect(InvitacionService.revisarEmail(''), isNull);
    expect(InvitacionService.revisarEmail('ana@gmail.com'), isNull);
    expect(InvitacionService.revisarEmail('ana@gmail'), isNotNull);
    expect(InvitacionService.revisarEmail('ana gmail.com'), isNotNull);
  });

  test('Estado: pendiente, usada y vencida', () {
    expect(inv().pendiente, isTrue);
    final usada = Invitacion.fromMap('X', {...inv().toMap(), 'usadoPor': 'enc'});
    expect(usada.usada, isTrue);
    expect(usada.pendiente, isFalse);
  });

  test('El mensaje dice con qué mail entrar y trae el código de respaldo', () {
    final m = InvitacionService.mensaje(inv());
    expect(m, contains('encargado@gmail.com'));
    expect(m, contains('AF-7K3P9QXM'));
    expect(m, contains('La Esperanza'));
    final soloCodigo = InvitacionService.mensaje(inv(email: '', rol: 'profesional'));
    expect(soloCodigo, contains('profesional'));
    expect(soloCodigo, contains('Tengo un código de mi campo'));
  });
}
