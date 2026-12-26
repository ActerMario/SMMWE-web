// API compatible con el SMM:WE 3.5.1 original (protocolo de Engine Tribe / Engine Kingdom).
// En el juego original: Ajustes > página 2 > API IP Address > Manual > Set, y se pone la dirección
// de este worker acabada en "/". Peticiones con formulario (x-www-form-urlencoded), respuestas JSON
// y errores con { error_type, message } (siempre con estado 200, como el servidor original).
// Las cuentas y los niveles son los mismos que los de la web.

import { gaEvento } from "./ga.js";
import { sweA351, temaAApi, temaDeApi } from "./conv351.js";
import { tieneBloqueo } from "./bloqueos.js";
import { marcarActividad } from "./index.js";

const TAGS = [
	["Tradicional", "Puzles", "Contrarreloj", "Autoavance", "Automatismos", "Corto pero intenso", "Competitivo", "Tematico", "Música", "Artístico", "Habilidad", "Disparos", "Contra jefes", "En solitario"],
	["Standard", "Puzzle-solving", "Speedrun", "Autoscroll", "Auto-Mario", "Short and Sweet", "Multiplayer Versus", "Themed", "Music", "Art", "Technical", "Shooter", "Boss battle", "Single player"],
	["Tradicional", "Puzzles", "Contra-relógio", "Avanço automático", "Automáticos", "Curto porém intenso", "Competitivo", "Temático", "Música", "Artístico", "Habilidade", "Disparos", "Contra chefes", "Sozinho"],
	["Classico", "Rompicapi", "Corsa", "Scorrimento", "Automatico", "Corto ma bello", "Competizione", "Tematico", "Musica", "Artistico", "Tecnico", "Sparatutto", "Scontro col boss", "Un giocatore"],
];
const ROWS_PERPAGE = 32;

const CORS = {
	"Access-Control-Allow-Origin": "*",
	"Access-Control-Allow-Methods": "GET, POST, OPTIONS",
	"Access-Control-Allow-Headers": "Content-Type, Authorization",
};

function out(body) {
	return new Response(JSON.stringify(body), { status: 200, headers: { "Content-Type": "application/json; charset=utf-8", ...CORS } });
}
function err(type, message) {
	return out({ error_type: type, message });
}

function tagIndex(name) {
	const n = String(name ?? "").trim().toLowerCase();
	if (!n) return -1;
	for (const list of TAGS) {
		const i = list.findIndex((t) => t.toLowerCase() === n);
		if (i >= 0) return i;
	}
	return -1;
}
function tagName(i) {
	return TAGS[0][i >= 0 && i < 14 ? i : 0];
}

async function readForm(request) {
	const ct = request.headers.get("Content-Type") || "";
	try {
		if (ct.includes("multipart/form-data")) {
			const f = await request.formData();
			const o = {};
			for (const [k, v] of f.entries()) o[k] = typeof v === "string" ? v : await v.text();
			return o;
		}
		return Object.fromEntries(new URLSearchParams(await request.text()));
	} catch {
		return {};
	}
}

function fecha(ts) {
	const d = new Date(ts * 1000);
	return `${String(d.getUTCMonth() + 1).padStart(2, "0")}/${String(d.getUTCDate()).padStart(2, "0")}/${d.getUTCFullYear()}`;
}

export function isCompatPath(path) {
	return /^\/(online\/)?user\/login$|^\/dsm\/user\/create$|^\/stages?\/|^\/load_link\/|^\/showdata$|^\/setrecord$/.test(path);
}

export async function compatRoute(request, url, path, env, h) {
	if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
	const origin = url.origin;

	// --- Archivo del nivel (GET, sin sesión): lo que el juego descarga desde "archivo" ---
	// load_link/<id>: el 3.5.1 recibe la dirección del archivo como texto JSON y luego la descarga
	let m = path.match(/^\/load_link\/([^/]+)$/);
	if (m) {
		const code = decodeURIComponent(m[1]).toUpperCase().replace(/\.SWE$/, "");
		return new Response(JSON.stringify(`${origin}/stage/${encodeURIComponent(code)}/file`), { headers: { "Content-Type": "application/json; charset=utf-8", ...CORS } });
	}
	m = path.match(/^\/stage\/([^/]+)\/file$/);
	if (m) {
		const code = decodeURIComponent(m[1]).toUpperCase().replace(/\.SWE$/, "");
		const row = await env.DB.prepare("SELECT data, name FROM levels WHERE code = ?").bind(code).first();
		if (!row) return err("029", "Level not found.");
		// Los niveles publicados desde la web están en formato OpenWE: el 3.5.1 solo carga el suyo
		return new Response(await sweA351(row.data), { headers: { "Content-Type": "text/plain; charset=utf-8", ...CORS } });
	}

	const form = await readForm(request);

	// --- Inicio de sesión: alias + password (el "token" de versión del cliente no se comprueba) ---
	if (path === "/user/login" || path === "/online/user/login") {
		const alias = h.cleanText(form.alias, 20);
		const password = String(form.password ?? "");
		const key = await h.loginKey(request, alias);
		const attempt = await env.DB.prepare("SELECT fails, locked_until, updated_at FROM login_attempts WHERE key = ?").bind(key).first();
		if (attempt && attempt.locked_until > h.now()) return err("005", "Demasiados intentos. Espera unos minutos.");
		const user = await env.DB.prepare("SELECT id, username, pass_hash, salt, banned, is_admin FROM users WHERE username = ? COLLATE BINARY").bind(alias).first();
		if (!user) {
			await h.registerLoginFail(env, key, attempt);
			return err("006", "Cuenta no encontrada.");
		}
		if (!h.safeEqual(await h.hashPassword(password, user.salt), user.pass_hash)) {
			await h.registerLoginFail(env, key, attempt);
			return err("007", "Contraseña incorrecta.");
		}
		if (attempt) await env.DB.prepare("DELETE FROM login_attempts WHERE key = ?").bind(key).run();
		if (user.banned) return err("005", "Cuenta bloqueada.");
		const auth_code = await h.createSession(env, user.id);
		gaEvento(env, h.ctx, user.id, "login", { method: "app_351" });
		const uploads = await env.DB.prepare("SELECT COUNT(*) AS n FROM levels WHERE user_id = ?").bind(user.id).first("n");
		return out({
			alias: user.username, id: String(user.id), uploads, auth_code, mobile: false,
			admin: !!user.is_admin, booster: false, mod: !!user.is_admin, username: user.username, goomba: true,
		});
	}

	// --- Crear cuenta desde el juego ---
	if (path === "/dsm/user/create") {
		const alias = h.cleanText(form.alias ?? form.username, 20);
		const password = String(form.password ?? "");
		if (!/^[A-Za-z0-9_]{3,20}$/.test(alias)) return err("006", "Usuario: 3-20 letras, números o _");
		if (password.length < 6 || password.length > 72) return err("007", "La contraseña necesita 6 caracteres o más");
		if (await env.DB.prepare("SELECT 1 AS x FROM users WHERE username = ?").bind(alias).first("x")) return err("009", "Ese usuario ya existe");
		const salt = h.randomHex(16);
		const res = await env.DB.prepare("INSERT INTO users (username, pass_hash, salt, created_at) VALUES (?, ?, ?, ?)")
			.bind(alias, await h.hashPassword(password, salt), salt, h.now()).run();
		const auth_code = await h.createSession(env, res.meta.last_row_id);
		gaEvento(env, h.ctx, res.meta.last_row_id, "sign_up", { method: "app_351" });
		return out({ success: "User created", type: "user", username: alias, alias, id: String(res.meta.last_row_id), auth_code, goomba: true, uploads: 0, mobile: false });
	}

	// --- El resto necesita sesión (auth_code) ---
	const user = form.auth_code
		? await env.DB.prepare("SELECT u.id, u.username, u.is_admin, u.banned, u.blocks, u.last_seen FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.token = ?").bind(String(form.auth_code)).first()
		: null;
	if (!user || user.banned) return err("005", "Acceso no autorizado.");
	const uid = Number(user.id) | 0;
	await marcarActividad(env, user);
	// Cosas bloqueadas a esta cuenta desde el panel (bloqueos.js)
	const bloq = (clave) => tieneBloqueo(user, clave);
	const NO = () => err("005", "Un administrador te ha bloqueado esto.");

	const detalles = async (l) => {
		const vote = await env.DB.prepare("SELECT vote FROM level_votes WHERE code = ? AND user_id = ?").bind(l.code, uid).first("vote");
		const clear = await env.DB.prepare("SELECT 1 AS x FROM level_clears WHERE code = ? AND user_id = ?").bind(l.code, uid).first("x");
		const desc = l.description || "Sin descripción";
		return {
			name: l.name, likes: String(l.likes | 0), comments: "0", dislikes: String(l.boos | 0),
			intentos: String(l.plays | 0), muertes: "0", victorias: String(l.clears | 0),
			apariencia: String(Math.min(l.style | 0, 3)),   // 4 = 3D World, que 3.5.1 no tiene: va como NSMBU
			entorno: String(temaAApi(l.theme)),
			etiquetas: `${l.tag1 >= 0 ? tagName(l.tag1) : "---"},${l.tag2 >= 0 ? tagName(l.tag2) : "---"}`,
			featured: l.promising ? "1" : "0",
			kaizo: l.kaizo ? "1" : "0",
			user_data: { completed: clear ? "yes" : "no", liked: vote === 1 ? "0" : vote === -1 ? "1" : "3" },
			record: { record: "no" },
			date: fecha(l.created_at), author: l.author,
			description: desc, descripcion: desc,
			archivo: `${origin}/stage/${encodeURIComponent(l.code)}/file`,
			id: l.code,
		};
	};
	const COLS = h.LEVEL_COLUMNS;

	// --- Desafío Super Mario: récords por dificultad (showdata) y guardar récord (setrecord) ---
	const DIFS = ["easy", "normal", "hard", "expert"];
	if (path === "/showdata") {
		const { results } = await env.DB.prepare("SELECT stars, best FROM endless_records WHERE user_id = ?").bind(uid).all();
		const best = [0, 0, 0, 0];
		for (const r of results) if (r.stars >= 1 && r.stars <= 4) best[r.stars - 1] = r.best | 0;
		const o = { discord_id: String(uid) };
		DIFS.forEach((d, i) => { o[`${d}_progress`] = 0; });
		[10, 15, 20, 30].forEach((v, i) => { o[`${DIFS[i]}_lives`] = v; });
		DIFS.forEach((d, i) => { o[`${d}_record`] = best[i]; });
		o.is_banned = 0;
		return out(o);
	}
	if (path === "/setrecord") {
		if (bloq("sinfin")) return NO();
		const md = String(form.mode ?? "").toLowerCase();
		let stars = DIFS.indexOf(md) + 1;
		if (stars <= 0) stars = Math.max(1, Math.min(4, h.toInt(md, 0) + 1));
		const record = Math.max(0, Math.min(100000, h.toInt(form.record, 0)));
		await env.DB.prepare(
			"INSERT INTO endless_records (user_id, stars, best, created_at) VALUES (?, ?, ?, ?) ON CONFLICT (user_id, stars) DO UPDATE SET best = MAX(best, excluded.best), created_at = CASE WHEN excluded.best > best THEN excluded.created_at ELSE created_at END"
		).bind(uid, stars, record, h.now()).run();
		return out({ success: "Record updated", type: "record" });
	}

	// --- Búsqueda / listas de niveles ---
	if (path === "/stages/detailed_search") {
		const where = [], args = [];
		let order = "l.created_at DESC";
		if (form.kaizo === "kaizo") where.push("l.kaizo = 1");
		else if (form.kaizo === "notkaizo") where.push("l.kaizo = 0");
		if (form.featured === "promising") where.push("l.promising = 1");
		else if (form.featured === "notpromising") where.push("l.promising = 0");
		else if (form.featured === "popular") order = "(l.likes - l.boos) DESC, l.created_at DESC";
		if (form.title) { where.push("l.name LIKE ? ESCAPE '\\'"); args.push(`%${h.cleanText(form.title, 40).replace(/[\\%_]/g, (c) => "\\" + c)}%`); }
		if (form.author) { where.push("u.username = ?"); args.push(h.cleanText(form.author, 20)); }
		if (form.aparience !== undefined && form.aparience !== "") { where.push("l.style = ?"); args.push(h.toInt(form.aparience, 0)); }
		if (form.entorno !== undefined && form.entorno !== "") {
			const e = temaDeApi(h.toInt(form.entorno, 0));
			if (e === 12) where.push("l.theme IN (12, 13)"); else { where.push("l.theme = ?"); args.push(e); }
		}
		if (form.last) { where.push("l.created_at > ?"); args.push(h.now() - Math.min(366, h.toInt(String(form.last).replace(/d$/i, ""), 7)) * 86400); }
		if (form.sort === "antiguos") order = "l.created_at ASC";
		else if (form.sort === "popular") order = "(l.likes - l.boos) DESC, l.created_at DESC";
		else if (form.sort === "notpopular") order = "(l.boos - l.likes) DESC, l.created_at DESC";
		else if (form.sort === "random") order = "RANDOM()";
		if (form.liked) where.push(`l.code IN (SELECT code FROM level_votes WHERE user_id = ${uid} AND vote = 1)`);
		else if (form.disliked) where.push(`l.code IN (SELECT code FROM level_votes WHERE user_id = ${uid} AND vote = -1)`);
		if (form.historial === "0") where.push(`l.code IN (SELECT code FROM level_clears WHERE user_id = ${uid})`);
		else if (form.historial === "1") where.push(`l.code NOT IN (SELECT code FROM level_clears WHERE user_id = ${uid})`);
		if (form.dificultad !== undefined && form.dificultad !== "") {
			const d = h.toInt(form.dificultad, -1);
			if (d >= 0 && d <= 3) where.push(h.DIFICULTAD_SQL[d]);
		}
		if (form.tags) {
			const [a, b] = String(form.tags).split(",").map(tagIndex);
			if (a >= 0) { where.push("(l.tag1 = ? OR l.tag2 = ?)"); args.push(a, a); }
			if (b >= 0 && b !== a) { where.push("(l.tag1 = ? OR l.tag2 = ?)"); args.push(b, b); }
		}
		const whereSql = where.length ? `WHERE ${where.join(" AND ")}` : "";
		const page = Math.max(1, h.toInt(form.page, 1));
		const per = Math.min(32, Math.max(1, h.toInt(form.rows_perpage, ROWS_PERPAGE)));
		const total = await env.DB.prepare(`SELECT COUNT(*) AS n FROM levels l JOIN users u ON u.id = l.user_id ${whereSql}`).bind(...args).first("n");
		const { results } = await env.DB.prepare(`SELECT ${COLS} FROM levels l JOIN users u ON u.id = l.user_id ${whereSql} ORDER BY ${order} LIMIT ? OFFSET ?`)
			.bind(...args, per, (page - 1) * per).all();
		if (!results.length) return err("029", "No se han encontrado niveles.");
		const result = [];
		for (const l of results) result.push(await detalles(l));
		return out({ type: "detailed_search", num_rows: String(total), rows_perpage: String(per), pages: String(Math.max(1, Math.ceil(total / per))), result });
	}

	// --- Subir nivel ---
	if (path === "/stage/upload") {
		if (bloq("publicar")) return NO();
		const swe = String(form.swe ?? "").trim();
		const name = h.cleanText(form.name, 32);
		if (!name) return err("010", "Nombre no válido.");
		if (swe.length < 41 || !/^[A-Za-z0-9+/=]+[0-9a-f]{40}$/.test(swe)) return err("025", "Nivel no válido.");
		if (swe.length > h.MAX_LEVEL_BYTES) return err("025", "The size of the level file is too large!");
		const recent = await env.DB.prepare("SELECT COUNT(*) AS n FROM levels WHERE user_id = ? AND created_at > ?").bind(uid, h.now() - 3600).first("n");
		if (recent >= 10) return err("025", "Demasiados niveles subidos. Espera un rato.");
		const [t1, t2] = String(form.tags ?? "").split(",").map(tagIndex);
		const theme = temaDeApi(h.toInt(form.entorno, 0));
		for (let i = 0; i < 5; i++) {
			const code = h.newLevelCode();
			try {
				await env.DB.prepare(
					"INSERT INTO levels (code, user_id, name, description, style, theme, tag1, tag2, data, created_at, lang) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
				).bind(code, uid, name, h.cleanText(form.desc, 120), Math.max(0, Math.min(3, h.toInt(form.aparience, 0))), theme, t1 ?? -1, t2 ?? -1, swe, h.now(), -1).run();
				gaEvento(env, h.ctx, uid, "publicar_nivel", { estilo: Math.max(0, Math.min(3, h.toInt(form.aparience, 0))) });
				return out({ success: "Successfully uploaded level", type: "upload", id: code });
			} catch (e) {
				if (!String(e).includes("UNIQUE")) throw e;
			}
		}
		return err("255", "No se pudo crear el código del nivel.");
	}

	// --- Nivel al azar ---
	if (path === "/stage/random") {
		const d = h.toInt(form.dificultad, -1);
		const extra = d >= 0 && d <= 3 ? `WHERE ${h.DIFICULTAD_SQL[d]}` : "";
		const l = await env.DB.prepare(`SELECT ${COLS} FROM levels l JOIN users u ON u.id = l.user_id ${extra} ORDER BY RANDOM() LIMIT 1`).first();
		if (!l) return err("029", "No se han encontrado niveles.");
		return out({ type: "id", result: await detalles(l) });
	}

	// --- Acciones sobre un nivel: stage/<id>[/...] ---
	m = path.match(/^\/stage\/([^/]+)(\/stats\/(likes|dislikes|intentos|victorias|muertes)|\/delete|\/switch\/(?:promising|kaizo))?$/);
	if (!m) return err("404", "Ruta no encontrada.");
	const code = decodeURIComponent(m[1]).toUpperCase();
	const l = await env.DB.prepare(`SELECT ${COLS}, l.user_id FROM levels l JOIN users u ON u.id = l.user_id WHERE l.code = ?`).bind(code).first();
	if (!l) return err("029", "No se han encontrado niveles.");
	const ok = (msg) => out({ success: msg, type: "stats", id: code });

	if (!m[2]) return out({ type: "id", result: await detalles(l) });
	if (m[3] === "likes" || m[3] === "dislikes") {
		if (bloq("votar")) return NO();
		if (l.user_id === uid) return err("005", "No puedes votar tus propios niveles.");
		const v = m[3] === "likes" ? 1 : -1;
		await env.DB.prepare("INSERT INTO level_votes (code, user_id, vote, created_at) VALUES (?, ?, ?, ?) ON CONFLICT (code, user_id) DO UPDATE SET vote = excluded.vote")
			.bind(code, uid, v, h.now()).run();
		await env.DB.prepare("UPDATE levels SET likes = (SELECT COUNT(*) FROM level_votes WHERE code = ?1 AND vote = 1), boos = (SELECT COUNT(*) FROM level_votes WHERE code = ?1 AND vote = -1) WHERE code = ?1").bind(code).run();
		return ok(`Successfully updated ${m[3]}`);
	}
	if (m[3] === "intentos") {
		if (bloq("jugar")) return NO();
		const r = await env.DB.prepare("INSERT OR IGNORE INTO level_players (code, user_id, created_at) VALUES (?, ?, ?)").bind(code, uid, h.now()).run();
		if (r.meta && r.meta.changes > 0) await env.DB.prepare("UPDATE levels SET plays = plays + 1 WHERE code = ?").bind(code).run();
		return ok("Successfully updated plays");
	}
	if (m[3] === "victorias") {
		if (bloq("records")) return NO();
		const r = await env.DB.prepare("INSERT OR IGNORE INTO level_clears (code, user_id, created_at) VALUES (?, ?, ?)").bind(code, uid, h.now()).run();
		if (r.meta && r.meta.changes > 0) await env.DB.prepare("UPDATE levels SET clears = clears + 1 WHERE code = ?").bind(code).run();
		return ok("Successfully updated clears");
	}
	if (m[3] === "muertes") return ok("Successfully updated deaths");
	if (m[2] === "/delete") {
		if (l.user_id !== uid && !user.is_admin) return err("005", "Acceso no autorizado.");
		if (bloq(l.user_id === uid ? "borrar_propios" : "admin_borrar")) return NO();
		await env.DB.prepare("DELETE FROM levels WHERE code = ?").bind(code).run();
		return out({ success: "Successfully deleted level", type: "delete", id: code });
	}
	if (m[2] === "/switch/promising" || m[2] === "/switch/kaizo") {
		const col = m[2] === "/switch/kaizo" ? "kaizo" : "promising";
		if (!user.is_admin) return err("005", "Acceso no autorizado.");
		if (bloq("admin_prometedores")) return NO();
		await env.DB.prepare(`UPDATE levels SET ${col} = 1 - ${col} WHERE code = ?`).bind(code).run();
		return ok(`Successfully switched ${col}`);
	}
	return err("404", "Ruta no encontrada.");
}
