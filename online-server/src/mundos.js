// Supermundos y Contrarrelojes Ninji (4.0.0). Las tablas están en migraciones/4.0.0_supermundos.sql.
//  - Supermundos: cada jugador puede tener uno publicado (como en SMM2); publicar otra vez lo sustituye.
//  - Ninji: cada semana el servidor elige un nivel ya superado; cada uno guarda su mejor tiempo y su recorrido,
//    que los demás ven como un ninji.
const MAX_MUNDO = 60000;      // letras del JSON
const MAX_FANTASMA = 12000;
const MAX_FANTASMAS = 20;     // ninjis que se mandan de una vez
const SEMANA = 604800;
const LUNES = 345600;         // el 5 de enero de 1970 fue lunes
const PIEZAS = ".-SGcKLMP", SUELOS = "~_ABCuH";
const CODIGO = /^[0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3}$/;

// Comprueba un supermundo (formato 2) y devuelve solo lo que hace falta guardar. Cada mundo es una rejilla de 28:
// c = lo que hay (. nada, - camino, S salida, G castillo final, c nivel, K casa de Toad, L vidas, M minijuego, P tubería),
// g = suelo, h = altura, m = por dónde sigue el camino, n = el nivel
export function revisarMundo(texto) {
	if (typeof texto !== "string" || texto.length > MAX_MUNDO) return null;
	let d;
	try { d = JSON.parse(texto); } catch { return null; }
	if (!d || d.v !== 2 || !Array.isArray(d.w) || d.w.length < 1 || d.w.length > 8) return null;
	const entero = (v, a, b) => Math.max(a, Math.min(b, Math.floor(Number(v)) || 0));
	const limpio = { v: 2, vidas: entero(d.vidas, 1, 99), w: [] };
	const codigos = new Set();
	let niveles = 0;
	for (const m of d.w) {
		if (!m || ![m.c, m.g, m.h, m.m, m.n].every((l) => Array.isArray(l) && l.length === 28)) return null;
		if (!m.c.every((c) => typeof c === "string" && c.length === 1 && PIEZAS.includes(c))) return null;
		if (!m.g.every((c) => typeof c === "string" && c.length === 1 && SUELOS.includes(c))) return null;
		const cuantas = (c) => m.c.filter((x) => x === c).length;
		if (cuantas("S") !== 1 || cuantas("G") !== 1 || ![0, 2].includes(cuantas("P"))) return null;
		const n = [];
		for (let i = 0; i < 28; i++) {
			if (!"cG".includes(m.c[i])) { n.push(0); continue; }
			const l = m.n[i];
			if (!l || typeof l !== "object" || !CODIGO.test(String(l.c))) return null;
			codigos.add(l.c);
			niveles++;
			n.push({ c: l.c, n: String(l.n ?? "").slice(0, 32), a: String(l.a ?? "").slice(0, 20), s: entero(l.s, 0, 9), t: entero(l.t, 0, 14), i: entero(l.i, -1, 15) });
		}
		limpio.w.push({ t: entero(m.t, 0, 7), go: entero(m.go, 0, 1), g: m.g, h: m.h.map((x) => entero(x, 0, 4)), c: m.c, m: m.m.map((x) => entero(x, 0, 15)), n });
	}
	return { data: JSON.stringify(limpio), codigos: [...codigos], tema: limpio.w[0].t, mundos: limpio.w.length, niveles };
}

export function crearMundos({ HttpError, json, readJson, toInt, now, currentUser, exigir, newLevelCode, hashSemilla }) {
	const quizas = async (request, env) => { try { return await currentUser(request, env); } catch { return null; } };
	const COLS = "w.code, w.theme, w.worlds, w.courses, w.plays, w.clears, w.likes, w.created_at, u.username AS author, u.character AS author_character, u.outfit AS author_outfit";
	const ORDEN = { recent: "w.created_at DESC", popular: "w.likes DESC, w.plays DESC" };

	async function lista(url, env) {
		const n = Math.max(1, Math.min(20, toInt(url.searchParams.get("size"), 10)));
		const orden = ORDEN[url.searchParams.get("sort")];
		let filas;
		if (orden)
			filas = (await env.DB.prepare(`SELECT ${COLS} FROM worlds w JOIN users u ON u.id = w.user_id WHERE u.banned = 0 ORDER BY ${orden} LIMIT ?`).bind(n).all()).results;
		else {
			// Al azar entre los 200 últimos: primero solo los códigos, para no leer de más
			const { results } = await env.DB.prepare("SELECT code FROM worlds ORDER BY created_at DESC LIMIT 200").all();
			const c = results.map((r) => r.code);
			for (let i = c.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [c[i], c[j]] = [c[j], c[i]]; }
			c.length = Math.min(n, c.length);
			filas = c.length ? (await env.DB.prepare(`SELECT ${COLS} FROM worlds w JOIN users u ON u.id = w.user_id WHERE u.banned = 0 AND w.code IN (${c.map(() => "?").join(",")})`).bind(...c).all()).results : [];
			filas.sort((a, b) => c.indexOf(a.code) - c.indexOf(b.code));
		}
		return json({ worlds: filas });
	}

	async function ver(request, url, env, code) {
		const f = await env.DB.prepare(`SELECT ${COLS}, w.data FROM worlds w JOIN users u ON u.id = w.user_id WHERE w.code = ?`).bind(code).first();
		if (!f) throw new HttpError(404, "mundo_no_encontrado");
		const yo = await quizas(request, env);
		let liked = false;
		if (yo) {
			if (url.searchParams.get("play") === "1") {
				const r = await env.DB.prepare("INSERT OR IGNORE INTO world_players (code, user_id) VALUES (?, ?)").bind(code, yo.id).run();
				if (r.meta.changes) await env.DB.prepare("UPDATE worlds SET plays = plays + 1 WHERE code = ?").bind(code).run();
			}
			liked = (await env.DB.prepare("SELECT liked FROM world_players WHERE code = ? AND user_id = ?").bind(code, yo.id).first("liked")) === 1;
		}
		return json({ ...f, liked });
	}

	async function publicar(request, env) {
		const yo = await currentUser(request, env);
		exigir(yo, "publicar");
		const m = revisarMundo((await readJson(request)).data);
		if (!m) throw new HttpError(400, "mundo_invalido");
		// Los niveles tienen que ser tuyos y seguir publicados (de 50 en 50: D1 admite 100 parámetros)
		let hay = 0, mios = 0;
		for (let i = 0; i < m.codigos.length; i += 50) {
			const g = m.codigos.slice(i, i + 50);
			const c = await env.DB.prepare(`SELECT COUNT(*) AS n, COALESCE(SUM(user_id = ?), 0) AS m FROM levels WHERE code IN (${g.map(() => "?").join(",")})`).bind(yo.id, ...g).first();
			hay += c.n; mios += c.m;
		}
		if (hay !== m.codigos.length) throw new HttpError(400, "nivel_no_encontrado");
		if (mios !== m.codigos.length) throw new HttpError(403, "nivel_ajeno");
		const antes = await env.DB.prepare("SELECT code, created_at FROM worlds WHERE user_id = ?").bind(yo.id).first();
		if (antes && now() - antes.created_at < 30) throw new HttpError(429, "demasiadas_publicaciones");
		for (let i = 0; i < 5; i++) {
			const code = newLevelCode();
			try {
				const lote = [];
				if (antes) lote.push(env.DB.prepare("DELETE FROM world_players WHERE code = ?").bind(antes.code), env.DB.prepare("DELETE FROM worlds WHERE user_id = ?").bind(yo.id));
				lote.push(env.DB.prepare("INSERT INTO worlds (user_id, code, data, theme, worlds, courses, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)")
					.bind(yo.id, code, m.data, m.tema, m.mundos, m.niveles, now()));
				await env.DB.batch(lote);
				return json({ code }, 201);
			} catch (e) {
				if (!String(e).includes("UNIQUE")) throw e;
			}
		}
		throw new HttpError(500, "codigo_no_disponible");
	}

	async function quitar(request, env) {
		const yo = await currentUser(request, env);
		exigir(yo, "borrar_propios");
		const code = await env.DB.prepare("SELECT code FROM worlds WHERE user_id = ?").bind(yo.id).first("code");
		if (!code) throw new HttpError(404, "mundo_no_encontrado");
		await env.DB.batch([env.DB.prepare("DELETE FROM world_players WHERE code = ?").bind(code), env.DB.prepare("DELETE FROM worlds WHERE user_id = ?").bind(yo.id)]);
		return json({ ok: true });
	}

	// Superado o ¡Genial!: solo cuenta la primera vez, y solo si lo has jugado
	async function marcar(request, env, code, campo, total) {
		const yo = await currentUser(request, env);
		const r = await env.DB.prepare(`UPDATE world_players SET ${campo} = 1 WHERE code = ? AND user_id = ? AND ${campo} = 0`).bind(code, yo.id).run();
		if (r.meta.changes) await env.DB.prepare(`UPDATE worlds SET ${total} = ${total} + 1 WHERE code = ?`).bind(code).run();
		return json({ ok: true });
	}

	// ---------- Ninji ----------
	const semana = () => Math.floor((now() - LUNES) / SEMANA);

	// El nivel de la semana: superado por alguien, corto (récord entre 8 s y 2 min), no kaizo y sin repetir
	async function evento(env, w) {
		const ya = await env.DB.prepare("SELECT code FROM ninji_events WHERE week = ?").bind(w).first("code");
		if (ya) return ya;
		const elige = async (extra) => {
			const { results } = await env.DB.prepare(
				`SELECT code FROM levels l WHERE l.clears > 0 AND l.kaizo = 0 AND l.likes >= l.boos ${extra} AND l.code NOT IN (SELECT code FROM ninji_events) ORDER BY l.promising DESC, l.likes DESC LIMIT 60`
			).all();
			let mejor = null, h = Infinity;
			for (const r of results) { const x = hashSemilla("ninji|" + w + ":" + r.code); if (x < h) { h = x; mejor = r.code; } }
			return mejor;
		};
		const code = (await elige("AND l.record_ms BETWEEN 8000 AND 120000 AND l.likes > 0")) ?? (await elige("AND l.record_ms BETWEEN 8000 AND 180000")) ?? (await elige(""));
		if (!code) return null;
		await env.DB.prepare("INSERT OR IGNORE INTO ninji_events (week, code) VALUES (?, ?)").bind(w, code).run();
		return env.DB.prepare("SELECT code FROM ninji_events WHERE week = ?").bind(w).first("code");
	}

	async function eventos(request, env) {
		const yo = await quizas(request, env);
		const w = semana();
		await evento(env, w);
		const { results } = await env.DB.prepare(
			`SELECT e.week, l.code, l.name, l.description, l.comments, l.comments_lock, l.style, l.theme, l.theme2, u.username AS author,
				(SELECT COUNT(*) FROM ninji_runs r WHERE r.week = e.week) AS runners,
				(SELECT MIN(r.ms) FROM ninji_runs r WHERE r.week = e.week) AS best,
				COALESCE((SELECT r.ms FROM ninji_runs r WHERE r.week = e.week AND r.user_id = ?1), 0) AS mine
			 FROM ninji_events e JOIN levels l ON l.code = e.code JOIN users u ON u.id = l.user_id WHERE e.week <= ?2 ORDER BY e.week DESC LIMIT 20`
		).bind(yo ? yo.id : 0, w).all();
		return json({ events: results.map((e) => ({ ...e, best: e.best ?? 0, live: e.week === w })), ends_in: LUNES + (w + 1) * SEMANA - now() });
	}

	async function clasificacion(request, env, w) {
		const yo = await quizas(request, env);
		const { results } = await env.DB.prepare(
			"SELECT u.username AS name, u.character AS character, r.ms FROM ninji_runs r JOIN users u ON u.id = r.user_id WHERE r.week = ? AND u.banned = 0 ORDER BY r.ms, r.created_at LIMIT 10").bind(w).all();
		let pos = 0;
		if (yo) {
			const ms = await env.DB.prepare("SELECT ms FROM ninji_runs WHERE week = ? AND user_id = ?").bind(w, yo.id).first("ms");
			if (ms) pos = 1 + await env.DB.prepare("SELECT COUNT(*) AS n FROM ninji_runs WHERE week = ? AND ms < ?").bind(w, ms).first("n");
		}
		return json({ top: results, pos });
	}

	// Ninjis que corren contigo: el mejor, el tuyo y otros de todos los tiempos repartidos
	async function fantasmas(request, env, w) {
		const yo = await currentUser(request, env);
		const { results } = await env.DB.prepare(
			"SELECT r.user_id, r.ms FROM ninji_runs r JOIN users u ON u.id = r.user_id WHERE r.week = ? AND u.banned = 0 ORDER BY r.ms LIMIT 500").bind(w).all();
		const ids = new Set();
		if (results.length) ids.add(results[0].user_id);
		if (results.some((r) => r.user_id === yo.id)) ids.add(yo.id);
		for (let i = 0; i < MAX_FANTASMAS && ids.size < MAX_FANTASMAS; i++) if (results.length) ids.add(results[Math.floor((i * results.length) / MAX_FANTASMAS)].user_id);
		if (!ids.size) return json({ ghosts: [] });
		const g = [...ids];
		const r = await env.DB.prepare(
			`SELECT u.username AS name, r.user_id, r.ms, r.ghost FROM ninji_runs r JOIN users u ON u.id = r.user_id WHERE r.week = ? AND r.user_id IN (${g.map(() => "?").join(",")}) ORDER BY r.ms`).bind(w, ...g).all();
		return json({ ghosts: r.results.map((x) => ({ name: x.name, ms: x.ms, ghost: x.ghost, me: x.user_id === yo.id })) });
	}

	async function guardar(request, env, w) {
		const yo = await currentUser(request, env);
		exigir(yo, "records");
		const b = await readJson(request);
		const ms = toInt(b.ms, 0), ghost = String(b.ghost ?? "");
		if (ms < 500 || ms > 600000 || ghost.length < 4 || ghost.length > MAX_FANTASMA || !/^[\x20-\x7e]+$/.test(ghost)) throw new HttpError(400, "tiempo_invalido");
		if (!(await env.DB.prepare("SELECT 1 AS x FROM ninji_events WHERE week = ?").bind(w).first("x"))) throw new HttpError(404, "evento_no_encontrado");
		const r = await env.DB.prepare(
			"INSERT INTO ninji_runs (week, user_id, ms, ghost, created_at) VALUES (?1, ?2, ?3, ?4, ?5) ON CONFLICT (week, user_id) DO UPDATE SET ms = ?3, ghost = ?4, created_at = ?5 WHERE ms > ?3")
			.bind(w, yo.id, ms, ghost, now()).run();
		const pos = 1 + await env.DB.prepare("SELECT COUNT(*) AS n FROM ninji_runs WHERE week = ?1 AND ms < (SELECT ms FROM ninji_runs WHERE week = ?1 AND user_id = ?2)").bind(w, yo.id).first("n");
		return json({ ok: true, record: !!r.meta.changes, pos });
	}

	async function ruta(request, url, path, method, env) {
		if (path === "/api/worlds") {
			if (method === "GET") return lista(url, env);
			if (method === "POST") return publicar(request, env);
			if (method === "DELETE") return quitar(request, env);
		}
		let m = path.match(/^\/api\/worlds\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})(\/clear|\/like)?$/i);
		if (m) {
			const code = m[1].toUpperCase();
			if (!m[2] && method === "GET") return ver(request, url, env, code);
			if (m[2] === "/clear" && method === "POST") return marcar(request, env, code, "cleared", "clears");
			if (m[2] === "/like" && method === "POST") return marcar(request, env, code, "liked", "likes");
		}
		if (path === "/api/ninji" && method === "GET") return eventos(request, env);
		m = path.match(/^\/api\/ninji\/(\d{1,6})(\/ghosts)?$/);
		if (m) {
			const w = Number(m[1]);
			if (m[2] && method === "GET") return fantasmas(request, env, w);
			if (!m[2] && method === "GET") return clasificacion(request, env, w);
			if (!m[2] && method === "POST") return guardar(request, env, w);
		}
		return null;
	}
	return { ruta };
}
