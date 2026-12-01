# Caso de referencia CR-001 — Venta de granos en custodia sin autorización

12 de noviembre de 2026

**Proyecto:** Agro Fields V8  
**Tipo:** Caso de referencia para la matriz general y la consolidación de GAP  
**Estado:** Referencia conceptual. No autoriza cambios de código.

## 1. Resumen del caso

- **Fuente:** noticia periodística del 11-11-2026 (Rosario3.com).
- **Partes:** un productor agropecuario ("Productor") y una empresa acopiadora ("Acopio"). Los nombres reales se omiten a propósito: la causa sigue abierta y nadie fue condenado.
- **Hechos según el Productor:** entregó maíz y soja al Acopio solo para guardarlos, y la venta quedaba sujeta a su consentimiento expreso. Dice que el Acopio vendió sin autorización, no le pagó y usó su Clave Fiscal.
- **Hechos según el Acopio:** las ventas estaban autorizadas. Presenta liquidaciones, transferencias, facturas, cartas de porte firmadas por el Productor y registros de IVA en ARCA.
- **Estado judicial:** se admitieron las imputaciones, pero la jueza pidió analizar en detalle la documentación de la defensa. El resultado está abierto.

## 2. Problema de fondo detectado

El conflicto se reduce a una pregunta: **¿existió una autorización de venta, sí o no?**

Hay mucha documentación de las operaciones (pagos, facturas, cartas de porte), pero no hay una prueba clara, separada y propia de **la autorización en sí**.

Factores que agravan el problema:

- El Acopio tenía la Clave Fiscal del Productor "para agilizar". Eso borra la diferencia entre lo que hizo cada uno.
- No hay un registro compartido y confiable del grano en custodia (qué entró, qué se vendió, cuándo y por orden de quién).
- No hay conciliación clara entre lo vendido, lo liquidado y lo cobrado.
- Se mezclan otros conflictos (cheques, deudas, embargos), lo que hace más difícil ver cada operación por separado.

## 3. Capacidades de Agro Fields que lo cubren

Según el criterio rector, **no se crea un módulo nuevo**. El caso se resuelve con capacidades ya previstas:

| Necesidad | Capacidad | Nivel |
| --- | --- | --- |
| Probar si hubo autorización de venta | Autorizaciones y mandatos | 2 |
| Saber qué grano hay en custodia y sus movimientos | Custodia y comercialización de granos | 2 |
| Cruzar ventas, liquidaciones y cobros | Conciliación económica y documental | 2 |
| Guardar cartas de porte, liquidaciones y facturas | Expediente Digital y evidencias | 1 |
| Detectar cheques rechazados o riesgo comercial | Protección Comercial y Confianza | 2 |
| Saber quién hizo cada acción | Seguridad, permisos y trazabilidad | 1 |

## 4. Datos mínimos a registrar (idea, no diseño)

Para una **autorización de venta**:

- Quién autoriza y a quién.
- Grano, cantidad y campaña.
- Condiciones: precio mínimo, plazo, destino o comprador si corresponde.
- Fecha y hora de la autorización.
- Confirmación del productor desde su propio usuario (no desde una clave compartida).
- Vencimiento y posibilidad de revocarla.
- Vínculo con la venta concreta que se hizo usando esa autorización.

Para la **custodia**: cada ingreso, venta, retiro y saldo, con su documento de respaldo.

Para la **conciliación**: cada venta debe poder relacionarse con su liquidación y con su cobro.

## 5. Evaluación con las cinco preguntas del criterio rector

1. **¿Resuelve un problema real del productor?** Sí. Este caso muestra un conflicto real y costoso para las dos partes.
2. **¿Aprovecha capacidades existentes?** Sí. Usa el Expediente, la trazabilidad y los permisos del Nivel 1.
3. **¿Evita duplicar información?** Sí, si la autorización se guarda una sola vez y se vincula a la venta, a la custodia y a la conciliación.
4. **¿Puede incorporarse sin comprometer la estabilidad?** Todavía no se sabe. Hay que verificarlo contra el código real.
5. **¿Es necesaria ahora?** No. Es Nivel 2. La prioridad sigue siendo la auditoría pendiente.

## 6. Límites (lo que no se debe prometer)

- El sistema **no decide quién tiene razón** en un conflicto.
- El sistema **no garantiza** que no haya fraude.
- Lo que sí aporta: **evidencia ordenada, fechada y trazable**, para que un conflicto no dependa solo de la palabra de una parte contra la otra.
- Buena práctica a recomendar a los usuarios: no compartir la Clave Fiscal; usar permisos y mandatos propios en su lugar.

## 7. Decisión

- Se incorpora como **caso de referencia** en la matriz general y en la consolidación de GAP.
- Queda vinculado a las capacidades de Nivel 2: Autorizaciones y mandatos, Custodia de granos y Conciliación.
- **No se modifica código ni arquitectura** hasta completar la auditoría pendiente, según el orden de trabajo acordado.
