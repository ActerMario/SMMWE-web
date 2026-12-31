// Multijugador en red de la versión de PC: habla con el mismo servidor de salas que la web (online-server/src/salas.js)
// y hace lo mismo que la parte "MULTIJUGADOR EN RED" de web_import.js: guarda los botones de cada fotograma de cada
// jugador y para el juego (nat_mp_esperar) mientras falten los de alguien. Los botones van siempre por el servidor.
// Compilar: g++ -O2 -shared -static -o RedNativa.dll red_nativa.cpp -lwinhttp
#include <windows.h>
#include <winhttp.h>
#include <atomic>
#include <condition_variable>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <deque>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>
#define FN extern "C" __declspec(dllexport)
using std::string;

static std::mutex M;
static std::condition_variable CV, CVE;
// Todo lo de abajo, siempre con M
static int estado = 0, yo = -1, npeers = 0, gen = 0;          // gen: número de la conexión (las viejas se ignoran)
static std::deque<string> cola, salida;
static bool activo = false, esperaGo = false;
static std::vector<int> slots;
static int retraso = 4, F = 0;
static std::map<int, std::map<int, int>> buf;
static std::map<int, int> fuera;
static double rtt = 0;
static ULONGLONG parado = 0;
static std::vector<int> pend;                                 // botones míos aún sin mandar
static FILE *registro = nullptr;

static double ahora() { LARGE_INTEGER a, b; QueryPerformanceCounter(&a); QueryPerformanceFrequency(&b); return a.QuadPart * 1000.0 / b.QuadPart; }
static bool es(const string &m, const char *t) { string p = string("{\"t\":\"") + t + "\""; return m.compare(0, p.size(), p) == 0; }
static bool num(const string &m, const char *k, double &v) {
	string p = string("\"") + k + "\":"; size_t i = m.find(p);
	if (i == string::npos) return false;
	char *f; const char *s = m.c_str() + i + p.size(); v = strtod(s, &f); return f != s;
}
static void deServidor(const string &m) {
	double a, b;
	if (es(m, "pong")) { if (num(m, "c", a)) rtt = ahora() - a; return; }
	if (es(m, "senal")) return;                               // (conexión directa: solo entre navegadores)
	if (es(m, "in")) {
		size_t i = m.find("\"b\":[");
		if (!num(m, "f", a) || !num(m, "s", b) || i == string::npos) return;
		std::vector<int> v; const char *s = m.c_str() + i + 5; char *f;
		while (*s && *s != ']') { v.push_back((int)strtod(s, &f)); if (f == s) return; s = f; if (*s == ',') s++; }
		auto &q = buf[(int)b]; int f0 = (int)a - (int)v.size() + 1;
		for (size_t k = 0; k < v.size(); k++) if (f0 + (int)k >= F) q.emplace(f0 + (int)k, v[k]);
		return;
	}
	if (es(m, "go")) esperaGo = false;
	else if (es(m, "sale")) { if ((num(m, "s", a) || num(m, "slot", a)) && num(m, "f", b)) fuera[(int)a] = (int)b; }
	else if (es(m, "sala")) {
		size_t i = m.rfind("\"yo\":"); if (i != string::npos) yo = atoi(m.c_str() + i + 5);
		npeers = -1; for (i = m.find("\"slot\":"); i != string::npos; i = m.find("\"slot\":", i + 1)) npeers++;
	}
	cola.push_back(m);
}
struct Con { HINTERNET s = 0, c = 0, r = 0, w = 0; ~Con() { for (HINTERNET h : {w, r, c, s}) if (h) WinHttpCloseHandle(h); } };
static void fin(int g) {
	std::lock_guard<std::mutex> l(M);
	if (g != gen || estado == 0) return;
	estado = 0; cola.push_back("{\"t\":\"desconectado\"}"); CV.notify_all(); CVE.notify_all();
}
static void escribe(std::shared_ptr<Con> c, int g) {
	double tp = 0;
	for (;;) {
		string m;
		{
			std::unique_lock<std::mutex> l(M);
			CVE.wait_for(l, std::chrono::milliseconds(250), [&] { return g != gen || estado == 0 || !salida.empty(); });
			if (g != gen || estado == 0) break;
			if (!salida.empty()) { m = salida.front(); salida.pop_front(); }
			else if (ahora() - tp > 1000) { tp = ahora(); char q[64]; snprintf(q, 64, "{\"t\":\"ping\",\"c\":%.1f}", tp); m = q; }
			else continue;
		}
		if (WinHttpWebSocketSend(c->w, WINHTTP_WEB_SOCKET_UTF8_MESSAGE_BUFFER_TYPE, (void *)m.data(), (DWORD)m.size())) { fin(g); break; }
	}
	WinHttpWebSocketShutdown(c->w, 1000, 0, 0);               // la lectura acaba con error y se cierra todo
}
static void conecta(string url, int g) {
	auto c = std::make_shared<Con>();
	bool seg = url.compare(0, 6, "wss://") == 0; string h = url.substr(seg ? 6 : 5), ruta = "/";
	size_t i = h.find('/'); if (i != string::npos) { ruta = h.substr(i); h = h.substr(0, i); }
	int puerto = seg ? 443 : 80; i = h.find(':'); if (i != string::npos) { puerto = atoi(h.c_str() + i + 1); h = h.substr(0, i); }
	std::wstring wh(h.begin(), h.end()), wr(ruta.begin(), ruta.end());
	c->s = WinHttpOpen(L"SMMWE-Web", WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, 0, 0, 0);
	if (c->s) WinHttpSetTimeouts(c->s, 10000, 10000, 10000, 0);
	if (c->s) c->c = WinHttpConnect(c->s, wh.c_str(), (INTERNET_PORT)puerto, 0);
	if (c->c) c->r = WinHttpOpenRequest(c->c, L"GET", wr.c_str(), 0, 0, 0, seg ? WINHTTP_FLAG_SECURE : 0);
	if (!c->r || !WinHttpSetOption(c->r, WINHTTP_OPTION_UPGRADE_TO_WEB_SOCKET, 0, 0) || !WinHttpSendRequest(c->r, 0, 0, 0, 0, 0, 0) || !WinHttpReceiveResponse(c->r, 0)) return fin(g);
	c->w = WinHttpWebSocketCompleteUpgrade(c->r, 0);
	if (!c->w) return fin(g);
	{ std::lock_guard<std::mutex> l(M); if (g != gen) return; estado = 2; }
	std::thread(escribe, c, g).detach();
	string m; std::vector<char> b(65536);
	for (;;) {
		DWORD n = 0; WINHTTP_WEB_SOCKET_BUFFER_TYPE t;
		if (WinHttpWebSocketReceive(c->w, b.data(), (DWORD)b.size(), &n, &t) || t == WINHTTP_WEB_SOCKET_CLOSE_BUFFER_TYPE) break;
		m.append(b.data(), n);
		if (t == WINHTTP_WEB_SOCKET_UTF8_MESSAGE_BUFFER_TYPE) {
			std::lock_guard<std::mutex> l(M);
			if (g != gen) return;
			deServidor(m); m.clear(); CV.notify_all();
		}
	}
	fin(g);
}
static bool listo() {
	if (!activo || estado == 0) return true;
	if (esperaGo) return false;
	for (int s : slots) {
		auto i = fuera.find(s); auto &b = buf[s];
		if ((i != fuera.end() && F > i->second) || b.count(F)) continue;
		if (i != fuera.end() && parado && GetTickCount64() - parado > 1500) {   // se fue y sus últimos botones no llegaron
			for (int f = F; f <= i->second; f++) b.emplace(f, 0);
			continue;
		}
		if (!parado) parado = GetTickCount64();
		return false;
	}
	parado = 0;
	return true;
}

FN double nat_mp_conectar(const char *u) {
	const char *otra = getenv("SMMWE_MP_URL"), *reg = getenv("SMMWE_MP_LOG");   // (para probar con un servidor local)
	std::lock_guard<std::mutex> l(M);
	if (reg && !registro) registro = fopen(reg, "w");
	gen++; estado = 1; cola.clear(); salida.clear(); npeers = 0;
	CVE.notify_all();
	std::thread(conecta, string(otra ? otra : u), gen).detach();
	return 1;
}
FN double nat_mp_estado() { std::lock_guard<std::mutex> l(M); return estado; }
FN double nat_mp_enviar(const char *t) { std::lock_guard<std::mutex> l(M); if (estado == 2) { salida.push_back(t); CVE.notify_all(); } return 1; }
FN const char *nat_mp_recibir() {
	static string r; std::lock_guard<std::mutex> l(M);
	if (cola.empty()) return "";
	r = cola.front(); cola.pop_front(); return r.c_str();
}
FN double nat_mp_cerrar() {
	std::lock_guard<std::mutex> l(M);
	gen++; estado = 0; activo = esperaGo = false; cola.clear(); salida.clear(); npeers = 0; CV.notify_all(); CVE.notify_all(); return 1;
}
FN double nat_mp_retraso() { std::lock_guard<std::mutex> l(M); int r = (int)(rtt / 16.7 + 0.999) + 3; return r < 4 ? 4 : r > 10 ? 10 : r; }
FN double nat_mp_ping() { std::lock_guard<std::mutex> l(M); return (int)(rtt + 0.5); }
FN double nat_mp_directos() { return 0; }
FN double nat_mp_empezar(double y, const char *s, double r) {
	std::lock_guard<std::mutex> l(M);
	yo = (int)y; slots.clear(); buf.clear(); fuera.clear(); pend.clear(); retraso = r < 2 ? 2 : (int)r; F = 0; parado = 0;
	for (const char *p = s; *p;) { if (*p == ',') { p++; continue; } slots.push_back(atoi(p)); while (*p && *p != ',') p++; }
	for (int q : slots) for (int f = 0; f < retraso; f++) buf[q][f] = 0;
	activo = true; esperaGo = false; return 1;
}
FN double nat_mp_esperar_go() { std::lock_guard<std::mutex> l(M); esperaGo = true; return 1; }
FN double nat_mp_terminar() { std::lock_guard<std::mutex> l(M); activo = esperaGo = false; CV.notify_all(); return 1; }
FN double nat_mp_activo() { std::lock_guard<std::mutex> l(M); return activo; }
FN double nat_mp_frame() { std::lock_guard<std::mutex> l(M); return F; }
// Para el juego hasta tener los botones de todos para el fotograma que toca
FN double nat_mp_esperar() {
	std::unique_lock<std::mutex> l(M);
	while (!listo()) {
		CV.wait_for(l, std::chrono::milliseconds(20));
		l.unlock(); MSG m; PeekMessageW(&m, 0, 0, 0, PM_NOREMOVE); l.lock();   // (que Windows no diga "no responde")
	}
	return 1;
}
FN double nat_mp_avanzar() {
	std::lock_guard<std::mutex> l(M);
	F++; for (auto &b : buf) b.second.erase(b.second.begin(), b.second.lower_bound(F - 240)); return F;
}
FN double nat_mp_local(double bits) {
	std::lock_guard<std::mutex> l(M);
	static const bool bot = getenv("SMMWE_MP_BOT") != 0;      // (para probar: juega solo)
	if (bot) { unsigned h = (unsigned)(F / 23 + 1) * 2654435761u ^ (unsigned)(yo + 1) * 40503u; h ^= h >> 13; bits = (h % 9 ? 1 : 2) + (h >> 5 & 1 ? 16 : 0) + (h >> 7 & 1 ? 64 : 0) + ((h >> 9 & 15) == 3 ? 8 : 0); if (F < 300) bits = 0; }
	int f = F + retraso; buf[yo][f] = (int)bits; pend.push_back((int)bits);
	if (pend.size() < 2) return 1;                            // de dos en dos: la mitad de mensajes al servidor
	string t = "{\"t\":\"in\",\"f\":" + std::to_string(f) + ",\"b\":[";
	for (size_t k = 0; k < pend.size(); k++) t += (k ? "," : "") + std::to_string(pend[k]);
	pend.clear(); if (estado == 2) { salida.push_back(t + "]}"); CVE.notify_all(); } return 1;
}
FN double nat_mp_bits(double s, double f) {
	std::lock_guard<std::mutex> l(M);
	auto i = fuera.find((int)s); if (i != fuera.end() && f > i->second) return -1;
	auto &b = buf[(int)s]; auto j = b.find((int)f); return j == b.end() ? 0 : j->second;
}
FN double nat_mp_suma(double f, double v) { if (registro) { fprintf(registro, "%.0f %.0f\n", f, v); fflush(registro); } return 0; }

// ---------- Quitar y poner los gráficos HD ----------
#include "cambia_hd.h"
static bool hd_lee(void *d, const void *s, size_t n) { SIZE_T k = 0; return ReadProcessMemory(GetCurrentProcess(), s, d, n, &k) && k == n; }
static bool hd_abre(void *p, size_t n) { DWORD v; return VirtualProtect(p, n, PAGE_READWRITE, &v) != 0; }
FN double nat_mp_hd(double v) {
	static CambiaHD H; static bool listo = false;
	if (!listo) {
		listo = true; H.lee = hd_lee; wchar_t r[MAX_PATH]; GetModuleFileNameW(0, r, MAX_PATH); if (wchar_t *b = wcsrchr(r, L'\\')) wcscpy(b + 1, L"hdsd.dat");
		std::vector<unsigned char> d;
		if (FILE *f = _wfopen(r, L"rb")) { fseek(f, 0, SEEK_END); d.resize(ftell(f)); rewind(f); if (fread(d.data(), 1, d.size(), f) != d.size()) d.clear(); fclose(f); }
		if (d.size() && H.carga(d.data(), d.size())) {
			MEMORY_BASIC_INFORMATION m; unsigned char *p = 0;
			while (VirtualQuery(p, &m, sizeof m)) {
				if (m.State == MEM_COMMIT && !(m.Protect & (PAGE_GUARD | PAGE_NOACCESS)) && m.Type != MEM_IMAGE) H.busca((unsigned char *)m.BaseAddress, m.RegionSize);
				p = (unsigned char *)m.BaseAddress + m.RegionSize;
			}
		}
	}
	return H.pon(v != 0, hd_abre);
}

// ---------- La ventana ----------
// libre: se cambia de tamaño y se maximiza como cualquier programa; si no, mide w x h (centrada). completa: sin bordes;
// con "libre" tapa toda la pantalla y sin ella mide lo que quepa de w:h, con una ventana negra detrás.
static HWND vJuego = 0, vNegra = 0;
static BOOL CALLBACK vBusca(HWND h, LPARAM) {
	DWORD p; GetWindowThreadProcessId(h, &p);
	if (p == GetCurrentProcessId() && IsWindowVisible(h) && !GetWindow(h, GW_OWNER) && h != vNegra && GetConsoleWindow() != h) { vJuego = h; return FALSE; }
	return TRUE;
}
static LRESULT CALLBACK vNegraP(HWND h, UINT m, WPARAM w, LPARAM l) {
	if (m == WM_SETCURSOR) { SetCursor(LoadCursor(0, IDC_ARROW)); return TRUE; }
	if (m == WM_MOUSEACTIVATE) { SetForegroundWindow(vJuego); return MA_NOACTIVATE; }
	return DefWindowProcW(h, m, w, l);
}
FN double nat_mp_ventana(double libre, double completa, double w, double h) {
	if (!vJuego || !IsWindow(vJuego)) { vJuego = 0; EnumWindows(vBusca, 0); }
	if (!vJuego) return 0;
	static bool antesC = false, antesL = false; static RECT guardada; static bool hayG = false;
	bool L = libre != 0, C = completa != 0;
	LONG_PTR s = GetWindowLongPtrW(vJuego, GWL_STYLE);
	MONITORINFO mi; mi.cbSize = sizeof mi; GetMonitorInfoW(MonitorFromWindow(vJuego, MONITOR_DEFAULTTONEAREST), &mi);
	RECT m = mi.rcMonitor, a = mi.rcWork; int mw = m.right - m.left, mh = m.bottom - m.top;
	if (C) {
		if (!antesC) { hayG = antesL && !IsZoomed(vJuego); if (hayG) GetWindowRect(vJuego, &guardada); }
		if (IsZoomed(vJuego)) ShowWindow(vJuego, SW_RESTORE);
		SetWindowLongPtrW(vJuego, GWL_STYLE, (s & ~(LONG_PTR)(WS_OVERLAPPEDWINDOW | WS_MAXIMIZE)) | WS_POPUP);
		int x = m.left, y = m.top, vw = mw, vh = mh;
		if (!L) {
			double k = mw / w < mh / h ? mw / w : mh / h; vw = (int)(w * k + .5); vh = (int)(h * k + .5); x += (mw - vw) / 2; y += (mh - vh) / 2;
			if (!vNegra) {
				WNDCLASSW c = {}; c.lpfnWndProc = vNegraP; c.hInstance = GetModuleHandleW(0); c.lpszClassName = L"SMMWENegro"; c.hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH); RegisterClassW(&c);
				vNegra = CreateWindowExW(WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE, L"SMMWENegro", L"", WS_POPUP, 0, 0, 1, 1, 0, 0, c.hInstance, 0);
			}
		}
		SetWindowPos(vJuego, HWND_TOP, x, y, vw, vh, SWP_FRAMECHANGED | SWP_SHOWWINDOW);
		if (vNegra) { if (L) ShowWindow(vNegra, SW_HIDE); else SetWindowPos(vNegra, vJuego, m.left, m.top, mw, mh, SWP_NOACTIVATE | SWP_SHOWWINDOW); }
	} else {
		if (vNegra) ShowWindow(vNegra, SW_HIDE);
		if (!L && IsZoomed(vJuego)) ShowWindow(vJuego, SW_RESTORE);
		s &= ~(LONG_PTR)WS_POPUP; s |= WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX;
		if (L) s |= WS_THICKFRAME | WS_MAXIMIZEBOX; else s &= ~(LONG_PTR)(WS_THICKFRAME | WS_MAXIMIZEBOX);
		SetWindowLongPtrW(vJuego, GWL_STYLE, s);
		if (L && antesL && !antesC) SetWindowPos(vJuego, 0, 0, 0, 0, 0, SWP_FRAMECHANGED | SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER);
		else if (L && antesC && hayG) SetWindowPos(vJuego, 0, guardada.left, guardada.top, guardada.right - guardada.left, guardada.bottom - guardada.top, SWP_FRAMECHANGED | SWP_NOZORDER);
		else {
			RECT r = {0, 0, (LONG)w, (LONG)h}; AdjustWindowRectEx(&r, (DWORD)s, FALSE, (DWORD)GetWindowLongPtrW(vJuego, GWL_EXSTYLE));
			int vw = r.right - r.left, vh = r.bottom - r.top, x = a.left + (a.right - a.left - vw) / 2, y = a.top + (a.bottom - a.top - vh) / 2;
			SetWindowPos(vJuego, 0, x < a.left ? a.left : x, y < a.top ? a.top : y, vw, vh, SWP_FRAMECHANGED | SWP_NOZORDER);
		}
	}
	antesC = C; antesL = L; return 1;
}
// Si el jugador se va a otro programa, lo negro no se queda delante
FN double nat_mp_ventana_paso() {
	if (vNegra && IsWindowVisible(vNegra) && IsIconic(vJuego)) ShowWindow(vNegra, SW_HIDE);
	return vJuego && GetForegroundWindow() == vJuego;
}

// ---------- "Jugando" en Discord ----------
// Habla con el programa de Discord que esté abierto en el PC (\\.\pipe\discord-ipc-0..9). Si no hay, no pasa nada y
// se vuelve a probar cada 15 s. El juego da los textos (JSON de la actividad); aquí se pone la hora de empezar.
// SMMWE_DISCORD_PIPE: otra tubería para probar, o "no" para apagarlo.
static std::mutex DM;
static string dId, dAct;
static bool dNueva = false, dHilo = false;
static long long dIni = 0;
static bool dEsc(HANDLE h, int op, const string &s) {
	string b(8, 0); int n = (int)s.size(); memcpy(&b[0], &op, 4); memcpy(&b[4], &n, 4); b += s;
	DWORD w; return WriteFile(h, b.data(), (DWORD)b.size(), &w, 0) && w == b.size();
}
// Lee lo que haya; false si la tubería se cerró
static bool dLee(HANDLE h, string &r, int &op) {
	DWORD n = 0; r.clear(); op = -1;
	if (!PeekNamedPipe(h, 0, 0, 0, &n, 0)) return false;
	if (n < 8) return true;
	int c[2]; DWORD k; if (!ReadFile(h, c, 8, &k, 0) || k != 8 || c[1] < 0 || c[1] > 1 << 20) return false;
	op = c[0]; r.resize(c[1]); DWORD t = 0;
	while (t < r.size()) { if (!ReadFile(h, &r[t], (DWORD)r.size() - t, &k, 0) || !k) return false; t += k; }
	return op != 2;                                           // 2: Discord cierra
}
static HANDLE dAbre() {
	const char *e = getenv("SMMWE_DISCORD_PIPE");
	for (int i = 0; i < (e ? 1 : 10); i++) {
		string p = string("\\\\.\\pipe\\") + (e ? string(e) : "discord-ipc-" + std::to_string(i));
		HANDLE h = CreateFileA(p.c_str(), GENERIC_READ | GENERIC_WRITE, 0, 0, OPEN_EXISTING, 0, 0);
		if (h != INVALID_HANDLE_VALUE) return h;
	}
	return INVALID_HANDLE_VALUE;
}
static void dBucle() {
	int nonce = 0; string r; int op;
	for (;;) {
		HANDLE h = dAbre();
		if (h != INVALID_HANDLE_VALUE) {
			string id; { std::lock_guard<std::mutex> l(DM); id = dId; dNueva = !dAct.empty(); }
			bool listo = false, va = dEsc(h, 0, "{\"v\":1,\"client_id\":\"" + id + "\"}"); ULONGLONG ult = 0;
			while (va) {
				va = dLee(h, r, op); if (!va) break;
				if (op == 3) va = dEsc(h, 4, r);
				if (op == 1 && r.find("\"READY\"") != string::npos) listo = true;
				string a; { std::lock_guard<std::mutex> l(DM); if (listo && dNueva && GetTickCount64() - ult > 5000) { a = dAct; dNueva = false; } }
				if (!a.empty()) {
					ult = GetTickCount64();
					a.insert(1, "\"timestamps\":{\"start\":" + std::to_string(dIni) + "},");
					va = va && dEsc(h, 1, "{\"cmd\":\"SET_ACTIVITY\",\"args\":{\"pid\":" + std::to_string(GetCurrentProcessId()) + ",\"activity\":" + a + "},\"nonce\":\"" + std::to_string(++nonce) + "\"}");
				}
				Sleep(op == -1 ? 250 : 5);
			}
			CloseHandle(h);
		}
		Sleep(15000);
	}
}
// id: la aplicación de Discord; act: la actividad ({"details":...}). Repetir lo mismo no manda nada
FN double nat_pres_poner(const char *id, const char *act) {
	const char *e = getenv("SMMWE_DISCORD_PIPE"); if (e && !strcmp(e, "no")) return 0;
	std::lock_guard<std::mutex> l(DM);
	if (act[0] != '{' || strlen(act) < 3) return 0;
	if (dAct != act) { dAct = act; dNueva = true; }
	dId = id;
	if (!dHilo) { dHilo = true; dIni = (long long)time(0); std::thread(dBucle).detach(); }
	return 1;
}
