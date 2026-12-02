import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/activos/autorizacion_activo_model.dart';
import '../models/activos/invitacion_model.dart';
import '../models/activos/permisos_encargado.dart';
import 'autorizacion_activo_service.dart';

/// La invitación no existe, ya se usó o venció: mensaje claro.
class InvitacionNoValida implements Exception {
  final String mensaje;
  const InvitacionNoValida(this.mensaje);

  @override
  String toString() => mensaje;
}

/// AF-171 (02/12/2026): el dueño invita encargados y profesionales por
/// Gmail o código; la persona la acepta y queda con los permisos que el
/// dueño eligió. Reutiliza las autorizaciones del paso 3 y los códigos de
/// 8 letras de la toma de posesión. Las reglas de Firebase validan todo.
class InvitacionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AutorizacionActivoService _autorizaciones = AutorizacionActivoService();

  static const String coleccion = 'invitaciones';

  // Sin letras ni números que se confunden (0/O, 1/I/L), como los códigos
  // de posesión.
  static const String _letras = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String _nuevoCodigo() {
    final r = Random.secure();
    return List.generate(8, (_) => _letras[r.nextInt(_letras.length)]).join();
  }

  /// "AF-7K3P9QXM" o "7k3p 9qxm" → "7K3P9QXM".
  static String normalizar(String texto) {
    final limpio = texto.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return limpio.length == 10 && limpio.startsWith('AF')
        ? limpio.substring(2)
        : limpio;
  }

  static String mostrar(String codigo) => 'AF-$codigo';

  /// Revisa el Gmail (null = está bien; vacío también vale: solo código).
  static String? revisarEmail(String texto) {
    final e = texto.trim();
    if (e.isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return 'Ese mail no parece correcto. Revisalo o dejalo vacío para '
          'invitar solo con código.';
    }
    return null;
  }

  /// El dueño crea la invitación. Devuelve la invitación guardada.
  Future<Invitacion> crear({
    required String activoId,
    required String nombreCampo,
    required String duenoId,
    required String rol,
    Set<AreaEncargado> areas = const {},
    String email = '',
  }) async {
    final error = revisarEmail(email);
    if (error != null) throw ArgumentError(error);
    final permisos = rol == Invitacion.rolProfesional
        ? Invitacion.permisosProfesional
        : Invitacion.permisosDeAreas(areas);
    if (permisos.isEmpty) throw ArgumentError('Elegí al menos una tarea.');

    final ahora = DateTime.now();
    final inv = Invitacion(
      codigo: _nuevoCodigo(),
      activoId: activoId,
      nombreCampo: nombreCampo,
      creadoPor: duenoId,
      rol: rol,
      permisos: permisos,
      email: email.trim().toLowerCase(),
      fecha: ahora,
      vence: ahora.add(const Duration(days: 7)),
    );
    await _db.collection(coleccion).doc(inv.codigo).set(inv.toMap());
    return inv;
  }

  /// Invitaciones sin usar ni vencer de un campo (las ve el dueño).
  Future<List<Invitacion>> pendientesDelCampo(
      String activoId, String duenoId, String rol) async {
    final consulta = await _db
        .collection(coleccion)
        .where('creadoPor', isEqualTo: duenoId)
        .get();
    return consulta.docs
        .map((d) => Invitacion.fromMap(d.id, d.data()))
        .where((i) => i.activoId == activoId && i.rol == rol && i.pendiente)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  /// El dueño cancela una invitación que nadie usó.
  Future<void> cancelar(Invitacion inv) =>
      _db.collection(coleccion).doc(inv.codigo).delete();

  /// Invitaciones esperando a quien entró con este Gmail.
  Future<List<Invitacion>> pendientesParaMail(String? email) async {
    final e = (email ?? '').trim().toLowerCase();
    if (e.isEmpty) return [];
    final consulta =
        await _db.collection(coleccion).where('email', isEqualTo: e).get();
    return consulta.docs
        .map((d) => Invitacion.fromMap(d.id, d.data()))
        .where((i) => i.pendiente)
        .toList();
  }

  /// Busca una invitación por código (para "Tengo un código de mi campo").
  /// Devuelve null si no existe (puede ser un código de posesión).
  Future<Invitacion?> buscar(String texto) async {
    final codigo = normalizar(texto);
    if (codigo.length != 8) return null;
    final d = await _db.collection(coleccion).doc(codigo).get();
    final m = d.data();
    if (!d.exists || m == null) return null;
    final inv = Invitacion.fromMap(codigo, m);
    if (inv.usada) {
      throw const InvitacionNoValida('Esa invitación ya se usó.');
    }
    if (inv.vencida) {
      throw const InvitacionNoValida(
          'Esa invitación venció. Pedile al dueño del campo una nueva.');
    }
    return inv;
  }

  /// La persona acepta: marca la invitación como usada y crea sus permisos.
  /// Si se corta a mitad de camino, se puede volver a tocar "Aceptar".
  Future<void> aceptar(Invitacion inv, String uid) async {
    if (uid == inv.creadoPor) {
      throw const InvitacionNoValida('No podés aceptar tu propia invitación.');
    }
    final ref = _db.collection(coleccion).doc(inv.codigo);
    if (!inv.usada) {
      await ref.update({
        'usadoPor': uid,
        'usadoEn': FieldValue.serverTimestamp(),
      });
    } else if (inv.usadoPor != uid) {
      throw const InvitacionNoValida('Esa invitación ya se usó.');
    }

    // Un minuto antes: si el reloj del celular está adelantado, igual
    // queda vigente para las reglas.
    final ahora = DateTime.now().subtract(const Duration(minutes: 1));
    final rol = inv.esProfesional
        ? RolAutorizacion.profesional
        : RolAutorizacion.encargado;

    for (final texto in inv.permisos) {
      final par = Invitacion.separar(texto);
      if (par == null) continue;
      final (permiso, ambito) = par;
      await _autorizaciones.guardar(AutorizacionActivo(
        autorizacionId: '',
        activoId: inv.activoId,
        usuarioAutorizado: uid,
        quienOtorga: inv.creadoPor,
        rol: rol,
        permiso: permiso,
        // El nombre del campo viaja acá: el encargado o profesional no lee
        // el expediente (igual que en GAP-ENC-01 y AF-093).
        ambito: AmbitoAutorizacion(tipo: ambito, descripcion: inv.nombreCampo),
        fechaInicio: ahora,
        estado: EstadoAutorizacion.activa,
        fechaOtorgamiento: ahora,
        motivo: 'invitacion:${inv.codigo}',
      ));
    }
  }

  /// Texto listo para mandar por WhatsApp.
  static String mensaje(Invitacion inv) {
    final quien = inv.esProfesional ? 'profesional' : 'encargado';
    final pasos = StringBuffer()
      ..writeln('Hola, te invito como $quien a mi campo '
          '"${inv.nombreCampo}" en Agro Fields.')
      ..writeln()
      ..writeln('1. Bajá la app Agro Fields.');
    if (inv.email.isNotEmpty) {
      pasos
        ..writeln('2. Entrá con Google usando este mail: ${inv.email}')
        ..writeln('3. Te va a aparecer la invitación: tocá "Aceptar".')
        ..writeln()
        ..writeln('Si entrás con otro mail, andá a Menú → "Tengo un código '
            'de mi campo" y pegá este código: ${mostrar(inv.codigo)}');
    } else {
      pasos
        ..writeln('2. Entrá con tu cuenta de Google.')
        ..writeln('3. Andá a Menú → "Tengo un código de mi campo" y pegá '
            'este código: ${mostrar(inv.codigo)}');
    }
    pasos
      ..writeln()
      ..write('El código sirve una sola vez y vence en 7 días.');
    return pasos.toString();
  }
}
