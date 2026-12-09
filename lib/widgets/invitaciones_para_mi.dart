import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/theme/agro_tema.dart';
import '../models/activos/invitacion_model.dart';
import '../models/activos/permisos_encargado.dart';
import '../screens/encargados/campos_encargado_screen.dart';
import '../screens/produccion/produccion_estilo.dart';
import '../screens/profesionales/campos_profesional_screen.dart';
import '../services/invitacion_service.dart';

/// AF-171 (02/12/2026): tarjeta del Inicio "Te invitaron a un campo".
/// Busca invitaciones para el Gmail con el que entró la persona (Google ya
/// lo verificó). Si no hay, no muestra nada.
class InvitacionesParaMi extends StatefulWidget {
  /// 04/12/2026: avisa al Inicio cuando acepta (para mostrar "Campos donde
  /// trabajo").
  final VoidCallback? alAceptar;
  const InvitacionesParaMi({super.key, this.alAceptar});

  @override
  State<InvitacionesParaMi> createState() => _InvitacionesParaMiState();
}

class _InvitacionesParaMiState extends State<InvitacionesParaMi> {
  List<Invitacion> _lista = [];
  final Set<String> _ocultas = {};

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null || !usuario.emailVerified) return;
    try {
      final l = await InvitacionService().pendientesParaMail(usuario.email);
      final propias = l.where((i) => i.creadoPor != usuario.uid).toList();
      if (mounted) setState(() => _lista = propias);
    } catch (_) {
      // Sin señal no se muestra: vuelve a buscar la próxima vez.
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _lista.where((i) => !_ocultas.contains(i.codigo)).toList();
    if (visibles.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final inv in visibles)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TarjetaInvitacion(
              invitacion: inv,
              onListo: () {
                setState(() => _ocultas.add(inv.codigo));
                widget.alAceptar?.call();
              },
            ),
          ),
      ],
    );
  }
}

/// Tarjeta con la invitación y los botones "Aceptar" / "Ahora no".
/// La usan el Inicio y "Tengo un código de mi campo".
class TarjetaInvitacion extends StatefulWidget {
  final Invitacion invitacion;
  final VoidCallback onListo;

  const TarjetaInvitacion({
    super.key,
    required this.invitacion,
    required this.onListo,
  });

  @override
  State<TarjetaInvitacion> createState() => _TarjetaInvitacionState();
}

class _TarjetaInvitacionState extends State<TarjetaInvitacion> {
  bool _ocupado = false;
  String? _error;

  Future<void> _aceptar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final inv = widget.invitacion;
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await InvitacionService().aceptar(inv, uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Listo: ya sos ${inv.esProfesional ? 'profesional' : 'encargado'} '
              'de ${inv.nombreCampo}.')));
      widget.onListo();
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => inv.esProfesional
              ? const CamposProfesionalScreen()
              : const CamposEncargadoScreen()));
    } on InvitacionNoValida catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'No se pudo aceptar. Revisá la señal y '
            'probá de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = widget.invitacion;
    final queHace = inv.esProfesional
        ? 'Vas a poder registrar tus visitas y recomendaciones.'
        : 'Vas a poder cargar: ${inv.areas.map(nombreArea).join(' · ')}.';
    return TarjetaBlanca(
      colorBorde: AgroTema.terracota,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const IconoCirculo(Icons.mail_outline,
                    color: AgroTema.terracota, tamano: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Te invitaron al campo ${inv.nombreCampo} como '
                    '${inv.esProfesional ? 'profesional' : 'encargado'}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(queHace,
                style: const TextStyle(
                    fontSize: 13, color: AgroTema.pizarraSuave)),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(
                      color: AgroTema.rojo, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 12),
            BotonGrande(
              texto: 'Aceptar',
              icono: Icons.check,
              ocupado: _ocupado,
              onPressed: _ocupado ? null : _aceptar,
            ),
            TextButton(
              onPressed: _ocupado ? null : widget.onListo,
              child: const Text('Ahora no'),
            ),
          ],
        ),
      ),
    );
  }
}
