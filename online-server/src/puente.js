// Puente para que la web pueda usar servidores hechos para el SMM:WE 3.5.1 (API IP Address manual).
// La web sigue hablando con este worker con su API de siempre (/api/...), pero con la cabecera
// "X-Servidor: <dirección del servidor 3.5.1>". El worker traduce cada petición al protocolo del 3.5.1
// (formularios POST con discord_id y auth_code) y convierte la respuesta al formato de la web.
// Hace falta porque esos servidores no mandan cabeceras CORS y el navegador no deja hablar con ellos.
// El "token" del cliente solo se manda si el usuario lo ha puesto él mismo en Ajustes; no se incluye
// ninguno de serie.

import { temaAApi, temaDeApi } from "./conv351.js";

const TAGS_ES = ["Tradicional", "Puzles", "Contrarreloj", "Autoavance", "Automatismos", "Corto pero intenso", "Competitivo", "Tematico", "Música", "Artístico", "Habilidad", "Disparos", "Contra jefes", "En solitario"];
const TAGS = [
	TAGS_ES,
	["Standard", "Puzzle-solving", "Speedrun", "Autoscroll", "Auto-Mario", "Short and Sweet", "Multiplayer Versus", "Themed", "Music", "Art", "Technical", "Shooter", "Boss battle", "Single player"],
	["Tradicional", "Puzzles", "Contra-relógio", "Avanço automático", "Automáticos", "Curto porém intenso", "Competitivo", "Temático", "Música", "Artístico", "Habilidade", "Disparos", "Contra chefes", "Sozinho"],
	["Classico", "Rompicapi", "Corsa", "Scorrimento", "Automatico", "Corto ma bello", "Competizione", "Tematico", "Musica", "Artistico", "Tecnico", "Sparatutto", "Scontro col boss", "Un giocatore"],
];
const DIFS = ["easy", "normal", "hard", "expert"];
const MAX_BYTES = 3_000_000;
const TIMEOUT_MS = 15000;

class PuenteError extends Error {
	constructor(status, code) {
		super(code);
		this.status = status;
		this.code = code;
	}
}

export function puenteServidor(request, ownOrigin) {
	const raw = String(request.headers.get("X-Servidor") ?? "").trim();
	if (!raw) return null;
	let u;
	try { u = new URL(raw); } catch { throw new PuenteError(400, "servidor_invalido"); }
	if ((u.protocol !== "http:" && u.protocol !== "https:") || u.username || u.password) throw new PuenteError(400, "servidor_invalido");
	if (u.origin === ownOrigin) return null; // es este mismo servidor: no hace falta puente
	let base = u.origin + u.pathname;
	if (!base.endsWith("/")) base += "/";
	return base;
}

function tagIndex(name) {
	const n = String(name ?? "").trim().toLowerCase();
	if (!n || n === "---") return -1;
	for (const list of TAGS) {
		const i = list.findIndex((t) => t.toLowerCase() === n);
		if (i >= 0) return i;
	}
	return -1;
}

function int(v, d = 0) {
	const n = parseInt(v, 10);
	return Number.isFinite(n) ? n : d;
}

// "MM/DD/YYYY" -> segundos desde 1970
function fechaUnix(s) {
	const m = String(s ?? "").match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})/);
	if (!m) return 0;
	return Math.floor(Date.UTC(int(m[3]), int(m[1]) - 1, int(m[2])) / 1000);
}

// Nivel del 3.5.1 -> nivel de la web
function nivel(r) {
	const [t1, t2] = String(r.etiquetas ?? "").split(",").map(tagIndex);
	const liked = String(r.user_data?.liked ?? "3");
	return {
		code: String(r.id ?? ""),
		name: String(r.name ?? ""),
		description: String(r.description ?? r.descripcion ?? ""),
		style: int(r.apariencia),
		theme: temaDeApi(int(r.entorno)),
		tag1: t1 ?? -1,
		tag2: t2 ?? -1,
		plays: int(r.intentos),
		likes: int(r.likes),
		boos: int(r.dislikes),
		clears: int(r.victorias),
		promising: String(r.featured) === "1" ? 1 : 0,
		kaizo: String(r.kaizo) === "1" ? 1 : 0,
		created_at: fechaUnix(r.date),
		author: String(r.author ?? ""),
		vote: liked === "0" ? 1 : liked === "1" ? -1 : 0,
		completed: String(r.user_data?.completed) === "yes",
	};
}

// Sesión: el token de la web lleva dentro el id y el auth_code del servidor 3.5.1
function leerSesion(request) {
	const h = request.headers.get("Authorization") || "";
	const m = h.match(/^Bearer p1\.([A-Za-z0-9_-]+)$/);
	if (!m) return null;
	try {
		const o = JSON.parse(atob(m[1].replace(/-/g, "+").replace(/_/g, "/")));
		return { id: String(o.i ?? ""), auth: String(o.a ?? "") };
	} catch {
		return null;
	}
}
function crearSesion(id, auth) {
	return "p1." + btoa(JSON.stringify({ i: String(id), a: String(auth) })).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function leerTexto(res) {
	const len = int(res.headers.get("Content-Length"), 0);
	if (len > MAX_BYTES) throw new PuenteError(413, "respuesta_demasiado_grande");
	const t = await res.text();
	if (t.length > MAX_BYTES) throw new PuenteError(413, "respuesta_demasiado_grande");
	return t;
}

export async function puenteRoute(request, url, path, base) {
	const method = request.method;
	const ses = leerSesion(request);
	const tokenCliente = String(request.headers.get("X-Servidor-Token") ?? "").trim();
	let body = {};
	if (method === "POST") {
		try { body = await request.json(); } catch { body = {}; }
	}

	const llamar = async (ruta, campos = {}, conSesion = true) => {
		const f = new URLSearchParams();
		if (tokenCliente) f.set("token", tokenCliente);
		if (conSesion) {
			if (!ses) throw new PuenteError(401, "sin_sesion");
			f.set("discord_id", ses.id);
			f.set("auth_code", ses.auth);
		}
		for (const [k, v] of Object.entries(campos)) if (v !== undefined && v !== null) f.set(k, String(v));
		// Las redirecciones (p. ej. de http a https) se siguen a mano: fetch las convierte en GET
		// y el servidor se queda sin el formulario (y dice que falta el token)
		let res;
		let destino = base + ruta;
		const fin = Date.now() + TIMEOUT_MS;
		for (let saltos = 0; ; saltos++) {
			try {
				res = await fetch(destino, {
					method: "POST",
					headers: { "Content-Type": "application/x-www-form-urlencoded", "User-Agent": "GameMaker HTTP" },
					body: f.toString(),
					redirect: "manual",
					signal: AbortSignal.timeout(Math.max(1000, fin - Date.now())),
				});
			} catch {
				throw new PuenteError(502, "sin_conexion");
			}
			const loc = res.headers.get("Location");
			if (![301, 302, 303, 307, 308].includes(res.status) || !loc) break;
			if (saltos >= 3) throw new PuenteError(502, "demasiadas_redirecciones");
			let sig;
			try { sig = new URL(loc, destino); } catch { throw new PuenteError(502, "servidor_invalido"); }
			if ((sig.protocol !== "http:" && sig.protocol !== "https:") || sig.username || sig.password) throw new PuenteError(502, "servidor_invalido");
			destino = sig.href;
		}
		const t = await leerTexto(res);
		let o;
		try { o = JSON.parse(t); } catch { throw new PuenteError(502, "error_" + res.status); }
		if (o && typeof o === "object" && o.error_type !== undefined) {
			const e = new PuenteError(400, String(o.message || o.error_type));
			e.tipo = String(o.error_type);
			throw e;
		}
		return o;
	};
	const ok = (o, status = 200) => ({ status, body: o });
	const datosNivel = async (code) => {
		const o = await llamar("stage/" + encodeURIComponent(code));
		const r = o.result ?? (Array.isArray(o) ? o[0] : o);
		if (!r || !r.id) throw new PuenteError(404, "nivel_no_encontrado");
		return nivel(Array.isArray(r) ? r[0] : r);
	};

	// --- Cuentas ---
	if (path === "/api/login" || path === "/api/register") {
		const alias = String(body.username ?? "").slice(0, 40);
		const password = String(body.password ?? "").slice(0, 200);
		const o = await llamar(path === "/api/login" ? "online/user/login" : "dsm/user/create", { alias, password }, false);
		if (!o.auth_code || o.id === undefined) throw new PuenteError(400, "respuesta_invalida");
		return ok({ token: crearSesion(o.id, o.auth_code), username: String(o.alias ?? o.username ?? alias) }, path === "/api/register" ? 201 : 200);
	}
	if (path === "/api/logout" || path === "/api/me/character" || path === "/api/me/ping") return ok({ ok: true });
	if (path === "/api/endless/runs") return ok({ runs: [] });
	if (path === "/api/endless/run") return ok({ ok: true });
	if (path === "/api/rankings") return ok({ type: url.searchParams.get("type") ?? "", entries: [] });
	// Ficha del creador: el servidor 3.5.1 no tiene estos datos
	if (path === "/api/me/outfit") return method === "GET" ? { status: 404, body: { error: "ruta_no_encontrada" } } : ok({ ok: false });
	// Amigos y chat no existen en los servidores del 3.5.1
	if (path === "/api/notifications") return ok({ items: [], unseen: 0, chat_unread: 0 });
	if (path === "/api/friends") return ok({ friends: [], incoming: [], outgoing: [] });
	if (path.startsWith("/api/friends/") || path.startsWith("/api/notifications/") || path === "/api/chat") return { status: 400, body: { error: "no_disponible" } };
	if (path === "/api/profile" && url.searchParams.get("id")) return { status: 404, body: { error: "usuario_no_encontrado" } };
	if (path === "/api/profile") return ok({ name: "", character: 0, uploaded: 0, maker_points: 0, plays: 0, cleared: 0, played: 0, maker_rank: 0, endless: [0, 0, 0, 0], endless_rank: [0, 0, 0, 0] });
	if (path === "/api/me/name") return { status: 400, body: { error: "no_disponible" } };

	// --- Listas de niveles ---
	if (path === "/api/levels" && method === "GET") {
		const q = url.searchParams;
		// "Primeros en superarlo" no existe en los servidores del 3.5.1
		if (q.get("first") === "1") return ok({ levels: [], total: 0, page: 0, pages: 1 });
		const f = {};
		const sort = q.get("sort");
		if (sort === "promising") f.featured = "promising";
		else if (sort === "kaizo") f.kaizo = "kaizo";
		else if (sort === "popular") Object.assign(f, { featured: "notpromising", sort: "popular", last: "7d", filter: "likesTD" });
		else if (sort === "oldest") f.sort = "antiguos";
		if (q.get("played") === "1" || q.get("reaction") === "1") f.liked = ses ? ses.id : "1";
		if (q.get("reaction") === "-1") f.disliked = ses ? ses.id : "1";
		if (q.get("q")) f.title = q.get("q");
		if (q.get("author")) f.author = q.get("author");
		if (q.get("style")) f.aparience = q.get("style");
		if (q.get("theme")) f.entorno = temaAApi(int(q.get("theme")));
		if (int(q.get("days")) > 0) f.last = int(q.get("days")) + "d";
		if (q.get("popularity") === "most") f.sort = "popular";
		if (q.get("popularity") === "least") f.sort = "notpopular";
		const dif = int(q.get("difficulty"));
		if (dif >= 1 && dif <= 4) f.dificultad = dif - 1;
		if (q.get("cleared") === "1") f.historial = "0";
		if (q.get("cleared") === "0") f.historial = "1";
		if (q.get("kaizo") === "1") f.kaizo = "kaizo";
		if (q.get("kaizo") === "0") f.kaizo = "notkaizo";
		if (q.get("promising") === "1") f.featured = "promising";
		if (q.get("promising") === "0") f.featured = "notpromising";
		const tags = String(q.get("tags") ?? "").split(",").map((t) => int(t, -1)).filter((t) => t >= 0 && t < 14);
		if (tags.length) f.tags = tags.map((t) => TAGS_ES[t]).concat(tags.length < 2 ? ["---"] : []).slice(0, 2).join(",");

		// La web pide páginas de "size" niveles (desde 0); el 3.5.1 las da de rows_perpage (desde 1)
		const size = Math.min(20, Math.max(1, int(q.get("size"), 10)));
		const page = Math.max(0, int(q.get("page"), 0));
		const pedir = async (p) => {
			try {
				return await llamar("stages/detailed_search", { ...f, page: p });
			} catch (e) {
				if (e.tipo === "029") return { result: [], num_rows: "0", rows_perpage: "32" };
				throw e;
			}
		};
		const primera = await pedir(1);
		const per = Math.max(1, int(primera.rows_perpage, 32));
		const total = int(primera.num_rows, (primera.result || []).length);
		const ini = page * size;
		const rp = Math.floor(ini / per) + 1;
		let filas = rp === 1 ? primera.result || [] : (await pedir(rp)).result || [];
		let lista = filas.slice(ini % per, ini % per + size);
		if (lista.length < size && (ini % per) + size > per && rp * per < total)
			lista = lista.concat(((await pedir(rp + 1)).result || []).slice(0, size - lista.length));
		return ok({ levels: lista.map(nivel), total, page, pages: Math.max(1, Math.ceil(total / size)) });
	}

	// --- Subir nivel ---
	if (path === "/api/levels" && method === "POST") {
		const t1 = int(body.tag1, -1), t2 = int(body.tag2, -1);
		const o = await llamar("stage/upload", {
			name: String(body.name ?? "").slice(0, 32),
			desc: String(body.description ?? "").slice(0, 120),
			aparience: int(body.style),
			entorno: temaAApi(int(body.theme)),
			tags: `${t1 >= 0 && t1 < 14 ? TAGS_ES[t1] : "---"},${t2 >= 0 && t2 < 14 ? TAGS_ES[t2] : "---"}`,
			swe: String(body.data ?? ""),
		});
		return ok({ code: String(o.id ?? "") }, 201);
	}

	// --- Desafío Súper Mario (Sin Fin) ---
	if (path === "/api/endless/next") {
		const stars = Math.max(1, Math.min(4, int(url.searchParams.get("stars"), 1)));
		const excl = new Set(String(url.searchParams.get("exclude") ?? "").split(",").map((c) => c.trim().toUpperCase()).filter(Boolean));
		// Como el 3.5.1: niveles sin superar de esa dificultad; si no hay, se va abriendo la búsqueda
		let filas = [];
		for (const f of [{ historial: "1", dificultad: stars - 1 }, { dificultad: stars - 1 }, {}]) {
			try {
				const o = await llamar("stages/detailed_search", { page: 1, sort: "random", ...f });
				filas = (o.result || []).map(nivel);
			} catch (e) {
				if (e.tipo !== "029") throw e;
			}
			if (filas.length) break;
		}
		const l = filas.find((n) => !excl.has(n.code.toUpperCase())) || filas[0];
		if (!l) throw new PuenteError(404, "sin_niveles");
		return ok(l);
	}
	if (path === "/api/endless/record") {
		const stars = Math.max(1, Math.min(4, int(method === "GET" ? url.searchParams.get("stars") : body.stars, 1)));
		const d = DIFS[stars - 1];
		if (method === "POST") {
			const record = Math.max(0, Math.min(100000, int(body.record)));
			await llamar("setrecord", { lives: [10, 15, 20, 30][stars - 1], mode: d, record });
		}
		const o = await llamar("showdata");
		return ok({ stars, best: int(o[`${d}_record`]) });
	}

	// --- Un nivel ---
	const m = path.match(/^\/api\/levels\/([^/]{1,40})(\/data|\/vote|\/report|\/clear)?$/);
	if (m) {
		const code = decodeURIComponent(m[1]);
		if (!m[2] && method === "GET") return ok(await datosNivel(code));
		if (!m[2] && method === "DELETE") {
			await llamar("stage/" + encodeURIComponent(code) + "/delete");
			return ok({ ok: true });
		}
		if (m[2] === "/report") return ok({ ok: true });
		if (m[2] === "/vote") {
			const v = int(body.vote);
			if (v === 1 || v === -1) await llamar("stage/" + encodeURIComponent(code) + "/stats/" + (v === 1 ? "likes" : "dislikes"));
			const n = await datosNivel(code);
			return ok({ vote: v === 0 ? n.vote : v, likes: n.likes, boos: n.boos });
		}
		if (m[2] === "/clear") {
			let first = false;
			try {
				const n = await datosNivel(code);
				first = n.clears === 0 && !n.completed;
			} catch { first = false; }
			await llamar("stage/" + encodeURIComponent(code) + "/stats/victorias");
			return ok({ ok: true, first });
		}
		if (m[2] === "/data") {
			// load_link/<id> devuelve (como texto JSON) la dirección del archivo .swe
			let res;
			try {
				res = await fetch(base + "load_link/" + encodeURIComponent(code), { headers: { "User-Agent": "GameMaker HTTP" }, signal: AbortSignal.timeout(TIMEOUT_MS) });
			} catch {
				throw new PuenteError(502, "sin_conexion");
			}
			let enlace = (await leerTexto(res)).trim();
			try { const j = JSON.parse(enlace); if (typeof j === "string") enlace = j; else if (j && j.error_type) throw new PuenteError(404, "nivel_no_encontrado"); } catch (e) { if (e instanceof PuenteError) throw e; }
			let dir;
			try { dir = new URL(enlace, base); } catch { throw new PuenteError(502, "enlace_invalido"); }
			if (dir.protocol !== "http:" && dir.protocol !== "https:") throw new PuenteError(502, "enlace_invalido");
			let arch;
			try {
				arch = await fetch(dir.href, { headers: { "User-Agent": "GameMaker HTTP" }, signal: AbortSignal.timeout(TIMEOUT_MS) });
			} catch {
				throw new PuenteError(502, "sin_conexion");
			}
			const data = (await leerTexto(arch)).trim();
			if (!/^[A-Za-z0-9+/=]+[0-9a-f]{40}$/.test(data)) throw new PuenteError(502, "nivel_invalido");
			let vote = 0;
			if (ses) {
				try { vote = (await datosNivel(code)).vote; } catch { vote = 0; }
				if (url.searchParams.get("play") === "1") {
					try { await llamar("stage/" + encodeURIComponent(code) + "/stats/intentos", { attempts: 1 }); } catch { /* no importa */ }
				}
			}
			return ok({ code, data, vote });
		}
	}
	throw new PuenteError(404, "ruta_no_encontrada");
}

export { PuenteError };
