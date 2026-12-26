// Convierte un nivel guardado por la web (formato OpenWE: MAIN/AJUSTES/SUELO...) al formato del
// SMM:WE 3.5.1 (S0/S1/S2...), que es el único que entiende el juego de escritorio. Es la inversa de
// scripts/scr_swe_351 (la web ya lee los dos formatos). El .swe es base64(JSON) + HMAC-SHA1 del base64
// con la clave de los niveles (global.drez en obj_persistent).

const CLAVE = "2559F35097-2021";

// Número de tema en la API del 3.5.1 (el del switch de obj_superado_bg al publicar: 0 ground,
// 1 underground, 2 castle, 3 underwater, 4 ghost, 5 airship, 6 forest, 7 sky, 8 desert, 9 snow,
// 10 fall, 11 beach) <-> número de tema de la web (orden de spr_cards_entorno). Montaña: 12.
const WEB_A_API = [0, 1, 3, 8, 9, 7, 6, 4, 5, 2, 10, 11, 12, 12];
const API_A_WEB = [0, 1, 9, 2, 7, 8, 6, 5, 3, 4, 10, 11, 12];
export function temaAApi(t) {
	if ((Number(t) | 0) === 14) return WEB_A_API[0];   // glitch: suelo
	return WEB_A_API[Math.max(0, Math.min(13, Number(t) | 0))];
}
export function temaDeApi(e) {
	const n = Number(e) | 0;
	return n >= 0 && n < API_A_WEB.length ? API_A_WEB[n] : 0;
}

function num(v, d) {
	if (typeof v === "boolean") return v ? 1 : 0;
	const n = Number(v);
	return Number.isFinite(n) ? n : d;
}
// Elementales de los enemigos: en la web van juntos en "elem" (fuego + hielo*10 + roca*100 + aire*100000 +
// energía*1000000); la 3.6.0 los guarda por separado. En los botones y los pinchos "elem" es otra cosa
function elementales(e) {
	const v = num(e.elem, 0);
	if (!v) return {};
	if (/^obj_(pswitch|spikeblock)_res$/.test(txt(e.object, ""))) return { elem: v };
	const p = (d, m) => Math.floor(v / d) % m;
	return { elem: v, fire: p(1, 10), ice: p(10, 10), rock: p(100, 1000), air: p(100000, 10), energy: p(1000000, 10) };
}

// Sonidos de Super Mario Maker 2 que solo tiene la web (scr_sfx): el juego de escritorio no los conoce
const SOLO_WEB = /^obj_(carcajadas|buu|lanzaconfeti|casi|derrumbe|drama|tambor|rayo|gloria|maldad|publico|cantante|fiesta|guitarra|remix|mareo|tranquila|terror|latido|silencio)_snd_res$/;

function txt(v, d) {
	return v === undefined || v === null ? d : String(v);
}
function lista(m, k) {
	return m && Array.isArray(m[k]) ? m[k].filter((e) => e && typeof e === "object") : [];
}

function area(main) {
	const a = lista(main, "AJUSTES")[0] || {};
	const size = num(a.size, 1152);
	const s1 = {
		goal_y: num(a.ground3_y, 400),
		nightmode: num(a.modo_noche, 0),
		label_1: num(a.etiqueta1, -1),
		autoscroll: num(a.autoavance, 0),
		t_conditions: num(a.condiciones_type, 0),
		wl: num(a.water_level, 416),
		mtrs: num(a.meteorites, 0),
		wl_speed: num(a.water_level_speed, 0.2),
		c_conditions: num(a.condiciones_count, 0),
		conditions: num(a.condiciones, 0),
		t: 1,
		start_y: num(a.ground2, 400),
		date: txt(a.date, ""),
		goal_x: num(a.ground3_x, size - 160),
		size,
		gamestyle: num(a.apariencia, 0),
		ds_s: num(a.ds_s, 0),
		desc: txt(a.description, ""),
		label_2: num(a.etiqueta2, -1),
		user: txt(a.user, ""),
		time: txt(a.time, ""),
		gametheme: txt(a.entorno, "ground"),
		wl_limit: num(a.water_level_limit, 416),
		o_conditions: num(a.condiciones_object, 0),
		timer: num(a.cronometro, 300),
	};
	return {
		S1: [s1],
		S2: lista(main, "SUELO").map((e) => ({ yy: num(e.y_pos, 0), i: num(e.index, 0), xx: num(e.x_pos, 0) })),
		S3: lista(main, "DECORACION").map((e) => ({ spr: txt(e.sprite, ""), yy: num(e.y_pos, 0), i: num(e.index, 0), ID: txt(e.object, ""), xx: num(e.x_pos, 0) })),
		S4: lista(main, "NIVEL").filter((e) => !SOLO_WEB.test(txt(e.object, ""))).map((e) => ({
			ID: txt(e.object, ""), xx: num(e.x_pos, 0), yy: num(e.y_pos, 0),
			sprout: num(e.sprout, 0), progress: num(e.progresivo, 0), wings: num(e.wings, 0),
			rot: num(e.rotacion, 0), dir: num(e.direct_t, 0), parachute: num(e.paracaidas, 0),
			key: num(e.key, 0), inup: num(e.inup, 0), w_mode: num(e.modo_water, 0), scl: num(e.s_scaley, 1),
			...elementales(e),
		})),
		S5: lista(main, "TUBERIAS").map((e) => ({
			xx: num(e.x_pos, 0), yy: num(e.y_pos, 0), sz: num(e.size, 0), rot: num(e.rotacion, 0),
			dir: num(e.direct_t, 0), sclx: num(e.scalex, 1), clr: num(e.color, 0), msk: num(e.mask, 0),
			xscl: num(e.xscale, 1), yscl: num(e.yscale, 1), wrp: num(e.warp, 0),
			t_x_pos: num(e.t_x_pos, num(e.x_pos, 0) + 32), t_y_pos: num(e.t_y_pos, num(e.y_pos, 0)),
			t_sz: num(e.t_size, 0), t_rot: num(e.t_rotacion, 0), t_dir: num(e.t_direct_t, 0),
			t_s_sclx: num(e.t_s_scalex, 1), t_clr: num(e.t_color, 0), t_xscl: num(e.t_xscale, 1), t_yscl: num(e.t_yscale, 1),
		})),
		S6: lista(main, "CANNON").map((e) => ({
			ID: txt(e.object, "obj_cannon_res"), xx: num(e.x_pos, 0), yy: num(e.y_pos, 0),
			dir: num(e.direct, 0), dwn: num(e.down, 0), up: num(e.up, 0), lft: num(e.left, 0), rht: num(e.right, 0),
		})),
		S7: lista(main, "PLATAFORMAS").map((e) => ({
			ID: txt(e.object, ""), xx: num(e.x_pos, 0), yy: num(e.y_pos, 0), spr: txt(e.sprite, ""),
			clr: num(e.color, 0), dph: num(e.depth, -19), wth: num(e.width, 3), hht: num(e.height, 3),
			dir: num(e.direct_t, 0), wings: num(e.wings, 0),
		})),
		S8: lista(main, "PUERTAS").map((e) => ({
			ID: txt(e.object, "obj_door_res"), xx: num(e.x_pos, 0), yy: num(e.y_pos, 0),
			dr_x: num(e.door_x, num(e.x_pos, 0) + 16), dr_y: num(e.door_y, num(e.y_pos, 0)),
		})),
	};
}

function base64Utf8(s) {
	const bytes = new TextEncoder().encode(s);
	let bin = "";
	for (let i = 0; i < bytes.length; i += 0x8000) bin += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
	return btoa(bin);
}
function utf8DeBase64(b) {
	const bin = atob(b);
	const bytes = new Uint8Array(bin.length);
	for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
	return new TextDecoder().decode(bytes);
}
async function firmar(b64) {
	const k = await crypto.subtle.importKey("raw", new TextEncoder().encode(CLAVE), { name: "HMAC", hash: "SHA-1" }, false, ["sign"]);
	const sig = new Uint8Array(await crypto.subtle.sign("HMAC", k, new TextEncoder().encode(b64)));
	return [...sig].map((x) => x.toString(16).padStart(2, "0")).join("");
}

// Devuelve el .swe en formato 3.5.1 (si ya lo está, o no se puede leer, lo devuelve tal cual)
export async function sweA351(swe) {
	const s = String(swe ?? "").trim();
	if (s.length < 41) return s;
	let j;
	try {
		j = JSON.parse(utf8DeBase64(s.slice(0, -40)));
	} catch {
		return s;
	}
	if (!j || typeof j !== "object" || j.S0 || !j.MAIN) return s;
	const nuevo = { S0: area(j.MAIN), SB1: { S1: [] } };
	const b64 = base64Utf8(JSON.stringify(nuevo));
	return b64 + (await firmar(b64));
}
