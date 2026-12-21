import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme/agro_tema.dart';
import '../../models/activos/activo_agro_model_v2.dart';
import '../../models/activos/invitacion_model.dart';
import '../../services/invitacion_service.dart';
import '../../widgets/invitaciones_para_mi.dart';
import '../../services/activo_agro_service_v2.dart';
import '../../services/posesion_service.dart';
import '../../widgets/barra_campo.dart';
import '../produccion/produccion_estilo.dart';
import 'detalle_activo_agro_screen.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-038 F (27/11/2026): el dueño pega el código que le mandó el broker,
/// ve de qué campo es y confirma que es suyo.
class TomarPosesionScreen extends StatefulWidget {
  const TomarPosesionScreen({super.key});

  @override
  State<TomarPosesionScreen> createState() => _TomarPosesionScreenState();
}

class _TomarPosesionScreenState extends State<TomarPosesionScreen> {
  final _servicio = PosesionService();
  final _codigo = TextEditingController();
  CodigoPosesion? _encontrado;

  /// AF-171: el mismo lugar sirve para los códigos de invitación.
  Invitacion? _invitacion;
  String? _error;
  bool _ocupado = false;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    setState(() {
      _ocupado = true;
      _error = null;
      _encontrado = null;
      _invitacion = null;
    });
    try {
      // AF-171: primero se fija si es una invitación de encargado o
      // profesional; si no, sigue como código de posesión.
      final inv = await InvitacionService().buscar(_codigo.text);
      if (inv != null) {
        if (mounted) setState(() => _invitacion = inv);
        return;
      }
      final c = await _servicio.buscar(_codigo.text);
      if (mounted) setState(() => _encontrado = c);
    } on InvitacionNoValida catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } on CodigoPosesionNoValido catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (e) {
      if (mounted) setState(() => _error = mensajeDeError('No se pudo buscar el código', e));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _confirmar() async {
    final c = _encontrado;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (c == null || uid == null) return;
    setState(() => _ocupado = true);
    try {
      await _servicio.tomarPosesion(c, uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Listo: ${c.nombreCampo} ya figura a tu nombre.')));
      // MERC-3A (30/11/2026): va directo a la ficha del campo, donde arriba
      // está la tarjeta del broker con "Quitar al broker" (el dueño decide
      // si el broker sigue o no). Sin señal, vuelve como antes.
      ActivoAgroV2? campo;
      try {
        campo = await ActivoAgroServiceV2().obtenerActivoPorId(c.activoId);
      } catch (_) {}
      if (!mounted) return;
      final abrir = campo;
      if (abrir != null) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) => DetalleActivoAgroScreen(activo: abrir)));
        return;
      }
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'No se pudo tomar posesión. Revisá que el '
          'código sea tuyo y no esté vencido.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _encontrado;
    return Scaffold(
      backgroundColor: AgroTema.crema,
      appBar: BarraCampo(title: const Text('Tengo un código de mi campo')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Si un broker o una inmobiliaria cargó tu campo, o si '
                'compraste un campo que ya está en Agro Fields, te mandaron '
                'un código. Pegalo acá para que el campo quede a tu nombre. '
                'También sirve si el dueño te invitó como encargado o '
                'profesional.',
                style: TextStyle(fontSize: 15, color: AgroTema.pizarra),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codigo,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Código',
                  hintText: 'AF-7K3P9QXM',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _buscar(),
              ),
              const SizedBox(height: 12),
              BotonGrande(
                texto: 'Buscar',
                icono: Icons.search,
                ocupado: _ocupado && c == null,
                onPressed: _ocupado ? null : _buscar,
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!,
                    style: const TextStyle(
                        color: AgroTema.rojo, fontWeight: FontWeight.w600)),
              ],
              if (_invitacion != null) ...[
                const SizedBox(height: 20),
                TarjetaInvitacion(
                  invitacion: _invitacion!,
                  onListo: () => setState(() {
                    _invitacion = null;
                    _codigo.clear();
                  }),
                ),
              ],
              if (c != null) ...[
                const SizedBox(height: 20),
                TarjetaBlanca(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                            c.esCambioDeDueno
                                ? '¿Compraste este campo?'
                                : '¿Sos el dueño de este campo?',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(c.nombreCampo,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        if (c.lugar.isNotEmpty)
                          Text(c.lugar,
                              style: const TextStyle(
                                  color: AgroTema.pizarraSuave)),
                        const SizedBox(height: 10),
                        Text(
                          c.esCambioDeDueno
                              // MERC-3B (30/11/2026): venta del campo.
                              ? 'Vas a quedar como nuevo dueño, con toda la '
                                  'historia del campo. Quedás como dueño '
                                  'declarado hasta que subas la escritura. '
                                  'El dueño anterior y su personal dejan de '
                                  'ver el campo; vos invitás a quien quieras.'
                              : 'Vas a quedar como dueño declarado hasta que '
                                  'subas la escritura. El broker sigue '
                                  'trabajando el aviso y cada cambio que haga '
                                  'te llega a la campanita.',
                          style: const TextStyle(
                              fontSize: 13, color: AgroTema.pizarraSuave),
                        ),
                        const SizedBox(height: 14),
                        BotonGrande(
                          texto: c.esCambioDeDueno
                              ? 'Sí, lo compré'
                              : 'Sí, es mío',
                          icono: Icons.verified_outlined,
                          ocupado: _ocupado,
                          onPressed: _ocupado ? null : _confirmar,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
