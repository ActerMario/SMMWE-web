// Bloqueos por cuenta (users.blocks: claves separadas por comas).
// Los del juego valen para cualquier cuenta; los de administración solo tienen sentido en administradores.

export const BLOQUEOS_JUEGO = [
	["publicar", "Publicar niveles"],
	["jugar", "Jugar y descargar niveles online"],
	["votar", "Votar niveles"],
	["reportar", "Reportar niveles"],
	["comentar", "Comentar en los niveles"],
	["records", "Guardar superados y récords"],
	["sinfin", "Mario Sin Fin"],
	["borrar_propios", "Borrar sus propios niveles"],
];

export const BLOQUEOS_ADMIN = [
	["admin_niveles", "Ver niveles en el panel"],
	["admin_prometedores", "Marcar prometedores"],
	["admin_borrar", "Borrar niveles de otros"],
	["admin_reportes", "Ver y descartar reportes"],
	["admin_usuarios", "Ver usuarios"],
	["admin_bloquear", "Bloquear y desbloquear cuentas"],
	["admin_hacer_admin", "Dar y quitar administrador"],
	["admin_bloqueos", "Cambiar bloqueos de otros"],
	["admin_mensajes", "Enviar mensajes a cuentas"],
];

const VALIDAS = new Set([...BLOQUEOS_JUEGO, ...BLOQUEOS_ADMIN].map(([k]) => k));

// Texto guardado -> lista de claves válidas
export function leerBloqueos(texto) {
	return String(texto ?? "").split(",").map((s) => s.trim()).filter((k) => VALIDAS.has(k));
}

// Lista de claves (de la petición) -> texto para guardar, solo con claves válidas y sin repetir
export function guardarBloqueos(lista) {
	return [...new Set((Array.isArray(lista) ? lista : []).map(String).filter((k) => VALIDAS.has(k)))].join(",");
}

export function tieneBloqueo(user, clave) {
	return leerBloqueos(user && user.blocks).includes(clave);
}
