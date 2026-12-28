// Vincular la cuenta del juego con Discord (lo usa el bot SMMWE WEB bot).
//  - El bot inicia sesión con el usuario y la contraseña que le han dado y pide el vínculo con esa sesión.
//  - A la cuenta le sale una notificación ("discord") con Aceptar y Rechazar.
//  - El bot pregunta con el código, que solo conoce él, si ya han contestado.
// La tabla está en schema.sql (discord_links).

const CADUCA = 3600;

export function crearVinculos({ HttpError, json, readJson, cleanText, now, currentUser, randomHex }) {
	// POST /api/discord/link {discord}: pedir el vínculo (uno pendiente por cuenta)
	async function pedir(request, env) {
		const yo = await currentUser(request, env);
		const discord = cleanText((await readJson(request)).discord, 32);
		if (!discord) throw new HttpError(400, "discord_invalido");
		const code = randomHex(16), t = now();
		await env.DB.batch([
			env.DB.prepare("DELETE FROM discord_links WHERE (user_id = ? AND status = 0) OR created_at < ?").bind(yo.id, t - 86400),
			env.DB.prepare("DELETE FROM notifications WHERE user_id = ? AND type = 'discord'").bind(yo.id),
			env.DB.prepare("INSERT INTO discord_links (code, user_id, status, created_at) VALUES (?, ?, 0, ?)").bind(code, yo.id, t),
			env.DB.prepare("INSERT INTO notifications (user_id, type, from_id, code, created_at) VALUES (?, 'discord', 0, ?, ?)").bind(yo.id, discord, t),
		]);
		return json({ ok: true, code, expires: CADUCA }, 201);
	}

	// GET /api/discord/link?code=: 0 pendiente, 1 aceptada, 2 rechazada
	async function estado(url, env) {
		const r = await env.DB.prepare("SELECT status, created_at FROM discord_links WHERE code = ?").bind(url.searchParams.get("code") || "").first();
		if (!r || (r.status === 0 && r.created_at < now() - CADUCA)) throw new HttpError(404, "solicitud_no_encontrada");
		return json({ status: r.status });
	}

	// POST /api/discord/answer {accept}: contestar desde el juego
	async function responder(request, env) {
		const yo = await currentUser(request, env);
		const accept = !!(await readJson(request)).accept;
		const [r] = await env.DB.batch([
			env.DB.prepare("UPDATE discord_links SET status = ? WHERE user_id = ? AND status = 0 AND created_at >= ? RETURNING code").bind(accept ? 1 : 2, yo.id, now() - CADUCA),
			env.DB.prepare("DELETE FROM notifications WHERE user_id = ? AND type = 'discord'").bind(yo.id),
		]);
		if (!r.results.length) throw new HttpError(404, "solicitud_no_encontrada");
		return json({ ok: true });
	}

	return async function ruta(request, url, path, method, env) {
		if (path === "/api/discord/link" && method === "POST") return pedir(request, env);
		if (path === "/api/discord/link" && method === "GET") return estado(url, env);
		if (path === "/api/discord/answer" && method === "POST") return responder(request, env);
		return null;
	};
}
