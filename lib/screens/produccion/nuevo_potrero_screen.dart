import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/utils/guardado_offline.dart';
import '../../models/activos/unidad_productiva_model.dart';
import '../../services/produccion_service.dart';
import 'produccion_estilo.dart';
import '../../widgets/barra_campo.dart';

/// Formulario corto para cargar un potrero, corral u otra unidad
/// (paso 6a, GAP-PROD-01). Si no se saben las hectareas, quedan vacias.
class NuevoPotreroScreen extends StatefulWidget {
  final String activoAgroId;

  /// Concepto 25.64 (18/12/2026): tipo ya elegido al abrir (por ejemplo,
  /// "Apiario" desde Apicultura). null = Potrero, como antes.
  final TipoUnidadProductiva? tipoInicial;

  const NuevoPotreroScreen({
    super.key,
    required this.activoAgroId,
    this.tipoInicial,
  });

  @override
  State<NuevoPotreroScreen> createState() => _NuevoPotreroScreenState();
}

class _NuevoPotreroScreenState extends State<NuevoPotreroScreen> {
  final ProduccionService _servicio = ProduccionService();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _hectareas = TextEditingController();
  final TextEditingController _capacidad = TextEditingController();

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
      widget.tipoInicial ?? TipoUnidadProductiva.potrero;

  bool get _esApiario => tipo == TipoUnidadProductiva.apiario;
  // GAP-OFF-02: un solo ID por pantalla, así reintentar no duplica.
  late final String unidadId = _servicio.nuevoIdUnidad();
  bool guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _hectareas.dispose();
    _capacidad.dispose();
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
    final textoHa = _hectareas.text.trim().replaceAll(',', '.');
    if (textoHa.isNotEmpty) {
      hectareas = double.tryParse(textoHa);
      if (hectareas == null || hectareas <= 0) {
        _avisar('Las hectáreas tienen que ser un número mayor a cero, '
            'o dejalas vacías si no las sabés.');
        return;
      }
    }

    // QA T1-07 (18/11/2026): capacidad (cabezas, aves, colmenas...).
    // Vacío = no se sabe (nunca 0).
    int? capacidad;
    final textoCap = _capacidad.text.trim().replaceAll('.', '');
    if (textoCap.isNotEmpty) {
      capacidad = int.tryParse(textoCap);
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
        creadoPor: uid,
        fechaCreacion: DateTime.now(),
      ));

      if (!mounted) return;
      avisarGuardado(mensajero, resultado);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      _avisar('No se pudo guardar: $e');
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraCampo(confirmarAlSalir: true, 
        title: Text(_esApiario ? 'Nuevo apiario' : 'Nuevo lugar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          const EtiquetaCampo('Nombre'),
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
                ayuda: _esApiario ? 'Ej.: Apiario del monte' : 'Ej.: Potrero 1'),
          ),
          const EtiquetaCampo('Tipo'),
          OpcionesTocar<TipoUnidadProductiva>(
            opciones: tipos,
            elegida: tipo,
            etiqueta: nombreTipoUnidad,
            alElegir: (t) => setState(() => tipo = t),
          ),
          const EtiquetaCampo('Hectáreas (opcional)'),
          TextField(
            controller: _hectareas,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: decoracionCampo(ayuda: 'Si no las sabés, dejalo vacío'),
          ),
          EtiquetaCampo(_esApiario
              ? 'Cuántas colmenas entran (opcional)'
              : 'Capacidad (opcional)'),
          TextField(
            controller: _capacidad,
            keyboardType: TextInputType.number,
            decoration: decoracionCampo(
                ayuda: _esApiario
                    ? 'Ej.: 40 colmenas'
                    : 'Cuántos animales entran. Ej.: 500 cabezas, 3000 aves'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BotonGrande(
            texto: 'Guardar lugar',
            ocupado: guardando,
            onPressed: guardar,
          ),
        ),
      ),
    );
  }
}
