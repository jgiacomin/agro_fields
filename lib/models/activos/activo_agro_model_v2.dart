import 'package:cloud_firestore/cloud_firestore.dart';

import 'tipo_activo.dart';
import 'estado_activo.dart';

import 'ubicacion_activo_model.dart';
import 'modulo_produccion_model.dart';
import 'madurez_activo_model.dart';
import 'suelo_activo_model.dart';

import 'confianza_activo_model.dart';
import 'economia_activo_model.dart';
import 'documentacion_activo_model.dart';
import 'evaluacion_confianza_model.dart';
import 'participante_activo_model.dart';
import 'derecho_activo_model.dart';
import 'relacion_juridica_model.dart';
import 'historial_activo_model.dart';
import 'infraestructura_activo_model.dart';
import 'disponibilidad_recepcion_model.dart';
import 'plan_emergencia_model.dart';



/// Modelo principal del ecosistema Agro Fields.
///
/// Representa un Activo Agro Digital.
/// 
/// Evoluciona desde la primera versión del MVP.
/// No crear nuevos archivos de versión.
/// Las mejoras deben incorporarse aquí.
///
/// Responsabilidades:
/// - identidad del activo
/// - ubicación
/// - producción
/// - economía
/// - documentación
/// - confianza
/// - historial
/// - auditoría
///
/// Historial:
/// 79e7095
/// Creación inicial del repositorio.
/// 
/// Evolución:
/// - incorporación de trazabilidad.
/// - participantes.
/// - evaluación de confianza.
/// - auditoría futura.

class ActivoAgroV2 {

  static const int modeloVersion = 2;


  // Identidad
  final String activoId;

  final String nombre;

  final String descripcion;



  // Clasificación
  final TipoActivo tipoActivo;

  final List<String> categorias;



  // Ubicación
  final UbicacionActivo ubicacion;

  // Suelo
  final SueloActivo suelo;


  // Producción
  final List<ModuloProduccion> producciones;

  // Infraestructura
  final List<InfraestructuraActivo> infraestructura;

  // Economía
  final EconomiaActivo economia;



  // Documentación
  final DocumentacionActivo documentacion;



  // Confianza
  final ConfianzaActivo confianza;



  // Evaluación
  final EvaluacionConfianza evaluacion;



  // Madurez
  final MadurezActivo madurez;



  // Participantes del ecosistema
  final List<ParticipanteActivo> participantes;

  // Derechos jurídicos asociados al Activo Agro
  final List<DerechoActivo> derechos;

// Relaciones jurídicas asociadas a los derechos del Activo Agro
   final List<RelacionJuridica> relacionesJuridicas;

  // Usuarios relacionados

  /// Dueño real del activo
  final String propietarioId;


  /// Usuario que creó el registro
  final String creadorId;


  /// Usuario que publica o administra comercialmente
  final String publicadorId;


  /// propietario, arrendatario, administrador, representante
  /// GAP-BROKER-01: 'cliente_de_broker' = lo cargó un broker para un
  /// cliente y el dueño todavía no tomó posesión (propietarioId vacío).
  final String tipoRelacionPropietario;

  /// GAP-BROKER-01 (26/11/2026): nombre del dueño que anotó el broker.
  /// Dato declarado (no verificado); null si no se anotó.
  final String? duenoDeclarado;

  /// MERC-3A (30/11/2026): el broker que cargó el campo y al que el dueño
  /// después se lo quitó (queda como historial). null si nunca pasó.
  final String? brokerAnterior;

  /// MERC-3A: cuándo el dueño le quitó el campo al broker.
  final DateTime? brokerQuitadoEn;

  /// MERC-3A: hay un broker trabajando el campo para el dueño (lo cargó
  /// otra persona y el dueño todavía no se lo quitó).
  bool get tieneBroker =>
      !sinDueno &&
      publicadorId.trim().isNotEmpty &&
      publicadorId != propietarioId;

  /// GAP-BROKER-01: el campo todavía no tiene dueño confirmado.
  bool get sinDueno => propietarioId.trim().isEmpty;

  /// GAP-BROKER-01: quién atiende las consultas del Mercado: el dueño si
  /// ya lo hay; si no, quien cargó el campo (el broker).
  String get contactoMercadoId => sinDueno ? publicadorId : propietarioId;



  // Estado interno del activo
  final EstadoActivo estado;



  // Estado comercial

  /// borrador, publicado, pausado, cerrado
  final String estadoPublicacion;



  /// Permite separar existencia del activo de su exposición pública
  final bool visible;



  /// Historial de eventos del Activo Agro.
  ///
  /// Representa la evolución del activo:
  /// - creación;
  /// - modificaciones;
  /// - producción;
  /// - economía;
  /// - documentación;
  /// - validaciones.
  ///
  /// No reemplaza la auditoría.
  /// Complementa la trazabilidad del negocio.
  final List<HistorialActivo> historial;



  // Auditoría

  final String hashActivo;


  final int versionDatos;

  /// Datos adicionales de contexto del evento.
  /// Permite extender trazabilidad sin modificar estructura base.
   final Map<String,dynamic>? datos;

  /// AF-092: marca voluntaria "puede recibir en una emergencia".
  /// null = el dueño no la marcó nunca.
  final DisponibilidadRecepcion? disponibleParaRecibir;

  /// AF-139: plan de emergencia armado antes (privado; nunca va al
  /// Mercado). null = todavía no se armó.
  final PlanEmergencia? planEmergencia;


  final DateTime fechaCreacion;


  final DateTime ultimaActualizacion;





  ActivoAgroV2({

    required this.activoId,

    required this.nombre,

    required this.descripcion,

    required this.tipoActivo,

    required this.categorias,

    required this.ubicacion,

    required this.producciones,

   this.infraestructura = const [],
    required this.economia,

    required this.documentacion,

    required this.confianza,

    required this.evaluacion,

    required this.madurez,

    required this.suelo,

    required this.participantes,

    this.derechos = const [],

    this.relacionesJuridicas = const [],

    required this.propietarioId,

    required this.creadorId,

    required this.publicadorId,

    required this.tipoRelacionPropietario,

    this.duenoDeclarado,

    this.brokerAnterior,

    this.brokerQuitadoEn,

    required this.estado,

    required this.estadoPublicacion,

    required this.visible,

    required this.historial,

    required this.hashActivo,

    required this.versionDatos,
    
    this.datos,

    this.disponibleParaRecibir,

    this.planEmergencia,

    required this.fechaCreacion,

    required this.ultimaActualizacion,

  });





  ModuloProduccion? get produccionPrincipal {

    if(producciones.isEmpty){

      return null;

    }

    return producciones.first;

  }






  factory ActivoAgroV2.fromMap(
      Map<String,dynamic> map,
      String id,
      ){

    return ActivoAgroV2(

      activoId: id,


      nombre: map['nombre'] ?? '',


      descripcion: map['descripcion'] ?? '',



      tipoActivo:

      TipoActivo.values.firstWhere(

            (e)=>e.name == map['tipoActivo'],

        orElse: ()=>TipoActivo.otro,

      ),



      categorias:

      List<String>.from(

        map['categorias'] ?? [],

      ),



      ubicacion:

      UbicacionActivo.fromMap(

        Map<String,dynamic>.from(

          map['ubicacion'] ?? {},

        ),

      ),



      producciones:

      (map['producciones'] ?? [])

          .map<ModuloProduccion>(

            (e)=>

            ModuloProduccion.fromMap(

              Map<String,dynamic>.from(e),

            ),

      )

          .toList(),

      infraestructura: (map['infraestructura'] ?? [])
          .map<InfraestructuraActivo>(
           (e) => InfraestructuraActivo.fromMap(
             Map<String, dynamic>.from(e),
           ),
      )
         .toList(),

      economia:

      EconomiaActivo.fromMap(

        Map<String,dynamic>.from(

          map['economia'] ?? {},

        ),

      ),



      documentacion:

      DocumentacionActivo.fromMap(

        Map<String,dynamic>.from(

          map['documentacion'] ?? {},

        ),

      ),



      confianza:

      ConfianzaActivo.fromMap(

        Map<String,dynamic>.from(

          map['confianza'] ?? {},

        ),

      ),



      evaluacion:

      EvaluacionConfianza.fromMap(

        Map<String,dynamic>.from(

          map['evaluacion'] ?? {},

        ),

      ),



      madurez:

      MadurezActivo.fromMap(

        Map<String,dynamic>.from(

          map['madurez'] ?? {},

        ),

      ),

      suelo: SueloActivo.fromMap(
       Map<String,dynamic>.from(
        map['suelo'] ?? {},
         ),
      ),


      participantes:

      (map['participantes'] ?? [])

          .map<ParticipanteActivo>(

            (e)=>

            ParticipanteActivo.fromMap(

              Map<String,dynamic>.from(e),

            ),

      )

          .toList(),



      derechos:

      (map['derechos'] ?? [])

          .map<DerechoActivo>(

            (e) =>

            DerechoActivo.fromMap(

              Map<String, dynamic>.from(e),

            ),

          )

              .toList(),

              relacionesJuridicas:

       (map['relacionesJuridicas'] ?? [])

       .map<RelacionJuridica>(

      (e) =>

      RelacionJuridica.fromMap(

        Map<String, dynamic>.from(e),

      ),

    )

        .toList(),

      propietarioId:

      map['propietarioId'] ?? '',



      creadorId:

      map['creadorId'] ?? '',



      publicadorId:

      map['publicadorId'] ?? map['creadorId'] ?? '',



      tipoRelacionPropietario:

      map['tipoRelacionPropietario'] ?? 'propietario',

      duenoDeclarado: map['duenoDeclarado'] as String?,

      brokerAnterior: map['brokerAnterior'] as String?,

      brokerQuitadoEn: map['brokerQuitadoEn'] == null
          ? null
          : _leerFecha(map['brokerQuitadoEn']),



      estado:

      EstadoActivo.values.firstWhere(

            (e)=>e.name == map['estado'],

        orElse: ()=>EstadoActivo.borrador,

      ),



      estadoPublicacion:

      map['estadoPublicacion'] ?? 'borrador',



      visible:

      map['visible'] ?? false,



      historial:

      (map['historial'] ?? [])

          .map<HistorialActivo>(

            (e)=>

            HistorialActivo.fromMap(

              Map<String,dynamic>.from(e),

              e['eventoId'] ?? '',

            ),

      )

          .toList(),



      hashActivo:

      map['hashActivo'] ?? '',



      versionDatos:

      map['versionDatos'] ?? 1,


      datos:

     map['datos'] != null
    ? Map<String,dynamic>.from(map['datos'])
    : null,

      disponibleParaRecibir:
          map['disponibleParaRecibir'] is Map
              ? DisponibilidadRecepcion.fromMap(
                  Map<String, dynamic>.from(map['disponibleParaRecibir']),
                )
              : null,

      planEmergencia:
          map['planEmergencia'] is Map
              ? PlanEmergencia.fromMap(
                  Map<String, dynamic>.from(map['planEmergencia']),
                )
              : null,



      fechaCreacion:

      _leerFecha(map['fechaCreacion']),



      ultimaActualizacion:

      _leerFecha(map['ultimaActualizacion']),


    );

  }





  static DateTime _leerFecha(dynamic valor){

  if(valor is Timestamp){

    return valor.toDate();

  }


  if(valor is DateTime){

    return valor;

  }


  if(valor is String){

    return DateTime.tryParse(valor)
        ?? DateTime.now();

  }


  return DateTime.now();

}




  Map<String,dynamic> toMap(){

    return {


      'modeloVersion':
      modeloVersion,


      'nombre':
      nombre,


      'descripcion':
      descripcion,


      'tipoActivo':
      tipoActivo.name,


      'categorias':
      categorias,


      'ubicacion':
      ubicacion.toMap(),


      'producciones':
      producciones.map((e)=>e.toMap()).toList(),

      'infraestructura': infraestructura.map((e) => e.toMap()).toList(),

      'economia':
      economia.toMap(),


      'documentacion':
      documentacion.toMap(),


      'confianza':
      confianza.toMap(),


      'evaluacion':
      evaluacion.toMap(),


      'madurez':
      madurez.toMap(),

      'suelo':
      suelo.toMap(),


      'participantes':
      participantes.map((e)=>e.toMap()).toList(),


      'derechos':
      derechos.map((e)=>e.toMap()).toList(),

      'relacionesJuridicas':
       relacionesJuridicas.map((e)=>e.toMap()).toList(),

      'propietarioId':
      propietarioId,


      'creadorId':
      creadorId,


      'publicadorId':
      publicadorId,


      'tipoRelacionPropietario':
      tipoRelacionPropietario,

      if (duenoDeclarado != null) 'duenoDeclarado': duenoDeclarado,

      // MERC-3A: brokerAnterior y brokerQuitadoEn NO van acá a propósito.
      // Solo los escribe PosesionService.quitarBroker; así ningún guardado
      // común los pisa (las reglas no dejan cambiarlos por otro camino).


      'estado':
      estado.name,


      'estadoPublicacion':
      estadoPublicacion,


      'visible':
      visible,


      'historial':
      historial.map((e)=>e.toMap()).toList(),


      'hashActivo':
      hashActivo,


      'versionDatos':
      versionDatos,


      'datos':
       datos,

      if (disponibleParaRecibir != null)
        'disponibleParaRecibir': disponibleParaRecibir!.toMap(),

      if (planEmergencia != null)
        'planEmergencia': planEmergencia!.toMap(),

      'fechaCreacion':
      Timestamp.fromDate(fechaCreacion),


      'ultimaActualizacion':
      Timestamp.fromDate(ultimaActualizacion),


    };

  }






  ActivoAgroV2 copyWith({

    String? nombre,

    String? descripcion,

    TipoActivo? tipoActivo,

    List<String>? categorias,

    UbicacionActivo? ubicacion,

    List<ModuloProduccion>? producciones,

    List<InfraestructuraActivo>? infraestructura,

    EconomiaActivo? economia,

    DocumentacionActivo? documentacion,

    ConfianzaActivo? confianza,

    EvaluacionConfianza? evaluacion,

    MadurezActivo? madurez,

    SueloActivo? suelo,

    List<ParticipanteActivo>? participantes,
    List<DerechoActivo>? derechos,

    List<RelacionJuridica>? relacionesJuridicas,

    EstadoActivo? estado,

    String? estadoPublicacion,

    bool? visible,

    List<HistorialActivo>? historial,

    Map<String,dynamic>? datos,

    DisponibilidadRecepcion? disponibleParaRecibir,

    PlanEmergencia? planEmergencia,

  }){


    return ActivoAgroV2(

      activoId: activoId,

      nombre: nombre ?? this.nombre,

      descripcion: descripcion ?? this.descripcion,

      tipoActivo: tipoActivo ?? this.tipoActivo,

      categorias: categorias ?? this.categorias,

      ubicacion: ubicacion ?? this.ubicacion,

      producciones: producciones ?? this.producciones,

      infraestructura: infraestructura ?? this.infraestructura,

      economia: economia ?? this.economia,

      documentacion: documentacion ?? this.documentacion,

      confianza: confianza ?? this.confianza,

      evaluacion: evaluacion ?? this.evaluacion,

      madurez: madurez ?? this.madurez,

      suelo: suelo ?? this.suelo,

      participantes: participantes ?? this.participantes,
      derechos: derechos ?? this.derechos,

      relacionesJuridicas:
    relacionesJuridicas ?? this.relacionesJuridicas,

      propietarioId: propietarioId,

      creadorId: creadorId,

      publicadorId: publicadorId,

      tipoRelacionPropietario: tipoRelacionPropietario,

      duenoDeclarado: duenoDeclarado,

      estado: estado ?? this.estado,

      estadoPublicacion:
      estadoPublicacion ?? this.estadoPublicacion,

      visible:
      visible ?? this.visible,

     historial: historial ?? this.historial,

      hashActivo: hashActivo,

      versionDatos: versionDatos,

      datos: datos ?? this.datos,

      disponibleParaRecibir:
          disponibleParaRecibir ?? this.disponibleParaRecibir,

      planEmergencia: planEmergencia ?? this.planEmergencia,

      fechaCreacion: fechaCreacion,

      ultimaActualizacion: DateTime.now(),

    );

  }

}
