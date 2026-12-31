import { adminPage, adminRoute } from "./admin.js";
import { isCompatPath, compatRoute } from "./compat.js";
import { puenteServidor, puenteRoute, PuenteError } from "./puente.js";
import { tieneBloqueo, leerBloqueos } from "./bloqueos.js";
import { Salas } from "./salas.js";
import { crearAmigos } from "./amigos.js";
import { crearMundos } from "./mundos.js";
import { crearVinculos } from "./vinculos.js";
import { crearComentarios } from "./comentarios.js";
import { fichaExtra, sumarStats } from "./estadisticas.js";
export { Salas };
// Servidor online de OpenWE: cuentas y niveles mundiales.
// Cloudflare Worker + D1. Sin dependencias.

const DEFAULT_PAGE_SIZE = 10;
const MAX_PAGE_SIZE = 20;
const MAX_LEVEL_BYTES = 1_500_000; // D1 admite filas de hasta ~2 MB
const PBKDF2_ITERATIONS = 100_000; // máximo permitido por WebCrypto en Workers
const CODE_ALPHABET = "0123456789BCDFGHJKLMNPQRSTVWXY"; // sin vocales para evitar palabras

const CORS = {
	"Access-Control-Allow-Origin": "*",
	"Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
	"Access-Control-Allow-Headers": "Content-Type, Authorization, X-Servidor, X-Servidor-Token",
	"Access-Control-Max-Age": "86400",
};

class HttpError extends Error {
	constructor(status, code) {
		super(code);
		this.status = status;
		this.code = code;
	}
}

function json(body, status = 200) {
	return new Response(JSON.stringify(body), {
		status,
		headers: { "Content-Type": "application/json; charset=utf-8", ...CORS },
	});
}

async function readJson(request) {
	try {
		return await request.json();
	} catch {
		throw new HttpError(400, "json_invalido");
	}
}

function now() {
	return Math.floor(Date.now() / 1000);
}

function toHex(buf) {
	return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function randomHex(bytes) {
	return toHex(crypto.getRandomValues(new Uint8Array(bytes)));
}

async function hashPassword(password, saltHex) {
	const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(password), "PBKDF2", false, ["deriveBits"]);
	const salt = new Uint8Array(saltHex.match(/../g).map((h) => parseInt(h, 16)));
	const bits = await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt, iterations: PBKDF2_ITERATIONS }, key, 256);
	return toHex(bits);
}

function safeEqual(a, b) {
	if (a.length !== b.length) return false;
	let diff = 0;
	for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
	return diff === 0;
}

function newLevelCode() {
	const r = crypto.getRandomValues(new Uint8Array(9));
	const c = [...r].map((n) => CODE_ALPHABET[n % CODE_ALPHABET.length]).join("");
	return `${c.slice(0, 3)}-${c.slice(3, 6)}-${c.slice(6, 9)}`;
}

// ID de jugador (como el de los niveles: XXX-XXX-XXX): sale de su número de usuario, desordenado para
// que no se vea seguido, con una letra de comprobación al final
const MK_N = 30n ** 8n, MK_A = 2654435761n, MK_B = 123456789012n;
function makerCode(uid) {
	let n = (BigInt(uid) * MK_A + MK_B) % MK_N, c = "";
	for (let i = 0; i < 8; i++) { c = CODE_ALPHABET[Number(n % 30n)] + c; n /= 30n; }
	let k = 0;
	for (const ch of c) k = (k * 7 + CODE_ALPHABET.indexOf(ch) + 3) % 30;
	c += CODE_ALPHABET[k];
	return `${c.slice(0, 3)}-${c.slice(3, 6)}-${c.slice(6, 9)}`;
}
function makerIdFromCode(code) {
	const c = String(code ?? "").toUpperCase().replace(/-/g, "");
	if (!/^[0-9BCDFGHJKLMNPQRSTVWXY]{9}$/.test(c)) return 0;
	let n = 0n, k = 0;
	for (let i = 0; i < 8; i++) { const d = CODE_ALPHABET.indexOf(c[i]); n = n * 30n + BigInt(d); k = (k * 7 + d + 3) % 30; }
	if (CODE_ALPHABET[k] !== c[8]) return 0;
	// inverso de MK_A módulo MK_N
	let [a, m, x0, x1] = [MK_A, MK_N, 0n, 1n];
	while (a > 1n) { const q = a / m; [a, m] = [m, a % m]; [x0, x1] = [x1 - q * x0, x0]; }
	const inv = ((x1 % MK_N) + MK_N) % MK_N;
	const uid = (((n - MK_B) % MK_N + MK_N) % MK_N) * inv % MK_N;
	return uid > 0n && uid < 1000000000n ? Number(uid) : 0;
}

// Amigos, notificaciones y chat: se crea al primer uso (necesita funciones de este archivo)
let AMIGOS = null;
let MUNDOS = null;
let COMENTARIOS = null;
function comentarios() {
	return COMENTARIOS ??= crearComentarios({ HttpError, json, readJson, cleanText, toInt, now, currentUser, exigir });
}
function mundos() {
	return MUNDOS ??= crearMundos({ HttpError, json, readJson, toInt, now, currentUser, exigir, newLevelCode, hashSemilla });
}
function amigos() {
	return AMIGOS ??= crearAmigos({ HttpError, json, readJson, cleanText, now, currentUser, makerIdFromCode });
}

// Vincular la cuenta con Discord
let VINCULOS = null;
function vinculos() {
	return VINCULOS ??= crearVinculos({ HttpError, json, readJson, cleanText, now, currentUser, randomHex });
}

function cleanText(value, max) {
	return String(value ?? "")
		.replace(/[\u0000-\u0009\u000B-\u001F\u007F]/g, "")
		.trim()
		.slice(0, max);
}

function toInt(value, fallback) {
	const n = Number.parseInt(value, 10);
	return Number.isFinite(n) ? n : fallback;
}

async function currentUser(request, env) {
	const auth = request.headers.get("Authorization") || "";
	const token = auth.startsWith("Bearer ") ? auth.slice(7) : "";
	if (!token) throw new HttpError(401, "sin_sesion");
	const row = await env.DB.prepare(
		"SELECT u.id, u.username, u.is_admin, u.banned, u.character, u.blocks, u.last_seen FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.token = ?"
	).bind(token).first();
	if (!row) throw new HttpError(401, "sesion_invalida");
	if (row.banned) throw new HttpError(403, "cuenta_bloqueada");
	await marcarActividad(env, row);
	return row;
}

// Última actividad de la cuenta (el panel /admin muestra quién está jugando ahora).
// Solo se escribe si han pasado 30 s, para no tocar la base de datos en cada petición.
export async function marcarActividad(env, user) {
	const t = now();
	if (t - (user.last_seen | 0) < 30) return;
	user.last_seen = t;
	await env.DB.prepare("UPDATE users SET last_seen = ? WHERE id = ?").bind(t, user.id).run();
}

// "Sigo conectado" (cada minuto): guarda en qué menú está y le devuelve los mensajes de los
// administradores que aún no ha visto
async function ping(request, env) {
	const yo = await currentUser(request, env);
	let mensajes = [];
	try {
		let menu = "";
		try { const b = await request.json(); menu = cleanText(b && b.menu, 40); } catch { }
		if (menu) await env.DB.prepare("UPDATE users SET menu = ? WHERE id = ? AND menu != ?").bind(menu, yo.id, menu).run();
		const { results } = await env.DB.prepare(
			"SELECT id, de, texto FROM admin_mensajes WHERE user_id = ? AND entregado = 0 ORDER BY id LIMIT 5").bind(yo.id).all();
		if (results.length)
			await env.DB.prepare(`UPDATE admin_mensajes SET entregado = 1 WHERE id IN (${results.map(() => "?").join(",")})`)
				.bind(...results.map((r) => r.id)).run();
		mensajes = results.map((r) => ({ de: r.de, texto: r.texto }));
	} catch (e) {
		// Sin las tablas nuevas (falta aplicar schema.sql) el aviso sigue funcionando
		console.error("ping", e);
	}
	return json({ ok: true, mensajes });
}

// Cosas del juego que un administrador ha bloqueado a esta cuenta (bloqueos.js)
function exigir(user, clave) {
	if (user && tieneBloqueo(user, clave)) throw new HttpError(403, "bloqueado_" + clave);
}

async function createSession(env, userId) {
	const token = randomHex(32);
	await env.DB.prepare("INSERT INTO sessions (token, user_id, created_at) VALUES (?, ?, ?)").bind(token, userId, now()).run();
	return token;
}

// --- Cuentas ---

async function register(request, env) {
	const body = await readJson(request);
	const username = cleanText(body.username, 20);
	const password = String(body.password ?? "");
	if (!/^[A-Za-z0-9_]{3,20}$/.test(username)) throw new HttpError(400, "usuario_invalido");
	if (password.length < 6 || password.length > 72) throw new HttpError(400, "contrasena_invalida");

	const exists = await env.DB.prepare("SELECT 1 FROM users WHERE username = ?").bind(username).first();
	if (exists) throw new HttpError(409, "usuario_ocupado");

	const salt = randomHex(16);
	const hash = await hashPassword(password, salt);
	const res = await env.DB.prepare("INSERT INTO users (username, pass_hash, salt, created_at) VALUES (?, ?, ?, ?)")
		.bind(username, hash, salt, now()).run();
	const token = await createSession(env, res.meta.last_row_id);
	return json({ token, username }, 201);
}

// Límite de inicios de sesión: tras 5 fallos seguidos hay que esperar 5 minutos. Se cuenta por usuario
// y conexión, para que nadie pueda dejar fuera al dueño de una cuenta fallando a propósito desde otro
// sitio, y la clave va resumida para no guardar direcciones IP.
const MAX_LOGIN_FAILS = 5;
const LOGIN_LOCK_SECONDS = 300;

async function loginKey(request, username) {
	const ip = request.headers.get("CF-Connecting-IP") || "";
	return toHex(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(`${ip}|${username.toLowerCase()}`)));
}

async function registerLoginFail(env, key, row) {
	const t = now();
	const fails = (row && t - row.updated_at < LOGIN_LOCK_SECONDS ? row.fails : 0) + 1;
	const locked = fails >= MAX_LOGIN_FAILS;
	await env.DB.prepare(
		"INSERT INTO login_attempts (key, fails, locked_until, updated_at) VALUES (?, ?, ?, ?) ON CONFLICT (key) DO UPDATE SET fails = excluded.fails, locked_until = excluded.locked_until, updated_at = excluded.updated_at"
	).bind(key, locked ? 0 : fails, locked ? t + LOGIN_LOCK_SECONDS : 0, t).run();
	await env.DB.prepare("DELETE FROM login_attempts WHERE updated_at < ?").bind(t - 86400).run();
	return locked;
}

async function login(request, env) {
	const body = await readJson(request);
	const username = cleanText(body.username, 20);
	const password = String(body.password ?? "");
	const key = await loginKey(request, username);
	const attempt = await env.DB.prepare("SELECT fails, locked_until, updated_at FROM login_attempts WHERE key = ?").bind(key).first();
	if (attempt && attempt.locked_until > now()) return json({ error: "demasiados_intentos", espera: attempt.locked_until - now() }, 429);
	// El nombre de usuario tiene que ir escrito exactamente igual, mayúsculas incluidas (la tabla compara
	// sin distinguirlas para que no haya dos cuentas "Pepe" y "pepe", así que aquí se fuerza BINARY)
	const user = await env.DB.prepare("SELECT id, username, pass_hash, salt, banned FROM users WHERE username = ? COLLATE BINARY").bind(username).first();
	if (!user || !safeEqual(await hashPassword(password, user.salt), user.pass_hash)) {
		if (await registerLoginFail(env, key, attempt)) return json({ error: "demasiados_intentos", espera: LOGIN_LOCK_SECONDS }, 429);
		throw new HttpError(401, "credenciales_incorrectas");
	}
	if (attempt) await env.DB.prepare("DELETE FROM login_attempts WHERE key = ?").bind(key).run();
	if (user.banned) throw new HttpError(403, "cuenta_bloqueada");
	const token = await createSession(env, user.id);
	return json({ token, username: user.username });
}

// Personaje elegido en Ajustes (0 Mario, 1 Luigi, 2 Toad, 3 Toadette): lo muestra el panel /admin
async function setCharacter(request, env) {
	const user = await currentUser(request, env);
	const body = await readJson(request);
	const character = Math.max(0, Math.min(3, toInt(body.character, 0)));
	await env.DB.prepare("UPDATE users SET character = ? WHERE id = ?").bind(character, user.id).run();
	return json({ ok: true, character });
}

// Cambiar la contraseña desde el bot de Discord (/setup con la cuenta ya creada). Solo lo puede llamar el
// bot: la clave está en el secreto CLAVE_BOT, y si no se ha puesto, esta ruta no existe. La cuenta va por su
// ID de jugador, que no cambia aunque se cambie el nombre. No sirve para cuentas de administrador.
async function botPassword(request, env) {
	const clave = env.CLAVE_BOT || "";
	if (clave.length < 20) throw new HttpError(404, "ruta_no_encontrada");
	if (!safeEqual(request.headers.get("Authorization") || "", "Bearer " + clave)) throw new HttpError(401, "no_autorizado");
	const body = await readJson(request);
	const password = String(body.password ?? "");
	if (password.length < 6 || password.length > 72) throw new HttpError(400, "contrasena_invalida");
	const user = await env.DB.prepare("SELECT id, username, is_admin, banned FROM users WHERE id = ?").bind(makerIdFromCode(body.id)).first();
	if (!user) throw new HttpError(404, "usuario_no_encontrado");
	if (user.is_admin) throw new HttpError(403, "cuenta_protegida");
	if (user.banned) throw new HttpError(403, "cuenta_bloqueada");
	const salt = randomHex(16);
	const hash = await hashPassword(password, salt);
	// Se cierran todas sus sesiones: si alguien más tenía la contraseña, se queda fuera
	await env.DB.batch([
		env.DB.prepare("UPDATE users SET pass_hash = ?, salt = ? WHERE id = ?").bind(hash, salt, user.id),
		env.DB.prepare("DELETE FROM sessions WHERE user_id = ?").bind(user.id),
	]);
	return json({ ok: true, username: user.username });
}

async function logout(request, env) {
	const user = await currentUser(request, env);
	const token = request.headers.get("Authorization").slice(7);
	await env.DB.prepare("DELETE FROM sessions WHERE token = ? AND user_id = ?").bind(token, user.id).run();
	return json({ ok: true });
}

// --- Niveles ---

const LEVEL_COLUMNS =
	"l.code, l.name, l.description, l.style, l.theme, l.theme2, l.tag1, l.tag2, l.plays, l.clears, l.likes, l.boos, l.promising, l.kaizo, l.created_at, l.comments, l.comments_lock, l.record_ms, (SELECT ru.username FROM users ru WHERE ru.id = l.record_user) AS record_name, u.username AS author, u.character AS author_character, u.outfit AS author_outfit";

const SORTS = {
	recent: "l.created_at DESC",
	oldest: "l.created_at ASC",
	popular: "l.plays DESC, l.created_at DESC",
	// Prometedores: los que un administrador ha marcado con la estrella (como en SMM:WE 3.3.3), los últimos primero
	promising: "l.created_at DESC",
	kaizo: "l.created_at DESC",   // los marcados con la calavera
};

async function listLevels(request, url, env) {
	const sortKey = SORTS[url.searchParams.get("sort")] ? url.searchParams.get("sort") : "recent";
	const page = Math.max(0, toInt(url.searchParams.get("page"), 0));
	const size = Math.min(MAX_PAGE_SIZE, Math.max(1, toInt(url.searchParams.get("size"), DEFAULT_PAGE_SIZE)));
	const q = cleanText(url.searchParams.get("q"), 40);
	const author = cleanText(url.searchParams.get("author"), 20);
	const tag = toInt(url.searchParams.get("tag"), -1);
	const style = toInt(url.searchParams.get("style"), -1);
	const theme = toInt(url.searchParams.get("theme"), -1);

	const where = [];
	const args = [];
	if (q) {
		where.push("(l.name LIKE ? ESCAPE '\\' OR l.code = ?)");
		args.push(`%${q.replace(/[\\%_]/g, (m) => "\\" + m)}%`, q.toUpperCase());
	}
	if (author) {
		where.push("u.username = ?");
		args.push(author);
	}
	if (tag >= 0) {
		where.push("(l.tag1 = ? OR l.tag2 = ?)");
		args.push(tag, tag);
	}
	// Búsqueda por etiquetas (hasta 2, como en el original): el nivel tiene que llevar todas
	const tags = String(url.searchParams.get("tags") ?? "").split(",").map((t) => toInt(t, -1)).filter((t) => t >= 0).slice(0, 2);
	for (const t of tags) {
		where.push("(l.tag1 = ? OR l.tag2 = ?)");
		args.push(t, t);
	}
	if (style >= 0) {
		where.push("l.style = ?");
		args.push(style);
	}
	if (theme >= 0) {
		where.push("(l.theme = ? OR l.theme2 = ?)");   // (theme2: el de la zona secundaria, -1 si no tiene)
		args.push(theme, theme);
	}
	if (sortKey === "promising") where.push("l.promising = 1");
	if (sortKey === "kaizo") where.push("l.kaizo = 1");
	// Filtro "Tiempo" de la búsqueda: niveles de los últimos N días
	const days = toInt(url.searchParams.get("days"), 0);
	if (days > 0) {
		where.push("l.created_at > ?");
		args.push(now() - Math.min(days, 366) * 86400);
	}
	// Filtro "Popularidad": más o menos jugados (tiene prioridad sobre el orden)
	const pop = url.searchParams.get("popularity");
	// Pestaña de la estrella: niveles que ha jugado el usuario, el último jugado primero
	let playedSort = "";
	// "of": las listas de la ficha de otro jugador (jugados, me gusta, primeros en superarlo)
	const deOtro = cleanText(url.searchParams.get("of") || "", 20);
	const usuarioLista = async () => {
		if (!deOtro) return currentUser(request, env);
		const o = await env.DB.prepare("SELECT id FROM users WHERE username = ?").bind(deOtro).first();
		if (!o) throw new HttpError(404, "usuario_no_encontrado");
		return o;
	};
	if (url.searchParams.get("played") === "1") {
		const user = await usuarioLista();
		const uid = Number(user.id) | 0;
		where.push(`l.code IN (SELECT code FROM level_players WHERE user_id = ${uid})`);
		playedSort = `(SELECT p.created_at FROM level_players p WHERE p.code = l.code AND p.user_id = ${uid}) DESC`;
	}
	// Filtro "Dificultad" (1-4, la misma que el Desafío de Mario Sin Fin)
	const dif = toInt(url.searchParams.get("difficulty"), 0);
	if (dif >= 1 && dif <= 4) where.push(DIFICULTAD_SQL[dif - 1]);
	// Filtro "Idioma etiquetas": idioma del juego de quien publicó el nivel
	const lang = toInt(url.searchParams.get("lang"), -1);
	if (lang >= 0) {
		where.push("l.lang = ?");
		args.push(lang);
	}
	// Filtro "Kaizo": marcados o no con la calavera
	const kz = url.searchParams.get("kaizo");
	if (kz === "1" || kz === "0") where.push(`l.kaizo = ${kz === "1" ? 1 : 0}`);
	// Filtro "Prometedores": marcados o no con la estrella de administrador
	const prom = url.searchParams.get("promising");
	if (prom === "1" || prom === "0") where.push(`l.promising = ${prom === "1" ? 1 : 0}`);
	// Filtros "Historial" (superados / jugados sin superar) y "Reacción" (¡Genial! / ¡Así no!): necesitan sesión
	const hist = url.searchParams.get("cleared"), reac = url.searchParams.get("reaction"), prim = url.searchParams.get("first");
	if (hist === "1" || hist === "0" || reac === "1" || reac === "-1" || prim === "1") {
		// (el historial es siempre el tuyo)
		const user = (deOtro && hist !== "1" && hist !== "0") ? await usuarioLista() : await currentUser(request, env);
		const uid = Number(user.id) | 0;
		if (hist === "1") where.push(`l.code IN (SELECT code FROM level_clears WHERE user_id = ${uid})`);
		if (hist === "0") where.push(`l.code IN (SELECT code FROM level_players WHERE user_id = ${uid}) AND l.code NOT IN (SELECT code FROM level_clears WHERE user_id = ${uid})`);
		// Primeros en superarlo: el primero que lo superó sin contar a su creador (y no niveles tuyos)
		if (prim === "1") where.push(`l.user_id != ${uid} AND (SELECT c.user_id FROM level_clears c WHERE c.code = l.code AND c.user_id != l.user_id ORDER BY c.created_at, c.rowid LIMIT 1) = ${uid}`);
		if (reac === "1" || reac === "-1") where.push(`l.code IN (SELECT code FROM level_votes WHERE user_id = ${uid} AND vote = ${reac === "1" ? 1 : -1})`);
	}
	const sort = playedSort ? playedSort : pop === "most" ? "l.plays DESC, l.created_at DESC"
		: pop === "least" ? "l.plays ASC, l.created_at DESC"
		: SORTS[sortKey];
	const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";

	// Las dos consultas van juntas en un solo viaje a la base de datos (antes eran dos y tardaba el doble)
	const [cuenta, lista] = await env.DB.batch([
		env.DB.prepare(`SELECT COUNT(*) AS n FROM levels l JOIN users u ON u.id = l.user_id ${whereSql}`).bind(...args),
		env.DB.prepare(`SELECT ${LEVEL_COLUMNS} FROM levels l JOIN users u ON u.id = l.user_id ${whereSql} ORDER BY ${sort} LIMIT ? OFFSET ?`)
			.bind(...args, size, page * size),
	]);
	const total = (cuenta.results[0] && cuenta.results[0].n) || 0;
	const results = lista.results;

	return json({ levels: results, total, page, pages: Math.max(1, Math.ceil(total / size)) });
}

async function getLevel(code, env) {
	const level = await env.DB.prepare(`SELECT ${LEVEL_COLUMNS} FROM levels l JOIN users u ON u.id = l.user_id WHERE l.code = ?`)
		.bind(code).first();
	if (!level) throw new HttpError(404, "nivel_no_encontrado");
	return json(level);
}

async function downloadLevel(request, code, env) {
	const row = await env.DB.prepare("SELECT data FROM levels WHERE code = ?").bind(code).first();
	if (!row) throw new HttpError(404, "nivel_no_encontrado");
	// "plays" cuenta jugadores distintos (con sesión iniciada), no partidas: cada usuario suma una sola vez
	let user = null;
	try { user = await currentUser(request, env); } catch (e) { user = null; }
	exigir(user, "jugar");
	// Solo cuenta al jugarlo (?play=1), no al descargarlo
	if (user && new URL(request.url).searchParams.get("play") === "1") {
		const res = await env.DB.prepare("INSERT OR IGNORE INTO level_players (code, user_id, created_at) VALUES (?, ?, ?)")
			.bind(code, user.id, now()).run();
		if (res.meta && res.meta.changes > 0)
			await env.DB.prepare("UPDATE levels SET plays = plays + 1 WHERE code = ?").bind(code).run();
	}
	// Voto que ya tenía el jugador (1 ¡Genial!, -1 ¡Así no!, 0 ninguno) para mostrarlo en la pausa
	let vote = 0;
	if (user)
		vote = (await env.DB.prepare("SELECT vote FROM level_votes WHERE code = ? AND user_id = ?").bind(code, user.id).first("vote")) || 0;
	return json({ code, data: row.data, vote });
}

// Voto ¡Genial! (1) / ¡Así no! (-1) / quitar voto (0). Un voto por jugador; se puede cambiar.
async function voteLevel(request, code, env) {
	const user = await currentUser(request, env);
	exigir(user, "votar");
	const body = await readJson(request);
	const vote = Math.max(-1, Math.min(1, toInt(body.vote, 0)));
	const owner = await env.DB.prepare("SELECT user_id FROM levels WHERE code = ?").bind(code).first("user_id");
	if (owner === null || owner === undefined) throw new HttpError(404, "nivel_no_encontrado");
	// No se pueden votar los niveles propios
	if (owner === user.id) throw new HttpError(403, "nivel_propio");
	if (vote === 0)
		await env.DB.prepare("DELETE FROM level_votes WHERE code = ? AND user_id = ?").bind(code, user.id).run();
	else
		await env.DB.prepare(
			"INSERT INTO level_votes (code, user_id, vote, created_at) VALUES (?, ?, ?, ?) ON CONFLICT (code, user_id) DO UPDATE SET vote = excluded.vote"
		).bind(code, user.id, vote, now()).run();
	await env.DB.prepare(
		"UPDATE levels SET likes = (SELECT COUNT(*) FROM level_votes WHERE code = ?1 AND vote = 1), boos = (SELECT COUNT(*) FROM level_votes WHERE code = ?1 AND vote = -1) WHERE code = ?1"
	).bind(code).run();
	const counts = await env.DB.prepare("SELECT likes, boos FROM levels WHERE code = ?").bind(code).first();
	return json({ vote, likes: counts.likes, boos: counts.boos });
}

// Reporte de nivel: 0 insultos/contenido, 1 imposible, 2 abusa de un bug, 3 récord hackeado.
// Un reporte por jugador y nivel (si repite, se actualiza el motivo).
async function reportLevel(request, code, env) {
	const user = await currentUser(request, env);
	exigir(user, "reportar");
	const body = await readJson(request);
	const reason = toInt(body.reason, -1);
	if (reason < 0 || reason > 3) throw new HttpError(400, "motivo_invalido");
	const exists = await env.DB.prepare("SELECT 1 AS x FROM levels WHERE code = ?").bind(code).first("x");
	if (!exists) throw new HttpError(404, "nivel_no_encontrado");
	await env.DB.prepare(
		"INSERT INTO level_reports (code, user_id, reason, created_at) VALUES (?, ?, ?, ?) ON CONFLICT (code, user_id) DO UPDATE SET reason = excluded.reason, created_at = excluded.created_at"
	).bind(code, user.id, reason, now()).run();
	return json({ ok: true });
}

async function publishLevel(request, env) {
	const user = await currentUser(request, env);
	exigir(user, "publicar");
	const body = await readJson(request);
	const name = cleanText(body.name, 32);
	const data = String(body.data ?? "");
	if (!name) throw new HttpError(400, "nombre_invalido");
	// Los .swe son base64 + hash HMAC-SHA1 de 40 caracteres hexadecimales
	if (data.length < 41 || !/^[A-Za-z0-9+/=]+[0-9a-f]{40}$/.test(data)) throw new HttpError(400, "nivel_invalido");
	if (data.length > MAX_LEVEL_BYTES) throw new HttpError(413, "nivel_demasiado_grande");

	const recent = await env.DB.prepare("SELECT COUNT(*) AS n FROM levels WHERE user_id = ? AND created_at > ?")
		.bind(user.id, now() - 3600).first("n");
	if (recent >= 10) throw new HttpError(429, "demasiadas_publicaciones");

	for (let attempt = 0; attempt < 5; attempt++) {
		const code = newLevelCode();
		try {
			await env.DB.prepare(
				"INSERT INTO levels (code, user_id, name, description, style, theme, theme2, tag1, tag2, data, created_at, lang, comments_lock) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
			).bind(
				code, user.id, name, cleanText(body.description, 120),
				toInt(body.style, 0), toInt(body.theme, 0), Math.max(-1, Math.min(14, toInt(body.theme2, -1))), toInt(body.tag1, -1), toInt(body.tag2, -1),
				data, now(), Math.max(-1, Math.min(4, toInt(body.lang, -1))), toInt(body.comments_lock, 0) === 1 ? 1 : 0
			).run();
			await amigos().avisarNivelNuevo(env, user.id, code);   // aviso a tus amigos
			return json({ code }, 201);
		} catch (e) {
			if (!String(e).includes("UNIQUE")) throw e;
		}
	}
	throw new HttpError(500, "codigo_no_disponible");
}

async function deleteLevel(request, code, env) {
	const user = await currentUser(request, env);
	exigir(user, "borrar_propios");
	const res = await env.DB.prepare("DELETE FROM levels WHERE code = ? AND user_id = ?").bind(code, user.id).run();
	if (!res.meta.changes) throw new HttpError(404, "nivel_no_encontrado");
	try { await env.DB.prepare("DELETE FROM level_comments WHERE code = ?").bind(code).run(); } catch {}
	return json({ ok: true });
}

// --- Desafío de Mario Sin Fin ---
// Dificultad de un nivel según cuántos de los que lo jugaron lo superaron (clears / plays).
// Con pocos datos (menos de 3 jugadores) se considera Fácil.
const DIFICULTAD_SQL = [
	"(l.plays < 3 OR l.clears * 1.0 / l.plays >= 0.5)",
	"(l.plays >= 3 AND l.clears * 1.0 / l.plays >= 0.2 AND l.clears * 1.0 / l.plays < 0.5)",
	"(l.plays >= 3 AND l.clears * 1.0 / l.plays >= 0.05 AND l.clears * 1.0 / l.plays < 0.2)",
	"(l.plays >= 3 AND l.clears * 1.0 / l.plays < 0.05)",
];

// Marca un nivel como superado por el usuario (una vez por usuario)
async function clearLevel(request, code, env) {
	const user = await currentUser(request, env);
	exigir(user, "records");
	const exists = await env.DB.prepare("SELECT 1 AS x FROM levels WHERE code = ?").bind(code).first("x");
	if (!exists) throw new HttpError(404, "nivel_no_encontrado");
	const res = await env.DB.prepare("INSERT OR IGNORE INTO level_clears (code, user_id, created_at) VALUES (?, ?, ?)")
		.bind(code, user.id, now()).run();
	// Récord de tiempo (milisegundos): solo cambia si es mejor que el que había. Las versiones de antes no lo mandan.
	let ms = 0, record = false;
	try { ms = toInt((await request.json())?.ms, 0); } catch { ms = 0; }
	if (ms >= 500 && ms <= 5999999) {
		const r = await env.DB.prepare("UPDATE levels SET record_ms = ?1, record_user = ?2 WHERE code = ?3 AND (record_ms = 0 OR record_ms > ?1)")
			.bind(ms, user.id, code).run();
		record = !!(r.meta && r.meta.changes > 0);
	}
	if (res.meta && res.meta.changes > 0) {
		await env.DB.prepare("UPDATE levels SET clears = clears + 1 WHERE code = ?").bind(code).run();
		await amigos().avisarSuperado(env, user.id, code);   // aviso al creador si sois amigos
	}
	// "1st Clear!": tu superación acaba de entrar y es la única que hay
	let first = false;
	if (res.meta && res.meta.changes > 0)
		first = (await env.DB.prepare("SELECT COUNT(*) AS n FROM level_clears WHERE code = ?").bind(code).first("n")) == 1;
	return json({ ok: true, first, record });
}

// Siguiente nivel "al azar" para Sin Fin (stars 1-4). Evita los niveles propios y los de ?exclude=;
// si no hay ninguno de esa dificultad, se elige entre todos. Como en 3.5.1 (el azar no se siembra),
// la elección es fija: misma dificultad y mismos niveles ya jugados => mismo nivel siguiente.
// Se queda el nivel con el hash (semilla + código) más bajo, así publicar niveles nuevos casi
// nunca cambia la secuencia (solo si el nuevo saca un hash menor).
function hashSemilla(texto) {
	let h = 2166136261;
	for (let i = 0; i < texto.length; i++) h = Math.imul(h ^ texto.charCodeAt(i), 16777619);
	return h >>> 0;
}
async function endlessNext(request, url, env) {
	let uid = 0;
	let yo = null;
	try { yo = await currentUser(request, env); uid = Number(yo.id) | 0; } catch (e) { uid = 0; }
	exigir(yo, "sinfin");
	const stars = Math.max(1, Math.min(4, toInt(url.searchParams.get("stars"), 1)));
	const excl = String(url.searchParams.get("exclude") ?? "").split(",").map((c) => c.trim().toUpperCase())
		.filter((c) => /^[0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3}$/.test(c)).slice(0, 50);
	const base = ["l.user_id != ?"];
	const args = [uid];
	if (excl.length) {
		base.push(`l.code NOT IN (${excl.map(() => "?").join(",")})`);
		args.push(...excl);
	}
	// ?partida= cuenta los Game Over: tras perder todas las vidas la secuencia empieza por otro nivel
	const semilla = stars + "|" + toInt(url.searchParams.get("partida"), 0) + "|" + excl.join(",");
	const elegir = async (where, binds) => {
		const { results } = await env.DB.prepare(`SELECT l.code FROM levels l WHERE ${where}`).bind(...binds).all();
		if (!results || !results.length) return null;
		let code = null, mejor = Infinity;
		for (const r of results) {
			const h = hashSemilla(semilla + ":" + r.code);
			if (h < mejor) { mejor = h; code = r.code; }
		}
		return env.DB.prepare(`SELECT ${LEVEL_COLUMNS} FROM levels l JOIN users u ON u.id = l.user_id WHERE l.code = ?`).bind(code).first();
	};
	const pick = (extra) => elegir([...base, ...extra].join(" AND "), args);
	let level = await pick([DIFICULTAD_SQL[stars - 1]]);
	if (!level) level = await pick([]);
	// Si no hay más niveles (pocos publicados o todos jugados), se permiten repetidos y los propios
	if (!level) {
		level = await elegir("1 = 1", []);
	}
	if (!level) throw new HttpError(404, "sin_niveles");
	return json(level);
}

// Récord de Sin Fin (niveles superados) por dificultad: se guarda el mejor
async function endlessRecord(request, url, env) {
	const user = await currentUser(request, env);
	exigir(user, "sinfin");
	if (request.method === "GET") {
		const stars = Math.max(1, Math.min(4, toInt(url.searchParams.get("stars"), 1)));
		const best = await env.DB.prepare("SELECT best FROM endless_records WHERE user_id = ? AND stars = ?")
			.bind(user.id, stars).first("best");
		return json({ stars, best: best || 0 });
	}
	const body = await readJson(request);
	const stars = Math.max(1, Math.min(4, toInt(body.stars, 1)));
	const record = Math.max(0, Math.min(100000, toInt(body.record, 0)));
	await env.DB.prepare(
		"INSERT INTO endless_records (user_id, stars, best, created_at) VALUES (?, ?, ?, ?) ON CONFLICT (user_id, stars) DO UPDATE SET best = MAX(best, excluded.best), created_at = CASE WHEN excluded.best > best THEN excluded.created_at ELSE created_at END"
	).bind(user.id, stars, record, now()).run();
	const best = await env.DB.prepare("SELECT best FROM endless_records WHERE user_id = ? AND stars = ?").bind(user.id, stars).first("best");
	return json({ stars, best });
}

// Partidas de Sin Fin guardadas en la cuenta, una por dificultad. lives = 0: no hay partida (Game Over), pero se
// recuerda "lost" (partidas perdidas), que cambia el nivel con el que empieza la siguiente
// Modo Historia: encargos hechos (h, uno por cifra), partes del castillo (p: 0, 1 en obras, 2 terminada) y monedas.
// Al guardar se junta con lo que ya había: lo hecho en otro dispositivo no se pierde
async function historia(request, env, method) {
	const user = await currentUser(request, env);
	try {
		const a = await env.DB.prepare("SELECT m, h, p, fin, seen FROM story_runs WHERE user_id = ?").bind(user.id).first();
		if (method === "GET") return json(a ?? { m: 0, h: "", p: "", fin: 0, seen: 0 });
		const b = await readJson(request);
		if (!/^[01]{120}$/.test(b.h) || !/^[012]{12}$/.test(b.p)) throw new HttpError(400, "datos_no_validos");
		const mayor = (x, y) => (y && y.length === x.length) ? [...x].map((c, i) => (c > y[i] ? c : y[i])).join("") : x;
		const entre = (v, z) => Math.max(0, Math.min(z, toInt(v, 0)));
		await env.DB.prepare(
			"INSERT INTO story_runs (user_id, m, h, p, fin, seen, updated_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7) ON CONFLICT (user_id) DO UPDATE SET m = ?2, h = ?3, p = ?4, fin = ?5, seen = ?6, updated_at = ?7"
		).bind(user.id, entre(b.m, 99999), mayor(b.h, a?.h), mayor(b.p, a?.p), Math.max(entre(b.fin, 1), a?.fin ?? 0), Math.max(entre(b.seen, 2), a?.seen ?? 0), now()).run();
		return json({ ok: true });
	} catch (e) {
		if (/no such table/i.test(String(e?.message ?? e))) throw new HttpError(404, "ruta_no_encontrada");   // falta la migración: se sigue con lo del dispositivo
		throw e;
	}
}

async function endlessRuns(request, env) {
	const user = await currentUser(request, env);
	exigir(user, "sinfin");
	const { results } = await env.DB.prepare("SELECT stars, lives, cleared, node, played, skipped, lost, themes, last FROM endless_runs WHERE user_id = ?").bind(user.id).all();
	return json({ runs: results });
}

async function endlessRun(request, env) {
	const user = await currentUser(request, env);
	exigir(user, "sinfin");
	const b = await readJson(request);
	const entre = (v, a, z) => Math.max(a, Math.min(z, toInt(v, a)));
	const themes = String(b.themes ?? "").split(",").slice(0, 6).map((t) => Math.max(-1, Math.min(14, toInt(t, -1)))).join(",");
	const last = String(b.last ?? "").slice(0, 900);
	const played = String(b.played ?? "").split(",").filter((c) => /^[0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3}$/.test(c)).slice(-41).join(",");
	await env.DB.prepare(
		"INSERT INTO endless_runs (user_id, stars, lives, cleared, node, played, skipped, lost, updated_at, themes, last) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11) ON CONFLICT (user_id, stars) DO UPDATE SET lives = ?3, cleared = ?4, node = ?5, played = ?6, skipped = ?7, lost = ?8, updated_at = ?9, themes = ?10, last = ?11"
	).bind(user.id, entre(b.stars, 1, 4), entre(b.lives, 0, 99), entre(b.cleared, 0, 100000), entre(b.node, 0, 5), played, entre(b.skipped, 0, 100000), entre(b.lost, 0, 1000000), now(), themes, last).run();
	return json({ ok: true });
}

// --- Clasificaciones ---
// "Prometedores": creadores ordenados por los ¡Genial! que han recibido sus niveles.
// "Kaizo": cuántos niveles Kaizo tienen como récord el tiempo de cada jugador.
// "Sin Fin" (stars 1-4): mejores récords (niveles superados seguidos) de cada dificultad.
async function rankings(url, env) {
	const pedido = url.searchParams.get("type");
	const type = (pedido === "endless" || pedido === "kaizo") ? pedido : "creators";
	if (type === "kaizo") {
		const { results } = await env.DB.prepare(
			"SELECT u.username AS name, u.character AS character, u.outfit AS outfit, COUNT(*) AS record FROM levels l JOIN users u ON u.id = l.record_user WHERE l.kaizo = 1 AND l.record_user > 0 GROUP BY u.id ORDER BY record DESC, u.id ASC LIMIT 50"
		).all();
		return json({ type, entries: results });
	}
	if (type === "endless") {
		const stars = Math.max(1, Math.min(4, toInt(url.searchParams.get("stars"), 1)));
		const { results } = await env.DB.prepare(
			"SELECT u.username AS name, u.character AS character, u.outfit AS outfit, e.best AS record FROM endless_records e JOIN users u ON u.id = e.user_id WHERE e.stars = ? AND e.best > 0 ORDER BY e.best DESC, e.created_at ASC LIMIT 50"
		).bind(stars).all();
		return json({ entries: results });
	}
	const { results } = await env.DB.prepare(
		"SELECT u.username AS name, u.character AS character, u.outfit AS outfit, SUM(l.likes) AS record FROM levels l JOIN users u ON u.id = l.user_id GROUP BY u.id HAVING record > 0 ORDER BY record DESC, MIN(l.created_at) ASC LIMIT 50"
	).all();
	return json({ entries: results });
}

// Ficha del creador (Niveles Mundiales → tu icono): puntos de creador (suma de ¡Genial!), niveles
// subidos, superados y medallas (puesto en la clasificación de creadores y en la del Desafío Sin Fin)
async function profile(request, url, env) {
	let u;
	const name = cleanText(url.searchParams.get("user") || "", 20);
	const porId = makerIdFromCode(url.searchParams.get("id"));
	if (url.searchParams.get("id") && !porId) throw new HttpError(404, "usuario_no_encontrado");
	if (porId) u = await env.DB.prepare("SELECT id, username, character FROM users WHERE id = ?").bind(porId).first();
	else if (name) u = await env.DB.prepare("SELECT id, username, character FROM users WHERE username = ?").bind(name).first();
	else u = await currentUser(request, env);
	if (!u) throw new HttpError(404, "usuario_no_encontrado");
	const uid = Number(u.id) | 0;
	const [niv, sup, jug, sinfin, rank] = await env.DB.batch([
		env.DB.prepare("SELECT COUNT(*) AS n, COALESCE(SUM(likes), 0) AS likes, COALESCE(SUM(plays), 0) AS plays FROM levels WHERE user_id = ?").bind(uid),
		env.DB.prepare("SELECT COUNT(*) AS n FROM level_clears WHERE user_id = ?").bind(uid),
		env.DB.prepare("SELECT COUNT(*) AS n FROM level_players WHERE user_id = ?").bind(uid),
		env.DB.prepare("SELECT stars, best, (SELECT COUNT(*) FROM endless_records e2 WHERE e2.stars = e.stars AND (e2.best > e.best OR (e2.best = e.best AND e2.created_at < e.created_at))) + 1 AS puesto FROM endless_records e WHERE user_id = ? AND best > 0").bind(uid),
		env.DB.prepare("SELECT COUNT(*) + 1 AS puesto FROM (SELECT user_id, SUM(likes) AS t FROM levels GROUP BY user_id) WHERE t > (SELECT COALESCE(SUM(likes), 0) FROM levels WHERE user_id = ?)").bind(uid),
	]);
	const n = niv.results[0] || {};
	const pts = Number(n.likes) | 0;
	const endless = [0, 0, 0, 0], endlessRank = [0, 0, 0, 0];
	for (const r of sinfin.results) {
		const k = (Number(r.stars) | 0) - 1;
		if (k >= 0 && k < 4) { endless[k] = Number(r.best) | 0; endlessRank[k] = Number(r.puesto) | 0; }
	}
	return json({
		...(await fichaExtra(env, uid, now())),
		name: u.username, character: Number(u.character) | 0,
		uploaded: Number(n.n) | 0, maker_points: pts, plays: Number(n.plays) | 0,
		cleared: Number(sup.results[0]?.n) | 0, played: Number(jug.results[0]?.n) | 0,
		maker_rank: pts > 0 ? (Number(rank.results[0]?.puesto) | 0) : 0,
		endless, endless_rank: endlessRank,
		maker_id: makerCode(uid), outfit: await outfitOf(uid, env),
	});
}

// Cambiar el nombre de usuario (pantalla Maker → Cambiar nombre)
// Ropa del personaje (pantalla del creador), para que los demás la vean en tu ficha. Si la base de datos
// aún no tiene la columna (falta la migración de schema.sql) no se guarda, sin dar error
async function outfitOf(uid, env) {
	try { return (await env.DB.prepare("SELECT outfit FROM users WHERE id = ?").bind(uid).first("outfit")) || ""; }
	catch { return ""; }
}
async function setOutfit(request, env) {
	const user = await currentUser(request, env);
	const body = await readJson(request);
	const outfit = String(body.outfit ?? "");
	// Detrás del último número puede ir el Mii (4.0.0): 18 ceros, si se usa y sus 46 valores de 3 cifras
	if (!/^[0-9,-]{0,80}(\.0{18}[01]\d{138})?$/.test(outfit)) throw new HttpError(400, "datos_no_validos");
	// El estampado 9 (el fantasma) es solo de Acter_Mario: a los demás se les quita
	const partes = outfit.split(",");
	if (partes[5] === "9" && String(user.username || "").toLowerCase() !== "acter_mario") partes[5] = "0";
	try { await env.DB.prepare("UPDATE users SET outfit = ? WHERE id = ?").bind(partes.join(","), user.id).run(); }
	catch { return json({ ok: false }); }
	// "Al jugar" activado o no (3.0.0): también va con la cuenta
	if (body.play === 0 || body.play === 1) {
		try { await env.DB.prepare("UPDATE users SET skin_play = ? WHERE id = ?").bind(body.play, user.id).run(); } catch {}
	}
	return json({ ok: true });
}
// Tu personaje tal como está en la cuenta, para verlo igual en todos los dispositivos. play: -1 = nunca se ha elegido
async function getOutfit(request, env) {
	const user = await currentUser(request, env);
	let play = -1;
	try { play = Number(await env.DB.prepare("SELECT skin_play FROM users WHERE id = ?").bind(user.id).first("skin_play") ?? -1); } catch {}
	return json({ character: Number(user.character) | 0, outfit: await outfitOf(user.id, env), play });
}

async function setName(request, env) {
	const user = await currentUser(request, env);
	const body = await readJson(request);
	const username = cleanText(body.username, 20);
	if (!/^[A-Za-z0-9_]{3,20}$/.test(username)) throw new HttpError(400, "usuario_invalido");
	if (username !== user.username) {
		const exists = await env.DB.prepare("SELECT 1 FROM users WHERE username = ? AND id <> ?").bind(username, user.id).first();
		if (exists) throw new HttpError(409, "usuario_ocupado");
		await env.DB.prepare("UPDATE users SET username = ? WHERE id = ?").bind(username, user.id).run();
	}
	return json({ ok: true, username });
}

// /api/mii/<c cara | b cuerpo><ancho>_<código de Mii Studio>.png
async function miiImagen(path, url, ctx) {
	const m = /^\/api\/mii\/([cb])(96|270|512)_(00[0-9a-f]{92})\.png$/.exec(path);
	if (!m) throw new HttpError(404, "ruta_no_encontrada");
	const clave = new Request(url.origin + path), cache = caches.default;
	const hay = await cache.match(clave);
	if (hay) return hay;
	const r = await fetch(`https://studio.mii.nintendo.com/miis/image.png?data=${m[3]}&type=${m[1] === "c" ? "face" : "all_body"}&width=${m[2]}&instanceCount=1`);
	if (!r.ok || !String(r.headers.get("Content-Type")).startsWith("image/")) throw new HttpError(502, "mii_no_disponible");
	const sale = new Response(await r.arrayBuffer(), { headers: { "Content-Type": "image/png", "Cache-Control": "public, max-age=31536000, immutable", ...CORS } });
	ctx.waitUntil(cache.put(clave, sale.clone()));
	return sale;
}

// --- Router ---

async function route(request, env, ctx) {
	const url = new URL(request.url);
	const path = url.pathname.replace(/\/+$/, "");
	const method = request.method;

	if (method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
	if (path === "" || path === "/api") return json({ name: "OpenWE online", ok: true });
	// Puente hacia un servidor hecho para el SMM:WE 3.5.1 (API manual de la web)
	if (path.startsWith("/api/")) {
		const base = puenteServidor(request, url.origin);
		if (base) {
			const r = await puenteRoute(request, url, path, base);
			return json(r.body, r.status);
		}
	}

	// Multijugador en red: WebSocket con el Durable Object de las salas
	if (path === "/api/mp") {
		if (!env.SALAS) throw new HttpError(503, "multijugador_no_disponible");
		return env.SALAS.get(env.SALAS.idFromName("global")).fetch(request);
	}
	// Dibujo de un Mii: lo hace Mii Studio (Nintendo), que no deja usarlo desde otras webs; de aquí sale con permiso
	// y guardado para siempre (el mismo código es siempre el mismo dibujo)
	if (path.startsWith("/api/mii/") && method === "GET") return miiImagen(path, url, ctx);
	if (path === "/api/register" && method === "POST") return register(request, env);
	if (path === "/api/login" && method === "POST") return login(request, env);
	if (path === "/api/logout" && method === "POST") return logout(request, env);
	if (path === "/api/bot/password" && method === "POST") return botPassword(request, env);
	if (path === "/api/me" && method === "GET") { const yo = await currentUser(request, env); return json({ ...yo, blocks: leerBloqueos(yo.blocks) }); }
	if (path === "/api/me/character" && method === "POST") return setCharacter(request, env);
	if (path === "/api/me/name" && method === "POST") return setName(request, env);
	if (path === "/api/me/outfit" && method === "GET") return getOutfit(request, env);
	if (path === "/api/me/outfit" && method === "POST") return setOutfit(request, env);
	// Partidas, intentos y vidas perdidas para la ficha
	if (path === "/api/me/stats" && method === "POST") { const yo = await currentUser(request, env); await sumarStats(env, yo.id, await readJson(request)); return json({ ok: true }); }
	if (path === "/api/me/story" && (method === "GET" || method === "POST")) return historia(request, env, method);
	if (path === "/api/profile" && method === "GET") return profile(request, url, env);
	// Amigos, notificaciones y chat (amigos.js)
	if (path.startsWith("/api/friends") || path.startsWith("/api/notifications") || path === "/api/chat") {
		const r = await amigos().ruta(request, url, path, method, env);
		if (r) return r;
	}
	// Supermundos y Contrarrelojes Ninji (mundos.js)
	if (path.startsWith("/api/worlds") || path.startsWith("/api/ninji")) {
		const r = await mundos().ruta(request, url, path, method, env);
		if (r) return r;
	}
	if (path.startsWith("/api/discord/")) {
		const r = await vinculos()(request, url, path, method, env);
		if (r) return r;
	}
	// El juego lo llama cada minuto mientras hay sesión: "sigo conectado"
	if (path === "/api/me/ping" && method === "POST") return ping(request, env);
	if (path === "/admin") return adminPage();
	// Protocolo del SMM:WE 3.5.1 original (para usar este servidor como "API IP Address" manual)
	if (isCompatPath(path))
		return compatRoute(request, url, path, env, { cleanText, toInt, now, hashPassword, safeEqual, createSession, randomHex, newLevelCode,
			loginKey, registerLoginFail, LEVEL_COLUMNS, DIFICULTAD_SQL, MAX_LEVEL_BYTES, ctx });
	if (path.startsWith("/api/admin/")) return adminRoute(request, url, path, method, env, { currentUser, HttpError, json, readJson, toInt, cleanText, now, LEVEL_COLUMNS, makerCode });

	if (path === "/api/rankings" && method === "GET") return rankings(url, env);
	if (path === "/api/endless/next" && method === "GET") return endlessNext(request, url, env);
	if (path === "/api/endless/runs" && method === "GET") return endlessRuns(request, env);
	if (path === "/api/endless/run" && method === "POST") return endlessRun(request, env);
	if (path === "/api/endless/record" && (method === "GET" || method === "POST")) return endlessRecord(request, url, env);
	if (path === "/api/levels" && method === "GET") return listLevels(request, url, env);
	if (path === "/api/levels" && method === "POST") return publishLevel(request, env);

	if (path.startsWith("/api/levels/")) {
		const r = await comentarios().ruta(request, url, path, method, env);
		if (r) return r;
	}
	const m = path.match(/^\/api\/levels\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})(\/data|\/vote|\/report|\/clear)?$/i);
	if (m) {
		const code = m[1].toUpperCase();
		if (m[2] === "/vote" && method === "POST") return voteLevel(request, code, env);
		if (m[2] === "/report" && method === "POST") return reportLevel(request, code, env);
		if (m[2] === "/clear" && method === "POST") return clearLevel(request, code, env);
		if (m[2] === "/data" && method === "GET") return downloadLevel(request, code, env);
		if (!m[2] && method === "GET") return getLevel(code, env);
		if (!m[2] && method === "DELETE") return deleteLevel(request, code, env);
	}
	throw new HttpError(404, "ruta_no_encontrada");
}

export default {
	async fetch(request, env, ctx) {
		try {
			return await route(request, env, ctx);
		} catch (e) {
			if (e instanceof HttpError) return json({ error: e.code }, e.status);
			if (e instanceof PuenteError) return json({ error: e.code }, e.status);
			console.error(e);
			return json({ error: "error_interno" }, 500);
		}
	},
};
