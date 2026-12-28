// Amigos, notificaciones y chat (Niveles Mundiales).
//  - Se añade a alguien con su ID de jugador: le llega una notificación y acepta o rechaza.
//  - Notificaciones: solicitudes, solicitudes aceptadas, un amigo ha subido un nivel y un amigo ha
//    superado un nivel tuyo.
//  - Chat solo entre amigos.
// Las tablas están en schema.sql (friends, notifications, chat).

const MAX_AMIGOS = 100;
const MAX_MENSAJE = 200;

export function crearAmigos({ HttpError, json, readJson, cleanText, now, currentUser, makerIdFromCode }) {
	// Pareja ordenada (el número más bajo primero), como se guarda en friends
	const par = (a, b) => (a < b ? [a, b] : [b, a]);
	async function relacion(env, a, b) {
		const [x, y] = par(a, b);
		return env.DB.prepare("SELECT status, requested_by FROM friends WHERE user_a = ? AND user_b = ?").bind(x, y).first();
	}
	async function sonAmigos(env, a, b) {
		const r = await relacion(env, a, b);
		return !!r && r.status === 1;
	}
	function notificar(env, userId, tipo, deId, code = "") {
		return env.DB.prepare("INSERT INTO notifications (user_id, type, from_id, code, created_at) VALUES (?, ?, ?, ?, ?)")
			.bind(userId, tipo, deId, code, now()).run();
	}
	async function usuarioPorNombre(env, nombre) {
		const u = await env.DB.prepare("SELECT id, username FROM users WHERE username = ?").bind(cleanText(nombre, 20)).first();
		if (!u) throw new HttpError(404, "usuario_no_encontrado");
		return u;
	}

	// GET /api/friends: amigos (con su personaje y los mensajes sin leer), solicitudes recibidas y enviadas
	async function lista(request, env) {
		const yo = await currentUser(request, env);
		const { results } = await env.DB.prepare(
			`SELECT u.username AS name, u.character AS character, u.outfit AS outfit, f.status AS status, f.requested_by AS req,
				(SELECT COUNT(*) FROM chat c WHERE c.from_id = u.id AND c.to_id = ? AND c.seen = 0) AS unread
			 FROM friends f JOIN users u ON u.id = CASE WHEN f.user_a = ? THEN f.user_b ELSE f.user_a END
			 WHERE f.user_a = ? OR f.user_b = ? ORDER BY u.username COLLATE NOCASE`
		).bind(yo.id, yo.id, yo.id, yo.id).all();
		const out = { friends: [], incoming: [], outgoing: [] };
		for (const r of results) {
			const e = { name: r.name, character: Number(r.character) | 0, outfit: r.outfit || "", unread: Number(r.unread) | 0 };
			if (r.status === 1) out.friends.push(e);
			else if (r.req === yo.id) out.outgoing.push(e);
			else out.incoming.push(e);
		}
		return json(out);
	}

	// POST /api/friends/add {id}: pedir amistad con el ID de jugador (si él ya te la había pedido, sois amigos)
	async function anadir(request, env) {
		const yo = await currentUser(request, env);
		const body = await readJson(request);
		const otroId = makerIdFromCode(body.id);
		if (!otroId) throw new HttpError(404, "usuario_no_encontrado");
		if (otroId === yo.id) throw new HttpError(400, "eres_tu");
		const otro = await env.DB.prepare("SELECT id, username FROM users WHERE id = ?").bind(otroId).first();
		if (!otro) throw new HttpError(404, "usuario_no_encontrado");
		const r = await relacion(env, yo.id, otro.id);
		if (r && r.status === 1) throw new HttpError(409, "ya_amigos");
		if (r && r.requested_by === yo.id) throw new HttpError(409, "solicitud_enviada");
		const [x, y] = par(yo.id, otro.id);
		if (r) {
			// Te la había pedido él: aceptada
			await env.DB.prepare("UPDATE friends SET status = 1 WHERE user_a = ? AND user_b = ?").bind(x, y).run();
			await notificar(env, otro.id, "aceptada", yo.id);
			return json({ ok: true, friends: true, name: otro.username });
		}
		const n = await env.DB.prepare("SELECT COUNT(*) AS n FROM friends WHERE user_a = ? OR user_b = ?").bind(yo.id, yo.id).first("n");
		if (n >= MAX_AMIGOS) throw new HttpError(429, "demasiados_amigos");
		await env.DB.prepare("INSERT INTO friends (user_a, user_b, status, requested_by, created_at) VALUES (?, ?, 0, ?, ?)")
			.bind(x, y, yo.id, now()).run();
		await notificar(env, otro.id, "solicitud", yo.id);
		return json({ ok: true, friends: false, name: otro.username });
	}

	// POST /api/friends/answer {name, accept}: aceptar o rechazar una solicitud recibida
	async function responder(request, env) {
		const yo = await currentUser(request, env);
		const body = await readJson(request);
		const otro = await usuarioPorNombre(env, body.name);
		const r = await relacion(env, yo.id, otro.id);
		if (!r || r.status === 1 || r.requested_by === yo.id) throw new HttpError(404, "sin_solicitud");
		const [x, y] = par(yo.id, otro.id);
		if (body.accept) {
			await env.DB.prepare("UPDATE friends SET status = 1 WHERE user_a = ? AND user_b = ?").bind(x, y).run();
			await notificar(env, otro.id, "aceptada", yo.id);
		} else {
			await env.DB.prepare("DELETE FROM friends WHERE user_a = ? AND user_b = ?").bind(x, y).run();
		}
		// La notificación de la solicitud ya no hace falta
		await env.DB.prepare("DELETE FROM notifications WHERE user_id = ? AND type = 'solicitud' AND from_id = ?").bind(yo.id, otro.id).run();
		return json({ ok: true });
	}

	// POST /api/friends/remove {name}: dejar de ser amigos (o cancelar una solicitud enviada)
	async function quitar(request, env) {
		const yo = await currentUser(request, env);
		const body = await readJson(request);
		const otro = await usuarioPorNombre(env, body.name);
		const [x, y] = par(yo.id, otro.id);
		await env.DB.prepare("DELETE FROM friends WHERE user_a = ? AND user_b = ?").bind(x, y).run();
		await env.DB.prepare("DELETE FROM notifications WHERE user_id = ? AND type = 'solicitud' AND from_id = ?").bind(otro.id, yo.id).run();
		return json({ ok: true });
	}

	// GET /api/notifications: las últimas 30, cuántas sin ver y cuántos mensajes de chat sin leer
	async function notificaciones(request, env) {
		const yo = await currentUser(request, env);
		const [lst, sinVer, chat] = await env.DB.batch([
			env.DB.prepare(
				`SELECT n.id, n.type, n.code, n.created_at, n.seen, u.username AS from_name, u.character AS character, u.outfit AS outfit,
					COALESCE(l.name, '') AS level_name
				 FROM notifications n LEFT JOIN users u ON u.id = n.from_id LEFT JOIN levels l ON l.code = n.code
				 WHERE n.user_id = ? ORDER BY n.id DESC LIMIT 30`
			).bind(yo.id),
			env.DB.prepare("SELECT COUNT(*) AS n FROM notifications WHERE user_id = ? AND seen = 0").bind(yo.id),
			env.DB.prepare("SELECT COUNT(*) AS n FROM chat WHERE to_id = ? AND seen = 0").bind(yo.id),
		]);
		return json({
			items: lst.results.map((r) => ({
				id: r.id, type: r.type, from: r.from_name || "", character: Number(r.character) | 0, outfit: r.outfit || "",
				// En las de Discord, code es quién lo pide (no un nivel)
				code: r.type === "discord" ? "" : r.code || "", discord: r.type === "discord" ? r.code : "", level_name: r.level_name || "", created_at: r.created_at, seen: r.seen,
			})),
			unseen: Number(sinVer.results[0]?.n) | 0,
			chat_unread: Number(chat.results[0]?.n) | 0,
		});
	}

	// POST /api/notifications/seen: marcarlas todas como vistas (y borrar las de hace más de 30 días)
	async function notificacionesVistas(request, env) {
		const yo = await currentUser(request, env);
		await env.DB.batch([
			env.DB.prepare("UPDATE notifications SET seen = 1 WHERE user_id = ?").bind(yo.id),
			env.DB.prepare("DELETE FROM notifications WHERE user_id = ? AND created_at < ?").bind(yo.id, now() - 30 * 86400),
		]);
		return json({ ok: true });
	}

	// GET /api/chat?with=nombre&after=id: mensajes con un amigo (los últimos 50, o los nuevos desde after)
	async function chatLeer(request, url, env) {
		const yo = await currentUser(request, env);
		const otro = await usuarioPorNombre(env, url.searchParams.get("with"));
		if (!(await sonAmigos(env, yo.id, otro.id))) throw new HttpError(403, "no_sois_amigos");
		const after = Math.max(0, Number(url.searchParams.get("after")) | 0);
		const { results } = await env.DB.prepare(
			`SELECT id, from_id, text, created_at FROM chat
			 WHERE ((from_id = ? AND to_id = ?) OR (from_id = ? AND to_id = ?)) AND id > ? ORDER BY id DESC LIMIT 50`
		).bind(yo.id, otro.id, otro.id, yo.id, after).all();
		await env.DB.prepare("UPDATE chat SET seen = 1 WHERE from_id = ? AND to_id = ? AND seen = 0").bind(otro.id, yo.id).run();
		return json({ messages: results.reverse().map((m) => ({ id: m.id, mine: m.from_id === yo.id, text: m.text, created_at: m.created_at })) });
	}

	// POST /api/chat {to, text}: mandar un mensaje a un amigo
	async function chatEnviar(request, env) {
		const yo = await currentUser(request, env);
		const body = await readJson(request);
		const otro = await usuarioPorNombre(env, body.to);
		if (!(await sonAmigos(env, yo.id, otro.id))) throw new HttpError(403, "no_sois_amigos");
		const texto = cleanText(body.text, MAX_MENSAJE);
		if (!texto) throw new HttpError(400, "mensaje_vacio");
		const recientes = await env.DB.prepare("SELECT COUNT(*) AS n FROM chat WHERE from_id = ? AND created_at > ?").bind(yo.id, now() - 60).first("n");
		if (recientes >= 20) throw new HttpError(429, "demasiados_mensajes");
		const res = await env.DB.prepare("INSERT INTO chat (from_id, to_id, text, created_at) VALUES (?, ?, ?, ?)")
			.bind(yo.id, otro.id, texto, now()).run();
		return json({ ok: true, id: res.meta?.last_row_id ?? 0 });
	}

	// Avisos automáticos: un amigo sube un nivel / un amigo supera un nivel tuyo
	async function avisarNivelNuevo(env, userId, code) {
		try {
			await env.DB.prepare(
				`INSERT INTO notifications (user_id, type, from_id, code, created_at)
				 SELECT CASE WHEN user_a = ? THEN user_b ELSE user_a END, 'nivel_nuevo', ?, ?, ? FROM friends
				 WHERE status = 1 AND (user_a = ? OR user_b = ?)`
			).bind(userId, userId, code, now(), userId, userId).run();
		} catch (e) { console.error(e); }
	}
	async function avisarSuperado(env, userId, code) {
		try {
			const autor = await env.DB.prepare("SELECT user_id FROM levels WHERE code = ?").bind(code).first("user_id");
			if (autor && autor !== userId && (await sonAmigos(env, autor, userId))) await notificar(env, autor, "superado", userId, code);
		} catch (e) { console.error(e); }
	}

	// Ids de los amigos de alguien (para las salas "solo amigos" del multijugador)
	async function idsAmigos(env, userId) {
		const { results } = await env.DB.prepare(
			"SELECT CASE WHEN user_a = ? THEN user_b ELSE user_a END AS id FROM friends WHERE status = 1 AND (user_a = ? OR user_b = ?)"
		).bind(userId, userId, userId).all();
		return new Set(results.map((r) => Number(r.id)));
	}

	async function ruta(request, url, path, method, env) {
		if (path === "/api/friends" && method === "GET") return lista(request, env);
		if (path === "/api/friends/add" && method === "POST") return anadir(request, env);
		if (path === "/api/friends/answer" && method === "POST") return responder(request, env);
		if (path === "/api/friends/remove" && method === "POST") return quitar(request, env);
		if (path === "/api/notifications" && method === "GET") return notificaciones(request, env);
		if (path === "/api/notifications/seen" && method === "POST") return notificacionesVistas(request, env);
		if (path === "/api/chat" && method === "GET") return chatLeer(request, url, env);
		if (path === "/api/chat" && method === "POST") return chatEnviar(request, env);
		return null;
	}
	return { ruta, avisarNivelNuevo, avisarSuperado, idsAmigos };
}

// Para el multijugador (salas.js): ids de los amigos sin pasar por crearAmigos
export async function idsAmigosDe(env, userId) {
	const { results } = await env.DB.prepare(
		"SELECT CASE WHEN user_a = ? THEN user_b ELSE user_a END AS id FROM friends WHERE status = 1 AND (user_a = ? OR user_b = ?)"
	).bind(userId, userId, userId).all();
	return new Set(results.map((r) => Number(r.id)));
}
