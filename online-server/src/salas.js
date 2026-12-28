// Multijugador en red (1.2.0): salas, partida rápida y relevo de mensajes.
//
// Un único Durable Object ("global") con un WebSocket por jugador. Hace de punto de encuentro:
//  - Salas con código de 4 letras (privadas o públicas) y lista de salas públicas.
//  - Partida rápida: te mete en una sala pública que esté esperando, o crea una.
//  - Señalización WebRTC: los navegadores se conectan directamente entre ellos (sin lag) y este
//    objeto solo les pasa las ofertas/respuestas.
//  - Relevo: si la conexión directa no se puede abrir, los botones de cada jugador pasan por aquí.
//
// El juego va por "lockstep": cada navegador simula el nivel entero y solo se mandan los botones
// de cada fotograma. El servidor no simula nada.

import { idsAmigosDe } from "./amigos.js";

const LETRAS = "BCDFGHJKLMNPQRSTVWXZ"; // sin vocales para no formar palabras
const MAX_JUGADORES = 4;
const MAX_NOMBRE = 16;

function limpiar(s, max) {
	return String(s ?? "").replace(/[\u0000-\u001f]/g, "").trim().slice(0, max);
}

// Modos de sala: cooperativo, competitivo o editor (editar un nivel entre todos)
function leerModo(m) { return m === "comp" ? "comp" : m === "edit" ? "edit" : "coop"; }
const MAX_NIVEL = 900000;   // nivel entero en texto (los mensajes de WebSocket llegan hasta 1 MiB)
const MAX_CAMBIOS = 200000;

export class Salas {
	constructor(ctx, env) {
		this.ctx = ctx;
		this.env = env;
		this.socks = new Map(); // ws -> jugador {id, nombre, pj, cuenta, sala}
		this.salas = new Map(); // código -> sala
		this.sigId = 1;
	}

	async fetch(request) {
		if (request.headers.get("Upgrade") !== "websocket") return new Response("Solo WebSocket", { status: 426 });
		const par = new WebSocketPair();
		const ws = par[1];
		ws.accept();
		const yo = { id: this.sigId++, nombre: "Jugador", pj: 0, ropa: "", cuenta: false, sala: null, visto: Date.now(), ws };
		this.socks.set(ws, yo);
		ws.addEventListener("message", (e) => {
			let m;
			try { m = JSON.parse(e.data); } catch { return; }
			yo.visto = Date.now();
			try { this.mensaje(yo, m); } catch (err) { console.error(err); }
		});
		const cerrar = () => this.desconectar(yo);
		ws.addEventListener("close", cerrar);
		ws.addEventListener("error", cerrar);
		this.enviar(yo, { t: "hola", id: yo.id });
		return new Response(null, { status: 101, webSocket: par[0] });
	}

	enviar(j, m) {
		try { j.ws.send(typeof m === "string" ? m : JSON.stringify(m)); } catch { }
	}

	aSala(sala, m, excepto) {
		const txt = JSON.stringify(m);
		for (const j of sala.jugadores) if (j && j !== excepto) this.enviar(j, txt);
	}

	nuevoCodigo() {
		for (let i = 0; i < 100; i++) {
			let c = "";
			for (let k = 0; k < 4; k++) c += LETRAS[Math.floor(Math.random() * LETRAS.length)];
			if (!this.salas.has(c)) return c;
		}
		throw new Error("sin códigos libres");
	}

	estadoSala(sala) {
		return {
			t: "sala",
			codigo: sala.codigo,
			publica: sala.publica,
			amigos: sala.amigos,
			rapida: sala.rapida,
			modo: sala.modo,
			host: sala.host,
			estado: sala.estado,
			jugadores: sala.jugadores.map((j, slot) => j ? { slot, id: j.id, nombre: j.nombre, pj: j.pj, ropa: j.ropa } : null),
		};
	}

	avisarSala(sala) {
		const base = this.estadoSala(sala);
		sala.jugadores.forEach((j, slot) => { if (j) this.enviar(j, { ...base, yo: slot }); });
	}

	crearSala(yo, publica, modo, rapida, soloAmigos = false) {
		const sala = {
			codigo: this.nuevoCodigo(),
			publica: !!publica,
			amigos: !publica && !!soloAmigos,   // "solo amigos": la ven en la lista los amigos del anfitrión
			rapida: !!rapida,
			modo: leerModo(modo),
			host: 0,
			estado: "espera",     // espera | cargando | jugando | editando (modo editor)
			jugadores: new Array(MAX_JUGADORES).fill(null),
			listos: new Set(),
			ultimo: new Array(MAX_JUGADORES).fill(-1), // último fotograma de botones que ha mandado cada uno
		};
		this.salas.set(sala.codigo, sala);
		this.entrar(yo, sala);
		return sala;
	}

	entrar(yo, sala) {
		if (yo.sala) this.salirSala(yo);
		const slot = sala.jugadores.indexOf(null);
		if (slot < 0) return this.enviar(yo, { t: "error", e: "sala_llena" });
		// En el modo editor se puede entrar mientras editan (pide el nivel al anfitrión)
		if (sala.estado !== "espera" && sala.estado !== "editando") return this.enviar(yo, { t: "error", e: "sala_jugando" });
		sala.jugadores[slot] = yo;
		yo.sala = sala;
		if (!sala.jugadores[sala.host]) sala.host = slot;
		this.avisarSala(sala);
		if (sala.estado === "editando") this.enviar(yo, { t: "editar" });
	}

	salirSala(yo) {
		const sala = yo.sala;
		if (!sala) return;
		const slot = sala.jugadores.indexOf(yo);
		yo.sala = null;
		if (slot < 0) return;
		sala.jugadores[slot] = null;
		sala.listos.delete(slot);
		if (!sala.jugadores.some(Boolean)) { this.salas.delete(sala.codigo); return; }
		if (sala.host === slot) sala.host = sala.jugadores.findIndex(Boolean);
		// En partida: todos quitan a ese jugador después de su último fotograma (igual en todos los navegadores)
		if (sala.estado === "cargando" || sala.estado === "jugando") this.aSala(sala, { t: "sale", slot, f: sala.ultimo[slot] });
		if (sala.estado === "cargando") this.comprobarListos(sala);
		this.avisarSala(sala);
	}

	desconectar(yo) {
		if (!this.socks.has(yo.ws)) return;
		this.socks.delete(yo.ws);
		this.salirSala(yo);
	}

	// Todos mandan un ping cada segundo o dos: quien lleva un rato callado tiene la pestaña o la app congelada (o se
	// quedó sin red sin avisar) y sale de la sala, para que los demás no se queden esperándole
	sacarCongelados(sala) {
		const espera = sala.estado === "cargando" || sala.estado === "jugando" ? 20000 : 70000;
		const ahora = Date.now();
		for (const j of [...sala.jugadores]) {
			if (!j || ahora - j.visto < espera) continue;
			this.desconectar(j);
			try { j.ws.close(1000, "sin respuesta"); } catch { }
		}
	}

	comprobarListos(sala) {
		const ocupados = sala.jugadores.map((j, s) => j ? s : -1).filter((s) => s >= 0);
		if (ocupados.length && ocupados.every((s) => sala.listos.has(s))) {
			sala.estado = "jugando";
			this.aSala(sala, { t: "go" });
		}
	}

	async comprobarCuenta(yo, token) {
		if (!token || !this.env.DB) return;
		try {
			const row = await this.env.DB.prepare(
				"SELECT u.id, u.username, u.banned FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.token = ?"
			).bind(String(token)).first();
			if (row && !row.banned) { yo.nombre = limpiar(row.username, MAX_NOMBRE); yo.cuenta = true; yo.uid = Number(row.id) | 0; }
		} catch { }
		if (yo.sala) this.avisarSala(yo.sala);
	}

	// Lista de salas: las públicas y las "solo amigos" de tus amigos (estas primero)
	async listaSalas(yo) {
		let amigos = new Set();
		if (yo.uid && this.env.DB) { try { amigos = await idsAmigosDe(this.env, yo.uid); } catch { } }
		const salas = [...this.salas.values()]
			.filter((s) => (s.estado === "espera" || s.estado === "editando") && s.jugadores.some((j) => j === null))
			.filter((s) => s.publica || (s.amigos && amigos.has(s.jugadores[s.host]?.uid)))
			.sort((a, b) => (b.amigos ? 1 : 0) - (a.amigos ? 1 : 0))
			.slice(0, 30)
			.map((s) => ({
				codigo: s.codigo,
				modo: s.modo,
				amigos: !!s.amigos,
				host: s.jugadores[s.host]?.nombre ?? "",
				n: s.jugadores.filter(Boolean).length,
				max: MAX_JUGADORES,
			}));
		this.enviar(yo, { t: "lista", salas });
	}

	mensaje(yo, m) {
		const sala = yo.sala;
		switch (m.t) {
			// Botones de un fotograma (relevo cuando no hay conexión directa)
			case "in": {
				if (!sala || sala.estado !== "jugando") return;
				const slot = sala.jugadores.indexOf(yo);
				if (slot < 0) return;
				const f = Number(m.f) | 0;
				if (f > sala.ultimo[slot]) sala.ultimo[slot] = f;
				m.s = slot;
				this.aSala(sala, m, yo);
				return;
			}
			// El último fotograma que un jugador ha mandado por la conexión directa (para "sale")
			case "ult": {
				if (!sala) return;
				const slot = sala.jugadores.indexOf(yo);
				const f = Number(m.f) | 0;
				if (slot >= 0 && f > sala.ultimo[slot]) sala.ultimo[slot] = f;
				return;
			}
			case "yo":
				if (!yo.cuenta) yo.nombre = limpiar(m.nombre, MAX_NOMBRE) || "Jugador";
				yo.pj = Math.max(0, Math.min(3, Number(m.pj) | 0));
				// Ropa del creador: números separados por comas (vacía = la de siempre)
				yo.ropa = /^[-\d,]{1,120}$/.test(String(m.ropa ?? "")) ? String(m.ropa) : "";
				this.comprobarCuenta(yo, m.token);
				if (sala) this.avisarSala(sala);
				return;
			case "crear":
				this.crearSala(yo, m.publica, m.modo, false, m.amigos);
				return;
			case "unir": {
				const s = this.salas.get(limpiar(m.codigo, 4).toUpperCase());
				if (!s) return this.enviar(yo, { t: "error", e: "sala_no_existe" });
				this.entrar(yo, s);
				return;
			}
			case "lista":
				this.listaSalas(yo);
				return;
			case "rapida": {
				const modo = m.modo === "comp" ? "comp" : "coop";
				const libre = [...this.salas.values()].find((s) => s.rapida && s.modo === modo && s.estado === "espera"
					&& s.jugadores.some((j) => j === null) && s !== sala);
				if (libre) this.entrar(yo, libre);
				else this.crearSala(yo, true, modo, true);
				return;
			}
			case "salir":
				this.salirSala(yo);
				return;
			// El anfitrión cambia la sala: pública/privada y cooperativo/competitivo
			case "ajustes":
				if (!sala || sala.jugadores[sala.host] !== yo || sala.estado !== "espera") return;
				if (m.publica !== undefined) sala.publica = !!m.publica;
				if (m.amigos !== undefined) sala.amigos = !sala.publica && !!m.amigos;
				else if (sala.publica) sala.amigos = false;
				if (m.modo !== undefined) sala.modo = leerModo(m.modo);
				this.avisarSala(sala);
				return;
			// El anfitrión empieza un nivel: todos lo descargan y avisan con "listo"
			case "empezar": {
				// En partida rápida puede empezar cualquiera (botón Jugar con 2 o 3); si no, el anfitrión
				if (!sala || sala.estado !== "espera") return;
				if (sala.jugadores[sala.host] !== yo && !(sala.rapida && sala.jugadores.includes(yo))) return;
				// Modo editor: todos van al editor (se puede empezar solo; los demás pueden entrar luego)
				if (sala.modo === "edit") {
					sala.estado = "editando";
					this.aSala(sala, { t: "editar" });
					this.avisarSala(sala);
					return;
				}
				if (sala.jugadores.filter(Boolean).length < 2) return this.enviar(yo, { t: "error", e: "faltan_jugadores" });
				sala.estado = "cargando";
				sala.listos.clear();
				sala.ultimo.fill(-1);
				let info = null;
				try { if (m.info && JSON.stringify(m.info).length < 4000) info = m.info; } catch { }
				this.aSala(sala, {
					t: "empezar",
					nivel: limpiar(m.nivel, 32),
					info,
					semilla: Math.floor(Math.random() * 2147483647),
					retraso: Math.max(2, Math.min(10, Number(m.retraso) | 0 || 4)),
				});
				this.avisarSala(sala);
				return;
			}
			case "listo": {
				if (!sala || sala.estado !== "cargando") return;
				const slot = sala.jugadores.indexOf(yo);
				if (slot >= 0) sala.listos.add(slot);
				this.comprobarListos(sala);
				return;
			}
			// Fin del nivel (meta o salir al menú): la sala vuelve a esperar
			case "fin":
				if (!sala || sala.estado === "espera") return;
				sala.estado = "espera";
				this.aSala(sala, { t: "fin" });
				this.avisarSala(sala);
				return;
			// Señalización WebRTC entre dos jugadores de la misma sala
			case "senal": {
				if (!sala) return;
				const a = sala.jugadores[Number(m.a) | 0];
				if (!a || a === yo) return;
				this.enviar(a, { t: "senal", de: sala.jugadores.indexOf(yo), d: m.d });
				return;
			}
			// Chat de la sala (en la partida, con la T): como mucho uno cada segundo y 80 letras
			case "chat": {
				if (!sala) return;
				const x = limpiar(m.x, 80).trim();
				const ahora = Date.now();
				if (!x || ahora - (yo.chatT || 0) < 1000) return;
				yo.chatT = ahora;
				this.aSala(sala, { t: "chat", s: sala.jugadores.indexOf(yo), n: yo.nombre, pj: yo.pj, x });
				return;
			}
			// Editor en red: pedir el nivel entero al anfitrión y su respuesta
			case "ed_pide": {
				if (!sala || sala.estado !== "editando") return;
				const host = sala.jugadores[sala.host];
				if (!host || host === yo) return;
				this.enviar(host, { t: "ed_pide", a: sala.jugadores.indexOf(yo) });
				return;
			}
			case "ed_nivel": {
				if (!sala || sala.estado !== "editando" || sala.jugadores[sala.host] !== yo) return;
				const a = sala.jugadores[Number(m.a) | 0];
				if (!a || a === yo || typeof m.d !== "string" || m.d.length > MAX_NIVEL) return;
				this.enviar(a, { t: "ed_nivel", d: m.d });
				return;
			}
			// Cambios en el nivel (objetos puestos, cambiados o quitados) y cursores: a los demás
			case "ed": {
				if (!sala || sala.estado !== "editando" || !m.d || typeof m.d !== "object") return;
				let n = 0;
				try { n = JSON.stringify(m.d).length; } catch { return; }
				if (n > MAX_CAMBIOS) return this.enviar(yo, { t: "error", e: "cambio_grande" });
				this.aSala(sala, { t: "ed", s: sala.jugadores.indexOf(yo), d: m.d }, yo);
				return;
			}
			case "cur": {
				if (!sala || sala.estado !== "editando") return;
				const ahora = Date.now();
				if (ahora - (yo.curT || 0) < 40) return;
				yo.curT = ahora;
				this.aSala(sala, { t: "cur", s: sala.jugadores.indexOf(yo), x: Number(m.x) | 0, y: Number(m.y) | 0, c: Number(m.c) ? 1 : 0 }, yo);
				return;
			}
			case "ping":
				this.enviar(yo, { t: "pong", c: m.c });
				if (sala) this.sacarCongelados(sala);
				return;
		}
	}
}
