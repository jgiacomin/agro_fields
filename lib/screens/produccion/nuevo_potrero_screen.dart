import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/produccion_service.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';
import '../../core/utils/mensaje_error.dart';
import '../../core/utils/leer_numero.dart';

/// Formulario corto para cargar un potrero, corral u otra unidad
/// (paso 6a, GAP-PROD-01). Si no se saben las hectareas, quedan vacias.
class NuevoPotreroScreen extends StatefulWidget {
  final String activoAgroId;

  /// Concepto 25.64 (18/12/2026): tipo ya elegido al abrir (por ejemplo,
  /// "Apiario" desde Apicultura). null = Potrero, como antes.
  final TipoUnidadProductiva? tipoInicial;

  /// 18/12/2026: los tipos que se ofrecen (solo los de la actividad desde
  /// la que se entró). Con uno solo, no se pregunta. null = todos.
  final List<TipoUnidadProductiva>? tiposOfrecidos;

  const NuevoPotreroScreen({
    super.key,
    required this.activoAgroId,
    this.tipoInicial,
    this.tiposOfrecidos,
  });

  @override
  State<NuevoPotreroScreen> createState() => _NuevoPotreroScreenState();
}

class _NuevoPotreroScreenState extends State<NuevoPotreroScreen> {
  final ProduccionService _servicio = ProduccionService();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _hectareas = TextEditingController();
  final TextEditingController _capacidad = TextEditingController();
  final TextEditingController _vacasPorHa = TextEditingController();

  /// 21/12/2026: en vez de "(opcional)", un botón "No sé".
  bool _noSeHa = false;
  bool _noSeVacas = false;

  static const tipos = [
    TipoUnidadProductiva.potrero,
    TipoUnidadProductiva.corral,
    TipoUnidadProductiva.lote,
    TipoUnidadProductiva.galpon,
    TipoUnidadProductiva.tambo,
    // GAP-PROD-02 (18/11/2026): para peces.
    TipoUnidadProductiva.estanque,
    // Concepto 25.64 (18/12/2026): para abejas.
    TipoUnidadProductiva.apiario,
    TipoUnidadProductiva.otro,
  ];

  late TipoUnidadProductiva tipo =
      widget.tipoInicial ??
      widget.tiposOfrecidos?.firstOrNull ??
      TipoUnidadProductiva.potrero;

  List<TipoUnidadProductiva> get _tipos => widget.tiposOfrecidos ?? tipos;

  /// 18/12/2026: desde una actividad con un solo tipo de lugar (Apicultura,
  /// Agricultura...) no se pregunta el tipo.
  bool get _tipoFijo => _tipos.length == 1;

  String get _ejemploNombre => switch (tipo) {
        TipoUnidadProductiva.apiario => 'Ej.: Apiario del monte',
        TipoUnidadProductiva.lote => 'Ej.: Lote 1',
        TipoUnidadProductiva.galpon => 'Ej.: Galpón 1',
        TipoUnidadProductiva.estanque => 'Ej.: Estanque 1',
        _ => 'Ej.: Potrero 1',
      };

  bool get _esApiario => tipo == TipoUnidadProductiva.apiario;
  bool get _esPotrero => tipo == TipoUnidadProductiva.potrero;

  /// Potreros y lotes: las hectáreas importan (se ponen o se toca "No sé").
  /// En los demás lugares se pueden dejar vacías.
  bool get _pideHa => _esPotrero || tipo == TipoUnidadProductiva.lote;
  // GAP-OFF-02: un solo ID por pantalla, así reintentar no duplica.
  late final String unidadId = _servicio.nuevoIdUnidad();
  bool guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _hectareas.dispose();
    _capacidad.dispose();
    _vacasPorHa.dispose();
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
      _avisar('Poné un nombre, por ejemplo "Potrero 1" o "Galpón 2".');
      return;
    }

    // Lo desconocido no es cero: vacio = no se sabe.
    double? hectareas;
    final textoHa = _hectareas.text.trim();
    // 18/12/2026: en un apiario no se preguntan las hectáreas.
    if (_pideHa && textoHa.isEmpty && !_noSeHa) {
      _avisar('Poné las hectáreas o tocá "No sé".');
      return;
    }
    if (!_esApiario && textoHa.isNotEmpty) {
      hectareas = leerNumeroCampo(textoHa);
      if (hectareas == null || hectareas <= 0) {
        _avisar('Las hectáreas tienen que ser un número mayor a cero.');
        return;
      }
    }

    // 21/12/2026: en un potrero, cuántas vacas por hectárea da (es la
    // receptividad de la carga animal, en EV/ha). Vacío = no se sabe.
    double? vacasPorHa;
    final textoVacas = _vacasPorHa.text.trim();
    if (_esPotrero) {
      if (textoVacas.isEmpty && !_noSeVacas) {
        _avisar('Poné cuántas vacas por hectárea da o tocá "No sé".');
        return;
      }
      if (textoVacas.isNotEmpty) {
        vacasPorHa = leerNumeroCampo(textoVacas);
        if (vacasPorHa == null || vacasPorHa <= 0 || vacasPorHa > 10) {
          _avisar('Las vacas por hectárea tienen que ser un número entre '
              '0 y 10. Por ejemplo: 0,8.');
          return;
        }
      }
    }

    // QA T1-07 (18/11/2026): capacidad (cabezas, aves, colmenas...).
    // Vacío = no se sabe (nunca 0).
    int? capacidad;
    final textoCap = _capacidad.text.trim();
    // En potreros y lotes no se pregunta la capacidad.
    if (!_pideHa && textoCap.isNotEmpty) {
      capacidad = leerEnteroCampo(textoCap);
      if (capacidad == null || capacidad <= 0) {
        _avisar('La capacidad tiene que ser un número entero mayor a cero, '
            'o dejala vacía si no la sabés.');
        return;
      }
    }

    setState(() => guardando = true);
    final mensajero = ScaffoldMessenger.of(context);

    try {
      final resultado = await _servicio.crearUnidad(UnidadProductiva(
        unidadId: unidadId,
        activoAgroId: widget.activoAgroId,
        tipo: tipo,
        nombre: nombre,
        superficieHa: hectareas,
        capacidad: capacidad,
        receptividadEvHa: vacasPorHa,
        creadoPor: uid,
        fechaCreacion: DateTime.now(),
      ));

      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar(mensajeDeError('No se pudo guardar', e));
    }
  }

  /// Botón "No sé": borra lo escrito y deja guardar sin ese dato.
  Widget _botonNoSe({
    required bool elegido,
    required TextEditingController campo,
    required ValueChanged<bool> alCambiar,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: FilterChip(
          label: const Text('No sé'),
          selected: elegido,
          selectedColor: EstiloProduccion.verdeClaro,
          backgroundColor: Colors.white,
          labelStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: EstiloProduccion.texto),
          side: const BorderSide(color: EstiloProduccion.borde),
          onSelected: (si) => setState(() {
            if (si) campo.clear();
            alCambiar(si);
          }),
        ),
      ),
    );
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        title: Text(_tipoFijo || _esApiario
            ? 'Nuevo ${nombreTipoUnidad(tipo).toLowerCase()}'
            : 'Nuevo lugar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          const EtiquetaCampo('Nombre'),
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(ayuda: _ejemploNombre),
          ),
          if (!_tipoFijo) ...[
            const EtiquetaCampo('Tipo'),
            OpcionesTocar<TipoUnidadProductiva>(
              opciones: _tipos,
              elegida: tipo,
              etiqueta: nombreTipoUnidad,
              alElegir: (t) => setState(() => tipo = t),
            ),
          ],
          if (!_esApiario) ...[
            EtiquetaCampo(_pideHa
                ? '¿Cuántas hectáreas tiene?'
                : '¿Cuántas hectáreas tiene? (si lo sabés)'),
            TextField(
              controller: _hectareas,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: decoracionCampo(ayuda: 'Ej.: 50'),
              onChanged: (_) {
                if (_noSeHa) setState(() => _noSeHa = false);
              },
            ),
            if (_pideHa)
              _botonNoSe(
                elegido: _noSeHa,
                campo: _hectareas,
                alCambiar: (si) => _noSeHa = si,
              ),
          ],
          if (_esPotrero) ...[
            const EtiquetaCampo('¿Cuántas vacas por hectárea da?'),
            TextField(
              controller: _vacasPorHa,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: decoracionCampo(ayuda: 'Ej.: 0,8'),
              onChanged: (_) {
                if (_noSeVacas) setState(() => _noSeVacas = false);
              },
            ),
            _botonNoSe(
              elegido: _noSeVacas,
              campo: _vacasPorHa,
              alCambiar: (si) => _noSeVacas = si,
            ),
            const SizedBox(height: 6),
            const Text(
              'Con eso la app te dice si entran más vacas o si hay de más. '
              'Lo podés poner después.',
              style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: EstiloProduccion.textoSuave),
            ),
          ],
          if (!_pideHa) ...[
            EtiquetaCampo(_esApiario
                ? '¿Cuántas colmenas entran? (si lo sabés)'
                : '¿Cuántos animales entran? (si lo sabés)'),
            TextField(
              controller: _capacidad,
              keyboardType: TextInputType.number,
              decoration: decoracionCampo(
                  ayuda: _esApiario
                      ? 'Ej.: 40 colmenas'
                      : 'Ej.: 500 cabezas, 3000 aves'),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: _tipoFijo
                ? 'Guardar ${nombreTipoUnidad(tipo).toLowerCase()}'
                : 'Guardar lugar',
            ocupado: guardando,
            onPressed: guardar,
          ),
        ),
      ),
    );
  }
}
