// Panel de administración del online: /admin (página) y /api/admin/* (API).
// Se entra con una cuenta del juego que tenga users.is_admin = 1.

const PAGE = 25;
const MOTIVOS = ["Insultos / contenido sexual", "Imposible de completar", "Abusa de un bug", "Récord hackeado"];

async function requireAdmin(request, env, h) {
	const user = await h.currentUser(request, env);
	if (!user.is_admin) throw new h.HttpError(403, "no_eres_admin");
	return user;
}

async function stats(env, h) {
	const dia = h.now() - 86400, semana = h.now() - 7 * 86400;
	const q = (sql, ...a) => env.DB.prepare(sql).bind(...a).first("n");
	return h.json({
		usuarios: await q("SELECT COUNT(*) AS n FROM users"),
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
	if (filtro === "reported") where.push("l.code IN (SELECT code FROM level_reports)");
	const w = where.length ? "WHERE " + where.join(" AND ") : "";
	const total = await env.DB.prepare(`SELECT COUNT(*) AS n FROM levels l JOIN users u ON u.id = l.user_id ${w}`).bind(...args).first("n");
	const { results } = await env.DB.prepare(
		`SELECT ${h.LEVEL_COLUMNS}, l.clears, length(l.data) AS bytes,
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
	const w = q ? "WHERE u.username LIKE ?" : "";
	const args = q ? [`%${q.replace(/[\\%_]/g, (m) => "\\" + m)}%`] : [];
	const total = await env.DB.prepare(`SELECT COUNT(*) AS n FROM users u ${w}`).bind(...args).first("n");
	const { results } = await env.DB.prepare(
		`SELECT u.username, u.created_at, u.is_admin, u.banned,
		 (SELECT COUNT(*) FROM levels l WHERE l.user_id = u.id) AS levels,
		 (SELECT COUNT(*) FROM level_players p WHERE p.user_id = u.id) AS played,
		 (SELECT MAX(created_at) FROM sessions s WHERE s.user_id = u.id) AS last_login
		 FROM users u ${w} ORDER BY u.created_at DESC LIMIT ? OFFSET ?`
	).bind(...args, PAGE, page * PAGE).all();
	return h.json({ users: results, total, page, pages: Math.max(1, Math.ceil(total / PAGE)) });
}

async function deleteLevel(code, env, h) {
	const res = await env.DB.prepare("DELETE FROM levels WHERE code = ?").bind(code).run();
	if (!res.meta.changes) throw new h.HttpError(404, "nivel_no_encontrado");
	for (const t of ["level_players", "level_votes", "level_reports", "level_clears"])
		await env.DB.prepare(`DELETE FROM ${t} WHERE code = ?`).bind(code).run();
	return h.json({ ok: true });
}

export async function adminRoute(request, url, path, method, env, h) {
	const admin = await requireAdmin(request, env, h);
	if (path === "/api/admin/stats" && method === "GET") return stats(env, h);
	if (path === "/api/admin/levels" && method === "GET") return levels(url, env, h);
	if (path === "/api/admin/reports" && method === "GET") return reports(env, h);
	if (path === "/api/admin/users" && method === "GET") return users(url, env, h);

	let m = path.match(/^\/api\/admin\/levels\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})(\/promising)?$/i);
	if (m) {
		const code = m[1].toUpperCase();
		if (m[2] && method === "POST") {
			const body = await h.readJson(request);
			const res = await env.DB.prepare("UPDATE levels SET promising = ? WHERE code = ?").bind(body.value ? 1 : 0, code).run();
			if (!res.meta.changes) throw new h.HttpError(404, "nivel_no_encontrado");
			return h.json({ ok: true, promising: body.value ? 1 : 0 });
		}
		if (!m[2] && method === "DELETE") return deleteLevel(code, env, h);
	}
	m = path.match(/^\/api\/admin\/reports\/([0-9A-Z]{3}-[0-9A-Z]{3}-[0-9A-Z]{3})$/i);
	if (m && method === "DELETE") {
		await env.DB.prepare("DELETE FROM level_reports WHERE code = ?").bind(m[1].toUpperCase()).run();
		return h.json({ ok: true });
	}
	m = path.match(/^\/api\/admin\/users\/([A-Za-z0-9_]{3,20})\/(ban|admin)$/);
	if (m && method === "POST") {
		const body = await h.readJson(request);
		const value = body.value ? 1 : 0;
		if (m[1].toLowerCase() === admin.username.toLowerCase()) throw new h.HttpError(400, "no_a_ti_mismo");
		const col = m[2] === "ban" ? "banned" : "is_admin";
		const res = await env.DB.prepare(`UPDATE users SET ${col} = ? WHERE username = ?`).bind(value, m[1]).run();
		if (!res.meta.changes) throw new h.HttpError(404, "usuario_no_encontrado");
		// Bloquear cierra todas sus sesiones
		if (col === "banned" && value)
			await env.DB.prepare("DELETE FROM sessions WHERE user_id = (SELECT id FROM users WHERE username = ?)").bind(m[1]).run();
		return h.json({ ok: true });
	}
	throw new h.HttpError(404, "ruta_no_encontrada");
}

export function adminPage() {
	return new Response(HTML, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store" } });
}

const HTML = `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Admin SMM:WE Online</title>
<style>
:root { --bg:#10233a; --panel:#173250; --panel2:#1d3d61; --text:#eef4fb; --muted:#9db3cc; --accent:#fdcb00; --ok:#3ec27a; --bad:#e2504a; --line:#2a4b72; }
* { box-sizing:border-box; }
body { margin:0; background:var(--bg); color:var(--text); font:15px/1.4 system-ui, -apple-system, Segoe UI, Roboto, sans-serif; }
header { display:flex; align-items:center; gap:12px; padding:12px 16px; background:#0b1a2c; border-bottom:2px solid var(--accent); flex-wrap:wrap; }
header h1 { font-size:18px; margin:0; flex:1; }
nav { display:flex; gap:6px; flex-wrap:wrap; }
button, .tab { font:inherit; border:0; border-radius:6px; padding:7px 12px; cursor:pointer; background:var(--panel2); color:var(--text); }
button:hover, .tab:hover { filter:brightness(1.2); }
.tab.on { background:var(--accent); color:#3a1d00; font-weight:600; }
button.bad { background:var(--bad); } button.ok { background:var(--ok); color:#06210f; } button.star { background:#5a4a10; }
button.star.on { background:var(--accent); color:#3a1d00; }
main { max-width:1200px; margin:0 auto; padding:16px; }
.card { background:var(--panel); border-radius:10px; padding:16px; }
#login { max-width:340px; margin:60px auto; display:grid; gap:10px; }
input, select { font:inherit; padding:8px 10px; border-radius:6px; border:1px solid var(--line); background:#0d1d31; color:var(--text); width:100%; }
.stats { display:grid; grid-template-columns:repeat(auto-fill, minmax(170px, 1fr)); gap:10px; }
.stat { background:var(--panel); border-radius:10px; padding:12px 14px; }
.stat b { display:block; font-size:26px; color:var(--accent); }
.stat span { color:var(--muted); font-size:13px; }
.bar { display:flex; gap:8px; margin-bottom:12px; flex-wrap:wrap; }
.bar input { flex:1; min-width:160px; }
.bar select { width:auto; }
.table { overflow-x:auto; }
table { width:100%; border-collapse:collapse; background:var(--panel); border-radius:10px; overflow:hidden; }
th, td { padding:8px 10px; text-align:left; border-bottom:1px solid var(--line); white-space:nowrap; }
th { background:var(--panel2); font-size:13px; color:var(--muted); }
td.acts { display:flex; gap:6px; }
.code { font-family:ui-monospace, Consolas, monospace; }
.muted { color:var(--muted); } .err { color:var(--bad); min-height:1.2em; }
.pill { display:inline-block; padding:1px 8px; border-radius:999px; font-size:12px; background:var(--panel2); }
.pill.bad { background:var(--bad); } .pill.ok { background:var(--ok); color:#06210f; } .pill.star { background:var(--accent); color:#3a1d00; }
.pager { display:flex; gap:8px; align-items:center; justify-content:flex-end; margin-top:10px; }
.hidden { display:none !important; }
</style>
</head>
<body>
<header>
  <h1>⭐ Admin SMM:WE Online</h1>
  <nav id="tabs" class="hidden">
    <button class="tab on" data-t="resumen">Resumen</button>
    <button class="tab" data-t="niveles">Niveles</button>
    <button class="tab" data-t="reportes">Reportes</button>
    <button class="tab" data-t="usuarios">Usuarios</button>
  </nav>
  <span id="quien" class="muted"></span>
  <button id="salir" class="hidden">Salir</button>
</header>
<main>
  <form id="login" class="card">
    <h2 style="margin:0">Entrar</h2>
    <span class="muted">Usa tu cuenta del juego (tiene que ser administrador).</span>
    <input id="u" placeholder="Usuario" autocomplete="username" required>
    <input id="p" type="password" placeholder="Contraseña" autocomplete="current-password" required>
    <button class="ok" type="submit">Entrar</button>
    <div id="lerr" class="err"></div>
  </form>

  <section id="resumen" class="hidden"><div class="stats" id="stats"></div></section>

  <section id="niveles" class="hidden">
    <div class="bar">
      <input id="nq" placeholder="Nombre, código o creador">
      <select id="nf"><option value="">Todos</option><option value="promising">Prometedores</option><option value="reported">Reportados</option></select>
      <button id="nb">Buscar</button>
    </div>
    <div class="table"><table><thead><tr><th>Código</th><th>Nombre</th><th>Creador</th><th>Estilo</th><th>Jugadas</th><th>Superado</th><th>👍/👎</th><th>Reportes</th><th>Publicado</th><th></th></tr></thead><tbody id="nt"></tbody></table></div>
    <div class="pager"><button id="np">◀</button><span id="npg"></span><button id="nn">▶</button></div>
  </section>

  <section id="reportes" class="hidden">
    <div class="table"><table><thead><tr><th>Nivel</th><th>Nombre</th><th>Creador</th><th>Motivo</th><th>Reportado por</th><th>Fecha</th><th></th></tr></thead><tbody id="rt"></tbody></table></div>
  </section>

  <section id="usuarios" class="hidden">
    <div class="bar"><input id="uq" placeholder="Usuario"><button id="ub">Buscar</button></div>
    <div class="table"><table><thead><tr><th>Usuario</th><th>Alta</th><th>Último acceso</th><th>Niveles</th><th>Jugados</th><th>Estado</th><th></th></tr></thead><tbody id="ut"></tbody></table></div>
    <div class="pager"><button id="up">◀</button><span id="upg"></span><button id="un">▶</button></div>
  </section>
</main>
<script>
const $ = (id) => document.getElementById(id);
const ESTILOS = ["SMB", "SMB3", "SMW", "NSMBU"];
let token = sessionStorage.getItem("admin_token") || "";
let nPage = 0, nPages = 1, uPage = 0, uPages = 1;

const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;", "'":"&#39;" }[c]));
const fecha = (t) => t ? new Date(t * 1000).toLocaleString("es-ES", { dateStyle:"short", timeStyle:"short" }) : "—";

async function api(path, method = "GET", body) {
  const r = await fetch(path, { method, headers: { "Content-Type":"application/json", Authorization:"Bearer " + token }, body: body ? JSON.stringify(body) : undefined });
  const d = await r.json().catch(() => ({}));
  if (r.status === 401 || r.status === 403 && d.error !== "no_a_ti_mismo") { if (path !== "/api/login") salir(d.error); }
  if (!r.ok) throw new Error(d.error || "error_" + r.status);
  return d;
}

function salir(motivo) {
  token = ""; sessionStorage.removeItem("admin_token");
  ["tabs", "salir", "resumen", "niveles", "reportes", "usuarios"].forEach((i) => $(i).classList.add("hidden"));
  $("login").classList.remove("hidden"); $("quien").textContent = "";
  if (motivo) $("lerr").textContent = motivo === "no_eres_admin" ? "Esa cuenta no es administradora." : "Sesión cerrada (" + motivo + ").";
}

async function entrar() {
  try {
    const me = await api("/api/me");
    if (!me.is_admin) return salir("no_eres_admin");
    $("login").classList.add("hidden"); $("tabs").classList.remove("hidden"); $("salir").classList.remove("hidden");
    $("quien").textContent = me.username;
    mostrar("resumen");
  } catch (e) { salir(); }
}

$("login").onsubmit = async (e) => {
  e.preventDefault(); $("lerr").textContent = "";
  try {
    const d = await fetch("/api/login", { method:"POST", headers:{ "Content-Type":"application/json" }, body: JSON.stringify({ username:$("u").value, password:$("p").value }) }).then(async (r) => { const j = await r.json(); if (!r.ok) throw new Error(j.error); return j; });
    token = d.token; sessionStorage.setItem("admin_token", token); $("p").value = ""; entrar();
  } catch (err) { $("lerr").textContent = err.message === "credenciales_incorrectas" ? "Usuario o contraseña incorrectos." : err.message; }
};
$("salir").onclick = () => { api("/api/logout", "POST").catch(() => {}); salir(); };

function mostrar(t) {
  document.querySelectorAll(".tab").forEach((b) => b.classList.toggle("on", b.dataset.t === t));
  ["resumen", "niveles", "reportes", "usuarios"].forEach((i) => $(i).classList.toggle("hidden", i !== t));
  ({ resumen: cargarResumen, niveles: cargarNiveles, reportes: cargarReportes, usuarios: cargarUsuarios })[t]();
}
document.querySelectorAll(".tab").forEach((b) => b.onclick = () => mostrar(b.dataset.t));

async function cargarResumen() {
  const s = await api("/api/admin/stats");
  const items = [["usuarios", "Usuarios"], ["usuarios_semana", "Usuarios nuevos (7 días)"], ["sesiones_dia", "Inicios de sesión (24 h)"], ["bloqueados", "Cuentas bloqueadas"],
    ["niveles", "Niveles publicados"], ["niveles_semana", "Niveles nuevos (7 días)"], ["prometedores", "Prometedores"], ["jugadas", "Jugadores totales"],
    ["jugadas_dia", "Jugadas (24 h)"], ["niveles_reportados", "Niveles reportados"], ["reportes", "Reportes"]];
  $("stats").innerHTML = items.map(([k, t]) => '<div class="stat"><b>' + (s[k] ?? 0) + '</b><span>' + t + '</span></div>').join("");
}

async function cargarNiveles() {
  const q = new URLSearchParams({ page:nPage, q:$("nq").value, filter:$("nf").value });
  const d = await api("/api/admin/levels?" + q);
  nPages = d.pages; $("npg").textContent = "Página " + (d.page + 1) + " de " + d.pages + " · " + d.total + " niveles";
  $("nt").innerHTML = d.levels.map((l) => '<tr>' +
    '<td class="code">' + esc(l.code) + '</td><td>' + esc(l.name) + (l.promising ? ' <span class="pill star">★</span>' : '') + '</td><td>' + esc(l.author) + '</td>' +
    '<td>' + (ESTILOS[l.style] || l.style) + '</td><td>' + l.plays + '</td><td>' + l.clears + '</td><td>' + l.likes + ' / ' + l.boos + '</td>' +
    '<td>' + (l.reports ? '<span class="pill bad">' + l.reports + '</span>' : '0') + '</td><td>' + fecha(l.created_at) + '</td>' +
    '<td class="acts"><button class="star' + (l.promising ? ' on' : '') + '" data-star="' + esc(l.code) + '" data-v="' + (l.promising ? 0 : 1) + '">' + (l.promising ? '★ Quitar' : '☆ Prometedor') + '</button>' +
    '<button class="bad" data-del="' + esc(l.code) + '">Borrar</button></td></tr>').join("") || '<tr><td colspan="10" class="muted">No hay niveles.</td></tr>';
}
$("nb").onclick = () => { nPage = 0; cargarNiveles(); };
$("nq").onkeydown = (e) => { if (e.key === "Enter") $("nb").click(); };
$("nf").onchange = () => $("nb").click();
$("np").onclick = () => { if (nPage > 0) { nPage--; cargarNiveles(); } };
$("nn").onclick = () => { if (nPage < nPages - 1) { nPage++; cargarNiveles(); } };

async function cargarReportes() {
  const d = await api("/api/admin/reports");
  $("rt").innerHTML = d.reports.map((r) => '<tr><td class="code">' + esc(r.code) + '</td><td>' + (r.name ? esc(r.name) : '<span class="muted">(borrado)</span>') + '</td>' +
    '<td>' + esc(r.author || "") + '</td><td>' + esc(r.motivo) + '</td><td>' + esc(r.reporter) + '</td><td>' + fecha(r.created_at) + '</td>' +
    '<td class="acts"><button data-clr="' + esc(r.code) + '">Descartar</button>' + (r.name ? '<button class="bad" data-del="' + esc(r.code) + '">Borrar nivel</button>' : '') + '</td></tr>').join("")
    || '<tr><td colspan="7" class="muted">No hay reportes.</td></tr>';
}

async function cargarUsuarios() {
  const d = await api("/api/admin/users?" + new URLSearchParams({ page:uPage, q:$("uq").value }));
  uPages = d.pages; $("upg").textContent = "Página " + (d.page + 1) + " de " + d.pages + " · " + d.total + " usuarios";
  $("ut").innerHTML = d.users.map((u) => '<tr><td>' + esc(u.username) + '</td><td>' + fecha(u.created_at) + '</td><td>' + fecha(u.last_login) + '</td>' +
    '<td>' + u.levels + '</td><td>' + u.played + '</td><td>' + (u.banned ? '<span class="pill bad">Bloqueado</span>' : u.is_admin ? '<span class="pill star">Admin</span>' : '<span class="pill ok">Activo</span>') + '</td>' +
    '<td class="acts"><button class="' + (u.banned ? 'ok' : 'bad') + '" data-ban="' + esc(u.username) + '" data-v="' + (u.banned ? 0 : 1) + '">' + (u.banned ? 'Desbloquear' : 'Bloquear') + '</button>' +
    '<button data-adm="' + esc(u.username) + '" data-v="' + (u.is_admin ? 0 : 1) + '">' + (u.is_admin ? 'Quitar admin' : 'Hacer admin') + '</button>' +
    '<button data-ver="' + esc(u.username) + '">Sus niveles</button></td></tr>').join("") || '<tr><td colspan="7" class="muted">No hay usuarios.</td></tr>';
}
$("ub").onclick = () => { uPage = 0; cargarUsuarios(); };
$("uq").onkeydown = (e) => { if (e.key === "Enter") $("ub").click(); };
$("up").onclick = () => { if (uPage > 0) { uPage--; cargarUsuarios(); } };
$("un").onclick = () => { if (uPage < uPages - 1) { uPage++; cargarUsuarios(); } };

document.addEventListener("click", async (e) => {
  const b = e.target.closest("button"); if (!b) return;
  const d = b.dataset;
  try {
    if (d.star) { await api("/api/admin/levels/" + d.star + "/promising", "POST", { value: d.v === "1" }); cargarNiveles(); }
    else if (d.del && confirm("¿Borrar el nivel " + d.del + "? No se puede deshacer.")) { await api("/api/admin/levels/" + d.del, "DELETE"); $("reportes").classList.contains("hidden") ? cargarNiveles() : cargarReportes(); }
    else if (d.clr) { await api("/api/admin/reports/" + d.clr, "DELETE"); cargarReportes(); }
    else if (d.ban && confirm((d.v === "1" ? "¿Bloquear a " : "¿Desbloquear a ") + d.ban + "?")) { await api("/api/admin/users/" + d.ban + "/ban", "POST", { value: d.v === "1" }); cargarUsuarios(); }
    else if (d.adm && confirm((d.v === "1" ? "¿Hacer administrador a " : "¿Quitar administrador a ") + d.adm + "?")) { await api("/api/admin/users/" + d.adm + "/admin", "POST", { value: d.v === "1" }); cargarUsuarios(); }
    else if (d.ver) { $("nq").value = d.ver; $("nf").value = ""; nPage = 0; mostrar("niveles"); }
  } catch (err) { alert("Error: " + err.message); }
});

if (token) entrar();
</script>
</body>
</html>`;
