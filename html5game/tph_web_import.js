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
// ¿La última pulsación ha sido con el dedo? (portátiles y tabletas con ratón: así también sale el teclado de la pantalla)
var __dedo = 0;
if (typeof window !== "undefined") window.addEventListener("pointerdown", function (e) { __dedo = (e.pointerType === "touch") ? 1 : 0; }, true);
function web_toco_dedo() { return __dedo; }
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

// Tu personaje (Niveles Mundiales → Maker): un pack con las imágenes de Mario, Luigi, Toad o Toadette que solo
// cambia a tu jugador. Va aparte de las texturas de los Ajustes y se guarda en este navegador.
var __pj_db = null, __pj_cola = [], __pj_estado = "", __pj_n = [0, 0, 0, 0], __pj_vistas = {};
function __pj_abrir(cb) {
	if (__pj_db) { cb(__pj_db); return; }
	try {
		var p = indexedDB.open("smmwe_personaje", 1);
		p.onupgradeneeded = function () { p.result.createObjectStore("archivos"); };
		p.onsuccess = function () { __pj_db = p.result; cb(__pj_db); };
		p.onerror = function () { cb(null); };
	} catch (e) { cb(null); }
}
// 0 Mario, 1 Luigi, 2 Toad, 3 Toadette o -1 si el sprite no es de un jugador
function __pj_cual(nombre) {
	if (/^spr_(cursor|flag|nm|menu|toast|icon)_/i.test(nombre)) return -1;
	var m = /^spr_(?:(?:SMB|SMB2|SMB3|SMW|NSMBU)_)?(mario|luigi|toadette|toad)_/i.exec(nombre);
	return m ? ["mario", "luigi", "toad", "toadette"].indexOf(m[1].toLowerCase()) : -1;
}
function __pj_filtrar(lista) {
	return __tex_unicos(lista.filter(function (x) {
		var t = x && __tex_nombre(x.nombre);
		return t && t.tipo === "spr" && __pj_cual(t.nombre) >= 0;
	}));
}
// Con qué imagen se le enseña en los menús: la de estar quieto, mejor la grande
function __pj_puntos(nombre) {
	var i = [/^spr_SMB_[a-z]+_big_idle$/i, /^spr_SMB3_[a-z]+_big_idle$/i, /^spr_(mario|luigi|toad|toadette)_big_idle$/i, /^spr_NSMBU_[a-z]+_big_idle$/i, /_big_idle$/i, /_small_idle$/i, /_idle$/i, /_big_walk$/i, /_walk$/i]
		.findIndex(function (r) { return r.test(nombre); });
	return i < 0 ? 99 : i;
}
function __pj_poner(todo) {
	__pj_n = [0, 0, 0, 0]; __pj_vistas = {};
	var mejor = [null, null, null, null];
	todo.forEach(function (x) {
		var t = __tex_nombre(x.nombre), k = __pj_cual(t.nombre), q = __pj_puntos(t.nombre);
		__pj_n[k]++;
		if (!mejor[k] || q < mejor[k].q) mejor[k] = { q: q, t: t, blob: x.blob };
	});
	// Lo que ocupa de verdad el dibujo dentro de su primer fotograma
	return Promise.all(mejor.map(function (m, k) {
		if (!m) return null;
		return createImageBitmap(m.blob).then(function (im) {
			var w = Math.max(1, Math.floor(im.width / m.t.imagenes)), h = im.height;
			var cv = document.createElement("canvas"); cv.width = w; cv.height = h;
			var cx = cv.getContext("2d"); cx.drawImage(im, 0, 0);
			var d = cx.getImageData(0, 0, w, h).data, l = w, t = h, r = -1, b = -1;
			for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) if (d[(y * w + x) * 4 + 3] > 20) {
				if (x < l) l = x; if (x > r) r = x; if (y < t) t = y; if (y > b) b = y;
			}
			if (r >= 0) __pj_vistas[k] = [m.t.nombre, l, t, r - l + 1, b - t + 1].join(",");
		}, function () { });
	})).then(function () {
		return Promise.all(todo.map(function (x) {
			return new Promise(function (listo) {
				var t = __tex_nombre(x.nombre), lector = new FileReader();
				lector.onload = function () { __pj_cola.push(t.nombre + "\n" + t.imagenes + "\n" + lector.result); listo(); };
				lector.onerror = listo;
				lector.readAsDataURL(x.blob);
			});
		}));
	});
}
// Al arrancar: el que estuviera guardado
__pj_abrir(function (db) {
	if (!db) return;
	try {
		var c = db.transaction("archivos", "readonly").objectStore("archivos").openCursor(), hay = [];
		c.onsuccess = function () {
			var cur = c.result;
			if (!cur) { if (hay.length) __pj_poner(__pj_filtrar(hay)); return; }
			hay.push({ nombre: cur.key, blob: cur.value });
			cur.continue();
		};
	} catch (e) { }
});
// Abre el selector. web_pj_estado(): "" nada, "\u0001" cancelado, "ok N" (0: no trae ningún personaje) o "error"
function web_pj_elegir() {
	__pj_estado = "";
	var entrada = document.createElement("input");
	entrada.type = "file";
	entrada.accept = ".zip";
	entrada.multiple = true;
	entrada.style.display = "none";
	entrada.onchange = function () {
		Promise.all(Array.prototype.slice.call(entrada.files || []).map(function (a) {
			if (/\.zip$/i.test(a.name)) return a.arrayBuffer().then(__tex_zip);
			return [{ nombre: a.name, blob: a }];
		})).then(function (grupos) {
			var todo = __pj_filtrar([].concat.apply([], grupos));
			if (!todo.length) { __pj_estado = "ok 0"; return; }
			__pj_cola = [];
			__pj_abrir(function (db) {
				if (!db) return;
				try {
					var st = db.transaction("archivos", "readwrite").objectStore("archivos");
					st.clear();
					todo.forEach(function (x) { st.put(x.blob, x.nombre.split(/[\\/]/).pop()); });
				} catch (e) { }
			});
			return __pj_poner(todo).then(function () { __pj_estado = "ok " + todo.length; });
		}).catch(function () { __pj_estado = "error"; });
		entrada.remove();
	};
	document.body.appendChild(entrada);
	entrada.click();
	setTimeout(function () { entrada.remove(); }, 60000);
	return 1;
}
function web_pj_estado() { var r = __pj_estado; __pj_estado = ""; return r; }
function web_pj_siguiente() { return __pj_cola.length ? __pj_cola.shift() : ""; }
// Cuántas imágenes trae de cada uno: "mario,luigi,toad,toadette"
function web_mii_base() { return window.MII_URL || ""; }
function web_pj_cuantos() { return __pj_n.join(","); }
// "sprite,x,y,ancho,alto" del dibujo para los menús, o ""
function web_pj_vista(k) { return __pj_vistas[k] || ""; }
function web_pj_borrar() {
	__pj_cola = []; __pj_n = [0, 0, 0, 0]; __pj_vistas = {};
	__pj_abrir(function (db) { if (db) try { db.transaction("archivos", "readwrite").objectStore("archivos").clear(); } catch (e) { } });
	return 1;
}

// Con la pestaña quieta mucho rato el navegador puede quitarle la gráfica al juego: el lienzo se queda en blanco y ya no
// vuelve. Al mirar otra vez la página, el juego guarda lo que hay (scr_web: grafica_paso), se recarga y vuelve al mismo sitio.
var __gl_perdida = false;
document.addEventListener("webglcontextlost", function (e) {
	if (!e.target || e.target.id !== "canvas") return;
	e.preventDefault();
	__gl_perdida = true;
	e.target.style.visibility = "hidden";
	document.body.style.background = "#000";
	var ver = function () {   // si el juego no contesta, se recarga igual
		if (document.hidden) return;
		document.removeEventListener("visibilitychange", ver);
		setTimeout(function () { location.reload(); }, 5000);
	};
	document.addEventListener("visibilitychange", ver);
	ver();
}, true);
function web_grafica_perdida() { return __gl_perdida && !document.hidden ? 1 : 0; }
function web_volver_poner(t) {
	try { sessionStorage.setItem("smmwe_volver", t); } catch (e) { }
	location.reload();
	return 1;
}
function web_volver_leer() {
	try { var t = sessionStorage.getItem("smmwe_volver") || ""; sessionStorage.removeItem("smmwe_volver"); return t; } catch (e) { return ""; }
}

function web_recargar() { setTimeout(function () { location.reload(); }, 300); return 1; }

// ---- Multijugador local ----
// El código del juego usa "obj_mario.algo", que en HTML5 pasa por yyInst(self, other, obj_mario) y da
// el primer Mario. Con varios jugadores se cambia por el Mario del contexto, que decide el script GML
// mj_cual (scr_multijugador).
var __mj_obj = -1, __mj_on = false, __mj_orig = null, __mj_dentro = false;
function __mj_es_inst(v) { return v !== null && typeof v === "object" && typeof v.x === "number"; }
function web_mj_instalar(obj) {
	// Llega como referencia de recurso ({type, value}), no como número: si no se convierte, la
	// comparación de abajo nunca coincide y "obj_mario.algo" siempre daba el primer Mario
	var n = obj;
	if (typeof n !== "number") { try { n = yyGetInt32(obj); } catch (e) { n = (obj && typeof obj.value === "number") ? obj.value : -1; } }
	__mj_obj = n;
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

// ======================= MULTIJUGADOR EN RED (1.2.0) =======================
// Conexión con el servidor de salas (online-server/src/salas.js) y "lockstep": cada navegador
// simula el nivel entero con los botones de todos. Aquí se guardan los botones de cada fotograma,
// se mandan a los demás (directamente por WebRTC; si no se puede, por el servidor) y se para el
// bucle del juego mientras falten los botones de alguien para el fotograma que toca.
var __mp = {
	ws: null, estado: 0, cola: [], url: "",
	yo: -1, peers: {},            // slot -> {pc, dc, abierto, rtt}
	activo: false, esperaGo: false, slots: [], retraso: 4,
	f: 0, buf: {}, fuera: {}, parado: 0, sumas: {}, desync: 0,
	rttServ: 0, gate: false, tiempoOrig: null,
	ult: {}                       // slot -> último fotograma de botones recibido de ese jugador
};
var __MP_ICE = [{ urls: "stun:stun.cloudflare.com:3478" }, { urls: "stun:stun.l.google.com:19302" }];

function __mp_txServidor(m) {
	if (__mp.ws && __mp.ws.readyState === 1) __mp.ws.send(typeof m === "string" ? m : JSON.stringify(m));
}

function web_mp_conectar(url) {
	try { if (__mp.ws) __mp.ws.close(); } catch (e) { }
	// Para probar con el servidor local (wrangler dev): window.MP_URL = "ws://127.0.0.1:8799/api/mp"
	__mp.url = window.MP_URL || String(url); __mp.estado = 1; __mp.cola = [];
	var ws;
	try { ws = new WebSocket(__mp.url); } catch (e) { __mp.estado = 0; return 0; }
	__mp.ws = ws;
	ws.onopen = function () { if (__mp.ws === ws) __mp.estado = 2; };
	ws.onclose = function () {
		if (__mp.ws !== ws) return;
		__mp.estado = 0; __mp.cola.push('{"t":"desconectado"}');
		__mp_cerrarPeers();
	};
	ws.onmessage = function (e) { if (__mp.ws === ws) __mp_deServidor(e.data); };
	clearInterval(__mp.pingT);
	__mp.pingT = setInterval(function () {
		__mp_txServidor({ t: "ping", c: performance.now() });
		for (var s in __mp.peers) { var p = __mp.peers[s]; if (p.abierto) try { p.dc.send('{"t":"p","c":' + performance.now() + '}'); } catch (e) { } }
	}, 1000);
	return 1;
}
function web_mp_estado() { return __mp.estado; }
function web_mp_enviar(txt) { __mp_txServidor(String(txt)); return 1; }
function web_mp_recibir() { return __mp.cola.length ? __mp.cola.shift() : ""; }
function web_mp_cerrar() {
	web_mp_terminar(); __mp_cerrarPeers();
	try { if (__mp.ws) __mp.ws.close(); } catch (e) { }
	__mp.ws = null; __mp.estado = 0; __mp.cola = []; clearInterval(__mp.pingT);
	return 1;
}
// Retraso de los controles (en fotogramas) según el ping: el anfitrión lo manda al empezar
function web_mp_retraso() {
	var rtt = 0, directos = 0;
	for (var s in __mp.peers) if (__mp.peers[s].abierto) { directos++; rtt = Math.max(rtt, __mp.peers[s].rtt || 0); }
	var total = 0; for (var s2 in __mp.peers) total++;
	if (directos < total) rtt = Math.max(rtt, __mp.rttServ * 2);   // por el servidor: ida y vuelta doble
	return Math.max(3, Math.min(10, Math.ceil(rtt / 2 / 16.7) + 2));
}
function web_mp_ping() {
	var rtt = __mp.rttServ || 0;
	for (var s in __mp.peers) if (__mp.peers[s].abierto) rtt = Math.max(rtt, __mp.peers[s].rtt || 0);
	return Math.round(rtt);
}
function web_mp_directos() { var n = 0; for (var s in __mp.peers) if (__mp.peers[s].abierto) n++; return n; }

function __mp_deServidor(txt) {
	var m; try { m = JSON.parse(txt); } catch (e) { return; }
	switch (m.t) {
		case "pong": __mp.rttServ = performance.now() - m.c; return;
		case "in": __mp_guardar(m); return;
		case "senal": __mp_senal(m.de, m.d); return;
		case "go": __mp.esperaGo = false; break;
		case "sale": __mp.fuera[m.s !== undefined ? m.s : m.slot] = m.f; break;
		case "sala": __mp.yo = m.yo; __mp_peersSala(m.jugadores); break;
	}
	__mp.cola.push(txt);
}

// ---------- WebRTC: una conexión directa con cada jugador de la sala ----------
function __mp_cerrarPeers() {
	for (var s in __mp.peers) { try { __mp.peers[s].pc.close(); } catch (e) { } }
	__mp.peers = {};
}
function __mp_peersSala(jug) {
	var hay = {};
	for (var i = 0; i < jug.length; i++) if (jug[i] && i !== __mp.yo) hay[i] = 1;
	for (var s in __mp.peers) if (!hay[s]) { try { __mp.peers[s].pc.close(); } catch (e) { } delete __mp.peers[s]; }
	for (var s2 in hay) if (!__mp.peers[s2]) __mp_nuevoPeer(+s2, __mp.yo < +s2);
}
function __mp_nuevoPeer(slot, llamo) {
	if (typeof RTCPeerConnection === "undefined") return;
	var pc = new RTCPeerConnection({ iceServers: __MP_ICE });
	var p = { pc: pc, dc: null, abierto: false, rtt: 0 };
	__mp.peers[slot] = p;
	pc.onicecandidate = function (e) { if (e.candidate) __mp_txServidor({ t: "senal", a: slot, d: { c: e.candidate } }); };
	var usarDc = function (dc) {
		p.dc = dc;
		dc.onopen = function () { p.abierto = true; };
		dc.onclose = function () { p.abierto = false; };
		dc.onmessage = function (e) {
			var m; try { m = JSON.parse(e.data); } catch (er) { return; }
			if (m.t === "in") { m.s = slot; __mp_guardar(m); }
			else if (m.t === "p") { try { dc.send('{"t":"q","c":' + m.c + '}'); } catch (er) { } }
			else if (m.t === "q") p.rtt = performance.now() - m.c;
			else if (m.t === "suma") __mp_compararSuma(slot, m.f, m.v);
		};
	};
	if (llamo) {
		// Sin reenvíos ni orden: cada paquete lleva los últimos fotogramas, así que perder uno no importa
		usarDc(pc.createDataChannel("in", { ordered: false, maxRetransmits: 0 }));
		pc.createOffer().then(function (o) { return pc.setLocalDescription(o); })
			.then(function () { __mp_txServidor({ t: "senal", a: slot, d: { sdp: pc.localDescription } }); })
			.catch(function () { });
	} else pc.ondatachannel = function (e) { usarDc(e.channel); };
}
function __mp_senal(de, d) {
	if (!d) return;
	var p = __mp.peers[de];
	if (!p) { if (d.sdp && d.sdp.type === "offer") { __mp_nuevoPeer(de, false); p = __mp.peers[de]; } if (!p) return; }
	var pc = p.pc;
	if (d.sdp) {
		pc.setRemoteDescription(d.sdp).then(function () {
			if (d.sdp.type === "offer")
				return pc.createAnswer().then(function (a) { return pc.setLocalDescription(a); })
					.then(function () { __mp_txServidor({ t: "senal", a: de, d: { sdp: pc.localDescription } }); });
		}).catch(function () { });
	} else if (d.c) pc.addIceCandidate(d.c).catch(function () { });
}

// ---------- Lockstep ----------
function __mp_guardar(m) {
	var s = m.s; if (s === undefined || !m.b) return;
	var b = __mp.buf[s] || (__mp.buf[s] = {});
	if (__mp.ult[s] === undefined || m.f > __mp.ult[s]) __mp.ult[s] = m.f;
	var f0 = m.f - (m.b.length - 1);
	for (var k = 0; k < m.b.length; k++) { var f = f0 + k; if (f >= __mp.f && b[f] === undefined) b[f] = m.b[k]; }
}
function __mp_tiene(s, f) {
	if (__mp.fuera[s] !== undefined && f > __mp.fuera[s]) return true;
	return __mp.buf[s] && __mp.buf[s][f] !== undefined;
}
function __mp_listo() {
	if (!__mp.activo) return true;
	if (__mp.esperaGo) return false;
	for (var i = 0; i < __mp.slots.length; i++) if (!__mp_tiene(__mp.slots[i], __mp.f)) {
		// Uno que se ha ido y cuyos últimos botones no llegaron: se rellenan con "nada pulsado"
		// TODOS los que falten hasta que se fue (antes se esperaban 3 s por cada fotograma: tirón enorme)
		var s = __mp.slots[i];
		if (__mp.fuera[s] !== undefined && __mp.parado && performance.now() - __mp.parado > 1500) {
			var bs = __mp.buf[s] || (__mp.buf[s] = {});
			for (var ff = __mp.f; ff <= __mp.fuera[s]; ff++) if (bs[ff] === undefined) bs[ff] = 0;
			bs[__mp.f] = bs[__mp.f] || 0;
			continue;
		}
		if (!__mp.parado) __mp.parado = performance.now();
		return false;
	}
	__mp.parado = 0;
	return true;
}
// Para el bucle del motor (window._JE3 lanza cada paso del juego) mientras falten botones
var __mp_bucle = false, __mp_sig = null, __mp_worker = null, __mp_wcola = [];
function __mp_ponerGate() {
	if (__mp.gate || typeof window._JE3 !== "function") return;
	var raf = window._JE3;
	window._JE3 = function (cb) {
		// Dentro de __mp_correr: el siguiente paso lo lanza ese bucle
		if (__mp_bucle) { __mp_sig = cb; return 0; }
		// Con la pestaña oculta el navegador no llama a requestAnimationFrame (y frena setTimeout a una
		// vez por segundo): en red se sigue con un temporizador de un Worker, que no se frena
		// Y si la pestaña está tapada sin contar como oculta (otra pestaña delante, ventana minimizada
		// en algunos navegadores) requestAnimationFrame tampoco llega: en red, lo que llegue antes
		var hecho = false;
		var paso = function (ts) {
			if (hecho) return;
			hecho = true;
			if (__mp_listo()) __mp_correr(cb, ts);
			else window._JE3(cb);
		};
		if (__mp.activo && document.hidden) return __mp_tic(paso);
		var id = raf(paso);
		if (__mp.activo) setTimeout(function () { paso(performance.now()); }, 30);
		return id;
	};
	__mp.gate = true;
}
function __mp_tic(fn) {
	if (__mp_worker === null) {
		try {
			var url = URL.createObjectURL(new Blob(["setInterval(function(){postMessage(0)},16)"], { type: "text/javascript" }));
			__mp_worker = new Worker(url);
			__mp_worker.onmessage = function () {
				var q = __mp_wcola; __mp_wcola = [];
				for (var i = 0; i < q.length; i++) q[i](performance.now());
			};
		} catch (e) { __mp_worker = false; }
	}
	if (!__mp_worker) return setTimeout(function () { fn(performance.now()); }, 16);
	__mp_wcola.push(fn);
	return 0;
}
// Cuántos fotogramas va este navegador por detrás del más adelantado de los demás (que le esperan)
function __mp_atraso() {
	var max = -1;
	for (var i = 0; i < __mp.slots.length; i++) {
		var s = __mp.slots[i];
		if (s === __mp.yo || __mp.fuera[s] !== undefined || __mp.ult[s] === undefined) continue;
		max = Math.max(max, __mp.ult[s] - __mp.retraso);
	}
	return max < 0 ? 0 : max - __mp.f;
}
// Un paso del juego. Si este navegador va por detrás (va lento y los demás le esperan), antes se dan
// unos cuantos pasos sin dibujar hasta ponerse al día: así el que va lento no frena a los demás
function __mp_correr(cb, ts) {
	if (!__mp.activo || __mp.esperaGo || typeof _BE3 !== "number" || typeof draw_enable_drawevent !== "function") { cb(ts); return; }
	var t0 = performance.now(), n = 0, c = cb, pend = null, oculto = document.hidden;
	__mp_bucle = true;
	try {
		while (c) {
			var atraso = __mp_atraso();
			var mas = n < 12 && atraso > 1 && performance.now() - t0 < 30;
			__mp_sig = null;
			// Con la pestaña oculta no se dibuja nada (no se ve)
			draw_enable_drawevent(!mas && !oculto);
			// _BE3 = 0: el motor pide el siguiente paso ya, por aquí, en vez de con su propio setTimeout
			// (que con la pestaña oculta el navegador frena a uno por segundo)
			if (mas || oculto || atraso > 0) _BE3 = 0;
			c(performance.now());
			n++;
			var sig = __mp_sig; __mp_sig = null;
			c = null;
			if (!sig) break;                                  // el motor lo programó por su cuenta
			if (!mas || !__mp_listo()) { pend = sig; break; }
			c = sig;
		}
	} finally {
		draw_enable_drawevent(true);
		__mp_bucle = false;
	}
	if (pend) window._JE3(pend);
}
// El reloj del juego (current_time) pasa a contar fotogramas: igual en todos los navegadores
function __mp_ponerReloj() {
	if (__mp.tiempoOrig || typeof g_pBuiltIn === "undefined") return;
	__mp.tiempoOrig = g_pBuiltIn.get_current_time;
	g_pBuiltIn.get_current_time = function () {
		return __mp.activo ? 1000000 + Math.floor(__mp.f * 1000 / 60) : __mp.tiempoOrig.apply(this, arguments);
	};
}

// yo: mi slot; slots: "0,1,3"; retraso: fotogramas de retraso de los controles
function web_mp_empezar(yo, slots, retraso) {
	__mp.yo = yo | 0;
	__mp.slots = String(slots).split(",").filter(function (x) { return x !== ""; }).map(Number);
	__mp.retraso = Math.max(2, retraso | 0);
	__mp.f = 0; __mp.buf = {}; __mp.fuera = {}; __mp.sumas = {}; __mp.desync = 0; __mp.parado = 0; __mp.ult = {};
	// Los primeros fotogramas (antes de que llegue nada) son "nada pulsado" para todos
	for (var i = 0; i < __mp.slots.length; i++) {
		var b = __mp.buf[__mp.slots[i]] = {};
		for (var f = 0; f < __mp.retraso; f++) b[f] = 0;
	}
	// Hasta que empiece el nivel (web_mp_esperar_go) no se para nada: el fotograma no avanza
	__mp.activo = true; __mp.esperaGo = false;
	__mp_ponerGate(); __mp_ponerReloj();
	return 1;
}
// Al reiniciar el nivel (todos muertos) se vuelve a esperar a que todos estén listos
function web_mp_esperar_go() { __mp.esperaGo = true; return 1; }
function web_mp_terminar() { __mp.activo = false; __mp.esperaGo = false; return 1; }
function web_mp_activo() { return __mp.activo ? 1 : 0; }
function web_mp_frame() { return __mp.f; }
function web_mp_avanzar() {
	__mp.f++;
	var lim = __mp.f - 240;
	for (var s in __mp.buf) for (var f in __mp.buf[s]) if (+f < lim) delete __mp.buf[s][f];
	return __mp.f;
}
// Botones de este navegador: cuentan para el fotograma actual + retraso
function web_mp_local(bits) {
	var s = __mp.yo, f = __mp.f + __mp.retraso;
	var b = __mp.buf[s] || (__mp.buf[s] = {});
	b[f] = bits | 0;
	var lista = [];
	for (var k = f - 7; k <= f; k++) lista.push(b[k] !== undefined ? b[k] : 0);
	var txt = JSON.stringify({ t: "in", f: f, b: lista });
	var todos = true;
	for (var p in __mp.peers) {
		var pe = __mp.peers[p];
		if (pe.abierto) { try { pe.dc.send(txt); } catch (e) { todos = false; } } else todos = false;
	}
	if (!todos) __mp_txServidor(txt);
	else if (f % 30 === 0) __mp_txServidor({ t: "ult", f: f });
	return 1;
}
// Botones del jugador "slot" en el fotograma f (-1 = ese jugador se ha ido)
function web_mp_bits(slot, f) {
	if (__mp.fuera[slot] !== undefined && f > __mp.fuera[slot]) return -1;
	var b = __mp.buf[slot];
	return (b && b[f] !== undefined) ? b[f] : 0;
}
// Comprobación de desincronización: cada navegador manda una suma del estado cada cierto tiempo
function web_mp_suma(f, v) {
	(__mp.sumas[f] || (__mp.sumas[f] = {}))[__mp.yo] = v;
	var txt = JSON.stringify({ t: "suma", f: f, v: v });
	for (var p in __mp.peers) if (__mp.peers[p].abierto) try { __mp.peers[p].dc.send(txt); } catch (e) { }
	__mp_compararSuma(__mp.yo, f, v);
	return __mp.desync;
}
function __mp_compararSuma(s, f, v) {
	var o = __mp.sumas[f] || (__mp.sumas[f] = {});
	o[s] = v;
	var mia = o[__mp.yo];
	if (mia === undefined) return;
	for (var k in o) if (o[k] !== mia) { __mp.desync++; console.warn("[mp] desincronizado en el fotograma " + f, JSON.stringify(o)); delete __mp.sumas[f]; return; }
}

// HMAC-SHA1 (en hexadecimal) de dos textos en UTF-8. Sustituye a buffer_sha1 del motor HTML5, que con
// niveles grandes da un resultado equivocado o revienta la pila ("Maximum call stack size exceeded")
// y deja el juego congelado al cargar el nivel.
function __sha1_bytes(m) {
	var n = m.length, total = ((n + 8) >> 6) + 1, w = new Int32Array(total * 16);
	for (var i = 0; i < n; i++) w[i >> 2] |= m[i] << (24 - (i & 3) * 8);
	w[n >> 2] |= 0x80 << (24 - (n & 3) * 8);
	w[total * 16 - 1] = n * 8;
	w[total * 16 - 2] = Math.floor(n / 0x20000000);
	var h0 = 0x67452301, h1 = 0xEFCDAB89, h2 = 0x98BADCFE, h3 = 0x10325476, h4 = 0xC3D2E1F0;
	var x = new Int32Array(80);
	for (var b = 0; b < w.length; b += 16) {
		for (var t = 0; t < 16; t++) x[t] = w[b + t];
		for (t = 16; t < 80; t++) { var v = x[t - 3] ^ x[t - 8] ^ x[t - 14] ^ x[t - 16]; x[t] = (v << 1) | (v >>> 31); }
		var a = h0, bb = h1, c = h2, d = h3, e = h4;
		for (t = 0; t < 80; t++) {
			var f, k;
			if (t < 20) { f = (bb & c) | (~bb & d); k = 0x5A827999; }
			else if (t < 40) { f = bb ^ c ^ d; k = 0x6ED9EBA1; }
			else if (t < 60) { f = (bb & c) | (bb & d) | (c & d); k = 0x8F1BBCDC; }
			else { f = bb ^ c ^ d; k = 0xCA62C1D6; }
			var tmp = (((a << 5) | (a >>> 27)) + f + e + k + x[t]) | 0;
			e = d; d = c; c = (bb << 30) | (bb >>> 2); bb = a; a = tmp;
		}
		h0 = (h0 + a) | 0; h1 = (h1 + bb) | 0; h2 = (h2 + c) | 0; h3 = (h3 + d) | 0; h4 = (h4 + e) | 0;
	}
	var out = new Uint8Array(20), hs = [h0, h1, h2, h3, h4];
	for (i = 0; i < 20; i++) out[i] = (hs[i >> 2] >>> (24 - (i & 3) * 8)) & 255;
	return out;
}
function web_hmac_sha1(clave, texto) {
	var enc = new TextEncoder(), k = enc.encode(String(clave)), m = enc.encode(String(texto));
	if (k.length > 64) k = __sha1_bytes(k);
	var ki = new Uint8Array(64 + m.length), ko = new Uint8Array(84);
	for (var i = 0; i < 64; i++) { var kb = i < k.length ? k[i] : 0; ki[i] = kb ^ 0x36; ko[i] = kb ^ 0x5c; }
	ki.set(m, 64);
	ko.set(__sha1_bytes(ki), 64);
	var r = __sha1_bytes(ko), s = "";
	for (i = 0; i < 20; i++) s += (r[i] < 16 ? "0" : "") + r[i].toString(16);
	return s;
}

// ---- Chat del multijugador en red (tecla T) ----
// Un cuadro de texto encima del juego; las teclas no le llegan al juego mientras se escribe
var __chat_in = null, __chat_cola = [];
function web_chat_abrir(ayuda) {
	if (__chat_in) return 1;
	var c = document.getElementById("canvas") || document.querySelector("canvas");
	var r = c ? c.getBoundingClientRect() : { left: 0, top: 0, width: innerWidth, height: innerHeight };
	var e = document.createElement("input");
	e.type = "text"; e.maxLength = 80; e.placeholder = String(ayuda || ""); e.autocomplete = "off";
	var alto = Math.max(22, Math.round(r.height * 0.06));
	e.style.cssText = "position:fixed;z-index:1000;box-sizing:border-box;outline:none;border:2px solid #fff;" +
		"border-radius:6px;background:rgba(20,24,32,.85);color:#fff;padding:0 8px;" +
		"font:" + Math.round(alto * 0.5) + "px sans-serif;height:" + alto + "px;" +
		"left:" + Math.round(r.left + r.width * 0.02) + "px;width:" + Math.round(r.width * 0.6) + "px;" +
		"top:" + Math.round(r.top + r.height * 0.98 - alto) + "px";
	var cerrar = function (enviar) {
		if (!__chat_in) return;
		var t = e.value.trim();
		__chat_in = null;
		if (enviar && t) __chat_cola.push(t);
		e.remove();
		if (c && c.focus) try { c.focus(); } catch (er) { }
	};
	var parar = function (ev) { ev.stopPropagation(); };
	e.addEventListener("keydown", function (ev) {
		ev.stopPropagation();
		if (ev.key === "Enter") { ev.preventDefault(); cerrar(true); }
		else if (ev.key === "Escape") { ev.preventDefault(); cerrar(false); }
	});
	e.addEventListener("keyup", parar);
	e.addEventListener("keypress", parar);
	e.addEventListener("blur", function () { setTimeout(function () { cerrar(false); }, 0); });
	document.body.appendChild(e);
	__chat_in = e;
	// La T con la que se abre no se escribe
	setTimeout(function () { if (__chat_in === e) { e.value = ""; e.focus(); } }, 0);
	return 1;
}
function web_chat_abierto() { return __chat_in ? 1 : 0; }
function web_chat_leer() { return __chat_cola.length ? __chat_cola.shift() : ""; }

// ---------- Dentro de la APK (la parte en red va con esta web, en una WebView) ----------
// La app Android pone window.SMMWEApk: datos() da {token, user, jugador, idioma} en JSON y cerrar()
// vuelve al juego nativo
function web_apk_datos() { try { return (window.SMMWEApk && String(window.SMMWEApk.datos())) || ""; } catch (e) { return ""; } }
function web_apk_cerrar() { try { if (window.SMMWEApk) window.SMMWEApk.cerrar(); } catch (e) { } return 1; }
// Igual, pero diciéndole a la app a qué pantalla tiene que ir ("editor", "guardabot"...)
function web_apk_ir(destino) {
	try {
		if (window.SMMWEApk && window.SMMWEApk.irA) window.SMMWEApk.irA(String(destino));
		else if (window.SMMWEApk) window.SMMWEApk.cerrar();
	} catch (e) { }
	return 1;
}
// La web va en la misma ventana que el juego nativo (WebCapa.java): escondida hasta entrar en el
// multijugador en red. visible() = si se ve; Atrás del teléfono llama a web_apk_atras (= Escape)
function web_apk_visible() { try { return (window.SMMWEApk && window.SMMWEApk.visible && window.SMMWEApk.visible()) ? 1 : 0; } catch (e) { return 1; } }
window.web_apk_atras = function () {
	var ev = function (t) { var e = new KeyboardEvent(t, { key: "GoBack", bubbles: true }); window.dispatchEvent(e); };
	ev("keydown"); setTimeout(function () { ev("keyup"); }, 80);
};

// ---------- Mando de la tele (navegador de una Smart TV / Android TV) ----------
// Lo mismo que PickMe.java en la APK: las flechas, OK y Atrás del mando no van al juego como
// teclas; el juego (obj_persistent) las lee con web_tv_estado / web_tv_pulsados / web_tv_leer
// para ir de botón en botón en los menús o mover a Mario, y pulsa con web_tv_tocar (un clic de
// ratón simulado en el lienzo). Se activa en navegadores de tele, con ?tv=1 o dentro de la APK.
var __tv = { bits: 0, puls: 0, cola: "", act: null, rep: 0 };
function web_tv_activo() {
	if (__tv.act === null) {
		var ua = navigator.userAgent || "";
		__tv.act = /SMART-?TV|SmartTV|Tizen|Web0S|WebOS|NetCast|BRAVIA|HbbTV|Android TV|AFT[A-Z]|CrKey|GoogleTV|Roku|VIDAA|Viera|AQUOS|PhilipsTV|TV Safari/i.test(ua)
			|| /[?&]tv=1/.test(location.search)
			|| !!(window.SMMWEApk && window.SMMWEApk.esTele && window.SMMWEApk.esTele());   // la web de la APK, solo en una tele
	}
	return __tv.act ? 1 : 0;
}
function __tv_bit(ev) {
	switch (ev.keyCode) {
		case 38: return 1; case 40: return 2; case 37: return 4; case 39: return 8;
		case 13: case 32: return 16;   // centro: según la tele, Enter o Espacio
		case 27: case 8: case 461: case 10009: return 32;
	}
	if (ev.key === "GoBack" || ev.key === "BrowserBack") return 32;
	return 0;
}
function __tv_escribiendo() {
	var a = document.activeElement;
	return !!(a && (a.tagName === "INPUT" || a.tagName === "TEXTAREA"));
}
window.addEventListener("keydown", function (ev) {
	if (!web_tv_activo() || __tv_escribiendo()) return;
	var b = __tv_bit(ev);
	if (!b) return;
	ev.preventDefault(); ev.stopImmediatePropagation();
	// algunos sistemas, al mantener una tecla, mandan «soltar + pulsar» seguidos: eso es seguir manteniendo
	var rep = ev.repeat || !!__tv_suelta[b];
	if (__tv_suelta[b]) { clearTimeout(__tv_suelta[b]); __tv_suelta[b] = 0; }
	__tv.bits |= b;
	if (!rep) { __tv.puls |= b; __tv.rep = 0; }
	var c = { 1: "U", 2: "D", 4: "L", 8: "R", 16: "C" }[b];
	if (!c) return;
	if (rep) { if (c === "C" || (++__tv.rep % 3) !== 0) return; }
	if (__tv.cola.length < 16) __tv.cola += c;
}, true);
window.addEventListener("keyup", function (ev) {
	if (!web_tv_activo() || __tv_escribiendo()) return;
	var b = __tv_bit(ev);
	if (!b) return;
	ev.preventDefault(); ev.stopImmediatePropagation();
	if (__tv_suelta[b]) clearTimeout(__tv_suelta[b]);
	__tv_suelta[b] = setTimeout(function () { __tv_suelta[b] = 0; __tv.bits &= ~b; }, 60);
}, true);
var __tv_suelta = {};
function web_tv_estado() { return __tv.bits; }
function web_tv_pulsados() { var r = __tv.puls; __tv.puls = 0; return r; }
function web_tv_leer() { var r = __tv.cola; __tv.cola = ""; return r; }
var __tv_abajo = false;
function __tv_raton(tipo, x, y) {
	var c = document.getElementById("canvas") || document.querySelector("canvas");
	if (!c) return;
	var r = c.getBoundingClientRect();
	var px = r.left + x * r.width / c.width, py = r.top + y * r.height / c.height;
	var ev = new MouseEvent(tipo, { bubbles: true, cancelable: true, view: window, clientX: px, clientY: py,
		button: 0, buttons: (tipo === "mouseup") ? 0 : (__tv_abajo ? 1 : 0) });
	c.dispatchEvent(ev);
}
function web_tv_tocar(x, y) {
	__tv_raton("mousemove", x, y);
	__tv_abajo = true; __tv_raton("mousedown", x, y);
	setTimeout(function () { __tv_abajo = false; __tv_raton("mouseup", x, y); }, 50);
	return 1;
}
// 0 = bajar, 1 = mover (también sin pulsar: el cursor del juego va detrás), 2 = soltar
function web_tv_toque_ed(a, x, y) {
	if (a < 0.5) { __tv_raton("mousemove", x, y); __tv_abajo = true; __tv_raton("mousedown", x, y); }
	else if (a < 1.5) __tv_raton("mousemove", x, y);
	else { __tv_abajo = false; __tv_raton("mouseup", x, y); }
	return 1;
}

// ---------------------------------------------------------------------------------------------
// El lienzo mide píxeles reales de la pantalla y cae justo en uno. Con Windows al 125 % (o con zoom en la página)
// el navegador lo volvía a estirar, y centrado podía caer en medio píxel: salían escalones en los bordes rectos.
var __lienzo = { clave: "", x: 0, y: 0 };
function web_lienzo_escala() { return window.devicePixelRatio || 1; }
function web_lienzo(w, h) {
	var c = document.getElementById("canvas"), d = window.devicePixelRatio || 1;
	if (!c) return 0;
	__lienzo.x = Math.floor((window.innerWidth * d - w) / 2);
	__lienzo.y = Math.floor((window.innerHeight * d - h) / 2);
	var clave = [w, h, d, __lienzo.x, __lienzo.y].join();
	if (clave === __lienzo.clave && c.style.transform === "none") return 1;
	__lienzo.clave = clave;
	var s = c.style;
	s.transform = "none";
	s.right = s.bottom = "auto";
	s.left = (__lienzo.x / d) + "px";
	s.top = (__lienzo.y / d) + "px";
	s.width = (w / d) + "px";
	s.height = (h / d) + "px";
	return 1;
}
// Pantalla: lo que se ve de más mientras se dibuja, y por cuánto se multiplica el ratón (tools/fix_vista.py)
function web_vista(dx, dy) { window.__vista = (dx > 0 || dy > 0) ? [dx, dy] : null; return 1; }
function web_vista_raton(fx, fy) { window.__vistar = (fx != 1 || fy != 1) ? [fx, fy] : null; return 1; }
function web_lienzo_x() { return __lienzo.x; }
function web_lienzo_y() { return __lienzo.y; }

// "Unlock FPS" (Ajustes, segunda página): el motor da un paso por cada imagen, así que iba a lo que tardase en
// pintar. Con esto da hasta 300 pasos por segundo y solo pinta uno de cada varios
var __fps = { libre: false, puesto: false, cupo: 0, antes: 0, canal: null, cola: null };
function web_fps_libre(on) {
	__fps.libre = !!on;
	if (!on) { try { draw_enable_drawevent(true); } catch (e) {} }
	if (__fps.puesto || typeof window._JE3 !== "function") return 1;
	__fps.puesto = true;
	var base = window._JE3;
	__fps.canal = new MessageChannel();
	__fps.canal.port1.onmessage = function () {
		var cb = __fps.cola;
		__fps.cola = null;
		if (!cb) return;
		draw_enable_drawevent(!__fps.libre);
		cb();
	};
	window._JE3 = function (cb) {
		if (__fps.libre && !__mp.activo && __fps.cupo > 0) {
			__fps.cupo--;
			__fps.cola = cb;
			__fps.canal.port2.postMessage(0);
			return;
		}
		base(function (t) {
			if (__fps.libre) {
				var ahora = performance.now();
				__fps.cupo = Math.max(0, Math.min(6, Math.round((ahora - __fps.antes) * 0.3)) - 1);
				__fps.antes = ahora;
			} else __fps.cupo = 0;
			draw_enable_drawevent(true);
			cb(t);
		});
	};
	return 1;
}

// ---- Pantalla completa de verdad (Ajustes > Pantalla > FULL), como F11 ----
// El navegador solo deja entrar justo después de una pulsación: se intenta al momento y, si dice que no,
// al soltar el botón. Con Escape bloqueado (Chrome y Edge) Escape sigue sirviendo en el juego; se sale con
// el mismo botón, con F11 o manteniendo Escape.
var __full_pend = false;
function __full_el() { return document.fullscreenElement || document.webkitFullscreenElement || null; }
function web_full_puede() {
	if (window.SMMWEApk) return 0;
	var e = document.documentElement;
	return ((document.fullscreenEnabled || document.webkitFullscreenEnabled) && (e.requestFullscreen || e.webkitRequestFullscreen)) ? 1 : 0;
}
function web_full_activo() { return __full_el() ? 1 : 0; }
function __full_entrar(repetir) {
	var e = document.documentElement, p;
	try { p = e.requestFullscreen ? e.requestFullscreen({ navigationUI: "hide" }) : e.webkitRequestFullscreen(); } catch (x) { __full_pend = repetir; return; }
	if (p && p.then) p.then(function () {
		__full_pend = false;
		try { if (navigator.keyboard && navigator.keyboard.lock) navigator.keyboard.lock(["Escape"]).catch(function () { }); } catch (x) { }
	}, function () { __full_pend = repetir; });
}
function __full_soltar() { if (__full_pend) { __full_pend = false; if (!__full_el()) __full_entrar(false); } }
window.addEventListener("pointerup", __full_soltar, true);
window.addEventListener("keyup", __full_soltar, true);
function web_full_cambiar() {
	__full_pend = false;
	if (__full_el()) {
		try { if (navigator.keyboard && navigator.keyboard.unlock) navigator.keyboard.unlock(); } catch (x) { }
		var p = document.exitFullscreen ? document.exitFullscreen() : document.webkitExitFullscreen();
		if (p && p.catch) p.catch(function () { });
	} else __full_entrar(true);
	return 1;
}

// Archivos incluidos que se van bajando antes de hacer falta (el motor los pide parando el juego)
var __precarga = {};
function web_precarga(archivo) {
	if (__precarga[archivo] !== undefined) return 1;
	__precarga[archivo] = "";
	fetch("html5game/" + archivo).then(function (r) { return r.ok ? r.text() : ""; })
		.then(function (t) { if (t) __precarga[archivo] = t; else delete __precarga[archivo]; })
		.catch(function () { delete __precarga[archivo]; });
	return 1;
}
function web_precarga_lee(archivo) { return __precarga[archivo] || ""; }

// ---- El cuadro para escribir del motor (get_string_async), con el aspecto del juego ----
(function () {
	if (typeof document === "undefined" || !document.head) return;
	var c = document.createElement("style");
	c.textContent = "div.gm4html5_login{background:#ffe400!important;color:#3c281e!important;border:0!important;border-radius:12px!important;box-shadow:0 6px 0 rgba(0,0,0,.35)!important;width:min(420px,86vw)!important;height:auto!important;padding:16px!important;box-sizing:border-box!important;font:600 18px 'Source Sans 3','Source Sans Pro',system-ui,sans-serif!important;top:50%!important;left:50%!important;right:auto!important;bottom:auto!important;margin:0!important;transform:translate(-50%,-50%)!important;position:fixed!important;z-index:50!important}"
		+ "div.gm4html5_login table{width:100%}div.gm4html5_login label{color:#3c281e!important;font:inherit!important}"
		+ "div.gm4html5_login input[type=text]{width:100%;box-sizing:border-box;margin:8px 0 4px;padding:9px 10px;border:3px solid #3c281e;border-radius:6px;background:#fff;color:#3c281e;font:inherit;outline:0}"
		+ "div.gm4html5_login_button,div.gm4html5_cancel_button{float:none!important;display:inline-block!important;width:50%!important;padding:4px!important;box-sizing:border-box!important;margin:0!important}"
		+ "div.gm4html5_login input[type=button]{width:100%;padding:9px 0;border:0;border-radius:6px;background:#560d18;color:#fff;font:inherit;cursor:pointer}"
		+ "div.gm4html5_login input[type=button]:hover{filter:brightness(1.35)}";
	document.head.appendChild(c);
	var es = !/^en/i.test(navigator.language || "es");
	new MutationObserver(function () {
		var t = document.getElementById("gm4html5_input_text_id"), a = document.getElementById("gm4html5_input_ok_button_id"), x = document.getElementById("gm4html5_input_cancel_button_id");
		if (!t || !a || !x || t.dataset.listo) return;
		t.dataset.listo = "1"; a.value = es ? "Aceptar" : "OK"; x.value = es ? "Cancelar" : "Cancel";
		setTimeout(function () { t.focus(); t.select(); }, 30);
		t.addEventListener("keydown", function (e) {
			e.stopPropagation();
			if (e.key === "Enter" && a.onmouseup) { e.preventDefault(); a.onmouseup(); }
			else if (e.key === "Escape" && x.onmouseup) { e.preventDefault(); x.onmouseup(); }
		});
	}).observe(document.documentElement, { childList: true, subtree: true });
})();

// Bajar un archivo del juego antes de usarlo (buffer_load espera parado a que llegue; así ya está guardado)
var __bin = {};
function web_bin_pide(t) {
	if (__bin[t] !== undefined) return 1;
	__bin[t] = 0;
	fetch("html5game/" + t).then(function (r) { return r.arrayBuffer(); }).then(function () { __bin[t] = 1; }, function () { __bin[t] = 1; });
	return 1;
}
function web_bin_listo(t) { return __bin[t] === 0 ? 0 : 1; }
