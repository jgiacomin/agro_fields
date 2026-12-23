# AGRO FIELDS V8
## Concepto General Integral del Sistema

**Documento de referencia conceptual y funcional**

**Estado:** Visión integral consolidada, con capacidades pendientes de diseño arquitectónico.

Actualización: 12/11/2026. Se suman las capacidades acordadas el 08, 10 y 11/11/2026.

Marcas de etapa: 🔴 entra en el lanzamiento de enero 2027 · 🟡 queda preparado (lugar en los datos, sin función completa) · 🟢 después del lanzamiento.

---

## 1. Identidad y propósito

Agro Fields V8 es un ecosistema tecnológico agropecuario, modular, interoperable y escalable, concebido para conectar productores, establecimientos, profesionales, empresas, cooperativas, instituciones, transportistas, compradores, inversores y organismos públicos y privados.

Su finalidad es facilitar la gestión integral de las actividades agropecuarias y agroindustriales, mejorar la disponibilidad y confiabilidad de la información, fortalecer la trazabilidad, simplificar procesos administrativos, mejorar la toma de decisiones y generar oportunidades de desarrollo económico.

No es solamente una aplicación de gestión rural ni un Marketplace. Es una plataforma de servicios y datos que permite que diferentes actores y aplicaciones trabajen conectados, conservando su autonomía y sus permisos.

### Principios fundamentales

- Simplicidad de uso.
- Modularidad funcional.
- Identidad digital permanente.
- Información respaldada y trazable.
- Privacidad y control de los datos.
- Interoperabilidad.
- Funcionamiento offline-first.
- Escalabilidad tecnológica.
- Adaptación a distintas actividades y escalas productivas.
- Cooperación entre actores públicos y privados.
- Innovación al servicio del productor.
- Independencia de plataformas comerciales y de certificación, con capacidad de conectarse a ellas.

### Independencia y conexión

Agro Fields es independiente de plataformas comerciales o de certificación (por ejemplo, las vinculadas al reglamento europeo de deforestación), pero queda preparado para conectarse con ellas. Sirve al productor más allá de cualquier entidad gremial, facilita información a certificadores, exportadores y compradores, y le indica al productor qué documentación necesita.

### Alcance tecnológico

- Aplicaciones Web, Android e iOS.
- Idiomas español, inglés y portugués (decisión del 03/12/2026: primero la página web y la ficha de Google Play; después la app por partes, empezando por el Mercado).
- Arquitectura modular.
- Funcionamiento con conectividad limitada.
- Almacenamiento local y sincronización.
- Integración progresiva con servicios externos.
- Preparación para una futura evolución hacia SQL/PostgreSQL, sin convertirlo en requisito de la base offline actual.

---

## 2. El núcleo del sistema: Activo Agro y Expediente Digital Permanente

Esta es la columna vertebral de Agro Fields V8.

El sistema debe permitir que cada activo agropecuario tenga identidad propia, información organizada y una historia permanente, independientemente de quién lo administre o de los cambios que experimente a lo largo del tiempo.

### Concepto central

**Activo → Identidad → Expediente → Evidencias → Historial → Estado → Valor.**

### 2.1. Activo Agro

Es la entidad central que representa un activo agropecuario o productivo.

Puede comprender:

- Establecimientos rurales.
- Campos y parcelas.
- Rodeos y animales.
- Cultivos y producciones.
- Maquinaria y equipos.
- Instalaciones.
- Recursos productivos.
- Otros activos vinculados con la actividad agropecuaria.

Cada activo tendrá una identidad estable, relaciones, responsables, participantes, información productiva y antecedentes.

### 2.2. Expediente Digital Permanente

Es el repositorio organizado de información del activo.

Puede contener:

- Identificación y antecedentes.
- Ubicación y características territoriales.
- Suelos, agua y condiciones ambientales.
- Producción y evolución.
- Documentación.
- Fotografías y evidencias.
- Intervenciones profesionales.
- Movimientos y operaciones.
- Historial de titulares y participantes.
- Situación administrativa y documental.
- Información económica relacionada.
- Registros de verificación y auditoría.

El expediente debe diferenciar claramente:

1. Información declarada.
2. Documentación aportada.
3. Información obtenida de fuentes externas.
4. Información verificada.
5. Información pendiente de validación.

### 2.3. Privacidad y autorización

El expediente es privado y permanente. No es una ficha pública ni un catálogo comercial.

Los titulares podrán autorizar accesos específicos mediante autorizaciones granulares por:

- Activo.
- Módulo.
- Dato o conjunto de datos.
- Usuario o institución.
- Finalidad.
- Vigencia.

Las autorizaciones deberán poder revocarse y quedar registradas en la trazabilidad correspondiente.

### 2.4. Relación con otras aplicaciones

Un productor podrá utilizar el Expediente Digital aunque gestione su producción con otra aplicación.

El sistema deberá facilitar la incorporación, conservación, consulta y exportación de información, sin obligarlo a contratar todos los módulos de Agro Fields.

---

## 3. Gestión de establecimientos y territorio

Módulo destinado a administrar la dimensión física, geográfica y territorial de la actividad agropecuaria.

Funciones:

- Registro de establecimientos.
- Identificación de campos, parcelas y lotes.
- Georreferenciación.
- Límites y superficies.
- Características del suelo.
- Recursos hídricos.
- Instalaciones y caminos internos.
- Infraestructura.
- Ubicación de activos.
- Relaciones entre establecimientos y unidades productivas.
- Historial territorial.
- Información ambiental y climática.

Debe permitir relacionar el territorio con la producción, la logística, las emergencias y el expediente de cada activo.

---

## 4. Gestión Productiva

Módulo destinado a administrar las diferentes actividades agropecuarias, contemplando sus particularidades.

No debe existir un único modelo productivo rígido. Cada actividad necesita sus propios procesos, registros, indicadores y ciclos.

### 4.1. Agricultura

- Cultivos y variedades.
- Campañas agrícolas.
- Siembra y labores.
- Insumos.
- Aplicaciones.
- Fertilización.
- Seguimiento fenológico.
- Cosecha.
- Rendimientos.
- Calidad.
- Acopio y almacenamiento.
- Trazabilidad de lotes y producción.

### 4.2. Ganadería bovina

- Identificación individual y grupal.
- Rodeos y categorías.
- Nacimientos.
- Recría.
- Engorde.
- Reproducción.
- Sanidad.
- Alimentación.
- Pesajes.
- Movimientos.
- Existencias.
- Mortandad.
- Manejo de establecimientos.
- Trazabilidad de animales.

### 4.3. Tambo y lechería

- Identificación de animales.
- Producción individual y grupal.
- Ordeñe.
- Calidad de leche.
- Sanidad.
- Reproducción.
- Alimentación.
- Control de mastitis.
- Recolección.
- Refrigeración.
- Entregas a industria.
- Liquidaciones y costos.

### 4.4. Feedlot

- Ingreso de animales.
- Identificación y lotes.
- Dietas.
- Consumo.
- Conversión alimenticia.
- Pesajes.
- Sanidad.
- Ocupación de corrales.
- Costos.
- Salida y comercialización.

### 4.5. Vitivinicultura y fruticultura

- Identificación de parcelas.
- Variedades.
- Ciclos productivos.
- Manejo de cultivos.
- Sanidad.
- Riego.
- Cosecha.
- Calidad.
- Trazabilidad.
- Conservación y distribución.

### 4.6. Apicultura

- Identificación de apiarios.
- Colmenas.
- Ubicación.
- Traslados.
- Sanidad.
- Alimentación.
- Producción de miel.
- Extracción.
- Calidad.
- Trazabilidad y comercialización.

### 4.7. Otras actividades

El sistema deberá contemplar la incorporación modular de:

- Horticultura.
- Agricultura protegida.
- Producción porcina.
- Avicultura.
- Equinos.
- Ovinos y caprinos.
- Piscicultura.
- Producción de ranas.
- Forestación.
- Otras actividades agropecuarias y agroindustriales.

La incorporación de cada actividad requiere estudiar primero su funcionamiento real, sus particularidades y sus necesidades específicas.

---

## 5. Gestión de recursos, inventarios y trabajos

Administración de los recursos necesarios para desarrollar la actividad productiva.

### Recursos e inventarios

- Insumos.
- Alimentos.
- Semillas.
- Fertilizantes.
- Productos sanitarios.
- Combustibles.
- Herramientas.
- Maquinaria.
- Repuestos.
- Materiales.
- Existencias y movimientos de stock.

### Trabajos y operaciones

- Planificación de tareas.
- Órdenes de trabajo.
- Responsables.
- Recursos utilizados.
- Tiempo de ejecución.
- Consumos.
- Costos.
- Evidencias.
- Historial de ejecución.

Cada movimiento debe tener identificación, origen, destino, responsable y respaldo trazable según corresponda.

---

## 6. Economía y Gestión Empresarial

Módulo que permite conocer la situación económica de cada actividad, establecimiento y empresa.

Funciones:

- Ingresos y egresos.
- Costos directos e indirectos.
- Costos por actividad.
- Costos por lote.
- Costos por animal o unidad productiva.
- Presupuestos.
- Flujo de fondos.
- Deudas y compromisos.
- Cuentas por cobrar y pagar.
- Resultados económicos.
- Rentabilidad.
- Proyecciones.
- Gestión documental económica.

Debe relacionar la información económica con los registros reales de producción, inventarios, trabajos y comercialización.

### 6.1. Protección Comercial y Confianza

Capacidad destinada a reducir riesgos en las operaciones agropecuarias.

Incluye:

- Identificación y validación de compradores.
- Identificación de representantes y facultades.
- Registro de compromisos comerciales.
- Seguimiento de obligaciones.
- Exposición económica.
- Respaldo patrimonial y financiero verificable.
- Avales bancarios.
- Garantías de SGR.
- Seguros de crédito y caución.
- Documentación de respaldo.
- Seguimiento de entregas y cobros.

### 6.2. Operación Agropecuaria Protegida

Concepto específico para proteger al productor antes de entregar hacienda, granos u otros productos de valor.

El sistema debe permitir relacionar:

- Comprador.
- Productor.
- Operación.
- Importe.
- Forma de pago.
- Cheques y vencimientos.
- Garantías.
- Seguros.
- Avales.
- Entregas.
- Cobros.
- Incumplimientos.

Agro Fields no garantiza el pago ni reemplaza a las entidades financieras o aseguradoras. Proporciona información, organización, controles y conexiones que ayudan a reducir riesgos.

### 6.3. Red de Inteligencia y Verificación de Cheques Agropecuarios

Capacidad complementaria destinada a identificar señales de riesgo relacionadas con cheques recibidos por productores participantes.

Considera:

- Identificación del librador y CUIT.
- Banco emisor.
- Identificador del cheque.
- Importe.
- Fecha de emisión.
- Vencimiento.
- Estado y antecedentes verificables.
- Concentración de cheques.
- Exposición acumulada.
- Compromisos distribuidos entre diferentes productores.
- Señales de alerta temprana.

La información debe tratarse con controles de privacidad, acceso autorizado, validación y protección contra errores o denuncias infundadas.

### 6.4. Mercado de Financiación de Operaciones Agropecuarias

Visión futura para conectar productores, compradores, inversores habilitados, entidades financieras, SGR y aseguradoras.

Agro Fields actuaría como nexo tecnológico e informativo.

La billetera virtual y la eventual tokenización son posibilidades futuras, no prioridades de la etapa actual.

---

## 7. Marketplace Campos y Agroalimentario

Es la ventana comercial del ecosistema.

Permite conectar oferta y demanda sin exponer indiscriminadamente los expedientes privados.

### Marketplace de campos

- Campos en venta.
- Campos en alquiler.
- Oportunidades productivas.
- Información territorial.
- Características y antecedentes autorizados.
- Documentación comercial disponible.
- Contacto entre interesados.

### Marketplace agroalimentario

- Granos.
- Hacienda.
- Leche.
- Carnes.
- Frutas.
- Hortalizas.
- Productos regionales.
- Insumos y servicios.
- Producción agroindustrial.

### Principio fundamental

El Marketplace presenta una oportunidad comercial; el Expediente Digital conserva la identidad y la historia del activo.

La publicación es temporal y configurable. El activo y su expediente permanecen.

---

## 8. Gestión Inteligente de Logística, Transporte y Distribución Agropecuaria

Capacidad transversal destinada a optimizar el traslado y distribución de la producción agropecuaria y agroindustrial.

Funciones:

- Planificación de recorridos.
- Comparación de rutas, distancias y tiempos.
- Cálculo de costos logísticos.
- Consolidación de cargas.
- Identificación de capacidad ociosa.
- Detección de retornos vacíos.
- Transporte de productos refrigerados.
- Cadena de frío.
- Conservación.
- Trazabilidad desde origen hasta destino.
- Comparación de alternativas multimodales.
- Inteligencia de costos por corredor y región.

Debe contemplar circuitos específicos por actividad: lechería, ganadería, agricultura, vitivinicultura, fruticultura, apicultura, feedlot y demás producciones.

Se vincula con cooperativas, transportistas, industrias, productores y comercializadores.

Agro Fields será plataforma de información, coordinación y análisis, no una empresa transportista.

### 8.1. Principio de arquitectura: el transporte es un servicio transversal

El transporte, la logística y la trazabilidad de movimientos no son un módulo de una actividad. Ganadería, agricultura, apicultura, piscicultura y demás actividades comparten un mismo núcleo, cada una con sus propios datos, controles y requisitos. Así se evitan sistemas separados.

- Núcleo común: movimiento, estados, evidencias, incidencias y control de coherencia (declarado / cargado / recibido).
- Ficha por actividad: identificación según el tipo (caravanas, lotes, colmenas, etc.), unidades, condiciones y controles propios.
- Reglas por jurisdicción guardadas aparte (el SNIG de Uruguay es un ejemplo, no un modelo para copiar).
- Una sola colección de movimientos con un campo "actividad".
- Expediente y evidencias de cada movimiento.
- Funcionamiento sin señal (offline-first), resuelto de la forma más eficiente.

Incluye transporte de hacienda y agrícola, inteligencia logística, costos de referencia (sin fijar tarifas), seguimiento, exportación y traslados en emergencias.

### 8.2. Etapas

- 🔴 Traslado simple, construido sobre el núcleo común: origen, destino, cantidad, categoría, transportista, guía y fecha.
- 🟡 Fuente del dato y vínculo con lotes y animales del núcleo productivo.
- 🟢 Seguimiento GPS, costos por corredor, exportación y conexión con organismos (SENASA, Aduana y otros) solo por vías oficiales.

---

## 9. Territorio Inteligente y Red de Información, Alertas y Prevención Territorial

Capacidad transversal destinada a conectar a quienes viven y trabajan en el territorio rural.

Toma como referencia conceptual experiencias colaborativas como Red Rural de Brandsen, sin reproducir necesariamente su implementación.

### Funciones

- Reportes comunitarios.
- Estado de caminos rurales.
- Cortes y anegamientos.
- Pozos y deterioro vial.
- Animales sueltos.
- Incendios.
- Obstáculos.
- Accidentes.
- Situaciones de inseguridad rural.
- Alertas preventivas.
- Información climática.
- Estadísticas territoriales.
- Identificación de zonas problemáticas.
- Coordinación institucional.

### Funcionamiento colaborativo

Productores, vecinos, transportistas y técnicos podrán reportar situaciones mediante mecanismos sencillos.

Los reportes tendrán estados diferenciados:

- Reportado.
- Pendiente de verificación.
- Confirmado.
- Resuelto.
- Descartado.

### Conectividad rural

Debe contemplar:

- Funcionamiento offline.
- Almacenamiento local.
- Sincronización posterior.
- Comunicación alternativa.
- Posible utilización de SMS cuando la infraestructura y los servicios disponibles lo permitan.

### Seguridad y privacidad

La identidad del informante no debe exponerse a quienes reciben una alerta pública.

Deben existir controles administrativos, trazabilidad, permisos y mecanismos para evitar reportes maliciosos.

La plataforma complementa, pero no sustituye, a los servicios oficiales de emergencia y seguridad.

### 9.1. Identificación territorial y recursos

- Identificación territorial: ubicación del campo en el mapa.
- Recursos naturales: agua, suelo, monte, riego o secano.
- Información satelital y climática.
- Infraestructura, accesos y servicios.
- Inteligencia territorial.

Drones, agricultura de precisión y teledetección (también satélites, sensores, estaciones, maquinaria y servicios de terceros) se contemplan como fuentes de datos. Agro Fields no vende drones: registra de dónde viene cada dato.

Mapa mundial de campos: nunca muestra datos privados sin permiso del titular.

### 9.2. Integración de sistemas productivos y complementariedad territorial

Capacidad transversal para combinar sistemas productivos de una zona (por ejemplo, campos con riego y campos de secano, o chacras reconvertidas a pasturas). Caso de referencia: El Monterizo, 25 de Mayo, La Pampa (más de 70 productores). No se refiere al desmonte de monte nativo.

- Los datos del campo (riego/secano, agua, suelo, infraestructura, accesos, potencial forrajero) se guardan en Territorio.
- La integración solo consulta esos datos con permiso, sin duplicarlos.
- Lo que el dueño decide ofrecer se marca de forma voluntaria: superficie disponible, "disponible para producir forraje" o "disponible para recibir hacienda", igual que "disponible para recibir" en emergencias.
- El forraje sembrado o en stock se registra en Gestión Productiva.

Estado: referencia conceptual pendiente de análisis, sin código.

### 9.3. Etapas

- 🔴 Ubicación del campo en el mapa.
- 🟡 Capas de información, alertas por ubicación y campo "fuente del dato" (en Monitoreo y Trabajos).
- 🟢 Imágenes satelitales, índices, sensores, integración territorial completa y conexión con organismos.

---

## 10. Sistema Inteligente de Alertas, Emergencias y Recuperación Agropecuaria

Capacidad transversal destinada a prevenir, detectar, evaluar y gestionar emergencias que afectan a productores, establecimientos, activos y cadenas productivas.

### 10.1. Emergencias climáticas

- Inundaciones.
- Sequías.
- Granizo.
- Heladas.
- Tormentas.
- Vientos severos.
- Incendios.
- Olas de calor.
- Eventos climáticos extremos.

### 10.2. Emergencias sanitarias y productivas

- Enfermedades.
- Plagas.
- Fusariosis.
- Contaminación.
- Deterioro de calidad.
- Problemas sanitarios de animales.
- Otras amenazas productivas.

### 10.3. Ciclo de gestión de emergencias

1. Detección de amenazas.
2. Identificación de establecimientos expuestos.
3. Alertas preventivas.
4. Relevamiento de daños.
5. Evaluación técnica.
6. Coordinación de asistencia.
7. Recuperación productiva.
8. Registro histórico y aprendizaje.

### 10.4. Evaluación de daños

El sistema debe registrar:

- Superficie afectada.
- Cultivo o actividad.
- Estado fenológico.
- Intensidad del daño.
- Evidencias fotográficas.
- Informes profesionales.
- Rendimiento esperado.
- Pérdidas estimadas.
- Intervenciones realizadas.
- Resultados de recuperación.

Debe distinguir entre declaraciones, estimaciones y pericias verificadas.

### 10.5. Escalas de emergencia

- Predial.
- Zonal.
- Regional.

Debe permitir coordinar respuestas sin perder la individualización de cada establecimiento y productor.

### 10.6. Expediente de emergencia y campos disponibles

Principio: "de la alerta a la acción". Cada emergencia queda registrada en el expediente del activo afectado, con su historia.

- Prevención, alertas, diagnóstico, coordinación y recursos.
- Marca voluntaria "disponible para recibir": campos que pueden recibir animales o producción ante una catástrofe (por ejemplo, una inundación).
- Trazabilidad del traslado usando el núcleo común de transporte (sección 8).

### 10.7. Etapas

- 🔴 Registrar la emergencia en el expediente y la marca "disponible para recibir".
- 🟡 Alertas por ubicación.
- 🟢 Coordinación zonal y regional, y conexión con organismos.

Territorio, Emergencias y Transporte comparten los mismos datos, sin duplicarlos.

---

## 11. Articulación Institucional, Ciencia e Innovación Agropecuaria

Capacidad transversal destinada a conectar el conocimiento, la experiencia profesional y las instituciones que intervienen en el desarrollo agropecuario.

Incluye expresamente:

- Ingenieros agrónomos.
- Veterinarios.
- Especialistas forestales.
- Técnicos de campo.
- Asesores independientes.
- Profesionales especializados.
- Productores.
- Cooperativas.
- Asociaciones rurales.
- CREA y otras redes.
- Universidades.
- Centros de investigación.
- INTA y organismos públicos.
- Instituciones privadas.

### Funcionalidades

- Directorio de profesionales e instituciones.
- Perfiles y competencias.
- Especialidades.
- Ubicación y zonas de trabajo.
- Servicios.
- Proyectos colaborativos.
- Intercambio de conocimientos.
- Asistencia técnica.
- Investigación aplicada.
- Innovación.
- Capacitación.
- Validaciones e informes profesionales.

La plataforma debe diferenciar las competencias declaradas de las credenciales verificadas y respetar las atribuciones profesionales de cada especialidad.

Agro Fields facilita, no reemplaza, a profesionales e instituciones. El título profesional se considera "declarado" hasta que se verifique. Caso de origen: comunicado de CREA Paraguay.

### 11.1. Etapas

- 🔴 Invitar al profesional al campo (se apoya en los permisos ya construidos) y registrar sus intervenciones con evidencia.
- 🟢 Directorio y perfiles de profesionales e instituciones.

---

## 12. Control de Coherencia, Identificación y Validación de Movimientos Ganaderos

Capacidad transversal de control de integridad y trazabilidad de los movimientos ganaderos.

Se toma como referencia conceptual el sistema de controles de identificación individual y validación de movimientos implementado en Uruguay.

Debe contemplar:

- Identificación individual.
- Caravanas y dispositivos de identificación.
- Registro de animales previstos para traslado.
- Comparación con animales efectivamente leídos.
- Detección de diferencias.
- Validación de origen y destino.
- Coherencia documental.
- Controles de integridad.
- Reglas jurisdiccionales configurables.
- Plazos y restricciones.
- Registro de excepciones.
- Evidencias de lectura.
- Historial de movimientos.

Debe ser adaptable a las normativas de cada jurisdicción y permitir interoperabilidad con los organismos competentes.

No debe confundirse con una certificación oficial ni reemplazar las facultades de control del Estado.

### 12.1. Caso de referencia: SNIG Uruguay

Vigente desde el 10/11/2026 (fuente oficial: MGAP, hojas informativas H202 y H203). Puntos de referencia: la cantidad declarada en el preembarque debe coincidir con las caravanas leídas; si no coinciden, no se genera la guía (también en guías manuales); las correcciones tienen plazos y límites, y pasados esos límites corresponde una guía nueva; hay plazos para identificar a los animales antes del primer movimiento o cambio de dueño.

Estas reglas son uruguayas: no se copian a Argentina ni a Paraguay. Deben contrastarse con la normativa oficial antes de usarlas.

### 12.2. Cinco funciones

- Control de identidad.
- Control de cantidades: declarados, previstos y leídos.
- Control documental: preembarque, guía y movimiento.
- Motor de reglas por jurisdicción: país, organismo, normativa, vigencia, identificación exigida, plazos, límites, correcciones, excepciones y evidencias.
- Historial de correcciones.

Agro Fields valida y advierte; la autorización oficial es del organismo competente. Se apoya en el núcleo común de transporte (sección 8) y puede alimentarse con lecturas de caravanas importadas de equipos de campo (sección 17.1).

Estado: concepto ampliado. Pendiente: diseño y adaptación a Argentina (SENASA) y Paraguay (SENACSA). Sin número de GAP ni código hasta cotejar con la Matriz.

---

## 13. Certificaciones, Bienestar Animal y Trazabilidad Comercial

Capacidad transversal para toda la producción (no solo feedlot). Agro Fields no certifica: guarda, ordena y avisa sobre las certificaciones del productor.

Casos de referencia: comunicado de Trade Food (sin incluir su oferta comercial) y el feedlot Los Aromos de ACA (Cafferata, Santa Fe), primer feedlot argentino con certificación de bienestar animal Welfair.

- La certificación es un documento con entidad, alcance, vigencia, a qué animales o producción aplica y aviso de vencimiento.
- Los requisitos se configuran por norma; no se fijan los principios de una certificadora como campos del sistema.

### 13.1. Etapas

- 🔴 Nada nuevo: "certificación" como tipo dentro de Documentos del campo, con su alcance.
- 🟡 Vincular el certificado a lotes o animales del núcleo productivo.
- 🟢 Requisitos por norma, registro de auditorías y conexión con certificadoras (Welfair, VISEC y otras).

---

## 14. Inteligencia de Mercados Agropecuarios

Fuente de datos externa (precios de referencia) que se cruza con el inventario, los costos, las ventas y el resultado del productor. Sirve al pequeño productor, a la cooperativa y a la agroindustria.

- El precio de un mercado internacional (por ejemplo, Chicago) no es el precio que recibe el productor: influyen el tipo de cambio, las retenciones, los costos y la comercialización.
- Todo precio de referencia lleva fuente, fecha y vigencia.
- Agro Fields informa y explica; no fija precios, no tasa y no recomienda vender ni comprar (va en los términos de uso).
- Atención a las licencias pagas de cotizaciones en tiempo real.

### 14.1. Etapas

- 🔴 Nada nuevo: Ventas ya guarda el precio obtenido.
- 🟡 Campo "precio de referencia" cargado a mano, con fuente y fecha.
- 🟢 Cotizaciones automáticas, escenarios y relación costo/precio.

Estado: sin módulo, arquitectura ni código aprobados.

---

## 15. Inteligencia Regulatoria y Acceso a Mercados Agropecuarios

Agro Fields no decide por el productor qué mercado o plataforma usar. Conoce e interpreta regulaciones nacionales e internacionales (no solo Europa: también Brasil, Chile, Estados Unidos, China, países árabes y otros), identifica oportunidades y evalúa brechas.

- Semáforo de brechas por requisito: cumple, pendiente o falta evidencia.
- Cada requisito con fuente oficial, fecha y vigencia.
- Conecta actores: exportadores, frigoríficos, certificadoras, organismos, profesionales y compradores.
- Interoperabilidad autorizada con plataformas como VISEC, sin depender de ninguna en exclusiva.
- Aviso de cambios regulatorios.

No es autoridad, certificadora ni intermediario obligatorio. Informar no es certificar y conectar no es intermediar (va en los términos de uso). Casos de referencia adicionales: la cadena caprina exportadora del Chaco y la trazabilidad de soja con blockchain de Bunge y CP hacia Vietnam (sección 25.7).

### 15.1. Etapas

- 🔴 Nada nuevo: Documentos del campo con "certificación" como tipo.
- 🟡 Requisitos por mercado cargados a mano y semáforo de brechas.
- 🟢 Avisos automáticos de cambios, directorio y conexión con VISEC y otras plataformas por vías oficiales.

---

## 16. Gestión documental, evidencias y trazabilidad

Capacidad transversal presente en todo el ecosistema.

Cada información relevante debe poder relacionarse con:

- Un activo.
- Un establecimiento.
- Una operación.
- Un responsable.
- Una fecha.
- Una fuente.
- Un documento.
- Una evidencia.
- Un estado de verificación.

Debe contemplar:

- Documentos digitales.
- Fotografías.
- Videos.
- Informes.
- Certificados.
- Contratos.
- Comprobantes.
- Vigencias y vencimientos.
- Alertas.
- Historial.
- Auditoría.

La información debe poder consultarse y exportarse según permisos.

El historial funcional del activo debe diferenciarse de la auditoría técnica del sistema.

---

## 17. Integraciones e interoperabilidad

Agro Fields deberá poder conectarse progresivamente con:

- Organismos públicos.
- Registros agropecuarios.
- Sistemas sanitarios.
- Sistemas de identificación animal.
- Instituciones financieras.
- Aseguradoras.
- SGR.
- Cooperativas.
- Universidades.
- Centros de investigación.
- Aplicaciones productivas externas.
- Servicios meteorológicos.
- Sistemas cartográficos.
- Plataformas logísticas.
- Mercados y operadores comerciales.

Las integraciones dependerán de la disponibilidad de interfaces, acuerdos institucionales, permisos y normativa aplicable.

VISEC se contempla como posible interoperabilidad, no como certificación propia de Agro Fields.

### 17.1. Importación de datos de equipos de campo

Importar datos de balanzas y lectores de caravanas (por ejemplo, Tru-Test). Sirve para la gestión ganadera y para trabajar sin señal: los datos se toman en el campo y se suben después. Se relaciona con la lectura de caravanas del control de movimientos (sección 12).

Otros sistemas administrativos (por ejemplo, Finnegans o Procreare): sin conexión por ahora, solo "preparado para conectarse".

---

## 18. Inteligencia de datos y asistencia a decisiones

El sistema debe transformar registros y evidencias en información útil.

Capacidades:

- Indicadores productivos.
- Indicadores económicos.
- Comparación de campañas.
- Análisis de costos.
- Alertas.
- Detección de inconsistencias.
- Tendencias territoriales.
- Análisis de riesgos.
- Proyecciones.
- Apoyo a decisiones.

La inteligencia artificial podrá incorporarse progresivamente como herramienta de asistencia, nunca como sustituto automático de las verificaciones profesionales, decisiones del productor o controles oficiales.

---

## 19. Modelo de confianza y protección de la información

La confianza no debe depender únicamente de que una persona o empresa tenga un perfil registrado.

Debe construirse sobre información respaldada y verificable.

El sistema deberá distinguir:

- Identidad declarada.
- Identidad verificada.
- Documentación aportada.
- Documentación validada.
- Información externa.
- Información pendiente.
- Historial de operaciones.
- Autorizaciones.
- Evidencias.
- Responsabilidades.

La información privada no se publica automáticamente.

Cada usuario conserva control sobre sus datos y sus autorizaciones.

---

## 20. Modelo de usuarios y participación

Agro Fields deberá adaptarse a diferentes actores:

- Productor individual.
- Empresa agropecuaria.
- Administrador.
- Responsable de establecimiento.
- Técnico.
- Profesional independiente.
- Cooperativa.
- Transportista.
- Industria.
- Comprador.
- Inversor habilitado.
- Institución pública.
- Institución privada.
- Investigador.
- Organismo de control.

Cada participante accederá exclusivamente a los módulos, activos e información que le correspondan según sus permisos.

---

## 21. Experiencia de usuario

El sistema debe ser simple, claro y práctico.

Principios:

- Pantallas ordenadas.
- Navegación intuitiva.
- Pocos pasos.
- Información jerarquizada.
- Formularios adecuados a cada actividad.
- Accesibilidad.
- Botones claros.
- Uso desde dispositivos móviles.
- Alertas comprensibles.
- Funcionamiento con conectividad limitada.

La identidad visual deberá transmitir tecnología, confianza, naturaleza y modernidad, evitando una interfaz sobrecargada.

La experiencia debe ser consistente entre aplicaciones, módulos y usuarios.

---

## 22. Modelo de evolución y desarrollo

Agro Fields V8 debe evolucionar por etapas, sin comprometer la integridad del núcleo.

Orden funcional de referencia:

1. Identidad y Expediente Digital Permanente.
2. Establecimientos y Territorio.
3. Gestión Productiva.
4. Recursos, Inventarios y Trabajos.
5. Economía y Costos.
6. Documentación, Evidencias y Trazabilidad.
7. Marketplace y Comercialización.
8. Capacidades transversales e integraciones.

Las capacidades transversales deben diseñarse en relación con las necesidades reales de cada actividad, evitando módulos aislados o duplicaciones.

---

## 23. Visión final

Agro Fields V8 busca construir un ecosistema agropecuario donde cada activo tenga identidad, cada operación tenga trazabilidad, cada productor pueda controlar su información y cada actor encuentre oportunidades para colaborar.

Un sistema que no obligue a todos a trabajar de la misma manera, sino que conecte distintas realidades productivas mediante información confiable, servicios modulares y herramientas inteligentes.

Un ecosistema que permita:

- Producir mejor.
- Administrar mejor.
- Conocer los costos reales.
- Proteger las operaciones.
- Reducir riesgos.
- Mejorar la logística.
- Prevenir emergencias.
- Compartir conocimiento.
- Simplificar trámites.
- Conectar mercados.
- Fortalecer la confianza.

**Agro Fields V8: un ecosistema para conectar el campo, proteger su trabajo y potenciar su desarrollo.**

---

### Criterio de implementación

Este documento constituye la visión conceptual y funcional integral. No representa una certificación de funcionalidades implementadas.

Toda capacidad deberá pasar por análisis funcional, diseño arquitectónico, evaluación de brechas, desarrollo, pruebas y evidencias antes de considerarse implementada y validada.

**Principio rector:** primero comprender y diseñar correctamente; después desarrollar con cambios mínimos, verificables y trazables.

---

## 24. Estado de las incorporaciones

### Incorporaciones del 12/11/2026 (concepto, sin código nuevo)

- Independencia de plataformas comerciales y de certificación (sección 1).
- Transporte como servicio transversal con núcleo común (sección 8).
- Identificación territorial, teledetección e integración de sistemas productivos (sección 9).
- Expediente de emergencia y marca "disponible para recibir" (sección 10).
- Etapas de la articulación institucional (sección 11).
- Ampliación del control de movimientos ganaderos con el caso SNIG (sección 12).
- Certificaciones y bienestar animal (sección 13).
- Inteligencia de mercados (sección 14).
- Inteligencia regulatoria y acceso a mercados (sección 15).
- Importación de datos de equipos de campo (sección 17.1).

Todo lo marcado 🔴 debe pasar al cuadro de lanzamiento, a la Matriz y al Roadmap antes de programarse.

### Incorporaciones del 13/11/2026

- Caso de referencia Pretto Agronegocios con cuadro de lo que existe y lo que falta (sección 25.1). Matriz AF-102 a AF-108.

### Incorporaciones del 18/11/2026

- Caso de referencia "Nueva era de la ganadería" (antecedente: declaraciones de Víctor Tonelli) (sección 25.2). Matriz AF-112 y AF-113.
- Avicultura y piscicultura: estado del núcleo productivo según la auditoría del código del 18/11/2026 (sección 25.3). Matriz AF-110.
- Caso de referencia: tormentas en el sur de Córdoba (sección 25.4). Matriz AF-111, AF-116 y AF-117.
- Caso de referencia: Inteligencia Hídrica Territorial, excesos hídricos en el sur de Santa Fe (sección 25.5). Matriz AF-114 y AF-115.

Los cuatro casos se cargaron a partir de los antecedentes registrados en las jornadas del 16 y 17/11/2026, no de los documentos originales completos. Toda cifra se confirma con su fuente antes de usarla.

- Caso de referencia: trazabilidad de soja con blockchain de Bunge y CP, ampliada a Vietnam con harina de soja argentina (sección 25.7). Matriz AF-118.

### Incorporaciones del 20/11/2026

- Caso de referencia: polémica VISEC Carne (sección 25.8). Sin AF nuevo; se vincula a AF-118 y AF-104.
- Caso de referencia: carne argentina terminada a grano en China y Asia (sección 25.9). Matriz AF-119; actualiza AF-103 y AF-118.
- Caso de referencia: compra de campos por extranjeros (sección 25.10). Matriz AF-120.
- Caso de referencia: estafas ganaderas (sección 25.11). Matriz AF-121 (GAP-CLI-01).
- Caso de referencia: Drively.me (sección 25.12). Matriz AF-122 a AF-125.

Los cinco casos se cargaron a partir de los antecedentes registrados en las jornadas del 18 y 19/11/2026, no de los documentos originales completos. Toda cifra y toda norma se confirman con su fuente antes de usarlas.

### Incorporaciones del 24/11/2026

- Caso de referencia: Uruguay, trazabilidad ganadera y acceso al mercado europeo (sección 25.13). Sin AF nuevo; refuerza el Expediente, AF-104 y AF-118.
- Caso de referencia: curso de invernada y feedlot (sección 25.14). Matriz AF-126 (carga animal) y AF-127 (resultado del rodeo).
- Caso de referencia: limón caviar en Paraguay (sección 25.15). Matriz AF-134 (cultivo perenne / frutales).
- AF nuevos aprobados entre el 21 y el 23/11/2026, sin caso propio: AF-128 (superficie en el mapa vs. escritura), AF-129 (piscicultura chica), AF-130 (genética), AF-131 (Emergencia ↔ Traslado), AF-132 (granos guardados) y AF-133 ("¿A dónde va la plata de mi venta?").

- Caso de referencia: maíz amarillento por fósforo bloqueado (sección 25.16). Matriz AF-136 (nutrientes en el suelo), AF-137 (síntomas en el monitoreo) y AF-138 (fertilizante en la siembra).
- Caso de referencia: El Niño muy fuerte 2026-2027 (sección 25.17). Matriz AF-139 (plan de emergencia del campo) y ampliación de AF-111 (INUMET, Uruguay).

Toda cifra y toda norma se confirman con su fuente antes de usarlas.

### Incorporaciones del 25/11/2026

- Caso de referencia: maíz barato y costo de alimentación ganadera (sección 25.18). Matriz AF-140 (precio de referencia manual); amplía AF-127 y AF-132.
- Caso de referencia: operación a término incumplida (sección 25.19). Matriz AF-141 (operación a término, dentro de GAP-OPER-01 y GAP-CLI-01).
- Caso de referencia: cooperativas vitivinícolas de San Martín, Mendoza (sección 25.20). Matriz AF-142 (cooperativas: entrega de la cosecha); amplía AF-134 y AF-038.
- Caso de referencia: cosecha de girasol en Corzuela, Chaco (sección 25.21). Matriz AF-143 (cosecha pausada por clima y promedio de referencia).
- Caso de referencia: frutihortícola de Presidencia Roque Sáenz Peña, Chaco (sección 25.22). Matriz AF-144 (horticultura de ciclos cortos); amplía AF-134.

Los cinco casos se cargaron a partir de los antecedentes registrados en la jornada del 24/11/2026, no de los documentos originales completos. Toda cifra y toda norma se confirman con su fuente antes de usarlas.

### Incorporaciones del 26/11/2026

- Caso de referencia: MiCampoDigital, competencia en gestión ganadera (sección 25.25). Matriz AF-147 (importar planilla Excel), AF-148 (archivo para SENASA/SIGSA), AF-149 (lector de caravanas y balanza), AF-150 (preñez y recordatorios sanitarios), AF-151 (potreros dibujados y verde por cuadro) y AF-152 (calculadoras gratis); el asistente con IA se suma a AF-082.
- Principio inspirador: "Verificar antes de arrancar", a partir de la parábola del trigo y la cizaña (sección 25.26). Matriz AF-153 (moderación del Mercado: marcar, apartar, decidir con criterio, mirar el fruto y cuidar el trigo); amplía AF-038 y AF-145.
- Principio inspirador: Virgilio, Bucólicas y Geórgicas, con el lema *"labor omnia vicit improbus"* para la página web (sección 25.27). Sin AF nuevo.

### Incorporaciones del 27/11/2026

- Caso de referencia: miArgentina y GDEBA como modelos de sencillez (sección 25.29). Matriz AF-154 (Inicio con botones y "Mis campos" en lista corta, validado), AF-155 (entrar con huella, 🟡 diciembre) y AF-156 (página web pública, demo aprobada).
- Decisión del Mercado: publicar directo con un solo "Guardar" para quien el admin habilitó una vez, con "Bajó de precio" (Matriz AF-157, validado: 300 pruebas de reglas y prueba en la app). Responsable del aviso: el primer broker o inmobiliaria que carga el campo, hasta que el dueño toma posesión; si el dueño nunca se suma, sigue el primer broker. Cada campo aparece una sola vez en el Mercado, con un solo precio. Amplía AF-038.
- Campanita de cambios para el dueño y el admin (Matriz AF-158) y aviso de campo repetido (Matriz AF-159, 🟡 enero).
- Campanita del Mercado para quien busca (compradores, inmobiliarias, inversores, arrendatarios): novedades de venta, alquiler y arrendamiento, en etapas (Matriz AF-161).
- Caso de referencia: pronóstico agroclimático de la Bolsa de Cereales de Buenos Aires para el 26/11 al 2/12/2026 (sección 25.28). Ligado a AF-117, AF-092 y AF-143. Revisión del código: "helada" ya existía; se sumó "Calor extremo" a las emergencias (27/11/2026) y el registro de lluvia queda como Matriz AF-160 (🟡 enero).

### Incorporaciones del 30/11/2026

- Caso de referencia: territorio, camión y tren, a partir del informe del usuario sobre la concesión ferroviaria (Belgrano, San Martín y Urquiza) y el territorio inteligente (sección 25.30). Matriz AF-163 "Territorio y logística" (logística trazable propia: dónde están los campos → qué hay y cuánto → cuándo está listo → estación o puerto más cercano → traslado camión + tren registrado). Ligado a AF-131, AF-132, AF-133, AF-117, AF-143 y AF-038.
- Caso de referencia: costo del ternero destetado (publicidad de un taller con planilla Excel, sección 25.31). Matriz AF-164 "Costo del ternero". Ligado a AF-127, AF-140 y AF-133.
- Caso de referencia: cheques rechazados en una venta de hacienda (General Alvear, Mendoza), sin nombrar personas (sección 25.32). Sin AF nuevo: AF-141 suma el dato del comisionista o consignatario y el botón "Consultar RUCA" (🔴 enero); el historial de cumplimiento compartido pasa a prioridad en 🟢 marzo.
- Decisión del Mercado: cambio de dueño del campo cuando se vende el activo (Matriz AF-165, 🔴 junto con la etapa 3 de AF-038 antes del ~15/12).
- Principios inspiradores: "Todo empezó con alguien trabajando la tierra", José de Egipto y "un árbol bueno da frutos buenos" (sección 25.33). Sin AF nuevo; José de Egipto sale primero con AF-163.

Nota: en la conversación del 27-28/11/2026 estos casos se habían nombrado como 25.29, 25.30 y 25.31 y los AF como "posible AF-161/162". Como 25.29 ya era miArgentina y GDEBA, y AF-161 y AF-162 ya estaban usados, se numeraron con los siguientes libres.

### Incorporaciones del 01/12/2026

- Caso de referencia: suelos y tierras productivas, a partir de la publicidad de un servicio de asesoría en suelos y SIG (sección 25.35). Matriz AF-170 "Suelos del campo" (🟡 enero). Ligado a AF-038 (K y L, condiciones del aviso), AF-146, AF-162 y AF-169.

### Incorporaciones del 02/12/2026

- Caso de referencia: campo libre de desmonte para exportar, a partir de un reel de Infocampo sobre los productores anotados en VISEC (sección 25.36). Matriz AF-173 "Listo para exportar" (🔴 enero la casilla en la ficha; 🟡 febrero-marzo el aviso de qué falta; 🟢 después en el paquete de origen y el Mercado). Ligado a 25.8, 25.13, 25.23, AF-118, AF-104 y AF-130.

### Incorporaciones del 03/12/2026

- Caso relacionado en 25.36: amigo del usuario que trabaja como despachante de aduana, posible socio en tres niveles (profesional invitado, despachante recomendado y, según la charla, Fundador).
- Caso de referencia: la trucha como frontera productiva, a partir de una nota de Clarín Rural y datos de la Dirección Nacional de Acuicultura (sección 25.37). Matriz AF-174 "Acuicultura de exportación (truchas en jaulas)" (🟡 febrero-marzo; chip del Mercado con la ficha estilo portal). Amplía AF-110 y AF-129; ligado a AF-173, AF-086, AF-140 y AF-038.
- Caso de referencia: ¿dónde se pierden los terneros?, a partir de una nota de Clarín Rural de un veterinario de Biogénesis Bagó (sección 25.38). Matriz AF-175 "¿Dónde se pierden mis terneros?" (🟡 enero-febrero). Ligado a 25.31 (costo del ternero), 25.28 (calor extremo), AF-104, AF-130 y AF-126.
- Web: sección "El campo no está solo. Somos una familia." (emergencias, texto del usuario, con Gál 6,2 de la Vulgata).
- Idiomas: se suma el portugués al inglés (AF-048 y AF-049). Orden decidido el 18/12/2026 (sección 25.61): primero el español bien armado, después el portugués y después el inglés. 🟡 enero: lanzamiento en español; 🟡 febrero: ficha de Google Play y página web en portugués; 🟢 marzo en adelante: base de idiomas en la app y la app en portugués; después, inglés y formatos por país.
- Caso de referencia de competencia: ARGRO.ai (startup de Tandil, asistente con IA por WhatsApp, imágenes satelitales y papeles automáticos), sección 25.39. Matriz AF-176 "Anotar con la voz y preguntarle a mi campo" (🟡 enero la nota rápida por voz; 🟢 marzo la IA que la convierte en registro y responde con los datos del campo; 🟢 después WhatsApp). Ligado a AF-053, AF-082, AF-044, AF-089, AF-148, AF-151 y AF-140.
- Caso de referencia: maíz de primera y maíz tardío para el feedlot, y el de primera también como grano húmedo, a partir del reel de una ingeniera con feedlot que siembra maíz de semilla Illinois (sección 25.40). Matriz AF-177 "Maíz para el feedlot" (🟡 enero-febrero tipo de siembra, destino y forma de cosecha; 🟢 marzo silobolsa automática de grano húmedo unida a la ración). Amplía AF-140; ligado a AF-132, 25.9, 25.18 y 25.21.


### Incorporaciones del 04/12/2026

- Actualización del caso 25.36 (VISEC): Santa Fe y el Consorcio de Exportadores de Carnes (ABC) acordaron conectar la plataforma provincial Santa Fe Produce Sustentable con VISEC Carne (nota de Clarín Rural del 03/12/2026). AF-173 no se ata a una sola plataforma de verificación.

### Incorporaciones del 09/12/2026

- Caso de referencia: tablero ganadero y lechero de Córdoba (IDECOR, Mapas Córdoba), sección 25.41. Matriz AF-178 "Mi campo y mi zona".
- Caso de referencia: intermediario que cobra y no rinde (Chajarí, Entre Ríos), sección 25.42, sin nombrar personas. Sin AF nuevo: amplía AF-141 (pago confirmado por las dos partes y "¿Cómo se cobra?" 🔴 enero; aviso "pagado pero no recibido" y tope por intermediario 🟡; "Socios de garantía" 🟢 marzo).
- Caso de referencia: preparación para El Niño (Infobae, columna del Banco Mundial), sección 25.43, sigue al 25.17. Matriz AF-179 "Preparación para El Niño".
- Caso de referencia: curso de administración de invernada pastoril y feedlot, sección 25.44. Matriz AF-180 "¿Cuánto me cuesta engordar?", pareja del costo del ternero (25.31).
- Caso de referencia: comisionista con cheques diferidos sin fondos que desaparece (Curuzú Cuatiá, Corrientes), sección 25.45, sin nombrar personas. Amplía AF-141 y suma AF-181 "Marcas y papeles de la hacienda" 🟡.
- Caso de referencia: siniestralidad laboral rural (Campo y Economía, informe de Marcos Grigioni), sección 25.46. Matriz AF-182 "Cuidar a la gente del campo" (legajo de Personas en cada campo; Salud siempre en la ficha, carga optativa).
- Caso de referencia: varios productores sin cobrar por una misma firma (NEA), sección 25.47, sin nombrar la firma. Sin AF nuevo: amplía AF-141 con el botón "No me pagaron, ¿qué hago?" 🟡.
- Actualización del 25.36: cambios en la DJVE (Resolución 2101/2026). Sin AF nuevo: AF-141 suma "¿Va a exportación?" y "¿Es a fijar?" 🟡, ligado a AF-173.

### Incorporaciones del 11/12/2026

- Caso de referencia: daños por granizo, viento y temporales (San Rafael y Lavalle en Mendoza, Olivares de San Nicolás y Traslasierra en Córdoba, Laguna Naineck en Formosa), sección 25.48. Matriz AF-183 "Me dañó el clima": guía web "Te cayó piedra: qué hacer" ya publicada; fotos del cultivo sano, ayuda para la foto del daño, "Mi seguro del campo" y "¿Mi campo entra en la emergencia?". Etapas aprobadas el 11/12/2026: antes del ~15/12 en la guía web el aviso sobre la lucha antigranizo y el consejo para la foto del daño; 🔴 enero la guía dentro de la app; 🟡 febrero fotos del cultivo sano; 🟢 marzo "Mi seguro del campo" (propio de Agro Fields, sin depender de NEXORA) y "¿Mi campo entra en la emergencia?"; 🟢 después, a evaluar, "quién necesita y quién puede dar una mano".
- Decisión: versión mínima de apicultura, tambo, cerdos y ovejas/cabras para 🟡 enero, sobre el mismo núcleo productivo que aves y peces (AF-110), sin esperar a tener un Fundador de cada actividad; si en la prueba cerrada aparece uno, se adelanta su actividad. Matriz AF-184. (Actualizado el 18/12/2026: los cerdos salen de esta versión mínima; ver 25.63.)
- Caso de referencia: alfalfa de exportación (Córdoba, publicación de Infocampo sobre una inversión de US$ 60 millones para procesar y exportar alfalfa), sección 25.49. Sin AF nuevo: amplía AF-134 con los cortes de la pastura y la venta a procesadora o exportadora (🟢 marzo), ligado a AF-173.
- Caso de referencia: cebolla de Río Negro con la mirada en Brasil, sección 25.50. Sin AF nuevo: suma ejemplos al AF-140 (precio de referencia y aviso de temporada de venta, 🟢 marzo) y al AF-173 (exportar a Brasil).
- Caso de referencia: China marca el ritmo del mercado mundial de carne vacuna de cara a 2027, sección 25.51. Sin AF nuevo y sin cambios en el cronograma: refuerza AF-140, AF-152 y AF-118; sirve también como publicación de caso real para la visibilidad de la app.

### Incorporaciones del 17/12/2026

- Caso de referencia: siembra de maíz con semilla Advanta "Aura" en un ensayo de la campaña 26/27 (estado de WhatsApp de Octavio, sección 25.60). Matriz AF-195 "¿Qué semilla usaste? y comparar semillas" (la semilla ya se carga como texto libre; 🟡 enero hacerla más fácil dentro de la carga fácil; 🟢 marzo el ensayo por franjas y la comparación del rinde en la cosecha). Ligado a AF-177, AF-134 y 25.21.

### Incorporaciones del 18/12/2026

- Decisión: **cerdos descartados por ahora** (sección 25.63). Agriness domina la gestión porcina en Brasil y en Argentina, y en China, EE.UU. y Australia el sector está en manos de grandes empresas. Se saca cerdos de la versión mínima de AF-184; se vuelve a evaluar solo si aparece un productor de cerdos entre los testers o los Fundadores.
- Decisión: **la apicultura es una puerta de entrada** (sección 25.64). Plan nuevo **Pro Apícola: US$ 4,99 por mes o US$ 49 por año** (precio cambiado el 18/12/2026; antes US$ 10 y US$ 99); gratis hasta 30 colmenas en Esencial. Amplía AF-184, AF-190 y AF-191; matriz de cobro actualizada.
- Caso de referencia: competencia en apicultura, ApiDatos y su asistente de WhatsApp (sección 25.65). Matriz AF-198 "Anotar hablando en apicultura" (🟢 después de marzo, sobre AF-176).
- Caso de referencia: Sala Municipal de Extracción de Miel de San Rafael (sección 25.66). Matriz AF-199 "Sala de extracción" (apiario → sala → kilos de miel y cera, salas por zona); amplía AF-185 con los residuos de la extracción para el ganado.
- Caso de referencia: comparación con cinco apps apícolas (sección 25.67). Los gastos ya se pueden anotar en Apicultura (código del 18/12/2026, falta probar). Matriz AF-200 "¿Cuánto me cuesta el kilo de miel?".
- Decisión: orden de apicultura (sección 25.68): 1) probar lo hecho, 2) prueba del frasco (AF-201), 3) página para apicultores (AF-202), 4) costo del kilo de miel (AF-200). iPhone queda para después de publicar en Google Play (AF-058).

### Incorporaciones del 21/12/2026

- Actualización del caso ApiDatos (sección 25.65) con lo que dice su página. Matriz AF-203 "Recordatorios y qué llevar al apiario" 🟡, después de probar la numeración, las etiquetas y el escaneo.
- Revisión de la colmena con el QR (sección 25.69). Sin AF nuevo: amplía AF-190, porque la ficha de la colmena y su anotador ya existen en la rama apicultura.
- Ficha de la reina (sección 25.70). Matriz AF-204: 🟡 enero si llega; prueba de higiene y comparar reinas 🟢 marzo en Pro Apícola. Ligada a AF-130 (genética).
- Cuadros y cera (sección 25.71). Matriz AF-205: 🟢 después, sin fecha. Ligada a AF-199 (sala de extracción) y AF-200 (costo del kilo de miel).
- Servicios para apicultores (sección 25.71). Matriz AF-206: 🟢 después, sin fecha.
- Campo mixto con abejas y flores del campo (sección 25.72). Matriz AF-207: 🟡 los tres primeros pasos, después de probar apicultura; 🟢 flores fuera de los lotes.
- Señales de colmena sin reina, "obreras ponedoras" (sección 25.73). Sin AF nuevo: amplía AF-190 y AF-204.
- Celdas reales en la revisión de la colmena (sección 25.74). Sin AF nuevo: amplía AF-190 y AF-203.
- Mercado mundial de la apicultura (sección 25.75). Decisión del usuario: apuntar a todos los mercados. Ligada a AF-048 y AF-049 (idiomas) y a 25.61 y 25.64.
- Revisar la colmena tocando el dibujo (sección 25.76). Matriz AF-208: 🟢 después de la prueba con los testers, sin fecha.
- Larvas en la entrada, "¿es normal?" (sección 25.77). Sin AF nuevo: amplía AF-190 y AF-208.
- Papeles del apicultor (sección 25.78). Matriz AF-209: 🟢 después de la prueba con los testers, sin fecha.
- "Encontré un enjambre" (sección 25.79). Matriz AF-210: 🟢 después de la prueba con los testers, sin fecha.
- Ficha de la reina: virgen o fecundada y tipo de abeja (sección 25.70). Sin AF nuevo: amplía AF-204.
- Cultivos que necesitan abejas (sección 25.80). Matriz AF-211 "Busco / Ofrezco colmenas": 🟢 después de la prueba con los testers, sin fecha. El cartel en el cultivo amplía AF-207; las abejas sin aguijón para Brasil amplían AF-190 y se ligan a AF-048.
- Regla para cada pantalla, a partir de Virgilio: observar, anotar y decidir a tiempo (sección 25.27). Sin AF nuevo. Las mejoras que salen de los poemas quedan como ideas sin fecha.

### Incorporaciones del 23/12/2026

- Mis apiarios, "Hoy te toca" y "Tu última visita" (sección 25.81). Matriz AF-212 "Mis apiarios"; "Hoy te toca" y la alerta de clima amplían AF-203; la lluvia por apiario amplía AF-168; "Anotar para todas" amplía AF-190; subir desde Excel amplía AF-147.
- Gastos de la colmena y el núcleo (sección 25.82). Matriz AF-213; el costo por kilo sigue en AF-200.
- Armar un núcleo (sección 25.83). Matriz AF-214.
- Aviso "Colmena brava" y color de la reina según el año (sección 25.84). Sin AF nuevo: amplían AF-204 y AF-203.
- QR de la colmena que dure años y QR en el frasco de miel (sección 25.85). Sin AF nuevo: amplían AF-190 y AF-194.
- Ideas de un tester (sección 25.86). Matriz AF-215 consejos de siembra, AF-216 vender lo que produce el campo y AF-217 maquinaria. La publicidad queda como idea, sin AF.
- Inundaciones en Entre Ríos: carpeta para el certificado de emergencia (sección 25.87). Sin AF nuevo: el reporte en PDF del AF-131 pasa a 🔴 enero en versión chica; el aviso del plazo amplía AF-183. Se difunde cuando Google apruebe la app.
- Hortalizas en La Plata (sección 25.88). Sin AF nuevo: la versión chica del AF-144 pasa a 🔴 enero, si la confirman 2 o 3 quinteros.
- Listos para cobrar y crecer: límites por plan, seguridad y plan B (sección 25.89). Sin AF nuevo: amplía AF-196 (cobro) y AF-051 (camino a SQL).
- Todo lo de esta fecha se programa después de la prueba con los testers, salvo que se indique otra etapa.

---

## 25. Casos de referencia estratégicos

### 25.1. Pretto Agronegocios (5.º Congreso Federal Ganadero de ROSGAN, noviembre de 2026)

**Fuente:** panel "De productor a empresario" (nota de Mac Lean Consultores / Patricia Martino). **Estado:** referencia conceptual analizada el 13/11/2026; no es especificación técnica.

**Síntesis:** empresa familiar de Sacanta (Córdoba) que, tras la muerte del fundador en 2012, atravesó inundaciones y deudas, se apoyó en CREA (desde 2019) y pasó de 2 a más de 25 colaboradores. Integra agricultura, cría, recría, feedlot, desposte y venta de cortes con marca propia; red de más de 30 empresas aliadas; unas 3.000 t de carne comercializadas y meta de 100.000 cabezas; más de 21.000 caravanas trazadas y casi 700 búfalos identificados; plataforma digital para vender medias reses a más de 100 carniceros; 300 visitas y 15 ganaderos formados en un año. Frase: «La ganadería sola puede ir rápido, pero aliada puede llegar lejos».

**Principios que confirma** (ya están en este Concepto): conectar sin quitar autonomía; compartir información solo con autorización (activo, ámbito, dato y vigencia); profesionalizar sin complicar; acompañar al pequeño productor; no imponer un modelo único de empresa; el sistema no fija precios.

**Qué tiene hoy Agro Fields y qué falta (cotejado con el código el 13/11/2026):**

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Mortandad | Bajas con motivo "muerte" por rodeo | Calcular el % de mortandad del rodeo | 🔴 con pesajes |
| Ganancia de peso | Tipo de evento "pesaje" preparado | Pantalla de pesajes y ganancia diaria de peso | 🔴 con pesajes |
| Conversión alimenticia | Tipo de evento "alimentación" preparado; stock de alimento | Registrar alimentación y cruzarla con pesajes | 🟡 |
| Identificación individual (caravanas) | Modo de identificación "por animal" preparado en el rodeo | Ficha por animal, caravana, historia individual (enlaza con el caso SNIG, sección 12) | 🟡 |
| Del maíz a la carne | Cosecha, traslados, stock y economía | Unir cosecha propia como alimento del feedlot (sin duplicar datos) | 🟡 |
| Hotelería y capitalización entre aliados | Tenencia "capitalización" y "hotelería"; origen de alta | Vínculo con el dueño de los animales y lo que se le informa | 🟢 |
| Costos y resultado | Gastos por categoría y actividad (GAP-ECO-01) | Ingresos por ventas, resultado y planificado contra real | 🟡 / 🟢 |
| Historia y legado del establecimiento | Historial del campo | Registrar hitos y decisiones relevantes a mano | 🟡 |
| Equipo, delegación y capacitación | Encargado y profesional invitados con permisos | Roles del equipo, responsabilidades y capacitación (AF-080) | 🟢 |
| Compartir números con el equipo | Autorización "ver" por ámbito (economía, producción) | — (se cubre con permisos) | ✅ |
| Red de aliados | Autorizaciones por campo | Red Agropecuaria: aliados, indicadores compartidos con permiso | 🟢 |
| Venta a carniceros (medias reses, cortes) | Marketplace de campos y operaciones protegidas | Comercialización B2B de productos | 🟢 |
| Trazabilidad de la carne hasta el consumidor | Eventos, movimientos y documentos | Faena, desposte, rendimiento de carne (conexión con frigoríficos) | 🟢 |

**Criterio:** no se crea un módulo por caso. Cada punto se apoya en lo que ya existe (núcleo productivo, movimientos, stock, economía, autorizaciones). Lo 🔴 entra con el punto 6 del plan (Suelo y pesajes), sin módulo nuevo.

### 25.2. "Nueva era de la ganadería" (antecedente: declaraciones de Víctor Tonelli, El Rural, 16/11/2026)

**Estado:** antecedente estratégico registrado el 16/11/2026 a partir del análisis del usuario; no es el documento original ni una especificación técnica. Las cifras son las atribuidas a Tonelli y se confirman con la fuente antes de usarlas.

**Síntesis del antecedente:** animales terminados de 550 a 600 kg; transformación genética y nutricional; más recría y permanencia en feedlot; ocupación de corrales del 72 %; según Tonelli, potencial de aumentar un 60 % la producción de carne.

**Principio:** los indicadores se calculan con los datos que el productor ya carga (pesajes, altas, bajas, movimientos, capacidad de las unidades). No se escriben a mano ni se crea un módulo nuevo.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Peso de terminación (550–600 kg) | Pesaje con peso promedio y ganancia diaria (GAP-PESO-01) | — | ✅ |
| Ocupación de corrales | Unidad "corral" con capacidad; existencias calculadas por eventos | Calcular existencias ÷ capacidad de cada corral | 🟡 |
| Recría y permanencia en feedlot | Etapas del rodeo (recría pastoril, de corral, mixta, feedlot); altas, bajas y movimientos con fecha | Calcular días de permanencia por lote | 🟡 |
| Nutrición y conversión | Evento "alimentación" preparado; stock de alimento | Registrar alimentación y cruzarla con pesajes | 🟡 |
| Genética | — | Registro genético por lote o animal (enlaza con identificación individual) | 🟢 |
| Producción de carne del campo | Pesajes, ventas y bajas | Kilos producidos por hectárea y por año | 🟢 |

### 25.3. Avicultura y piscicultura

**Estado:** el 16/11/2026 el usuario señaló que todavía falta todo lo avícola y piscícola, y que no se sabe si habrá productores de esas actividades entre los primeros Fundadores (cualquiera puede registrarse con un mail). El 18/11/2026 se auditó el código del núcleo productivo (GAP-PROD-01).

**Qué ya sirve (sin cambiar reglas de producción):**

- Unidades productivas: el modelo ya tiene "galpón" y "estanque".
- Grupo productivo: la actividad es texto libre; no está atado a la ganadería bovina.
- Categorías: texto libre; cada productor puede usar las suyas.
- Eventos: alta, baja (mortandad), pesaje (acepta decimales), sanidad y movimiento sirven igual para aves y peces.
- Traslados: la colección única de movimientos ya acepta "piscicultura".

**Qué falta para una versión mínima:**

- Elegir la actividad al crear el grupo (hoy la pantalla guarda siempre "ganadería").
- Ofrecer "estanque" en la lista de unidades.
- Categorías sugeridas por especie (aves: pollitos BB, parrilleros, ponedoras, reproductores; peces: alevines, juveniles, engorde, reproductores).
- Textos neutros ("lote", "animales") en lugar de "rodeo" y "cabezas" cuando no es ganadería.
- Sumar "avicultura" a los traslados y, si se decide, "avicultura" y "piscicultura" a las actividades de gastos (hoy se puede usar "general").

**Para después:** conversión alimenticia, biomasa y densidad del estanque, postura de huevos y calidad de agua como indicadores propios (🟡/🟢). Antes de programarlos se estudia el funcionamiento real de cada actividad (sección 4.7).

**Decisión (18/11/2026):** versión mínima para enero (GAP-PROD-02, Matriz AF-110).

### 25.4. Tormentas en el sur de Córdoba (noviembre de 2026)

**Estado:** caso de referencia registrado el 16/11/2026; no es especificación técnica.

**Síntesis:** tormentas fuertes con granizo, lluvias intensas y viento en Río Cuarto, General Cabrera, San Basilio y Adelia María; alerta naranja del Servicio Meteorológico Nacional para Córdoba y sectores de Catamarca, La Rioja, San Luis y Santa Fe. El usuario señaló que Emergencias puede potenciar mucho el sistema, más con El Niño.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Registrar lo que pasó en cada campo | Registrar emergencia en el expediente (AF-092) | — | ✅ |
| Campos que pueden recibir hacienda | Marca voluntaria "disponible para recibir" (AF-092) | — | ✅ |
| Memoria del territorio | Historia del territorio en la ficha del campo (AF-109) | — | ✅ |
| Saber qué campos están en la zona afectada | Ubicación del campo en el mapa (AF-090) | Cruzar la ubicación con la zona de la alerta | 🟡 |
| Evaluación de daños | Afectaciones dentro del evento de emergencia | Pantalla guiada de daños (superficie, cultivo, animales, infraestructura) | 🟡 |
| Llegar a la alerta oficial | — | Botón "Ver alertas oficiales" según el país del campo (AF-111) | 🔴 |
| Alertas automáticas | — | Conexión con alertas del SMN por vías oficiales y avisos automáticos (AF-117) | 🟢 |

**Criterio:** Agro Fields informa y registra; la alerta oficial es del organismo. No se generan alertas propias como si fueran oficiales.

### 25.5. Inteligencia Hídrica Territorial (antecedente: excesos hídricos en el sur de Santa Fe, 17/11/2026)

**Estado:** antecedente estratégico registrado el 17/11/2026; no es el documento original ni una especificación técnica.

**Síntesis del antecedente:** excesos hídricos en el sur de Santa Fe; demoras en siembra y cosecha; anegamientos y planchado de suelos; caminos rurales intransitables; dificultades para trasladar maquinaria. Temas que abre: agua, napas, caminos, cuencas, transitabilidad y logística.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Registrar el anegamiento | Emergencia en el expediente (AF-092); monitoreo con objetivo "agua" (GAP-MON-01) | — | ✅ |
| Obras que cambian el agua (canales, drenajes, caminos) | Historia del territorio con tipos canal, drenaje y camino (AF-109) | — | ✅ |
| Planchado y estado del suelo | Pantalla de suelo (GAP-SUELO-01) | Registrar el planchado con fecha y evidencia | 🟡 |
| Caminos y accesos intransitables | — | Estado de acceso del campo (transitable / con dificultad / intransitable) con fecha y fuente | 🟡 |
| Demoras en siembra y cosecha | Siembra y cosecha con fecha | Comparar fecha planificada contra real | 🟡 |
| Napas | — | Dato de profundidad de napa con fuente y fecha | 🟡 |
| Cuencas, satélite y transitabilidad regional | — | Capas territoriales y fuentes oficiales | 🟢 |
| Traslado de maquinaria y logística | Núcleo común de movimientos (sección 8) | Avisos de acceso para transporte | 🟢 |

**Criterio:** se conecta con Territorio (sección 9) y Emergencias (sección 10) sin duplicar datos. Se separan hechos, estimaciones e hipótesis, y no se atribuye una causa ambiental sin evidencia suficiente.

### 25.7. Trazabilidad de soja con blockchain: Bunge y CP amplían a Vietnam (17/11/2026)

**Fuente:** anuncio de Bunge y Bangkok Produce Merchandising (BKP, grupo Charoen Pokphand) del 17/11/2026, nota de Clarín Rural y otras coberturas del mismo anuncio. **Estado:** caso de referencia registrado el 18/11/2026; no es especificación técnica ni acuerdo con ninguna empresa.

**Síntesis:** el programa de trazabilidad de soja con blockchain que ya funcionaba de Brasil a Tailandia se amplía a Vietnam y suma por primera vez harina de soja argentina, que Bunge entrega directamente a CP Vietnam. El origen y los atributos de sustentabilidad se verifican combinando blockchain, documentación de la cadena y monitoreo satelital.

**Qué confirma para Agro Fields:**

- El comprador internacional pide saber de qué campo sale el grano y si ese campo está en regla. Eso es dato de origen: el núcleo de Agro Fields.
- El blockchain es una herramienta del exportador, no el valor en sí. El valor es el dato de origen confiable, con fuente, fecha, aportante, evidencia y estado. Se mantiene el principio: identidad persistente y trazable, no token especulativo.
- Estos programas los manejan hoy las grandes empresas, del puerto hacia adelante. Agro Fields le da al productor sus propios datos de origen, ordenados, para que los comparta él, con permiso, con cualquier comprador, sin quedar atado a un solo intermediario («Una plataforma propia. Muchas conexiones.»).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Ubicación del lote de origen | Ubicación del campo en el mapa (AF-090) | — | ✅ |
| Sin desmonte / historia del uso del suelo | Historia del territorio (AF-109) | — | ✅ |
| Certificados y atributos de sustentabilidad | Documentos del campo con "certificación" como tipo (AF-095) | — | ✅ |
| Cultivo, cosecha y trazabilidad del producto | Cadena Activo → Lote → Cultivo → Cosecha; movimientos | — | ✅ |
| Compartir el origen con un exportador o comprador | Copia congelada y acceso revocable del marketplace; estados del dato | "Paquete de origen" que el productor comparte con permiso (AF-118) | 🟡 |
| Requisitos de cada mercado | — | Requisitos por mercado y semáforo de brechas (sección 15) | 🟡 |
| Monitoreo satelital | Campo "fuente del dato" en Monitoreo (GAP-MON-01) | Capas satelitales (sección 9) | 🟢 |
| Conexión con plataformas de exportadores | — | VISEC y plataformas de exportadores por vías oficiales (sección 17) | 🟢 |

**Criterio:** no se crea un módulo nuevo ni se usa blockchain. El "paquete de origen" reutiliza lo que ya existe. Agro Fields informa y conecta; no certifica, no garantiza el cumplimiento ni es intermediario obligatorio.

### 25.8. Polémica VISEC Carne (denuncia de la Sociedad Rural de Santa Fe, noviembre de 2026)

**Estado:** caso de referencia registrado el 18/11/2026 a partir del análisis del usuario; no es especificación técnica ni toma posición en la polémica.

**Síntesis:** la Sociedad Rural de Santa Fe cuestionó públicamente el funcionamiento de VISEC Carne, la plataforma de verificación usada para exportar carne vacuna con exigencias de origen.

**Qué confirma para Agro Fields:**

- Con buena trazabilidad del rodeo y de cada animal, Agro Fields puede ser una buena vidriera del productor frente al comprador.
- Principio (también va en los términos de uso): **Agro Fields es un servicio de trazabilidad de los datos que el productor brinda al cliente, sin certificar ni garantizar.**
- Agro Fields no compite con VISEC ni la reemplaza; puede conectarse por vías oficiales (sección 17) sin depender de una sola plataforma.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Mostrar al comprador el origen del ganado | Copia congelada, acceso revocable y estados del dato | Paquete de origen (AF-118) | 🟡 |
| Trazabilidad animal por animal | Modo de identificación "por animal" preparado en el rodeo | Caravana individual e historia por animal (AF-104) | 🟡 marzo 2027 |
| Conexión con VISEC u otras plataformas | — | Interoperabilidad por vías oficiales (sección 17) | 🟢 |

**Criterio:** no se crea un módulo nuevo. Informar ≠ certificar.

### 25.9. Carne argentina terminada a grano en China y Asia (feria CIIE, Shanghái, noviembre de 2026)

**Estado:** caso de referencia registrado el 19/11/2026; no es especificación técnica. Requisitos y precios por mercado se confirman con fuente oficial.

**Síntesis:** el IPCVA y frigoríficos argentinos presentaron en la feria CIIE de Shanghái carne terminada a grano; también se apuntan Filipinas, Vietnam y Singapur. Estos compradores valoran saber cómo se terminó el animal y cuántos días estuvo a corral.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cómo se terminó el lote | Etapas del rodeo (recría, feedlot) en GAP-PROD-01 | Tipo de terminación (pasto / grano / mixto), fecha de entrada al corral y días de encierre (AF-119) | 🔴 enero |
| Ración y consumo del lote de feedlot | Evento "alimentación" preparado; stock de alimento | Ración unida al stock y conversión alimenticia (AF-103) | 🟡 |
| Mostrarlo al comprador | — | "Terminado a grano, X días" dentro del paquete de origen (AF-118) | 🟡 |
| Requisitos y precios de cada mercado | — | Inteligencia regulatoria y de mercados (secciones 14 y 15) | 🟡 |

**Criterio:** se apoya en el núcleo productivo existente, sin módulo nuevo. El código se escribe recién después de la Matriz y la Auditoría.

### 25.10. Compra de campos por extranjeros (noviembre de 2026)

**Estado:** caso de referencia registrado el 19/11/2026; las normas de cada país se confirman con fuente oficial antes de usarlas.

**Síntesis:** inversores brasileños eligen comprar campos en Paraguay y Bolivia por las restricciones que tiene Argentina para la compra de tierras rurales por extranjeros.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber si un campo puede venderse a un extranjero | Publicación con país y provincia | Marca "apto para comprador extranjero" en la publicación (declarada por quien publica) (AF-120) | 🟡 |
| Reglas de cada país o provincia | — | Reglas por jurisdicción con fuente, fecha y vigencia (AF-120) | 🟢 |

**Criterio:** Agro Fields informa lo que declara quien publica; no da asesoramiento legal ni garantiza que la operación sea posible.

### 25.11. Estafas ganaderas (El Doce, Córdoba y Santa Fe, noviembre de 2026)

**Estado:** caso de referencia registrado el 19/11/2026 a partir del análisis del usuario; no es especificación técnica. Las propuestas del análisis (PROP-EST) se asignan a AF existentes; el detalle se completa con el documento original.

**Síntesis:** casos de estafas en la compraventa de hacienda en Córdoba y Santa Fe, donde el productor entrega sin saber bien con quién opera.

**Qué confirma para Agro Fields:**

- El productor necesita conocer a su cliente antes de operar. De ahí nace el **registro de clientes** (AF-121, GAP-CLI-01) para enero: el productor puede ver la información que el propio cliente brinda (trazabilidad de datos y confianza, como dice el lema).
- Se reutiliza lo que ya existe: Operación Agropecuaria Protegida y cheques (sección 6.2), estados del dato, documentos y permisos.

**Criterio:** Agro Fields no es garante. Muestra lo que el cliente declaró y con qué respaldo, con su estado (declarado / con documento / verificado); la decisión y el riesgo son de las partes. No se publican listas de "malos clientes" ni acusaciones: los datos de una persona son privados y solo se comparten con su permiso.

### 25.12. Drively.me: concesionaria virtual con IA (Forbes, noviembre de 2026)

**Estado:** caso de referencia registrado el 19/11/2026; no es especificación técnica ni acuerdo con la empresa.

**Síntesis:** concesionaria virtual de autos que usa inteligencia artificial y una red de vendedores sobre un mismo catálogo. Sirve de ejemplo para el Mercado de inmobiliarias y brokers de Agro Fields.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Que el comprador o arrendatario siga usando Agro Fields | El dueño puede tomar posesión del expediente y pasarlo a gestión | Invitar al comprador o arrendatario a pasar el campo a gestión (AF-122) | 🔴 enero |
| Crecer de boca en boca | Plan Fundadores | Código de invitación para Fundadores, con premio a definir (AF-123) | 🔴 enero |
| Un campo, muchos vendedores | Un solo registro por campo; cualquier broker lo ofrece | Marca "otros brokers pueden ofrecerlo" y registro de quién trajo cada consulta (AF-124) | 🔴 enero |
| Vidriera y página propia | — | Vidriera por broker y página propia de la inmobiliaria (AF-125) | 🟡 |
| Carga rápida con IA y videos | Carga rápida en 4 pasos | Carga con IA pegando un aviso; videos del campo (AF-125) | 🟡 / 🟢 |
| Comisiones | — | Solo a estudiar (AF-125) | 🟢 |

**Criterio:** se apoya en el marketplace existente (un campo, un registro). La IA ayuda a cargar pero no verifica. Conectar no es intermediar.

### 25.13. Uruguay: trazabilidad ganadera, sostenibilidad y acceso al mercado europeo (noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. Cifras a confirmar con su fuente antes de usarlas.

**Síntesis:** con la aplicación provisional del acuerdo MERCOSUR–Unión Europea (desde el 01/05/2026), Uruguay busca vender más carne vacuna a Europa. El INAC lanzó la campaña "Uruguay Beef – Made in Nature" (Alemania y Países Bajos) apoyada en origen, calidad y pastizales, y destaca su trazabilidad obligatoria del ganado y su bajo riesgo de deforestación. En los primeros meses se concretó solo una parte chica de lo pedido dentro de la cuota (alrededor del 15 %), por falta de acuerdo entre los países del bloque para repartir el contingente.

| Lo que pide el mercado | Respuesta de Agro Fields | Etapa |
|---|---|---|
| Identificación del animal | Caravana individual (AF-104) | 🟡 / 🟢 |
| Origen | Activo Agro y ubicación en el mapa (AF-090) | 🔴 hecho |
| Trazabilidad | Historial de movimientos (AF-089) | 🔴 hecho |
| Alimentación y producción | Expediente productivo; terminación del lote (AF-119) | 🔴 |
| Sanidad | Documentos y evidencias del campo | 🔴 hecho |
| Sostenibilidad | Historia del territorio (AF-109) | 🔴 hecho |
| Información para compradores | Paquete de origen (AF-118) | 🟡 |
| Auditoría | Registro de quién cargó y quién vio cada dato | 🔴 hecho |

**Criterio:** la trazabilidad no es solo una obligación: puede ser una ventaja comercial. La confianza comercial se construye con información verificable, no solo con lo que declara el vendedor. Sin AF nuevo; refuerza el Expediente, AF-104 y AF-118. Agro Fields no certifica ni garantiza el acceso a un mercado.

**Fuentes a conservar:** INAC (campaña Uruguay Beef); Cancillería de Uruguay (acuerdo MERCOSUR–UE); DOXA (uso de las cuotas); Noticias AgroPecuarias (balance de seis meses, 23/11/2026).

### 25.14. Curso de invernada y feedlot (noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026 a partir de lo aprobado el 21 y el 23/11/2026; no es especificación técnica.

**Síntesis:** el productor de invernada o feedlot necesita saber cuántos animales aguanta su campo y si el rodeo le deja plata: kilos producidos, kilos por hectárea, costo por kilo y kilos necesarios para cubrir los costos.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cuántos animales aguanta el campo | Rodeos y lugares (GAP-PROD-01) | Carga animal con semáforo (AF-126) | 🔴 enero |
| Si el rodeo gana o pierde | Pesajes (GAP-PESO-01) y gastos (GAP-ECO-01) | Resultado del rodeo (AF-127) | 🔴 si llega, si no marzo |
| Estacionalidad y materia seca | — | Ampliación de AF-126 | 🟢 marzo |

**Criterio:** todo se calcula con datos que el productor ya carga; sin colecciones nuevas. Los valores de referencia son orientativos y los ajusta el productor o su ingeniero.

### 25.15. Limón caviar en Paraguay: cultivos perennes y frutales (noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026 a partir de lo aprobado el 23/11/2026; no es especificación técnica.

**Síntesis:** productores que plantan frutales o cultivos que producen varios años (por ejemplo, limón caviar en Paraguay, o nogales) también necesitan llevar su producción y mostrar su origen.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Registrar un frutal | Agricultura (cultivo) | Auditar que acepte un frutal (y el maní, cultivo anual común) | 🔴 enero, nada nuevo |
| Cultivo de varios años | — | Cultivo perenne / frutales (AF-134) | 🟡 |
| Módulo completo y origen | Paquete de origen (AF-118) | Módulo de frutales completo | 🟢 |

**Criterio:** en enero no se agrega nada nuevo; primero se audita lo que ya existe.

### 25.16. Maíz amarillento por fósforo bloqueado (publicación de Agrobull Ecuador, 23/11/2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. Es una publicación de una empresa que vende productos: no se toma su oferta comercial, y lo agronómico se confirma con una fuente técnica (por ejemplo, INTA) antes de usarlo en la app.

**Síntesis:** el maíz que nace amarillento y con poco vigor muchas veces tiene el fósforo bloqueado (suelo compactado, muy húmedo o con pH alto), aunque se haya aplicado. Se relacionan la ubicación del fertilizante (en la línea), la humedad y el zinc.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber qué nutrientes tiene el suelo | Suelo (pH, materia orgánica, textura, drenaje); botón Adjuntar | Análisis de nutrientes: fósforo, zinc, nitrógeno, potasio, con fecha, laboratorio y archivo (AF-136) | 🟡 |
| Registrar lo que se ve en el cultivo | Monitoreo con fuente del dato y fotos (GAP-MON-01) | Síntomas: hojas amarillas, poco vigor, nacimiento desparejo, con foto y lote (AF-137) | 🟡 |
| Saber qué fertilizante se puso y dónde | Aplicaciones y Stock (GAP-APLI-01, GAP-STOCK-01) | Fertilizante en la línea de siembra: producto y kg/ha, descontado del stock (AF-138) | 🟡 |
| Entender posibles causas | Suelo + Monitoreo + clima; profesional invitado (AF-093) | "Posibles causas para consultar con tu ingeniero" cruzando síntoma, suelo y clima (dentro de AF-137) | 🟢 marzo |

**Criterio:** la IA es copiloto: sugiere posibles causas para consultar, no diagnostica ni receta. La decisión es del productor y su profesional. En enero no se agrega nada nuevo.

### 25.17. El Niño muy fuerte 2026-2027 (Infobae, 24/11/2026, con datos del boletín del CIIFEN)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. Cifras a confirmar con el boletín del CIIFEN (próxima actualización: primera quincena de diciembre de 2026) y los servicios meteorológicos de cada país.

**Síntesis:** el CIIFEN clasifica el evento como "muy fuerte"; los modelos ubican el pico entre diciembre de 2026 y febrero de 2027 y prevén más lluvias en el sur de Brasil, Argentina, Paraguay y Uruguay. En octubre ya hubo exceso de lluvias en partes de Paraguay y el sur de Brasil. La nota no detalla inundaciones ni efectos concretos en el agro de estos países.

**Por qué importa:** el pico coincide con el lanzamiento y los primeros Fundadores. Prepararse antes de la lluvia y reaccionar rápido es un valor concreto de Emergencias y Territorio Inteligente.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Prepararse antes de la lluvia | Emergencias (AF-092); lugares de Producción; historia del territorio (AF-109) | Plan de emergencia del campo: potreros altos o seguros, caminos que se cortan, contactos y vecino que puede recibir; "Trasladar animales" propone el potrero seguro (AF-139) | 🔴 enero, versión chica |
| Saber qué dicen los organismos | Botón "Ver alertas oficiales" (SMN, DMH) (AF-111) | Sumar INUMET (Uruguay) | 🔴 enero |
| Mover animales y registrar daños | Emergencia ↔ Traslado (AF-131) | Mapa de campos "disponibles para recibir" cercanos (🟡 en AF-131): evaluar adelantarlo a enero o febrero | Evaluar |
| Avisos automáticos por ubicación | — | Alertas por ubicación (AF-117) | 🟢 marzo |

**Criterio:** Agro Fields no pronostica ni reemplaza a los servicios meteorológicos: muestra las alertas oficiales con su fuente y ayuda a prepararse y registrar. No atribuir causas sin evidencia.

### 25.18. Maíz barato y costo de alimentación ganadera (nota de Valor Agro, Federico Morixe, noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. Cifras y precios a confirmar con la fuente antes de usarlos.

**Síntesis:** la abundancia de maíz en Argentina, Brasil y Paraguay baja el costo de alimentación de los feedlots y de la producción animal en general.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Conocer el precio del maíz | Ventas guarda el precio obtenido | Precio de referencia manual del maíz (y otros granos) con fuente y fecha, dentro de Inteligencia de Mercados (AF-140) | 🟡 |
| Saber cuánto cuesta alimentar por kilo producido | Pesajes (AF-102), Gastos (GAP-ECO-01), Stock (GAP-STOCK-01) | Costo de alimentación por kilo producido en "Resultado del rodeo" (AF-127), con la ración del feedlot unida al Stock y el precio del maíz | 🟡 |
| Avisar cuando cambia el precio | — | Aviso automático de precio | 🟢 |
| Conectar al que tiene grano con el que lo necesita | Granos guardados (AF-132) | Marca voluntaria "tengo grano para vender" para conectar silobolsa con ganadero de la zona | 🟢 marzo |

**Criterio:** Agro Fields informa, no recomienda comprar ni vender; conecta, no garantiza. No cambia el plan de diciembre.

### 25.19. Operación a término incumplida (Formosa, noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. No se nombra a ninguna persona.

**Síntesis:** una venta de hacienda a término (entrega y pago en fechas futuras, con cheques) que no se cumplió. Muestra el riesgo de operar sin conocer a la otra parte ni seguir los compromisos.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Registrar la operación a término | Operación Agropecuaria Protegida y cheques (GAP-OPER-01); aviso 7 días antes del vencimiento de un cheque | Operación a término: animales, kilos, precio, fecha de entrega, calendario de cheques; estados pendiente de entrega / entregado / incumplido; aviso 7 días antes de la entrega (AF-141) | 🔴 enero |
| Conocer al cliente | Registro de clientes (GAP-CLI-01, AF-121) | Unir la operación a término con el cliente | 🔴 enero |
| Revisar los cheques | — | Botón "Consultar cheques en el Banco Central" que abre la consulta oficial por CUIT | 🔴 enero |
| Saber si el vendedor tiene lo que vende | Producción (existencias) | Lugar preparado para que el vendedor comparta su stock real | 🟡 |
| Confianza compartida | — | Semáforo automático con el BCRA (confirmar si se permite), historial de cumplimiento compartido (red de cheques), pago en garantía con banco o billetera virtual | 🟢 marzo o después |

**Criterio:** la app no nombra a nadie como estafador: solo muestra datos objetivos. Agro Fields no es garante. Amplía GAP-OPER-01 sin módulo nuevo y no cambia el plan de diciembre.

### 25.20. Cooperativas vitivinícolas de San Martín (Mendoza, noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica.

**Síntesis:** en San Martín (Mendoza) los productores de uva entregan la cosecha a cooperativas vitivinícolas. Hay fincas con viñedo abandonadas.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Registrar el viñedo | Agricultura (cultivo); Cultivo perenne / frutales (AF-134) | "Vid / viñedo" como ejemplo en AF-134 | 🟡 |
| Entregar la cosecha a la cooperativa | Cosecha; "¿A dónde va la plata de mi venta?" (AF-133) | Cooperativas: entrega de la cosecha (cantidad, fecha, cooperativa, liquidación) unida al desglose de la venta (AF-142) | 🟡 febrero-marzo |
| Ofrecer fincas abandonadas | Mercado para inmobiliarias (AF-038, GAP-MERC-01) | Usarlas como ejemplo de publicación en el Mercado | Ejemplo |

**Criterio:** nada nuevo antes de la prueba cerrada del ~15/12/2026.

### 25.21. Cosecha de girasol en Corzuela (Chaco, noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica. Cifras a confirmar con la fuente.

**Síntesis:** en el establecimiento Don Vidal (Corzuela) se cosecharon unas 70 ha de girasol de un total de unas 700, con un rendimiento informado de 2.200 kg/ha contra 1.800 kg/ha de promedio provincial. La cosecha se frenó por el clima, y en diciembre siguen soja y maíz.

**Revisión del código (25/11/2026, solo lectura):**

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cosechar un lote por partes | ✅ Varias cosechas en el mismo cultivo se suman solas (sembrado X ha / cosechado Y ha) y avisa si se cosecha más de lo sembrado | — | Hecho |
| Pausar la cosecha por el clima y retomarla | 🟡 Cada parte tiene fecha y notas | Marca "cosecha en pausa" con motivo (clima), unible a Emergencias (AF-143) | 🟡 enero-febrero |
| Rendimiento por lote comparado con un promedio | 🟡 El sistema calcula el rendimiento (tn ÷ ha cosechadas) por cultivo y lote | Promedio de referencia con fuente y fecha y la comparación "+X % sobre el promedio" (AF-143) | 🟡 enero-febrero |
| Segundo cultivo en el mismo lote y la misma campaña | ✅ Cada cultivo es "cultivo + campaña + lote": se pueden cargar dos en el mismo lote | Marcar "de segunda" (opcional) | Hecho |

**Criterio:** el caso ya se puede cargar casi completo. No cambia el plan de diciembre.

### 25.22. Frutihortícola de Presidencia Roque Sáenz Peña (Chaco, noviembre de 2026)

**Estado:** caso de referencia registrado el 24/11/2026; no es especificación técnica.

**Síntesis:** la Ing. Agr. Cecilia Codutti busca que los productores frutihortícolas de la zona incorporen nuevas tecnologías.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Frutales | Cultivo perenne / frutales (AF-134) | — (se suma como ejemplo) | 🟡 |
| Hortalizas de ciclo corto | Agricultura (cultivo + campaña + lote) | Horticultura: varios ciclos por año en el mismo lote, lotes chicos (m² o surcos), invernadero y riego, venta frecuente (feria, mercado concentrador, directo) (AF-144) | 🟡 |
| Probar lo que hay | — | Auditar que Agricultura acepte un lote chico con más de un cultivo por año | 🔴 enero, nada nuevo |
| Módulo completo | — | Módulo de horticultura completo | 🟢 después |

**Criterio:** en enero no se agrega nada nuevo; primero se audita lo que ya existe.

### 25.23. Resolución 2003/2026: frigoríficos que exportan carne vacuna a la Unión Europea (noviembre de 2026)

**Estado:** caso de referencia registrado el 25/11/2026; no es especificación técnica. Confirmar cifras y requisitos con el texto oficial del Boletín Oficial antes de usarlos.

**Síntesis:** el Ministerio de Economía fijó nuevas reglas para los frigoríficos que exportan carne vacuna a la Unión Europea dentro del cupo de cortes enfriados y congelados con arancel cero: faena primero y en orden cronológico de las tropas, identificación de las reses, cajas cerradas con fajas y rótulos, y exclusión y sumarios si no se cumple.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber de qué tropa y de qué campo viene cada res | Traslado simple (AF-089), núcleo productivo ganadero (GAP-PROD-01) | — | 🔴 enero, nada nuevo |
| Marcar un lote "pensado para Europa" y ver qué requisitos le faltan | Paquete de origen (AF-118) | Marca de lote "pensado para Europa" con requisitos faltantes | 🟡 |
| Unir cada animal con su paquete de origen y conectarse con el frigorífico | Caravana individual (AF-104) | Caravana individual unida al paquete de origen; conexión con frigoríficos por vías oficiales | 🟢 |

**Relación:** 25.13 (Uruguay y carne a Europa) y 25.8 (VISEC Carne).

**Criterio:** Agro Fields no certifica ni garantiza: brinda la trazabilidad de los datos que el productor entrega a su cliente. Sin AF nuevo.

### 25.24. Búfalos en Chaco (noviembre de 2026)

**Estado:** caso de referencia registrado el 25/11/2026; no es especificación técnica.

**Síntesis:** nota sobre la cría de búfalos en Chaco. El usuario quiere incorporar la especie a Agro Fields.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cargar un rodeo de búfalos | Núcleo productivo ganadero (GAP-PROD-01), apto para otras especies | Especie "búfalo" en la lista | 🔴 enero |
| Caravana electrónica y razas | Genética (AF-130), caravana individual (AF-104) | Razas bubalinas; caravana electrónica según la norma | 🟡 |
| Leche de búfala y exportación | Paquete de origen (AF-118), caso 25.23 | Producción de leche y requisitos de exportación | 🟢 |

**Pendiente:** cuando se trabaje la hacienda, confirmar con fuente oficial (SENASA) desde cuándo es obligatoria la caravana electrónica para búfalos y cuáles son las categorías oficiales.

**Criterio:** sin AF nuevo; se reutiliza el núcleo ganadero.

### 25.25. MiCampoDigital: competencia en gestión ganadera (noviembre de 2026)

**Estado:** caso de referencia registrado el 26/11/2026 a partir de la página comercial https://micampodigital.com.ar/; no es especificación técnica. Lo que dice la página no está verificado por Agro Fields.

**Síntesis:** software argentino de gestión ganadera (cría, recría, invernada y feedlot), sin agricultura. Hoy todas sus funciones son gratis. Fuerte en la carga en la manga: historia de cada animal por caravana, preñez y sanidad, administración (gastos, ingresos, libro diario), mapa satelital de potreros con índice de verde y carga, asistente con IA por texto o audio, importación de Excel, calculadoras gratis sin cuenta, funcionamiento sin señal, roles de equipo, archivo para SENASA (SIGSA, Res. 841/2025) y lector de caravanas y balanza.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Pasar planillas sin cargar todo de nuevo | AF-052 (Excel/CSV, sin hacer) | Importar Excel con elección de columnas y vista previa (AF-147) | 🔴 enero si entra |
| Declarar ante SENASA sin carga doble | Traslado simple (AF-089), caso SNIG (sección 12) | Archivo para SIGSA, con formato confirmado en fuente oficial (AF-148) | 🟡 |
| Cargar en la manga con lector y balanza | Pesajes (GAP-PESO-01), sin señal (GAP-OFF-01), Tru-Test (sección 17) | Lectura de caravanas EID/RFID y balanza (AF-149) | 🟡 / 🟢 |
| Preñez y vacunas | Eventos del rodeo (GAP-PROD-01), campanita (AF-145) | Tasa de preñez por lote y recordatorios sanitarios (AF-150) | 🟡 |
| Manejar el pasto con el mapa | Ubicación (AF-090), carga animal (AF-126), superficie dibujada (AF-128) | Potreros dibujados y verde por cuadro (AF-151) | 🟢 marzo |
| Atraer usuarios con algo útil | Precio de referencia (AF-140) | Calculadoras gratis en la web (AF-152) | 🟢 |
| Consultar con IA por texto o audio | Asistente Integral (AF-082) | Asistente por texto y audio | 🟢 |

**Lo que Agro Fields tiene y ellos no:** agricultura y otras especies (aves, peces, búfalos), Mercado para inmobiliarias y brokers, expediente del campo con estados de confianza, documentos con vencimiento, emergencias e historia del territorio, operaciones y cheques, stock e insumos, Paraguay y Argentina.

**Criterio:** en ganadería pura y gratis la competencia es fuerte; el diferencial de Agro Fields es el campo completo, la confianza en los datos y el Mercado. Revisar el precio de Pro Productor (US$ 19) con los Fundadores teniendo en cuenta que esta competencia es gratis. La IA sugiere, no verifica.

### 25.26. "Verificar antes de arrancar": la parábola del trigo y la cizaña (noviembre de 2026)

**Estado:** principio inspirador registrado el 26/11/2026 a pedido del usuario; no es especificación técnica.

**Síntesis:** en la parábola (Mateo 13,24-30 y 36-43) un hombre siembra buena semilla, pero mientras todos duermen un enemigo siembra cizaña. Los siervos quieren arrancarla enseguida; el dueño les dice que esperen a la cosecha para no arrancar también el trigo, y que la separación la harán los segadores en su momento: primero juntan la cizaña y después guardan el trigo en el granero. La cizaña joven se parece mucho al trigo y recién se distingue bien cuando espiga.

| Enseñanza | Ya existe | Falta | Etapa |
|---|---|---|---|
| El enemigo siembra de noche: alguien tiene que estar atento | Campanita de avisos (AF-145); aprobación del broker/inmobiliaria (AF-038) | Avisos de publicaciones marcadas como dudosas | AF-153 |
| No arrancar apurado: lo dudoso se marca y se aparta, no se borra | Pausar aviso o sacar permiso (AF-038) | Estado "en revisión" con motivo visible para el afectado | AF-153 |
| No separa cualquiera: hace falta un rol y un criterio | Roles y permisos (administrador) | Reglas claras de revisión; solo el administrador decide | AF-153 |
| Se conoce por el fruto | Fecha de publicación (AF-038 H), operaciones y cheques | Historial del usuario como apoyo para decidir | AF-153 / 🟡 |
| Cuidar el trigo: lo bueno se guarda con cuidado | Trazabilidad y expediente del campo | Registro de quién, cuándo y por qué; poder deshacer | AF-153 |

**Criterio:** Agro Fields no juzga personas: revisa publicaciones y datos con paciencia, criterio y registro. Nada se borra por un error y todo se puede deshacer. Sembrar bien desde el principio (datos correctos y reglas claras) evita la mayor parte de los problemas.

### 25.27. Virgilio: Bucólicas y Geórgicas, y el lema de la página web (noviembre de 2026)

**Estado:** principio inspirador registrado el 26/11/2026 a pedido del usuario; no es especificación técnica.

**Lema aprobado para la página web:** *"Labor omnia vicit improbus"* (Geórgicas I, 145-146): el trabajo constante lo vence todo. El usuario pidió que la página web de Agro Fields lleve estas inspiraciones (este lema, la parábola del trigo y la cizaña de la sección 25.26 y las enseñanzas de abajo).

**Síntesis:** Virgilio escribió hace más de 2.000 años las Bucólicas (poemas de pastores) y las Geórgicas (un libro de trabajo rural en cuatro partes: cultivos y clima, árboles y viñas, ganado, abejas). Muchas de sus enseñanzas coinciden con lo que Agro Fields busca resolver.

| Enseñanza de Virgilio | Dónde aparece en Agro Fields |
|---|---|
| No todas las tierras pueden dar de todo; probar el suelo antes de sembrar (Geórgicas II) | Pregunta guía y expediente del campo: clase de suelo, producción compatible |
| Leer las señales del cielo y de los animales para anticipar el tiempo (Geórgicas I) | Clima, alertas y emergencias |
| Rotar cultivos y dejar descansar la tierra (Geórgicas I) | Historial productivo de cada lote |
| Elegir bien las madres para la cría (Geórgicas III) | Genética (AF-130) |
| Apartar a tiempo al animal enfermo para que no contagie (Geórgicas III) | Sanidad y trazabilidad; "marcar y apartar" (AF-153) |
| La colmena funciona porque cada abeja tiene su tarea (Geórgicas IV) | Roles: dueño, encargado, ingeniero, broker |
| Un pastor pierde su tierra y otro la conserva (Bucólica I) | Seguridad de los títulos: expediente y toma de posesión del Mercado (AF-038 F) |

**Regla para cada pantalla (aprobada el 21/12/2026):** Virgilio no le daba más trabajo al campesino: le enseñaba a mirar mejor el que ya hacía. Cada pantalla se revisa con tres preguntas:

1. **Observar:** ¿se carga con lo que el productor ve en el campo, sin palabras difíciles?
2. **Anotar:** ¿se hace en pocos toques, con botones grandes?
3. **Decidir a tiempo:** ¿le devuelve algo útil, como un aviso, un recordatorio o una cuenta?

Si una pantalla no cumple las tres, se simplifica o se saca. Se empieza por la revisión de la colmena (25.69); si funciona, se sigue con ganadería y agricultura, escuchando a los testers.

**Ideas sin fecha (21/12/2026), para decidir después de la prueba con los testers:**

| Enseñanza | Idea para la app | Se une con |
|---|---|---|
| Separar enseguida al animal enfermo | Botón "Apartar": pasa el animal a otro potrero y recuerda revisarlo | Rodeos, traslados, AF-203 |
| Contar el rebaño dos veces por día (Bucólica III) | Botón "Conté": avisa si no coincide con lo cargado | Rodeos |
| Elegir bien las madres | Qué vacas dieron ternero cada año; necesita caravana individual | AF-130 |
| Rotar y dejar descansar la tierra | "¿Qué hubo antes en este lote?" al sembrar, sin decirle al productor qué hacer | Cultivos |
| Mirar el cielo antes de trabajar | Ver el pronóstico antes de cosechar o aplicar | Clima (25.28, 25.43) |
| Aprovechar el día de lluvia | Lista corta de pendientes para cuando no se puede entrar al lote | AF-203 |
| Elegir bien el lugar de la colmena (Geórgicas IV) | Al crear el apiario: agua cerca, reparo del viento y flores (Sí / No / No sé) | AF-190 |
| No sacarles toda la miel antes de un invierno duro (Geórgicas IV) | Al cosechar: "¿Cuánta les dejaste?" | AF-190, AF-199 |

De Virgilio se toma la manera de observar, no su técnica: él creía, por ejemplo, que las abejas nacían de un buey muerto y que la reina era un rey. La técnica de hoy la confirma un apicultor, un profesional o el INTA.

**Criterio:** inspiración para el tono y los textos de la página web, y desde el 21/12/2026 también regla para revisar cada pantalla; no agrega funciones por sí sola. Las frases en latín se citan con su fuente (obra, libro y verso) y con traducción simple.

### 25.28. Pronóstico agroclimático de la Bolsa de Cereales (nota de Clarín, semana del 26/11 al 2/12/2026)

**Fuente:** nota de Clarín Rural con el pronóstico de la Bolsa de Cereales de Buenos Aires (la nota no se pudo abrir completa; los datos se tomaron de la Bolsa). **Estado:** caso de referencia aprobado el 26/11/2026 y anotado el 27/11/2026; no es especificación técnica.

**Síntesis:** en una misma semana, frío con riesgo de heladas en sierras y cordillera, sierras bonaerenses y centro-norte de Uruguay; después calor fuerte (más de 35 °C en el norte y hasta 45 °C en puntos del Chaco, este del NOA, Mesopotamia y sudeste de Paraguay); y lluvias muy desparejas: de menos de 10 mm a focos de 100-150 mm.

| Enseñanza | Dónde aparece en Agro Fields | Estado en el código (revisado el 27/11/2026) |
|---|---|---|
| La alerta tiene que ser por campo, no por provincia | AF-117 (alerta según la ubicación del campo, 🟢 marzo) | Planificado |
| Heladas como emergencia | AF-092 (emergencias) | Ya existe el tipo "Helada" |
| Ola de calor como emergencia (y estrés por calor en la hacienda) | AF-092 | Sumado "Calor extremo" el 27/11/2026 |
| Lo que vale es lo que marcó el pluviómetro del campo, con fecha y fuente | Clima e Inteligencia hídrica (25.5) | No existe: AF-160 Registro de lluvia (🟡 enero) |
| Cosecha frenada por lluvias | AF-143 (cosecha en pausa por clima) | Planificado |
| La Bolsa de Cereales como fuente con fecha, junto al SMN | Botón "Ver alertas oficiales" | Solo SMN |

**Criterio:** Agro Fields informa con fuente y fecha; no pronostica. Ligado a los casos 25.3 (Córdoba) y 25.5 (Inteligencia hídrica).

### 25.29. miArgentina y GDEBA: sencillez como modelo (noviembre de 2026)

**Estado:** referencia de diseño registrada el 27/11/2026 a pedido del usuario; no es especificación técnica.

**Qué se tomó:** de la app miArgentina, el Inicio con pocos botones grandes y casi sin bajar ("¿Qué necesitás hoy?"); de la página de GDEBA, una web pública con menú, banner, objetivos numerados y un botón de acceso que lleva al sistema. Agro Fields usa su propia frase: "¿Qué hacemos hoy en el campo?".

| Referencia | Dónde aparece en Agro Fields |
|---|---|
| Inicio con botones grandes y perfil arriba (miArgentina) | AF-154: Inicio con 9 botones, campanita y personita ("Mi perfil") |
| Ingreso simple en el celular | AF-155: entrar con huella (solo en el celular) |
| Web pública con "Acceso" (GDEBA) | AF-156: página web con el lema de Virgilio (25.27) |

**Criterio:** menos pantallas y menos botones repetidos; lo importante, a un toque. Las ideas se inspiran en esos sitios, sin copiar su marca ni su diseño.

### 25.30. Territorio, camión y tren (informe del usuario sobre la concesión ferroviaria, noviembre de 2026)

**Fuente:** informe del usuario "Agro Fields V8: concesión ferroviaria, producción agropecuaria y territorio inteligente" (27/11/2026). **Estado:** caso de referencia aprobado el 27-28/11/2026 y anotado el 30/11/2026; no es especificación técnica. Datos de la concesión (ganadores, tramos, fechas) a confirmar con fuente oficial antes de usarlos.

**Idea central (aprobada el 28/11/2026):** si Agro Fields sabe dónde están los campos y qué tienen guardado o listo para salir, puede armar su propia logística trazable con camión, tren y puerto. No se trata de conectarse con apps de fletes.

| Paso de la logística trazable | Ya existe | Falta | Etapa |
|---|---|---|---|
| Dónde están los campos | Ubicación en el mapa (AF-090) | — | Hecho |
| Qué hay y cuánto | Stock; rodeos y lotes (GAP-PROD-01) | Granos guardados en silobolsa (AF-132), cosecha (AF-143), hacienda con caravana (AF-104) | 🔴/🟡 enero |
| Cuándo está listo | Fechas de cosecha y de terminación del lote | Marca "listo para salir" con fecha | 🟡 |
| Estación de tren o puerto más cercano | — | Capa del mapa con estaciones de carga y puertos, con fuente | 🟢 marzo |
| Traslado camión + tren registrado | Traslado simple (AF-089), Emergencia ↔ Traslado (AF-131) | Tramos (camión → estación → tren → puerto) en el mismo movimiento, con evidencia de cada tramo | 🟡 enero-febrero en traslados, 🟢 marzo el mapa |
| Lo que se paga del flete | ¿A dónde va la plata de mi venta? (AF-133) | Costo del flete por tramo, informado (sin fijar tarifas) | 🟡 |

**Socios:** ganadores de la concesión ferroviaria y transportistas, por acuerdo y por vías oficiales. **Inspiración:** José de Egipto (sección 25.33): administrar y guardar en la abundancia para la escasez; sale primero con este tema.

**Criterio:** transporte = servicio transversal (sección de Transporte y Logística); una sola colección de movimientos; Agro Fields informa y registra, no fija tarifas ni reemplaza al transportista. Matriz AF-163.

### 25.31. Costo del ternero destetado (publicidad de taller con planilla Excel, noviembre de 2026)

**Fuente:** publicidad en Facebook de un taller corto con la planilla "Cálculo del costo del ternero destetado" (28/11/2026). **Estado:** caso de referencia aprobado el 28/11/2026 y anotado el 30/11/2026; no es especificación técnica.

**Síntesis:** los productores de cría pagan por aprender a calcular cuánto les cuesta cada ternero que llega al destete. Agro Fields puede hacer esa cuenta sola con datos que el productor ya carga.

| Dato | De dónde sale en Agro Fields | Etapa |
|---|---|---|
| % de destete (terneros destetados / vacas en servicio) | Rodeo y eventos (GAP-PROD-01) | 🟡 enero datos preparados |
| Costo por vaca | Gastos por actividad (GAP-ECO-01) | 🟡 enero |
| Costo por ternero logrado | Costo total de la cría / terneros destetados | 🟢 marzo |
| Lo que queda según venta de macho o hembra | Ventas + precio de referencia con fuente y fecha (AF-140, AF-133) | 🟢 marzo |

**Criterio:** tarjeta "Costo del ternero" junto a "Resultado del rodeo" (AF-127), en una sola moneda; sin datos, "Sin información". No es contabilidad; la app calcula e informa, no recomienda vender. Matriz AF-164.

### 25.32. Cheques rechazados en una venta de hacienda (General Alvear, Mendoza, noviembre de 2026)

**Estado:** caso de referencia aprobado el 28/11/2026 y anotado el 30/11/2026; no es especificación técnica. No se nombra a ninguna persona.

**Síntesis:** productores que vendieron hacienda y recibieron cheques que después fueron rechazados. Igual que el caso de Formosa (25.19), muestra que conocer a la otra parte y a quien intermedia baja el riesgo.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber quién intermedió la venta | Operación a término (AF-141), registro de clientes (AF-121) | Dato del comisionista o consignatario en la operación | 🔴 enero |
| Verificar que el intermediario esté inscripto | Botón "Consultar cheques en el Banco Central" (AF-141) | Botón "Consultar RUCA" que abre la consulta oficial | 🔴 enero |
| Confianza compartida | — | Historial de cumplimiento compartido entre productores (red de cheques) | 🟢 marzo, ahora con prioridad |

**Criterio:** la garantía está en los datos trazables de ambas partes; la app no acusa ni nombra a nadie, solo muestra datos objetivos y abre consultas oficiales. Agro Fields no es garante. Inspiración: "un árbol bueno da frutos buenos" (sección 25.33). Sin AF nuevo: amplía AF-141.

### 25.33. Inspiraciones: la tierra, José de Egipto y los frutos (noviembre de 2026)

**Estado:** principios inspiradores pedidos por el usuario el 27-28/11/2026 y anotados el 30/11/2026; no son especificación técnica. Citas bíblicas según la Vulgata de San Jerónimo.

**"Todo empezó con alguien trabajando la tierra":** la Biblia y la historia coinciden en el lugar. El Edén se ubica junto al Tigris y el Éufrates (Gn 2,14) y Dios pone al hombre allí *"ut operaretur et custodiret illum"*, para que lo trabajara y lo cuidara (Gn 2,15). Caín funda la primera ciudad (Gn 4,17) y el Génesis nombra a Arac, la Uruk de Sumer, en la tierra de Senaar (Gn 10,10): entre esos mismos ríos nacieron la agricultura, las primeras ciudades y la escritura. Idea para la página web: *"No solo contás tu historia, sino la de un pueblo"*: el expediente del campo guarda la memoria de quienes lo trabajaron.

**José de Egipto, administrador:** interpreta los sueños del faraón (siete vacas gordas y siete flacas) y propone guardar el grano en los siete años de abundancia para los siete de hambre (Gn 41,25-36). Es buena administración con datos: saber qué hay, dónde está guardado y cuándo usarlo. Se conecta con territorio y logística (25.30, AF-163), granos guardados (AF-132) y emergencias (AF-092). Sale primero con territorio inteligente.

**"Un árbol bueno da frutos buenos":** *"sic omnis arbor bona fructus bonos facit"* (Mt 7,17) y *"igitur ex fructibus eorum cognoscetis eos"*, por sus frutos los conoceréis (Mt 7,20). Inspira el historial de cumplimiento (AF-141, caso 25.32): a cada uno se lo conoce por lo que cumplió, con datos trazables de ambas partes; la app no acusa.

| Inspiración | Dónde aparece en Agro Fields |
|---|---|
| Todo empezó con alguien trabajando la tierra (Gn 2,14-15; 4,17; 10,10) | Página web (AF-156); expediente e historia del territorio (AF-109) |
| José de Egipto (Gn 41) | Territorio y logística (AF-163), granos guardados (AF-132), emergencias (AF-092) |
| Un árbol bueno da frutos buenos (Mt 7,17.20) | Historial de cumplimiento (AF-141), "mirar el fruto" (AF-153) |

**Criterio:** inspiración para el tono y los textos de la página web, junto con el lema de Virgilio (25.27) y la parábola del trigo y la cizaña (25.26); no agrega funciones. Las citas se dan con su referencia y traducción simple.

### 25.34. Datagro, agro-data y fuentes de datos del sector (comparación, diciembre de 2026)

**Fuente:** respuesta de búsqueda de Google con IA que pasó el usuario (01/12/2026). **Estado:** caso de referencia de competencia aprobado y anotado el 01/12/2026; no es especificación técnica. Lo que dicen esas páginas no está verificado por Agro Fields.

**Síntesis:** Datagro es una app gratis para anotar la lluvia del pluviómetro, ver el historial por lote y compartir la lluvia con la zona. agro-data es un portal con IA para presupuesto, granos, clima e imágenes satelitales (NDVI). Los datos abiertos del Ministerio de Agricultura (MAGyP) y los informes de la Bolsa de Comercio de Rosario y CREA no compiten: son fuentes de datos.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Anotar la lluvia del pluviómetro | Registro de lluvia (AF-160, sin programar) | Programarlo; historial por lote más adelante | 🟡 enero |
| Lluvia compartida por zona | Ubicación (AF-090), alertas por campo (AF-117), Inteligencia hídrica (25.5) | Mapa de lluvia de la zona con datos que cada productor elige compartir (AF-168) | 🟢 marzo |
| Imágenes satelitales y clima por campo | Monitoreo con "fuente del dato" (GAP-MON-01), AF-117 | NDVI y clima del campo | 🟢 marzo |
| Presupuesto de la campaña | Gastos por actividad (GAP-ECO-01), Planificación (bloque 4 de Gestión) | Presupuesto planificado contra gastado | Sin decidir |
| Datos oficiales y de mercado | Precio de referencia con fuente y fecha (AF-140) | Mostrar series del MAGyP, BCR o CREA junto a los datos del productor | 🟢 (vías oficiales y licencias) |

**Lo que Agro Fields tiene y ellos no:** expediente del campo con estados de confianza, Mercado para inmobiliarias y brokers, documentos con vencimiento, trazabilidad, ganadería y otras especies, emergencias, traslados, operaciones y cheques, funcionamiento sin señal.

**Criterio:** las apps de una sola función son gratis y simples; Agro Fields compite con el campo completo y la confianza en los datos. La lluvia es una puerta de entrada barata: conviene que el Registro de lluvia (AF-160) salga sencillo. Lo compartido es voluntario, sin datos privados y con fuente y fecha; la app informa, no pronostica.

### 25.35. Suelos y tierras productivas (publicidad de un servicio de asesoría en suelos y SIG, diciembre de 2026)

**Fuente:** publicidad en redes que pasó el usuario (01/12/2026), sin nombre de la empresa. **Estado:** caso de referencia aprobado y anotado el 01/12/2026; no es especificación técnica. Lo que promete el aviso no está verificado por Agro Fields.

**Síntesis:** el aviso ofrece información de suelos (tipos, características productivas, limitaciones, ubicación en el mapa) para comprar, arrendar o manejar campos, con asesoría gratis por WhatsApp. La idea es cierta: el valor de la tierra depende mucho de sus suelos y muchas decisiones se toman sin ese dato. El aviso no muestra ejemplos, no nombra fuentes (lo habitual son las cartas de suelo del INTA y el Índice de Productividad, IP) y tiene errores de ortografía.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Clase de suelo del campo | Ítem "clase de suelo" en "Documentos y datos" a pedido (AF-038 K y L) | Dato visible en la ficha y en el Mercado | 🟡 enero (AF-170) |
| Índice de Productividad (IP) y aptitud | Quedó 🟡 en la carga rápida (AF-038 3d) | Campo IP con fuente y fecha | 🟡 enero (AF-170) |
| Cómo están las hectáreas | AF-146 (limpias, agrícolas, ganaderas, monte) | Relacionarlo con los suelos | 🟡 enero |
| Quién lo revisó | AF-162 (especialidad y "revisado por") | Sumar la especialidad "Suelos / SIG" | 🟡 enero |
| Mapa de suelos por lote | Ubicación (AF-090), mapa del aviso | Capa de suelos con fuente oficial | 🟢 marzo |

**Criterio:** las empresas de suelos y SIG no son competencia sino posibles socios: hacen el estudio y lo cargan como profesionales ("revisado por"). Al comprador le sirve para saber si el precio es justo (AF-038 H e I). El dato siempre lleva fuente y fecha; la app informa, no tasa ni recomienda comprar.

### 25.36. Campo libre de desmonte para exportar (reel de Infocampo y panel de Forbes, diciembre de 2026)

**Fuente:** reel de Infocampo que pasó el usuario (02/12/2026); cifras dichas por Fernando Brun (secretario de Relaciones Económicas Internacionales, Cancillería) en el Forbes Agro Tech & Campo Summit, noviembre de 2026. **Estado:** caso de referencia aprobado y anotado el 02/12/2026; no es especificación técnica ni toma posición en la polémica (ver 25.8). En el reel se entendió "SIEL"; se trata de VISEC.

**Síntesis:** según el funcionario, hay unos 45.500 productores anotados en la plataforma sectorial (VISEC Carne), con 38 frigoríficos habilitados para la Unión Europea, 507 consignatarios y 67 importadores. El Reglamento (UE) 2023/1115 pide demostrar que el campo no tuvo desmonte desde el 31/12/2020; la aplicación quedó prorrogada y Europa la aplicaría desde 2027. VISEC es privada, gratuita para el productor y la financian los frigoríficos exportadores; usa el polígono del campo registrado en el RENSPA y, si los animales comen soja, pide los papeles de VISEC Soja. Europa no exige una plataforma determinada: hay alternativas públicas (por ejemplo "Santa Fe Produce Sustentable") y grupos de productores autoconvocados la critican.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber si el campo está anotado para exportar | Documentos del campo con tipo "certificación" (AF-095) | Casilla "¿Anotado en VISEC u otra plataforma?" (Sí / No / En trámite, cuál, fecha) en la ficha | 🔴 enero (AF-173) |
| Qué le falta para exportar | Ubicación y dibujo del campo (AF-090), documentos, rodeo | Aviso de faltantes: polígono, RENSPA, caravana, papeles de la soja si la usa | 🟡 febrero-marzo (AF-173) |
| Mostrar "listo para Europa" al comprador | Paquete de origen (AF-118), caravana individual (AF-104), genética (AF-130) | Marca en el paquete de origen y en el Mercado | 🟢 después |
| Conexión con VISEC u otras plataformas | — | Interoperabilidad por vías oficiales (sección 17) | 🟢 |

**Criterio:** el objetivo es que el productor pueda exportar. Agro Fields no certifica ni elige la plataforma por el productor: guarda sus datos, le dice qué le falta y los muestra a quien él autorice. Informar ≠ certificar. Cifras a confirmar con fuente oficial antes de usarlas en la web.

**Caso relacionado (03/12/2026): amigo del usuario, despachante de aduana.** Es un posible socio en tres niveles: 1) como profesional invitado por Gmail (AF-171) con la especialidad "Despachante de aduana" (AF-162), que ve solo los datos de exportación que el dueño autorice (AF-173, AF-086); 2) su empresa en una lista de "Despachantes recomendados" para quien quiera exportar (🟢, sin comisión ni condiciones definidas); 3) Fundador, si surge de la charla. Pendiente: que el usuario hable con él. La app no hace trámites de aduana: ordena los datos y conecta con el profesional.

**Actualización (04/12/2026): VISEC tiene compañía.** Según una nota de Clarín Rural del 03/12/2026, el gobierno de Santa Fe y el Consorcio de Exportadores de Carnes (ABC) acordaron avanzar en la interoperabilidad entre Santa Fe Produce Sustentable (plataforma pública, voluntaria y gratuita que cruza datos de SENASA, ARCA, Catastro provincial y Ambiente) y VISEC Carne (plataforma sectorial nacional con datos oficiales e imágenes satelitales), para no duplicar trámites ni costos ante el Reglamento Europeo de Deforestación (EUDR). Las dos están inscriptas en el Directorio Nacional de Esquemas de Verificación. **Para Agro Fields:** "Listo para exportar" (AF-173) no se ata a una sola plataforma: el productor elige con cuál se verifica (VISEC, Santa Fe u otra del Directorio) y la app le ordena los datos que piden (RENSPA, CUIT, catastro, contorno del campo e historia de desmonte, AF-119). Las plataformas de verificación son posibles socias, no competencia. La app no certifica.

**Actualización (09/12/2026): cambios en la DJVE (Resolución 2101/2026).** Nota de Rumbo Rural que pasó el usuario (04/12/2026). El Ministerio de Economía cambió el régimen de las Declaraciones Juradas de Venta al Exterior (DJVE) de granos y derivados (Boletín Oficial del 03/12/2026, vigente desde el 04/12/2026): el exportador tiene hasta las 11 h del día hábil siguiente al cierre de la venta para oficializarla (también cuentan como hábiles los días del mercado de Chicago), cambian los plazos de pago de los derechos de exportación según el producto, se achica la lista de productos alcanzados y se pide información de precios de transferencia. La DJVE la registra el exportador, no el productor, y registrarla no quiere decir que la mercadería ya salió ni que entraron las divisas.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber si la venta va a exportación | Operación a término (25.19, AF-141) | Dato optativo "¿Va a exportación?" en la venta, con el nombre del comprador o exportador | 🟡 (AF-141 con AF-173) |
| Venta con precio a fijar | Operación con precio cerrado (25.19) | Marca "¿Es a fijar?": la venta queda sin precio cerrado, con la fecha o condición para fijarlo, y la app avisa cuando se acerca | 🟡 (AF-141, etapa a confirmar con el usuario) |
| Guardar los papeles que pasa el comprador | Documentos del campo (AF-095) | Guardar, si el comprador lo da, el número de contrato o de DJVE junto a la venta | 🟢 después |

**Criterio:** Agro Fields no registra DJVE ni reemplaza al exportador ni al despachante; solo ordena los datos de la venta del productor. Plazos y productos a confirmar en el Boletín Oficial antes de usarlos en la web.

### 25.37. La trucha, próxima frontera productiva (nota de Clarín Rural y datos oficiales, diciembre de 2026)

**Fuente:** nota de Clarín Rural que pasó el usuario (03/12/2026; no se pudo abrir el texto completo), completada con datos de la Dirección Nacional de Acuicultura (Producción acuícola argentina 2024) y notas de Bichos de Campo. **Estado:** caso de referencia aprobado y anotado el 03/12/2026; no es especificación técnica.

**Síntesis:** la trucha arcoíris es la principal especie de la acuicultura argentina. Más del 99 % se cría en jaulas flotantes en los embalses del río Limay (Neuquén y Río Negro), sobre todo Piedra del Águila. En 2024 se exportaron unas 3.400 toneladas, con Chile y Estados Unidos como destino del 95 %; entre 2024 y 2025 las exportaciones casi se duplicaron. El diferencial argentino es la sanidad: se cría sin vacunas ni antibióticos. También se habla de un "feedlot de truchas" para darle más valor a los granos.

**Lo que ya existe:** la versión mínima de piscicultura está hecha (AF-110: lotes de peces en estanque, alta, mortandad, pesaje, sanidad y traslados) y está planificada la piscicultura chica con biomasa, conversión alimenticia y registro de agua (AF-129). Este caso no crea un módulo nuevo: suma lo que necesita el productor de trucha para crecer y exportar.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Lotes de peces, mortandad, pesaje, sanidad | AF-110 (hecho) | — | ✅ |
| Biomasa, conversión alimenticia y agua | AF-129 (planificado) | — | 🟡 enero / marzo |
| Jaulas flotantes en un embalse | Unidad "estanque" | Unidad "jaula" y permiso o concesión del agua con vencimiento | 🟡 febrero-marzo (AF-174) |
| Exportar trucha | AF-173 (pensado para carne), AF-086 | Requisitos propios del pescado: planta habilitada, certificado sanitario, destino | 🟡 febrero-marzo (AF-174 con AF-173) |
| Criado sin antibióticos | Eventos de sanidad (AF-110) | Mostrarlo como dato del lote en el paquete de origen (AF-118) | 🟢 después |
| Granos convertidos en alimento | Precio de referencia del maíz (AF-140) | Cuánto vale el grano usado como alimento de peces | 🟢 después |
| Campos con agua en el Mercado | Aviso del Mercado (AF-038), hectáreas (AF-146) | Chip "Con agua (laguna, arroyo, costa de embalse)" | 🟡 con la ficha estilo portal |

**Criterio:** la acuicultura entra como una actividad más sobre el mismo núcleo (sección 4), sin sistema separado. La app informa y ordena los datos; no promete rentabilidad ni certifica sanidad. Cifras y requisitos a confirmar con fuente oficial (Dirección Nacional de Acuicultura, SENASA, autoridad del agua de cada provincia) antes de usarlos en la web.

### 25.38. ¿Dónde se pierden los terneros? (nota de Clarín Rural, diciembre de 2026)

**Fuente:** nota de Clarín Rural del 01/12/2026, firmada por un médico veterinario del departamento técnico de Biogénesis Bagó, que pasó el usuario (03/12/2026). **Estado:** caso de referencia aprobado y anotado el 03/12/2026; no es especificación técnica.

**Síntesis:** en la cría, una buena preñez no alcanza: entre el servicio y el destete (unos 18 meses) se pierden terneros y hay que saber en qué etapa. El ejemplo de la nota: 530 vacas entoradas, 500 preñadas y 430 terneros destetados son dos problemas distintos (30 vacas vacías y 70 preñeces que no llegaron a destete), cada uno con su propia investigación. Propone contar las pérdidas por etapa (vacías, pérdidas de gestación y abortos, muertes al parto y en la crianza), seguir a las vaquillonas de reposición de forma individual y que el personal avise a tiempo durante el servicio (un toro con problemas, poco pasto, estrés por calor).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Embudo de la cría por rodeo y temporada | Altas, bajas con motivo, cambios de categoría y sanidad (núcleo productivo) | Entoradas → preñadas (tacto) → paridas → destetados, con cuántos se perdieron en cada paso y el porcentaje | 🟡 enero-febrero (AF-175) |
| Avisos a tiempo durante el servicio | Encargados con permisos (AF-171), emergencias y calor extremo (25.28) | Botón rápido "Novedad" del encargado (toro, pasto, calor) que le llega al dueño | 🟡 enero-febrero (AF-175) |
| Costo de cada ternero perdido | Costo del ternero (25.31) | Mostrar cuánto sube el costo por ternero logrado con las pérdidas | 🟡 febrero-marzo |
| Seguimiento individual de vaquillonas | Caravana individual (AF-104), genética (AF-130) | Tactos seriados y registros individuales hasta el destete | 🟢 después |
| Diagnóstico con el veterinario | Profesional invitado (AF-093/AF-171), intervenciones | Que el veterinario cargue tactos y estudios de laboratorio con fecha | 🟢 después |

**Criterio:** la app cuenta y ordena lo que pasa en el rodeo para que el productor y su veterinario investiguen el porqué; no diagnostica ni recomienda tratamientos. Los laboratorios y asesores veterinarios son posibles socios, no competencia.

### 25.39. ARGRO.ai: competencia con IA por WhatsApp (diciembre de 2026)

**Fuente:** página app.argro.ai y nota de El Día sobre los proyectos tecnológicos que Tandil presenta en Expotan, que buscó Claude a pedido del usuario (03/12/2026). **Estado:** caso de referencia de competencia aprobado y anotado el 03/12/2026; no es especificación técnica. Lo que dice esa página no está verificado por Agro Fields y no muestra precios.

**Síntesis:** ARGRO.ai es una startup argentina (Tandil) para productores de toda América (nombra Argentina, Brasil, Uruguay y Paraguay). Ofrece: 1) imágenes satelitales del lote (NDVI y otros índices cada 5 días) con avisos de falta de agua o anomalías; 2) "CapatAI", un asistente por WhatsApp que responde por audio o texto sobre lotes, clima, rindes y alertas, y permite anotar eventos con un mensaje de voz; 3) papeles automáticos: cartas de porte, DTe, declaraciones de SISA, trazabilidad SENASA, precios de la Bolsa de Comercio de Rosario y avisos de vencimientos; 4) ganadería (stock, cría, recría, feedlot y sanidad) y agricultura (rindes, campaña, insumos).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Anotar hablando, sin escribir | Carga sin señal (AF-044), "Primeros pasos" y una pantalla, una pregunta | Botón 🎤 "Anotar rápido" en el Inicio y en la ficha: el productor o el encargado dicta con el micrófono del teclado del teléfono (gratis, anda sin señal) y queda una nota borrador del campo para pasar después a registro | 🟡 enero (AF-176) |
| La IA convierte la nota en registro | IA copiloto (AF-053), Asistente del Activo (AF-082) | La IA propone "¿Esto es una vacunación de 120 terneros en el potrero 3?" y el usuario confirma o corrige; nada se guarda sin confirmar | 🟢 marzo (AF-176) |
| Preguntarle al campo | Expediente, Producción, Economía, Stock, Carga animal | "¿Cuántos terneros tengo?", "¿Cuánto gasté en gasoil este mes?": responde solo con los datos del campo, con fuente y fecha, y dice "Sin información" si no hay | 🟢 marzo (AF-176) |
| Asistente por WhatsApp | "Copiar mensaje" y "Compartir por WhatsApp" (AF-171, AF-172) | Número oficial de WhatsApp de Agro Fields (tiene costo por mensaje y exige cuenta de empresa de Meta) | 🟢 después, cuando haya usuarios que lo paguen |
| Imágenes satelitales y avisos de agua | Monitoreo con "fuente del dato", potreros dibujados (AF-151), clima por campo (AF-117) | NDVI por lote | 🟢 marzo (ya anotado en 25.34 y AF-151; no se duplica) |
| Papeles automáticos (carta de porte, DTe, SISA) | Traslado con guía (AF-089), archivo para SIGSA (AF-148), documentos con vencimiento | Guardar el número de carta de porte o DTe en el traslado y en la venta, con foto, y avisar si falta; no se emiten papeles desde la app | 🟡 enero dentro de AF-089 y AF-148 (sin AF nuevo) |
| Precios de la Bolsa de Rosario | Precio de referencia con fuente y fecha (AF-140) | Precios automáticos (licencias y vías oficiales) | 🟢 (ya anotado en 25.34) |

**Lo que Agro Fields tiene y ellos no muestran:** expediente del campo con estados de confianza, Mercado de campos para inmobiliarias y brokers (también en la página pública), situación del título, cambio de dueño del campo, operaciones y cheques, emergencias y plan de emergencia, traslados, costo del ternero y carga animal, exportación (VISEC), cooperativas, frutales, horticultura, acuicultura y otras especies, invitación de encargados y profesionales por Gmail.

**Criterio:** la ventaja de ARGRO.ai es la comodidad (hablar en vez de escribir) y quitar papeles. Agro Fields puede dar lo mismo de forma más barata y segura: primero la nota por voz con el teclado del teléfono, que no cuesta nada y anda sin señal; después la IA como copiloto, que propone y el productor confirma. La IA nunca es fuente de verdad ni inventa datos: si no está cargado, dice "Sin información". Agro Fields no emite cartas de porte ni hace trámites ante AFIP/ARCA o SENASA: guarda los números y papeles, avisa qué falta y queda preparado para conectarse por vías oficiales. ARGRO.ai también podría ser un posible socio por interoperabilidad ("Una plataforma propia. Muchas conexiones."), no solo competencia.

### 25.40. Maíz de primera, maíz tardío y grano húmedo para el feedlot (reel de una ingeniera con feedlot, diciembre de 2026)

**Fuente:** reel de una ingeniera que tiene feedlot y siembra maíz de semilla Illinois, que pasó el usuario (03/12/2026). **Estado:** caso de referencia aprobado y anotado el 03/12/2026; no es especificación técnica.

**Síntesis:** la ingeniera siembra maíz de primera (septiembre-octubre, se cosecha a fines del verano) y maíz tardío (diciembre-enero, se cosecha en otoño-invierno), los dos para su feedlot. Al maíz de primera además lo cosecha como grano húmedo: se levanta antes, con más humedad, se muele y se guarda en silobolsa para la ración, sin pasar por la secadora.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cuándo se sembró el maíz | Cultivo y cosecha (Agricultura, 25.21) | Elegir "de primera", "tardío" o "de segunda" en el lote de maíz | 🟡 enero-febrero (AF-177) |
| Para qué es el maíz | Ventas, ración del feedlot (25.9, AF-140) | Elegir "para vender", "para el feedlot propio" o las dos cosas | 🟡 enero-febrero (AF-177) |
| Cómo se cosecha | Cosecha parcial y pausada (25.21) | Elegir "grano seco", "grano húmedo" o "silo de planta entera" | 🟡 enero-febrero (AF-177) |
| Grano húmedo guardado para los animales | Granos guardados (AF-132), ración unida al Stock (AF-140) | Que la cosecha de grano húmedo cree sola la silobolsa y ese maíz quede para la ración: cuánto maíz propio queda | 🟢 marzo (AF-177) |

**Criterio:** Agro Fields registra y ordena lo que el productor hace con su maíz; no recomienda fechas de siembra, híbridos ni formas de cosecha. La semilla (marca e híbrido) se anota tal como la carga el productor, sin promocionar marcas. Todo se carga una sola vez: la cosecha alimenta la silobolsa y la silobolsa alimenta la ración.

### 25.41. Mi campo y mi zona: el tablero ganadero y lechero de Córdoba (nota de Infocampo, diciembre de 2026)

**Fuente:** nota de Infocampo que pasó el usuario (04/12/2026) sobre el tablero público de ganadería y lechería de Córdoba, armado por la Secretaría de Ganadería provincial con IDECOR y publicado en Mapas Córdoba. **Estado:** caso de referencia aprobado el 04/12/2026 y anotado el 09/12/2026; no es especificación técnica.

**Síntesis:** la provincia de Córdoba muestra en un mapa público datos de la ganadería y la lechería por zona (existencias, producción de leche, establecimientos). Son datos abiertos que cualquier productor puede consultar para ubicar su campo dentro de su departamento o pedanía.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Comparar mi campo con mi zona | Rodeo, Stock y ubicación del campo (AF-090) | Tarjeta "Mi campo y mi zona": mis animales o mis litros de leche al lado de los de mi departamento o pedanía, con fuente y fecha | 🟢 marzo (AF-178) |
| Frigoríficos cercanos | Paquete de origen (AF-118), frigoríficos para la Unión Europea (25.23) | Ver los frigoríficos cercanos al campo en el mapa | 🟢 marzo (AF-178) |
| Veterinarias cercanas | Emergencias y Emergencia ↔ Traslado (AF-131) | Botón "Veterinarias cercanas" en Emergencias | 🟡 febrero-marzo (AF-178) |
| Otras especies en la zona | Búfalos (25.24) | Mostrar la especie si el dato público la trae | 🟢 después |
| Datos públicos de cada provincia | Fuente del dato en el monitoreo | IDECOR como posible socio (datos abiertos); después, otras provincias | 🟢 |

**Criterio:** la app muestra los datos públicos tal como los publica el organismo, con fuente y fecha, y nunca comparte los datos privados del productor con la zona. Comparar no es juzgar: la tarjeta informa, no califica al productor. Etapas tentativas, a confirmar con el usuario.

### 25.42. Intermediario que cobra y no rinde (Chajarí, Entre Ríos, diciembre de 2026)

**Fuente:** caso que pasó el usuario (07/12/2026). **Estado:** caso de referencia aprobado y anotado el 09/12/2026, sin nombrar personas; no es especificación técnica ni acusa a nadie.

**Síntesis:** un intermediario cobra al comprador la hacienda o el grano y no le rinde la plata al productor que vendió. El productor se entera tarde, cuando el comprador ya pagó.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Que las dos partes confirmen el pago | Operación a término (AF-141), dato del comisionista y "Consultar RUCA" (25.32) | El comprador marca "pagado" con foto del comprobante y al vendedor le llega el aviso | 🔴 enero (AF-141) |
| Darse cuenta a tiempo | — | Aviso "pagado pero no recibido" y tope de deuda por intermediario | 🟡 febrero-marzo (AF-141) |
| Saber cómo se cobra antes de vender | Calendario de cheques (AF-141) | Pregunta "¿Cómo se cobra?" al cargar la venta (cheque común, e-cheq avalado por una SGR, con seguro de crédito o pago en garantía) con semáforo de riesgo | 🔴 enero (AF-141) |
| Garantía en las ventas | — | "Socios de garantía": aseguradora o SGR como socio | 🟢 marzo (AF-141) |

**Criterio:** la app no garantiza ella misma ni nombra a nadie como estafador: muestra datos objetivos de las dos partes y conecta con quien sí garantiza (aseguradora, SGR, banco o billetera). Sin AF nuevo: todo suma al AF-141.

### 25.43. Preparación para El Niño (nota de Infobae con una columna del Banco Mundial, diciembre de 2026)

**Fuente:** nota de Infobae que pasó el usuario (08/12/2026), con una columna del Banco Mundial sobre El Niño. **Estado:** caso de referencia aprobado el 08/12/2026 y anotado el 09/12/2026; no es especificación técnica. Sigue al caso 25.17 (El Niño muy fuerte 2026-2027).

**Actualización 14/12/2026 (aprobada el 11/12/2026):** segunda fuente, nota de BBC Mundo del 11/12/2026 que pasó el usuario. Dice que sería el El Niño más fuerte en décadas, con el pico previsto en enero y que podría durar hasta mediados de 2027. Con el aire más caliente, donde llueve más las lluvias son más fuertes y donde hay sequía el suelo se seca más; en Centroamérica ya murió ganado por la sequía y preocupa el precio mundial de los alimentos. Datos a confirmar con la fuente antes de usarlos en la web.

**Síntesis:** El Niño trae más lluvias en buena parte de la región y el mensaje central es prepararse antes, no reaccionar después. El pico previsto coincide con el lanzamiento de Agro Fields y los primeros Fundadores.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Aviso de temporada | Alertas oficiales (AF-111), clima por campo (AF-117) | Aviso "Temporada de El Niño" en el Inicio con enlace a las alertas oficiales | 🟡 enero (AF-179) |
| Lista "Preparate antes" | Plan de emergencia del campo (AF-139) | Lista simple para tildar: potreros altos, caminos que se cortan, silobolsas en lugar alto, contactos y vecino que puede recibir | 🟡 enero (AF-179) |
| Medir la lluvia del campo | Registro de lluvia (AF-160) | Juntar la lluvia anotada con el aviso de temporada | 🟡 enero-febrero |
| Cuidar el grano guardado | Granos guardados (AF-132) | Aviso para revisar silobolsas en zonas bajas | 🟡 febrero |
| Mover animales y registrar daños | Emergencia ↔ Traslado (AF-131) | — | ✅ ya anotado |
| Fechas de la temporada (BBC, 14/12) | — | Poner en el aviso de temporada el pico en enero y la duración hasta mediados de 2027 | 🟡 enero (AF-179) |
| Lluvias fuertes e inundaciones (BBC, 14/12) | Registro de lluvia (AF-160), Me dañó el clima (AF-183) | Sumar lluvias fuertes e inundaciones a la lista "Preparate antes" | 🟡 enero (AF-179) |

**Criterio:** Agro Fields no pronostica ni reemplaza a los servicios meteorológicos: muestra las alertas oficiales con su fuente y ayuda a prepararse y a registrar. Etapas tentativas, a confirmar con el usuario.

### 25.44. ¿Cuánto me cuesta engordar? (publicidad del curso "Administración de invernada pastoril y feedlot", diciembre de 2026)

**Fuente:** publicidad de Facebook de un curso de administración de invernada pastoril y feedlot, que pasó el usuario (08/12/2026). **Estado:** caso de referencia aprobado el 08/12/2026 y anotado el 09/12/2026; no es especificación técnica. Es la pareja del costo del ternero (25.31): uno mide la cría y el otro el engorde.

**Síntesis:** el productor que engorda necesita saber cuánto le cuesta cada kilo que pone, cuánto le queda (margen), cuántos kilos necesita para no perder (punto de equilibrio) y qué pasa si cambian los precios (simulaciones).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Costo por kilo producido | Pesajes, gastos y Resultado del rodeo (AF-127) | Tarjeta "¿Cuánto me cuesta engordar?" con el costo por kilo, en pastoril y en feedlot | 🟡 enero datos preparados; 🟢 marzo tarjeta (AF-180) |
| Margen y punto de equilibrio | Precio de referencia (AF-140) | Lo que queda por animal y los kilos necesarios para no perder | 🟢 marzo (AF-180) |
| Simulaciones | — | "¿Qué pasa si…?" cambia el precio de compra, de venta o del maíz | 🟢 marzo (AF-180) |
| Cuántos animales aguanta el campo | Carga animal (AF-126), curso de invernada (25.14) | — | ✅ ya anotado |
| Maíz propio para la ración | Maíz para el feedlot (AF-177) | Usar el costo del maíz propio en el costo por kilo | 🟢 marzo |

**Criterio:** todo se calcula con datos que el productor ya carga, sin colecciones nuevas. Los números son orientativos y los ajusta el productor o su asesor; la app no promete ganancias. Los cursos y asesores son posibles socios, no competencia.

### 25.45. Comisionista con cheques diferidos sin fondos, que desaparece (Curuzú Cuatiá, Corrientes, diciembre de 2026)

**Fuente:** caso que pasó el usuario (08/12/2026). **Estado:** caso de referencia aprobado y anotado el 09/12/2026, sin nombrar personas; no es especificación técnica ni acusa a nadie.

**Síntesis:** un comisionista compra hacienda pagando con cheques diferidos que después rebotan por falta de fondos, y desaparece. Varios productores quedan sin cobrar y, a veces, sin saber con certeza a quién le entregaron los animales.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Revisar al intermediario antes de vender | "Consultar RUCA" y "Consultar cheques en el Banco Central" (AF-141, 25.32) | — | 🔴 enero (ya anotado) |
| Más plazo, más riesgo | "¿Cómo se cobra?" con semáforo (25.42) | Que el semáforo suba el riesgo cuanto más largo es el plazo del cheque | 🔴 enero (AF-141) |
| Historial de cumplimiento | Historial compartido (AF-141) | — | 🟢 marzo (ya anotado) |
| Marcas y papeles de la hacienda | Genética y caravana (AF-130, AF-104) | Foto del boleto de marca y señal en la ficha del campo; marca de origen y foto del DT-e al entrar animales comprados; aviso suave si hay marca ajena sin papel | 🟡 (AF-181) |

**Criterio:** la app no acusa ni investiga: guarda los papeles, muestra datos objetivos y ayuda a decidir antes de vender. Sobre el AF-141 ya aprobado; suma el AF-181.

### 25.46. Cuidar a la gente del campo: siniestralidad laboral rural (nota de Campo y Economía, informe de Marcos Grigioni, diciembre de 2026)

**Fuente:** nota de Campo y Economía que pasó el usuario (08/12/2026), con un informe de Marcos Grigioni sobre accidentes de trabajo en el campo. **Estado:** caso de referencia aprobado el 08/12/2026 y anotado el 09/12/2026; no es especificación técnica. Cifras a confirmar con la fuente antes de usarlas en la web.

**Síntesis:** el trabajo rural tiene muchos accidentes (máquinas, animales, caídas, traslados) y gran parte se puede prevenir con información a mano y una respuesta rápida.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber quién trabaja en cada campo | Encargados con permisos (AF-171), Gestión laboral rural (AF-080) | Legajo de "Personas" dentro de cada campo | 🟡 febrero-marzo (AF-182) |
| Datos de salud para una emergencia | Emergencias y Emergencia ↔ Traslado (AF-131) | Parte de "Salud" siempre presente en la ficha de la persona (grupo sanguíneo, contacto de emergencia, obra social o ART); cargarla y compartirla es optativo | 🟡 febrero-marzo (AF-182) |
| Actuar rápido si hay un accidente | Emergencias (AF-092), plan de emergencia (AF-139) | Tipo de emergencia "Accidente de trabajo" con los datos de la persona a mano | 🟡 (AF-182 con AF-131) |
| Prevenir | — | Recordatorios simples (curso, equipo de protección, revisión de máquinas) | 🟢 después |

**Criterio:** la parte de Salud está siempre en la ficha porque es importante, pero cargarla y compartirla lo decide cada persona. Los datos de salud son privados: solo los ve quien la persona y el dueño autoricen. La app no reemplaza a la ART ni a los servicios de emergencia.

### 25.47. Varios productores sin cobrar por una misma firma (NEA, diciembre de 2026)

**Fuente:** caso que pasó el usuario (09/12/2026). **Estado:** caso de referencia aprobado y anotado el 09/12/2026, sin nombrar la firma; no es especificación técnica ni acusa a nadie.

**Síntesis:** varios productores de la región quedan sin cobrar ventas hechas a una misma firma. Cuando pasa, el productor no sabe por dónde empezar ni qué papeles juntar para reclamar.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Juntar los papeles para reclamar | Operación a término, cheques y comprobantes (AF-141), documentos del campo | Botón "No me pagaron, ¿qué hago?": arma la carpeta del reclamo en PDF con los papeles de la venta (operación, cheques, comprobantes, guías y DT-e) | 🟡 (AF-141) |
| Saber qué pasos seguir | — | Pasos simples: avisar a la entidad rural de la zona, hacer la denuncia ante el control comercial agropecuario y consultar a un abogado | 🟡 (AF-141) |
| Prevenir antes de vender | RUCA, cheques del Banco Central, "¿Cómo se cobra?" e historial compartido (25.32, 25.42, 25.45) | — | 🔴 enero / 🟢 marzo (ya anotado) |

**Criterio:** la app no acusa ni hace el reclamo por el productor: le ordena los papeles y le muestra los pasos oficiales. No reemplaza al abogado. Sin AF nuevo: todo suma al AF-141.

### 25.48. Me dañó el clima: granizo, viento y temporales (Mendoza, Córdoba y Formosa, diciembre de 2026)

**Fuente:** casos y notas que pasó el usuario el 10/12/2026: granizo en San Rafael, Mendoza (productores de Los Claveles), con una nota sobre la lucha antigranizo que no funcionó (trámites ante la ANAC) y la foto de la piedra en el suelo; Lavalle, Mendoza (dos granizadas en ocho días) y una nota sobre el Fondo Compensador Agrícola de Mendoza; Olivares de San Nicolás (Ischilín, Córdoba, piedra del 7/12); Traslasierra (Córdoba, emergencia agropecuaria por granizo); Laguna Naineck (Formosa, temporal de viento y lluvia del 8/12, con daños en mandioca y banana). Ejemplos: un invernadero destruido por la tormenta, donde en los comentarios otros productores se ofrecían a repararlo y armarlo, y un video muy visto de una granizada fuerte. **Estado:** caso de referencia aprobado el 10/12/2026 y anotado el 11/12/2026; no es especificación técnica.

**Síntesis:** una piedra o un temporal se lleva en minutos el trabajo de meses. Después, el productor tiene plazos cortos para denunciar, cada provincia tiene su trámite y, muchas veces, no tiene fotos de cómo estaba el cultivo antes, no sabe si su campo entra en la emergencia ni si su seguro lo cubre. La pregunta del usuario: qué soluciones concretas le puede dar Agro Fields.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Saber qué hacer después del daño | Guía web "Te cayó piedra: qué hacer" (agrofields.web.app/granizo.html): plazos, trámites y teléfonos por provincia; sirve también para viento, helada, inundación y sequía | Anexar la guía a la app: botón en el menú que abre la guía web | ✅ web publicada el 10/12; 🔴 enero en la app (AF-183) |
| Probar cómo estaba el cultivo antes | — | "Fotos del cultivo sano" antes de la tormenta, con fecha y lugar | 🟡 febrero (AF-183) |
| Probar el daño | — | Ayuda para sacar la foto del daño: la piedra junto a una moneda, la planta de cerca y el lote entero, con fecha y lugar | Antes del ~15/12 como consejo escrito en la guía web (AF-183) |
| No confiarse | — | Aviso en la guía: "No cuentes solo con la lucha antigranizo" | Antes del ~15/12 en la guía web (AF-183) |
| Mi seguro del campo | — | Cargar qué está asegurado y desde qué día; avisos para anotarse (por ejemplo, en el Fondo Compensador Agrícola de Mendoza), de las cuotas y del plazo para denunciar. Es propio de Agro Fields: no depende de la app de seguros NEXORA, que es otro sistema | 🟢 marzo (AF-183) |
| ¿Mi campo entra en la emergencia? | Ubicación del campo (AF-090), alertas oficiales (AF-111), campanita (AF-145) | Comparar la ubicación del campo con el mapa oficial de zonas declaradas, avisar el plazo en la campanita y tener los papeles y las fotos listos | 🟢 marzo (AF-183) |
| Darse una mano entre productores | — | Idea a evaluar: "quién necesita y quién puede dar una mano" (como en el caso del invernadero) | 🟢 después, a evaluar |
| Registrar el daño y mover animales | Emergencias, plan de emergencia (AF-139) y Emergencia ↔ Traslado (AF-131) | — | ✅ ya anotado |

**Criterio:** Agro Fields no es el Gobierno ni hace el trámite por el productor: le muestra los pasos y los plazos con su fuente, y le ayuda a tener las fotos y los papeles listos. Los plazos cambian y se confirman en cada provincia. La app no reemplaza a la aseguradora ni decide si un daño se paga. Ligado a los casos 25.17 y 25.43 (El Niño). Etapas aprobadas por el usuario el 11/12/2026.

### 25.49. Alfalfa de exportación (publicación de Infocampo, Córdoba, diciembre de 2026)

**Fuente:** publicación de Infocampo que pasó el usuario (11/12/2026): una inversión de US$ 60 millones busca impulsar el procesamiento y la exportación de alfalfa desde Córdoba. No se pudo abrir la nota completa; contexto tomado de otras notas públicas del sector (exportación récord en 2025, con Córdoba como principal origen y Medio Oriente y Asia como destinos; venta en megafardos). Cifras a confirmar con la fuente antes de usarlas en la web. **Estado:** caso de referencia aprobado y anotado el 11/12/2026; no es especificación técnica.

**Síntesis:** la alfalfa pasa de ser un forraje para el mercado interno a un producto de exportación. Es una pastura que dura varios años y se corta varias veces por temporada; se vende en fardos o megafardos, y como se echa a perder, la calidad y el traslado son clave.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Pastura que dura varios años | Cultivo perenne y frutales (AF-134) | Sumar la alfalfa como ejemplo de cultivo perenne | 🟢 marzo (AF-134) |
| Varios cortes por temporada | Cultivo y cosecha (Agricultura) | Registrar cada corte: fecha, toneladas y fardos o megafardos | 🟢 marzo (AF-134) |
| Calidad del producto | Documentos del campo, Monitoreo | Anotar la calidad del corte (por ejemplo, la proteína, si hay análisis) | 🟢 marzo (AF-134) |
| Vender a una procesadora o exportadora | Listo para exportar (AF-173), Paquete de origen (AF-118) | Venta del corte a una procesadora o exportadora, unida a "Listo para exportar" | 🟢 marzo (AF-134 con AF-173) |
| Alfalfa para los propios animales | Stock e insumos (AF-100), alimentación (AF-103) | — | 🟢 marzo (ya anotado) |

**Criterio:** sin módulo nuevo: la alfalfa entra como cultivo perenne con cortes. Agro Fields no compra ni vende alfalfa ni certifica su calidad: ayuda a registrar la producción y a tener los datos listos para la procesadora o el exportador. Las plantas procesadoras y exportadoras son posibles socios.

### 25.50. Cebolla de Río Negro con la mirada en Brasil (publicación que pasó el usuario, diciembre de 2026)

**Fuente:** publicación que pasó el usuario (11/12/2026); medio a confirmar. Datos del texto: Río Negro sembró unas 8.200 hectáreas de cebolla en la campaña 2026/27, un 10 % más que la anterior; hubo demoras por las lluvias y por la mosca de la semilla, pero los cultivos están en buenas condiciones; Brasil recibe más del 95 % de las exportaciones de la región; las lluvias de El Niño en el sur de Brasil podrían bajar su cosecha y abrir oportunidades; el pico de exportación se espera entre abril y mediados de mayo. Cifras a confirmar con la fuente antes de usarlas en la web. **Estado:** caso de referencia aprobado y anotado el 11/12/2026; no es especificación técnica.

**Síntesis:** la nota dice que el acompañamiento técnico y la información sobre los lotes y el mercado ayudan al productor a planificar la campaña y a aprovechar las oportunidades de venta. Es justo lo que busca Agro Fields.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Cargar el cultivo de cebolla | Cultivo en Agricultura | — | ✅ ya se puede |
| Plagas (mosca de la semilla) | Monitoreo (AF-098) | — | ✅ ya se puede |
| Lluvias de El Niño | Preparación para El Niño (AF-179) | — | 🟡 enero (ya anotado) |
| Precio de la cebolla | Precio de referencia manual (AF-140) | Sumar la cebolla y otras hortalizas de exportación como ejemplo, con fuente y fecha | 🟢 marzo (AF-140) |
| Preparar la venta antes del pico | — | Aviso de temporada de venta (por ejemplo, "se acerca el pico de exportación: abril a mediados de mayo") | 🟢 marzo (AF-140) |
| Exportar a Brasil | Listo para exportar (AF-173) | Sumar Brasil y la cebolla como ejemplo, con los papeles que pide cada destino | 🟢 marzo (AF-173) |

**Criterio:** sin módulo nuevo. Agro Fields no compra ni vende cebolla ni fija precios: muestra el precio de referencia con fuente y fecha, y ayuda a tener los datos y los papeles listos para vender o exportar.

### 25.51. China marca el ritmo del mercado mundial de carne vacuna de cara a 2027 (Canal Rural Noticias, análisis de Rafael Tardáguila de Fax Carne, diciembre de 2026)

**Fuente:** publicación de Canal Rural Noticias (elrural.com) que pasó el usuario (11/12/2026), con el análisis de Rafael Tardáguila, de Fax Carne. Datos del texto: Brasil y Australia embarcaron más de 150.000 toneladas a China en noviembre; Brasil podría cerrar diciembre con hasta el 30 % de su cuota de 2027 comprometida; los dos podrían completar sus contingentes en el primer semestre; el precio mayorista de la carne vacuna en China subió más del 40 % en alrededor de un año y medio; la competencia podría presionar a la baja los precios internacionales. Cifras a confirmar con la fuente antes de usarlas en la web. **Estado:** caso de referencia aprobado y anotado el 11/12/2026; no es especificación técnica.

**Síntesis:** China fija el ritmo del mercado de la carne con cupos de importación; si los grandes exportadores los llenan rápido, el precio internacional puede bajar durante el año, y eso llega al precio de la hacienda del productor. Es información para decidir cuándo vender y a qué precio.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Precio de la hacienda con fuente y fecha | Precio de referencia (AF-140), calculadoras (AF-152) | — | 🟢 marzo (ya anotado) |
| Carne para China | Terminado a grano (25.9, AF-119), Paquete de origen (AF-118) | — | Ya anotado |
| Mercado mundial y cupos | Casos 25.6 (mercado mundial de carne) y 25.23 (cupo europeo) | — | Ya anotado |
| Atraer productores con casos reales | Página web (AF-156) | Publicación corta "¿Qué pasa con la carne en China y cómo te afecta?", con la fuente | Cuando haya lugar (difusión, no código) |

**Criterio:** sin AF nuevo y sin cambios en el cronograma a marzo 2027. Agro Fields informa con fuente y fecha; no pronostica precios ni recomienda vender o comprar.

### 25.52. Economía circular: lo que me sobra le sirve a otro (INTA y una cooperativa de pesca artesanal, diciembre de 2026)

**Fuente:** nota que pasó el usuario (12/12/2026): el INTA y una cooperativa de pesca artesanal de Buenos Aires trabajan para transformar los residuos del pescado (vísceras, espinas y recortes) en bioinsumos para el campo. El primer resultado es un ensilado rico en nitrógeno, fósforo, calcio y potasio, parecido a otros abonos orgánicos, que todavía hay que estabilizar antes de aplicarlo al suelo; se evalúan el compostaje y la cría de larvas de mosca soldado negra (proteína para alimento animal y biofertilizante). **Estado:** caso de referencia aprobado el 12/12/2026 y anotado el 14/12/2026; no es especificación técnica. Se anota como 25.52 porque los números 25.49 a 25.51 ya se habían usado el 11/12/2026.

**Síntesis:** lo que a uno le sobra (residuos de pescado, estiércol de vaca, de feedlot y de tambo, cama de pollo, rastrojo) a otro le sirve como abono o alimento. El usuario pidió sumar el estiércol y los otros abonos, que son lo que más tienen los productores.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Anotar el abono orgánico por lote | Suelos del campo (AF-170), Monitoreo | Registrar en cada lote o potrero qué abono orgánico se aplicó, cuánto y en qué fecha | 🟢 después del lanzamiento (AF-185) |
| Residuos de pescado | Acuicultura / trucha (AF-174) | Sumar los residuos de pescado como algo que se puede ofrecer | 🟢 después del lanzamiento (AF-185) |
| Estiércol de vaca, feedlot y tambo; cama de pollo | Feedlot (AF-177), alimentación (AF-140) | Sumarlos como ejemplos de lo que sobra | 🟢 después del lanzamiento (AF-185) |
| "Me sobra / necesito" | Mercado (AF-038) | Publicación simple "me sobra" o "necesito" para que otro productor de la zona lo pida | 🟢 después del lanzamiento (AF-185) |

**Criterio:** Agro Fields no vende abonos ni certifica su calidad o su uso seguro; ayuda a registrar lo que se aplica y a conectar al que le sobra con el que lo necesita. Los abonos sin estabilizar los indica un técnico. Ligado a AF-174, AF-170 y AF-140.

### 25.53. Recría con suplemento (nota de Valor Agro, NutriMarg e INTA Corrientes, diciembre de 2026)

**Fuente:** nota de Valor Agro que pasó el usuario (13/12/2026), con Sebastián Vittone, consultor técnico comercial de NutriMarg, sobre experiencias junto al INTA Corrientes. Datos del texto: con suplemento de autoconsumo sobre pasturas, la ganancia diaria de peso en la recría pasa de 500-600 gramos a 800-900 gramos por animal; conversión cercana a 4 a 1; costo de suplementación de $1.600 a $2.100 por kilo producido, contra un valor de la invernada de $4.500 a $5.000 por kilo. Cifras a confirmar con la fuente antes de usarlas en la web. **Estado:** caso de referencia aprobado el 13/12/2026 y anotado el 14/12/2026; no es especificación técnica.

**Síntesis:** si producir un kilo de más cuesta mucho menos de lo que vale ese kilo, conviene invertir en comida. El productor necesita ver esa cuenta con sus propios números.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Kilos ganados por día | Pesajes del rodeo | Con dos pesadas del mismo lote, calcular cuánto engordó cada animal por día | 🟡 (AF-186) |
| Costo del kilo producido | Gastos, costo de alimentación (AF-140) | El productor anota lo que gastó en suplemento y la app lo divide por los kilos ganados | 🟡 (AF-186, amplía AF-140) |
| Semáforo "¿me conviene?" | Precio de referencia (AF-140), Resultado del rodeo (AF-127) | Comparar el costo del kilo producido con el precio de la invernada: verde, amarillo o rojo | 🟢 marzo, junto con "Resultado del rodeo" (AF-186) |

**Criterio:** Agro Fields muestra la cuenta con los números del productor; no recomienda qué suplemento comprar ni reemplaza al nutricionista o al asesor. Ligado a AF-140, al caso 25.30 (costo del ternero) y al AF-177 (feedlot). No cambia el plan de diciembre.

### 25.54. Botón "Denunciar este aviso" en el Mercado (al preparar la ficha de Google Play, diciembre de 2026)

**Fuente:** cuestionario de clasificación de contenido de Google Play (14/12/2026). Google preguntó si la app permite bloquear o denunciar usuarios o contenido; hoy la respuesta es "No". **Estado:** aprobado por el usuario el 14/12/2026; no es especificación técnica.

**Síntesis:** si alguien publica un campo falso o un aviso engañoso, la gente necesita una forma simple de avisar. Va de la mano con "operaciones seguras" (AF-141).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Avisar de un aviso sospechoso | Mercado (AF-038), aprobación de avisos por el admin | Botón "Denunciar este aviso" con motivo corto (campo falso, precio engañoso, otro) que llega al admin | 🟡 enero (AF-187) |
| Responder la denuncia | Panel de admin | El admin revisa y puede pausar el aviso; quien denunció recibe un aviso de que se revisó | 🟡 enero (AF-187) |
| Google Play | Clasificación de contenido (respondido "No" el 14/12/2026) | Cuando exista el botón, volver a la consola y cambiar la respuesta a "Sí" | Al terminar AF-187 |

**Criterio:** Agro Fields no juzga ni acusa: recibe el aviso, revisa y, si corresponde, pausa la publicación. Quien denuncia no queda expuesto.

### 25.55. Lo que apareció al preparar Google Play (14/12/2026)

**Fuente:** carga del campo de prueba con la cuenta de revisión de Google y capturas para la ficha de Play Store (14/12/2026). **Estado:** hallazgos anotados el 14/12/2026; se corrigen en la próxima rama de pantallas, después de las pruebas del APK de gap-off-02.

| Hallazgo | Qué pasó | Qué hacer | Etapa |
|---|---|---|---|
| Palabra cortada | En la ficha del campo, en celulares angostos el cuadro verde dice "Producció" y la "n" pasa sola abajo | Que el título achique la letra o pase la palabra entera, nunca cortada al medio; revisar los 4 cuadros | 🔴 antes de producción |
| "Expediente" | Abajo de la ficha dice "Más datos del expediente (suelo, economía, historial...)"; en la web se decidió no usar "expediente" | A decidir con el usuario: cambiar a "Más datos del campo" | 🔴 antes de producción |
| Rodeo y animales | Al cargar animales, el usuario creó rodeos con nombre "40 vaquillonas" y "60 novillos" con 0 cabezas; los animales se cargan adentro del rodeo con "Registrar evento → Entrada" | Hacer más claro el paso: al crear el rodeo, preguntar enseguida cuántos animales tiene y en qué potrero | 🟡 enero |
| Lluvia | La lluvia (AF-160) todavía no está en la app; se sacó de la descripción de Google Play | Programar AF-160 y volver a sumarla a la descripción | 🟡 enero (AF-160) |
| Conexiones sin cifrar | `usesCleartextTraffic` estaba en "true" | Cambiado a "false" en AndroidManifest.xml el 14/12/2026 (todas las conexiones son https); probar mapa y búsqueda de pueblos en el APK | ✅ escrito, falta probar y commit |

**Criterio:** lo que se declara en Google Play tiene que ser cierto en la app. Si algo no está, no se promete.


### 25.56. Albor Campo, el sistema de gestión más grande del país (comparación pedida por el usuario, 16/12/2026)

**Fuente:** página oficial de Albor Campo (alboragro.com) y notas de prensa, consultadas el 16/12/2026. **Estado:** caso de referencia de competencia aprobado por el usuario el 16/12/2026; no es especificación técnica ni acuerdo con Albor.

**Síntesis:** Albor existe desde 1991 y dice manejar más de 5,5 millones de hectáreas y 2,3 millones de cabezas. Es un sistema para empresas medianas y grandes y sus contadores: agricultura, ganadería y tambo, contabilidad completa (balance, IVA, retenciones), carta de porte, liquidación de granos (LPG) y liquidaciones pecuarias, maquinaria y fletes, normas CREA, app que carga sin señal y conexión con sistemas del gobierno (Argentina, Paraguay, Uruguay y Bolivia). No publica precios: se pide presupuesto. Deja bajar la base de datos si el cliente se va.

| Aprendizaje del caso | Ya existe en Agro Fields | Falta | Etapa |
|---|---|---|---|
| Cargar sin señal | Sí: GAP-OFF-01 y gap-off-02 (se guarda en el celu y sube solo) | Nada nuevo | ✅ |
| Gestión contable liviana para el contador | Gastos (GAP-ECO-01), ventas, cheques (GAP-OPER-01) | Ver "Decisión del 16/12/2026" abajo | 🟢 marzo (AF-189) |
| IVA, retenciones, balance legal, facturación, carta de porte, LPG, ARCA | — | No se hace: queda para el sistema del contador. Solo "preparado para conectarse" (sección 17) | ⚪ no se copia |
| Normas CREA | Indicadores de producción y resultado (AF-127, AF-140) | Usar nombres de indicadores parecidos a los de CREA cuando se pueda | 🟢 después |
| Profesional en árbol | Invitar profesional (AF-093, AF-171) | Que el profesional elija su rama (agrónomo, veterinario, contador, otro) y cada una vea lo suyo | 🟡 enero (AF-188) |
| Bajar mis datos | Exportación parcial | Botón "Bajar mis datos" (planilla Excel para el contador o para llevarse los datos) | 🟢 marzo (AF-189) |
| Precio a la vista | Mi plan, Fundadores, matriz de cobro | Nada nuevo: es una ventaja frente a Albor | ✅ |

**Dónde gana Agro Fields:** todo en un solo lugar para el productor chico y mediano (producción, Mercado de campos, traslados, emergencias, territorio, exportación, especies como búfalos, peces y aves), botones grandes y precio claro.

**Decisión del 16/12/2026 (cambia la de noviembre "Agro Fields no hace contabilidad"):** Agro Fields tiene una **gestión contable liviana**, buena para el contador, sin ser un sistema contable grande:

- Entradas y salidas de plata (gastos y ventas) en un solo lugar, cada una con su comprobante.
- Lo que me deben y lo que debo (cuentas por cobrar y por pagar) con aviso de vencimiento, sobre la base de los cheques.
- Caja del mes: cuánto entró, cuánto salió y cuánto queda, en pesos y en dólares (sin convertir solo).
- Resultado por actividad (agricultura, ganadería, etc.).
- Cierre del mes: el contador lo marca como revisado y ya no se cambia (las correcciones van como registro nuevo).
- El contador entra como Profesional (rama "contador"): mira todo y deja notas, no carga.
- "Bajar mis datos" en Excel para pasarlo al sistema del contador.

**Lo que no se hace:** balance legal, libros de IVA, retenciones, facturación electrónica ni presentaciones a ARCA; quedan para el sistema del contador, porque cambian seguido y un error le cuesta plata al productor.

**Criterio:** no competir con Albor en contabilidad legal. Agro Fields ordena la plata del campo y la deja lista y revisada para el contador.


### 25.57. Apicultura: abejas en serio (pedido del usuario, 16/12/2026)

**Fuente:** pedido del usuario al revisar la competencia (16/12/2026). **Estado:** aprobado por el usuario el 16/12/2026; no es especificación técnica.

**Síntesis:** la versión mínima de apicultura (AF-184: apiarios, cantidad de colmenas y kilos de miel) se amplía para que le sirva de verdad al apicultor, y se une con la agricultura para cuidar a las abejas.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Apiarios, colmenas y cosecha de miel | AF-184 (versión mínima, sin programar) | Programarla sobre el núcleo productivo | 🟡 enero (AF-184) |
| Apiarios en el mapa | Ubicación del campo (AF-090), lugares | Marcar dónde está cada apiario y cuántas colmenas tiene | 🟡 enero si llegamos, si no marzo (AF-190) |
| Revisión de colmenas | Monitoreo (GAP-MON-01) | Estado de la colmena, reina, sanidad (por ejemplo, varroa) y alimentación | 🟡 enero si llegamos, si no marzo (AF-190) |
| Cosecha por apiario | AF-184 | Kilos y fecha por apiario, para ver cuál rinde más | 🟡 (AF-190) |
| Traslado de colmenas por la floración | Traslados (AF-089, colección movimientos) | Actividad "apicultura" en el traslado | 🟡 (AF-190) |
| Técnico apícola | Profesional en árbol (AF-188) | Rama "técnico apícola" | 🟡 enero (AF-188) |
| Aviso de fumigación cerca | Aplicación terrestre (GAP-APLI-01), ubicación de campos | Cuando un vecino carga una aplicación, el apicultor de la zona recibe un aviso | 🟢 marzo (AF-191) |

**Criterio:** Agro Fields avisa y conecta vecinos; no autoriza ni prohíbe aplicaciones (eso lo deciden las normas y los organismos de cada lugar). El aviso solo muestra la zona aproximada y la fecha, sin datos privados del vecino.

**Actualización del 18/12/2026:** la apicultura pasa a ser una puerta de entrada de Agro Fields, con plan propio (Pro Apícola). Ver 25.64.


### 25.58. Silobolsas: lo que vio el usuario sobre silobolsas inteligentes (Wiagro y otros, 16/12/2026)

**Fuente:** resumen de búsqueda que pasó el usuario el 16/12/2026 (Wiagro, INTA, notas de prensa; cifras a confirmar con la fuente antes de usarlas). **Estado:** aprobado por el usuario el 16/12/2026; no es especificación técnica ni acuerdo con Wiagro.

**Síntesis:** la silobolsa es un invento argentino muy usado. Hay sistemas con sensores (temperatura, humedad y CO₂ del grano, aviso de rotura). La silobolsa no seca el grano: si entra húmedo, se pierde. Una rotura deja entrar aire y agua. Al final de su vida útil, el plástico se puede reciclar.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Lista de silobolsas, revisiones, sacar grano | AF-132 (demo aprobada el 03/12/2026) | Programarla | 🔴/🟡 enero (AF-132) |
| Datos al armar la bolsa | AF-132 | Fecha de embolsado, grano, toneladas y humedad del grano al guardarlo (aviso si es alta) | 🟡 enero (AF-192) |
| Silobolsa en el mapa | Mapa del campo (AF-090), lotes | En qué lote está cada bolsa | 🟡 (AF-192) |
| Bolsa rota | Revisiones de AF-132 | Marca "rota" en rojo y tarea de arreglarla | 🟡 (AF-192) |
| Sensores (como Wiagro) | "Fuente del dato" (Monitoreo) | Que los datos del sensor entren solos como "fuente: sensor" | 🟢 después (AF-192) |
| Respaldo para seguro o crédito | Historial y evidencias | Mostrar el historial de revisiones al banco o la aseguradora, con permiso | 🟢 después (AF-192) |
| Bolsas usadas para reciclar | "Me sobra / necesito" (AF-185) | Sumar "silobolsas usadas" como ejemplo | 🟢 después (AF-185) |
| Valor de referencia de lo guardado | Precio de referencia manual (AF-140) | "Maíz en silobolsa: X toneladas × precio de referencia de hoy = valor orientativo", con fuente y fecha del precio, meses que lleva guardado y costo de guardarlo | 🟡 (AF-193) |

**Criterio del valor de referencia:** el usuario lo ve "algo especulativo", así que Agro Fields solo muestra la cuenta con un precio de referencia y su fuente y fecha, con la leyenda "valor orientativo, no es una oferta". **No dice cuándo vender ni si conviene esperar** (decisión ya tomada: Agro Fields informa y explica, no recomienda vender ni comprar). Sí puede avisar que el grano lleva muchos meses guardado o que la bolsa tiene problemas, porque eso es un riesgo de pérdida, no una opinión de mercado.

### 25.59. Vender mi miel: conectar apicultores con compradores (caso Naiman Foods, 16/12/2026)

**Fuente:** búsqueda pedida por el usuario el 16/12/2026 sobre Naiman Foods (Naiman S.A.), empresa familiar de Paraná (Entre Ríos) que desde 1994 compra, procesa y exporta miel y semillas a granel, sobre todo a Estados Unidos, Alemania y Colombia (datos de directorios de empresas y registros de comercio exterior; su página no cargó, confirmar antes de usarlos). **Estado:** aprobado por el usuario el 16/12/2026 ("dale"); no es especificación técnica ni acuerdo con Naiman. No se los contacta por ahora: eso se evalúa cuando la app ya tenga apicultores.

**Síntesis:** Naiman no compite con Agro Fields: es un comprador de miel. Muchos apicultores chicos le venden a un intermediario porque no saben quién compra. La idea es que el apicultor publique su miel en el Mercado y que los compradores y exportadores de miel la vean por zona y le escriban. Completa la apicultura del 25.57 (AF-184 y AF-190) con la parte de vender.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| El apicultor publica su miel | Mercado (AF-038, hoy de campos) | Tipo de aviso nuevo "Miel": cantidad de tambores, kilos, zona aproximada, cosecha (fecha) y si es orgánica | 🟢 marzo (AF-194) |
| Datos que mira el comprador | Cosecha por apiario (AF-190) | Color de la miel, humedad, floración (de qué flor es) y análisis de laboratorio si lo tiene (foto o PDF); los kilos salen solos de la cosecha cargada | 🟢 marzo (AF-194) |
| Los compradores ven las ofertas por zona | Mapa del Mercado, campanita del Mercado (AF-161) | Perfil "Comprador de miel" habilitado por el admin (como los brokers) y aviso en la campanita cuando aparece miel en su zona | 🟢 marzo (AF-194) |
| Hablar y arreglar | Contacto del Mercado | El comprador le escribe al apicultor desde la app; el trato lo cierran entre ellos | 🟢 marzo (AF-194) |
| Lista de compradores de miel | — | Lista de compradores y exportadores habilitados, para que el apicultor sepa a quién puede venderle | 🟢 después (AF-194) |
| Venta para exportar | Listo para exportar (AF-173), desglose de la venta (AF-133) | Ejemplo de miel a granel que se exporta | Ejemplo |
| Cuidar el Mercado | Denunciar este aviso (AF-187) | Que también sirva para los avisos de miel | 🟢 marzo (AF-187) |

**Criterio:** Agro Fields conecta, no compra ni vende miel, no fija el precio ni garantiza la calidad (los análisis los carga el apicultor y se muestran como suyos). El aviso muestra la zona aproximada, nunca dónde están los apiarios, para cuidar las colmenas. Los compradores entran habilitados por el admin. Primero se programa la apicultura (AF-184 en enero y AF-190); vender la miel va después, porque usa esos datos.

### 25.60. Siembra con semilla y ensayos (estado de WhatsApp de Octavio, 17/12/2026)

**Fuente:** estado de WhatsApp de Octavio que pasó el usuario el 17/12/2026: un tractor con sembradora sembrando maíz, con bolsas de semilla Advanta y la leyenda "AURA ADVANTA ECR 26/27". Lectura probable: "Aura" es el híbrido de maíz y "ECR" un ensayo comparativo de rendimiento de la campaña 2026/27 (a confirmar con Octavio). **Estado:** aprobado por el usuario el 17/12/2026 ("Si dale"); no es especificación técnica.

**Síntesis:** el productor quiere saber qué semilla sembró en cada lote y, si prueba varias, cuál rindió más. Revisado en el código el 17/12/2026: Agro Fields ya pide "Variedad o híbrido (opcional)" al crear el cultivo y en la siembra (con hectáreas y densidad), y calcula solo el rinde de cada cultivo con las cosechas (toneladas ÷ hectáreas cosechadas). Falta hacer más fácil la carga de la semilla (hoy es texto libre) y comparar varias semillas dentro de un mismo lote, porque el rinde se calcula por cultivo y no por semilla. Mientras tanto, un ensayo se puede cargar como un cultivo por cada semilla (por ejemplo, "Maíz Aura – franja 1").

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Qué semilla se sembró | ✅ "Variedad o híbrido (opcional)" al crear el cultivo y en la siembra, con densidad (texto libre) | Hacerla más fácil: botones grandes con las semillas que el productor ya cargó primero y la opción "No sé" en vez de "opcional" | 🟡 enero, dentro de la carga fácil (AF-195) |
| Ensayo en el lote | Lotes y mapa del campo (AF-090) | Marcar que en el lote se sembraron varias semillas en franjas: qué semilla, cuántas hectáreas o surcos de cada una | 🟢 marzo (AF-195) |
| Comparar el rinde | ✅ Rinde por cultivo calculado solo con las cosechas (25.21, AF-143); hoy se puede comparar cargando un cultivo por semilla | En la cosecha de un ensayo, anotar cuánto rindió cada franja y mostrar en palabras simples cuál rindió más, sin decirle qué comprar | 🟢 marzo (AF-195) |
| Lo que anduvo en la zona | Mi campo y mi zona (AF-178) | Con permiso de cada productor y sin nombres, mostrar qué semillas anduvieron mejor en la zona | Idea, sin fecha |

**Criterio:** Agro Fields registra y ordena lo que el productor siembra; no recomienda ni promociona marcas o híbridos, y no tiene acuerdos con semilleras. La semilla se anota tal como la carga el productor. Los datos de un productor nunca se muestran a otros sin su permiso; lo de la zona va siempre sin nombres. La primera parte entra en la carga fácil para que cargar la siembra siga siendo simple: la semilla es una pregunta más, con "No sé".

### 25.61. Idiomas y cobro: portugués primero, inglés después, y cobrar con Google Play (18/12/2026)

**Fuente:** charla del usuario con Claude el 18/12/2026. El usuario pensó en llevar la app al inglés como una puerta importante y en sumar publicidad; Claude propuso el portugués antes (Brasil, cercano y enorme en el campo) y el usuario aprobó el orden ("me gusta portugués si vos das el aval y después en inglés"). Sobre el cobro, Claude explicó que en la app de Android las suscripciones se cobran con Google Play y que Mercado Pago solo sirve fuera de la app; el usuario decidió: "si tenemos Google Play vayamos por ahí". **Estado:** aprobado por el usuario el 18/12/2026; no es especificación técnica.

**Síntesis:** el orden de los idiomas es español, portugués e inglés. El portugués abre Brasil, que está al lado y es enorme en el campo; el inglés abre Estados Unidos, Australia, Canadá e inversores de afuera, pero con mucha más competencia. Primero se traduce lo que es barato y trae gente (la ficha de Google Play y la página web) y después la app, que necesita ordenar sus textos en una base de idiomas. Las suscripciones (Pro y Business) se cobran con la facturación de Google Play dentro de la app de Android. Revisado el 18/12/2026 en la ayuda de Google Play: Argentina admite cuenta de comerciante, en dólares; la facturación alternativa (otros medios de pago dentro de la app) por ahora es solo para Estados Unidos, el Reino Unido y el Espacio Económico Europeo. Mercado Pago queda como opción para más adelante, fuera de la app de Android: la versión web y las empresas del plan Business.

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Primero el español | ✅ App en español; prueba cerrada aprobada el 17/12/2026 | Lanzamiento para todos | 🟡 enero |
| Portugués: ficha y web | Ficha de Google Play y página web en español (AF-156) | Ficha de Google Play y página web en portugués, para ver quién se interesa desde Brasil | 🟡 febrero (AF-048) |
| Portugués en la app | — (los textos están escritos en cada pantalla) | Base de idiomas: juntar los textos de la app en un solo lugar; después traducir al portugués | 🟢 marzo en adelante (AF-048) |
| Brasil no es solo traducir | Monedas ARS, USD, PYG y UYU (AF-049) | Real (R$), sus trámites de animales (no SENASA ni SNIG) y cobro de Google Play en reales | 🟢 cuando se abra Brasil (AF-049) |
| Inglés | — | Después del portugués; con la base de idiomas sale más rápido | 🟢 después (AF-048) |
| Cobrar las suscripciones | Planes y precios decididos el 16/12/2026; pantalla "Mi plan" | Suscripciones con la facturación de Google Play: Pro y Business, 1 mes de prueba gratis, 30% menos para los primeros 100; cuenta de comerciante en Play Console | 🟡 antes del lanzamiento para todos (AF-196) |
| Mercado Pago | — | Solo fuera de la app de Android: versión web y empresas del plan Business; o dentro de la app si Google habilita Argentina para pagos externos | Idea, sin fecha (AF-196) |
| Publicidad | — | Nada de avisos comunes (banners) por ahora; más adelante, solo "del campo para el campo", marcada como patrocinada; nunca en Emergencias ni en los datos del campo | Idea, sin fecha |

**Criterio:** primero que la app ande bien en español; los idiomas se suman de a uno, empezando por lo que no rompe pantallas. Dentro de la app de Android no se ofrece ningún otro medio de pago ni se manda a pagar por fuera, porque Google Play por ahora no lo permite en Argentina. Antes del primer cobro, ver con un contador la facturación y los impuestos. Si un día hay publicidad, hay que cambiar antes la declaración de anuncios en Play Console (hoy dice que la app no tiene anuncios).

### 25.62. Superficie útil del campo: limpia, renoval y monte (aviso de AgroMapa Argentina, 18/12/2026)

**Fuente:** aviso de AgroMapa Argentina que pasó el usuario el 18/12/2026: auditorías satelitales de coberturas y superficies útiles para compradores, productores y corredores inmobiliarios. Separan la superficie limpia real (suelo desnudo o labranza, pastizal o pastura limpia), el renoval o arbustal y el monte alto denso, y entregan un informe en PDF con el balance de hectáreas y un archivo KMZ para recorrer los límites en Google Earth desde el celular. Servicio remoto para todo el país, con la ubicación o el polígono KML del predio. **Estado:** aprobado por el usuario el 18/12/2026 ("dale"); no es especificación técnica.

**Síntesis:** en las publicaciones de campos las hectáreas limpias suelen ponerse "a ojo", y al medir aparecen diferencias entre potreros limpios, renoval y monte. Agro Fields no hace el análisis satelital (es un trabajo especializado), pero puede guardar y mostrar la superficie útil con su fuente: medida por satélite, medida por un profesional o informada por el dueño, siempre con la fecha. Así el comprador sabe cuánto vale cada dato, y el campo suma confianza en el Mercado. Se ordena junto con la comparación de la superficie dibujada con la de la escritura (AF-128).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Hectáreas útiles con fuente | Superficie del campo y lotes dibujados en el mapa; AF-128 superficie en el mapa vs. escritura (🟡 enero) | Dato "Superficie útil": limpia, renoval y monte, cada una con la fuente (satélite, profesional o informada por el dueño) y la fecha | 🟢 marzo (AF-197) |
| El informe y el KMZ | Documentos del campo y documentos a pedido del Mercado | Adjuntar el informe en PDF y el archivo KMZ o KML; abrirlo desde el celular para recorrer los límites | 🟢 marzo (AF-197) |
| En el aviso del Mercado | Ficha del aviso estilo portal (AF-172), documentos a pedido | Mostrar la superficie útil con su fuente ("Medida por satélite, fecha"), y "informada por el dueño" si no hay medición | 🟢 marzo (AF-197) |
| Renoval y monte no siempre se pueden limpiar | Documentos "Bosque nativo (OTBN)" y "Desmonte e historia del territorio" a pedido | Al mostrar renoval o monte, avisar que pueden estar protegidos por la Ley de Bosques y el OTBN de la provincia, y mostrar al lado qué dice el OTBN de esa zona si se conoce | 🟢 marzo (AF-197) |
| Servicios que miden | Profesionales invitados (AF-188) | Más adelante, empresas como AgroMapa como servicios recomendados, sin acuerdos ni comisiones hasta tener usuarios | Idea, sin fecha |

**Criterio:** Agro Fields muestra la superficie con su fuente y su fecha, y nunca presenta un dato informado como verificado. No dice "recuperable" sin el aviso del OTBN al lado: limpiar renoval o monte puede estar prohibido. No mide por satélite ni certifica superficies; los informes son de quien los hizo y se muestran como suyos. No contactar a AgroMapa ni a otras empresas hasta tener usuarios en el Mercado.

### 25.63. Cerdos: un año de récords con señales de alerta (posteo de Canal Rural, 18/12/2026) — DESCARTADO POR AHORA

**Decisión del 18/12/2026 (usuario):** "saquemos cerdos que no nos sirve". Motivo: según una nota de AgFeed, Agriness tiene alrededor del 95% del mercado de gestión porcina en Brasil y más del 70% en Argentina, y además en Brasil hay apps gratis del Estado (Embrapa: EcoPiggy, Custo Fácil). En China, EE.UU. y Australia el sector está en manos de grandes empresas integradas que ya usan sus propios programas. No es una puerta para Agro Fields. Lo de abajo queda como registro, **sin etapa**: se vuelve a evaluar solo si aparece un productor de cerdos entre los testers o los Fundadores.

**Fuente:** posteo de Canal Rural que pasó el usuario el 18/12/2026, con una entrevista a José Arrieta, asesor del sector porcino. Según el posteo, el sector cierra 2026 con máximos de producción y consumo (21,5 kilos de carne de cerdo por habitante al año), pero preocupan el crecimiento de las importaciones desde Brasil, el aumento de los costos y los precios de venta estancados. Claves para 2027: eficiencia productiva, sanidad y apertura de mercados internacionales ("No podemos depender únicamente del consumo interno"). **Estado:** aprobado por el usuario el 18/12/2026 ("si dale, pq creo que no hay muchas aplicaciones de eso"); no es especificación técnica.

**Síntesis:** revisado el 18/12/2026: sí existen programas para granjas porcinas (por ejemplo Porcitec y Agriness S2, este último con clientes en Argentina y Brasil), pero apuntan a granjas grandes; en un foro de Engormix un productor contó que, al decir que tenía 50 vientres, las empresas no le contestaban. Según el INTA, las pequeñas y medianas empresas porcinas concentran alrededor del 50% de las cerdas madres del país. El hueco para Agro Fields no es "no hay apps de cerdos", sino una app simple para el productor chico o mediano de cerdos, que además tenga su campo, sus vacas o sus cultivos en la misma app. Amplía AF-184 (versión mínima de cerdos).

| Aprendizaje del caso | Ya existe | Falta | Etapa |
|---|---|---|---|
| Las madres y los partos | Núcleo productivo de aves y peces (AF-110); versión mínima de cerdos como rodeo con categorías (AF-184) | Cerdas madres, servicios, partos, lechones nacidos vivos y destetados; el número que mira el porcino: lechones destetados por cerda por año | 🟢 después de marzo (AF-184) |
| El alimento | Gastos (AF-151), costo de alimentación (AF-140) | Alimento consumido y kilos producidos (conversión), en palabras simples | 🟢 después de marzo (AF-184) |
| La sanidad | Sanidad y vacunas del rodeo; RENSPA del campo | Plan sanitario del criadero, vacunas por categoría y avisos de lo que toca | 🟢 después de marzo (AF-184) |
| Costo por kilo | Economía del campo | Costo por kilo producido frente al precio de venta cargado por el productor | 🟢 después de marzo (AF-184) |
| Exportar | Listo para exportar (AF-173) | Ejemplo de carne de cerdo para exportar | Ejemplo |

**Criterio (original, reemplazado por la decisión del 18/12/2026):** primero ganadería y agricultura firmes (meta de marzo); los cerdos van después, salvo que aparezca un productor de cerdos entre los testers o los Fundadores, y entonces se adelantan (como se decidió el 11/12/2026 para AF-184). Agro Fields registra y ordena; no da consejos sanitarios ni de alimentación (eso es del veterinario o el asesor), y los valores de referencia son editables. Las cifras del sector son del posteo y pueden cambiar.

### 25.64. Apicultura como puerta de entrada: plan Pro Apícola (18/12/2026)

**Fuente:** búsqueda pedida por el usuario el 18/12/2026 sobre apps de apicultura en Brasil y Argentina. **Estado:** aprobado por el usuario el 18/12/2026 ("apuntaria a apicultura versión gratis y una versión paga", "10 dólares, y apuntaria hacer algo muy bueno"); no es especificación técnica.

**Síntesis:** a diferencia de los cerdos, en apicultura no hay una empresa que domine. En Brasil hay muchas apps chicas, casi todas proyectos de universidades (BeeCheck, Meu Apiário, Revise!), y una (Colmeia Viva) que avisa a los apicultores cuando un productor va a fumigar cerca. En Argentina hay más de 22.000 apicultores y cerca de 4 millones de colmenas en el RENAPA; un documento del Ministerio de Agricultura dice que los apicultores usan poco software y pide promover apps de gestión apícola. Lo que hay es chico (ApiCol) o necesita sensores caros (BeeVai, Córdoba). El SENASA tiene un aviso de pulverización por correo. Muchos apiarios están en zonas sin señal: Agro Fields ya funciona sin señal. Cifras de las fuentes, a confirmar antes de usarlas en publicidad.

**Plan y precio (decidido 18/12/2026):**

| Plan | Precio | Qué incluye |
|---|---|---|
| Esencial (gratis) | US$ 0 | Hasta 30 colmenas: apiarios, colmenas y revisión básica, sin señal |
| Pro Apícola | US$ 4,99 por mes o US$ 49 por año (antes US$ 10 y US$ 99) | Colmenas sin límite y todo lo de abajo |
| Pro Productor | US$ 15 por mes | Incluye la apicultura, para el que además tiene vacas o cultivos |

El pago anual existe porque el apicultor cobra cuando vende la miel, una o dos veces por año. Con el 30% de lanzamiento, Pro Apícola queda en unos US$ 3,49 por mes. El precio se bajó el 18/12/2026, al ver que Pasika cobra US$ 4,99 por mes sin límite de colmenas (25.67). Se cobra con Google Play (25.61).

**Lo que tiene que tener para ser "algo muy bueno":**

| Función | Ya existe | Falta | Etapa |
|---|---|---|---|
| Colmena por colmena, sin señal | Núcleo productivo (AF-110), guardado sin señal | Revisión rápida con botones grandes: reina, cría, reservas, fuerza, foto | 🟡 enero (AF-184, AF-190) |
| Sanidad | Monitoreo (GAP-MON-01) | Tratamientos (por ejemplo, varroa) con fecha y producto, y recordatorio del próximo | 🟡 (AF-190) |
| Mapa de apiarios y floración | Ubicación (AF-090) | Apiarios en el mapa, floración de la zona y tareas según la temporada | 🟡 (AF-190) |
| Aviso del vecino que fumiga | Aplicación terrestre (GAP-APLI-01) | Alerta al apicultor de la zona (lo que nos distingue) | 🟢 marzo (AF-191) |
| Cosecha y trazabilidad | AF-184 | Kilos por apiario, tambor y lote de la miel | 🟡 (AF-190) |
| Vender la miel | Mercado (AF-038) | Aviso de miel (25.59) | 🟢 marzo (AF-194) |
| Versión en portugués | Idiomas (25.61) | Para entrar a Brasil | 🟢 (AF-048, AF-049) |

**Criterio:** la apicultura se programa como una actividad más del mismo núcleo, no como una app aparte. Agro Fields registra y ordena; no da consejos sanitarios (eso es del técnico apícola) y no autoriza ni prohíbe aplicaciones. El mapa nunca muestra a otros dónde están los apiarios.

**Historia y trazabilidad de la colmena (agregado el 18/12/2026, verificado en fuentes oficiales):**

- **RENAPA** (Ministerio de Agricultura): según su página oficial, la inscripción es obligatoria y gratuita para quien tenga 5 colmenas o más, se hace en la provincia del domicilio del apicultor (no donde están las colmenas), dura 2 años y es indispensable para comercializar. Pide la ubicación GPS de los apiarios, la cantidad de colmenas y la sala de extracción. La página no dice que el número identifique cada cajón.
- **DT-e** (SENASA): ampara el movimiento de colmenas, núcleos, paquetes de abejas, celdas reales y reinas, con origen y destino (Resolución SENASA 278/2013); se emite por autogestión con el RENAPA y los apiarios registrados. Desde 2026 también se exige, de forma gradual, para llevar alzas melarias del apiario a la sala de extracción, y la sala cierra el DT-e (Sistema de Trazabilidad Apícola, SITA).
- **Tambores:** los tambores de miel llevan un rótulo de SENASA con código (Resolución SENASA E 5/2018); el origen es el apicultor y su sala de extracción.
- **Reinas:** las cabañas apícolas tienen su registro (Resolución SENASA 75/03). No hay pedigrí individual; el apicultor sabe de dónde compró la reina y cuándo la cambió.
- **Lo que no se confirmó:** el texto que trajo el usuario (resumen de una IA) decía que el número de RENAPA identifica cada cajón; las fuentes oficiales no lo dicen, así que no se usa.

| Lo que guarda Agro Fields | Dónde | Etapa |
|---|---|---|
| Número de RENAPA del apicultor y su vencimiento (aviso antes de que venza a los 2 años) | Perfil o campo | 🟡 (AF-190) |
| De dónde vino cada colmena: comprada (a quién), división propia (de cuál) o enjambre | Alta de colmenas (ya está la base: "Las compré / Las armé yo / Otro") | 🟡 enero (AF-184) |
| La reina: fecha de cambio, comprada a una cabaña (cuál) o criada por la colmena, raza si se sabe | Revisión de la colmena | 🟡 (AF-190) |
| Número del DT-e en cada mudanza de colmenas y en cada envío de alzas a la sala | Traslados | 🟡 (AF-190) |
| Cosecha por apiario, sala de extracción, tambores con su código y de qué apiarios salió la miel | Cosecha y Vender mi miel | 🟡 / 🟢 marzo (AF-190, AF-194) |

**Criterio de trazabilidad:** Agro Fields **no emite** el DT-e ni inscribe en el RENAPA (eso se hace en SENASA y en el Ministerio); guarda los números y las fechas para que el apicultor tenga toda la historia junta y la pueda mostrar al acopiador o al exportador. No dice qué es obligatorio sin la fuente y la fecha.

### 25.65. Competencia en apicultura: ApiDatos y su asistente de WhatsApp (18/12/2026)

**Fuente:** aviso de ApiDatos que pasó el usuario el 18/12/2026: "¿Y si tu apiario pudiera hablar?". Con un asistente de WhatsApp se pregunta qué pasó en un apiario, se consultan datos y registros, se registran visitas y tratamientos, se ve la producción y se ordenan gastos y movimientos ("Vos lo escribís, nosotros lo anotamos"). Se buscó el 18/12/2026 y no apareció su página ni su app: no se sabe de dónde es, cuánto cobra ni cuántos usuarios tiene (por el lenguaje del aviso parece argentina; a confirmar). **Estado:** anotado por pedido del usuario el 18/12/2026 ("dale anotalo"); no es especificación técnica.

**Síntesis:** confirma que la apicultura es un mercado que vale la pena (25.64) y que ya hay quien apunta al apicultor argentino. Su fuerte es anotar por WhatsApp, la misma idea que ARGRO.ai con la ganadería (25.39, AF-176 "anotar con la voz"). Afuera también hay apps apícolas con suscripción (por ejemplo, Beekeeper App y ApiManager).

| Aprendizaje del caso | Ya existe en Agro Fields | Falta | Etapa |
|---|---|---|---|
| Productor y apicultor en la misma app | Campos, aplicación terrestre (GAP-APLI-01) | Aviso de "el vecino va a fumigar" y apiario en campo ajeno | 🟢 marzo (AF-191) |
| Cada colmena con su número | Colmenas numeradas ("MONTE-01"), rama apicultura, 18/12/2026 | Etiqueta con QR y revisión por colmena | 🟡 (AF-190, 2b y 2c) |
| Anotar sin señal en el apiario | Guardado sin señal (GAP-OFF) | — | Ya está |
| Del apiario al tambor | Cosecha, traslados | RENAPA, DT-e, tambores (25.64) y vender la miel (AF-194) | 🟡 / 🟢 marzo |
| Anotar hablando o escribiendo, como en WhatsApp ("MONTE-07 tratamiento varroa") | AF-176 (anotar con la voz) | Empezar a usarlo por la apicultura | 🟢 después de marzo (AF-198) |

**Criterio:** no copiar el canal (WhatsApp) ahora; lo que nos distingue es el campo completo, el vecino y el apicultor juntos, sin señal y con trazabilidad. Anotar hablando queda para después de marzo, primero en apicultura. No se dicen cosas de ApiDatos que no estén confirmadas.

**Actualización del 21/12/2026 (página apidatos.app, vista el 20/12/2026; no se probó la app):** ahora sí se encontró su página, y reemplaza lo que arriba figura como desconocido. Origen: otro aviso que pasó el usuario, sobre recordatorios por WhatsApp para no olvidarse de nada al salir al apiario.

| Tema | Lo que dice su página |
|---|---|
| Quiénes son | App argentina solo para apicultura, de Rauch (Buenos Aires), desde 2021; dice tener más de 1.000 apicultores |
| Gratis | Apiarios, colmenas, revisiones, cosechas, finanzas y uso sin señal |
| Pago | Asistente y recordatorios por WhatsApp, informes, stock y equipo, desde $9.900 por mes |
| QR | Solo se vio un lector de códigos para tambores; falta confirmar si tienen QR por colmena |

- **Qué aprendemos:** lo básico de las colmenas también tiene que ser gratis en Agro Fields; Pro Apícola tiene que cobrar por algo distinto.
- **En qué nos diferenciamos:** todo el campo en una sola app, aviso de fumigación cerca (AF-191), Vender mi miel (AF-194) y QR propio por colmena (esto último, a confirmar).
- **Qué no hacemos por ahora:** mensajes automáticos por WhatsApp, por el costo de cada mensaje.
- **Qué sumamos:** recordatorios con la campanita del celular y la lista "Qué llevar al apiario" (AF-203).
- **A revisar:** probar su versión gratis.

### 25.66. Sala de extracción de miel y residuos para el ganado (nota de El Monterizo, San Rafael, 18/12/2026)

**Fuente:** nota de El Monterizo que pasó el usuario el 18/12/2026 sobre la Sala Municipal de Extracción de Miel de San Rafael (Mendoza). Según la nota: en los primeros dos días de la temporada 2026-2027 procesó cerca de 3 toneladas (dato del municipio); el apicultor pide turno, lleva las alzas a la sala y se va con la miel, la cera y los materiales; desde la temporada pasada los productores grandes pagan una tarifa reducida y los chicos extraen gratis; horario habitual de 7 a 13, más largo en cosecha; hay un proyecto con la UTN para que los residuos de la extracción sirvan de suplemento proteico para el ganado. La nota no habla de habilitación, trazabilidad ni venta. **Estado:** aprobado por el usuario el 18/12/2026 ("dale"); no es especificación técnica ni acuerdo con el municipio.

**Síntesis:** la sala de extracción es el paso que une el apiario con el tambor (25.64). Hay salas municipales y de cooperativas, a veces gratis para el chico, que muchos no conocen. Y el residuo de la extracción le puede servir al ganadero: apicultor y ganadero están en la misma app.

| Aprendizaje del caso | Ya existe en Agro Fields | Falta | Etapa |
|---|---|---|---|
| "Llevé alzas a la sala" | Colmenas y apiarios (rama apicultura), cosecha | Paso apiario → sala de extracción → kilos de miel y de cera, con el número del DT-e de las alzas | 🟡 (AF-199, con AF-190) |
| Salas de extracción por zona | Mapa, servicios recomendados (25.62) | Listado de salas (municipal, cooperativa o privada) con zona, horario y si es gratis para el chico, cargado con fuente | 🟢 marzo (AF-199) |
| Pedir turno en la sala | — | Pedido de turno desde la app (solo si la sala lo acepta) | 🟢 después (AF-199) |
| Residuos de la extracción para el ganado | "Me sobra / necesito" (AF-185) | Sumar "residuos de extracción de miel" como ejemplo, entre apicultor y ganadero | 🟢 después (AF-185) |
| Publicidad en San Rafael | Caso granizo (25.48), página web | "Del apiario a la sala, todo anotado" para los apicultores de la zona | Publicidad |

**Criterio:** Agro Fields no administra salas ni da turnos por su cuenta; muestra lo que la sala informa, con fuente y fecha. El uso del residuo como suplemento es un proyecto: la app no dice que sirva ni cómo darlo (eso es del veterinario o el nutricionista).

### 25.67. Comparación con otras apps apícolas (18/12/2026)

**Fuente:** texto comparativo que pasó el usuario el 18/12/2026, corregido con las páginas de cada app (revisadas ese día; solo se leyó lo público, no se probaron las apps). **Estado:** aprobado por el usuario el 18/12/2026; no es especificación técnica. Es un documento interno: en la web no se nombra a la competencia.

| App | Lo confirmado en su página | Corrección al texto original |
|---|---|---|
| HiveTracks | App móvil gratuita; para apicultores y para empresas que miden biodiversidad | La página no dice para cuántas colmenas es |
| ColmenaPro | iPhone, iPad y Android; costos guardados en el teléfono; calcula el costo por kilo de miel; español y portugués | Tiene el costo por kilo, que a nosotros nos falta |
| Apiary Book | Identifica colmenas con QR y NFC; exporta a PDF y CSV | También está en iPhone, no solo en Android |
| Pasika | Dictado por voz con IA; funciona sin conexión; gratis hasta 10 colmenas, US$ 1,99 por mes hasta 50 y US$ 4,99 por mes sin límite; web en prueba | Trabajar sin señal no es exclusivo de Agro Fields |
| BeeGuard | 36 € por año sin IVA; visitas, trashumancia y cosechas | Se puede usar sin sensores |

**Síntesis:** en las páginas revisadas, estas apps hablan solo de abejas. Lo que distingue a Agro Fields es tener el campo completo: colmenas, animales y cultivos juntos. En funciones solo apícolas, varias nos llevan ventaja.

| Aprendizaje del caso | Ya existe en Agro Fields | Falta | Etapa |
|---|---|---|---|
| Gastos de las colmenas | Economía (GAP-ECO-01); Apicultura agregada a los gastos el 18/12/2026 | Probar y subir las reglas de Firestore | 🟡 enero |
| Cuánto cuesta el kilo de miel | Gastos por actividad y cosecha de miel (AF-199) | Dividir los gastos de Apicultura por los kilos cosechados en el mismo período | 🟡 (AF-200) |
| Campo mixto sin confusión | Producción pregunta con qué vas a trabajar; cada actividad ve lo suyo (código del 18/12/2026, falta probar) | Prueba con alguien que no conozca la app | 🟡 enero |
| Anotar hablando | — | Sobre AF-198 | 🟢 después de marzo |
| App de iPhone | Se entra por el navegador | App en la tienda de Apple | Después de publicar en Google Play (AF-058) |
| Precio | Pro Apícola US$ 4,99 por mes o US$ 49 por año, gratis hasta 30 colmenas (25.64) | Igualado al de Pasika (US$ 4,99 sin límite). Ver si sube para los clientes nuevos cuando esté el costo del kilo de miel (AF-200) | Decidido 18/12/2026 |

**Criterio:** no prometer lo que no está: hoy no hay app de iPhone, ni márgenes, ni apicultores grandes probándola. Frase para la web: "Tus colmenas, tus animales y tus cultivos en una sola app. Anotás sin señal y no necesitás comprar sensores."

### 25.68. Orden de apicultura, monitoreo de varroa y página para apicultores (18/12/2026)

**Fuente:** texto sobre apps apícolas que pasó el usuario el 18/12/2026 y recomendaciones del SENASA para la varroosis (folletos de 2010 y 2022 en argentina.gob.ar). Lo que el texto dice de APiLOG, Combwell y ApiaryHub no se comprobó. **Estado:** aprobado por el usuario el 18/12/2026 ("si los 4 puntos, iPhone para cuando sale"); no es especificación técnica.

**Síntesis:** hoy se anota lo que se ve en la colmena y el tratamiento, pero no se mide si el tratamiento funcionó. La prueba del frasco lo resuelve con una cuenta simple: varroas contadas ÷ abejas de la muestra × 100.

| Orden | Qué | Ya existe en Agro Fields | Falta | Matriz |
|---|---|---|---|---|
| 1 | Probar lo hecho | Campo mixto con apicultura, colmenas, notas, cosecha y gastos (código del 18/12/2026) | Prueba del usuario y de un apicultor | AF-190 |
| 2 | Prueba del frasco | Ficha de cada colmena con QR; tratamiento | Varroas contadas, abejas de la muestra (300 ya puestas), porcentaje, antes y después del tratamiento | AF-201 |
| 3 | Página para apicultores | Sección de apicultura en la web | Página propia (agrofields.com.ar/apicultura) para los grupos de Facebook, cuando el dominio esté conectado | AF-202 |
| 4 | Costo del kilo de miel | Gastos de Apicultura y cosecha | Cruzar los dos datos | AF-200 |

**Referencias del SENASA:** muestra de unas 300 abejas por colmena; en apiarios de más de 60 colmenas, revisar el 10%, y en los de menos, 6 colmenas; después del tratamiento, menos de 1% se considera bajo control, y con más de 1% hay que evaluar si corresponde otro tratamiento.

**Para después:** anotar hablando (AF-198), sensores e iPhone.

**Criterio:** la app muestra el porcentaje con la fuente y la fecha de la referencia; no diagnostica, no receta ni nombra productos. En la web no se promete iPhone hasta tenerlo.

### 25.69. Revisión de la colmena con el QR y qué llevar al apiario (21/12/2026)

**Fuente:** charlas del usuario con Claude del 20/12/2026, a partir de Virgilio (25.27) y del aviso de ApiDatos (25.65). **Estado:** aprobado por el usuario; no es especificación técnica.

**Síntesis:** el apicultor abre la colmena y la ve floja; escanea el QR y toca "Débil"; la app le ofrece un recordatorio para volver y una lista de qué llevar. Los días los elige él.

| Paso | Ya existe en Agro Fields (rama apicultura, 18/12/2026) | Falta | Matriz |
|---|---|---|---|
| Observar | Ficha de cada colmena, que se abre con el QR | Probarla en el teléfono | AF-190 |
| Anotar | Botones: reina vista / sin reina, fuerte / débil, buena / poca reserva, le di alimento; un renglón libre e historia | Primera pregunta de un toque: "Bien", "Floja" o "La veo enferma", sin repetir lo que ya está en "Fuerte" y "Débil" | AF-190 |
| Decidir a tiempo | — | Si marcó "Floja" o "La veo enferma", ofrecer un recordatorio para volver | AF-203 |
| Salir preparado | — | Lista "Qué llevar al apiario" para tildar: ahumador, alzas, cera, alimento | AF-203 |

**Criterio:** "La veo enferma" es lo que vio el apicultor, no un diagnóstico; la app no dice qué enfermedad es ni qué tratamiento usar. El recordatorio se ofrece, no se impone.

### 25.70. Ficha de la reina (21/12/2026)

**Fuente:** publicación del programa de pasantías de la cabaña Reinas Malka y publicación de CAMPOBELO sobre reinas Buckfast, que pasó el usuario el 20 y 21/12/2026. **Estado:** aprobado por el usuario; no es especificación técnica.

**Síntesis:** las reinas se compran en una cabaña o las cría el propio apicultor. El DT-e muestra el origen y el destino del traslado (25.64); no se encontró una norma que obligue a seguir a cada reina una vez que está en la colmena. Ahí ayuda Agro Fields: qué reina tiene cada colmena, de dónde vino y cómo rinde. La ficha se abre con el QR de la colmena. La genética no se demuestra con la etiqueta, sino con resultados medidos en el propio apiario.

| Dato | Detalle | Etapa |
|---|---|---|
| Origen (obligatorio) | Comprada, criada por el apicultor o nacida sola en la colmena | 🟡 enero si llega |
| Fecha en que se puso (obligatorio) | Día, o mes y año si no se acuerda | 🟡 enero si llega |
| Datos opcionales | Cabaña, número de DT-e, línea (por ejemplo, Buckfast), nacimiento, reina madre y color de la marca | 🟡 enero si llega |
| Cómo se fecundó (opcional) | A campo abierto, en zona controlada, por inseminación o "no sé" | 🟡 enero si llega |
| ¿Vino virgen o fecundada? (opcional, solo si se compró) | Virgen, Fecundada o "No sé". Si es virgen, la app ofrece un recordatorio: "¿Ya viste huevos?". A los cuántos días lo define un apicultor antes de programarlo | 🟡 enero si llega |
| Tipo de abeja (opcional) | Botones: Italiana, Carniola, Buckfast, Híbrida y "No sé". Es lo mismo que la línea: se pregunta una sola vez | 🟡 enero si llega |
| Puntaje en cada revisión | Un toque para mansedumbre, ganas de enjambrar y postura | 🟡 enero si llega |
| Cambio de reina | Empieza una ficha nueva; la anterior queda en la historia de la colmena | 🟡 enero si llega |
| Prueba de higiene | Qué porcentaje de la cría muerta limpian las abejas | 🟢 marzo, Pro Apícola |
| Comparar reinas | Miel, mansedumbre y varroa, entre colmenas del mismo apiario; sirve con una temporada de datos | 🟢 marzo, Pro Apícola |

**Criterio:** la línea figura como "declarada por el productor", salvo que haya un papel de la cabaña. La publicación de CAMPOBELO es también publicidad y atribuye al INTA un porcentaje que no se verificó: no se usa sin la fuente. Los resultados de las reinas son del apicultor y solo se comparten con una cabaña si él lo autoriza.

**Actualización (21/12/2026):** "virgen o fecundada" y "tipo de abeja" se sumaron a partir de un aviso de venta de reinas vírgenes de Córdoba que pasó el usuario; aprobado por él ("si si"). Los tipos de la lista se revisan con un criador antes de programar.

**Para validar:** visita tentativa a Reinas Malka el 22/01/2027, cuando el número de colmena y el QR anden en el teléfono. Preguntas: qué datos anotan de cada reina, qué les preguntan los clientes después de comprar y si les serviría que cada reina vendida salga con su QR.

### 25.71. Cuadros, cera y servicios para apicultores (aviso de Recuperadora Chivilcoy, 21/12/2026)

**Fuente:** aviso publicitario de Recuperadora Chivilcoy (Chivilcoy, Buenos Aires) que pasó el usuario el 21/12/2026: lavado e higiene de cuadros y fundido de cera para apicultores. Es publicidad; no se verificó el servicio. **Estado:** aprobado por el usuario el 21/12/2026 ("si agregalo pq nos va a servir"); no es especificación técnica.

**Síntesis:** el apicultor manda cuadros a lavar y cera a fundir. Hoy ese trabajo queda en la memoria o en un papel: cuánto llevó, cuánto le devolvieron y cuánto le cobraron. Además, tiene que averiguar solo quién hace cada trabajo cerca.

| Idea | Ya existe en Agro Fields | Falta | Etapa |
|---|---|---|---|
| Cuadros y cera | Gastos de Apicultura (18/12/2026, falta probar); kilos de cera previstos en la sala de extracción (AF-199) | Anotar en una sola pantalla: qué llevé (cuadros o kilos de cera), a quién, qué me devolvieron y cuánto me cobró. Si se vende la cera, anotar el ingreso | 🟢 después (AF-205) |
| Servicios para apicultores | Listado de salas de extracción previsto (AF-199) | Lista por zona de quién lava cuadros, funde cera, extrae miel o vende reinas, con fuente y fecha | 🟢 después (AF-206) |

**Criterio:** primero los testers y lo que ya está hecho de apicultura. Un servicio entra en la lista solo si acepta figurar; Agro Fields no lo recomienda ni garantiza su trabajo. Si más adelante alguno paga por aparecer, se marca como publicidad.

### 25.72. Campo mixto con abejas: ganadería, agricultura y flores (consulta del usuario, 21/12/2026)

**Fuente:** búsqueda web del 21/12/2026 pedida por el usuario; las fuentes están al final. **Estado:** aprobado por el usuario el 21/12/2026 ("si es eficiente hacelo"); no es especificación técnica. Matriz AF-207.

**Síntesis:** las abejas viven de las flores, y muchas de esas flores ya están cargadas en la app: son las pasturas del ganadero (alfalfa, tréboles, lotus) y los cultivos del agricultor (girasol, colza). Por eso el campo mixto es lo que mejor distingue a Agro Fields (25.67): el dato se carga una vez y le sirve a las dos actividades.

| Qué se encontró | Para qué sirve en la app |
|---|---|
| Alfalfa, tréboles, lotus, girasol y colza están entre los cultivos que usan las abejas; también árboles como eucalipto y acacia, y flores silvestres como cardo y flor amarilla | Saber qué lotes dan flores sin preguntarle nada nuevo al productor |
| En el sur de Buenos Aires: en noviembre suele haber pocas flores y puede hacer falta alimentar; la entrada fuerte de néctar empieza en la primera quincena de diciembre; la flor amarilla puede dar otra en marzo y abril, según las lluvias | Las fechas cambian por zona: que el productor marque cuándo florece, no que la app lo adivine |
| Ganadería con monte: un modelo de 193 ha con 40 vientres y 100 colmenas sacaba el 62% del ingreso neto de la ganadería y el 38% de las abejas | Mostrar cada actividad por separado y el total del campo |
| Carinata (INTA Rafaela): 2.427,9 kg/ha con polinizadores contra 1.538,8 kg/ha con autopolinización | Ejemplo de que al agricultor también le conviene tener colmenas cerca. Un solo ensayo: no prometer ese aumento |
| Soja (INTA Marcos Juárez): las colmenas aumentaron las visitas a las flores dentro de unos 150 metros | La distancia entre el apiario y el lote importa: usar el mapa |

**Pasos, de lo más simple a lo más completo (1 a 3: 🟡 después de probar apicultura; 4: 🟢 después):**

| Paso | Cómo lo ve el productor | Se apoya en |
|---|---|---|
| 1. "¿Está en flor?" | Un botón en el lote o potrero: Sí / No. Sin fechas ni nombres difíciles | Lotes y cultivos ya cargados |
| 2. Flores para tus abejas | En el apiario aparece solo: "En flor en tu campo: girasol, Lote 3" | Paso 1 y AF-190 |
| 3. Cuidado con la fumigación | Al cargar una aplicación en un campo que tiene colmenas propias: "Tenés colmenas en este campo. ¿Le avisaste al que las cuida?" | GAP-APLI-01; es la versión simple de AF-191, sin datos de vecinos |
| 4. Flores fuera de los lotes | Anotar monte, eucaliptos o cardos cerca del apiario | AF-190 (floración de la zona) |

**Criterio de sencillez:** el que no tiene abejas no ve nada de esto, y el que tiene solo abejas no ve lotes ni rodeos si no los usa. Una sola pregunta por vez, con palabras del campo. La app muestra lo que el productor marcó; no dice cuánta miel va a sacar ni cuántas colmenas poner.

**Para preguntarle a un apicultor antes de programar:** qué flores mira primero para mover las colmenas, a qué distancia del apiario le interesan, cómo separa las colmenas de los animales y quién le avisa hoy cuando van a fumigar.

**Fuentes consultadas (21/12/2026):**
- Producción Apícola en el Sur de la Provincia de Buenos Aires, guía en argentina.gob.ar: https://www.argentina.gob.ar/sites/default/files/guia_apicultura.pdf
- Instalación del apiario, Unidad Integrada Balcarce (UNMdP-INTA), 2025 (solo extracto): https://agrarias.campus.mdp.edu.ar/pluginfile.php/122/course/section/260/instalacion%20del%20apiario%20%202025.pdf
- Apicultura integrada a la ganadería bovina bajo monte, Voces y Ecos Nº 42 (solo extracto; los montos son de otra época, usar solo los porcentajes): https://core.ac.uk/download/427482527.pdf
- Ensayo de carinata del INTA Rafaela, Infocampo: https://www.infocampo.com.ar/?p=598549
- Informe de polinización en soja, INTA Marcos Juárez, campaña 2023-2024 (solo extracto): https://agrarias.campus.mdp.edu.ar/pluginfile.php/122/course/section/261/InformeTecnico_POLINIZACIONSOJA_Cavigliasso2023-24%5B1%5D.pdf

### 25.73. Colmena sin reina: obreras ponedoras (publicación de CAMPOBELO, 21/12/2026)

**Fuente:** publicación de CAMPOBELO sobre los zánganos de obreras ponedoras, que pasó el usuario el 21/12/2026. También es publicidad de sus libros. No se comprobaron los libros que cita, y los autores de dos de ellos parecen mal puestos: no citarlos. **Estado:** aprobado por el usuario el 21/12/2026 ("si es eficiente hacelo"); no es especificación técnica.

**Síntesis:** cuando una colmena pasa un tiempo sin reina, algunas obreras empiezan a poner huevos. De esos huevos, sin fecundar, nacen zánganos y no obreras, y la colmena se va apagando. Esos zánganos pueden servir para fecundar, pero para la app lo importante es otra cosa: que el apicultor anote a tiempo lo que ve.

| Dato | Ya existe en Agro Fields (rama apicultura) | Falta | Matriz |
|---|---|---|---|
| Señales de colmena sin reina | Botones "Reina vista" y "Sin reina" | Al tocar "Sin reina", una sola pregunta optativa, "¿Viste algo de esto?": varios huevos por celda, puesta desordenada, zánganos en celdas chicas | AF-190 |
| Volver a tiempo | — | Ofrecer el recordatorio para volver a esa colmena | AF-203 |
| De dónde vienen los zánganos | — | Solo para quien cría reinas: anotar la línea de las colmenas que dan zánganos | AF-204, 🟢 marzo, Pro Apícola |

**Criterio:** la app anota lo que vio el apicultor; no afirma que la colmena esté huérfana ni dice qué hacer con ella.

### 25.74. Celdas reales en la revisión de la colmena (21/12/2026)

**Fuente:** título de una publicación apícola que pasó el usuario el 21/12/2026 (llegó sin el texto completo) y conocimiento general de apicultura, a confirmar con un apicultor. **Estado:** aprobado por el usuario el 21/12/2026 ("dale"); no es especificación técnica.

**Síntesis:** las celdas reales son las celdas donde se crían reinas nuevas. Pueden aparecer porque la colmena se prepara para dividirse (enjambrazón), porque cambia una reina vieja o floja (reemplazo) o porque la perdió de golpe (emergencia). La cantidad y el lugar en el panal orientan, pero no siempre alcanza para distinguirlas.

| Dato | Ya existe en Agro Fields (rama apicultura) | Falta | Matriz |
|---|---|---|---|
| Vi celdas reales | Ficha de la colmena con botones y renglón libre | Botón "Vi celdas reales", con foto optativa | AF-190 |
| Volver a tiempo | — | Ofrecer el recordatorio para volver | AF-203 |

**Criterio:** no se le pide al apicultor que diga de qué tipo son. La app no lo deduce de la foto ni dice qué hacer.

### 25.75. Mercado mundial de la apicultura (21/12/2026)

**Fuente:** texto con cifras que pasó el usuario el 21/12/2026; cita a la FAO, el RENAPA y asociaciones de apicultores. **Las cifras NO se verificaron: no usarlas en la web ni con inversores sin buscar antes la fuente original.** **Estado:** aprobado por el usuario el 21/12/2026; no es especificación técnica.

**Decisión del usuario (21/12/2026):** apuntar a todos los mercados, "porque es grande".

| País o región | Apicultores | Colmenas | Colmenas por apicultor (promedio) |
|---|---|---|---|
| Argentina | 22.330 | 4,2 millones | unas 188 |
| Nueva Zelanda | 6.735 | 684.046 | unas 102 |
| Turquía | 104.709 | más de 6 millones | unas 57 |
| Unión Europea | unos 600.000 | 16 millones | unas 27 |
| Alemania | 137.223 | 929.065 | unas 7 |
| Estados Unidos | más de 125.000 | sin dato en el texto | — |
| Mundo | sin censo único | 101,7 millones (2024) | — |

**Qué nos dice:** donde el promedio supera las 30 colmenas gratis (25.64), hay más gente que podría pagar Pro Apícola. Donde predominan los aficionados, como Alemania, hay muchos usuarios posibles pero casi todos en la versión gratis. El promedio esconde diferencias: hay muchos chicos y pocos muy grandes.

**Cómo llegar a todos, por etapas (propuesta):**

| Etapa | Mercado | Qué hace falta |
|---|---|---|
| 1 | Argentina, Uruguay y Paraguay | Terminar la prueba cerrada y publicar en Google Play |
| 2 | Resto de América de habla hispana | Revisar palabras apícolas, moneda y registros de cada país |
| 3 | Brasil | Portugués (AF-048 y AF-049; 25.61) |
| 4 | Estados Unidos, Europa, Nueva Zelanda y otros | Inglés, reglas de datos personales de cada lugar, estaciones del hemisferio norte y app de iPhone (AF-058) |

**Criterio para no cerrarse puertas desde ahora:** textos listos para traducir, moneda por campo, medidas y fechas según el país, y estaciones según el hemisferio. RENAPA, SENASA y DT-e son de Argentina: que aparezcan solo en campos de Argentina.

### 25.76. Revisar la colmena tocando el dibujo (21/12/2026)

**Fuente:** publicidad de unas fichas visuales para apicultores, que pasó el usuario el 21/12/2026. No se compraron ni se leyeron las fichas. **Estado:** aprobado por el usuario el 21/12/2026 ("dalee"); no es especificación técnica. Matriz AF-208.

**Síntesis:** para quien no usa mucho la tecnología, tocar un dibujo es más fácil que llenar un formulario. En la ficha de la colmena aparece un dibujo simple de la caja; se toca la parte que se revisó y se contesta una sola pregunta.

| Parte | Pregunta | Respuestas |
|---|---|---|
| Piquera (la entrada) | ¿Entran y salen abejas? | Mucho / Poco / Nada |
| Cámara de cría (caja de abajo) | ¿Viste la reina o huevos? | Sí / No / No sé |
| Reservas | ¿Tienen comida? | Bien / Poca / Nada |
| Alza melaria (caja de arriba) | ¿Cómo está de miel? | Llena / A medias / Vacía |

**Se apoya en lo que ya está:** ficha de la colmena y sus botones (AF-190), colmena sin reina (25.73), celdas reales (25.74) y recordatorio para volver (AF-203).

**Criterio:** el dibujo se hace propio; no se copia el de la publicidad. No reemplaza los botones actuales hasta comprobar con apicultores que se entiende mejor. Antes de programarlo, que un apicultor mire las cuatro preguntas.

### 25.77. Larvas en la entrada: ¿es normal? (publicación de CAMPOBELO, 21/12/2026)

**Fuente:** publicación de CAMPOBELO que pasó el usuario el 21/12/2026; también es publicidad de sus libros. No se verificó con otra fuente. **Estado:** aprobado por el usuario el 21/12/2026 ("dalee"); no es especificación técnica. Sin AF nuevo: amplía AF-190 y AF-208.

**Síntesis:** según la publicación, que las abejas saquen algunas larvas puede ser limpieza normal; si son muchas o pasa varios días seguidos, hay que abrir la colmena y revisar. Esos signos orientan, pero no alcanzan para confirmar una enfermedad.

| "¿Viste larvas o abejas muertas en la entrada?" | Qué muestra la app (a revisar por un veterinario o técnico apícola) |
|---|---|
| Ninguna | "Bien." |
| Algunas | "Puede ser limpieza normal. Volvé a mirar en unos días." Ofrece recordatorio (AF-203) |
| Muchas, o varios días seguidos | "Abrí la colmena y revisá la cría. No pases cuadros a otras colmenas hasta saber qué es." Foto con fecha y opción de avisar al veterinario o técnico invitado (AF-188) |

**Criterio:** la app avisa; no diagnostica, no nombra una enfermedad y no recomienda remedios. **No programar estos textos sin que los revise un veterinario o técnico apícola.**

### 25.78. Papeles del apicultor (afiche de Alapucha Apícola, 21/12/2026)

**Fuente:** afiche que pasó el usuario el 21/12/2026. Se comprobó en páginas oficiales que existen la Ley nacional 20.876, la Ley 8.314 y el Decreto 4.248/91 de la Provincia de Buenos Aires. Del decreto se leyó un resumen automático, no el texto completo. **Estado:** aprobado por el usuario el 21/12/2026 ("dalee"); no es especificación técnica. Matriz AF-209.

**Síntesis:** que el apicultor tenga a mano su número de registro y un recordatorio corto de las reglas de su provincia.

| Qué dice el Decreto 4.248/91 (Buenos Aires), a confirmar con el texto completo | Artículo |
|---|---|
| Inscripción en un registro provincial, que da un número; ese número y la marca identifican el material | 3 |
| Declaración jurada con marca, cantidad de colmenas y ubicación | 4 |
| Apicultura migratoria: no a menos de 3 km de un centro apícola permanente (la autoridad puede cambiar esa distancia) | 1 e |
| No instalar colmenas en zonas urbanas o muy pobladas si pueden molestar a terceros | 1 g |
| Traslado: carnet que acredita la posesión, y colmenas tapadas con malla | 11 y 13 |

**Criterio:** las reglas cambian según la provincia y el país: mostrar solo las del lugar del campo, con fuente y fecha. La app recuerda; no dice que alguien está en regla ni reemplaza el trámite. Lo revisa un abogado o técnico antes de publicarlo. El número de RENAPA ya está previsto en AF-190: no pedirlo dos veces.

**Fuentes consultadas (21/12/2026):**
- Ley 20.876: https://www.argentina.gob.ar/normativa/nacional/norma-196956/texto
- Ley 8.314: https://normas.gba.gob.ar/documentos/7NZYKhk7.html
- Decreto 4.248/91: https://normas.gba.gob.ar/documentos/6G4Zpmf5.html

### 25.79. "Encontré un enjambre" (afiche de Alapucha Apícola, 21/12/2026)

**Fuente:** el mismo afiche de la sección 25.78, de un servicio de rescate y reubicación de abejas. **Estado:** aprobado por el usuario el 21/12/2026 ("dalee"); no es especificación técnica. Matriz AF-210.

**Síntesis:** quien encuentra abejas en su casa, galpón o campo avisa desde la app, y un apicultor de la zona que hace rescates le contesta. El que avisa resuelve un problema y las abejas no se matan.

| Paso | Cómo se ve |
|---|---|
| 1. Avisar | Foto desde lejos, zona aproximada y desde cuándo están |
| 2. Contestar | Los apicultores que marcaron "Hago rescates" lo ven y responden por el chat |
| 3. Cerrar | El que avisó marca "Resuelto" |

**Criterio:** la dirección exacta se comparte solo cuando el dueño elige a quién. La app conecta; no hace el rescate ni garantiza a quien lo hace. Siempre muestra: "No te acerques ni las rocíes. Si picaron a alguien y se siente mal, llamá a emergencias." Se puede unir a los servicios para apicultores (AF-206).

### 25.80. Cultivos que necesitan abejas (nota de Brasil, 21/12/2026)

**Fuente:** nota en portugués compartida en Facebook, que pasó el usuario el 21/12/2026. Resume dos revisiones científicas, publicadas en las revistas Apidologie y Journal of Economic Entomology. Se leyó la nota, no los trabajos originales. **Estado:** aprobado por el usuario el 21/12/2026 ("si dale"); no es especificación técnica. Matriz AF-207 y AF-211.

**Síntesis:** muchos cultivos rinden menos si no los visitan las abejas. Eso une a las dos mitades de Agro Fields: el agricultor necesita colmenas y el apicultor necesita flores.

| Dependencia | Cuánto puede bajar la cosecha sin polinizadores, según la nota | Ejemplos |
|---|---|---|
| Esencial | 90 a 100% | Zapallo, melón, sandía, maracuyá |
| Grande | 40 a 90% | Girasol, tomate, pepino, palta, durazno, ciruela, cereza |
| Modesta | 10 a 40% | Soja, canola, algodón, café, naranja, frutilla |
| No dependen de animales | — | Trigo, maíz y arroz (los poliniza el viento) |

**Ideas aprobadas:**

| Idea | Cómo se ve | Matriz |
|---|---|---|
| Cartel en el cultivo | En la ficha de un cultivo de la lista: "El girasol rinde más con abejas cerca". Sin porcentajes | Amplía AF-207 |
| Busco / Ofrezco colmenas | El agricultor publica "Busco colmenas para mi girasol" (cultivo, zona aproximada, fecha de floración); el apicultor, "Ofrezco colmenas" (cuántas y desde cuándo). Arreglan por el chat | AF-211 |
| Abejas sin aguijón (Brasil) | La nota destaca a Melipona y Trigona. En Brasil hay quien cría esas abejas y sus cajas son distintas: preguntarles qué anotan antes de traducir la parte de colmenas | Amplía AF-190; ligada a AF-048 |

**Criterio:** los datos son de Brasil y la nota aclara que en soja falta estudiar más, porque depende de la variedad. La app no promete cuánto va a aumentar la cosecha ni dice cuántas colmenas poner. Antes de programar el cartel, un agrónomo revisa la lista para Argentina.

### 25.81. Mis apiarios, "Hoy te toca" y "Tu última visita" (22/12/2026)

**Fuente:** charlas del usuario con Claude del 22/12/2026. Un apicultor con 500 colmenas le contó que, al arrancar, le costó saber dónde estaban sus apiarios. La alerta de clima sale de un reel de apicultores a quienes el tiempo les complicó la carga y la descarga. **Estado:** aprobado por el usuario el 22/12/2026; no es especificación técnica. Matriz AF-212, AF-203, AF-190, AF-168 y AF-147.

**Síntesis:** que el apicultor abra la app y vea dónde están sus apiarios, qué hizo la última vez y qué le toca hoy.

| Parte | Cómo se ve | Matriz |
|---|---|---|
| Mis apiarios | El dueño marca el lugar una sola vez, con el GPS (también sin señal) o con el dedo en el mapa. Nombre, cantidad de colmenas, dueño del campo, teléfono y cómo se entra. Botón "Cómo llegar". Lista con los más atrasados arriba | AF-212 |
| Mudé las colmenas | Elige un apiario ya guardado o marca uno nuevo; el lugar anterior queda en la historia | AF-212 |
| Tu última visita | Fecha, qué se hizo y qué quedó pendiente en ese apiario | AF-203 |
| Hoy te toca | Un solo aviso a la mañana, a la hora que elija, con lo del día y qué llevar | AF-203 |
| ¿Cuándo volvés? | Al terminar: 7, 15 o 21 días, u otra fecha | AF-203 |
| Alerta de clima | Solo si hay una tarea anotada: "Mañana, apiario La Loma: 70% de probabilidad de lluvia", con la fuente y la hora. Botones "Cambiar el día" y "Lo dejo igual" | AF-203 |
| No se pudo por el clima | Marca el motivo (lluvia, calor, viento, camino cortado) y pasa la tarea a otro día | AF-203 |
| Lluvia por apiario | Ver cuánto llovió en cada apiario | AF-168 |
| Anotar para todas | Un mismo trabajo (alimento, tratamiento, alzas) se anota una vez para todo el apiario; se pueden sacar las que quedaron afuera | AF-190 |
| Subir desde un Excel | Carga de apiarios y colmenas para quien ya tiene una planilla u otro sistema | AF-147 |

**Criterio:** la ubicación es privada, porque se roban colmenas: la marca y la corrige solo el dueño; el ayudante autorizado ve el lugar y cómo llegar; los demás no ven nada. La app no sigue al apicultor. El clima se muestra como probabilidad, nunca como promesa. Los avisos tienen que funcionar sin señal con lo último que se cargó.

**Idea a futuro:** una API para productores muy grandes, solo si uno la pide y se sabe qué sistema usa.

### 25.82. Gastos de la colmena y el núcleo (22/12/2026)

**Fuente:** propuesta del usuario del 22/12/2026. **Estado:** aprobado por el usuario ("sisi"); no es especificación técnica. Matriz AF-213.

**Síntesis:** el apicultor sabe cuánta miel sacó, pero muchas veces no sabe cuánto le costó. Toca un grupo y pone el monto; el detalle es opcional y los grupos más usados aparecen primero.

| Grupo | Ejemplos |
|---|---|
| Cajones y cuadros | Cajones, alzas, pisos, techos, cuadros, alambre, pintura |
| Cera | Estampada, base plástica, estampado de la cera propia |
| Núcleos y reinas | Núcleos, paquetes, reinas, celdas reales |
| Alimento | Azúcar, jarabe, proteínas, vitaminas, alimentadores |
| Sanidad | Tratamientos, análisis, desinfección |
| Trabajo en el apiario | Humo (ahumador y combustible), traje, guantes, pinza |
| Cosecha y venta | Sala de extracción, tambores, frascos, etiquetas, fletes |
| Viajes y otros | Combustible, mano de obra, alquiler del lugar, seguro, trámites |

**Cómo funciona:** el gasto va al apiario entero (la app lo reparte entre las colmenas) o a una sola colmena. Lo que dura varios años se separa de lo que se gasta en el año. El núcleo puede ser comprado (precio) o hecho en casa (colmena de origen y lo gastado). Se puede anotar un pago con miel, que cuenta según el precio de la miel. Al marcar una colmena como muerta, se suma esa pérdida.

**Gratis:** anotar gastos, pagos con miel y colmenas muertas. **Pro Apícola:** costo por colmena, costo por kilo de miel (AF-200) y comparar núcleo comprado con hecho en casa.

**Criterio:** usar los gastos que la app ya tiene (GAP-ECO-01), no hacer otro sistema aparte. Antes de programar, un apicultor revisa la lista y los nombres.

### 25.83. Armar un núcleo (22/12/2026)

**Fuente:** publicación sobre núcleos con reina fecundada que pasó el usuario el 22/12/2026. **Estado:** aprobado por el usuario ("exacto"); no es especificación técnica. Matriz AF-214.

**Síntesis:** armar un núcleo es un trabajo con pasos y fechas. El apicultor lo anota en el momento, con el celular, y queda guardado aunque no haya señal.

| Paso | Detalle |
|---|---|
| Qué guarda | Fecha, colmena de origen, cuadros de cría abierta y cerrada, miel, tipo de reina (fecundada, virgen o celda real) y a qué apiario se llevó |
| Qué crea solo | Número y QR del núcleo, y la Ficha de la reina |
| Primer aviso | A los 3 días: "Fijate si hay celdas reales y soltá la reina" |
| Segundo aviso | Una semana después: "¿Ya hay huevos?" |
| Qué muestra después | Cuántos núcleos prosperaron, cuántos no y cuánto costó cada uno |

**Criterio:** los días se pueden cambiar, porque cada apicultor trabaja a su manera; los que vienen puestos los revisa un apicultor antes de programar. Se une con la Ficha de la reina (AF-204), "Vi celdas reales" (25.74) y los gastos (25.82).

### 25.84. Colmena brava y color de la reina (22/12/2026)

**Fuente:** publicación de CAMPOBELO sobre tipos de abeja y consulta del usuario sobre un video, ambas del 22/12/2026. **Estado:** aprobado por el usuario; no es especificación técnica. Sin AF nuevo: amplía AF-204 y AF-203.

- **Aviso "Colmena brava":** aparece solo si el apicultor puntuó la colmena como brava en la revisión: "Colmena brava: andá con equipo completo, acompañado y lejos de gente y animales". También se ve en "Hoy te toca", antes de salir. No se deduce del tipo de abeja.
- **Color de la reina según el año:** con el año de nacimiento, la app muestra el color de marca: blanco (1 y 6), amarillo (2 y 7), rojo (3 y 8), verde (4 y 9) y azul (5 y 0). Una reina de 2026 va con blanco.
- **¿Es una reina nueva?:** si en la revisión aparece sin marca o de otro color, la app pregunta. Si es nueva, abre otra ficha y la anterior queda en la historia.

### 25.85. QR que dure años y QR en el frasco (22/12/2026)

**Fuente:** charlas del usuario con Claude del 22/12/2026. **Estado:** aprobado por el usuario; no es especificación técnica. Sin AF nuevo: amplía AF-190 y AF-194.

**QR de la colmena (AF-190):** se queda, porque da la información de cada colmena. El dibujo no cambia nunca; lo que cambia es la información dentro de la app.

| Tema | Detalle |
|---|---|
| Revisión del código (23/12/2026, solo lectura) | El QR lleva el código y el identificador fijo de la colmena, no datos que cambian. La app abre la ficha con ese identificador, y sigue siendo la misma si la colmena se muda. **No cambiar ese formato:** dejaría sin uso las etiquetas ya impresas |
| Número grande al lado del QR | Ya está en la etiqueta; falta agrandarlo y poder escribirlo a mano si el QR no se lee |
| Volver a imprimir | Si la etiqueta se rompe, sale otra igual y no se pierde la historia |
| Material | Cartelito en la app: "Para que dure, pedí poliéster con cinta de resina o chapita grabada". El papel común y la impresión térmica directa sirven solo para probar |
| Chip NFC | Idea a futuro |

**QR en el frasco (AF-194, 🟢 marzo):** cada lote de miel tiene un QR para pegar en el envase. Al escanearlo se abre una página pública, sin iniciar sesión, con la presentación del productor o la empresa (logo, foto, historia corta), los datos del lote (zona, flores, fecha de cosecha) como "declarado por el productor", los contactos que él elija y un botón "Quiero comprar o distribuir". Sirve también como publicidad en la góndola o con el distribuidor.

**Criterio:** nunca muestra la ubicación exacta del apiario. El QR del frasco sigue funcionando aunque se termine el plan pago. La app no crea códigos de barras ni tablas nutricionales.

### 25.86. Ideas de un tester (21/12/2026)

**Fuente:** mensajes de un tester de la prueba cerrada, que pasó el usuario el 21/12/2026. Dijo que la app es completa y muy ampliable. **Estado:** anotado con aprobación del usuario; no es especificación técnica. Todo para después de la prueba con los testers.

| Idea | Cómo se haría | Matriz |
|---|---|---|
| Consejos de siembra por estación | Qué se siembra en la zona cada mes, como orientación y con la fuente a la vista (por ejemplo, el INTA) | AF-215 |
| Comprar y vender lo que produce el campo | Avisos con contacto directo, sin manejar la plata. Se une con el Mercado y con "Vender mi miel" | AF-216 |
| Maquinaria como módulo aparte | Ficha de cada máquina, horas de uso, aviso de service, gastos y en qué lote trabajó | AF-217 |
| Publicidad | Más adelante, cuando haya muchos usuarios. Siempre con el cartel "Publicidad" y separada de los consejos | Sin AF por ahora |

**Criterio:** un mal consejo de siembra le cuesta plata al productor: no se publica sin fuente. Publicidad de agroquímicos: antes, revisar la ley, las reglas de Google Play y el efecto en los apicultores. Maquinaria: no poner precio hasta preguntar a 3 o 4 personas que tengan máquinas si la usarían.

### 25.87. Emergencia por inundaciones en Entre Ríos: la carpeta para el certificado (23/12/2026)

**Fuente:** nota de Infobae del 23/12/2026 que pasó el usuario (Resolución 2196/2026) y notas de Elonce y Génesis 24 sobre el decreto provincial 3692/2026. No se leyeron la resolución ni el decreto originales: confirmar con ellos antes de publicar datos. **Estado:** aprobado por el usuario el 23/12/2026 ("dale"); no es especificación técnica. Matriz AF-131 y AF-183.

**Síntesis:** la Nación reconoció la emergencia para ganaderos y apicultores de seis departamentos de Entre Ríos por las crecidas del Paraná y el Uruguay. El beneficio no llega solo: el productor tiene que juntar papeles, conseguir la firma de un profesional y presentar todo en un plazo corto (45 días corridos en este caso, con posible prórroga). Quien no llega, se queda sin la ayuda. Agro Fields puede hacer la diferencia ahí.

**Lo que la app ya tiene para una emergencia:**

| Antes | Durante | Después |
|---|---|---|
| Plan de emergencia: lugares seguros, caminos, contactos y vecino que puede recibir (AF-139) | Registrar la emergencia, con hectáreas y gravedad (AF-092) | Guía "¿Te dañó el clima? Qué hacer", en Emergencias y en el menú (AF-183) |
| Alertas oficiales, a un toque (AF-111) | "Trasladar animales" con los destinos del plan (AF-139) | Historia del campo con lo que pasó |
| Marca "disponible para recibir" (AF-092) | Anotar sin señal | Documentos del campo y profesional invitado |

**Lo que falta:**

| Idea | Cómo se ve | Etapa |
|---|---|---|
| Armar la carpeta para el certificado | Botón en cada emergencia registrada. Arma un PDF con el campo, los animales por categoría o las colmenas, las hectáreas afectadas, las pérdidas y las fotos | 🔴 enero, versión chica (AF-131) |
| ¿Qué me falta? | Lista con lo que ya está y lo que falta: CUIT, constancia de ARCA, RENSPA o RENAPA, partidas inmobiliarias, prueba de propiedad o alquiler, firma del profesional y aval de una entidad | 🔴 enero, con la carpeta (AF-131) |
| Daños de la emergencia | Animales muertos, colmenas perdidas y porcentaje de pérdida que estima el productor, unidos a la emergencia | 🔴 enero (AF-131, ya previsto) |
| Pasársela al profesional | El ingeniero o veterinario invitado la revisa y la firma fuera de la app | 🔴 enero: compartir el PDF (AF-131) |
| ¿Cuántos días me quedan? | El productor pone la fecha límite de su provincia y la campanita avisa | 🟡 enero si llega (AF-183) |

**Difusión, cuando Google apruebe la app:** mostrar en la web, en los grupos y en las visitas la ayuda completa: antes, durante y después. Mensaje de base: "Cuando sube el agua, tener todo anotado vale". Solo se muestra lo que la app ya hace; la carpeta se difunde recién cuando esté programada y probada. Hablar con respeto: hay gente que perdió mucho, y no se usan fotos de personas afectadas sin permiso. Posibles aliados: sociedades rurales, cooperativas y colegios de profesionales, que ya intervienen en el trámite.

**Criterio:** la app no hace el trámite, no firma y no promete el certificado: ordena los datos y la provincia decide. Los datos van como "declarado por el productor". Los requisitos cambian en cada provincia y se confirman con la fuente oficial. Ayudar en una emergencia es gratis: no va en un plan pago.

### 25.88. Hortalizas en La Plata (23/12/2026)

**Fuente:** idea del usuario del 23/12/2026. Datos del Relevamiento Florihortícola Platense 2025, tomados de notas de El Día, Infocielo y 0221; Senasa para las Buenas Prácticas Agrícolas. Confirmar con el informe original antes de usarlos en la web. **Estado:** aprobado por el usuario el 23/12/2026 ("dale"); no es especificación técnica. Amplía el caso 25.22. Matriz AF-144.

**Síntesis:** en el partido de La Plata hay 2.285 quintas de flores, frutas, hortalizas y viveros, con más de 6.200 personas trabajando y la mayor superficie bajo cubierta del país. Están cerca, así que se las puede visitar. Hoy la app les sirve a medias, porque está pensada para cultivos extensivos.

| Lo que necesita un quintero | Ya existe | Falta | Etapa |
|---|---|---|---|
| Varios cultivos por año en el mismo lugar | Sí: "¿Qué sembraste después?" (23/12/2026) | — | ✅ programado, falta la versión para los testers |
| Anotar lo que aplicó | Aplicaciones | — | ✅ |
| Elegir la hortaliza | Solo "otro" | Tomate, lechuga, morrón y demás en la lista | 🔴 enero (AF-144) |
| Medir | Solo hectáreas | Metros cuadrados | 🔴 enero (AF-144) |
| Contar lo cosechado | Toneladas, kilos y quintales | Cajón, jaula o atado; cambia también las reglas de Firestore | 🔴 enero (AF-144) |
| Cosechar muchas veces la misma planta | La app avisa "Revisar" si las hectáreas cosechadas pasan a las sembradas | Cosecha por pasadas, sin ese aviso | 🔴 enero (AF-144) |
| Cargar el invernadero | El tipo existe, pero Agricultura ofrece solo "Lote" | Ofrecer "Invernadero" | 🔴 enero (AF-144) |
| Venta al mercado y reparto con el mediero | — | A diseñar | 🟢 después |

**Antes de programar:** hablar con 2 o 3 quinteros: qué anotan, en qué miden, a quién le venden y cómo reparten con el mediero. Si no lo confirman, no se programa.

**Criterio:** no va en la versión que están probando los testers. Agricultura extensiva no cambia: las opciones nuevas aparecen solo al elegir una hortaliza. La app ayuda a ordenar los datos para las Buenas Prácticas Agrícolas, el RENSPA y el DTV-e, pero no certifica ni hace el trámite.

### 25.89. Listos para cobrar y crecer: límites, seguridad y plan B (23/12/2026)

**Fuente:** pedido del usuario del 23/12/2026 y revisión de solo lectura del código y las reglas de ese día. **Estado:** los límites por plan, aprobados por el usuario ("sisi"); los arreglos de seguridad y los GB por plan son propuestas a confirmar. Matriz AF-196 y AF-051.

**Límites por plan. Obligatorio antes del primer cobro:**

Hoy la app muestra los límites, pero no los hace cumplir. Así, cualquiera podría pagar Pro Apícola (US$ 4,99) y usar todo.

| | Pro Apícola | Pro Productor |
|---|---|---|
| Abejas | Todo, colmenas sin límite | Todo, colmenas sin límite |
| Vacas y cultivos | Lo mismo que gratis en Esencial | Completo |
| 10 personas y 10 GB | Solo para el campo de abejas | Para todos sus campos |

- El productor que también tiene abejas paga un solo plan: Pro Productor.
- Nunca se borra ni se esconde lo que ya cargó. Al llegar al límite, la app avisa y ofrece el plan que corresponde.
- Emergencias y alertas, siempre gratis.
- El control va en las reglas de Firebase, no solo en la pantalla, y con sus pruebas.

**Seguridad, revisión del 23/12/2026:**

| Tema | Cómo está | Qué falta |
|---|---|---|
| Permisos de la base y de los archivos | Todo cerrado por defecto; cada uno ve lo suyo o lo que le autorizaron | — |
| Planes | Solo el administrador puede cambiar el plan de un usuario | Que lo cambie Google Play por medio de un servidor, nunca la app |
| Conexión sin cifrar | Apagada en Android | — |
| Llave de firma | Fuera de GitHub | Confirmar que haya copia fuera de la PC |
| Copia de seguridad de la base | No se ve en el código; se mira en la consola | Confirmar o prender la copia automática |
| App Check (que solo la app oficial use la base) | No está | Prenderlo primero mirando, sin bloquear |
| Archivos por usuario | Hasta 20 MB cada uno, sin tope total | Medir lo usado y poner tope por plan |
| Datos en el celular al cerrar sesión | Quedan guardados en el teléfono | Borrarlos al cerrar sesión, sin perder lo que falta enviar |
| Copia de Android en la nube | Prendida por defecto | Apagarla para los datos de la app |
| Página web | Sin encabezados de protección | Agregarlos |

**Espacio por suscriptor:** guardar 10 GB cuesta cerca de US$ 0,26 por mes y 50 GB cerca de US$ 1,30, con el precio de lista de Firebase (US$ 0,026 por GB; bajar archivos se cobra aparte). Se puede dar más espacio más adelante sin perder plata. Primero hay que achicar las fotos de documentos y comprobantes: hoy se achican solo las del Mercado.

**Plan B:** primero se crece dentro de Firebase. Si no alcanza, se pasa a SQL por módulos, según `docs/MIGRACION_SQL.md`. Señales para decidir (propuesta): que Firebase cueste más del 10% de lo que se cobra durante tres meses seguidos, o que los informes que piden los productores no se puedan hacer con Firestore.

**Criterio:** no migrar por las dudas. Seguridad y copia de seguridad van antes que la publicidad; los límites, antes que el cobro.
