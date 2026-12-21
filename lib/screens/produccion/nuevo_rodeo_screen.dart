import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/evento_productivo_model.dart';
import '../../models/activos/grupo_productivo_model.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/produccion_service.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';
import '../../core/utils/leer_numero.dart';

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

  /// Carga fácil (16/12/2026): si se entra desde "¿Qué animales hay acá?"
  /// en un potrero, ese lugar ya viene elegido.
  final String? unidadInicialId;

  /// Carga fácil (16/12/2026): la actividad con la que arranca
  /// ('ganaderia', 'avicultura' o 'piscicultura').
  final String? actividadInicial;

  const NuevoRodeoScreen({
    super.key,
    required this.activoAgroId,
    required this.unidades,
    this.unidadInicialId,
    this.actividadInicial,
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
    if (actividadesAnimales.contains(widget.actividadInicial)) {
      actividad = widget.actividadInicial!;
    }
    _elegirPrimerLugar();
    if (_lugaresDelAnimal.any((u) => u.unidadId == widget.unidadInicialId)) {
      unidadInicialId = widget.unidadInicialId;
    }
  }

  /// Carga fácil (16/12/2026): si no escribe nombre, se arma solo con lo
  /// que eligió, por ejemplo "Vacas · Potrero 2".
  String get _nombreAutomatico {
    final lugar = widget.unidades
        .where((u) => u.unidadId == unidadInicialId)
        .map((u) => u.nombre)
        .firstOrNull;
    final partes = [
      if (categoria != null) nombreCategoria(categoria!),
      if (lugar != null) lugar,
    ];
    if (partes.isEmpty) {
      if (_esApicultura) return 'Colmenas';
      return _esGanaderia ? 'Rodeo' : 'Lote de ${_nombreActividad(actividad).toLowerCase()}';
    }
    return partes.join(' · ');
  }

  /// Carga fácil (16/12/2026): botones − y + para la cantidad.
  void _sumar(int cuanto) {
    final actual = leerEnteroCampo(_cantidad.text) ?? 0;
    final nuevo = actual + cuanto;
    setState(() => _cantidad.text = nuevo <= 0 ? '' : '$nuevo');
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
      case 'apicultura':
        tipos = {TipoUnidadProductiva.apiario, TipoUnidadProductiva.otro};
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
    // 16/12/2026: con uno solo ya viene marcado; con varios, se elige.
    unidadInicialId = lugares.length == 1 ? lugares.first.unidadId : null;
  }

  String get _textoSinLugares {
    switch (actividad) {
      case 'avicultura':
        return 'Todavía no hay galpones cargados. Podés guardar igual '
            'y cargar el galpón después.';
      case 'piscicultura':
        return 'Todavía no hay estanques cargados. Podés guardar igual '
            'y cargar el estanque después.';
      case 'apicultura':
        return 'Todavía no hay apiarios cargados. Podés guardar igual '
            'y cargar el apiario después.';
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

    // Carga fácil (16/12/2026): el nombre ya no es obligatorio.
    final escrito = _nombre.text.trim();
    final nombre = escrito.isEmpty ? _nombreAutomatico : escrito;

    // 14/12/2026: si puso cuántos animales hay, se arma la Entrada y se
    // revisa ANTES de guardar nada, así no queda un rodeo a medias.
    final textoCantidad = _cantidad.text.trim();
    // 16/12/2026: la cantidad y el lugar son obligatorios (sin lugar solo
    // si el campo todavía no tiene ninguno).
    if (textoCantidad.isEmpty) {
      _avisar(_esApicultura
          ? 'Poné cuántas colmenas tenés.'
          : 'Poné cuántos animales hay.');
      return;
    }
    if (_lugaresDelAnimal.isNotEmpty && unidadInicialId == null) {
      _avisar(_esGanaderia
          ? 'Elegí en qué potrero están.'
          : 'Elegí en qué lugar están.');
      return;
    }
    EventoProductivo? entrada;
    if (textoCantidad.isNotEmpty) {
      final cantidad = leerEnteroCampo(textoCantidad);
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
      _avisar(mensajeDeError('No se pudo guardar', e));
    }
  }

  bool get _esGanaderia => actividad == 'ganaderia';

  bool get _actividadFija =>
      actividadesAnimales.contains(widget.actividadInicial);

  /// Concepto 25.64 (18/12/2026): con abejas se habla como el apicultor.
  bool get _esApicultura => actividad == 'apicultura';

  /// De dónde vienen, en palabras de cada actividad (produccion_estilo).
  List<OrigenAlta> get _origenes => origenesPara(actividad);

  String _nombreOrigen(OrigenAlta o) => nombreOrigenPara(actividad, o);

  String _ejemploNombre() {
    switch (actividad) {
      case 'avicultura':
        return 'Galpón 1 parrilleros';
      case 'piscicultura':
        return 'Estanque 2 tilapias';
      case 'apicultura':
        return 'Colmenas del apiario del monte';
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
      case 'apicultura':
        return 'Abejas';
      default:
        return 'Ganadería';
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final hayCantidad = _cantidad.text.trim().isNotEmpty;
    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        title: Text(_esGanaderia
            ? '¿Qué animales hay?'
            : actividad == 'apicultura'
                ? '¿Cuántas colmenas hay?'
                : 'Nuevo lote'),
      ),
      // Carga fácil (16/12/2026): primero lo importante (qué, cuántos, de
      // dónde y dónde); el nombre, la etapa y de quién son van en
      // "Más datos", que es opcional.
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          // 18/12/2026: si se entró desde una actividad (por ejemplo,
          // Apicultura), ya se sabe qué son: no se pregunta de nuevo.
          if (!_actividadFija) ...[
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
          ],
          EtiquetaCampo(_esGanaderia
              ? '¿Cuáles?'
              : _esApicultura
                  ? '¿Colmenas o núcleos?'
                  : '¿Qué son?'),
          OpcionesTocar<String>(
            opciones: categoriasBasePara(actividad),
            elegida: categoria,
            etiqueta: nombreCategoria,
            alElegir: (c) => setState(() => categoria = c),
          ),
          // 18/12/2026: se cuentan cajones, no abejas; se dice claro.
          EtiquetaCampo(!_esApicultura
              ? '¿Cuántos hay hoy?'
              : categoria == 'núcleos'
                  ? '¿Cuántos núcleos tenés hoy? (cajones)'
                  : '¿Cuántas colmenas tenés hoy? (cajones)'),
          Row(
            children: [
              _botonCantidad(Icons.remove, 'Uno menos', () => _sumar(-1)),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _cantidad,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700),
                  decoration: decoracionCampo(ayuda: '0'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              _botonCantidad(Icons.add, 'Uno más', () => _sumar(1)),
            ],
          ),
          if (hayCantidad) ...[
            const EtiquetaCampo('¿De dónde vienen?'),
            OpcionesTocar<OrigenAlta>(
              opciones: _origenes,
              elegida: origen,
              etiqueta: _nombreOrigen,
              // 16/12/2026: "de dónde vienen" ya dice de quién son, así
              // no hay que elegirlo dos veces (se puede cambiar en Más datos).
              alElegir: (o) => setState(() {
                origen = o;
                tenencia = switch (o) {
                  OrigenAlta.capitalizacion => TenenciaAnimales.capitalizacion,
                  OrigenAlta.hoteleria => TenenciaAnimales.hoteleria,
                  OrigenAlta.compra ||
                  OrigenAlta.nacimiento =>
                    TenenciaAnimales.propios,
                  OrigenAlta.otro => tenencia,
                };
              }),
            ),
          ],
          EtiquetaCampo(_esGanaderia
              ? '¿En qué potrero están?'
              : actividad == 'apicultura'
                  ? '¿En qué apiario están?'
                  : '¿En qué galpón o estanque están?'),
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
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: EstiloProduccion.terracotaClaro,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _nombre.text.trim().isEmpty
                  ? 'Se va a llamar "$_nombreAutomatico". Si querés otro '
                      'nombre, ponelo en "Más datos".'
                  : 'Se va a llamar "${_nombre.text.trim()}".',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context)
                .copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text(
                'Más datos (opcional)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              children: [
                const EtiquetaCampo('Nombre'),
                TextField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      decoracionCampo(ayuda: 'Ej.: ${_ejemploNombre()}'),
                  onChanged: (_) => setState(() {}),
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
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _esApicultura
                ? 'Si tenés colmenas y núcleos, cargá unas acá y las otras '
                    'después con "+ Anotar lo que hiciste" → Entraron.'
                : 'Si tenés animales de varias clases (por ejemplo vacas y '
                    'terneros), cargá una acá y las demás después con '
                    '"+ Anotar lo que hiciste" → Entraron.',
            style: TextStyle(
              fontSize: 15,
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
            texto: _esGanaderia
                ? 'Guardar animales'
                : _esApicultura
                    ? 'Guardar colmenas'
                    : 'Guardar lote',
            ocupado: guardando,
            onPressed: guardar,
          ),
        ),
      ),
    );
  }

  Widget _botonCantidad(IconData icono, String ayuda, VoidCallback alTocar) {
    return SizedBox(
      width: 56,
      height: 56,
      child: IconButton.filledTonal(
        tooltip: ayuda,
        iconSize: 28,
        onPressed: alTocar,
        icon: Icon(icono),
      ),
    );
  }
}
