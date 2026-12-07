// Google Analytics (Measurement Protocol): cuenta los usuarios que entran desde la app 3.5.1.
// Solo se envía un identificador anónimo (hash del id del usuario), nunca el nombre ni datos personales.
// Necesita el secreto GA_SECRET (npx wrangler secret put GA_SECRET); sin él no hace nada.
const GA_ID = "G-75JF0Y7ZQ0";

async function clienteAnonimo(uid) {
	const h = await crypto.subtle.digest("SHA-256", new TextEncoder().encode("smmwe-app351:" + uid));
	const b = new Uint8Array(h);
	let n = 0;
	for (let i = 0; i < 6; i++) n = n * 256 + b[i];
	return String(n % 2147483647) + "." + String((b[6] * 256 + b[7]) % 100000);
}

export function gaEvento(env, ctx, uid, nombre, params = {}) {
	if (!env.GA_SECRET || !ctx) return;
	ctx.waitUntil((async () => {
		try {
			const body = {
				client_id: await clienteAnonimo(uid),
				events: [{ name: nombre, params: {
					plataforma: "app_351",
					session_id: String(Math.floor(Date.now() / 1800000)),
					engagement_time_msec: 100,
					...params,
				} }],
			};
			await fetch(`https://www.google-analytics.com/mp/collect?measurement_id=${GA_ID}&api_secret=${encodeURIComponent(env.GA_SECRET)}`,
				{ method: "POST", body: JSON.stringify(body) });
		} catch (e) { /* Analytics nunca debe romper el servidor */ }
	})());
}
