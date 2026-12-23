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

/// 23/12/2026: una clase de animales de la carga (por ejemplo, 50 vacas
/// compradas). Se pueden cargar varias juntas: vacas y terneros, o vacas
/// compradas y vacas nacidas en el campo. Cada una es una Entrada.
class _Clase {
  /// GAP-OFF-02: un solo ID por clase, así reintentar no duplica.
  final String eventoId;
  final TextEditingController cantidad = TextEditingController();
  String? categoria;
  OrigenAlta? origen;
  bool guardada = false;

  _Clase(this.eventoId);

  bool get hayCantidad => cantidad.text.trim().isNotEmpty;
}

class _NuevoRodeoScreenState extends State<NuevoRodeoScreen> {
  final ProduccionService _servicio = ProduccionService();
  final TextEditingController _nombre = TextEditingController();

  /// Lo que se carga, de a una clase. Siempre hay por lo menos una.
  late final List<_Clase> _clases = [_Clase(_servicio.nuevoIdEvento())];

  /// Las que se sacaron con "Sacar": se liberan al cerrar la pantalla.
  final List<_Clase> _sacadas = [];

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
  bool _grupoGuardado = false;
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
      if (_nombresClases.isNotEmpty) _nombresClases,
      if (lugar != null) lugar,
    ];
    if (partes.isEmpty) {
      if (_esApicultura) return 'Colmenas';
      return _esGanaderia ? 'Rodeo' : 'Lote de ${_nombreActividad(actividad).toLowerCase()}';
    }
    return partes.join(' · ');
  }

  /// "Vacas", "Vacas y terneros" o "Vacas, terneros y novillos".
  String get _nombresClases {
    final nombres = {
      for (final c in _clases)
        if (c.categoria != null) nombreCategoria(c.categoria!),
    }.toList();
    for (var i = 1; i < nombres.length; i++) {
      nombres[i] = nombres[i].toLowerCase();
    }
    if (nombres.length < 2) return nombres.join();
    return '${nombres.sublist(0, nombres.length - 1).join(', ')}'
        ' y ${nombres.last}';
  }

  /// Carga fácil (16/12/2026): botones − y + para la cantidad.
  void _sumar(_Clase c, int cuanto) {
    final actual = leerEnteroCampo(c.cantidad.text) ?? 0;
    final nuevo = actual + cuanto;
    setState(() => c.cantidad.text = nuevo <= 0 ? '' : '$nuevo');
  }

  /// Qué le falta a una clase para poder guardarla. null = está completa.
  String? _faltaEn(_Clase c) {
    if (c.categoria == null) {
      return _esApicultura
          ? 'Elegí si son colmenas o núcleos.'
          : 'Elegí qué animales son (por ejemplo, '
              '${nombreCategoria(categoriasBasePara(actividad).first)}).';
    }
    final cual = nombreCategoria(c.categoria!);
    if (!c.hayCantidad) return '$cual: poné cuántos hay.';
    final cantidad = leerEnteroCampo(c.cantidad.text);
    if (cantidad == null || cantidad <= 0) {
      return '$cual: la cantidad tiene que ser un número entero, '
          'por ejemplo 60.';
    }
    if (c.origen == null) {
      return '$cual: elegí de dónde vienen. Si no sabés, tocá "No sé".';
    }
    return null;
  }

  /// "+ Agregar otros animales": primero se completa lo que ya está.
  void _agregarClase() {
    for (final c in _clases) {
      final falta = _faltaEn(c);
      if (falta != null) {
        _avisar(falta);
        return;
      }
    }
    setState(() => _clases.add(_Clase(_servicio.nuevoIdEvento())));
  }

  void _sacarClase(_Clase c) => setState(() {
        _clases.remove(c);
        _sacadas.add(c);
        _tenenciaSegunOrigen();
      });

  static TenenciaAnimales? _tenenciaDe(OrigenAlta? o) => switch (o) {
        OrigenAlta.capitalizacion => TenenciaAnimales.capitalizacion,
        OrigenAlta.hoteleria => TenenciaAnimales.hoteleria,
        OrigenAlta.compra ||
        OrigenAlta.nacimiento =>
          TenenciaAnimales.propios,
        OrigenAlta.otro || OrigenAlta.desconocido || null => null,
      };

  Set<TenenciaAnimales> get _tenenciasDeOrigen =>
      _clases.map((c) => _tenenciaDe(c.origen)).nonNulls.toSet();

  /// 16/12/2026: "de dónde vienen" ya dice de quién son, así no hay que
  /// elegirlo dos veces (se puede cambiar en Más datos). 23/12/2026: si se
  /// mezclan animales propios y de otro, no se adivina.
  void _tenenciaSegunOrigen() {
    final t = _tenenciasDeOrigen;
    if (t.length == 1) tenencia = t.first;
    if (t.length > 1) tenencia = TenenciaAnimales.desconocida;
  }

  int get _total => _clases.fold(
      0, (s, c) => s + (leerEnteroCampo(c.cantidad.text) ?? 0));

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
    for (final c in [..._clases, ..._sacadas]) {
      c.cantidad.dispose();
    }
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
    // 16/12/2026: la cantidad y el lugar son obligatorios (sin lugar solo
    // si el campo todavía no tiene ninguno).
    for (final c in _clases) {
      final falta = _faltaEn(c);
      if (falta != null) {
        _avisar(falta);
        return;
      }
    }
    if (_lugaresDelAnimal.isNotEmpty && unidadInicialId == null) {
      _avisar(_esGanaderia
          ? 'Elegí en qué potrero están.'
          : 'Elegí en qué lugar están.');
      return;
    }
    // Una Entrada por clase, todas con la misma fecha.
    final ahora = DateTime.now();
    final entradas = <_Clase, EventoProductivo>{
      for (final c in _clases)
        if (!c.guardada)
          c: EventoProductivo(
            eventoId: c.eventoId,
            activoAgroId: widget.activoAgroId,
            grupoId: grupoId,
            tipo: TipoEventoProductivo.alta,
            fechaHecho: ahora,
            fechaCarga: ahora,
            cargadoPor: uid,
            unidadId: unidadInicialId,
            cantidad: leerEnteroCampo(c.cantidad.text),
            categoria: c.categoria,
            origen: c.origen,
          ),
    };
    for (final e in entradas.values) {
      final errores = e.validar();
      if (errores.isNotEmpty) {
        _avisar(errores.join(' '));
        return;
      }
    }

    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);

    try {
      var resultado = ResultadoGuardado.enviado;
      // Si se cortó a mitad de camino y se toca Guardar otra vez, lo que
      // ya se guardó no se manda de nuevo.
      if (!_grupoGuardado) {
        resultado = await _servicio.crearGrupo(GrupoProductivo(
          grupoId: grupoId,
          activoAgroId: widget.activoAgroId,
          actividad: actividad,
          nombre: nombre,
          etapa: _esGanaderia ? etapa : null,
          tenencia: _esGanaderia ? tenencia : TenenciaAnimales.desconocida,
          unidadInicialId: unidadInicialId,
          creadoPor: uid,
          fechaCreacion: ahora,
        ));
        _grupoGuardado = true;
      }

      // Primero el rodeo y después las Entradas: la regla de Firestore mira
      // que el rodeo exista. Sin señal, todo queda en el teléfono y se
      // manda en el mismo orden.
      final resultados =
          await Future.wait(entradas.entries.map((par) async {
        final r = await _servicio.registrarEvento(par.value);
        par.key.guardada = true;
        return r;
      }));
      if (resultados.contains(ResultadoGuardado.enTelefono)) {
        resultado = ResultadoGuardado.enTelefono;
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
                // Otra especie: se empieza de nuevo con una sola clase.
                _sacadas.addAll(_clases.skip(1));
                _clases.removeRange(1, _clases.length);
                _clases.first.categoria = null;
                _clases.first.origen = null;
                _elegirPrimerLugar();
              }),
            ),
          ],
          for (var i = 0; i < _clases.length; i++) _camposClase(i),
          // 23/12/2026: lo pidió un tester. Vacas, terneros y novillos
          // juntos en un mismo potrero, en una sola carga.
          const SizedBox(height: 18),
          BotonGrande(
            texto: _esApicultura
                ? '+ Agregar más (colmenas o núcleos)'
                : '+ Agregar otros animales',
            contorno: true,
            onPressed: guardando ? null : _agregarClase,
          ),
          if (_clases.length > 1 && _total > 0) ...[
            const SizedBox(height: 12),
            Text(
              'En total: $_total ${palabraCantidad(actividad, _total)}.',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
          if (_esGanaderia && _tenenciasDeOrigen.length > 1) ...[
            const SizedBox(height: 8),
            const Text(
              'Hay animales tuyos y de otra persona. Conviene cargarlos por '
              'separado, para no mezclar las cuentas.',
              style: TextStyle(
                  fontSize: 16, height: 1.4, color: EstiloProduccion.rojo),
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
                      'nombre, tocá "Agregar más datos".'
                  : 'Se va a llamar "${_nombre.text.trim()}".',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
          const SizedBox(height: 8),
          MasDatos(
            ayuda: _esGanaderia
                ? 'Nombre, etapa y de quién son.'
                : 'Por ejemplo, un nombre.',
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
          const SizedBox(height: 8),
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

  /// Qué son, cuántos hay y de dónde vienen: se repite por cada clase.
  Widget _camposClase(int i) {
    final c = _clases[i];
    final campos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo(_esGanaderia
            ? '¿Cuáles?'
            : _esApicultura
                ? '¿Colmenas o núcleos?'
                : '¿Qué son?'),
        OpcionesTocar<String>(
          opciones: categoriasBasePara(actividad),
          elegida: c.categoria,
          etiqueta: nombreCategoria,
          alElegir: (k) => setState(() => c.categoria = k),
        ),
        // 18/12/2026: se cuentan cajones, no abejas; se dice claro.
        EtiquetaCampo(!_esApicultura
            ? '¿Cuántos hay hoy?'
            : c.categoria == 'núcleos'
                ? '¿Cuántos núcleos tenés hoy? (cajones)'
                : '¿Cuántas colmenas tenés hoy? (cajones)'),
        Row(
          children: [
            _botonCantidad(Icons.remove, 'Uno menos', () => _sumar(c, -1)),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              child: TextField(
                controller: c.cantidad,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w700),
                decoration: decoracionCampo(ayuda: '0'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            _botonCantidad(Icons.add, 'Uno más', () => _sumar(c, 1)),
          ],
        ),
        if (c.hayCantidad) ...[
          const EtiquetaCampo('¿De dónde vienen?'),
          OpcionesTocar<OrigenAlta>(
            opciones: _origenes,
            elegida: c.origen,
            etiqueta: _nombreOrigen,
            alElegir: (o) => setState(() {
              final antes = _tenenciaDe(c.origen);
              c.origen = o;
              _tenenciaSegunOrigen();
              // Si pasa de "Compra" a "No sé", tampoco se sabe de quién son.
              if (_tenenciasDeOrigen.isEmpty &&
                  antes != null &&
                  tenencia == antes) {
                tenencia = TenenciaAnimales.desconocida;
              }
            }),
          ),
        ],
      ],
    );
    // Con una sola clase la pantalla queda como siempre.
    if (_clases.length == 1) {
      return KeyedSubtree(key: ValueKey(c.eventoId), child: campos);
    }
    return Container(
      key: ValueKey(c.eventoId),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      decoration: BoxDecoration(
        border: Border.all(color: EstiloProduccion.borde),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  c.categoria == null
                      ? 'Grupo ${i + 1}'
                      : nombreCategoria(c.categoria!),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              // Lo que ya se guardó no se puede sacar desde acá.
              if (!c.guardada)
                TextButton.icon(
                  onPressed: guardando ? null : () => _sacarClase(c),
                  icon: const Icon(Icons.close),
                  label:
                      const Text('Sacar', style: TextStyle(fontSize: 16)),
                ),
            ],
          ),
          campos,
        ],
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
