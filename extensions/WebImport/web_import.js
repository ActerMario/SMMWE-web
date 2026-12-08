// Selector de archivos para importar niveles .swe en la versión web de OpenWE.
// web_import_start() abre el diálogo; web_import_result() devuelve "" mientras se espera,
// "\u0001" si se canceló, o "nombre\n" + contenido cuando el archivo está leído.
var __web_import_resultado = "";
var __web_import_esperando = false;

function web_import_start() {
	__web_import_resultado = "";
	__web_import_esperando = true;
	var entrada = document.createElement("input");
	entrada.type = "file";
	entrada.accept = ".swe";
	entrada.style.display = "none";
	entrada.onchange = function () {
		var archivo = entrada.files && entrada.files[0];
		if (!archivo) { __web_import_resultado = "\u0001"; return; }
		var lector = new FileReader();
		lector.onload = function () { __web_import_resultado = archivo.name + "\n" + lector.result; };
		lector.onerror = function () { __web_import_resultado = "\u0001"; };
		lector.readAsText(archivo);
	};
	// Si se cierra el diálogo sin elegir nada, al volver el foco a la página se marca como cancelado
	window.addEventListener("focus", function alVolver() {
		window.removeEventListener("focus", alVolver);
		setTimeout(function () {
			if (__web_import_esperando && __web_import_resultado === "" && !(entrada.files && entrada.files.length))
				__web_import_resultado = "\u0001";
		}, 1500);
	});
	document.body.appendChild(entrada);
	entrada.click();
	setTimeout(function () { entrada.remove(); }, 60000);
	return 1;
}

function web_import_result() {
	if (__web_import_resultado !== "") {
		var r = __web_import_resultado;
		__web_import_resultado = "";
		__web_import_esperando = false;
		return r;
	}
	return "";
}

// Exportar: descarga un nivel .swe (texto) como archivo desde el navegador.
function web_export_file(nombre, contenido) {
	var blob = new Blob([contenido], { type: "application/octet-stream" });
	// Chrome/Edge: ventana "Guardar como" para elegir dónde guardarlo
	if (typeof window.showSaveFilePicker === "function") {
		window.showSaveFilePicker({
			suggestedName: nombre,
			types: [{ description: "SMM:WE", accept: { "application/octet-stream": [".swe"] } }]
		}).then(function (archivo) {
			return archivo.createWritable().then(function (w) {
				return w.write(blob).then(function () { return w.close(); });
			});
		}).catch(function (e) {
			// Si el usuario cancela no se hace nada; si falla por otra cosa, se descarga como antes
			if (!e || e.name !== "AbortError") web_descargar_blob(nombre, blob);
		});
		return 1;
	}
	web_descargar_blob(nombre, blob);
	return 1;
}

function web_descargar_blob(nombre, blob) {
	var enlace = document.createElement("a");
	enlace.href = URL.createObjectURL(blob);
	enlace.download = nombre;
	enlace.style.display = "none";
	document.body.appendChild(enlace);
	enlace.click();
	setTimeout(function () { URL.revokeObjectURL(enlace.href); enlace.remove(); }, 5000);
	return 1;
}

// ---------------------------------------------------------------------------------------------
// Pantalla de carga pixelada al estilo de SMM:WE (opción "Loading bar extension" de HTML5).
// GameMaker la llama en cada fotograma mientras descarga: (ctx, ancho, alto, total, actual, imagen).
// Dibuja el círculo de puntos de carga del juego (spr_load_image), una barra de bloques y el texto
// con letras de píxeles; todo con rectángulos para que se vea nítido a cualquier tamaño.
var __smmwe_letras = {
	A: ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
	C: ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
	D: ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
	G: ["01111", "10000", "10000", "10011", "10001", "10001", "01111"],
	I: ["111", "010", "010", "010", "010", "010", "111"],
	L: ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
	N: ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
	O: ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
	R: ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
	".": ["0", "0", "0", "0", "0", "0", "1"],
	" ": ["000"]
};
function __smmwe_texto(ctx, texto, x, y, k, color) {
	var ancho = 0, i, c;
	for (i = 0; i < texto.length; i++) ancho += ((__smmwe_letras[texto[i]] || __smmwe_letras[" "])[0].length + 1) * k;
	x = Math.round(x - ancho / 2);
	ctx.fillStyle = color;
	for (i = 0; i < texto.length; i++) {
		var g = __smmwe_letras[texto[i]] || __smmwe_letras[" "];
		for (var fy = 0; fy < g.length; fy++)
			for (c = 0; c < g[fy].length; c++)
				if (g[fy][c] === "1") ctx.fillRect(x + c * k, y + fy * k, k, k);
		x += (g[0].length + 1) * k;
	}
}
function smmwe_barra_carga(ctx, ancho, alto, total, actual, imagen) {
	// Un píxel del juego (pantalla de 384x216)
	var k = Math.max(2, Math.floor(Math.min(ancho / 384, alto / 216)));
	var cx = Math.round(ancho / 2), cy = Math.round(alto / 2);
	ctx.imageSmoothingEnabled = false;
	ctx.fillStyle = "#000";
	ctx.fillRect(0, 0, ancho, alto);

	// Círculo de 8 puntos de spr_load_image: el punto encendido da vueltas y deja una estela
	var puntos = [[5, 1, 2, 3], [9, 1, 2, 3], [12, 5, 3, 2], [12, 9, 3, 2], [9, 12, 2, 3], [5, 12, 2, 3], [1, 9, 3, 2], [1, 5, 3, 2]];
	var paso = Math.floor(Date.now() / 90) % 8;
	var kk = 2 * k;   // el círculo, al doble
	var ox = cx - 8 * kk, oy = cy - 26 * k - 16 * kk;
	for (var i = 0; i < 8; i++) {
		var d = (paso - i + 8) % 8;
		ctx.fillStyle = d === 0 ? "#ffffff" : d === 1 ? "#c8c8c8" : d === 2 ? "#8a8a8a" : "#3c3c3c";
		var p = puntos[i];
		ctx.fillRect(ox + p[0] * kk, oy + p[1] * kk, p[2] * kk, p[3] * kk);
	}

	// Texto
	var es = /^es/i.test(navigator.language || "");
	var puntosTxt = ["", ".", "..", "..."][Math.floor(Date.now() / 400) % 4];
	__smmwe_texto(ctx, (es ? "CARGANDO" : "LOADING") + puntosTxt, cx + (puntosTxt.length * 2 * k) / 2, cy - 12 * k, k, "#ffffff");

	// Barra de bloques: marco blanco y relleno amarillo de los botones del juego
	var bloques = 24, bw = 4, sep = 1;
	var anchoBarra = (bloques * (bw + sep) + sep) * k, altoBarra = 8 * k;
	var bx = cx - Math.round(anchoBarra / 2), by = cy + 4 * k;
	ctx.fillStyle = "#ffffff";
	ctx.fillRect(bx + k, by, anchoBarra - 2 * k, altoBarra);
	ctx.fillRect(bx, by + k, anchoBarra, altoBarra - 2 * k);
	ctx.fillStyle = "#000";
	ctx.fillRect(bx + k, by + k, anchoBarra - 2 * k, altoBarra - 2 * k);
	var llenos = total > 0 ? Math.floor(bloques * Math.min(1, actual / total)) : 0;
	for (var b = 0; b < bloques; b++) {
		ctx.fillStyle = b < llenos ? "#f9c300" : "#262626";
		ctx.fillRect(bx + (sep + b * (bw + sep)) * k + k, by + 2 * k, (bw - 1) * k, altoBarra - 4 * k);
	}
	// Porcentaje
	var pct = total > 0 ? Math.floor(100 * Math.min(1, actual / total)) : 0;
	__smmwe_numero(ctx, pct + "%", cx, by + altoBarra + 5 * k, k);
}
var __smmwe_cifras = {
	"0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"], "2": ["111", "001", "111", "100", "111"],
	"3": ["111", "001", "111", "001", "111"], "4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"], "8": ["111", "101", "111", "101", "111"],
	"9": ["111", "101", "111", "001", "111"], "%": ["101", "001", "010", "100", "101"]
};
function __smmwe_numero(ctx, texto, x, y, k) {
	x = Math.round(x - (texto.length * 4 * k) / 2);
	ctx.fillStyle = "#8d8f90";
	for (var i = 0; i < texto.length; i++) {
		var g = __smmwe_cifras[texto[i]];
		if (!g) continue;
		for (var fy = 0; fy < 5; fy++)
			for (var c = 0; c < 3; c++)
				if (g[fy][c] === "1") ctx.fillRect(x + (i * 4 + c) * k, y + fy * k, k, k);
	}
}

// ---------------------------------------------------------------------------------------------
// Abrir enlaces en otra pestaña sin que el navegador lo bloquee como ventana emergente.
// GameMaker procesa los clics en su siguiente fotograma, cuando el navegador ya no lo cuenta como
// un clic del usuario. web_open_url(url) guarda el enlace y lo abre al soltar el botón del ratón
// (o el dedo), que sí es un gesto del usuario.
var __smmwe_enlace = "";
function __smmwe_abrir_pendiente() {
	if (__smmwe_enlace === "") return;
	var url = __smmwe_enlace;
	__smmwe_enlace = "";
	var w = window.open(url, "_blank", "noopener");
	if (w) w.opener = null;
}
window.addEventListener("pointerup", __smmwe_abrir_pendiente, true);
window.addEventListener("click", __smmwe_abrir_pendiente, true);
window.addEventListener("keyup", __smmwe_abrir_pendiente, true);
function web_open_url(url) {
	__smmwe_enlace = String(url);
	return 1;
}

// ---------------------------------------------------------------------------------------------
// file_exists sin tirones. En HTML5, si un archivo no está en el localStorage, GameMaker pregunta al
// servidor con una petición SÍNCRONA si es un archivo incluido en el juego. Hay pantallas que lo
// comprueban en cada fotograma (p. ej. "¿ya has descargado este nivel?"), y eso congelaba el juego
// a cada paso. Aquí se recuerda la respuesta del servidor para cada ruta; lo guardado en el
// localStorage se sigue mirando siempre, así que un archivo recién guardado se detecta al momento.
(function () {
	var original = window.file_exists;
	if (typeof original !== "function") return;
	var servidor = {};
	function enLocalStorage(ruta) {
		try {
			for (var i = 0; i < localStorage.length; i++) {
				var k = localStorage.key(i);
				if (k.length >= ruta.length && k.substring(k.length - ruta.length) === ruta) {
					var antes = k.charAt(k.length - ruta.length - 1);
					if (antes === "." || antes === "/" || k.length === ruta.length) return true;
				}
			}
		} catch (e) { }
		return false;
	}
	window.file_exists = function (ruta) {
		var r = String(ruta);
		if (Object.prototype.hasOwnProperty.call(servidor, r)) {
			if (servidor[r]) return true;
			return enLocalStorage(r);
		}
		var existe = original.apply(this, arguments);
		if (!existe) servidor[r] = false;       // no está ni guardado ni en el servidor: no volver a preguntar
		else if (!enLocalStorage(r)) servidor[r] = true;   // archivo incluido en el juego
		return existe;
	};
})();

// ---------------------------------------------------------------------------------------------
// ¿Se está jugando en un móvil o tableta (pantalla táctil sin ratón)? Activa los controles táctiles.
function web_es_tactil() {
	try {
		var tactil = ("ontouchstart" in window) || (navigator.maxTouchPoints > 0);
		var grueso = window.matchMedia && window.matchMedia("(pointer: coarse)").matches;
		return (tactil && grueso) ? 1 : 0;
	} catch (e) { return 0; }
}

// ---------------------------------------------------------------------------------------------
// Texturas personalizadas (como en SMM:WE 3.5.1): un .zip o varios PNG con nombres
// "spr_nombre_StripN.png" (N = número de imágenes en tira horizontal). Se guardan en IndexedDB
// para que sigan al recargar, y el juego las aplica con sprite_replace.
var __tex_db = null, __tex_cola = [], __tex_estado = "", __tex_urls = [];

function __tex_abrir(cb) {
	if (__tex_db) { cb(__tex_db); return; }
	try {
		var p = indexedDB.open("smmwe_texturas", 1);
		p.onupgradeneeded = function () { p.result.createObjectStore("archivos"); };
		p.onsuccess = function () { __tex_db = p.result; cb(__tex_db); };
		p.onerror = function () { cb(null); };
	} catch (e) { cb(null); }
}

// Nombre de archivo -> {tipo, nombre, imagenes} o null si no sirve.
// tipo "spr": spr_nombre_StripN.png; "snd": snd_nombre.ogg/.mp3 (música y sonidos); "ini": texture_config.ini
function __tex_nombre(ruta) {
	var n = String(ruta).split(/[\\/]/).pop();
	var m = /^((?:spr|bg)_[A-Za-z0-9_]+?)_strip(\d+)\.png$/i.exec(n);
	if (m) return { tipo: "spr", nombre: m[1], imagenes: parseInt(m[2], 10) };
	m = /^(snd_[A-Za-z0-9_]+)\.(ogg|mp3)$/i.exec(n);
	if (m) return { tipo: "snd", nombre: m[1], ext: m[2].toLowerCase() };
	if (/^texture_config\.ini$/i.test(n)) return { tipo: "ini", nombre: "texture_config" };
	return null;
}

// Si varias imágenes van al mismo sprite (p. ej. spr_x_Strip4.png y spr_x_Strip5.png),
// se queda la de más fotogramas. lista: [{nombre, blob}]
function __tex_unicos(lista) {
	var mejor = {}, fuera = [];
	lista.forEach(function (x) {
		var t = __tex_nombre(x.nombre);
		if (!t || t.tipo !== "spr") { fuera.push(x); return; }
		var k = t.nombre.toLowerCase(), m = mejor[k];
		if (!m || t.imagenes > m.t.imagenes) mejor[k] = { x: x, t: t };
	});
	return fuera.concat(Object.keys(mejor).map(function (k) { return mejor[k].x; }));
}

// Sonidos del pack: el motor descarga cada sonido con XMLHttpRequest ("html5game/snd_x.ogg");
// si el pack trae ese sonido, se descarga el del pack.
var __tex_sonidos = {};
(function () {
	var abrir = XMLHttpRequest.prototype.open;
	XMLHttpRequest.prototype.open = function (metodo, url) {
		try {
			var m = /(snd_[A-Za-z0-9_]+)\.(ogg|mp3)(\?|$)/i.exec(String(url));
			if (m && __tex_sonidos[m[1]]) arguments[1] = __tex_sonidos[m[1]];
		} catch (e) {}
		return abrir.apply(this, arguments);
	};
})();

// texture_config.ini. [Texts] Clave="r,g,b" -> colores; el resto de secciones ([Hitbox], [obj_...])
// se guardan como texto para que el juego las lea (scr_texturas).
var __tex_colores = {}, __tex_ini = {}, __tex_ini_ver = 0;
function __tex_leer_ini(texto) {
	var sec = "";
	texto.split(/\r?\n/).forEach(function (l) {
		var s = /^\s*\[\s*([^\]]+?)\s*\]/.exec(l);
		if (s) { sec = s[1].toLowerCase(); return; }
		var m = /^\s*([A-Za-z0-9_]+)\s*=\s*"?\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*"?\s*(?:[;#].*)?$/.exec(l);
		if (m && (sec === "texts" || sec === "")) __tex_colores[m[1]] = (+m[2] & 255) | ((+m[3] & 255) << 8) | ((+m[4] & 255) << 16);
		var kv = /^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$/.exec(l);
		if (kv && sec) {
			var v = kv[2].replace(/\s*[;#].*$/, "").replace(/^"(.*)"$/, "$1").trim();
			(__tex_ini[sec] = __tex_ini[sec] || {})[kv[1].toLowerCase()] = v;
		}
	});
	__tex_ini_ver++;
}
function web_texturas_color(clave) {
	return Object.prototype.hasOwnProperty.call(__tex_colores, clave) ? __tex_colores[clave] : -1;
}
// Valor de texture_config.ini ("" si no está)
function web_texturas_ini(seccion, clave) {
	var s = __tex_ini[String(seccion).toLowerCase()];
	var v = s && s[String(clave).toLowerCase()];
	return v == null ? "" : String(v);
}
// Secciones de objetos (obj_...) separadas por saltos de línea
function web_texturas_ini_objetos() {
	return Object.keys(__tex_ini).filter(function (k) { return /^obj_/.test(k); }).join("\n");
}
// Cambia cada vez que se lee o se borra el ini
function web_texturas_ini_version() { return __tex_ini_ver; }

function __tex_encolar(ruta, blob) {
	var t = __tex_nombre(ruta);
	if (!t) return;
	if (t.tipo === "ini") { blob.text().then(__tex_leer_ini); __tex_urls.push(""); return; }
	if (t.tipo === "snd") {
		var url = URL.createObjectURL(blob);
		__tex_urls.push(url);
		__tex_sonidos[t.nombre] = url;
		return;
	}
	// Las imágenes van como "data:": el motor antepone "html5game/" a cualquier otra dirección (blob: incluida)
	__tex_urls.push("");
	var lector = new FileReader();
	lector.onload = function () { __tex_cola.push(t.nombre + "\n" + t.imagenes + "\n" + lector.result); };
	lector.readAsDataURL(blob);
}

// Al arrancar: carga las texturas guardadas
__tex_abrir(function (db) {
	if (!db) return;
	try {
		var tx = db.transaction("archivos", "readonly"), st = tx.objectStore("archivos");
		var c = st.openCursor(), guardadas = [];
		c.onsuccess = function () {
			var cur = c.result;
			if (!cur) {
				__tex_unicos(guardadas).forEach(function (x) { __tex_encolar(x.nombre, x.blob); });
				return;
			}
			guardadas.push({ nombre: cur.key, blob: cur.value });
			cur.continue();
		};
	} catch (e) {}
});

// Lee un .zip (sin librerías: directorio central + DecompressionStream para "deflate")
function __tex_zip(buf) {
	var v = new DataView(buf), u8 = new Uint8Array(buf), fin = -1;
	for (var i = buf.byteLength - 22; i >= Math.max(0, buf.byteLength - 65557); i--)
		if (v.getUint32(i, true) === 0x06054b50) { fin = i; break; }
	if (fin < 0) return Promise.reject("zip");
	var total = v.getUint16(fin + 10, true), pos = v.getUint32(fin + 16, true), tareas = [];
	for (var k = 0; k < total; k++) {
		if (v.getUint32(pos, true) !== 0x02014b50) break;
		var metodo = v.getUint16(pos + 10, true), tam = v.getUint32(pos + 20, true);
		var ln = v.getUint16(pos + 28, true), le = v.getUint16(pos + 30, true), lc = v.getUint16(pos + 32, true);
		var local = v.getUint32(pos + 42, true);
		var nombre = new TextDecoder().decode(u8.subarray(pos + 46, pos + 46 + ln));
		pos += 46 + ln + le + lc;
		if (!__tex_nombre(nombre)) continue;
		var ini = local + 30 + v.getUint16(local + 26, true) + v.getUint16(local + 28, true);
		var datos = u8.slice(ini, ini + tam);
		(function (nombre, metodo, datos) {
			var p;
			var tipo = /\.png$/i.test(nombre) ? "image/png" : /\.mp3$/i.test(nombre) ? "audio/mpeg" : /\.ogg$/i.test(nombre) ? "audio/ogg" : "text/plain";
			if (metodo === 0) p = Promise.resolve(new Blob([datos], { type: tipo }));
			else if (metodo === 8 && typeof DecompressionStream === "function")
				p = new Response(new Blob([datos]).stream().pipeThrough(new DecompressionStream("deflate-raw"))).blob()
					.then(function (b) { return new Blob([b], { type: tipo }); });
			else return;
			tareas.push(p.then(function (b) { return { nombre: nombre, blob: b }; }, function () { return null; }));
		})(nombre, metodo, datos);
	}
	return Promise.all(tareas);
}

// Abre el selector. web_texturas_estado(): "" esperando, "\u0001" cancelado, "ok N" o "error"
function web_texturas_elegir() {
	__tex_estado = "";
	var entrada = document.createElement("input");
	entrada.type = "file";
	entrada.accept = ".zip,.png,.ogg,.mp3,.ini";
	entrada.multiple = true;
	entrada.style.display = "none";
	entrada.onchange = function () {
		var archivos = Array.prototype.slice.call(entrada.files || []);
		if (!archivos.length) { __tex_estado = "\u0001"; return; }
		__tex_estado = "\u0002";   // leyendo
		var lista = archivos.map(function (a) {
			if (/\.zip$/i.test(a.name)) return a.arrayBuffer().then(__tex_zip);
			return Promise.resolve(__tex_nombre(a.name) ? [{ nombre: a.name, blob: a }] : []);
		});
		Promise.all(lista).then(function (grupos) {
			var todo = __tex_unicos([].concat.apply([], grupos).filter(function (x) { return x; }));
			if (!todo.length) { __tex_estado = "ok 0"; return; }
			__tex_abrir(function (db) {
				if (db) {
					try {
						var st = db.transaction("archivos", "readwrite").objectStore("archivos");
						// Quita lo guardado antes para los mismos sprites con otro número de fotogramas
					var nuevos = {}, claves = {};
					todo.forEach(function (x) {
						var t = __tex_nombre(x.nombre), k = x.nombre.split(/[\\/]/).pop();
						claves[k] = 1;
						if (t && t.tipo === "spr") nuevos[t.nombre.toLowerCase()] = 1;
					});
					var c0 = st.openCursor();
					c0.onsuccess = function () {
						var cur = c0.result;
						if (!cur) {
							todo.forEach(function (x) { st.put(x.blob, x.nombre.split(/[\\/]/).pop()); });
							return;
						}
						var t = __tex_nombre(cur.key);
						if (t && t.tipo === "spr" && nuevos[t.nombre.toLowerCase()] && !claves[cur.key]) cur.delete();
						cur.continue();
					};
					} catch (e) {}
				}
				todo.forEach(function (x) { __tex_encolar(x.nombre, x.blob); });
				__tex_estado = "ok " + todo.length;
			});
		}, function () { __tex_estado = "error"; });
	};
	window.addEventListener("focus", function alVolver() {
		window.removeEventListener("focus", alVolver);
		setTimeout(function () { if (__tex_estado === "" && !(entrada.files && entrada.files.length)) __tex_estado = "\u0001"; }, 1500);
	});
	document.body.appendChild(entrada);
	entrada.click();
	setTimeout(function () { entrada.remove(); }, 60000);
	return 1;
}

function web_texturas_estado() {
	var r = __tex_estado;
	if (r !== "" && r !== "\u0002") __tex_estado = "";
	return r === "\u0002" ? "" : r;
}

// Siguiente textura por aplicar: "nombre\nimagenes\nurl", o "" si no hay
function web_texturas_siguiente() {
	return __tex_cola.length ? __tex_cola.shift() : "";
}

// Borra las texturas guardadas. Devuelve cuántas había.
function web_texturas_borrar() {
	var n = __tex_urls.length;
	__tex_cola = []; __tex_sonidos = {}; __tex_colores = {}; __tex_ini = {}; __tex_ini_ver++;
	__tex_abrir(function (db) { if (db) try { db.transaction("archivos", "readwrite").objectStore("archivos").clear(); } catch (e) {} });
	return n;
}

function web_recargar() { setTimeout(function () { location.reload(); }, 300); return 1; }

// ---- Multijugador local ----
// El código del juego usa "obj_mario.algo", que en HTML5 pasa por yyInst(self, other, obj_mario) y da
// el primer Mario. Con varios jugadores se cambia por el Mario del contexto, que decide el script GML
// mj_cual (scr_multijugador).
var __mj_obj = -1, __mj_on = false, __mj_orig = null, __mj_dentro = false;
function __mj_es_inst(v) { return v !== null && typeof v === "object" && typeof v.x === "number"; }
function web_mj_instalar(obj) {
	__mj_obj = obj;
	if (typeof yyInst !== "function" || yyInst.__mj === true) return 1;
	__mj_orig = yyInst;
	var envuelta = function (a, b, c) {
		if (__mj_on && !__mj_dentro && typeof gml_Script_mj_cual === "function") {
			var n = -1;
			if (typeof c === "number") n = c;
			else if (c !== null && typeof c === "object" && !__mj_es_inst(c)) { try { n = yyGetInt32(c); } catch (e) { n = -1; } }
			if (n === __mj_obj) {
				var r = null;
				__mj_dentro = true;
				try { r = gml_Script_mj_cual(a, b, false); } catch (e) { r = null; } finally { __mj_dentro = false; }
				if (__mj_es_inst(r)) return r;
				if (r !== null && r !== undefined) {
					try {
						var rn = (typeof r === "number") ? r : yyGetInt32(r);
						if (rn >= 100000) { var i = __mj_orig(a, b, r); if (__mj_es_inst(i)) return i; }
					} catch (e) { }
				}
			}
		}
		return __mj_orig(a, b, c);
	};
	envuelta.__mj = true;
	yyInst = envuelta;
	return 1;
}
function web_mj_activo(v) { __mj_on = (v >= 0.5); return 1; }
