// Ficha del jugador (4.0.0): puestos para las medallas y estadísticas de juego (tabla user_stats).
// Los puestos salen de recuentos de todos los jugadores: se guardan 15 minutos para no leer la base de datos cada vez.
const DURA = 900;
const CUENTAS = {
	total: "SELECT user_id AS u, SUM(likes) AS n FROM levels GROUP BY user_id",
	semana: "SELECT l.user_id AS u, COUNT(*) AS n FROM level_votes v JOIN levels l ON l.code = v.code WHERE v.vote = 1 AND v.created_at > ?1 GROUP BY l.user_id",
	superados: "SELECT user_id AS u, COUNT(*) AS n FROM level_clears GROUP BY user_id",
	primeros: "SELECT u, COUNT(*) AS n FROM (SELECT c.user_id AS u, ROW_NUMBER() OVER (PARTITION BY c.code ORDER BY c.created_at, c.rowid) AS k FROM level_clears c JOIN levels l ON l.code = c.code WHERE c.user_id != l.user_id) WHERE k = 1 GROUP BY u",
	records: "SELECT record_user AS u, COUNT(*) AS n FROM levels WHERE record_user > 0 GROUP BY record_user",
	ninjis: "SELECT user_id AS u, COUNT(*) AS n FROM ninji_runs GROUP BY user_id",
};
const CLAVES = Object.keys(CUENTAS);
let guardado = null, hasta = 0;

async function puestos(env, t) {
	if (guardado && t < hasta) return guardado;
	const cache = globalThis.caches && caches.default, url = "https://ficha.smmwe/puestos-2";
	if (cache) {
		const r = await cache.match(url);
		if (r) { guardado = await r.json(); hasta = t + 120; return guardado; }
	}
	const lote = await env.DB.batch(CLAVES.map((k) => { const p = env.DB.prepare(CUENTAS[k]); return k === "semana" ? p.bind(t - 604800) : p; }));
	const d = {};
	CLAVES.forEach((k, i) => { d[k] = lote[i].results.filter((x) => x.n > 0).map((x) => [x.u, x.n]).sort((a, b) => b[1] - a[1]); });
	guardado = d; hasta = t + DURA;
	if (cache) await cache.put(url, new Response(JSON.stringify(d), { headers: { "Cache-Control": "max-age=" + DURA } }));
	return d;
}

// Lo que se añade a /api/profile. Sin las tablas nuevas no se rompe la ficha: van ceros
export async function fichaExtra(env, uid, t) {
	const medallas = [0, 0, 0, 0, 0, 0];
	let s = {}, world = null;
	try {
		const p = await puestos(env, t);
		medallas.forEach((_, i) => {
			const l = p[CLAVES[i]], yo = l.find((x) => x[0] === uid);
			if (yo) medallas[i] = 1 + l.findIndex((x) => x[1] === yo[1]);
		});
		s = (await env.DB.prepare("SELECT * FROM user_stats WHERE user_id = ?").bind(uid).first()) || {};
		world = await env.DB.prepare("SELECT code, theme, worlds, courses, plays, clears, likes, created_at, data FROM worlds WHERE user_id = ?").bind(uid).first();
		if (world) { world.map = JSON.parse(world.data).w[0]; delete world.data; }
	} catch (e) { console.error("ficha", e); }
	const n = (k) => Number(s[k]) | 0;
	return { ranks: medallas, rating: n("rating"), vs_plays: n("vs_plays"), vs_wins: n("vs_wins"), co_plays: n("co_plays"), co_clears: n("co_clears"), tries: n("tries"), deaths: n("deaths"), world };
}

// Lo que ha jugado desde la última vez. Valoración: +50 por ganar y, desde 1000, -25 por perder
export async function sumarStats(env, uid, b) {
	const v = (k, max) => Math.max(0, Math.min(max, Math.floor(Number(b[k])) || 0));
	const vp = v("vs_plays", 50), vg = Math.min(vp, v("vs_wins", 50)), cp = v("co_plays", 50), cs = Math.min(cp, v("co_clears", 50)), tr = v("tries", 2000), de = v("deaths", 2000);
	if (!(vp + cp + tr + de)) return;
	await env.DB.prepare(`INSERT INTO user_stats (user_id, vs_plays, vs_wins, rating, co_plays, co_clears, tries, deaths) VALUES (?1, ?2, ?3, ?3 * 50, ?4, ?5, ?6, ?7)
		ON CONFLICT (user_id) DO UPDATE SET vs_plays = vs_plays + ?2, vs_wins = vs_wins + ?3, co_plays = co_plays + ?4, co_clears = co_clears + ?5, tries = tries + ?6, deaths = deaths + ?7,
		rating = MAX(0, rating + ?3 * 50 - (CASE WHEN rating >= 1000 THEN (?2 - ?3) * 25 ELSE 0 END))`).bind(uid, vp, vg, cp, cs, tr, de).run();
}
