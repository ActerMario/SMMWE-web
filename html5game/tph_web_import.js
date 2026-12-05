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
