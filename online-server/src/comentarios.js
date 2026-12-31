// Comentarios en los niveles (4.0.0). Tablas en migraciones/4.0.0_comentarios.sql.
//  - type 0 texto, 1 dibujo (trazos de un lienzo de 320 x 180), 2 sello (0-11)
//  - Si el nivel tiene comments_lock, su lista solo se ve después de superarlo; jugando (?in=1) se ven siempre
const MAX_TEXTO = 100, MAX_DIBUJO = 9000, SELLOS = 12;
const POR_PAGINA = 10, DENTRO = 60;

export function crearComentarios({ HttpError, json, readJson, cleanText, toInt, now, currentUser, exigir }) {
	const quizas = async (request, env) => { try { return await currentUser(request, env); } catch { return null; } };
	const COLS = "c.id, c.type, c.body, c.emotion, c.x, c.y, c.zone, c.created_at, u.username AS author, u.character AS author_character, u.outfit AS author_outfit";
	const nivel = async (env, code) => {
		const l = await env.DB.prepare("SELECT user_id, comments, comments_lock FROM levels WHERE code = ?").bind(code).first();
		if (!l) throw new HttpError(404, "nivel_no_encontrado");
		return l;
	};
	const contar = (env, code) => env.DB.prepare("UPDATE levels SET comments = (SELECT COUNT(*) FROM level_comments WHERE code = ?1) WHERE code = ?1").bind(code).run();
	const arregla = (filas, yo, l) => filas.map((c) => ({ ...c, mine: !!yo && c.author === yo.username, del: !!yo && (c.author === yo.username || l.user_id === yo.id || !!yo.is_admin) }));

	async function lista(request, url, env, code) {
		const l = await nivel(env, code), yo = await quizas(request, env);
		if (url.searchParams.get("in") === "1") {
			const { results } = await env.DB.prepare(`SELECT ${COLS} FROM level_comments c JOIN users u ON u.id = c.user_id WHERE c.code = ? AND u.banned = 0 ORDER BY c.id DESC LIMIT ${DENTRO}`).bind(code).all();
			return json({ comments: arregla(results, yo, l), total: l.comments });
		}
		if (l.comments_lock && !(yo && (yo.id === l.user_id || yo.is_admin || await env.DB.prepare("SELECT 1 AS x FROM level_clears WHERE code = ? AND user_id = ?").bind(code, yo.id).first("x"))))
			return json({ comments: [], total: l.comments, page: 0, pages: 1, locked: true });
		const sin = url.searchParams.get("stamps") === "0" ? "AND c.type != 2" : "";
		const p = Math.max(0, toInt(url.searchParams.get("page"), 0));
		const [n, r] = await env.DB.batch([
			env.DB.prepare(`SELECT COUNT(*) AS n FROM level_comments c JOIN users u ON u.id = c.user_id WHERE c.code = ? AND u.banned = 0 ${sin}`).bind(code),
			env.DB.prepare(`SELECT ${COLS} FROM level_comments c JOIN users u ON u.id = c.user_id WHERE c.code = ? AND u.banned = 0 ${sin} ORDER BY c.id DESC LIMIT ${POR_PAGINA} OFFSET ?`).bind(code, p * POR_PAGINA),
		]);
		const total = n.results[0].n;
		return json({ comments: arregla(r.results, yo, l), total, page: p, pages: Math.max(1, Math.ceil(total / POR_PAGINA)), locked: false, time: now() });
	}

	async function escribir(request, env, code) {
		const yo = await currentUser(request, env);
		exigir(yo, "comentar");
		await nivel(env, code);
		const b = await readJson(request), type = toInt(b.type, -1), entre = (v, a, z) => Math.max(a, Math.min(z, toInt(v, a)));
		let body;
		if (type === 0) { body = cleanText(b.body, MAX_TEXTO); if (!body) throw new HttpError(400, "comentario_vacio"); }
		else if (type === 1) {
			body = String(b.body ?? "");
			if (body.length < 7 || body.length > MAX_DIBUJO || !/^![#-~!]+$/.test(body)) throw new HttpError(400, "dibujo_invalido");
		}
		else if (type === 2) { const s = toInt(b.body, -1); if (s < 0 || s >= SELLOS) throw new HttpError(400, "sello_invalido"); body = String(s); }
		else throw new HttpError(400, "datos_no_validos");
		const t = now();
		const h = await env.DB.prepare("SELECT COUNT(*) AS n, COALESCE(MAX(created_at), 0) AS u FROM level_comments WHERE user_id = ? AND created_at > ?").bind(yo.id, t - 3600).first();
		if (t - h.u < 5 || h.n >= 30) throw new HttpError(429, "demasiados_comentarios");
		const r = await env.DB.prepare("INSERT INTO level_comments (code, user_id, type, body, emotion, x, y, zone, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)")
			.bind(code, yo.id, type, body, entre(b.emotion, 0, 5), entre(b.x, -64, 20000), entre(b.y, -400, 5000), entre(b.zone, 0, 1), t).run();
		await contar(env, code);
		return json({ id: r.meta.last_row_id }, 201);
	}

	async function borrar(request, env, code, id) {
		const yo = await currentUser(request, env), l = await nivel(env, code);
		const c = await env.DB.prepare("SELECT user_id FROM level_comments WHERE id = ? AND code = ?").bind(id, code).first();
		if (!c) throw new HttpError(404, "comentario_no_encontrado");
		if (c.user_id !== yo.id && l.user_id !== yo.id && !yo.is_admin) throw new HttpError(403, "sin_permiso");
		await env.DB.batch([env.DB.prepare("DELETE FROM level_comments WHERE id = ?").bind(id), env.DB.prepare("DELETE FROM comment_reports WHERE comment_id = ?").bind(id)]);
		await contar(env, code);
		return json({ ok: true });
	}

	async function denunciar(request, env, code, id) {
		const yo = await currentUser(request, env);
		exigir(yo, "reportar");
		if (!(await env.DB.prepare("SELECT 1 AS x FROM level_comments WHERE id = ? AND code = ?").bind(id, code).first("x"))) throw new HttpError(404, "comentario_no_encontrado");
		await env.DB.prepare("INSERT OR IGNORE INTO comment_reports (comment_id, user_id, created_at) VALUES (?, ?, ?)").bind(id, yo.id, now()).run();
		return json({ ok: true });
	}

	return {
		async ruta(request, url, path, method, env) {
			const m = path.match(/^\/api\/levels\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})\/comments(?:\/(\d{1,12})(\/report)?)?$/i);
			if (!m) return null;
			const code = m[1].toUpperCase(), id = Number(m[2]);
			if (!m[2] && method === "GET") return lista(request, url, env, code);
			if (!m[2] && method === "POST") return escribir(request, env, code);
			if (m[2] && !m[3] && method === "DELETE") return borrar(request, env, code, id);
			if (m[3] && method === "POST") return denunciar(request, env, code, id);
			return null;
		},
	};
}
