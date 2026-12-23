# Agro Fields V8 — Camino de migración a SQL (PostgreSQL)

**Fecha:** 12/11/2026 · **Actualizado:** 23/12/2026 (apicultura, invitaciones, plan B y espacio por plan) · **Matriz:** AF-050 (separación de capas) y AF-051 (camino a SQL sin migrar antes de tiempo)

> Decisión vigente (06/11/2026): seguimos con **Firebase**, con seguridad muy fuerte, y dejamos el sistema **preparado** para migrar a SQL **si crece**, después del lanzamiento. Este documento **no** pide migrar ahora: es el mapa para cuando haga falta.

---

## 1. Por qué está preparado

1. **Capas separadas:** Pantalla → Servicio → Modelo → Firebase. Las pantallas nunca hablan con Firebase directamente. Para migrar se cambian los **servicios**; pantallas y modelos quedan.
2. **Modelos planos** con `toMap` / `fromMap` y nombres fijos: cada campo pasa a ser una columna.
3. **IDs armados en el teléfono** (ej.: `mov_…`, `emer_…`, `int_…`), que evitan duplicados sin señal. En SQL pasan a ser la clave primaria (texto).
4. **Relaciones explícitas:** casi todo cuelga de un `activoAgroId` (o `activoId`), que en SQL es la clave foránea a `activos_agro`.
5. **Eventos de solo agregar** (no se editan ni se borran): ideales para SQL y auditoría.
6. **Los cálculos viven en la app** (existencias, rendimiento, coherencia de traslados, vigencia de documentos, control de operaciones): se mueven tal cual.
7. **Cada regla de seguridad tiene su prueba** (388 en `test_rules` al 02/12/2026): son la lista de control para verificar que el servidor nuevo proteja igual.

---

## 2. Colección → tabla

| Colección Firestore | Tabla SQL | Clave | Relación principal | Notas |
|---|---|---|---|---|
| `usuarios` | `usuarios` | `uid` | — | El rol no lo cambia el usuario. |
| `activos_agro` | `activos_agro` | `activo_id` | `propietario_id`, `publicador_id` → usuarios | Expediente privado. Hoy guarda dentro listas (historial, documentos, participantes, derechos): ver punto 3. |
| `activos_publicos` | `activos_publicos` | `activo_id` | = `activos_agro.activo_id` | Resumen publicable (13 campos). |
| `hashes_activos` | `hashes_activos` | `hash` | `creado_por` → usuarios | Evita activos duplicados. |
| `eventos_afectacion` | `eventos_afectacion` | `evento_id` | `activo_agro_id` | Emergencias. Afectaciones y consecuencias → tablas hijas. |
| `evidencias` | `evidencias` | `evidencia_id` | `activo_agro_id` | |
| `auditoria_activos` | `auditoria_activos` | `evento_id` | `activo_id`, `usuario_id` | Solo agregar. |
| `recursos` | `recursos` | `recurso_id` | `activo_agro_id` | |
| `movimientos_stock` | `movimientos_stock` | `movimiento_id` | `recurso_id`, `activo_agro_id` | Stock = suma de movimientos. |
| `trabajos` | `trabajos` | `trabajo_id` | `activo_agro_id` | |
| `oportunidades_agro` | `oportunidades_agro` | `oportunidad_id` | `activo_id` | Privada. |
| `solicitudes_contacto` | `solicitudes_contacto` | `solicitud_id` | `activo_id`, usuarios | Endurecida en GAP-SEG-02. |
| `chats` / `mensajes` | `chats`, `mensajes` | `chat_id` / `mensaje_id` | `mensajes.chat_id` → chats | Subcolección → tabla hija. |
| `campos` | `campos_legacy` | `campo_id` | — | Congelada, solo lectura (paso 5). Migrar como archivo histórico. |
| `inversiones` | `inversiones` | `inversion_id` | usuarios | Congelada (GAP-SEG-01): solo escribe el admin; inversiones con porcentaje tendrán su propio GAP después del lanzamiento. |
| `publicaciones_inversion` | `publicaciones_inversion` | `publicacion_id` | — | Congelada (GAP-SEG-01): solo escribe el admin. |
| `autorizaciones_activos` | `autorizaciones` | `autorizacion_id` (nombre armado) | `activo_id`, `usuario_autorizado`, `quien_otorga` | En SQL, además: índice único (activo, usuario, permiso, ámbito). |
| `intervenciones_profesionales` | `intervenciones_profesionales` | `intervencion_id` | `activo_agro_id`, `profesional_id` | Solo agregar. |
| `movimientos` | `traslados` | `movimiento_id` | `activo_agro_id`, `destino_activo_id` (opcional) | Núcleo común de transporte, campo `actividad`. |
| `unidades_productivas` | `unidades_productivas` | `unidad_id` | `activo_agro_id` | Lotes, potreros, corrales… |
| `grupos_productivos` | `grupos_productivos` | `grupo_id` | `activo_agro_id`, `unidad_inicial_id` | Rodeos y cultivos de la campaña. |
| `eventos_productivos` | `eventos_productivos` | `evento_id` | `grupo_id`, `unidad_id`, `activo_agro_id` | Solo agregar (altas, bajas, siembra, cosecha…). |
| `operaciones_protegidas` | `operaciones_protegidas` | `operacion_id` | `activo_agro_id` | Garantías → tabla hija. |
| `eventos_operacion` | `eventos_operacion` | `evento_id` | `operacion_id` | Solo agregar. |
| `gastos` | `gastos` | `gasto_id` | `activo_agro_id`, `cargado_por` → usuarios | Economía (GAP-ECO-01). Solo agregar; cada gasto en su moneda. |
| `cambios_territorio` | `cambios_territorio` | `cambio_id` | `activo_agro_id`, `cargado_por` → usuarios | Historia del territorio (AF-109). Solo agregar; correcciones con otro registro. |
| `aceptaciones_legales` | `aceptaciones_legales` | `usuario_id` + `version` | `usuario_id` → usuarios | Términos (GAP-LEGAL-01). Índice único (usuario, versión). |
| `solicitudes_baja` | `solicitudes_baja` | `usuario_id` | → usuarios | "Borrar mi cuenta": estado pendiente → completada por el admin. |
| `planes_usuarios` | `planes_usuarios` | `usuario_id` | → usuarios | Plan de cada usuario (GAP-PLAN-01). Solo escribe el admin. |
| `avisos_usuario` | `avisos_usuario` | `aviso_id` | `para`, `de` → usuarios; `activo_id` | Campanita (AF-145, MERC-3a/3b). Tipos de aviso permitidos → `CHECK`. |
| `pedidos_documento` | `pedidos_documento` | `pedido_id` | `interesado_id`, `responsable_id` → usuarios; `activo_id` | "Pedir" en el Mercado (MERC-3c). Lo ven solo interesado, responsable y admin. |
| `codigos_posesion` | `codigos_posesion` | `codigo` | `activo_id`, `creado_por` → usuarios | Tomar posesión (AF-038 F) y cambio de dueño (AF-165). Un solo uso; vence en 8 días como máximo. |
| `publicadores_habilitados` | `publicadores_habilitados` | `usuario_id` | → usuarios | Brokers/dueños aprobados una vez por el admin (publican directo). Solo el admin crea o borra. |
| `invitaciones` | `invitaciones` | `codigo` | `activo_id`, `creado_por` → usuarios | Invitar por mail o código (AF-171). Un solo uso; vence en 7 días. |
| `colmenas` | `colmenas` | `colmena_id` | `activo_agro_id`, `grupo_id` | Apicultura (AF-190). El QR lleva `colmena_id`: al migrar, ese ID no puede cambiar. |
| `notas_colmena` | `notas_colmena` | `nota_id` | `colmena_id`, `activo_agro_id` | Revisiones de la colmena. |
| `cosechas_miel` | `cosechas_miel` | `cosecha_id` | `grupo_id`, `activo_agro_id` | Kilos de miel y de cera. |
| Storage (archivos) | almacenamiento de archivos + columna con la ruta | — | — | Los archivos no van a SQL: se guarda la ruta. Incluye documentos, adjuntos y fotos del Mercado. |

---

## 3. Lo que cambia de forma (listas dentro de documentos)

En Firestore, algunas listas viven **dentro** del documento del campo. En SQL conviene pasarlas a **tablas hijas**:

| Hoy dentro de `activos_agro` | Tabla hija SQL |
|---|---|
| `historial` | `historial_activo` (solo agregar) |
| `documentacion.documentosEstructurados` | `documentos_activo` |
| `participantes` | `participantes_activo` |
| `derechos`, `relacionesJuridicas` | `derechos_activo`, `relaciones_juridicas` |
| `infraestructura`, `producciones` | `infraestructura_activo`, `modulos_produccion` |
| `ubicacion`, `suelo`, `economia`, `confianza`, `evaluacion`, `madurez`, `disponibleParaRecibir` | columnas en `activos_agro` o tablas 1 a 1 |

Esto además permite el **historial unificado** (pendiente 🟡): una sola consulta que junte historial, traslados, intervenciones y emergencias.

---

## 4. El trabajo grande: la seguridad

Hoy las reglas viven en Firebase (`firestore.rules`). En SQL **no hay reglas por documento**: hace falta un **servidor propio (API)** que haga los mismos controles antes de leer o escribir.

* Cada función de las reglas (`puedeActivo`, `esDuenoActivo`, `tieneAutorizacion`, `puedeProduccion`, `puedeOperaciones`, `puedeMovimientos`, `puedeEconomia`, `puedeTerritorio`…) pasa a ser una función del servidor.
* Los controles de datos (cantidades > 0, estados permitidos, solo agregar, quién firma) pasan a validaciones del servidor y a restricciones de la base (`CHECK`, `NOT NULL`, claves foráneas).
* **Las 388 pruebas de `test_rules` (al 02/12/2026) se reescriben contra el servidor nuevo.** Hasta que no den todas en verde, no se migra.

---

## 5. Pasos para migrar (cuando haga falta)

1. **Decidir con datos:** cantidad de usuarios, costo de Firebase, consultas que Firestore no resuelve bien.
2. **Crear el esquema** (tablas, claves, índices) a partir de la sección 2 y 3.
3. **Construir la API** con la seguridad de la sección 4 y pasar las pruebas de `test_rules` (388 al 02/12/2026).
4. **Escribir un servicio nuevo por módulo** que hable con la API (mismos métodos que hoy). Las pantallas no cambian.
5. **Copiar los datos** de Firestore a SQL con un script, comparando cantidades por colección.
6. **Período en paralelo:** leer de los dos lados y comparar.
7. **Cambiar** módulo por módulo, con Bitácora, evidencia y posibilidad de volver atrás.

---

## 6. Reglas para no perder la preparación

* Ninguna pantalla nueva habla directo con Firebase: siempre a través de un servicio.
* Todo dato nuevo con `toMap`/`fromMap`, nombre fijo y su relación (`activoAgroId`).
* Los cálculos, en la app (o en el servicio), no en Firebase.
* Toda regla nueva con su prueba en `test_rules`.
* Evitar listas que crecen sin límite dentro de un documento: mejor una colección aparte.

---

## 7. Plan B por escalones (23/12/2026)

No hay que saltar directo a SQL. Se sube un escalón solo si el anterior no alcanza:

1. **Ordenar lo que hay (antes del primer cobro):** achicar las fotos de documentos y comprobantes, medir los GB de cada usuario y poner tope por plan. Aviso de gasto en la consola de Firebase.
2. **Crecer dentro de Firebase:** pagar por uso y sumar GB a los planes si los suscriptores lo piden.
3. **Sumar SQL al lado, sin mudar todo:** Firebase SQL Connect (PostgreSQL administrado por Google, antes "Data Connect") para informes y comparaciones. Mantiene el ingreso con Google y los archivos donde están. Según la página de precios de Firebase, revisada el 23/12/2026, la base tiene 3 meses de prueba y después desde unos US$ 9,37 por mes.
4. **Migrar módulo por módulo** con los pasos de la sección 5.

**Señales para subir al escalón 3 o 4 (propuesta, a confirmar):**

* Firebase cuesta más del 10% de lo que se cobra, tres meses seguidos.
* Los productores piden informes que Firestore no resuelve bien.
* Una empresa grande pide conectarse con su propio sistema (API).

**Lo que tiene que estar listo aunque nunca se migre:** copia de seguridad automática de la base, y una prueba de recuperarla.

## 8. Espacio por suscriptor (23/12/2026)

| Plan | GB | Costo aproximado por mes si los llena | Precio por mes |
|---|---|---|---|
| Esencial | 0,5 | US$ 0,01 | Gratis |
| Pro Apícola | 10 | US$ 0,26 | US$ 4,99 |
| Pro Productor | 10 | US$ 0,26 | US$ 15 |
| Pro Broker | 10 | US$ 0,26 | US$ 29 |
| Business | 50 | US$ 1,30 | US$ 59 |
| Business Inmobiliaria | 50 | US$ 1,30 | US$ 79 |

Cuenta con US$ 0,026 por GB guardado (precio de lista de Firebase, puede variar según la zona). No incluye las descargas, que en esa lista valen US$ 0,12 por GB pasado lo gratis: lo que más puede subir el gasto es que se abran muchas fotos pesadas, no guardarlas.

**Hoy no hay medición ni tope total:** cada archivo puede pesar hasta 20 MB, pero nada limita cuántos sube una persona. Es lo primero a resolver.
