// =====================================================================
// PRUEBAS DE LAS REGLAS DE FIRESTORE (Agro Fields V8)
// Se corren contra el emulador. No tocan tu proyecto real.
// Cada prueba dice qué debe pasar: PERMITIDO o PROHIBIDO.
// =====================================================================
import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc,
  addDoc, collection, getDocs, query, where, runTransaction, writeBatch,
  deleteField, serverTimestamp,
} from 'firebase/firestore';

const ADMIN = 'RtUPcWdZHuQMNsDrza7firR2X2j1'; // tu UID
const DUENO = 'dueno';
const BROKER = 'broker';       // quien cargó el expediente (publicador)
const COMPRADOR = 'comprador';
const OTRO = 'otro';           // un usuario cualquiera sin relación

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-agro-rules',
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

// Antes de cada prueba se limpian los datos y se cargan los mismos de ejemplo.
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios/user1'), { uid: 'user1', nombre: 'Ana', rol: 'Comprador' });
    // QA 20/11/2026: solo se invita a usuarios registrados.
    await setDoc(doc(db, 'usuarios/encargado'), { uid: 'encargado', nombre: 'Encargado', rol: 'Comprador' });
    await setDoc(doc(db, 'usuarios/profesional'), { uid: 'profesional', nombre: 'Profesional', rol: 'Comprador' });
    await setDoc(doc(db, 'usuarios/comprador'), { uid: 'comprador', nombre: 'Comprador', rol: 'Comprador' });
    await setDoc(doc(db, 'activos_agro/a1'), { propietarioId: DUENO, publicadorId: BROKER, nombre: 'Campo de prueba' });
    await setDoc(doc(db, 'activos_publicos/p1'), { propietarioId: DUENO, estadoPublicacion: 'publicado', visible: true });
    await setDoc(doc(db, 'activos_publicos/p2'), { propietarioId: DUENO, estadoPublicacion: 'pendienteRevision', visible: false });
    await setDoc(doc(db, 'evidencias/e1'), { activoAgroId: 'a1', tipo: 'foto' });
    await setDoc(doc(db, 'auditoria_activos/au1'), { activoId: 'a1', usuarioId: DUENO, accion: 'crear' });
    await setDoc(doc(db, 'hashes_activos/h1'), { creadoPor: DUENO, fecha: new Date() });
    await setDoc(doc(db, 'recursos/recurso_001'), {
    activoAgroId: 'a1',
     tipo: 'maquinaria',
    nombre: 'Tractor de prueba',
    });
    await setDoc(doc(db, 'chats/c1'), { propietarioId: DUENO, interesadoId: COMPRADOR, campoId: 'a1' });
    await setDoc(doc(db, 'chats/c1/mensajes/m1'), { senderId: COMPRADOR, text: 'hola' });
  });
});

const como = (uid) => env.authenticatedContext(uid).firestore();
const sinSesion = () => env.unauthenticatedContext().firestore();

// ------------------------- 1. SIN SESIÓN -------------------------
// AF-172 (02/12/2026): sin sesión solo se ven los avisos publicados del
// Mercado (página pública). Todo lo demás sigue cerrado.
test('1. Sin iniciar sesión no se lee nada privado [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(sinSesion(), 'activos_agro/a1')));
  await assertFails(getDoc(doc(sinSesion(), 'activos_publicos/p2')));
  await assertFails(getDoc(doc(sinSesion(), 'usuarios/user1')));
  await assertFails(getDoc(doc(sinSesion(), 'chats/c1')));
});

test('PUB-01. Sin sesión se ve un aviso publicado y la lista del Mercado [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(sinSesion(), 'activos_publicos/p1')));
  await assertSucceeds(getDocs(query(collection(sinSesion(), 'activos_publicos'),
    where('estadoPublicacion', '==', 'publicado'), where('visible', '==', true))));
});

test('PUB-02. Sin sesión no se listan avisos sin filtrar ni pendientes [PROHIBIDO]', async () => {
  await assertFails(getDocs(collection(sinSesion(), 'activos_publicos')));
  await assertFails(getDocs(query(collection(sinSesion(), 'activos_publicos'),
    where('estadoPublicacion', '==', 'pendienteRevision'))));
  await assertFails(getDocs(query(collection(sinSesion(), 'activos_publicos'),
    where('propietarioId', '==', DUENO))));
});

test('PUB-03. Sin sesión no se escribe nada en el Mercado [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(sinSesion(), 'activos_publicos/p9'),
    { propietarioId: OTRO, estadoPublicacion: 'publicado', visible: true }));
  await assertFails(updateDoc(doc(sinSesion(), 'activos_publicos/p1'), { visible: false }));
  await assertFails(deleteDoc(doc(sinSesion(), 'activos_publicos/p1')));
});

// ------------------------- 2. USUARIOS Y ROL -------------------------
test('2a. Un usuario nuevo se crea como Comprador [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como('nuevo'), 'usuarios/nuevo'), { uid: 'nuevo', nombre: 'Nuevo', rol: 'Comprador' }));
});

test('2b. Un usuario nuevo NO puede crearse como Administrador [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como('nuevo'), 'usuarios/nuevo'), { uid: 'nuevo', nombre: 'Nuevo', rol: 'Administrador' }));
});

test('2c. Un usuario NO puede cambiarse el rol [PROHIBIDO]', async () => {
  await assertFails(updateDoc(doc(como('user1'), 'usuarios/user1'), { rol: 'Administrador' }));
});

test('2d. Un usuario SÍ puede cambiar su nombre [PERMITIDO]', async () => {
  await assertSucceeds(updateDoc(doc(como('user1'), 'usuarios/user1'), { nombre: 'Ana María' }));
});

// ------------------------- 3. EXPEDIENTE PRIVADO -------------------------
test('3a. El dueño lee su expediente [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(DUENO), 'activos_agro/a1')));
});

test('3b. Quien lo cargó (broker) lee el expediente [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(BROKER), 'activos_agro/a1')));
});

test('3c. Un tercero NO lee el expediente [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(como(OTRO), 'activos_agro/a1')));
});

test('3d. Un tercero NO puede listar expedientes ajenos [PROHIBIDO]', async () => {
  const q = query(collection(como(OTRO), 'activos_agro'), where('propietarioId', '==', DUENO));
  await assertFails(getDocs(q));
});

test('3e. El dueño lista sus propios expedientes [PERMITIDO]', async () => {
  const q = query(collection(como(DUENO), 'activos_agro'), where('propietarioId', '==', DUENO));
  await assertSucceeds(getDocs(q));
});

test('3f. Nadie borra un expediente desde la app [PROHIBIDO]', async () => {
  await assertFails(deleteDoc(doc(como(DUENO), 'activos_agro/a1')));
});

test('3g. El dueño NO puede cederle el expediente a otro cambiando propietarioId [PROHIBIDO]', async () => {
  await assertFails(updateDoc(doc(como(DUENO), 'activos_agro/a1'), { propietarioId: OTRO }));
});

// ------------------------- 4. MARKETPLACE (RESUMEN PÚBLICO) -------------------------
test('4a. Un comprador lee un resumen publicado [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'activos_publicos/p1')));
});

test('4b. Un comprador NO lee un resumen pendiente de revisión [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(como(COMPRADOR), 'activos_publicos/p2')));
});

test('4c. El marketplace lista los publicados y visibles [PERMITIDO]', async () => {
  const q = query(
    collection(como(COMPRADOR), 'activos_publicos'),
    where('estadoPublicacion', '==', 'publicado'),
    where('visible', '==', true),
  );
  await assertSucceeds(getDocs(q));
});

test('4d. El dueño pide revisión (pendienteRevision) [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    propietarioId: DUENO, estadoPublicacion: 'pendienteRevision', visible: false,
  }));
});

test('4e. El dueño NO puede publicar directo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    propietarioId: DUENO, estadoPublicacion: 'publicado', visible: true,
  }));
});

test('4f. Un tercero NO puede pedir publicar el activo de otro [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'activos_publicos/a1'), {
    propietarioId: OTRO, estadoPublicacion: 'pendienteRevision', visible: false,
  }));
});

test('4g. El administrador aprueba la publicación [PERMITIDO]', async () => {
  await assertSucceeds(updateDoc(doc(como(ADMIN), 'activos_publicos/p2'), {
    estadoPublicacion: 'publicado', visible: true,
  }));
});

// ------------------------- 5. AUDITORÍA Y EVIDENCIAS -------------------------
test('5a. El dueño agrega un evento de auditoría [PERMITIDO]', async () => {
  await assertSucceeds(addDoc(collection(como(DUENO), 'auditoria_activos'), {
    activoId: 'a1', usuarioId: DUENO, accion: 'editar',
  }));
});

test('5b. Un evento de auditoría NO se edita [PROHIBIDO]', async () => {
  await assertFails(updateDoc(doc(como(DUENO), 'auditoria_activos/au1'), { accion: 'otra' }));
});

test('5c. Un evento de auditoría NO se borra [PROHIBIDO]', async () => {
  await assertFails(deleteDoc(doc(como(DUENO), 'auditoria_activos/au1')));
});

test('5d. El dueño lista las evidencias de su activo [PERMITIDO]', async () => {
  const q = query(collection(como(DUENO), 'evidencias'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('5e. Un tercero NO lista las evidencias de otro [PROHIBIDO]', async () => {
  const q = query(collection(como(OTRO), 'evidencias'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('5f. Una evidencia NO se borra [PROHIBIDO]', async () => {
  await assertFails(deleteDoc(doc(como(DUENO), 'evidencias/e1')));
});

// ------------------------- 6. DUPLICADOS (HASHES) -------------------------
test('6a. Se puede preguntar por un hash puntual [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(OTRO), 'hashes_activos/h1')));
});

test('6b. NO se puede listar todos los hashes [PROHIBIDO]', async () => {
  await assertFails(getDocs(collection(como(OTRO), 'hashes_activos')));
});

test('6c. Se registra un hash nuevo con solo los datos permitidos [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(OTRO), 'hashes_activos/h2'), { creadoPor: OTRO, fecha: new Date() }));
});

test('6d. NO se guarda un hash con datos de más (ej: activoId) [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'hashes_activos/h3'), { creadoPor: OTRO, fecha: new Date(), activoId: 'a1' }));
});

// ------------------------- 7. CHAT -------------------------
test('7a. Un participante lee los mensajes [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'chats/c1/mensajes/m1')));
});

test('7b. Un tercero NO lee los mensajes [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(como(OTRO), 'chats/c1/mensajes/m1')));
});

test('7c. Un participante envía un mensaje con su propio ID [PERMITIDO]', async () => {
  await assertSucceeds(addDoc(collection(como(DUENO), 'chats/c1/mensajes'), { senderId: DUENO, text: 'buenas' }));
});

test('7d. NO se puede enviar un mensaje haciéndose pasar por otro [PROHIBIDO]', async () => {
  await assertFails(addDoc(collection(como(DUENO), 'chats/c1/mensajes'), { senderId: COMPRADOR, text: 'trampa' }));
});

// =====================================================================
// 8 y 9. PRUEBAS NUEVAS: CHATS y EVENTOS_AFECTACION
// =====================================================================

const cargar = (fn) =>
  env.withSecurityRulesDisabled(async (ctx) => fn(ctx.firestore()));

// Un chat tal cual lo crea ChatService.crearChat (con "participantes").
const chatComoLoCreaLaApp = () => ({
  campoId: 'a1',
  propietarioId: DUENO,
  interesadoId: COMPRADOR,
  participantes: [DUENO, COMPRADOR],
  estado: 'activo',
  fechaCreacion: new Date(),
});

// Un evento con los campos del modelo EventoAfectacion.
const eventoDeEjemplo = (usuario) => ({
  eventoId: 'ev1',
  activoAgroId: 'a1',
  usuarioRegistrador: usuario,
  tipoEvento: 'ejemplo',
  subtipoEvento: 'ejemplo',
  fechaInicio: new Date(),
  fechaFin: null,
  descripcion: 'evento de prueba',
  origen: 'manual',
  estado: 'activo',
  afectaciones: [],
});

// ------------------------- 8. CHATS -------------------------
test('8a. Un participante lee su chat [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'chats/c1')));
});

test('8b. Un tercero NO lee el chat [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(como(OTRO), 'chats/c1')));
});

test('8c. Un interesado crea un chat como lo hace la app [PERMITIDO]', async () => {
  await assertSucceeds(addDoc(collection(como(COMPRADOR), 'chats'), chatComoLoCreaLaApp()));
});

test('8d. Un tercero NO puede crear un chat entre otros dos [PROHIBIDO]', async () => {
  await assertFails(addDoc(collection(como(OTRO), 'chats'), chatComoLoCreaLaApp()));
});

test('8e. Buscar si el chat ya existe (la consulta de crearChat) [PERMITIDO]', async () => {
  const q = query(
    collection(como(COMPRADOR), 'chats'),
    where('campoId', '==', 'a1'),
    where('propietarioId', '==', DUENO),
    where('interesadoId', '==', COMPRADOR),
  );
  await assertSucceeds(getDocs(q));
});

test('8f. Listar mis chats COMO LO HACE LA APP (participantes array-contains) [PERMITIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'chats/c2'), chatComoLoCreaLaApp()));
  const q = query(collection(como(COMPRADOR), 'chats'), where('participantes', 'array-contains', COMPRADOR));
  await assertSucceeds(getDocs(q));
});

test('8g. Listar mis chats filtrando por interesadoId (alternativa) [PERMITIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'chats/c2'), chatComoLoCreaLaApp()));
  const q = query(collection(como(COMPRADOR), 'chats'), where('interesadoId', '==', COMPRADOR));
  await assertSucceeds(getDocs(q));
});

// ------------------------- 9. EVENTOS_AFECTACION -------------------------
test('9a. El dueño registra un evento en su Activo [PERMITIDO]', async () => {
  await assertSucceeds(addDoc(collection(como(DUENO), 'eventos_afectacion'), eventoDeEjemplo(DUENO)));
});

test('9b. Un tercero NO registra un evento en un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(addDoc(collection(como(OTRO), 'eventos_afectacion'), eventoDeEjemplo(OTRO)));
});

test('9c. Nadie borra un evento [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'eventos_afectacion/ev1'), eventoDeEjemplo(DUENO)));
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_afectacion/ev1')));
});

test('9d. Un tercero NO modifica un evento ajeno [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'eventos_afectacion/ev1'), eventoDeEjemplo(DUENO)));
  await assertFails(updateDoc(doc(como(OTRO), 'eventos_afectacion/ev1'), { descripcion: 'cambiado' }));
});

test('9e. El dueño NO modifica un evento (la Rule dice "de solo agregar") [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'eventos_afectacion/ev1'), eventoDeEjemplo(DUENO)));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_afectacion/ev1'), { descripcion: 'cambiado' }));
});

test('9f. El dueño NO puede mover un evento a otro Activo [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'eventos_afectacion/ev1'), eventoDeEjemplo(DUENO)));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_afectacion/ev1'), { activoAgroId: 'otroActivo' }));
});

test('9g. Un tercero NO lista los eventos de un Activo ajeno [PROHIBIDO]', async () => {
  const q = query(collection(como(OTRO), 'eventos_afectacion'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});
// ------------------------- 8h-8k. CHATS: candado de "participantes" -------------------------
test('8h. NO se puede crear un chat con un tercero metido en participantes [PROHIBIDO]', async () => {
  await assertFails(addDoc(collection(como(COMPRADOR), 'chats'), {
    ...chatComoLoCreaLaApp(), participantes: [DUENO, COMPRADOR, 'victima'],
  }));
});

test('8i. NO se puede crear un chat con participantes que no coinciden [PROHIBIDO]', async () => {
  await assertFails(addDoc(collection(como(COMPRADOR), 'chats'), {
    ...chatComoLoCreaLaApp(), participantes: [COMPRADOR, 'victima'],
  }));
});

test('8j. Un participante NO puede cambiar participantes [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'chats/c2'), chatComoLoCreaLaApp()));
  await assertFails(updateDoc(doc(como(COMPRADOR), 'chats/c2'), { participantes: [COMPRADOR, 'victima'] }));
});

test('8k. Un tercero NO lista los chats de otro usando participantes [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'chats/c2'), chatComoLoCreaLaApp()));
  const q = query(collection(como(OTRO), 'chats'), where('participantes', 'array-contains', COMPRADOR));
  await assertFails(getDocs(q));
});
// ------------------------- 10. PUBLICACIÓN VIEJA (RETIRADA EN EL PASO 1) -------------------------
// Estas pruebas copiaban lo que hacía la app antes del paso 1 (commit 0872e15),
// cuando el marketplace leía el expediente. Ahora publica sobre activos_publicos
// (ver pruebas PUB-01 a PUB-10). Se dejan como registro.

test('10a. RETIRADO: el feed viejo (listar activos_agro por publicado+visible) sigue rechazado para un comprador [PROHIBIDO]', async () => {
  const q = query(
    collection(como(COMPRADOR), 'activos_agro'),
    where('estadoPublicacion', '==', 'publicado'),
    where('visible', '==', true),
  );
  await assertFails(getDocs(q));
});

test('10b. RETIRADO: el feed viejo también sigue rechazado para el dueño [PROHIBIDO]', async () => {
  const q = query(
    collection(como(DUENO), 'activos_agro'),
    where('estadoPublicacion', '==', 'publicado'),
    where('visible', '==', true),
  );
  await assertFails(getDocs(q));
});

test('10c. PENDIENTE: el dueño todavía puede marcar el expediente como publicado; no afecta al marketplace, que lee activos_publicos [PERMITIDO]', async () => {
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_agro/a1'), {
    estado: 'publicado', estadoPublicacion: 'publicado', visible: true,
  }));
});
// ------------------------- RECURSOS / INVENTARIO V1 -------------------------
test('RECURSOS-01. El dueño puede leer un recurso de su Activo [PERMITIDO]', async () => {
  await assertSucceeds(
    getDoc(doc(como(DUENO), 'recursos/recurso_001'))
  );
});
test('RECURSOS-02. Un tercero NO puede leer un recurso de un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(
    getDoc(doc(como(OTRO), 'recursos/recurso_001'))
  );
});
test('RECURSOS-03. El dueño puede crear un recurso en su Activo [PERMITIDO]', async () => {
  await assertSucceeds(
    setDoc(
      doc(como(DUENO), 'recursos/recurso_002'),
      {
        activoAgroId: 'a1',
        tipo: 'herramienta',
        nombre: 'Herramienta de prueba',
      }
    )
  );
});
test('RECURSOS-04. Un tercero NO puede crear un recurso en un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(
    setDoc(
      doc(como(OTRO), 'recursos/recurso_003'),
      {
        activoAgroId: 'a1',
        tipo: 'insumo',
        nombre: 'Insumo no autorizado',
      }
    )
  );
});
test('RECURSOS-05. El dueño NO puede modificar un recurso [PROHIBIDO]', async () => {
  await assertFails(
    updateDoc(
      doc(como(DUENO), 'recursos/recurso_001'),
      {
        nombre: 'Tractor modificado',
      }
    )
  );
});
test('RECURSOS-06. El dueño NO puede eliminar un recurso [PROHIBIDO]', async () => {
  await assertFails(
    deleteDoc(
      doc(como(DUENO), 'recursos/recurso_001')
    )
  );
});

// ------------------------- STOCK: MOVIMIENTOS_STOCK -------------------------
// Copian lo que hace movimiento_stock_service.registrarMovimiento:
// en UNA transaccion actualiza el saldo del recurso, crea el movimiento
// y crea el evento de auditoria.
const cargarRecursoConSaldo = () => cargar((db) =>
  setDoc(doc(db, 'recursos/rec_stock'), {
    activoAgroId: 'a1', tipo: 'insumo', nombre: 'Maíz', cantidadActual: 10,
  }));

const cargarMovimiento = () => cargar((db) =>
  setDoc(doc(db, 'movimientos_stock/m1'), {
    movimientoId: 'm1', activoAgroId: 'a1', recursoId: 'rec_stock', usuarioId: DUENO,
  }));

const movimientoComoLaApp = (db, { usuario = DUENO, saldoNuevo = 15, saldoGuardado = 15 } = {}) =>
  runTransaction(db, async (tx) => {
    const recursoRef = doc(db, 'recursos/rec_stock');
    const movimientoRef = doc(db, 'movimientos_stock/mov1');
    const auditoriaRef = doc(db, 'auditoria_activos/aud_mov1');
    const recurso = await tx.get(recursoRef);
    const saldoAnterior = recurso.data().cantidadActual;
    tx.update(recursoRef, {
      cantidadActual: saldoGuardado,
      ultimoMovimientoId: 'mov1',
      ultimoMovimientoAuditoriaId: 'aud_mov1',
    });
    tx.set(movimientoRef, {
      movimientoId: 'mov1', activoAgroId: 'a1', recursoId: 'rec_stock',
      tipoMovimiento: 'entrada', cantidad: 5, unidad: 'kg',
      usuarioId: usuario, auditoriaId: 'aud_mov1',
      saldoAnterior, saldoNuevo,
    });
    tx.set(auditoriaRef, {
      eventoId: 'aud_mov1', activoId: 'a1', usuarioId: usuario,
      tipo: 'modificacion', modulo: 'stock', accion: 'registrar_movimiento_stock',
      elementoAfectado: 'rec_stock', referencia: 'mov1',
    });
  });

test('STOCK-01. El dueño registra un movimiento como lo hace la app (transacción completa) [PERMITIDO]', async () => {
  await cargarRecursoConSaldo();
  await assertSucceeds(movimientoComoLaApp(como(DUENO)));
});

test('STOCK-02. Un tercero NO registra un movimiento en un Activo ajeno [PROHIBIDO]', async () => {
  await cargarRecursoConSaldo();
  await assertFails(movimientoComoLaApp(como(OTRO), { usuario: OTRO }));
});

test('STOCK-03. NO se registra un movimiento a nombre de otro usuario [PROHIBIDO]', async () => {
  await cargarRecursoConSaldo();
  await assertFails(movimientoComoLaApp(como(DUENO), { usuario: COMPRADOR }));
});

test('STOCK-04. NO se acepta un saldo del recurso distinto al del movimiento [PROHIBIDO]', async () => {
  await cargarRecursoConSaldo();
  await assertFails(movimientoComoLaApp(como(DUENO), { saldoNuevo: 15, saldoGuardado: 20 }));
});

test('STOCK-05. NO se cambia el saldo de un recurso a mano, sin movimiento [PROHIBIDO]', async () => {
  await cargarRecursoConSaldo();
  await assertFails(updateDoc(doc(como(DUENO), 'recursos/rec_stock'), {
    cantidadActual: 999,
    ultimoMovimientoId: 'no_existe',
    ultimoMovimientoAuditoriaId: 'no_existe',
  }));
});

test('STOCK-06. Un movimiento NO se edita [PROHIBIDO]', async () => {
  await cargarMovimiento();
  await assertFails(updateDoc(doc(como(DUENO), 'movimientos_stock/m1'), { saldoNuevo: 1 }));
});

test('STOCK-07. Un movimiento NO se borra [PROHIBIDO]', async () => {
  await cargarMovimiento();
  await assertFails(deleteDoc(doc(como(DUENO), 'movimientos_stock/m1')));
});

test('STOCK-08. El dueño lee un movimiento de su Activo [PERMITIDO]', async () => {
  await cargarMovimiento();
  await assertSucceeds(getDoc(doc(como(DUENO), 'movimientos_stock/m1')));
});

test('STOCK-09. Un tercero NO lee un movimiento de un Activo ajeno [PROHIBIDO]', async () => {
  await cargarMovimiento();
  await assertFails(getDoc(doc(como(OTRO), 'movimientos_stock/m1')));
});

test('STOCK-10. El dueño lista los movimientos de su Activo [PERMITIDO]', async () => {
  await cargarMovimiento();
  const q = query(collection(como(DUENO), 'movimientos_stock'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('STOCK-11. Un tercero NO lista los movimientos de un Activo ajeno [PROHIBIDO]', async () => {
  await cargarMovimiento();
  const q = query(collection(como(OTRO), 'movimientos_stock'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

// ------------------------- PUB. PUBLICAR SOBRE EL RESUMEN PUBLICO -------------------------
// Repiten lo que hace la app: publicarActivo escribe en un mismo batch
// el expediente (activos_agro, privado) y el resumen (activos_publicos).
// El administrador aprueba desde la consola de Firebase.

const resumenDe = (estado, visible) => ({
  activoId: 'a1',
  nombre: 'Campo de prueba',
  descripcion: 'Campo para pruebas',
  tipoActivo: 'agricola',
  pais: 'Argentina',
  provincia: 'Buenos Aires',
  localidad: 'Carlos Tejedor',
  superficie: 3290,
  nivelConfianza: 40,
  madurezPorcentaje: 45,
  producciones: ['Ganadería de cría'],
  propietarioId: DUENO,
  estadoPublicacion: estado,
  visible: visible,
  ultimaActualizacion: new Date(),
});

const publicarComoLaApp = (uid) => {
  const db = como(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'activos_agro/a1'), {
    estadoPublicacion: 'pendienteRevision',
    visible: false,
  });
  batch.set(doc(db, 'activos_publicos/a1'), resumenDe('pendienteRevision', false));
  return batch.commit();
};

const aprobarComoAdmin = () => env.withSecurityRulesDisabled(async (ctx) => {
  await updateDoc(doc(ctx.firestore(), 'activos_publicos/a1'), {
    estadoPublicacion: 'publicado',
    visible: true,
  });
});

test('PUB-01. El dueño publica como la app (expediente + resumen pendiente) [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
});

// GAP-BROKER-01 (26/11/2026): el broker que cargó el campo también puede
// mandarlo a revisión; si el campo tiene dueño, las consultas van al dueño.
test('PUB-02. El broker manda a revisión el campo que cargó (contacto = dueño) [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(BROKER));
});

test('PUB-03. El dueño ve su resumen pendiente [PERMITIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await assertSucceeds(getDoc(doc(como(DUENO), 'activos_publicos/a1')));
});

test('PUB-04. Un comprador NO ve el resumen mientras está pendiente [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await assertFails(getDoc(doc(como(COMPRADOR), 'activos_publicos/a1')));
});

test('PUB-05. Aprobado por el admin, el comprador lo ve en el marketplace [PERMITIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await aprobarComoAdmin();
  const q = query(
    collection(como(COMPRADOR), 'activos_publicos'),
    where('estadoPublicacion', '==', 'publicado'),
    where('visible', '==', true),
  );
  await assertSucceeds(getDocs(q));
});

test('PUB-06. El comprador sigue sin poder leer el expediente privado [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await aprobarComoAdmin();
  await assertFails(getDoc(doc(como(COMPRADOR), 'activos_agro/a1')));
});

test('PUB-07. El dueño pausa como la app y deja de verse [PERMITIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await aprobarComoAdmin();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    estadoPublicacion: 'pausado',
    visible: false,
    ultimaActualizacion: new Date(),
  }));
  await assertFails(getDoc(doc(como(COMPRADOR), 'activos_publicos/a1')));
});

test('PUB-08. El dueño NO puede hacerse visible solo [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await assertFails(updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    visible: true,
  }));
});

test('PUB-09. El dueño vuelve a publicar después de pausar (vuelve a revisión) [PERMITIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await aprobarComoAdmin();
  await updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    estadoPublicacion: 'pausado', visible: false,
  });
  await assertSucceeds(publicarComoLaApp(DUENO));
});

test('PUB-10. Un tercero NO puede pausar el resumen de otro [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  await aprobarComoAdmin();
  await assertFails(updateDoc(doc(como(OTRO), 'activos_publicos/a1'), {
    estadoPublicacion: 'pausado', visible: false,
  }));
});

// ------------------------- OPOR. OPORTUNIDADES PRIVADAS (PASO 2) -------------------------
// Una oportunidad guarda montos, ubicacion exacta, documentos y evidencias.
// Solo la leen el admin y quien tiene el Activo. Antes del paso 2,
// cualquier usuario logueado leia las oportunidades 'activa' completas.

const oportunidadDe = (activoId) => ({
  oportunidadId: 'o1',
  creadorId: DUENO,
  titulo: 'Busco produccion de maiz',
  activoId: activoId,
  estado: 'activa',
  montoObjetivo: 100000,
  costosEstimados: 40000,
  ubicacionEspecifica: 'Lote 4, camino vecinal km 12',
  documentacion: ['doc_privado'],
});

const cargarOportunidad = () => cargar((db) =>
  setDoc(doc(db, 'oportunidades_agro/o1'), oportunidadDe('a1')));

test('OPOR-01. El dueño lee su oportunidad [PERMITIDO]', async () => {
  await cargarOportunidad();
  await assertSucceeds(getDoc(doc(como(DUENO), 'oportunidades_agro/o1')));
});

test('OPOR-02. Un tercero NO lee una oportunidad activa ajena (con montos y documentos) [PROHIBIDO]', async () => {
  await cargarOportunidad();
  await assertFails(getDoc(doc(como(OTRO), 'oportunidades_agro/o1')));
});

test('OPOR-03. Un tercero NO lista las oportunidades activas [PROHIBIDO]', async () => {
  await cargarOportunidad();
  const q = query(collection(como(OTRO), 'oportunidades_agro'), where('estado', '==', 'activa'));
  await assertFails(getDocs(q));
});

test('OPOR-04. El dueño lista las oportunidades de su Activo [PERMITIDO]', async () => {
  await cargarOportunidad();
  const q = query(collection(como(DUENO), 'oportunidades_agro'), where('activoId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('OPOR-05. El dueño crea una oportunidad de su Activo [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'oportunidades_agro/o2'), oportunidadDe('a1')));
});

test('OPOR-06. Un tercero NO crea una oportunidad en un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'oportunidades_agro/o2'), oportunidadDe('a1')));
});

test('OPOR-07. Sin Activo, un usuario NO crea una oportunidad (por ahora solo el admin) [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'oportunidades_agro/o2'), oportunidadDe(null)));
});

test('OPOR-08. El dueño NO puede mover una oportunidad a otro Activo [PROHIBIDO]', async () => {
  await cargarOportunidad();
  await assertFails(updateDoc(doc(como(DUENO), 'oportunidades_agro/o1'), { activoId: 'otro_activo' }));
});

test('OPOR-09. El administrador lee cualquier oportunidad [PERMITIDO]', async () => {
  await cargarOportunidad();
  await assertSucceeds(getDoc(doc(como(ADMIN), 'oportunidades_agro/o1')));
});

test('OPOR-10. El comprador tampoco lista las de un Activo ajeno filtrando por activoId [PROHIBIDO]', async () => {
  await cargarOportunidad();
  const q = query(collection(como(COMPRADOR), 'oportunidades_agro'), where('activoId', '==', 'a1'));
  await assertFails(getDocs(q));
});

// ------------------------- AUT. AUTORIZACIONES EN LAS REGLAS (PASO 3) -------------------------
// Un encargado puede trabajar sobre el Activo si el dueño le dio una
// autorización ACTIVA y VIGENTE para ese permiso y ese ámbito.
// Nombre armado del documento: activoId__usuario__permiso__ambito.

const ENCARGADO = 'encargado';
const AYER = new Date(Date.now() - 24 * 60 * 60 * 1000);
const MANANA = new Date(Date.now() + 24 * 60 * 60 * 1000);

const idAut = (permiso, ambito, usuario = ENCARGADO, activo = 'a1') =>
  `${activo}__${usuario}__${permiso}__${ambito}`;

const autorizacionDe = (permiso, ambito, extra = {}) => ({
  autorizacionId: idAut(permiso, ambito, extra.usuarioAutorizado ?? ENCARGADO, extra.activoId ?? 'a1'),
  activoId: 'a1',
  usuarioAutorizado: ENCARGADO,
  quienOtorga: DUENO,
  rol: 'encargado',
  permiso,
  ambito: { tipo: ambito, referenciaId: null, descripcion: null },
  fechaInicio: AYER,
  fechaFin: null,
  estado: 'activa',
  condiciones: [],
  puedeDelegar: false,
  fechaOtorgamiento: AYER,
  ...extra,
});

const darAutorizacion = (permiso, ambito, extra = {}) => cargar((db) =>
  setDoc(doc(db, 'autorizaciones_activos', idAut(permiso, ambito)), autorizacionDe(permiso, ambito, extra)));

const trabajoDe = (uid) => ({
  trabajoId: 't_enc', activoAgroId: 'a1', actividad: 'Siembra', estado: 'PLANIFICADO', responsableId: uid,
});

test('AUT-01. El encargado con permiso "crear trabajo" carga un trabajo [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'trabajo');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-02. Sin autorización, el encargado NO carga un trabajo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-03. Una autorización revocada NO sirve [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo', { estado: 'revocada' });
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-04. Una autorización vencida NO sirve [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo', { fechaFin: new Date(Date.now() - 60 * 60 * 1000) });
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-05. Una autorización que empieza mañana todavía NO sirve [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo', { fechaInicio: MANANA });
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-06. El permiso "ver" NO alcanza para crear [PROHIBIDO]', async () => {
  await darAutorizacion('ver', 'trabajo');
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-07. Con "ver trabajo", el encargado lista los trabajos del Activo [PERMITIDO]', async () => {
  await darAutorizacion('ver', 'trabajo');
  await cargar((db) => setDoc(doc(db, 'trabajos/t1'), trabajoDe(DUENO)));
  const q = query(collection(como(ENCARGADO), 'trabajos'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('AUT-08. El encargado registra stock como la app (ver + crear en recursos e inventario) [PERMITIDO]', async () => {
  await darAutorizacion('ver', 'recursosInventario');
  await darAutorizacion('crear', 'recursosInventario');
  await cargarRecursoConSaldo();
  await assertSucceeds(movimientoComoLaApp(como(ENCARGADO), { usuario: ENCARGADO }));
});

test('AUT-09. El encargado NO registra stock a nombre del dueño [PROHIBIDO]', async () => {
  await darAutorizacion('ver', 'recursosInventario');
  await darAutorizacion('crear', 'recursosInventario');
  await cargarRecursoConSaldo();
  await assertFails(movimientoComoLaApp(como(ENCARGADO), { usuario: DUENO }));
});

test('AUT-10. El encargado sube una evidencia con "crear evidencias" [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'evidencias');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'evidencias/e_enc'), { activoAgroId: 'a1', tipo: 'foto' }));
});

test('AUT-11. Autorizado en trabajos, el encargado NO lee el expediente privado [PROHIBIDO]', async () => {
  await darAutorizacion('ver', 'trabajo');
  await assertFails(getDoc(doc(como(ENCARGADO), 'activos_agro/a1')));
});

test('AUT-12. El encargado NO lee la auditoría del Activo [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo');
  await assertFails(getDoc(doc(como(ENCARGADO), 'auditoria_activos/au1')));
});

test('AUT-13. Una autorización para un lote puntual NO cuenta en V1 [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo', { ambito: { tipo: 'trabajo', referenciaId: 'lote-1', descripcion: null } });
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-14. El dueño da una autorización con el nombre armado [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('crear', 'trabajo')),
    autorizacionDe('crear', 'trabajo')));
});

test('AUT-15. NO se guarda una autorización con un nombre al azar [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'autorizaciones_activos/x7Gk2azar'),
    autorizacionDe('crear', 'trabajo', { autorizacionId: 'x7Gk2azar' })));
});

test('AUT-16. El encargado NO se da una autorización a sí mismo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(ENCARGADO), 'autorizaciones_activos', idAut('crear', 'trabajo')),
    autorizacionDe('crear', 'trabajo', { quienOtorga: ENCARGADO })));
});

test('AUT-17. El dueño revoca una autorización y deja de servir [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'trabajo');
  await assertSucceeds(updateDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('crear', 'trabajo')),
    { estado: 'revocada' }));
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

test('AUT-18. El dueño NO puede cambiarle el permiso a una autorización existente [PROHIBIDO]', async () => {
  await darAutorizacion('ver', 'trabajo');
  await assertFails(updateDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('ver', 'trabajo')),
    { permiso: 'crear' }));
});

test('AUT-19. Una autorización de otro Activo NO sirve para este [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'autorizaciones_activos', idAut('crear', 'trabajo', ENCARGADO, 'otro_activo')),
    autorizacionDe('crear', 'trabajo', { activoId: 'otro_activo' })));
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
});

// ------------------------- CAMPOS. ARCHIVO HISTÓRICO CONGELADO (PASO 5) -------------------------
// La colección vieja "campos" solo tenía datos de prueba. No se migra ni se
// borra: se puede leer lo que ya existe, pero nadie escribe desde la app.

const campoViejo = (estado = 'disponible') => ({
  propietarioId: DUENO, publicadorId: DUENO, tipoRelacion: 'propietario',
  nombre: 'Campo viejo', hectareas: 10, estadoPublicacion: estado,
});

const cargarCampoViejo = (estado) => cargar((db) =>
  setDoc(doc(db, 'campos/c_viejo'), campoViejo(estado)));

test('CAMPOS-01. El dueño lee su campo viejo [PERMITIDO]', async () => {
  await cargarCampoViejo('pausado');
  await assertSucceeds(getDoc(doc(como(DUENO), 'campos/c_viejo')));
});

test('CAMPOS-02. Un usuario logueado lee un campo viejo disponible (chats viejos) [PERMITIDO]', async () => {
  await cargarCampoViejo('disponible');
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'campos/c_viejo')));
});

test('CAMPOS-03. NO se crean campos nuevos en la colección vieja [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'campos/c_nuevo'), campoViejo()));
});

test('CAMPOS-04. El dueño NO modifica un campo viejo [PROHIBIDO]', async () => {
  await cargarCampoViejo('disponible');
  await assertFails(updateDoc(doc(como(DUENO), 'campos/c_viejo'), { nombre: 'Cambiado' }));
});

test('CAMPOS-05. El dueño NO borra un campo viejo (archivar no es borrar) [PROHIBIDO]', async () => {
  await cargarCampoViejo('disponible');
  await assertFails(deleteDoc(doc(como(DUENO), 'campos/c_viejo')));
});

test('CAMPOS-06. Un tercero NO lee un campo viejo que no estaba disponible [PROHIBIDO]', async () => {
  await cargarCampoViejo('pausado');
  await assertFails(getDoc(doc(como(OTRO), 'campos/c_viejo')));
});

test('CAMPOS-07. El administrador sí puede corregir un campo viejo [PERMITIDO]', async () => {
  await cargarCampoViejo('disponible');
  await assertSucceeds(updateDoc(doc(como(ADMIN), 'campos/c_viejo'), { nombre: 'Corregido' }));
});

// ------------------------- PROD. PRODUCCION (PASO 6a, GAP-PROD-01) -------------------------
// Unidades (donde), grupos (que) y eventos (que paso), colgados del Activo.
// Los ve y carga el dueño o quien tenga permiso en el ámbito "produccion".
// Los eventos son de solo agregar.

const HOY = new Date();

const unidadDe = (uid, extra = {}) => ({
  unidadId: 'u1', activoAgroId: 'a1', tipo: 'potrero', nombre: 'Potrero 1',
  superficieHa: null, capacidad: null, estado: 'activa', creadoPor: uid, fechaCreacion: HOY, ...extra,
});

const grupoDe = (uid, extra = {}) => ({
  grupoId: 'g1', activoAgroId: 'a1', actividad: 'ganaderia', nombre: 'Rodeo de cría',
  etapa: 'cria', tenencia: 'propios', modoIdentificacion: 'porLote', estado: 'activo',
  creadoPor: uid, fechaCreacion: HOY, ...extra,
});

const eventoProdDe = (uid, extra = {}) => ({
  eventoId: 'ev1', activoAgroId: 'a1', grupoId: 'g1', tipo: 'alta', cantidad: 10,
  categoria: 'ternero', origen: 'compra', fechaHecho: HOY, fechaCarga: HOY,
  cargadoPor: uid, estadoDato: 'declarado', evidenciaIds: [], ...extra,
});

const cargarUnidad = () => cargar((db) => setDoc(doc(db, 'unidades_productivas/u1'), unidadDe(DUENO)));
const cargarGrupo = () => cargar((db) => setDoc(doc(db, 'grupos_productivos/g1'), grupoDe(DUENO)));
const cargarEventoProd = () => cargar((db) => setDoc(doc(db, 'eventos_productivos/ev1'), eventoProdDe(DUENO)));

test('PROD-01. El dueño crea un potrero en su Activo [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'unidades_productivas/u1'), unidadDe(DUENO)));
});

test('PROD-02. Un tercero NO crea un potrero en un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'unidades_productivas/u1'), unidadDe(OTRO)));
});

test('PROD-03. NO se crea una unidad a nombre de otro usuario [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'unidades_productivas/u1'), unidadDe(OTRO)));
});

test('PROD-04. El dueño lista las unidades de su Activo [PERMITIDO]', async () => {
  await cargarUnidad();
  const q = query(collection(como(DUENO), 'unidades_productivas'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('PROD-05. Un tercero NO lista las unidades de un Activo ajeno [PROHIBIDO]', async () => {
  await cargarUnidad();
  const q = query(collection(como(OTRO), 'unidades_productivas'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('PROD-06. El dueño archiva un potrero (archivar no es borrar) [PERMITIDO]', async () => {
  await cargarUnidad();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'unidades_productivas/u1'), { estado: 'archivada' }));
});

test('PROD-07. Una unidad NO se pasa a otro Activo [PROHIBIDO]', async () => {
  await cargarUnidad();
  await assertFails(updateDoc(doc(como(DUENO), 'unidades_productivas/u1'), { activoAgroId: 'a2' }));
});

test('PROD-08. Una unidad NO se borra [PROHIBIDO]', async () => {
  await cargarUnidad();
  await assertFails(deleteDoc(doc(como(DUENO), 'unidades_productivas/u1')));
});

test('PROD-09. El dueño crea un rodeo en su Activo [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'grupos_productivos/g1'), grupoDe(DUENO)));
});

test('PROD-10. La tenencia de un rodeo NO se cambia a mano (va con un evento) [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(updateDoc(doc(como(DUENO), 'grupos_productivos/g1'), { tenencia: 'hoteleria' }));
});

test('PROD-11. El dueño registra un alta de 10 terneros [PERMITIDO]', async () => {
  await cargarGrupo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'), eventoProdDe(DUENO)));
});

test('PROD-12. Un evento NO se edita [PROHIBIDO]', async () => {
  await cargarGrupo();
  await cargarEventoProd();
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_productivos/ev1'), { cantidad: 100 }));
});

test('PROD-13. Un evento NO se borra [PROHIBIDO]', async () => {
  await cargarGrupo();
  await cargarEventoProd();
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_productivos/ev1')));
});

test('PROD-14. NO se registra un evento con un rodeo de otro Activo [PROHIBIDO]', async () => {
  await cargar(async (db) => {
    await setDoc(doc(db, 'activos_agro/a2'), { propietarioId: OTRO, nombre: 'Campo ajeno' });
    await setDoc(doc(db, 'grupos_productivos/g2'), grupoDe(OTRO, { grupoId: 'g2', activoAgroId: 'a2' }));
  });
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'), eventoProdDe(DUENO, { grupoId: 'g2' })));
});

test('PROD-15. NO se registra un evento de un tipo inventado [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'), eventoProdDe(DUENO, { tipo: 'inventado' })));
});

test('PROD-16. NO se registra una cantidad negativa [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'), eventoProdDe(DUENO, { cantidad: -5 })));
});

test('PROD-17. NO se registra un evento a nombre de otro usuario [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'), eventoProdDe(ENCARGADO)));
});

test('PROD-18. El encargado con "crear produccion" registra un evento [PERMITIDO]', async () => {
  await cargarGrupo();
  await darAutorizacion('crear', 'produccion');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev1'), eventoProdDe(ENCARGADO)));
});

test('PROD-19. Con permiso solo en trabajos, el encargado NO registra eventos [PROHIBIDO]', async () => {
  await cargarGrupo();
  await darAutorizacion('crear', 'trabajo');
  await assertFails(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev1'), eventoProdDe(ENCARGADO)));
});

test('PROD-20. Con "ver produccion" el encargado lista los eventos pero NO crea [PERMITIDO + PROHIBIDO]', async () => {
  await cargarGrupo();
  await cargarEventoProd();
  await darAutorizacion('ver', 'produccion');
  const q = query(collection(como(ENCARGADO), 'eventos_productivos'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
  await assertFails(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev2'), eventoProdDe(ENCARGADO, { eventoId: 'ev2' })));
});

// ------------------------- OPER. OPERACIONES PROTEGIDAS (PASO 7a, GAP-OPER-01) -------------------------
// La ficha del negocio (operaciones_protegidas) y lo que va pasando
// (eventos_operacion). Datos de plata: SOLO el dueño o quien tenga permiso
// en el ámbito "operaciones". Quien cargó el expediente (broker) NO entra.
// La operación se corrige en curso; cerrada queda fija. Los eventos son de solo agregar.

const AHORA_OPER = new Date();

const operacionDe = (uid, extra = {}) => ({
  operacionId: 'op1', activoAgroId: 'a1', creadoPor: uid, fechaCreacion: AHORA_OPER,
  producto: 'hacienda', descripcionProducto: null, cantidad: 40, unidad: 'cabezas', grupoId: null,
  importe: 15000000, moneda: 'ARS', formaPago: 'cheque',
  comprador: { nombre: 'Frigorifico Ejemplo SA', identificacionFiscal: '30-12345678-9',
    representanteNombre: 'Juan Perez', representanteCaracter: 'apoderado', facultadArchivoRuta: null },
  garantias: [], contratoArchivoRuta: null, estado: 'enCurso', fechaCierre: null, observaciones: null,
  ...extra,
});

const eventoOperDe = (uid, extra = {}) => ({
  eventoId: 'eo1', operacionId: 'op1', activoAgroId: 'a1', tipo: 'pagoAcordado',
  fechaHecho: AHORA_OPER, fechaCarga: AHORA_OPER, cargadoPor: uid, estadoDato: 'declarado',
  archivoRutas: [], medioPago: 'cheque', importe: 5000000, moneda: 'ARS',
  fechaVencimiento: MANANA, banco: 'Banco Ejemplo', numero: '00012345', ...extra,
});

const cargarOperacion = (extra = {}) =>
  cargar((db) => setDoc(doc(db, 'operaciones_protegidas/op1'), operacionDe(DUENO, extra)));
const cargarEventoOper = () =>
  cargar((db) => setDoc(doc(db, 'eventos_operacion/eo1'), eventoOperDe(DUENO)));

test('OPER-01. El dueño crea una operación protegida en su Activo [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), operacionDe(DUENO)));
});

test('OPER-02. Quien cargó el expediente (broker) NO crea ni lee operaciones [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(BROKER), 'operaciones_protegidas/op1'), operacionDe(BROKER)));
  await cargarOperacion();
  await assertFails(getDoc(doc(como(BROKER), 'operaciones_protegidas/op1')));
});

test('OPER-03. Un tercero NO crea una operación en un Activo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'operaciones_protegidas/op1'), operacionDe(OTRO)));
});

test('OPER-04. NO se crea una operación a nombre de otro usuario [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), operacionDe(ENCARGADO)));
});

test('OPER-05. Una operación NO nace cerrada [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), operacionDe(DUENO, { estado: 'cumplida' })));
});

test('OPER-06. NO se crea una operación con importe cero [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), operacionDe(DUENO, { importe: 0 })));
});

test('OPER-07. El dueño lista las operaciones de su Activo [PERMITIDO]', async () => {
  await cargarOperacion();
  const q = query(collection(como(DUENO), 'operaciones_protegidas'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('OPER-08. Un tercero NO lista las operaciones de un Activo ajeno [PROHIBIDO]', async () => {
  await cargarOperacion();
  const q = query(collection(como(OTRO), 'operaciones_protegidas'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('OPER-09. El dueño corrige el importe mientras está en curso [PERMITIDO]', async () => {
  await cargarOperacion();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), { importe: 16000000 }));
});

test('OPER-10. Una operación NO se pasa a otro Activo [PROHIBIDO]', async () => {
  await cargarOperacion();
  await assertFails(updateDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), { activoAgroId: 'a2' }));
});

test('OPER-11. El dueño cierra la operación como cumplida [PERMITIDO]', async () => {
  await cargarOperacion();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), { estado: 'cumplida', fechaCierre: AHORA_OPER }));
});

test('OPER-12. Una operación cerrada NO se modifica [PROHIBIDO]', async () => {
  await cargarOperacion({ estado: 'cumplida', fechaCierre: AHORA_OPER });
  await assertFails(updateDoc(doc(como(DUENO), 'operaciones_protegidas/op1'), { importe: 1 }));
});

test('OPER-13. Una operación NO se borra [PROHIBIDO]', async () => {
  await cargarOperacion();
  await assertFails(deleteDoc(doc(como(DUENO), 'operaciones_protegidas/op1')));
});

test('OPER-14. El dueño registra un cheque acordado [PERMITIDO]', async () => {
  await cargarOperacion();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(DUENO)));
});

test('OPER-15. Un evento de operación NO se edita [PROHIBIDO]', async () => {
  await cargarOperacion();
  await cargarEventoOper();
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_operacion/eo1'), { importe: 1 }));
});

test('OPER-16. Un evento de operación NO se borra [PROHIBIDO]', async () => {
  await cargarOperacion();
  await cargarEventoOper();
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_operacion/eo1')));
});

test('OPER-17. NO se registra un evento con una operación de otro Activo [PROHIBIDO]', async () => {
  await cargar(async (db) => {
    await setDoc(doc(db, 'activos_agro/a2'), { propietarioId: OTRO, nombre: 'Campo ajeno' });
    await setDoc(doc(db, 'operaciones_protegidas/op2'), operacionDe(OTRO, { operacionId: 'op2', activoAgroId: 'a2' }));
  });
  await assertFails(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(DUENO, { operacionId: 'op2' })));
});

test('OPER-18. NO se registran eventos en una operación cancelada [PROHIBIDO]', async () => {
  await cargarOperacion({ estado: 'cancelada', fechaCierre: AHORA_OPER });
  await assertFails(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(DUENO)));
});

test('OPER-19. NO se registra un evento de un tipo inventado [PROHIBIDO]', async () => {
  await cargarOperacion();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(DUENO, { tipo: 'inventado' })));
});

test('OPER-20. NO se registra un importe negativo [PROHIBIDO]', async () => {
  await cargarOperacion();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(DUENO, { importe: -5 })));
});

test('OPER-21. NO se registra un evento a nombre de otro usuario [PROHIBIDO]', async () => {
  await cargarOperacion();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_operacion/eo1'), eventoOperDe(ENCARGADO)));
});

test('OPER-22. El encargado con "crear operaciones" registra un evento [PERMITIDO]', async () => {
  await cargarOperacion();
  await darAutorizacion('crear', 'operaciones');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_operacion/eo1'), eventoOperDe(ENCARGADO)));
});

test('OPER-23. Con permiso solo en producción, el encargado NO ve las operaciones [PROHIBIDO]', async () => {
  await cargarOperacion();
  await darAutorizacion('ver', 'produccion');
  await assertFails(getDoc(doc(como(ENCARGADO), 'operaciones_protegidas/op1')));
});

test('OPER-24. Con "ver operaciones" el encargado lista los eventos pero NO crea [PERMITIDO + PROHIBIDO]', async () => {
  await cargarOperacion();
  await cargarEventoOper();
  await darAutorizacion('ver', 'operaciones');
  const q = query(collection(como(ENCARGADO), 'eventos_operacion'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
  await assertFails(setDoc(doc(como(ENCARGADO), 'eventos_operacion/eo2'), eventoOperDe(ENCARGADO, { eventoId: 'eo2' })));
});

// =====================================================================
// PROF. PROFESIONALES INVITADOS (AF-093, GAP-PROF-01, 12/11/2026)
// Invitación = autorización "crear" en "expedienteProductivo" con rol
// profesional. El profesional registra intervenciones (solo agregar) y
// NO lee el expediente.
// =====================================================================

const PROFESIONAL = 'profesional';

const invitarProfesional = (extra = {}) => cargar((db) =>
  setDoc(doc(db, 'autorizaciones_activos', idAut('crear', 'expedienteProductivo', PROFESIONAL)),
    autorizacionDe('crear', 'expedienteProductivo', {
      usuarioAutorizado: PROFESIONAL, rol: 'profesional', motivo: 'invitacion_profesional', ...extra,
    })));

const intervencionDe = (uid, extra = {}) => ({
  intervencionId: 'iv1', activoAgroId: 'a1', profesionalId: uid, profesionalNombre: 'Ing. Pérez',
  tipo: 'visita', descripcion: 'Recorrida del lote 3', fecha: new Date(), estado: 'declarado',
  fechaRegistro: new Date(), ...extra,
});

const cargarIntervencion = () => cargar((db) =>
  setDoc(doc(db, 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL)));

test('PROF-01. El profesional invitado registra una intervención [PERMITIDO]', async () => {
  await invitarProfesional();
  await assertSucceeds(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL)));
});

test('PROF-02. Sin invitación NO registra intervenciones [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL)));
});

test('PROF-03. Con la invitación revocada NO registra [PROHIBIDO]', async () => {
  await invitarProfesional({ estado: 'revocada' });
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL)));
});

test('PROF-04. NO registra a nombre de otro profesional [PROHIBIDO]', async () => {
  await invitarProfesional();
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(OTRO)));
});

test('PROF-05. NO registra un tipo inventado ni sin descripción [PROHIBIDO]', async () => {
  await invitarProfesional();
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL, { tipo: 'magia' })));
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL, { descripcion: '' })));
});

test('PROF-06. NO se carga como verificada [PROHIBIDO]', async () => {
  await invitarProfesional();
  await assertFails(setDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), intervencionDe(PROFESIONAL, { estado: 'verificado' })));
});

test('PROF-07. Una intervención NO se edita ni se borra [PROHIBIDO]', async () => {
  await invitarProfesional();
  await cargarIntervencion();
  await assertFails(updateDoc(doc(como(PROFESIONAL), 'intervenciones_profesionales/iv1'), { descripcion: 'otra cosa' }));
  await assertFails(deleteDoc(doc(como(DUENO), 'intervenciones_profesionales/iv1')));
});

test('PROF-08. El dueño ve las intervenciones de su campo [PERMITIDO]', async () => {
  await cargarIntervencion();
  const q = query(collection(como(DUENO), 'intervenciones_profesionales'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('PROF-09. Otro usuario NO ve las intervenciones [PROHIBIDO]', async () => {
  await cargarIntervencion();
  await assertFails(getDoc(doc(como(OTRO), 'intervenciones_profesionales/iv1')));
  const q = query(collection(como(OTRO), 'intervenciones_profesionales'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('PROF-10. El profesional ve SUS intervenciones del campo [PERMITIDO]', async () => {
  await invitarProfesional();
  await cargarIntervencion();
  const q = query(collection(como(PROFESIONAL), 'intervenciones_profesionales'),
    where('activoAgroId', '==', 'a1'), where('profesionalId', '==', PROFESIONAL));
  await assertSucceeds(getDocs(q));
});

test('PROF-11. El profesional NO lee el expediente del campo [PROHIBIDO]', async () => {
  await invitarProfesional();
  await assertFails(getDoc(doc(como(PROFESIONAL), 'activos_agro/a1')));
});

test('PROF-12. El profesional lista SUS invitaciones [PERMITIDO]', async () => {
  await invitarProfesional();
  const q = query(collection(como(PROFESIONAL), 'autorizaciones_activos'), where('usuarioAutorizado', '==', PROFESIONAL));
  await assertSucceeds(getDocs(q));
});

test('PROF-13. El profesional NO lista las autorizaciones de un campo [PROHIBIDO]', async () => {
  await invitarProfesional();
  const q = query(collection(como(PROFESIONAL), 'autorizaciones_activos'), where('activoId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('PROF-14. El dueño lista las autorizaciones de su campo [PERMITIDO]', async () => {
  await invitarProfesional();
  const q = query(collection(como(DUENO), 'autorizaciones_activos'), where('activoId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('PROF-15. Otro usuario NO lista las autorizaciones del campo [PROHIBIDO]', async () => {
  await invitarProfesional();
  const q = query(collection(como(OTRO), 'autorizaciones_activos'), where('activoId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('PROF-16. El dueño invita a un profesional con el nombre armado [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('crear', 'expedienteProductivo', PROFESIONAL)),
    autorizacionDe('crear', 'expedienteProductivo', { usuarioAutorizado: PROFESIONAL, rol: 'profesional' })));
});

// =====================================================================
// MOV. TRASLADOS (AF-089, GAP-MOV-01, 12/11/2026)
// Una colección para todas las actividades. Dueño o autorizado en
// "movimientos". Solo cambia estado y lo recibido; no se borra.
// =====================================================================

const trasladoDe = (uid, extra = {}) => ({
  movimientoId: 'mv1', activoAgroId: 'a1', actividad: 'ganaderia',
  destinoActivoId: null, destinoDescripcion: 'Feedlot Los Aromos',
  carga: 'Novillos', cantidadDeclarada: 50, unidad: 'cabezas', cantidadRecibida: null,
  transportista: 'Transporte Pérez', patente: 'AB123CD', guia: 'DTe 12345',
  fechaSalida: new Date(), fechaEntrega: null, estado: 'programado',
  grupoId: null, observaciones: null, cargadoPor: uid, fechaCarga: new Date(),
  estadoDato: 'declarado', ...extra,
});

const cargarTraslado = (extra = {}) => cargar((db) =>
  setDoc(doc(db, 'movimientos/mv1'), trasladoDe(DUENO, extra)));

test('MOV-01. El dueño registra un traslado [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO)));
});

test('MOV-02. Otro usuario NO registra traslados en un campo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'movimientos/mv1'), trasladoDe(OTRO)));
});

test('MOV-03. El broker (quien cargó el expediente) NO ve ni carga traslados [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(BROKER), 'movimientos/mv1'), trasladoDe(BROKER)));
  await cargarTraslado();
  await assertFails(getDoc(doc(como(BROKER), 'movimientos/mv1')));
});

test('MOV-04. NO se registra a nombre de otro usuario [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(ENCARGADO)));
});

test('MOV-05. NO se registra con actividad inventada, cantidad cero o sin destino [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO, { actividad: 'astronautica' })));
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO, { cantidadDeclarada: 0 })));
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO, { destinoDescripcion: '' })));
});

// GAP-PROD-02 (18/11/2026): aves y peces sobre el mismo núcleo.
test('MOV-05b. Se registran traslados de aves y de peces [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'movimientos/mv1'),
    trasladoDe(DUENO, { actividad: 'avicultura', carga: 'Parrilleros', cantidadDeclarada: 5000, unidad: 'unidades' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'movimientos/mv2'),
    trasladoDe(DUENO, { movimientoId: 'mv2', actividad: 'piscicultura', carga: 'Alevines', cantidadDeclarada: 200, unidad: 'kg' })));
});

test('PROD-AVES. Galpón con parrilleros y estanque con alevines: alta, muerte y pesaje [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'unidades_productivas/u1'),
    unidadDe(DUENO, { tipo: 'galpon', nombre: 'Galpón 1' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'unidades_productivas/u2'),
    unidadDe(DUENO, { unidadId: 'u2', tipo: 'estanque', nombre: 'Estanque 2' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'grupos_productivos/g1'),
    grupoDe(DUENO, { actividad: 'avicultura', nombre: 'Galpón 1 parrilleros', etapa: null, tenencia: 'desconocida' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'grupos_productivos/g2'),
    grupoDe(DUENO, { grupoId: 'g2', actividad: 'piscicultura', nombre: 'Estanque 2 tilapias', etapa: null, tenencia: 'desconocida' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev1'),
    eventoProdDe(DUENO, { categoria: 'parrilleros', cantidad: 5000, unidadId: 'u1' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev2'),
    eventoProdDe(DUENO, { eventoId: 'ev2', tipo: 'baja', motivo: 'muerte', origen: null, categoria: 'parrilleros', cantidad: 40 })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev3'),
    eventoProdDe(DUENO, { eventoId: 'ev3', grupoId: 'g2', tipo: 'pesaje', origen: null, categoria: 'alevines', cantidad: null, pesoPromedioKg: 0.35 })));
});

test('MOV-06. NO se registra ya entregado ni como verificado [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO, { estado: 'entregado' })));
  await assertFails(setDoc(doc(como(DUENO), 'movimientos/mv1'), trasladoDe(DUENO, { estadoDato: 'verificado' })));
});

test('MOV-07. El dueño marca "en camino" y después "entregado" con lo recibido [PERMITIDO]', async () => {
  await cargarTraslado();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { estado: 'enCamino', actualizadoPor: DUENO, fechaActualizacion: new Date() }));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { estado: 'entregado', cantidadRecibida: 48, fechaEntrega: new Date(), actualizadoPor: DUENO, fechaActualizacion: new Date() }));
});

test('MOV-08. NO se cambia la cantidad declarada ni el destino [PROHIBIDO]', async () => {
  await cargarTraslado();
  await assertFails(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { cantidadDeclarada: 10, actualizadoPor: DUENO }));
  await assertFails(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { destinoDescripcion: 'Otro lugar', actualizadoPor: DUENO }));
});

test('MOV-09. Un traslado entregado o cancelado ya NO cambia [PROHIBIDO]', async () => {
  await cargarTraslado({ estado: 'entregado' });
  await assertFails(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { estado: 'cancelado', actualizadoPor: DUENO, fechaActualizacion: new Date() }));
});

test('MOV-10. NO se anota una cantidad recibida negativa [PROHIBIDO]', async () => {
  await cargarTraslado();
  await assertFails(updateDoc(doc(como(DUENO), 'movimientos/mv1'),
    { estado: 'entregado', cantidadRecibida: -3, fechaEntrega: new Date(), actualizadoPor: DUENO, fechaActualizacion: new Date() }));
});

test('MOV-11. Un traslado NO se borra [PROHIBIDO]', async () => {
  await cargarTraslado();
  await assertFails(deleteDoc(doc(como(DUENO), 'movimientos/mv1')));
});

test('MOV-12. El dueño lista los traslados de su campo [PERMITIDO]', async () => {
  await cargarTraslado();
  const q = query(collection(como(DUENO), 'movimientos'), where('activoAgroId', '==', 'a1'));
  await assertSucceeds(getDocs(q));
});

test('MOV-13. Otro usuario NO lista los traslados del campo [PROHIBIDO]', async () => {
  await cargarTraslado();
  const q = query(collection(como(OTRO), 'movimientos'), where('activoAgroId', '==', 'a1'));
  await assertFails(getDocs(q));
});

test('MOV-14. El encargado con "crear movimientos" registra un traslado [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'movimientos');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'movimientos/mv1'), trasladoDe(ENCARGADO)));
});

test('MOV-15. Con permiso solo en producción, el encargado NO ve los traslados [PROHIBIDO]', async () => {
  await cargarTraslado();
  await darAutorizacion('ver', 'produccion');
  await assertFails(getDoc(doc(como(ENCARGADO), 'movimientos/mv1')));
});

test('MOV-16. El encargado con "modificar movimientos" marca entregado a su nombre [PERMITIDO]', async () => {
  await cargarTraslado();
  await darAutorizacion('modificar', 'movimientos');
  await assertSucceeds(updateDoc(doc(como(ENCARGADO), 'movimientos/mv1'),
    { estado: 'entregado', cantidadRecibida: 50, fechaEntrega: new Date(), actualizadoPor: ENCARGADO, fechaActualizacion: new Date() }));
});

// =====================================================================
// AGRO. AGRICULTURA (GAP-AGRO-01, 12/11/2026)
// Reutiliza grupos y eventos productivos: siembra y cosecha.
// =====================================================================

const cargarCultivo = () => cargar((db) =>
  setDoc(doc(db, 'grupos_productivos/cul1'), {
    grupoId: 'cul1', activoAgroId: 'a1', actividad: 'agricultura', nombre: 'Soja 2026/27',
    cultivo: 'soja', campania: '2026/27', estado: 'activo', creadoPor: DUENO, fechaCreacion: new Date(),
  }));

const eventoAgroDe = (extra = {}) => ({
  eventoId: 'ev_agro', activoAgroId: 'a1', grupoId: 'cul1', unidadId: 'lote3',
  tipo: 'siembra', fechaHecho: new Date(), fechaCarga: new Date(), cargadoPor: DUENO,
  estadoDato: 'declarado', superficieHa: 100, ...extra,
});

test('AGRO-01. El dueño crea un cultivo de la campaña [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'grupos_productivos/cul1'), {
    grupoId: 'cul1', activoAgroId: 'a1', actividad: 'agricultura', nombre: 'Soja 2026/27',
    cultivo: 'soja', campania: '2026/27', estado: 'activo', creadoPor: DUENO, fechaCreacion: new Date(),
  }));
});

test('AGRO-02. El dueño registra una siembra [PERMITIDO]', async () => {
  await cargarCultivo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'), eventoAgroDe()));
});

test('AGRO-03. El dueño registra una cosecha en toneladas [PERMITIDO]', async () => {
  await cargarCultivo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'),
    eventoAgroDe({ tipo: 'cosecha', cantidadObtenida: 350.5, unidadMedida: 'tn', humedad: 13.5 })));
});

test('AGRO-04. NO se registran hectáreas en cero o negativas [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'), eventoAgroDe({ superficieHa: 0 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'), eventoAgroDe({ superficieHa: -5 })));
});

test('AGRO-05. NO se registra una cosecha negativa, unidad inventada o humedad imposible [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'),
    eventoAgroDe({ tipo: 'cosecha', cantidadObtenida: -1, unidadMedida: 'tn' })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'),
    eventoAgroDe({ tipo: 'cosecha', cantidadObtenida: 10, unidadMedida: 'bolsones' })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'),
    eventoAgroDe({ tipo: 'cosecha', cantidadObtenida: 10, unidadMedida: 'tn', humedad: 140 })));
});

test('AGRO-06. Otro usuario NO registra siembras en un campo ajeno [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(OTRO), 'eventos_productivos/ev_agro'), eventoAgroDe({ cargadoPor: OTRO })));
});

test('AGRO-07. Una siembra NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargarCultivo();
  await cargar((db) => setDoc(doc(db, 'eventos_productivos/ev_agro'), eventoAgroDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_productivos/ev_agro'), { superficieHa: 200 }));
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_productivos/ev_agro')));
});

test('AGRO-08. El encargado con "crear producción" registra una cosecha [PERMITIDO]', async () => {
  await cargarCultivo();
  await darAutorizacion('crear', 'produccion');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev_agro'),
    eventoAgroDe({ tipo: 'cosecha', cantidadObtenida: 300, unidadMedida: 'tn', cargadoPor: ENCARGADO })));
});

// =====================================================================
// MON. MONITOREO (GAP-MON-01, 13/11/2026)
// Un monitoreo es un evento productivo más: solo agregar.
// =====================================================================

const monitoreoDe = (extra = {}) => eventoAgroDe({
  eventoId: 'ev_mon', tipo: 'monitoreo', superficieHa: null,
  objetivoMonitoreo: 'plaga', nivel: 'alto', fuenteDato: 'recorrida',
  observaciones: 'Chinche verde en el borde del lote', ...extra,
});

test('MON-01. El dueño registra un monitoreo [PERMITIDO]', async () => {
  await cargarCultivo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe()));
});

test('MON-02. NO se registra un monitoreo sin nivel, sin fuente o sin qué se miró [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ nivel: null })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ fuenteDato: null })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ objetivoMonitoreo: null })));
});

test('MON-03. NO se aceptan nivel, fuente u objetivo inventados [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ nivel: 'gravisimo' })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ fuenteDato: 'me dijeron' })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), monitoreoDe({ objetivoMonitoreo: 'ovni' })));
});

test('MON-04. Otro usuario NO registra monitoreos en un campo ajeno [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(OTRO), 'eventos_productivos/ev_mon'), monitoreoDe({ cargadoPor: OTRO })));
});

test('MON-05. Un monitoreo NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargarCultivo();
  await cargar((db) => setDoc(doc(db, 'eventos_productivos/ev_mon'), monitoreoDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_productivos/ev_mon'), { nivel: 'bajo' }));
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_productivos/ev_mon')));
});

test('MON-06. El encargado con "crear producción" registra un monitoreo [PERMITIDO]', async () => {
  await cargarCultivo();
  await darAutorizacion('crear', 'produccion');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev_mon'),
    monitoreoDe({ cargadoPor: ENCARGADO, fuenteDato: 'dron' })));
});

// =====================================================================
// APLI. APLICACION TERRESTRE (GAP-APLI-01, 13/11/2026)
// Una aplicacion es un evento productivo mas: solo agregar.
// =====================================================================

const aplicacionDe = (extra = {}) => eventoAgroDe({
  eventoId: 'ev_apli', tipo: 'aplicacion', superficieHa: 80,
  tratamiento: 'Glifosato 66%', dosis: '2 l/ha', responsable: 'Contratista Pérez',
  recetaNumero: 'RA-1234', vientoKmh: 8, temperatura: 24, humedadAmbiente: 65, ...extra,
});

test('APLI-01. El dueño registra una aplicación [PERMITIDO]', async () => {
  await cargarCultivo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe()));
});

test('APLI-02. NO se registra una aplicación sin hectáreas, sin producto o sin dosis [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ superficieHa: null })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ tratamiento: '' })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ dosis: null })));
});

test('APLI-03. NO se aceptan viento negativo, temperatura o humedad imposibles [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ vientoKmh: -3 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ temperatura: 90 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), aplicacionDe({ humedadAmbiente: 130 })));
});

test('APLI-04. Otro usuario NO registra aplicaciones en un campo ajeno [PROHIBIDO]', async () => {
  await cargarCultivo();
  await assertFails(setDoc(doc(como(OTRO), 'eventos_productivos/ev_apli'), aplicacionDe({ cargadoPor: OTRO })));
});

test('APLI-05. Una aplicación NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargarCultivo();
  await cargar((db) => setDoc(doc(db, 'eventos_productivos/ev_apli'), aplicacionDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_productivos/ev_apli'), { dosis: '1 l/ha' }));
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_productivos/ev_apli')));
});

test('APLI-06. El encargado con "crear producción" registra una aplicación con viento alto [PERMITIDO]', async () => {
  await cargarCultivo();
  await darAutorizacion('crear', 'produccion');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev_apli'),
    aplicacionDe({ cargadoPor: ENCARGADO, vientoKmh: 22 })));
});

// =====================================================================
// PESO. PESAJE (GAP-PESO-01, 13/11/2026)
// Un pesaje es un evento productivo mas: solo agregar.
// =====================================================================

const pesajeDe = (uid = DUENO, extra = {}) => eventoProdDe(uid, {
  eventoId: 'ev_peso', tipo: 'pesaje', origen: null, cantidad: 40,
  categoria: 'novillo', pesoPromedioKg: 320, ...extra,
});

test('PESO-01. El dueño registra un pesaje [PERMITIDO]', async () => {
  await cargarGrupo();
  await assertSucceeds(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe()));
});

test('PESO-02. NO se registra un pesaje sin peso [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe(DUENO, { pesoPromedioKg: null })));
});

test('PESO-03. NO se aceptan pesos de 0, negativos, de mas de 2000 kg o en texto [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe(DUENO, { pesoPromedioKg: 0 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe(DUENO, { pesoPromedioKg: -5 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe(DUENO, { pesoPromedioKg: 3200 })));
  await assertFails(setDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), pesajeDe(DUENO, { pesoPromedioKg: '320' })));
});

test('PESO-04. Otro usuario NO registra pesajes en un campo ajeno [PROHIBIDO]', async () => {
  await cargarGrupo();
  await assertFails(setDoc(doc(como(OTRO), 'eventos_productivos/ev_peso'), pesajeDe(OTRO)));
});

test('PESO-05. Un pesaje NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargarGrupo();
  await cargar((db) => setDoc(doc(db, 'eventos_productivos/ev_peso'), pesajeDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'eventos_productivos/ev_peso'), { pesoPromedioKg: 400 }));
  await assertFails(deleteDoc(doc(como(DUENO), 'eventos_productivos/ev_peso')));
});

test('PESO-06. El encargado con "crear producción" registra un pesaje sin cantidad ni categoría [PERMITIDO]', async () => {
  await cargarGrupo();
  await darAutorizacion('crear', 'produccion');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'eventos_productivos/ev_peso'),
    pesajeDe(ENCARGADO, { cantidad: null, categoria: null })));
});

// =====================================================================
// STOCK. STOCK E INSUMOS (GAP-STOCK-01, 13/11/2026)
// El producto nace con saldo 0; el stock inicial entra como movimiento.
// =====================================================================

const productoDe = (extra = {}) => ({
  recursoId: 'rec_gli', activoAgroId: 'a1', tipo: 'agroquimico', nombre: 'Glifosato 66%',
  descripcion: '', unidad: 'l', cantidadActual: 0, cantidadMinima: 20, estado: 'disponible', ...extra,
});

test('STOCK-01. El dueño crea un producto con saldo 0 [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'recursos/rec_gli'), productoDe()));
});

test('STOCK-02. NO se crea un producto con saldo inicial sin movimiento [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'recursos/rec_gli'), productoDe({ cantidadActual: 500 })));
});

test('STOCK-03. NO se crea un producto sin nombre [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'recursos/rec_gli'), productoDe({ nombre: '' })));
  const { nombre, ...sinNombre } = productoDe();
  await assertFails(setDoc(doc(como(DUENO), 'recursos/rec_gli'), sinNombre));
});

test('STOCK-04. El encargado con "crear recursos e inventario" crea un producto [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'recursosInventario');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'recursos/rec_gli'), productoDe()));
});

test('STOCK-05. Otro usuario NO crea productos en un campo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), 'recursos/rec_gli'), productoDe()));
});

// =====================================================================
// ECO. GASTOS (GAP-ECO-01, 13/11/2026)
// Datos de plata: dueño o ámbito "economia". Solo agregar.
// =====================================================================

const gastoDe = (extra = {}) => ({
  gastoId: 'g1', activoAgroId: 'a1', fecha: new Date(), fechaCarga: new Date(),
  cargadoPor: DUENO, monto: 150000, moneda: 'ARS', categoria: 'combustible',
  actividad: 'agricultura', estadoDato: 'declarado', ...extra,
});

test('ECO-01. El dueño registra un gasto [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe()));
});

test('ECO-02. NO se registra un gasto con monto cero o negativo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ monto: 0 })));
  await assertFails(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ monto: -10 })));
});

test('ECO-03. Una corrección con monto 0 anula un gasto [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'gastos/g2'),
    gastoDe({ gastoId: 'g2', monto: 0, corrigeGastoId: 'g1' })));
});

test('ECO-04. NO se aceptan moneda, categoría o actividad inventadas [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ moneda: 'EUR' })));
  await assertFails(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ categoria: 'vacaciones' })));
  await assertFails(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ actividad: 'mineria' })));
  // 18/12/2026: Apicultura es una actividad permitida.
  await assertSucceeds(setDoc(doc(como(DUENO), 'gastos/g1'), gastoDe({ actividad: 'apicultura' })));
});

test('ECO-05. El broker que cargó el expediente NO ve ni carga gastos [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'gastos/g1'), gastoDe()));
  await assertFails(getDoc(doc(como(BROKER), 'gastos/g1')));
  await assertFails(setDoc(doc(como(BROKER), 'gastos/g3'), gastoDe({ gastoId: 'g3', cargadoPor: BROKER })));
});

test('ECO-06. Un gasto NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'gastos/g1'), gastoDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'gastos/g1'), { monto: 1 }));
  await assertFails(deleteDoc(doc(como(DUENO), 'gastos/g1')));
});

test('ECO-07. El encargado con "crear economía" registra un gasto [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'economia');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'gastos/g1'), gastoDe({ cargadoPor: ENCARGADO })));
});

test('ECO-08. Otro usuario NO ve gastos de un campo ajeno [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'gastos/g1'), gastoDe()));
  await assertFails(getDoc(doc(como(OTRO), 'gastos/g1')));
});

// =====================================================================
// TERR. HISTORIA DEL TERRITORIO (AF-109, GAP-TERR-02, 16/11/2026)
// Carga el dueño o el ámbito "territorio"; ve también el profesional
// invitado ("crear" en "expedienteProductivo"). El broker no. Solo agregar.
// =====================================================================

const cambioTerrDe = (extra = {}) => ({
  cambioId: 'ct1', activoAgroId: 'a1', tipo: 'desmonte',
  fechaDesde: new Date('2018-03-15'), fechaHasta: null,
  descripcion: 'Se desmontaron 80 ha del monte del fondo',
  realizadoPor: 'El dueño anterior', fuente: 'vecino',
  archivoRuta: null, estadoDato: 'declarado', corrigeCambioId: null,
  cargadoPor: DUENO, fechaCarga: new Date(), ...extra,
});

test('TERR-01. El dueño carga un cambio del territorio [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'), cambioTerrDe()));
});

test('TERR-02. Con archivo queda "con documento" [PERMITIDO]; "con documento" sin archivo o "verificado" [PROHIBIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'cambios_territorio/ct2'),
    cambioTerrDe({ cambioId: 'ct2', archivoRuta: 'activos/a1/territorio/ct2/plano.pdf', estadoDato: 'conDocumento' })));
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct3'),
    cambioTerrDe({ cambioId: 'ct3', estadoDato: 'conDocumento' })));
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct4'),
    cambioTerrDe({ cambioId: 'ct4', estadoDato: 'verificado' })));
});

test('TERR-03. NO se aceptan tipo o fuente inventados, ni sin descripción [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'), cambioTerrDe({ tipo: 'mina' })));
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'), cambioTerrDe({ fuente: 'rumor' })));
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'), cambioTerrDe({ descripcion: '' })));
});

test('TERR-04. NO se acepta "hasta" antes de "desde" [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'),
    cambioTerrDe({ fechaHasta: new Date('2017-01-01') })));
});

test('TERR-05. NO se carga a nombre de otro ni con otro ID [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct1'), cambioTerrDe({ cargadoPor: OTRO })));
  await assertFails(setDoc(doc(como(DUENO), 'cambios_territorio/ct9'), cambioTerrDe()));
});

test('TERR-06. Un cambio NO se edita ni se borra [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'cambios_territorio/ct1'), cambioTerrDe()));
  await assertFails(updateDoc(doc(como(DUENO), 'cambios_territorio/ct1'), { descripcion: 'otra cosa' }));
  await assertFails(deleteDoc(doc(como(DUENO), 'cambios_territorio/ct1')));
});

test('TERR-07. Una corrección se carga como registro nuevo [PERMITIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'cambios_territorio/ct1'), cambioTerrDe()));
  await assertSucceeds(setDoc(doc(como(DUENO), 'cambios_territorio/ct2'),
    cambioTerrDe({ cambioId: 'ct2', descripcion: 'Eran 60 ha, no 80', corrigeCambioId: 'ct1' })));
});

test('TERR-08. El encargado con "crear territorio" carga un cambio [PERMITIDO]', async () => {
  await darAutorizacion('crear', 'territorio');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'cambios_territorio/ct1'), cambioTerrDe({ cargadoPor: ENCARGADO })));
});

test('TERR-09. El profesional invitado VE la historia pero NO carga [PERMITIDO / PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'expedienteProductivo');
  await cargar((db) => setDoc(doc(db, 'cambios_territorio/ct1'), cambioTerrDe()));
  await assertSucceeds(getDoc(doc(como(ENCARGADO), 'cambios_territorio/ct1')));
  await assertSucceeds(getDocs(query(collection(como(ENCARGADO), 'cambios_territorio'), where('activoAgroId', '==', 'a1'))));
  await assertFails(setDoc(doc(como(ENCARGADO), 'cambios_territorio/ct2'),
    cambioTerrDe({ cambioId: 'ct2', cargadoPor: ENCARGADO })));
});

test('TERR-10. El broker y otros usuarios NO ven ni cargan [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, 'cambios_territorio/ct1'), cambioTerrDe()));
  await assertFails(getDoc(doc(como(BROKER), 'cambios_territorio/ct1')));
  await assertFails(getDoc(doc(como(OTRO), 'cambios_territorio/ct1')));
  await assertFails(setDoc(doc(como(BROKER), 'cambios_territorio/ct2'),
    cambioTerrDe({ cambioId: 'ct2', cargadoPor: BROKER })));
});

// =====================================================================
// SEG. COLECCIONES VIEJAS (GAP-SEG-01 y GAP-SEG-02, 16/11/2026)
// inversiones y publicaciones_inversion: congeladas (solo admin escribe).
// solicitudes_contacto: endurecida (GAP-SEG-02), sigue en uso.
// =====================================================================

const cargarViejas = () => cargar(async (db) => {
  await setDoc(doc(db, 'solicitudes_contacto/s1'),
    { campoId: 'a1', interesadoId: COMPRADOR, propietarioId: DUENO, tipoInteres: 'compra', estado: 'pendiente' });
  await setDoc(doc(db, 'publicaciones_inversion/pi1'),
    { campoId: 'a1', propietarioId: DUENO, titulo: 'Siembra', estado: 'activa', montoObjetivo: 1000, montoRecaudado: 0 });
  await setDoc(doc(db, 'inversiones/i1'),
    { inversorId: COMPRADOR, publicacionId: 'pi1', monto: 100, porcentaje: 1, estado: 'activa' });
});

test('SEG-01. Las partes siguen leyendo lo que ya existe [PERMITIDO]', async () => {
  await cargarViejas();
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s1')));
  await assertSucceeds(getDoc(doc(como(DUENO), 'solicitudes_contacto/s1')));
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'inversiones/i1')));
  await assertSucceeds(getDoc(doc(como(DUENO), 'publicaciones_inversion/pi1')));
});

const pedidoDe = (extra = {}) => ({
  campoId: 'p1', interesadoId: COMPRADOR, propietarioId: DUENO, tipoInteres: 'inversion',
  estado: 'pendiente', chatId: null, fechaCreacion: new Date(),
  // GAP-MERC-01 Parte C: el nombre que comparte el interesado.
  interesadoNombre: 'Comprador de prueba', ...extra,
});

test('SEG-02. El interesado manda un pedido de contacto sobre un campo publicado [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s2'), pedidoDe()));
});

test('SEG-02b. NO se manda inventando al dueño, sobre algo no publicado, ya aceptado o a nombre de otro [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s3'), pedidoDe({ propietarioId: OTRO })));
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s4'), pedidoDe({ campoId: 'p2' })));
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s5'), pedidoDe({ estado: 'aceptada' })));
  await assertFails(setDoc(doc(como(OTRO), 'solicitudes_contacto/s6'), pedidoDe()));
  await assertFails(setDoc(doc(como(DUENO), 'solicitudes_contacto/s7'), pedidoDe({ interesadoId: DUENO })));
});

test('SEG-03. El interesado NO acepta su propio pedido; el dueño sí, con el chat; nadie borra', async () => {
  await cargarViejas();
  await assertFails(updateDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s1'), { estado: 'aceptada' }));
  await assertFails(updateDoc(doc(como(DUENO), 'solicitudes_contacto/s1'), { estado: 'aceptada', propietarioId: OTRO }));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'solicitudes_contacto/s1'), { estado: 'aceptada', chatId: 'c1' }));
  await assertFails(deleteDoc(doc(como(DUENO), 'solicitudes_contacto/s1')));
});

test('SEG-03b. El interesado puede cancelar; un pedido rechazado ya no cambia', async () => {
  await cargarViejas();
  await assertSucceeds(updateDoc(doc(como(COMPRADOR), 'solicitudes_contacto/s1'), { estado: 'cancelada' }));
  await cargar((db) => setDoc(doc(db, 'solicitudes_contacto/s8'), pedidoDe({ estado: 'rechazada' })));
  await assertFails(updateDoc(doc(como(DUENO), 'solicitudes_contacto/s8'), { estado: 'aceptada' }));
});

test('SEG-04. Nadie publica un pedido de inversión desde la app, ni "activa" ni en un campo ajeno [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'publicaciones_inversion/pi2'),
    { campoId: 'a1', propietarioId: DUENO, estado: 'activa', montoObjetivo: 1000, montoRecaudado: 0 }));
  await assertFails(setDoc(doc(como(OTRO), 'publicaciones_inversion/pi3'),
    { campoId: 'a1', propietarioId: OTRO, estado: 'activa', montoObjetivo: 1000, montoRecaudado: 0 }));
});

test('SEG-05. Un pedido de inversión NO se cambia ni se borra [PROHIBIDO]', async () => {
  await cargarViejas();
  await assertFails(updateDoc(doc(como(DUENO), 'publicaciones_inversion/pi1'), { montoRecaudado: 999999 }));
  await assertFails(deleteDoc(doc(como(DUENO), 'publicaciones_inversion/pi1')));
});

test('SEG-06. Nadie anota inversiones desde la app [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(COMPRADOR), 'inversiones/i2'),
    { inversorId: COMPRADOR, publicacionId: 'pi1', monto: 100, porcentaje: 50, estado: 'activa' }));
});

test('SEG-07. Otros NO leen inversiones ajenas ni pedidos de contacto ajenos [PROHIBIDO]', async () => {
  await cargarViejas();
  await assertFails(getDoc(doc(como(OTRO), 'inversiones/i1')));
  await assertFails(getDoc(doc(como(OTRO), 'solicitudes_contacto/s1')));
});

test('SEG-08. El admin sí puede corregir o archivar [PERMITIDO]', async () => {
  await cargarViejas();
  await assertSucceeds(updateDoc(doc(como(ADMIN), 'publicaciones_inversion/pi1'), { estado: 'cerrada' }));
  await assertSucceeds(updateDoc(doc(como(ADMIN), 'solicitudes_contacto/s1'), { estado: 'cancelada' }));
});

// =====================================================================
// LEGAL. ACEPTACIONES Y PEDIDOS DE BAJA (GAP-LEGAL-01, 16/11/2026)
// =====================================================================

const aceptacionDe = (uid, extra = {}) => ({
  usuarioId: uid, version: '1.0-borrador', fecha: new Date(), plataforma: 'web', ...extra,
});

test('LEGAL-01. El usuario registra su aceptación de la versión vigente [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(COMPRADOR), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`), aceptacionDe(COMPRADOR)));
});

test('LEGAL-02. NO se registra la aceptación de otro ni con un ID que no coincide [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`), aceptacionDe(COMPRADOR)));
  await assertFails(setDoc(doc(como(COMPRADOR), `aceptaciones_legales/${COMPRADOR}__2.0`), aceptacionDe(COMPRADOR)));
});

test('LEGAL-03. Una aceptación NO se cambia ni se borra; otros no la ven [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, `aceptaciones_legales/${COMPRADOR}__1.0-borrador`), aceptacionDe(COMPRADOR)));
  await assertFails(updateDoc(doc(como(COMPRADOR), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`), { version: '0.1' }));
  await assertFails(deleteDoc(doc(como(COMPRADOR), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`)));
  await assertFails(getDoc(doc(como(OTRO), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`)));
  await assertSucceeds(getDoc(doc(como(COMPRADOR), `aceptaciones_legales/${COMPRADOR}__1.0-borrador`)));
});

const bajaDe = (uid, extra = {}) => ({
  usuarioId: uid, email: 'x@ejemplo.com', motivo: null, fechaPedido: new Date(), estado: 'pendiente', ...extra,
});

test('LEGAL-04. El usuario pide la baja de su cuenta [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
});

test('LEGAL-05. NO se pide la baja de otro ni ya "completada" [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(OTRO), `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
  await assertFails(setDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR, { estado: 'completada' })));
});

test('LEGAL-06. El usuario NO cambia ni borra su pedido; el admin sí lo completa', async () => {
  await cargar((db) => setDoc(doc(db, `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
  await assertFails(updateDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`), { estado: 'completada' }));
  await assertFails(deleteDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`)));
  await assertFails(getDoc(doc(como(OTRO), `solicitudes_baja/${COMPRADOR}`)));
  await assertSucceeds(updateDoc(doc(como(ADMIN), `solicitudes_baja/${COMPRADOR}`), { estado: 'completada' }));
});

// =====================================================================
// PLAN. PLANES DE USUARIOS (GAP-PLAN-01, 16/11/2026)
// =====================================================================

const planDe = (uid, extra = {}) => ({
  usuarioId: uid, plan: 'proProductor', grupoFundador: 'gestion',
  fechaInicio: new Date(), fechaFin: null, ...extra,
});

test('PLAN-01. El usuario lee su plan [PERMITIDO]; otro NO lo lee [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, `planes_usuarios/${COMPRADOR}`), planDe(COMPRADOR)));
  await assertSucceeds(getDoc(doc(como(COMPRADOR), `planes_usuarios/${COMPRADOR}`)));
  await assertFails(getDoc(doc(como(OTRO), `planes_usuarios/${COMPRADOR}`)));
});

test('PLAN-02. Nadie se pone ni se cambia el plan solo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(COMPRADOR), `planes_usuarios/${COMPRADOR}`), planDe(COMPRADOR, { plan: 'business' })));
  await cargar((db) => setDoc(doc(db, `planes_usuarios/${DUENO}`), planDe(DUENO, { plan: 'esencial', grupoFundador: null })));
  await assertFails(updateDoc(doc(como(DUENO), `planes_usuarios/${DUENO}`), { plan: 'business' }));
  await assertFails(deleteDoc(doc(como(DUENO), `planes_usuarios/${DUENO}`)));
});

test('PLAN-03. El administrador carga y cambia planes [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(ADMIN), `planes_usuarios/${COMPRADOR}`), planDe(COMPRADOR)));
  await assertSucceeds(updateDoc(doc(como(ADMIN), `planes_usuarios/${COMPRADOR}`), { plan: 'proBroker' }));
});

// =====================================================================
// DOC-ARCH. ARCHIVAR DOCUMENTOS (QA Grupo C, 20/11/2026)
// La lista de documentos del expediente solo crece: un documento no se
// borra, se archiva.
// =====================================================================

const docEstructurado = (id, extra = {}) => ({
  documentoId: id, tipo: 'escritura', descripcion: `Doc ${id}`,
  estado: 'documentado', evidenciaIds: [], archivado: false, ...extra,
});

const cargarDosDocumentos = () => cargar((db) =>
  setDoc(doc(db, 'activos_agro/a1'), {
    propietarioId: DUENO, publicadorId: BROKER, nombre: 'Campo de prueba',
    documentacion: { documentosEstructurados: [docEstructurado('d1'), docEstructurado('d2')] },
  }));

test('DOC-ARCH-01. El dueño archiva un documento (sigue en la lista) y agrega otro [PERMITIDO]', async () => {
  await cargarDosDocumentos();
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_agro/a1'), {
    documentacion: { documentosEstructurados: [
      docEstructurado('d1', { archivado: true, motivoArchivo: 'Cargado por error' }),
      docEstructurado('d2'),
    ] },
  }));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_agro/a1'), {
    documentacion: { documentosEstructurados: [
      docEstructurado('d1', { archivado: true }), docEstructurado('d2'), docEstructurado('d3'),
    ] },
  }));
});

test('DOC-ARCH-02. Nadie borra un documento de la lista; solo el administrador [PROHIBIDO / PERMITIDO admin]', async () => {
  await cargarDosDocumentos();
  await assertFails(updateDoc(doc(como(DUENO), 'activos_agro/a1'), {
    documentacion: { documentosEstructurados: [docEstructurado('d2')] },
  }));
  await assertFails(updateDoc(doc(como(BROKER), 'activos_agro/a1'), {
    documentacion: { documentosEstructurados: [] },
  }));
  await assertSucceeds(updateDoc(doc(como(ADMIN), 'activos_agro/a1'), {
    documentacion: { documentosEstructurados: [docEstructurado('d2')] },
  }));
});

// =====================================================================
// COD. CÓDIGO VÁLIDO AL INVITAR (QA 20/11/2026)
// Solo se da permiso a un código que sea de un usuario registrado.
// =====================================================================

test('COD-01. El dueño NO invita a un código inventado (encargado ni profesional) [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('crear', 'trabajo', 'fantasma')),
    autorizacionDe('crear', 'trabajo', { usuarioAutorizado: 'fantasma' })));
  await assertFails(setDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('crear', 'expedienteProductivo', 'fantasma')),
    autorizacionDe('crear', 'expedienteProductivo', { usuarioAutorizado: 'fantasma', rol: 'profesional' })));
});

test('COD-02. Tampoco el administrador invita a un código inventado [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(ADMIN), 'autorizaciones_activos', idAut('crear', 'trabajo', 'fantasma')),
    autorizacionDe('crear', 'trabajo', { usuarioAutorizado: 'fantasma', quienOtorga: ADMIN })));
});

// =====================================================================
// RETOQUES 20/11/2026: Fundadores con código real y bajas anuladas
// =====================================================================

test('PLAN-04. El admin NO da de alta un Fundador con código inventado [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(ADMIN), 'planes_usuarios/fantasma'), planDe('fantasma')));
});

test('LEGAL-07. El admin anula un pedido y la persona puede volver a pedir la baja [PERMITIDO]', async () => {
  await cargar((db) => setDoc(doc(db, `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
  await assertSucceeds(updateDoc(doc(como(ADMIN), `solicitudes_baja/${COMPRADOR}`), { estado: 'anulada' }));
  await assertSucceeds(setDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
});

test('LEGAL-08. Con un pedido completado o pendiente NO se vuelve a pedir [PROHIBIDO]', async () => {
  await cargar((db) => setDoc(doc(db, `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR, { estado: 'completada' })));
  await assertFails(setDoc(doc(como(COMPRADOR), `solicitudes_baja/${COMPRADOR}`), bajaDe(COMPRADOR)));
  await cargar((db) => setDoc(doc(db, `solicitudes_baja/${DUENO}`), bajaDe(DUENO)));
  await assertFails(setDoc(doc(como(DUENO), `solicitudes_baja/${DUENO}`), bajaDe(DUENO)));
});

// =====================================================================
// GAP-MERC-01 Parte A (24/11/2026): operación y precio en el resumen
// público, con lista cerrada de datos permitidos
// =====================================================================

const ofertaDe = (extra = {}) => ({
  operacion: 'venta', precio: 6000000, moneda: 'USD', precioPor: 'total', ...extra,
});

const publicarConOfertas = (ofertas, extra = {}) => {
  const db = como(DUENO);
  const batch = writeBatch(db);
  batch.update(doc(db, 'activos_agro/a1'), {
    estadoPublicacion: 'pendienteRevision',
    visible: false,
  });
  batch.set(doc(db, 'activos_publicos/a1'), {
    ...resumenDe('pendienteRevision', false), ofertas, ...extra,
  });
  return batch.commit();
};

test('MERC-01. El dueño publica con venta y alquiler en distintas monedas [PERMITIDO]', async () => {
  await assertSucceeds(publicarConOfertas([
    ofertaDe(),
    ofertaDe({ operacion: 'alquiler', precio: 250, moneda: 'UYU', precioPor: 'hectarea_anio' }),
  ]));
});

test('MERC-02. "Consultar precio" (precio vacío) [PERMITIDO]', async () => {
  await assertSucceeds(publicarConOfertas([ofertaDe({ precio: null, moneda: 'PYG' })]));
});

test('MERC-03. NO se cuela un dato privado en el resumen (ej: economía) [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe()], { economia: { capitalRequerido: 1 } }));
});

test('MERC-04. NO se acepta una operación inventada [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe({ operacion: 'permuta' })]));
});

test('MERC-05. NO se acepta precio negativo ni moneda inventada [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe({ precio: -5 })]));
  await assertFails(publicarConOfertas([ofertaDe({ moneda: 'BTC' })]));
});

test('MERC-06. NO más de 3 ofertas ni datos de más dentro de una oferta [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe(), ofertaDe(), ofertaDe(), ofertaDe()]));
  await assertFails(publicarConOfertas([ofertaDe({ telefono: '123' })]));
});

// GAP-MERC-01 Parte B: fotos en el resumen público
const fotoDe = (n) => `activos/a1/publico/fotos/f${n}.jpg`;

test('MERC-07. El dueño publica con fotos de su carpeta pública [PERMITIDO]', async () => {
  await assertSucceeds(publicarConOfertas([ofertaDe()], { fotos: [fotoDe(1), fotoDe(2)] }));
});

test('MERC-08. NO se publica una foto de otra carpeta o de otro campo [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe()], { fotos: ['activos/a1/privado/escritura.jpg'] }));
  await assertFails(publicarConOfertas([ofertaDe()], { fotos: ['activos/otro/publico/fotos/f1.jpg'] }));
});

test('MERC-09. NO más de 6 fotos [PROHIBIDO]', async () => {
  await assertFails(publicarConOfertas([ofertaDe()], {
    fotos: [1, 2, 3, 4, 5, 6, 7].map(fotoDe),
  }));
});

// GAP-MERC-01 Parte C (24/11/2026): datos que comparte el interesado
test('MERC-10. El interesado deja nombre, teléfono y mensaje [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/m10'),
    pedidoDe({ tipoInteres: 'venta', interesadoTelefono: '+54 9 11 1234-5678', mensaje: '¿Se puede visitar?' })));
});

test('MERC-11. NO se manda sin nombre ni con un dato de más [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/m11'), pedidoDe({ interesadoNombre: '' })));
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/m12'), pedidoDe({ dni: '12345678' })));
});

test('MERC-12. NO se acepta un mensaje larguísimo ni un teléfono raro [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/m13'), pedidoDe({ mensaje: 'x'.repeat(501) })));
  await assertFails(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/m14'), pedidoDe({ interesadoTelefono: 12345 })));
});

// =====================================================================
// GAP-BROKER-01 (26/11/2026): el broker separado del dueño.
// a9 = campo cargado por el broker para un cliente (dueño pendiente).
// =====================================================================
const cargarCampoDeCliente = () => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), 'activos_agro/a9'), {
    propietarioId: '', publicadorId: BROKER, tipoRelacionPropietario: 'cliente_de_broker',
    nombre: 'Campo de un cliente',
  });
});

const resumenA9 = (contacto, extra = {}) => ({
  ...resumenDe('pendienteRevision', false), activoId: 'a9', nombre: 'Campo de un cliente',
  propietarioId: contacto, ...extra,
});

test('BROKER-01. El broker crea un campo para un cliente, con el dueño pendiente [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(BROKER), 'activos_agro/a8'), {
    propietarioId: '', publicadorId: BROKER, tipoRelacionPropietario: 'cliente_de_broker',
    nombre: 'Campo nuevo de un cliente',
  }));
});

test('BROKER-02. Sin dueño, el broker publica y atiende las consultas [PERMITIDO]', async () => {
  await cargarCampoDeCliente();
  await assertSucceeds(setDoc(doc(como(BROKER), 'activos_publicos/a9'), resumenA9(BROKER)));
  await assertSucceeds(getDoc(doc(como(BROKER), 'activos_publicos/a9')));
});

test('BROKER-03. El contacto NO se puede inventar (ni otro usuario ni el broker si hay dueño) [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await assertFails(setDoc(doc(como(BROKER), 'activos_publicos/a9'), resumenA9(OTRO)));
  const db = como(BROKER);
  await assertFails(setDoc(doc(db, 'activos_publicos/a1'),
    { ...resumenDe('pendienteRevision', false), propietarioId: BROKER }));
});

test('BROKER-04. Un tercero NO publica el campo de un cliente del broker [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await assertFails(setDoc(doc(como(OTRO), 'activos_publicos/a9'), resumenA9(OTRO)));
});

test('BROKER-05. Publicado, el comprador consulta y el pedido le llega al broker [PERMITIDO]', async () => {
  await cargarCampoDeCliente();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'activos_publicos/a9'),
      { ...resumenA9(BROKER), estadoPublicacion: 'publicado', visible: true });
  });
  await assertSucceeds(setDoc(doc(como(COMPRADOR), 'solicitudes_contacto/b5'),
    pedidoDe({ campoId: 'a9', propietarioId: BROKER })));
  await assertSucceeds(getDoc(doc(como(BROKER), 'solicitudes_contacto/b5')));
});

test('BROKER-06. El broker NO ve ni carga el stock del campo con dueño [PROHIBIDO]', async () => {
  await assertFails(getDoc(doc(como(BROKER), 'recursos/recurso_001')));
  await assertFails(setDoc(doc(como(BROKER), 'recursos/recurso_b6'),
    { activoAgroId: 'a1', tipo: 'herramienta', nombre: 'Herramienta' }));
});

test('BROKER-07. El broker NO carga producción ni emergencias del campo con dueño [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(BROKER), 'unidades_productivas/u1'), unidadDe(BROKER)));
  await assertFails(setDoc(doc(como(BROKER), 'grupos_productivos/g1'), grupoDe(BROKER)));
  await assertFails(addDoc(collection(como(BROKER), 'eventos_afectacion'), eventoDeEjemplo(BROKER)));
});

test('BROKER-08. El dueño sigue viendo y cargando su stock y su producción [PERMITIDO]', async () => {
  await assertSucceeds(getDoc(doc(como(DUENO), 'recursos/recurso_001')));
  await assertSucceeds(setDoc(doc(como(DUENO), 'unidades_productivas/u1'), unidadDe(DUENO)));
});

// ------------------------- PUB-DIRECTO (27/11/2026) -------------------------
// Quien el admin habilitó una vez (dueño, broker o inmobiliaria) publica y
// cambia su aviso sin revisión. El resto sigue pasando por revisión.

const habilitar = (uid) => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `publicadores_habilitados/${uid}`),
    { habilitadoPor: ADMIN, fecha: new Date() });
});

const publicarDirecto = (uid, extra = {}) => {
  const db = como(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'activos_agro/a1'), {
    estadoPublicacion: 'publicado',
    visible: true,
  });
  batch.set(doc(db, 'activos_publicos/a1'), {
    ...resumenDe('publicado', true),
    ultimoCambioPor: uid,
    ...extra,
  });
  return batch.commit();
};

test('DIR-01. El dueño habilitado publica directo y el comprador lo ve [PERMITIDO]', async () => {
  await habilitar(DUENO);
  await assertSucceeds(publicarDirecto(DUENO));
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'activos_publicos/a1')));
});

test('DIR-02. El dueño NO habilitado no puede publicar directo [PROHIBIDO]', async () => {
  await assertFails(publicarDirecto(DUENO));
});

test('DIR-03. El broker habilitado cambia el precio del aviso publicado (bajó de precio) [PERMITIDO]', async () => {
  await habilitar(DUENO);
  await habilitar(BROKER);
  await publicarDirecto(DUENO);
  await assertSucceeds(publicarDirecto(BROKER, { bajoDePrecio: true }));
});

test('DIR-04. Un tercero habilitado NO publica el campo de otro [PROHIBIDO]', async () => {
  await habilitar(OTRO);
  await assertFails(publicarDirecto(OTRO));
});

test('DIR-05. Nadie puede anotar que el cambio lo hizo otra persona [PROHIBIDO]', async () => {
  await habilitar(BROKER);
  await assertFails(publicarDirecto(BROKER, { ultimoCambioPor: DUENO }));
});

test('DIR-06. El habilitado NO puede cambiar el contacto del aviso [PROHIBIDO]', async () => {
  await habilitar(BROKER);
  await assertFails(publicarDirecto(BROKER, { propietarioId: BROKER }));
});

test('DIR-07. bajoDePrecio tiene que ser sí/no [PROHIBIDO]', async () => {
  await habilitar(DUENO);
  await assertFails(publicarDirecto(DUENO, { bajoDePrecio: 'si' }));
});

test('DIR-08. Solo el admin habilita; nadie se habilita solo [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), `publicadores_habilitados/${DUENO}`),
    { habilitadoPor: DUENO, fecha: new Date() }));
  await assertSucceeds(setDoc(doc(como(ADMIN), `publicadores_habilitados/${DUENO}`),
    { habilitadoPor: ADMIN, fecha: new Date() }));
});

test('DIR-09. Cada uno ve si está habilitado, pero no la lista de otros [PERMITIDO/PROHIBIDO]', async () => {
  await habilitar(DUENO);
  await assertSucceeds(getDoc(doc(como(DUENO), `publicadores_habilitados/${DUENO}`)));
  await assertFails(getDoc(doc(como(OTRO), `publicadores_habilitados/${DUENO}`)));
  await assertFails(getDocs(collection(como(OTRO), 'publicadores_habilitados')));
});

test('DIR-10. El admin saca el permiso y el dueño vuelve a pasar por revisión [PERMITIDO]', async () => {
  await habilitar(DUENO);
  await assertSucceeds(deleteDoc(doc(como(ADMIN), `publicadores_habilitados/${DUENO}`)));
  await assertFails(publicarDirecto(DUENO));
  await assertSucceeds(publicarComoLaApp(DUENO));
});

// ------------------------- AF-146 HECTÁREAS (27/11/2026) -------------------------
test('HA-01. El aviso lleva cómo están las hectáreas (números) [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    hectareas: { limpias: 1800, agricolas: 250, monte: 400 },
  }));
});

test('HA-02. Hectáreas con texto, negativas o claves raras [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  await assertFails(updateDoc(ref, { hectareas: { limpias: 'mil' } }));
  await assertFails(updateDoc(ref, { hectareas: { monte: -5 } }));
  await assertFails(updateDoc(ref, { hectareas: { privado: 10 } }));
});

// ------------------------- AF-038 F: TOMA DE POSESIÓN (27/11/2026) -------------------------
// El broker carga el campo de un cliente (a9, sin dueño), genera un código
// de un solo uso y el dueño lo canjea.
const NUEVO_DUENO = 'nuevoDueno';
const enDias = (d) => new Date(Date.now() + d * 24 * 3600 * 1000);

const codigoDe = (extra = {}) => ({
  activoId: 'a9', creadoPor: BROKER, fecha: new Date(), vence: enDias(7),
  nombreCampo: 'Campo de un cliente', lugar: 'Villa Elisa', ...extra,
});

const guardarCodigo = (id, extra = {}) => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `codigos_posesion/${id}`), codigoDe(extra));
});

const canjear = (uid, codigo, activo = 'a9') => {
  const db = como(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, `codigos_posesion/${codigo}`), { usadoPor: uid, usadoEn: new Date() });
  batch.update(doc(db, `activos_agro/${activo}`), {
    propietarioId: uid, codigoPosesion: codigo, ultimaActualizacion: new Date(),
  });
  return batch.commit();
};

test('POS-01. El broker genera un código para el campo sin dueño que cargó [PERMITIDO]', async () => {
  await cargarCampoDeCliente();
  await assertSucceeds(setDoc(doc(como(BROKER), 'codigos_posesion/AF7K3P9Q'), codigoDe()));
});

test('POS-02. Nadie genera código para un campo que ya tiene dueño, ni para uno ajeno [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await assertFails(setDoc(doc(como(BROKER), 'codigos_posesion/AF1'), codigoDe({ activoId: 'a1' })));
  await assertFails(setDoc(doc(como(OTRO), 'codigos_posesion/AF2'), codigoDe({ creadoPor: OTRO })));
  await assertFails(setDoc(doc(como(BROKER), 'codigos_posesion/AF3'), codigoDe({ vence: enDias(30) })));
});

test('POS-03. El dueño canjea el código y queda como dueño [PERMITIDO]', async () => {
  await cargarCampoDeCliente();
  await guardarCodigo('AF7K3P9Q');
  await assertSucceeds(canjear(NUEVO_DUENO, 'AF7K3P9Q'));
  await assertSucceeds(getDoc(doc(como(NUEVO_DUENO), 'activos_agro/a9')));
});

test('POS-04. Un código vencido no sirve [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await guardarCodigo('VIEJO1', { vence: enDias(-1) });
  await assertFails(canjear(NUEVO_DUENO, 'VIEJO1'));
});

test('POS-05. Un código ya usado no sirve para otro [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await guardarCodigo('UNAVEZ');
  await canjear(NUEVO_DUENO, 'UNAVEZ');
  await assertFails(canjear(OTRO, 'UNAVEZ'));
});

test('POS-06. Sin código (o con el de otro campo) nadie se queda con un campo [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await assertFails(updateDoc(doc(como(OTRO), 'activos_agro/a9'), { propietarioId: OTRO }));
  await guardarCodigo('DEA1', { activoId: 'a1' });
  await assertFails(canjear(OTRO, 'DEA1', 'a9'));
});

test('POS-07. El broker no puede canjear su propio código [PROHIBIDO]', async () => {
  await cargarCampoDeCliente();
  await guardarCodigo('PROPIO');
  await assertFails(canjear(BROKER, 'PROPIO'));
});

test('POS-08. Al tomar posesión, el contacto del aviso pasa al dueño [PERMITIDO]', async () => {
  await cargarCampoDeCliente();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'activos_publicos/a9'),
      { ...resumenA9(BROKER), estadoPublicacion: 'publicado', visible: true });
  });
  await guardarCodigo('CONTACTO');
  const db = como(NUEVO_DUENO);
  const batch = writeBatch(db);
  batch.update(doc(db, 'codigos_posesion/CONTACTO'), { usadoPor: NUEVO_DUENO, usadoEn: new Date() });
  batch.update(doc(db, 'activos_agro/a9'), {
    propietarioId: NUEVO_DUENO, codigoPosesion: 'CONTACTO', ultimaActualizacion: new Date(),
  });
  batch.update(doc(db, 'activos_publicos/a9'), { propietarioId: NUEVO_DUENO, ultimaActualizacion: new Date() });
  await assertSucceeds(batch.commit());
});

// ------------------- MERC-3A: EL DUEÑO QUITA AL BROKER (30/11/2026) -------------------
// a1: dueño DUENO, cargado por BROKER (datos de ejemplo de arriba).
const quitarBroker = (uid = DUENO, extraActivo = {}, extraAviso = {}, conAviso = true) => {
  const db = como(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'activos_agro/a1'), {
    publicadorId: uid, brokerAnterior: BROKER, brokerQuitadoEn: new Date(),
    ultimaActualizacion: new Date(), ...extraActivo,
  });
  if (conAviso) {
    batch.set(doc(db, 'avisos_usuario/q1'), {
      para: BROKER, de: uid, tipo: 'broker_quitado', activoId: 'a1',
      nombreCampo: 'Campo de prueba', fecha: new Date(), ...extraAviso,
    });
  }
  return batch.commit();
};

test('QB-01. El dueño quita al broker y le deja el aviso [PERMITIDO]', async () => {
  await assertSucceeds(quitarBroker());
  await assertSucceeds(getDoc(doc(como(DUENO), 'activos_agro/a1')));
});

test('QB-02. Después, el broker ya no lee, no edita ni ve el registro del campo [PROHIBIDO]', async () => {
  await quitarBroker();
  await assertFails(getDoc(doc(como(BROKER), 'activos_agro/a1')));
  await assertFails(updateDoc(doc(como(BROKER), 'activos_agro/a1'), { nombre: 'Otro nombre' }));
  await assertFails(getDoc(doc(como(BROKER), 'auditoria_activos/au1')));
});

test('QB-03. "Mis campos" del broker sigue andando (el campo quitado ya no aparece) [PERMITIDO]', async () => {
  await quitarBroker();
  const q = query(collection(como(BROKER), 'activos_agro'), where('publicadorId', '==', BROKER));
  const r = await assertSucceeds(getDocs(q));
  if (r.size !== 0) throw new Error('El campo quitado no debería aparecer');
});

test('QB-04. Solo el dueño quita al broker: ni el broker ni otro [PROHIBIDO]', async () => {
  await assertFails(quitarBroker(BROKER, { publicadorId: BROKER }, { de: BROKER }));
  await assertFails(quitarBroker(OTRO, {}, { de: OTRO }));
});

test('QB-05. El dueño no puede inventar el "broker anterior" ni tocar otra cosa al quitar [PROHIBIDO]', async () => {
  await assertFails(quitarBroker(DUENO, { brokerAnterior: OTRO }, { para: OTRO }));
  await assertFails(quitarBroker(DUENO, { nombre: 'Cambiado' }));
});

test('QB-06. Nadie toca "broker anterior" por un guardado común [PROHIBIDO]', async () => {
  await assertFails(updateDoc(doc(como(BROKER), 'activos_agro/a1'), { brokerAnterior: 'x' }));
  await quitarBroker();
  await assertFails(updateDoc(doc(como(DUENO), 'activos_agro/a1'), { brokerAnterior: OTRO }));
  // El dueño sigue editando su campo normalmente.
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_agro/a1'), { nombre: 'Campo renombrado' }));
});

test('QB-07. Sin broker no hay nada que quitar [PROHIBIDO]', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'activos_agro/a1'),
      { propietarioId: DUENO, publicadorId: DUENO, nombre: 'Campo propio' });
  });
  await assertFails(quitarBroker());
});

test('QB-08. El aviso solo lo lee quien lo recibe y no se inventa [PROHIBIDO salvo el broker]', async () => {
  await quitarBroker();
  await assertSucceeds(getDoc(doc(como(BROKER), 'avisos_usuario/q1')));
  await assertSucceeds(getDocs(query(collection(como(BROKER), 'avisos_usuario'), where('para', '==', BROKER))));
  await assertFails(getDoc(doc(como(OTRO), 'avisos_usuario/q1')));
  await assertFails(updateDoc(doc(como(BROKER), 'avisos_usuario/q1'), { tipo: 'otro' }));
  // Un aviso suelto (sin quitar a nadie) o para otra persona no se puede crear.
  await assertFails(setDoc(doc(como(OTRO), 'avisos_usuario/x1'), {
    para: COMPRADOR, de: OTRO, tipo: 'broker_quitado', activoId: 'a1',
    nombreCampo: 'Campo de prueba', fecha: new Date(),
  }));
  await assertFails(setDoc(doc(como(DUENO), 'avisos_usuario/x2'), {
    para: COMPRADOR, de: DUENO, tipo: 'broker_quitado', activoId: 'a1',
    nombreCampo: 'Campo de prueba', fecha: new Date(),
  }));
});

test('QB-09. Un campo nuevo no puede nacer con un broker "quitado" [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'activos_agro/nuevo1'), {
    propietarioId: DUENO, publicadorId: DUENO, nombre: 'Nuevo', brokerAnterior: BROKER,
  }));
});

// ------- MERC-3A: aviso sin publicar que quedó a nombre del broker (30/11/2026) -------
// a1 ya tiene dueño (DUENO) y fue cargado por BROKER. El broker había
// mandado el aviso a revisión antes de la toma de posesión: quedó a su nombre.
const avisoDelBroker = () => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), 'activos_publicos/a1'),
    { ...resumenDe('pendienteRevision', false), propietarioId: BROKER });
});

test('QB-10. El dueño ve su aviso sin publicar aunque figure a nombre del broker [PERMITIDO]', async () => {
  await avisoDelBroker();
  await assertSucceeds(getDoc(doc(como(DUENO), 'activos_publicos/a1')));
  await assertFails(getDoc(doc(como(OTRO), 'activos_publicos/a1')));
});

test('QB-11. El dueño vuelve a mandar el aviso a revisión y pasa a su nombre [PERMITIDO]', async () => {
  await avisoDelBroker();
  await assertSucceeds(setDoc(doc(como(DUENO), 'activos_publicos/a1'),
    resumenDe('pendienteRevision', false)));
});

test('QB-12. Nadie pone de contacto a otro que no sea el responsable [PROHIBIDO]', async () => {
  await avisoDelBroker();
  await assertFails(setDoc(doc(como(DUENO), 'activos_publicos/a1'),
    { ...resumenDe('pendienteRevision', false), propietarioId: BROKER }));
  await assertFails(setDoc(doc(como(OTRO), 'activos_publicos/a1'),
    { ...resumenDe('pendienteRevision', false), propietarioId: OTRO }));
});

test('QB-13. El broker quitado ya no ve ni toca el aviso sin publicar [PROHIBIDO]', async () => {
  await avisoDelBroker();
  await quitarBroker();
  // La app, al quitar al broker, pasa el aviso a nombre del dueño.
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_publicos/a1'),
    { propietarioId: DUENO, ultimaActualizacion: new Date() }));
  await assertFails(getDoc(doc(como(BROKER), 'activos_publicos/a1')));
  await assertFails(setDoc(doc(como(BROKER), 'activos_publicos/a1'),
    { ...resumenDe('pendienteRevision', false), propietarioId: BROKER }));
});

// ------------------- MERC-3B: CAMBIO DE DUEÑO (venta del campo, 30/11/2026) -------------------
// a20: campo de DUENO que publica él mismo. a1: campo de DUENO con BROKER trabajándolo.
const campoPropio = () => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), 'activos_agro/a20'),
    { propietarioId: DUENO, publicadorId: DUENO, nombre: 'Campo que se vende' });
});

const codigoCambio = (extra = {}) => ({
  activoId: 'a20', creadoPor: DUENO, fecha: new Date(), vence: enDias(7),
  nombreCampo: 'Campo que se vende', lugar: 'Pehuajó', tipo: 'cambio_dueno', ...extra,
});

const guardarCodigoCambio = (id, extra = {}) => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `codigos_posesion/${id}`), codigoCambio(extra));
});

const canjearCambio = (uid, codigo, { activo = 'a20', conPublicador = true, anterior = DUENO, conAviso = true } = {}) => {
  const db = como(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, `codigos_posesion/${codigo}`), { usadoPor: uid, usadoEn: new Date() });
  batch.update(doc(db, `activos_agro/${activo}`), {
    propietarioId: uid, duenoAnterior: anterior, codigoPosesion: codigo, ultimaActualizacion: new Date(),
    ...(conPublicador ? { publicadorId: uid } : {}),
  });
  if (conAviso) {
    batch.set(doc(db, `avisos_usuario/v_${codigo}`), {
      para: anterior, de: uid, tipo: 'campo_vendido', activoId: activo,
      nombreCampo: 'Campo que se vende', fecha: new Date(),
    });
  }
  return batch.commit();
};

test('CD-01. Solo el dueño genera el código para pasar su campo [PERMITIDO / PROHIBIDO]', async () => {
  await campoPropio();
  await assertSucceeds(setDoc(doc(como(DUENO), 'codigos_posesion/CD1'), codigoCambio()));
  // El broker de a1 no es el dueño; un tercero tampoco.
  await assertFails(setDoc(doc(como(BROKER), 'codigos_posesion/CD2'),
    codigoCambio({ activoId: 'a1', creadoPor: BROKER })));
  await assertFails(setDoc(doc(como(OTRO), 'codigos_posesion/CD3'), codigoCambio({ creadoPor: OTRO })));
});

test('CD-02. El comprador canjea: queda dueño y publica él; el que vendió ya no entra [PERMITIDO]', async () => {
  await campoPropio();
  await guardarCodigoCambio('CD10');
  await assertSucceeds(canjearCambio(NUEVO_DUENO, 'CD10'));
  await assertSucceeds(getDoc(doc(como(NUEVO_DUENO), 'activos_agro/a20')));
  await assertFails(getDoc(doc(como(DUENO), 'activos_agro/a20')));
  await assertFails(updateDoc(doc(como(DUENO), 'activos_agro/a20'), { nombre: 'Vuelvo' }));
});

test('CD-03. Si hay un broker trabajando el campo, sigue [PERMITIDO / PROHIBIDO]', async () => {
  await guardarCodigoCambio('CD20', { activoId: 'a1' });
  // No se puede sacar al broker de paso.
  await assertFails(canjearCambio(NUEVO_DUENO, 'CD20', { activo: 'a1', conPublicador: true }));
  await assertSucceeds(canjearCambio(NUEVO_DUENO, 'CD20', { activo: 'a1', conPublicador: false }));
  await assertSucceeds(getDoc(doc(como(BROKER), 'activos_agro/a1')));
  await assertFails(getDoc(doc(como(DUENO), 'activos_agro/a1')));
});

test('CD-04. Un código de broker, uno ajeno o uno vencido no sirven para cambiar de dueño [PROHIBIDO]', async () => {
  await campoPropio();
  await guardarCodigoCambio('CD30', { tipo: 'posesion' });
  await assertFails(canjearCambio(NUEVO_DUENO, 'CD30'));
  await guardarCodigoCambio('CD31', { creadoPor: OTRO });
  await assertFails(canjearCambio(NUEVO_DUENO, 'CD31'));
  await guardarCodigoCambio('CD32', { vence: enDias(-1) });
  await assertFails(canjearCambio(NUEVO_DUENO, 'CD32'));
});

test('CD-05. El dueño no canjea su propio código ni inventa el "dueño anterior" [PROHIBIDO]', async () => {
  await campoPropio();
  await guardarCodigoCambio('CD40');
  await assertFails(canjearCambio(DUENO, 'CD40'));
  await assertFails(canjearCambio(NUEVO_DUENO, 'CD40', { anterior: OTRO, conAviso: false }));
  await assertFails(updateDoc(doc(como(DUENO), 'activos_agro/a20'), { duenoAnterior: OTRO }));
});

test('CD-06. El encargado del dueño anterior pierde el acceso solo [PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo');
  await assertSucceeds(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc'), trabajoDe(ENCARGADO)));
  await guardarCodigoCambio('CD50', { activoId: 'a1' });
  await canjearCambio(NUEVO_DUENO, 'CD50', { activo: 'a1', conPublicador: false });
  await assertFails(setDoc(doc(como(ENCARGADO), 'trabajos/t_enc2'),
    { ...trabajoDe(ENCARGADO), trabajoId: 't_enc2' }));
});

test('CD-07. El dueño nuevo da de baja los permisos viejos, sin tocar otra cosa [PERMITIDO / PROHIBIDO]', async () => {
  await darAutorizacion('crear', 'trabajo');
  await guardarCodigoCambio('CD60', { activoId: 'a1' });
  await canjearCambio(NUEVO_DUENO, 'CD60', { activo: 'a1', conPublicador: false });
  const ref = doc(como(NUEVO_DUENO), 'autorizaciones_activos', idAut('crear', 'trabajo'));
  await assertFails(updateDoc(ref, { estado: 'activa', permiso: 'ver' }));
  await assertSucceeds(updateDoc(ref, { estado: 'revocada', fechaFin: new Date() }));
  // Un tercero no puede.
  await assertFails(updateDoc(doc(como(OTRO), 'autorizaciones_activos', idAut('crear', 'trabajo')),
    { estado: 'revocada', fechaFin: new Date() }));
});

test('CD-08. El aviso "campo vendido" solo nace con el cambio y lo lee el que vendió [PERMITIDO / PROHIBIDO]', async () => {
  await campoPropio();
  await guardarCodigoCambio('CD70');
  await canjearCambio(NUEVO_DUENO, 'CD70');
  await assertSucceeds(getDoc(doc(como(DUENO), 'avisos_usuario/v_CD70')));
  await assertFails(getDoc(doc(como(OTRO), 'avisos_usuario/v_CD70')));
  // Después del cambio ya no se puede inventar otro.
  await assertFails(setDoc(doc(como(NUEVO_DUENO), 'avisos_usuario/x9'), {
    para: DUENO, de: NUEVO_DUENO, tipo: 'campo_vendido', activoId: 'a20',
    nombreCampo: 'Campo que se vende', fecha: new Date(),
  }));
});

test('CD-09. El aviso publicado del Mercado pasa al dueño nuevo en el mismo paso [PERMITIDO]', async () => {
  await campoPropio();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'activos_publicos/a20'),
      { ...resumenDe('publicado', true), activoId: 'a20', propietarioId: DUENO });
  });
  await guardarCodigoCambio('CD80');
  const db = como(NUEVO_DUENO);
  const batch = writeBatch(db);
  batch.update(doc(db, 'codigos_posesion/CD80'), { usadoPor: NUEVO_DUENO, usadoEn: new Date() });
  batch.update(doc(db, 'activos_agro/a20'), {
    propietarioId: NUEVO_DUENO, duenoAnterior: DUENO, publicadorId: NUEVO_DUENO,
    codigoPosesion: 'CD80', ultimaActualizacion: new Date(),
  });
  batch.update(doc(db, 'activos_publicos/a20'), { propietarioId: NUEVO_DUENO, ultimaActualizacion: new Date() });
  await assertSucceeds(batch.commit());
});

// ------------------------- MERC-3C: DOCUMENTOS A PEDIDO (01/12/2026) -------------------------
// El aviso declara qué documentos tiene ("a pedido" o "sin información").
// El interesado pide uno; quien atiende el aviso lo sube (solo para esa
// persona), dice "se presenta al escriturar" o "no por ahora", y puede
// dejar de compartirlo.

const avisoConDocumentos = (extra = {}) =>
  env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'activos_publicos/a1'), {
      ...resumenDe('publicado', true),
      documentos: { escritura: 'aPedido', mensura: 'aPedido', agua: 'sinInfo' },
      ...extra,
    });
  });

const pedidoNuevo = (extra = {}) => ({
  campoId: 'a1',
  nombreCampo: 'Campo de prueba',
  documento: 'escritura',
  interesadoId: COMPRADOR,
  interesadoNombre: 'Comprador',
  responsableId: DUENO,
  estado: 'pedido',
  archivoRuta: null,
  fechaCreacion: new Date(),
  fechaRespuesta: null,
  ...extra,
});

const guardarPedido = (id, extra = {}) =>
  env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `pedidos_documento/${id}`), pedidoNuevo(extra));
  });

test('PD-01. El interesado pide un documento "a pedido" [PERMITIDO]', async () => {
  await avisoConDocumentos();
  await assertSucceeds(addDoc(collection(como(COMPRADOR), 'pedidos_documento'), pedidoNuevo()));
});

test('PD-02. No se pide lo que dice "sin información" o no está declarado [PROHIBIDO]', async () => {
  await avisoConDocumentos();
  const col = collection(como(COMPRADOR), 'pedidos_documento');
  await assertFails(addDoc(col, pedidoNuevo({ documento: 'agua' })));
  await assertFails(addDoc(col, pedidoNuevo({ documento: 'suelo' })));
  await assertFails(addDoc(col, pedidoNuevo({ documento: 'cualquiera' })));
});

test('PD-03. Pedidos truchos: a otro responsable, a uno mismo, ya compartido o con campo sin publicar [PROHIBIDO]', async () => {
  await avisoConDocumentos();
  const col = collection(como(COMPRADOR), 'pedidos_documento');
  await assertFails(addDoc(col, pedidoNuevo({ responsableId: BROKER })));
  await assertFails(addDoc(col, pedidoNuevo({ interesadoId: OTRO })));
  await assertFails(addDoc(col, pedidoNuevo({ estado: 'compartido' })));
  await assertFails(addDoc(col, pedidoNuevo({ archivoRuta: 'pedidos_documento/x/a.pdf' })));
  await assertFails(addDoc(col, pedidoNuevo({ interesadoNombre: '' })));
  await assertFails(addDoc(col, pedidoNuevo({ extra: 'algo' })));
  await assertFails(addDoc(collection(como(DUENO), 'pedidos_documento'),
    pedidoNuevo({ interesadoId: DUENO })));
  await avisoConDocumentos({ estadoPublicacion: 'pausado', visible: false });
  await assertFails(addDoc(col, pedidoNuevo()));
});

test('PD-04. El pedido lo ven solo el interesado y quien atiende el aviso [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pd1');
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'pedidos_documento/pd1')));
  await assertSucceeds(getDoc(doc(como(DUENO), 'pedidos_documento/pd1')));
  await assertFails(getDoc(doc(como(OTRO), 'pedidos_documento/pd1')));
  await assertFails(getDoc(doc(como(BROKER), 'pedidos_documento/pd1')));
  await assertSucceeds(getDocs(query(collection(como(COMPRADOR), 'pedidos_documento'),
    where('interesadoId', '==', COMPRADOR), where('campoId', '==', 'a1'))));
  await assertSucceeds(getDocs(query(collection(como(DUENO), 'pedidos_documento'),
    where('responsableId', '==', DUENO))));
  await assertFails(getDocs(query(collection(como(OTRO), 'pedidos_documento'),
    where('responsableId', '==', DUENO))));
});

test('PD-05. "Lo subo yo": el archivo tiene que estar en la carpeta de ese pedido [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pd1');
  const ref = doc(como(DUENO), 'pedidos_documento/pd1');
  await assertFails(updateDoc(ref, { estado: 'compartido', archivoRuta: 'pedidos_documento/otro/a.pdf', fechaRespuesta: new Date() }));
  await assertFails(updateDoc(ref, { estado: 'compartido', archivoRuta: 'activos/a1/privado/documentos/d1/a.pdf', fechaRespuesta: new Date() }));
  await assertFails(updateDoc(ref, { estado: 'compartido', fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(ref, { estado: 'compartido', archivoRuta: 'pedidos_documento/pd1/123_escritura.pdf', fechaRespuesta: new Date() }));
});

test('PD-06. Solo quien atiende el aviso responde; el interesado y otros no [PROHIBIDO]', async () => {
  await guardarPedido('pd1');
  const datos = { estado: 'compartido', archivoRuta: 'pedidos_documento/pd1/a.pdf', fechaRespuesta: new Date() };
  await assertFails(updateDoc(doc(como(COMPRADOR), 'pedidos_documento/pd1'), datos));
  await assertFails(updateDoc(doc(como(OTRO), 'pedidos_documento/pd1'), datos));
  await assertFails(updateDoc(doc(como(BROKER), 'pedidos_documento/pd1'), datos));
  await assertFails(updateDoc(doc(como(DUENO), 'pedidos_documento/pd1'),
    { estado: 'alEscriturar', fechaRespuesta: new Date(), documento: 'mensura' }));
});

test('PD-07. "Se presenta al escriturar" y "No por ahora"; después se puede subir [PERMITIDO]', async () => {
  await guardarPedido('pd1');
  await guardarPedido('pd2');
  await assertSucceeds(updateDoc(doc(como(DUENO), 'pedidos_documento/pd1'),
    { estado: 'alEscriturar', fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'pedidos_documento/pd1'),
    { estado: 'compartido', archivoRuta: 'pedidos_documento/pd1/a.pdf', fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'pedidos_documento/pd2'),
    { estado: 'rechazado', fechaRespuesta: new Date() }));
  // Un "no por ahora" ya no se cambia (el interesado puede volver a pedir).
  await assertFails(updateDoc(doc(como(DUENO), 'pedidos_documento/pd2'),
    { estado: 'compartido', archivoRuta: 'pedidos_documento/pd2/a.pdf', fechaRespuesta: new Date() }));
});

test('PD-08. Dejar de compartir; lo revocado no vuelve solo [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pd1', { estado: 'compartido', archivoRuta: 'pedidos_documento/pd1/a.pdf', fechaRespuesta: new Date() });
  const ref = doc(como(DUENO), 'pedidos_documento/pd1');
  await assertFails(updateDoc(ref, { estado: 'rechazado', fechaRespuesta: new Date() }));
  await assertFails(updateDoc(ref, { estado: 'revocado', archivoRuta: 'pedidos_documento/pd1/b.pdf', fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(ref, { estado: 'revocado', fechaRespuesta: new Date() }));
  await assertFails(updateDoc(ref, { estado: 'compartido', fechaRespuesta: new Date() }));
});

test('PD-09. El interesado cancela un pedido sin responder; nadie borra [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pd1');
  await guardarPedido('pd2', { estado: 'alEscriturar', fechaRespuesta: new Date() });
  await assertSucceeds(updateDoc(doc(como(COMPRADOR), 'pedidos_documento/pd1'), { estado: 'cancelado' }));
  await assertFails(updateDoc(doc(como(COMPRADOR), 'pedidos_documento/pd2'), { estado: 'cancelado' }));
  await assertFails(deleteDoc(doc(como(COMPRADOR), 'pedidos_documento/pd2')));
  await assertFails(deleteDoc(doc(como(DUENO), 'pedidos_documento/pd2')));
});

test('PD-10. El aviso lleva qué documentos tiene (solo la lista y los dos estados) [PERMITIDO / PROHIBIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  await assertSucceeds(updateDoc(ref, { documentos: { escritura: 'aPedido', otbn: 'sinInfo' } }));
  await assertFails(updateDoc(ref, { documentos: { escritura: 'compartido' } }));
  await assertFails(updateDoc(ref, { documentos: { contrato: 'aPedido' } }));
  await assertFails(updateDoc(ref, { documentos: { escritura: 'https://link-al-archivo' } }));
  await assertFails(updateDoc(ref, { documentos: 'todo' }));
});

// ------------------------- MERC-3D: CONDICIONES Y MEJORAS (01/12/2026) -------------------------
test('MJ-01. El aviso lleva condiciones y mejoras de las listas [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    condiciones: ['negociable', 'tranqueraCerrada'],
    mejoras: ['casco', 'agua', 'silos'],
  }));
});

test('MJ-02. Condiciones o mejoras inventadas, o que no son lista [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  await assertFails(updateDoc(ref, { condiciones: ['regalado'] }));
  await assertFails(updateDoc(ref, { mejoras: ['pileta'] }));
  await assertFails(updateDoc(ref, { mejoras: 'casco' }));
  await assertFails(updateDoc(ref, { condiciones: { negociable: true } }));
});

// ------------------------- AF-169 SITUACIÓN DEL TÍTULO (02/12/2026) -------------------------
test('TIT-01. El aviso lleva la situación del título de la lista [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  for (const t of ['escriturado', 'adjudicado', 'sucesion', 'posesion']) {
    await assertSucceeds(updateDoc(ref, { situacionTitulo: t }));
  }
  await assertSucceeds(updateDoc(ref, { situacionTitulo: deleteField() }));
});

test('TIT-02. Situación inventada, vacía o que no es texto [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  await assertFails(updateDoc(ref, { situacionTitulo: 'garantizado' }));
  await assertFails(updateDoc(ref, { situacionTitulo: '' }));
  await assertFails(updateDoc(ref, { situacionTitulo: ['escriturado'] }));
  await assertFails(updateDoc(ref, { situacionTitulo: true }));
});

// ------------------------- MERC-MAPA (01/12/2026) -------------------------
test('MAP-01. El aviso lleva el mapa (zona o exacto) [PERMITIDO]', async () => {
  await assertSucceeds(publicarComoLaApp(DUENO));
  await assertSucceeds(updateDoc(doc(como(DUENO), 'activos_publicos/a1'), {
    mapa: { lat: -27.45, lng: -59.0, exacta: false },
    documentos: { ubicacion: 'aPedido' },
  }));
});

test('MAP-02. Mapa con datos raros [PROHIBIDO]', async () => {
  await publicarComoLaApp(DUENO);
  const ref = doc(como(DUENO), 'activos_publicos/a1');
  await assertFails(updateDoc(ref, { mapa: { lat: 'cerca', lng: -59, exacta: false } }));
  await assertFails(updateDoc(ref, { mapa: { lat: -127, lng: -59, exacta: false } }));
  await assertFails(updateDoc(ref, { mapa: { lat: -27, lng: -59 } }));
  await assertFails(updateDoc(ref, { mapa: { lat: -27, lng: -59, exacta: false, dueno: 'x' } }));
});

test('MAP-03. La ubicación exacta se comparte con el punto, sin archivo [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pu1', { documento: 'ubicacion' });
  await guardarPedido('pu2');
  const ref = doc(como(DUENO), 'pedidos_documento/pu1');
  await assertFails(updateDoc(ref, { estado: 'compartido', punto: { lat: 'x', lng: 1 }, fechaRespuesta: new Date() }));
  await assertFails(updateDoc(ref, { estado: 'compartido', fechaRespuesta: new Date() }));
  // Un punto no sirve para compartir la escritura.
  await assertFails(updateDoc(doc(como(DUENO), 'pedidos_documento/pu2'),
    { estado: 'compartido', punto: { lat: -27.4, lng: -59.1 }, fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(ref, { estado: 'compartido', punto: { lat: -27.4123, lng: -59.1234 }, fechaRespuesta: new Date() }));
  await assertSucceeds(getDoc(doc(como(COMPRADOR), 'pedidos_documento/pu1')));
});

test('MAP-04. Al dejar de compartir, el punto se tiene que borrar [PERMITIDO / PROHIBIDO]', async () => {
  await guardarPedido('pu3', { documento: 'ubicacion', estado: 'compartido',
    punto: { lat: -27.4, lng: -59.1 }, fechaRespuesta: new Date() });
  const ref = doc(como(DUENO), 'pedidos_documento/pu3');
  await assertFails(updateDoc(ref, { estado: 'revocado', fechaRespuesta: new Date() }));
  await assertSucceeds(updateDoc(ref, { estado: 'revocado', punto: deleteField(), fechaRespuesta: new Date() }));
});


// ------------------------- INV. INVITAR POR MAIL O CÓDIGO (AF-171, 02/12/2026) -------------------------
// El dueño deja una invitación (Gmail y/o código). Quien la acepta la marca
// como usada y crea SUS permisos con motivo "invitacion:<código>".

const MAIL_ENC = 'encargado@gmail.com';
const conMail = (uid, email, verificado = true) =>
  env.authenticatedContext(uid, { email, email_verified: verificado }).firestore();

const PERMISOS_PROD = ['ver__produccion', 'crear__produccion', 'modificar__produccion'];

const invitacionDe = (extra = {}) => ({
  activoId: 'a1', nombreCampo: 'Campo de prueba', creadoPor: DUENO, rol: 'encargado',
  permisos: PERMISOS_PROD, email: MAIL_ENC, fecha: new Date(), vence: enDias(7), ...extra,
});

const guardarInvitacion = (id, extra = {}) => env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `invitaciones/${id}`), invitacionDe(extra));
});

const permisoInvitado = (codigo, permiso, ambito, extra = {}) => autorizacionDe(permiso, ambito, {
  fechaInicio: new Date(Date.now() - 60 * 1000), fechaOtorgamiento: new Date(),
  motivo: `invitacion:${codigo}`, ...extra,
});

// Acepta: primero marca la invitación (hora del servidor), después crea un permiso.
const aceptar = async (db, codigo, permiso = 'crear', ambito = 'produccion', extra = {}) => {
  await updateDoc(doc(db, `invitaciones/${codigo}`), { usadoPor: extra.usuarioAutorizado ?? ENCARGADO, usadoEn: serverTimestamp() });
  return setDoc(doc(db, 'autorizaciones_activos', idAut(permiso, ambito, extra.usuarioAutorizado ?? ENCARGADO, extra.activoId ?? 'a1')),
    permisoInvitado(codigo, permiso, ambito, extra));
};

test('INV-01. El dueño invita por mail con un código de 8 letras [PERMITIDO]', async () => {
  await assertSucceeds(setDoc(doc(como(DUENO), 'invitaciones/ABCD2345'), invitacionDe()));
  await assertSucceeds(setDoc(doc(como(DUENO), 'invitaciones/SINMAIL2'), invitacionDe({ email: '' })));
  await assertSucceeds(setDoc(doc(como(DUENO), 'invitaciones/PROFE234'),
    invitacionDe({ rol: 'profesional', permisos: ['crear__expedienteProductivo'] })));
});

test('INV-02. Invitaciones truchas: no es el dueño, código raro, mail en mayúsculas, vence tarde [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(BROKER), 'invitaciones/BROK2345'), invitacionDe({ creadoPor: BROKER })));
  await assertFails(setDoc(doc(como(OTRO), 'invitaciones/OTRO2345'), invitacionDe({ creadoPor: OTRO })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/corto'), invitacionDe()));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/MAYU2345'), invitacionDe({ email: 'Encargado@Gmail.com' })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/MALM2345'), invitacionDe({ email: 'no-es-mail' })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/TARD2345'), invitacionDe({ vence: enDias(30) })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/EXTR2345'), invitacionDe({ usadoPor: ENCARGADO })));
});

test('INV-03. No se invita con permisos de más (cheques, documentos, otro rol) [PROHIBIDO]', async () => {
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/MASP2345'),
    invitacionDe({ permisos: ['ver__produccion', 'crear__operaciones'] })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/PROF2345'),
    invitacionDe({ rol: 'profesional', permisos: ['ver__produccion'] })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/ROLX2345'), invitacionDe({ rol: 'administrador' })));
  await assertFails(setDoc(doc(como(DUENO), 'invitaciones/VACI2345'), invitacionDe({ permisos: [] })));
});

test('INV-04. La persona del mail (verificado) ve su invitación; otro mail no [PERMITIDO / PROHIBIDO]', async () => {
  await guardarInvitacion('VERM2345');
  const q = (db, email) => getDocs(query(collection(db, 'invitaciones'), where('email', '==', email)));
  await assertSucceeds(q(conMail(ENCARGADO, MAIL_ENC), MAIL_ENC));
  await assertFails(q(conMail(OTRO, 'otro@gmail.com'), MAIL_ENC));
  await assertFails(q(conMail(ENCARGADO, MAIL_ENC, false), MAIL_ENC));
  // El dueño lista las que hizo.
  await assertSucceeds(getDocs(query(collection(como(DUENO), 'invitaciones'), where('creadoPor', '==', DUENO))));
});

test('INV-05. Acepta por mail o por código y crea sus permisos; ya carga en Producción [PERMITIDO]', async () => {
  await guardarInvitacion('ACEP2345');
  const db = conMail(ENCARGADO, MAIL_ENC);
  await assertSucceeds(aceptar(db, 'ACEP2345', 'ver', 'produccion'));
  await assertSucceeds(setDoc(doc(db, 'autorizaciones_activos', idAut('crear', 'produccion')),
    permisoInvitado('ACEP2345', 'crear', 'produccion')));
  // Por código, sin mail (otro usuario registrado).
  await guardarInvitacion('CODI2345', { email: '' });
  await assertSucceeds(aceptar(como('user1'), 'CODI2345', 'ver', 'produccion', { usuarioAutorizado: 'user1' }));
});

test('INV-06. Una invitación usada, vencida o propia no se acepta [PROHIBIDO]', async () => {
  await guardarInvitacion('USAD2345', { usadoPor: 'user1', usadoEn: new Date() });
  await assertFails(updateDoc(doc(como(ENCARGADO), 'invitaciones/USAD2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() }));
  await guardarInvitacion('VENC2345', { vence: enDias(-1) });
  await assertFails(updateDoc(doc(como(ENCARGADO), 'invitaciones/VENC2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() }));
  await guardarInvitacion('PROP2345');
  await assertFails(updateDoc(doc(como(DUENO), 'invitaciones/PROP2345'), { usadoPor: DUENO, usadoEn: serverTimestamp() }));
  // No se acepta a nombre de otro ni con una hora inventada.
  await guardarInvitacion('AJEN2345');
  await assertFails(updateDoc(doc(como(OTRO), 'invitaciones/AJEN2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() }));
  await assertFails(updateDoc(doc(como(ENCARGADO), 'invitaciones/AJEN2345'), { usadoPor: ENCARGADO, usadoEn: enDias(1) }));
});

test('INV-07. Sin aceptar, o con permisos que el dueño no eligió, no hay permiso [PROHIBIDO]', async () => {
  await guardarInvitacion('SINA2345');
  // No la aceptó: no puede crearse el permiso.
  await assertFails(setDoc(doc(como(ENCARGADO), 'autorizaciones_activos', idAut('ver', 'produccion')),
    permisoInvitado('SINA2345', 'ver', 'produccion')));
  const db = como(ENCARGADO);
  await updateDoc(doc(db, 'invitaciones/SINA2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() });
  // Permiso que el dueño no marcó (gastos), otro rol, o para otro campo.
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'economia')),
    permisoInvitado('SINA2345', 'ver', 'economia')));
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'produccion')),
    permisoInvitado('SINA2345', 'ver', 'produccion', { rol: 'profesional' })));
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'produccion', ENCARGADO, 'a9')),
    permisoInvitado('SINA2345', 'ver', 'produccion', { activoId: 'a9' })));
  // Que se pueda delegar, o a nombre de otro, tampoco.
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'produccion')),
    permisoInvitado('SINA2345', 'ver', 'produccion', { puedeDelegar: true })));
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'produccion', 'user1')),
    permisoInvitado('SINA2345', 'ver', 'produccion', { usuarioAutorizado: 'user1' })));
});

test('INV-08. Otro no usa la invitación que aceptó el encargado [PROHIBIDO]', async () => {
  await guardarInvitacion('ROBA2345');
  await updateDoc(doc(como(ENCARGADO), 'invitaciones/ROBA2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() });
  await assertFails(setDoc(doc(como('user1'), 'autorizaciones_activos', idAut('ver', 'produccion', 'user1')),
    permisoInvitado('ROBA2345', 'ver', 'produccion', { usuarioAutorizado: 'user1' })));
});

test('INV-09. Si el dueño quitó el acceso, la invitación vieja no lo devuelve; una nueva sí [PROHIBIDO / PERMITIDO]', async () => {
  await guardarInvitacion('VIEJ2345');
  await aceptar(como(ENCARGADO), 'VIEJ2345', 'ver', 'produccion');
  await assertSucceeds(updateDoc(doc(como(DUENO), 'autorizaciones_activos', idAut('ver', 'produccion')),
    { estado: 'revocada', fechaFin: new Date() }));
  // Con la misma invitación no vuelve.
  await assertFails(setDoc(doc(como(ENCARGADO), 'autorizaciones_activos', idAut('ver', 'produccion')),
    permisoInvitado('VIEJ2345', 'ver', 'produccion')));
  // Con una invitación nueva del dueño, sí.
  await guardarInvitacion('NUEV2345');
  await assertSucceeds(aceptar(como(ENCARGADO), 'NUEV2345', 'ver', 'produccion'));
});

test('INV-10. El dueño cancela su invitación sin usar; nadie más la borra [PERMITIDO / PROHIBIDO]', async () => {
  await guardarInvitacion('CANC2345');
  await assertFails(deleteDoc(doc(como(ENCARGADO), 'invitaciones/CANC2345')));
  await assertSucceeds(deleteDoc(doc(como(DUENO), 'invitaciones/CANC2345')));
  await guardarInvitacion('USAB2345', { usadoPor: ENCARGADO, usadoEn: new Date() });
  await assertFails(deleteDoc(doc(como(DUENO), 'invitaciones/USAB2345')));
});

test('INV-11. Si el campo cambió de dueño, la invitación del dueño anterior no sirve [PROHIBIDO]', async () => {
  await guardarInvitacion('ANTE2345', { creadoPor: 'duenoAnterior' });
  const db = como(ENCARGADO);
  await updateDoc(doc(db, 'invitaciones/ANTE2345'), { usadoPor: ENCARGADO, usadoEn: serverTimestamp() });
  await assertFails(setDoc(doc(db, 'autorizaciones_activos', idAut('ver', 'produccion')),
    permisoInvitado('ANTE2345', 'ver', 'produccion', { quienOtorga: 'duenoAnterior' })));
});

// -----------------------------------------------------------------
// AF-126 (03/12/2026): carga animal. El productor declara la
// receptividad del potrero (EV por hectárea), entre 0 y 10.
// -----------------------------------------------------------------

test('CA-01. El dueño carga hectáreas y receptividad de su potrero [PERMITIDO]', async () => {
  await cargarUnidad();
  const ref = doc(como(DUENO), 'unidades_productivas/u1');
  await assertSucceeds(updateDoc(ref, { superficieHa: 50, receptividadEvHa: 0.8 }));
  await assertSucceeds(updateDoc(ref, { receptividadEvHa: null }));
  await assertSucceeds(setDoc(doc(como(DUENO), 'unidades_productivas/u2'),
    unidadDe(DUENO, { unidadId: 'u2', receptividadEvHa: 1.5 })));
});

test('CA-02. Receptividad rara: 0, negativa, más de 10 o texto [PROHIBIDO]', async () => {
  await cargarUnidad();
  const ref = doc(como(DUENO), 'unidades_productivas/u1');
  await assertFails(updateDoc(ref, { receptividadEvHa: 0 }));
  await assertFails(updateDoc(ref, { receptividadEvHa: -1 }));
  await assertFails(updateDoc(ref, { receptividadEvHa: 25 }));
  await assertFails(updateDoc(ref, { receptividadEvHa: 'mucha' }));
  await assertFails(setDoc(doc(como(DUENO), 'unidades_productivas/u2'),
    unidadDe(DUENO, { unidadId: 'u2', receptividadEvHa: 50 })));
});

test('CA-03. Un tercero NO cambia la receptividad de un potrero ajeno [PROHIBIDO]', async () => {
  await cargarUnidad();
  await assertFails(updateDoc(doc(como(OTRO), 'unidades_productivas/u1'), { receptividadEvHa: 1 }));
});

