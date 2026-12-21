import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/colmena_model.dart';
import '../../services/colmena_service.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';

/// AF-190 (2c, 18/12/2026): la ficha de una colmena con su anotador.
/// Botones rápidos (reina, fuerza, reserva, alimento) + un renglón, y la
/// historia de esa colmena. Las notas no se editan ni se borran.
/// Devuelve true si el apicultor tocó "Archivar".
class FichaColmenaScreen extends StatefulWidget {
  final Colmena colmena;
  final String nombreApiario;

  const FichaColmenaScreen({
    super.key,
    required this.colmena,
    required this.nombreApiario,
  });

  @override
  State<FichaColmenaScreen> createState() => _FichaColmenaScreenState();
}

class _FichaColmenaScreenState extends State<FichaColmenaScreen> {
  final ColmenaService _servicio = ColmenaService();
  final TextEditingController _texto = TextEditingController();

  final Set<String> marcadas = {};
  List<NotaColmena> notas = [];
  bool cargando = true;
  bool guardando = false;
  String? error;

  /// 18/12/2026: después de guardar se muestra "Nota guardada" y el botón
  /// para volver, así queda claro que terminó.
  bool recienGuardada = false;

  // Un ID por nota: tocar Guardar dos veces no la duplica.
  late String notaId = _servicio.nuevoIdNota();

  Colmena get c => widget.colmena;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final lista =
          await _servicio.notasDeColmena(c.activoAgroId, c.colmenaId);
      if (!mounted) return;
      setState(() {
        notas = lista;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cargando = false;
        error = 'No se pudo leer la historia (¿hay señal?).';
      });
    }
  }

  void tocar(String clave, String? opuesta) {
    setState(() {
      recienGuardada = false;
      if (marcadas.contains(clave)) {
        marcadas.remove(clave);
      } else {
        marcadas.add(clave);
        if (opuesta != null) marcadas.remove(opuesta);
      }
    });
  }

  bool get hayAlgo =>
      marcadas.isNotEmpty || _texto.text.trim().isNotEmpty;

  Future<void> guardar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || !hayAlgo) return;
    final texto = _texto.text.trim();
    final nota = NotaColmena(
      notaId: notaId,
      colmenaId: c.colmenaId,
      activoAgroId: c.activoAgroId,
      grupoId: c.grupoId,
      // En el orden de los botones.
      marcas: [
        for (final (k, _, _) in marcasColmena)
          if (marcadas.contains(k)) k,
      ],
      texto: texto.isEmpty ? null : texto,
      fecha: DateTime.now(),
      cargadoPor: uid,
    );
    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final r = await _servicio.anotar(nota);
      if (!mounted) return;
      avisarGuardado(mensajero, r);
      setState(() {
        guardando = false;
        marcadas.clear();
        _texto.clear();
        notaId = _servicio.nuevoIdNota();
        recienGuardada = true;
        // Se ve en la historia enseguida, aunque no haya señal.
        notas = [nota, ...notas];
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError('No se pudo guardar', e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(title: Text(c.codigo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              const Icon(Icons.hive,
                  size: 34, color: EstiloProduccion.terracota),
              const SizedBox(width: 10),
              Text(
                c.codigo,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Apiario: ${widget.nombreApiario}',
              style: const TextStyle(fontSize: 17)),
          Text('Numerada el ${fechaCorta(c.fechaCreacion)}',
              style: const TextStyle(
                  fontSize: 15, color: EstiloProduccion.textoSuave)),
          const SizedBox(height: 18),
          const TituloSeccion('¿Qué viste hoy?', icono: Icons.edit_note),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (clave, texto, opuesta) in marcasColmena)
                FilterChip(
                  label: Text(texto, style: const TextStyle(fontSize: 16)),
                  selected: marcadas.contains(clave),
                  showCheckmark: false,
                  selectedColor: EstiloProduccion.terracotaClaro,
                  side: BorderSide(
                    color: marcadas.contains(clave)
                        ? EstiloProduccion.terracota
                        : EstiloProduccion.borde,
                    width: marcadas.contains(clave) ? 2 : 1,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  onSelected: (_) => tocar(clave, opuesta),
                ),
            ],
          ),
          const EtiquetaCampo('¿Querés anotar algo más?'),
          TextField(
            controller: _texto,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(ayuda: 'Ej.: cambiar 2 cuadros'),
            onChanged: (_) => setState(() => recienGuardada = false),
          ),
          if (recienGuardada) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F2E8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: EstiloProduccion.verde),
              ),
              child: const Text(
                '✅ Nota guardada. Si no hay nada más para anotar, volvé a '
                'las colmenas.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
            ),
            const SizedBox(height: 10),
            BotonGrande(
              texto: 'Listo, volver a las colmenas',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ] else
            BotonGrande(
              texto: 'Guardar nota',
              ocupado: guardando,
              onPressed: hayAlgo ? guardar : null,
            ),
          const SizedBox(height: 22),
          const TituloSeccion('Historia de esta colmena', icono: Icons.history),
          if (cargando)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null)
            Text(error!, style: const TextStyle(color: EstiloProduccion.rojo))
          else if (notas.isEmpty)
            const EstadoVacio(
              icono: Icons.history,
              texto: 'Todavía no hay notas. Tocá lo que viste y "Guardar '
                  'nota": queda con la fecha.',
            )
          else
            TarjetaBlanca(
              child: Column(
                children: [
                  for (var i = 0; i < notas.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      title: Text(notas[i].resumen,
                          style: const TextStyle(fontSize: 16)),
                      subtitle: Text(fechaCorta(notas[i].fecha)),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Las notas no se borran ni se cambian: si algo estuvo mal, '
            'anotá otra.',
            style: TextStyle(fontSize: 14, color: EstiloProduccion.textoSuave),
          ),
          const SizedBox(height: 28),
          // 18/12/2026: archivar va chico al final, para que no parezca
          // el paso que sigue después de anotar.
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                '¿Se perdió esta colmena o ya no la tenés? Archivarla',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: EstiloProduccion.textoSuave,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
