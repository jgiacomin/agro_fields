import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/produccion_service.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';

/// Pantalla 2 (paso 6a, GAP-PROD-01): cargar un rodeo.
/// 14/12/2026 (Concepto 25.55): si ya hay animales, se pone cuántos en esta
/// misma pantalla y se guarda solo un evento de Entrada. Antes había que
/// entrar después a "Registrar evento → Entrada", y no se entendía.
///
/// GAP-PROD-02 (18/11/2026): tambien sirve para lotes de aves y de peces.
/// Se elige la actividad arriba; etapa y tenencia son solo de ganaderia.
class NuevoRodeoScreen extends StatefulWidget {
  final String activoAgroId;
  final List<UnidadProductiva> unidades;

  const NuevoRodeoScreen({
    super.key,
    required this.activoAgroId,
    required this.unidades,
  });

  @override
  State<NuevoRodeoScreen> createState() => _NuevoRodeoScreenState();
}

class _NuevoRodeoScreenState extends State<NuevoRodeoScreen> {
  final ProduccionService _servicio = ProduccionService();
  final TextEditingController _nombre = TextEditingController();
  // 14/12/2026: animales que ya tiene el rodeo (opcional).
  final TextEditingController _cantidad = TextEditingController();

  static const etapas = [
    EtapaGanadera.cria,
    EtapaGanadera.recriaPastoril,
    EtapaGanadera.recriaCorral,
    EtapaGanadera.recriaMixta,
    EtapaGanadera.terminacion,
    EtapaGanadera.feedlot,
  ];

  static const tenencias = [
    TenenciaAnimales.propios,
    TenenciaAnimales.capitalizacion,
    TenenciaAnimales.hoteleria,
    TenenciaAnimales.desconocida,
  ];

  String actividad = 'ganaderia';
  EtapaGanadera? etapa;
  TenenciaAnimales tenencia = TenenciaAnimales.desconocida;
  String? unidadInicialId;
  // GAP-OFF-02: un solo ID por pantalla, así reintentar no duplica.
  late final String grupoId = _servicio.nuevoIdGrupo();
  late final String eventoId = _servicio.nuevoIdEvento();
  String? categoria;
  OrigenAlta? origen;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    _elegirPrimerLugar();
  }

  /// 15/12/2026: solo los lugares que sirven para el animal elegido.
  /// Ganadería: potreros, corrales, lotes y tambo. Aves: galpones.
  /// Peces: estanques. "Otro" aparece siempre, para no perder ninguno.
  /// Los archivados ya vienen sacados desde la pantalla de Producción.
  List<UnidadProductiva> get _lugaresDelAnimal {
    final Set<TipoUnidadProductiva> tipos;
    switch (actividad) {
      case 'avicultura':
        tipos = {TipoUnidadProductiva.galpon, TipoUnidadProductiva.otro};
        break;
      case 'piscicultura':
        tipos = {TipoUnidadProductiva.estanque, TipoUnidadProductiva.otro};
        break;
      default:
        tipos = {
          TipoUnidadProductiva.potrero,
          TipoUnidadProductiva.corral,
          TipoUnidadProductiva.lote,
          TipoUnidadProductiva.tambo,
          TipoUnidadProductiva.otro,
        };
    }
    return widget.unidades
        .where((u) => !u.estaArchivada && tipos.contains(u.tipo))
        .toList();
  }

  /// Al cambiar de animal, el lugar elegido tiene que ser de los nuevos.
  void _elegirPrimerLugar() {
    final lugares = _lugaresDelAnimal;
    unidadInicialId = lugares.isEmpty ? null : lugares.first.unidadId;
  }

  String get _textoSinLugares {
    switch (actividad) {
      case 'avicultura':
        return 'Todavía no hay galpones cargados. Podés guardar igual '
            'y cargar el galpón después.';
      case 'piscicultura':
        return 'Todavía no hay estanques cargados. Podés guardar igual '
            'y cargar el estanque después.';
      default:
        return 'Todavía no hay potreros ni corrales cargados. Podés '
            'guardar igual y cargar el lugar después.';
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _avisar('Tenés que iniciar sesión.');
      return;
    }

    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      _avisar('Poné un nombre, por ejemplo "${_ejemploNombre()}".');
      return;
    }

    // 14/12/2026: si puso cuántos animales hay, se arma la Entrada y se
    // revisa ANTES de guardar nada, así no queda un rodeo a medias.
    final textoCantidad = _cantidad.text.trim();
    EventoProductivo? entrada;
    if (textoCantidad.isNotEmpty) {
      final cantidad = int.tryParse(textoCantidad);
      if (cantidad == null || cantidad <= 0) {
        _avisar('La cantidad de animales tiene que ser un número entero, '
            'por ejemplo 60.');
        return;
      }
      if (categoria == null) {
        _avisar('Elegí qué animales son (por ejemplo, Novillos).');
        return;
      }
      if (origen == null) {
        _avisar('Elegí de dónde vienen (por ejemplo, Compra).');
        return;
      }
      final ahora = DateTime.now();
      entrada = EventoProductivo(
        eventoId: eventoId,
        activoAgroId: widget.activoAgroId,
        grupoId: grupoId,
        tipo: TipoEventoProductivo.alta,
        fechaHecho: ahora,
        fechaCarga: ahora,
        cargadoPor: uid,
        unidadId: unidadInicialId,
        cantidad: cantidad,
        categoria: categoria,
        origen: origen,
      );
      final errores = entrada.validar();
      if (errores.isNotEmpty) {
        _avisar(errores.join(' '));
        return;
      }
    }

    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);

    try {
      var resultado = await _servicio.crearGrupo(GrupoProductivo(
        grupoId: grupoId,
        activoAgroId: widget.activoAgroId,
        actividad: actividad,
        nombre: nombre,
        etapa: _esGanaderia ? etapa : null,
        tenencia: _esGanaderia ? tenencia : TenenciaAnimales.desconocida,
        unidadInicialId: unidadInicialId,
        creadoPor: uid,
        fechaCreacion: DateTime.now(),
      ));

      // Primero el rodeo y después la Entrada: la regla de Firestore mira
      // que el rodeo exista. Sin señal, las dos quedan en el teléfono y se
      // mandan en el mismo orden.
      if (entrada != null) {
        final resultadoEntrada = await _servicio.registrarEvento(entrada);
        if (resultadoEntrada == ResultadoGuardado.enTelefono) {
          resultado = ResultadoGuardado.enTelefono;
        }
      }

      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar('No se pudo guardar: $e');
    }
  }

  bool get _esGanaderia => actividad == 'ganaderia';

  String _ejemploNombre() {
    switch (actividad) {
      case 'avicultura':
        return 'Galpón 1 parrilleros';
      case 'piscicultura':
        return 'Estanque 2 tilapias';
      default:
        return 'Rodeo de cría';
    }
  }

  static String _nombreActividad(String a) {
    switch (a) {
      case 'avicultura':
        return 'Aves';
      case 'piscicultura':
        return 'Peces';
      default:
        return 'Ganadería';
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        title: Text(_esGanaderia ? 'Nuevo rodeo' : 'Nuevo lote'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          const EtiquetaCampo('¿Qué animales son?'),
          OpcionesTocar<String>(
            opciones: actividadesAnimales,
            elegida: actividad,
            etiqueta: _nombreActividad,
            alElegir: (a) => setState(() {
              actividad = a;
              categoria = null;
              _elegirPrimerLugar();
            }),
          ),
          const EtiquetaCampo('Nombre'),
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(ayuda: 'Ej.: ${_ejemploNombre()}'),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Es el nombre del grupo. La cantidad de animales va más abajo.',
              style: TextStyle(fontSize: 13, color: EstiloProduccion.textoSuave),
            ),
          ),
          if (_esGanaderia) ...[
            const EtiquetaCampo('Etapa'),
            OpcionesTocar<EtapaGanadera>(
              opciones: etapas,
              elegida: etapa,
              etiqueta: nombreEtapa,
              alElegir: (e) => setState(() => etapa = e),
            ),
            const EtiquetaCampo('¿De quién son los animales?'),
            OpcionesTocar<TenenciaAnimales>(
              opciones: tenencias,
              elegida: tenencia,
              etiqueta: nombreTenencia,
              alElegir: (t) => setState(() => tenencia = t),
            ),
          ],
          EtiquetaCampo(_esGanaderia
              ? '¿En qué potrero arranca?'
              : '¿En qué galpón o estanque arranca?'),
          if (_lugaresDelAnimal.isEmpty)
            Text(
              _textoSinLugares,
              style: const TextStyle(color: EstiloProduccion.textoSuave),
            )
          else
            OpcionesTocar<String>(
              opciones: _lugaresDelAnimal.map((u) => u.unidadId).toList(),
              elegida: unidadInicialId,
              etiqueta: (id) => widget.unidades
                  .firstWhere((u) => u.unidadId == id)
                  .nombre,
              alElegir: (id) => setState(() => unidadInicialId = id),
            ),
          // 14/12/2026 (Concepto 25.55): los animales, en el mismo paso.
          EtiquetaCampo(_esGanaderia
              ? '¿Cuántos animales tiene hoy? (opcional)'
              : '¿Cuántos tiene hoy? (opcional)'),
          TextField(
            controller: _cantidad,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: decoracionCampo(ayuda: 'Ej.: 60'),
            onChanged: (_) => setState(() {}),
          ),
          if (_cantidad.text.trim().isNotEmpty) ...[
            EtiquetaCampo(_esGanaderia ? '¿Qué animales son?' : '¿Qué son?'),
            OpcionesTocar<String>(
              opciones: categoriasBasePara(actividad),
              elegida: categoria,
              etiqueta: nombreCategoria,
              alElegir: (c) => setState(() => categoria = c),
            ),
            const EtiquetaCampo('¿De dónde vienen?'),
            OpcionesTocar<OrigenAlta>(
              opciones: OrigenAlta.values,
              elegida: origen,
              etiqueta: nombreOrigen,
              alElegir: (o) => setState(() => origen = o),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Si dejás la cantidad vacía, podés cargar los animales después '
            'desde el rodeo, con "Registrar evento" → Entrada. Si tenés '
            'animales de varias categorías, cargá una acá y las demás '
            'después, de la misma forma.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: EstiloProduccion.textoSuave,
            ),
          ),
          // 15/12/2026: espacio para que el botón de abajo no tape el texto.
          const SizedBox(height: 32),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: _esGanaderia ? 'Guardar rodeo' : 'Guardar lote',
            ocupado: guardando,
            onPressed: guardar,
          ),
        ),
      ),
    );
  }
}
