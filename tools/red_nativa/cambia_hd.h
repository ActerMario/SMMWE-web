// Quitar y poner los gráficos HD en las versiones nativas (PC y Android). hd_droid.py deja las páginas de dibujos normales
// dentro de los datos y solo cambia las fichas (TPAG, 22 bytes: de qué trozo de qué página sale cada fotograma). Aquí se
// busca esa tabla en la memoria del propio juego y se cambian unas fichas por otras: no hace falta reiniciar.
// hdsd.dat: "HDSD", tamaño de los datos, dirección de TPAG, bytes de TPAG, número de fichas, y por ficha: dirección, normal, HD
#include <stdint.h>
#include <string.h>
#include <vector>
struct CambiaHD {
	std::vector<unsigned char> f; std::vector<unsigned char *> base; uint32_t tam = 0, tp = 0, tpn = 0, n = 0; int16_t des = 0;
	uint32_t u(size_t o) const { uint32_t v; memcpy(&v, &f[o], 4); return v; }
	bool carga(const unsigned char *d, size_t l) {
		if (l < 20 || memcmp(d, "HDSD", 4)) return false;
		f.assign(d, d + l); tam = u(4); tp = u(8); tpn = u(12); n = u(16);
		return l == 20 + (size_t)n * 48;
	}
	// ¿empiezan aquí los datos del juego? Tienen que cuadrar todas las fichas
	// (GameMaker, al cargar, le suma algo al número de página: "des", lo mismo a todas)
	static int16_t pag(const unsigned char *e) { int16_t v; memcpy(&v, e + 20, 2); return v; }
	bool igual(const unsigned char *e, size_t o) const { return !memcmp(e, &f[o], 20) && (int16_t)(pag(&f[o]) + des) == pag(e); }
	bool es(const unsigned char *b) {
		uint32_t v; memcpy(&v, b + 4, 4); if (v != tam) return false;
		if (memcmp(b + tp, "TPAG", 4)) return false;
		memcpy(&v, b + tp + 4, 4); if (v != tpn) return false;
		if (n) des = pag(b + u(20)) - pag(&f[46]);
		for (uint32_t i = 0; i < n; i++) { size_t o = 20 + (size_t)i * 48; const unsigned char *e = b + u(o); if (!igual(e, o + 4) && !igual(e, o + 26)) return false; }
		return true;
	}
	// un trozo de memoria que se puede leer
	void busca(unsigned char *a, size_t l) {
		size_t hasta = (size_t)tp + 8 + tpn;
		for (size_t o = 0; l > hasta && o < l - hasta; o += 4) {
			if (o >= 1u << 20 && l < tam) return;
			if (!memcmp(a + o, "FORM", 4) && a + o != &f[0] && es(a + o)) { base.push_back(a + o); o += hasta; }
		}
	}
	int pon(bool hd, bool (*abre)(void *, size_t)) {
		int k = 0;
		for (unsigned char *b : base) {
			if (!abre(b + tp, tpn + 8)) continue;
			for (uint32_t i = 0; i < n; i++) { size_t o = 20 + (size_t)i * 48; const unsigned char *q = &f[o + (hd ? 26 : 4)]; int16_t p = pag(q) + des; memcpy(b + u(o), q, 20); memcpy(b + u(o) + 20, &p, 2); }
			k++;
		}
		return k;
	}
};
