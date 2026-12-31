// Panel de administración del online: /admin (página) y /api/admin/* (API).
// Se entra con una cuenta del juego que tenga users.is_admin = 1.

import { BLOQUEOS_JUEGO, BLOQUEOS_ADMIN, leerBloqueos, guardarBloqueos, tieneBloqueo } from "./bloqueos.js";

const PAGE = 25;
// Se considera que está jugando si ha dado señales en los últimos 3 minutos (el juego avisa cada minuto)
const EN_LINEA = 180;
// Cuentas que nadie puede bloquear ni quitar de administrador (el creador del port)
const PROTEGIDAS = ["acter_mario"];
const protegida = (nombre) => PROTEGIDAS.includes(String(nombre).toLowerCase());
const MOTIVOS = ["Insultos / contenido sexual", "Imposible de completar", "Abusa de un bug", "Récord hackeado"];

async function requireAdmin(request, env, h) {
	const user = await h.currentUser(request, env);
	if (!user.is_admin) throw new h.HttpError(403, "no_eres_admin");
	return user;
}

// Acciones del panel que se le pueden bloquear a un administrador
function exigir(admin, clave, h) {
	if (tieneBloqueo(admin, clave)) throw new h.HttpError(403, "bloqueado_" + clave);
}

async function stats(env, h) {
	const dia = h.now() - 86400, semana = h.now() - 7 * 86400;
	const q = (sql, ...a) => env.DB.prepare(sql).bind(...a).first("n");
	return h.json({
		usuarios: await q("SELECT COUNT(*) AS n FROM users"),
		en_linea: await q("SELECT COUNT(*) AS n FROM users WHERE last_seen > ?", h.now() - EN_LINEA),
		usuarios_semana: await q("SELECT COUNT(*) AS n FROM users WHERE created_at > ?", semana),
		bloqueados: await q("SELECT COUNT(*) AS n FROM users WHERE banned = 1"),
		niveles: await q("SELECT COUNT(*) AS n FROM levels"),
		niveles_semana: await q("SELECT COUNT(*) AS n FROM levels WHERE created_at > ?", semana),
		prometedores: await q("SELECT COUNT(*) AS n FROM levels WHERE promising = 1"),
		jugadas: (await q("SELECT SUM(plays) AS n FROM levels")) || 0,
		jugadas_dia: await q("SELECT COUNT(*) AS n FROM level_players WHERE created_at > ?", dia),
		sesiones_dia: await q("SELECT COUNT(*) AS n FROM sessions WHERE created_at > ?", dia),
		reportes: await q("SELECT COUNT(*) AS n FROM level_reports"),
		niveles_reportados: await q("SELECT COUNT(DISTINCT code) AS n FROM level_reports"),
	});
}

async function levels(url, env, h) {
	const page = Math.max(0, h.toInt(url.searchParams.get("page"), 0));
	const q = h.cleanText(url.searchParams.get("q"), 40);
	const filtro = url.searchParams.get("filter");
	const where = [], args = [];
	if (q) {
		where.push("(l.name LIKE ? OR l.code = ? OR u.username = ?)");
		args.push(`%${q.replace(/[\\%_]/g, (m) => "\\" + m)}%`, q.toUpperCase(), q);
	}
	if (filtro === "promising") where.push("l.promising = 1");
	if (filtro === "kaizo") where.push("l.kaizo = 1");
	if (filtro === "reported") where.push("l.code IN (SELECT code FROM level_reports)");
	const w = where.length ? "WHERE " + where.join(" AND ") : "";
	const total = await env.DB.prepare(`SELECT COUNT(*) AS n FROM levels l JOIN users u ON u.id = l.user_id ${w}`).bind(...args).first("n");
	const { results } = await env.DB.prepare(
		`SELECT ${h.LEVEL_COLUMNS}, length(l.data) AS bytes,
		 (SELECT COUNT(*) FROM level_reports r WHERE r.code = l.code) AS reports
		 FROM levels l JOIN users u ON u.id = l.user_id ${w} ORDER BY l.created_at DESC LIMIT ? OFFSET ?`
	).bind(...args, PAGE, page * PAGE).all();
	return h.json({ levels: results, total, page, pages: Math.max(1, Math.ceil(total / PAGE)) });
}

async function reports(env, h) {
	const { results } = await env.DB.prepare(
		`SELECT r.code, r.reason, r.created_at, u.username AS reporter, l.name, a.username AS author
		 FROM level_reports r JOIN users u ON u.id = r.user_id
		 LEFT JOIN levels l ON l.code = r.code LEFT JOIN users a ON a.id = l.user_id
		 ORDER BY r.created_at DESC LIMIT 200`
	).all();
	return h.json({ reports: results.map((r) => ({ ...r, motivo: MOTIVOS[r.reason] ?? String(r.reason) })) });
}

async function users(url, env, h) {
	const page = Math.max(0, h.toInt(url.searchParams.get("page"), 0));
	const q = h.cleanText(url.searchParams.get("q"), 20);
	const where = [], args = [];
	if (q) { where.push("u.username LIKE ?"); args.push(`%${q.replace(/[\\%_]/g, (m) => "\\" + m)}%`); }
	// Filtro "Jugando ahora"
	if (url.searchParams.get("online") === "1") { where.push("u.last_seen > ?"); args.push(h.now() - EN_LINEA); }
	const w = where.length ? "WHERE " + where.join(" AND ") : "";
	const total = await env.DB.prepare(`SELECT COUNT(*) AS n FROM users u ${w}`).bind(...args).first("n");
	const { results } = await env.DB.prepare(
		`SELECT u.username, u.created_at, u.is_admin, u.banned, u.blocks, u.last_seen, u.menu, u.character, u.outfit,
		 (SELECT COUNT(*) FROM levels l WHERE l.user_id = u.id) AS levels,
		 (SELECT COUNT(*) FROM level_players p WHERE p.user_id = u.id) AS played,
		 (SELECT MAX(created_at) FROM sessions s WHERE s.user_id = u.id) AS last_login
		 FROM users u ${w} ORDER BY u.created_at DESC LIMIT ? OFFSET ?`
	).bind(...args, PAGE, page * PAGE).all();
	for (const u of results) { u.protegida = protegida(u.username) ? 1 : 0; u.blocks = leerBloqueos(u.blocks); u.en_linea = h.now() - (u.last_seen | 0) < EN_LINEA ? 1 : 0; }
	return h.json({ users: results, total, page, pages: Math.max(1, Math.ceil(total / PAGE)) });
}

async function deleteLevel(code, env, h) {
	const res = await env.DB.prepare("DELETE FROM levels WHERE code = ?").bind(code).run();
	if (!res.meta.changes) throw new h.HttpError(404, "nivel_no_encontrado");
	for (const t of ["level_players", "level_votes", "level_reports", "level_clears", "level_comments"])
		await env.DB.prepare(`DELETE FROM ${t} WHERE code = ?`).bind(code).run();
	return h.json({ ok: true });
}

export async function adminRoute(request, url, path, method, env, h) {
	const admin = await requireAdmin(request, env, h);
	const ex = (clave) => exigir(admin, clave, h);
	if (path === "/api/admin/stats" && method === "GET") return stats(env, h);
	if (path === "/api/admin/levels" && method === "GET") { ex("admin_niveles"); return levels(url, env, h); }
	if (path === "/api/admin/reports" && method === "GET") { ex("admin_reportes"); return reports(env, h); }
	if (path === "/api/admin/users" && method === "GET") { ex("admin_usuarios"); return users(url, env, h); }

	let m = path.match(/^\/api\/admin\/levels\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})(\/(?:promising|kaizo))?$/i);
	if (m) {
		const code = m[1].toUpperCase();
		if (m[2] && method === "POST") {
			ex("admin_prometedores");
			const body = await h.readJson(request);
			const res = await env.DB.prepare(`UPDATE levels SET ${m[2].toLowerCase() === "/kaizo" ? "kaizo" : "promising"} = ? WHERE code = ?`).bind(body.value ? 1 : 0, code).run();
			if (!res.meta.changes) throw new h.HttpError(404, "nivel_no_encontrado");
			return h.json({ ok: true, value: body.value ? 1 : 0 });
		}
		if (!m[2] && method === "DELETE") { ex("admin_borrar"); return deleteLevel(code, env, h); }
	}
	// Comentarios denunciados: verlos, borrarlos o descartar la denuncia
	if (path === "/api/admin/comments" && method === "GET") {
		ex("admin_reportes");
		const { results } = await env.DB.prepare(`SELECT c.id, c.code, c.type, c.body, c.created_at, u.username AS author, l.name, COUNT(*) AS reports
			FROM comment_reports r JOIN level_comments c ON c.id = r.comment_id JOIN users u ON u.id = c.user_id LEFT JOIN levels l ON l.code = c.code
			GROUP BY c.id ORDER BY reports DESC, c.id DESC LIMIT 100`).all();
		return h.json({ comments: results });
	}
	m = path.match(/^\/api\/admin\/comments\/(\d{1,12})(\/report)?$/);
	if (m && method === "DELETE") {
		ex("admin_reportes");
		const id = Number(m[1]);
		if (!m[2]) {
			const code = await env.DB.prepare("SELECT code FROM level_comments WHERE id = ?").bind(id).first("code");
			await env.DB.prepare("DELETE FROM level_comments WHERE id = ?").bind(id).run();
			if (code) await env.DB.prepare("UPDATE levels SET comments = (SELECT COUNT(*) FROM level_comments WHERE code = ?1) WHERE code = ?1").bind(code).run();
		}
		await env.DB.prepare("DELETE FROM comment_reports WHERE comment_id = ?").bind(id).run();
		return h.json({ ok: true });
	}
	m = path.match(/^\/api\/admin\/reports\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})$/i);
	if (m && method === "DELETE") {
		ex("admin_reportes");
		await env.DB.prepare("DELETE FROM level_reports WHERE code = ?").bind(m[1].toUpperCase()).run();
		return h.json({ ok: true });
	}
	m = path.match(/^\/api\/admin\/users\/([A-Za-z0-9_]{3,20})\/(ban|admin)$/);
	if (m && method === "POST") {
		const body = await h.readJson(request);
		const value = body.value ? 1 : 0;
		if (m[1].toLowerCase() === admin.username.toLowerCase()) throw new h.HttpError(400, "no_a_ti_mismo");
		if (protegida(m[1])) throw new h.HttpError(403, "cuenta_protegida");
		ex(m[2] === "ban" ? "admin_bloquear" : "admin_hacer_admin");
		const col = m[2] === "ban" ? "banned" : "is_admin";
		const res = await env.DB.prepare(`UPDATE users SET ${col} = ? WHERE username = ?`).bind(value, m[1]).run();
		if (!res.meta.changes) throw new h.HttpError(404, "usuario_no_encontrado");
		// Bloquear cierra todas sus sesiones
		if (col === "banned" && value)
			await env.DB.prepare("DELETE FROM sessions WHERE user_id = (SELECT id FROM users WHERE username = ?)").bind(m[1]).run();
		return h.json({ ok: true });
	}
	// Mensaje a una cuenta: le sale arriba en la pantalla del juego (con quién lo manda)
	m = path.match(/^\/api\/admin\/users\/([A-Za-z0-9_]{3,20})\/message$/);
	if (m && method === "POST") {
		ex("admin_mensajes");
		const body = await h.readJson(request);
		const texto = h.cleanText(body.texto, 120);
		if (!texto) throw new h.HttpError(400, "mensaje_vacio");
		const u = await env.DB.prepare("SELECT id FROM users WHERE username = ?").bind(m[1]).first();
		if (!u) throw new h.HttpError(404, "usuario_no_encontrado");
		// Como mucho 5 sin ver por cuenta (si no, se le llenaría la pantalla)
		const pend = await env.DB.prepare("SELECT COUNT(*) AS n FROM admin_mensajes WHERE user_id = ? AND entregado = 0").bind(u.id).first("n");
		if (pend >= 5) throw new h.HttpError(429, "demasiados_mensajes");
		await env.DB.prepare("INSERT INTO admin_mensajes (user_id, de, texto, created_at) VALUES (?, ?, ?, ?)")
			.bind(u.id, admin.username, texto, h.now()).run();
		return h.json({ ok: true });
	}
	// Bloqueos de una cuenta: lo que no puede hacer en el juego y, si es administradora, en el panel
	m = path.match(/^\/api\/admin\/users\/([A-Za-z0-9_]{3,20})\/blocks$/);
	if (m && (method === "GET" || method === "POST")) {
		ex("admin_bloqueos");
		if (m[1].toLowerCase() === admin.username.toLowerCase()) throw new h.HttpError(400, "no_a_ti_mismo");
		if (protegida(m[1])) throw new h.HttpError(403, "cuenta_protegida");
		const u = await env.DB.prepare("SELECT username, is_admin, blocks FROM users WHERE username = ?").bind(m[1]).first();
		if (!u) throw new h.HttpError(404, "usuario_no_encontrado");
		if (method === "POST") {
			const body = await h.readJson(request);
			u.blocks = guardarBloqueos(body.blocks);
			await env.DB.prepare("UPDATE users SET blocks = ? WHERE username = ?").bind(u.blocks, u.username).run();
		}
		return h.json({ username: u.username, is_admin: u.is_admin, blocks: leerBloqueos(u.blocks), juego: BLOQUEOS_JUEGO, admin: BLOQUEOS_ADMIN });
	}
	// Ficha de una cuenta: su personaje con la ropa, sus números y sus amigos (y solicitudes pendientes)
	m = path.match(/^\/api\/admin\/users\/([A-Za-z0-9_]{3,20})\/profile$/);
	if (m && method === "GET") {
		ex("admin_usuarios");
		const u = await env.DB.prepare("SELECT id, username, character, outfit, created_at, last_seen, menu, is_admin, banned FROM users WHERE username = ?").bind(m[1]).first();
		if (!u) throw new h.HttpError(404, "usuario_no_encontrado");
		const uid = Number(u.id) | 0;
		const [niv, sup, jug, am] = await env.DB.batch([
			env.DB.prepare("SELECT COUNT(*) AS n, COALESCE(SUM(likes), 0) AS likes, COALESCE(SUM(plays), 0) AS plays FROM levels WHERE user_id = ?").bind(uid),
			env.DB.prepare("SELECT COUNT(*) AS n FROM level_clears WHERE user_id = ?").bind(uid),
			env.DB.prepare("SELECT COUNT(*) AS n FROM level_players WHERE user_id = ?").bind(uid),
			env.DB.prepare(`SELECT o.username AS name, o.character AS character, o.outfit AS outfit, o.last_seen AS last_seen,
				f.status AS status, f.requested_by AS req, f.created_at AS since
				FROM friends f JOIN users o ON o.id = CASE WHEN f.user_a = ? THEN f.user_b ELSE f.user_a END
				WHERE f.user_a = ? OR f.user_b = ? ORDER BY f.status DESC, o.username COLLATE NOCASE`).bind(uid, uid, uid),
		]);
		const n = niv.results[0] || {};
		const amigos = [], enviadas = [], recibidas = [];
		for (const r of am.results) {
			const e = { name: r.name, character: Number(r.character) | 0, outfit: r.outfit || "", since: Number(r.since) | 0,
				en_linea: h.now() - (Number(r.last_seen) | 0) < EN_LINEA ? 1 : 0 };
			if (Number(r.status) === 1) amigos.push(e);
			else if (Number(r.req) === uid) enviadas.push(e);
			else recibidas.push(e);
		}
		return h.json({
			username: u.username, character: Number(u.character) | 0, outfit: u.outfit || "", created_at: u.created_at,
			last_seen: u.last_seen, menu: u.menu || "", is_admin: u.is_admin, banned: u.banned,
			en_linea: h.now() - (Number(u.last_seen) | 0) < EN_LINEA ? 1 : 0, maker_id: h.makerCode ? h.makerCode(uid) : "",
			uploaded: Number(n.n) | 0, likes: Number(n.likes) | 0, plays: Number(n.plays) | 0,
			cleared: Number(sup.results[0]?.n) | 0, played: Number(jug.results[0]?.n) | 0,
			amigos, enviadas, recibidas,
		});
	}
	throw new h.HttpError(404, "ruta_no_encontrada");
}

export { adminPage } from "./admin_page.js";
