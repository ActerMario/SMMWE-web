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
