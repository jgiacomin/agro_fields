import 'package:flutter/material.dart';

import '../../models/activos/autorizacion_activo_model.dart';
import '../../models/activos/intervencion_profesional_model.dart';
import '../../services/profesional_service.dart';
import '../produccion/produccion_estilo.dart';
import 'intervenciones_screen.dart';
import 'profesionales_textos.dart';
import '../../widgets/barra_campo.dart';
import '../../models/activos/invitacion_model.dart';
import '../../widgets/invitar_persona.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-093: el dueño invita profesionales a su campo, les quita el acceso
/// y ve todo lo que registraron.
class ProfesionalesActivoScreen extends StatefulWidget {
  final String activoAgroId;
  final String nombreActivo;

  const ProfesionalesActivoScreen({
    super.key,
    required this.activoAgroId,
    required this.nombreActivo,
  });

  @override
  State<ProfesionalesActivoScreen> createState() =>
      _ProfesionalesActivoScreenState();
}

class _ProfesionalesActivoScreenState extends State<ProfesionalesActivoScreen> {
  final ProfesionalService _servicio = ProfesionalService();
  bool cargando = true;
  String? error;
  List<AutorizacionActivo> profesionales = [];
  List<IntervencionProfesional> intervenciones = [];

  /// AF-171: cambia para recargar las invitaciones sin aceptar.
  int _versionInvitaciones = 0;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final p = await _servicio.profesionalesDelCampo(widget.activoAgroId);
      final i = await _servicio.intervencionesDelCampo(widget.activoAgroId);
      if (!mounted) return;
      setState(() {
        profesionales = p;
        intervenciones = i;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = mensajeDeError('No se pudo cargar', e);
        cargando = false;
      });
    }
  }

  /// Nombre declarado del profesional, tomado de sus intervenciones.
  String _nombreDe(String uid) {
    for (final i in intervenciones) {
      if (i.profesionalId == uid && i.profesionalNombre.isNotEmpty) {
        return i.profesionalNombre;
      }
    }
    return 'Profesional (código ${codigoCorto(uid)})';
  }

  /// AF-171 (02/12/2026): invitar por Gmail o con código del dueño.
  Future<void> _invitar() async {
    final creada = await invitarPersona(
      context,
      activoId: widget.activoAgroId,
      nombreCampo: widget.nombreActivo,
      rol: Invitacion.rolProfesional,
    );
    if (creada && mounted) setState(() => _versionInvitaciones++);
  }

  Future<void> _revocar(AutorizacionActivo a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitar acceso'),
        content: Text(
            '${_nombreDe(a.usuarioAutorizado)} ya no podrá registrar '
            'intervenciones. Lo que ya registró queda en el campo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Quitar acceso'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _servicio.revocar(a);
      await cargar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeDeError('No se pudo quitar el acceso', e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(
        title: const Text('Profesionales'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        BotonGrande(texto: 'Reintentar', onPressed: cargar),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        widget.nombreActivo,
                        style: const TextStyle(
                            fontSize: 14, color: EstiloProduccion.textoSuave),
                      ),
                      const SizedBox(height: 16),
                      const TituloSeccion('Profesionales invitados', icono: Icons.badge_outlined),
                      if (profesionales.isEmpty)
                        const Text(
                          'Todavía no invitaste a nadie. Tocá "+ Invitar '
                          'profesional" y escribí el Gmail de tu agrónomo, '
                          'veterinario o técnico. Solo registra lo suyo: no '
                          've el resto del expediente.',
                          style: TextStyle(
                              color: EstiloProduccion.textoSuave, height: 1.4),
                        ),
                      for (final a in profesionales) _tarjetaProfesional(a),
                      InvitacionesPendientes(
                        activoId: widget.activoAgroId,
                        rol: Invitacion.rolProfesional,
                        version: _versionInvitaciones,
                      ),
                      const SizedBox(height: 24),
                      const TituloSeccion('Intervenciones registradas', icono: Icons.assignment_outlined),
                      if (intervenciones.isEmpty)
                        const Text(
                          'Todavía no hay intervenciones.',
                          style: TextStyle(color: EstiloProduccion.textoSuave),
                        ),
                      ...intervenciones.map(tarjetaIntervencion),
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: '+ Invitar profesional',
            onPressed: cargando ? null : _invitar,
          ),
        ),
      ),
    );
  }

  Widget _tarjetaProfesional(AutorizacionActivo a) {
    final activa = a.estado == EstadoAutorizacion.activa;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TarjetaBlanca(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              IconoCirculo(
                Icons.badge,
                color: activa
                    ? EstiloProduccion.verde
                    : EstiloProduccion.textoSuave,
                tamano: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nombreDe(a.usuarioAutorizado),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      activa
                          ? 'Con acceso desde el ${fechaCorta(a.fechaOtorgamiento)}'
                          : 'Sin acceso (quitado)',
                      style: const TextStyle(
                          fontSize: 13, color: EstiloProduccion.textoSuave),
                    ),
                  ],
                ),
              ),
              if (activa)
                TextButton(
                  onPressed: () => _revocar(a),
                  child: const Text('Quitar'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
