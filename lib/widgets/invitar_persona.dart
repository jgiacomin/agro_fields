import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/agro_tema.dart';
import '../models/activos/invitacion_model.dart';
import '../models/activos/permisos_encargado.dart';
import '../screens/produccion/produccion_estilo.dart';
import '../services/invitacion_service.dart';
import '../core/utils/mensaje_error.dart';

/// AF-171 (02/12/2026): el dueño invita a un encargado o profesional.
/// Escribe el Gmail (o lo deja vacío para usar solo código), elige qué puede
/// cargar (encargado) y recibe el código con el mensaje listo para WhatsApp.
/// Devuelve true si se creó la invitación.
Future<bool> invitarPersona(
  BuildContext context, {
  required String activoId,
  required String nombreCampo,
  required String rol,
}) async {
  final esProfesional = rol == Invitacion.rolProfesional;
  final mail = TextEditingController();
  final elegidas = <AreaEncargado>{AreaEncargado.produccion};
  String? error;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(esProfesional ? 'Invitar profesional' : 'Invitar encargado'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Escribí el Gmail con el que va a entrar a la app.'),
              const SizedBox(height: 10),
              TextField(
                controller: mail,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: decoracionCampo(ayuda: 'nombre@gmail.com'),
              ),
              const SizedBox(height: 6),
              const Text(
                'Si no tiene mail, dejalo vacío: te damos un código para '
                'mandarle.',
                style: TextStyle(fontSize: 12, color: EstiloProduccion.textoSuave),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!,
                    style: const TextStyle(
                        color: AgroTema.rojo, fontWeight: FontWeight.w600)),
              ],
              if (!esProfesional) ...[
                const SizedBox(height: 14),
                const Text('¿Qué puede hacer?',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                for (final area in AreaEncargado.values)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: elegidas.contains(area),
                    onChanged: (v) => setD(() {
                      v == true ? elegidas.add(area) : elegidas.remove(area);
                    }),
                    title: Text(nombreArea(area)),
                    subtitle: Text(ayudaArea(area),
                        style: const TextStyle(fontSize: 12)),
                  ),
                const Text(
                  'No ve el expediente privado, los documentos, los cheques '
                  'ni las emergencias.',
                  style: TextStyle(
                      fontSize: 12, color: EstiloProduccion.textoSuave),
                ),
              ] else ...[
                const SizedBox(height: 12),
                const Text(
                  'Va a poder registrar sus visitas y recomendaciones. No ve '
                  'el resto del campo.',
                  style: TextStyle(
                      fontSize: 12, color: EstiloProduccion.textoSuave),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final e = InvitacionService.revisarEmail(mail.text);
              if (e != null) {
                setD(() => error = e);
                return;
              }
              if (!esProfesional && elegidas.isEmpty) {
                setD(() => error = 'Elegí al menos una tarea.');
                return;
              }
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Invitar'),
          ),
        ],
      ),
    ),
  );
  final email = mail.text;
  mail.dispose();
  if (ok != true || !context.mounted) return false;

  try {
    final inv = await InvitacionService().crear(
      activoId: activoId,
      nombreCampo: nombreCampo,
      duenoId: FirebaseAuth.instance.currentUser?.uid ?? '',
      rol: rol,
      areas: elegidas,
      email: email,
    );
    if (!context.mounted) return true;
    await mostrarInvitacionCreada(context, inv);
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensajeDeError('No se pudo crear la invitación', e))),
    );
    return false;
  }
}

/// Muestra el código y el botón "Copiar mensaje" (también desde la lista de
/// invitaciones pendientes).
Future<void> mostrarInvitacionCreada(BuildContext context, Invitacion inv) {
  final mensaje = InvitacionService.mensaje(inv);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Invitación lista'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              inv.email.isNotEmpty
                  ? 'Cuando entre a la app con ${inv.email}, le aparece la '
                      'invitación. Avisale con este mensaje:'
                  : 'Mandale este mensaje con el código:',
            ),
            const SizedBox(height: 12),
            // Tocar el código copia SOLO el código (como en "Pasar el campo
            // a otro dueño").
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(
                    text: InvitacionService.mostrar(inv.codigo)));
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Código copiado')));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      InvitacionService.mostrar(inv.codigo),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: AgroTema.terracota),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.copy, size: 18, color: AgroTema.terracota),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tocá el código para copiar solo el código. Sirve una sola vez '
              'y vence en 7 días. Cuando la acepte, ya puede cargar.',
              style: TextStyle(fontSize: 12, color: EstiloProduccion.textoSuave),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cerrar'),
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.copy),
          label: const Text('Copiar mensaje'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: mensaje));
            if (!ctx.mounted) return;
            ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                content: Text('Mensaje copiado. Pegalo en WhatsApp.')));
          },
        ),
      ],
    ),
  );
}

/// AF-171: invitaciones sin usar de un campo, con "Ver" y "Cancelar".
/// Cambiá [version] para que se vuelva a cargar.
class InvitacionesPendientes extends StatefulWidget {
  final String activoId;
  final String rol;
  final int version;

  const InvitacionesPendientes({
    super.key,
    required this.activoId,
    required this.rol,
    this.version = 0,
  });

  @override
  State<InvitacionesPendientes> createState() => _InvitacionesPendientesState();
}

class _InvitacionesPendientesState extends State<InvitacionesPendientes> {
  final _servicio = InvitacionService();
  List<Invitacion> _lista = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(covariant InvitacionesPendientes old) {
    super.didUpdateWidget(old);
    if (old.version != widget.version) _cargar();
  }

  Future<void> _cargar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final l =
          await _servicio.pendientesDelCampo(widget.activoId, uid, widget.rol);
      if (mounted) setState(() => _lista = l);
    } catch (_) {
      // Sin señal no se muestran: no es grave.
    }
  }

  Future<void> _cancelar(Invitacion inv) async {
    try {
      await _servicio.cancelar(inv);
      await _cargar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeDeError('No se pudo cancelar', e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lista.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const TituloSeccion('Invitaciones sin aceptar',
            icono: Icons.mail_outline),
        for (final inv in _lista)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TarjetaBlanca(
              onTap: () => mostrarInvitacionCreada(context, inv),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                child: Row(
                  children: [
                    const IconoCirculo(Icons.hourglass_top,
                        color: EstiloProduccion.dorado, tamano: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              inv.email.isNotEmpty
                                  ? inv.email
                                  : 'Código ${InvitacionService.mostrar(inv.codigo)}',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600)),
                          Text(
                            'Vence el ${inv.vence.day}/${inv.vence.month} · '
                            'tocá para copiar el mensaje',
                            style: const TextStyle(
                                fontSize: 12,
                                color: EstiloProduccion.textoSuave),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cancelar invitación',
                      icon: const Icon(Icons.close),
                      onPressed: () => _cancelar(inv),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
