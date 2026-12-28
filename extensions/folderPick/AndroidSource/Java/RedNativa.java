package ${YYAndroidPackageName};

import java.io.BufferedInputStream;
import java.io.ByteArrayOutputStream;
import java.io.EOFException;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.net.URI;
import java.security.SecureRandom;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import javax.net.ssl.HttpsURLConnection;

import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;
import android.util.Base64;

/**
 * Multijugador en red de la app: lo mismo que tools/red_nativa/red_nativa.cpp (PC) y que la parte "MULTIJUGADOR EN RED" de
 * web_import.js. Habla por WebSocket con el servidor de salas de la web, guarda los botones de cada fotograma y para el
 * juego (esperar) mientras falten los de alguien. PickMe.java tiene las funciones nat_mp_* que llama el juego.
 */
public class RedNativa {
	private static final Object M = new Object();
	private static int estado = 0, yo = -1, npeers = 0, gen = 0, retraso = 4, F = 0;
	private static boolean activo = false, esperaGo = false;
	static volatile boolean pausada = false;   // la app está en segundo plano (PickMe.onPause)
	private static final ArrayDeque<String> cola = new ArrayDeque<String>();
	private static LinkedBlockingQueue<String> salida = new LinkedBlockingQueue<String>();
	private static int[] slots = new int[0];
	private static final HashMap<Integer, HashMap<Integer, Integer>> buf = new HashMap<Integer, HashMap<Integer, Integer>>();
	private static final HashMap<Integer, Integer> fuera = new HashMap<Integer, Integer>();
	private static final ArrayList<Integer> pend = new ArrayList<Integer>();
	private static double rtt = 0;
	private static long parado = 0;

	private static double ahora() { return System.nanoTime() / 1e6; }
	private static boolean es(String m, String t) { return m.startsWith("{\"t\":\"" + t + "\""); }
	private static double num(String m, int i) {
		int j = i;
		while (j < m.length() && "+-.eE0123456789".indexOf(m.charAt(j)) >= 0) j++;
		try { return Double.parseDouble(m.substring(i, j)); } catch (Exception e) { return Double.NaN; }
	}
	private static double num(String m, String k) {
		int i = m.indexOf("\"" + k + "\":");
		return i < 0 ? Double.NaN : num(m, i + k.length() + 3);
	}
	private static HashMap<Integer, Integer> de(int s) {
		HashMap<Integer, Integer> b = buf.get(s);
		if (b == null) { b = new HashMap<Integer, Integer>(); buf.put(s, b); }
		return b;
	}
	private static void deServidor(String m) {   // (con M)
		if (es(m, "pong")) { double c = num(m, "c"); if (!Double.isNaN(c)) rtt = ahora() - c; return; }
		if (es(m, "senal")) return;                // (conexión directa: solo entre navegadores)
		if (es(m, "in")) {
			double f = num(m, "f"), s = num(m, "s");
			int i = m.indexOf("\"b\":["), j = m.indexOf(']', i);
			if (Double.isNaN(f) || Double.isNaN(s) || i < 0 || j < i + 6) return;
			String[] v = m.substring(i + 5, j).split(",");
			HashMap<Integer, Integer> b = de((int) s);
			int f0 = (int) f - v.length + 1;
			for (int k = 0; k < v.length; k++) if (f0 + k >= F && !b.containsKey(f0 + k)) {
				try { b.put(f0 + k, (int) Double.parseDouble(v[k])); } catch (NumberFormatException e) { return; }
			}
			return;
		}
		if (es(m, "go")) esperaGo = false;
		else if (es(m, "sale")) {
			double s = num(m, "s"), f = num(m, "f");
			if (Double.isNaN(s)) s = num(m, "slot");
			if (!Double.isNaN(s) && !Double.isNaN(f)) fuera.put((int) s, (int) f);
		}
		else if (es(m, "sala")) {
			int i = m.lastIndexOf("\"yo\":");
			if (i >= 0) { double y = num(m, i + 5); if (!Double.isNaN(y)) yo = (int) y; }
			npeers = -1;
			for (i = m.indexOf("\"slot\":"); i >= 0; i = m.indexOf("\"slot\":", i + 1)) npeers++;
		}
		cola.add(m);
	}
	private static void fin(int g, Socket s) {
		try { if (s != null) s.close(); } catch (IOException e) { }
		synchronized (M) {
			if (g != gen || estado == 0) return;
			estado = 0;
			cola.add("{\"t\":\"desconectado\"}");
			M.notifyAll();
		}
	}
	// ---------- WebSocket ----------
	private static void trama(OutputStream o, int op, byte[] d, SecureRandom az) throws IOException {
		ByteArrayOutputStream b = new ByteArrayOutputStream(d.length + 14);
		b.write(0x80 | op);
		if (d.length < 126) b.write(0x80 | d.length);
		else if (d.length < 65536) { b.write(0x80 | 126); b.write(d.length >> 8); b.write(d.length); }
		else { b.write(0x80 | 127); for (int k = 56; k >= 0; k -= 8) b.write((int) ((long) d.length >> k)); }
		byte[] c = new byte[4];
		az.nextBytes(c);
		b.write(c);
		for (int k = 0; k < d.length; k++) b.write(d[k] ^ c[k & 3]);
		synchronized (o) { o.write(b.toByteArray()); o.flush(); }
	}
	private static int uno(InputStream i) throws IOException { int c = i.read(); if (c < 0) throw new EOFException(); return c; }
	private static void corre(String url, final int g, final LinkedBlockingQueue<String> sal) {
		Socket s = null;
		try {
			URI u = new URI(url);
			boolean seg = "wss".equals(u.getScheme());
			int p = u.getPort() > 0 ? u.getPort() : seg ? 443 : 80;
			Socket t = new Socket();
			s = t;
			t.connect(new InetSocketAddress(u.getHost(), p), 10000);
			t.setTcpNoDelay(true);
			if (seg) {
				SSLSocket x = (SSLSocket) ((SSLSocketFactory) SSLSocketFactory.getDefault()).createSocket(t, u.getHost(), p, true);
				s = x;
				x.startHandshake();
				// (SSLSocket no comprueba solo que el certificado sea de este servidor)
				if (!HttpsURLConnection.getDefaultHostnameVerifier().verify(u.getHost(), x.getSession())) throw new IOException("certificado");
			}
			final SecureRandom az = new SecureRandom();
			byte[] k = new byte[16];
			az.nextBytes(k);
			final OutputStream o = s.getOutputStream();
			o.write(("GET " + u.getRawPath() + " HTTP/1.1\r\nHost: " + u.getHost() + (u.getPort() > 0 ? ":" + p : "") + "\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: "
				+ Base64.encodeToString(k, Base64.NO_WRAP) + "\r\nSec-WebSocket-Version: 13\r\nUser-Agent: SMMWE-Web\r\n\r\n").getBytes("UTF-8"));
			o.flush();
			InputStream i = new BufferedInputStream(s.getInputStream(), 16384);
			StringBuilder cab = new StringBuilder();
			while (cab.indexOf("\r\n\r\n") < 0) { cab.append((char) uno(i)); if (cab.length() > 16384) throw new IOException("cabecera"); }
			if (!cab.toString().startsWith("HTTP/1.1 101")) throw new IOException("no es WebSocket");
			synchronized (M) { if (g != gen) { s.close(); return; } estado = 2; }
			final Socket fs = s;
			new Thread("smmwe-red-sale") { @Override public void run() {
				double tp = 0;
				try {
					while (true) {
						String m = sal.poll(250, TimeUnit.MILLISECONDS);
						synchronized (M) { if (g != gen || estado == 0) break; }
						if (m == null) { if (ahora() - tp < 1000) continue; }
						if (m != null) trama(o, 1, m.getBytes("UTF-8"), az);
						if (ahora() - tp >= 1000) { tp = ahora(); trama(o, 1, ("{\"t\":\"ping\",\"c\":" + (long) tp + "}").getBytes("UTF-8"), az); }
					}
				} catch (Exception e) { }
				fin(g, fs);
			} }.start();
			ByteArrayOutputStream msg = new ByteArrayOutputStream();
			while (true) {
				int a = uno(i), b = uno(i), op = a & 15;
				long n = b & 127;
				if (n == 126) n = (uno(i) << 8) | uno(i);
				else if (n == 127) { n = 0; for (int q = 0; q < 8; q++) n = (n << 8) | uno(i); }
				if (n < 0 || n > 8000000) throw new IOException("mensaje enorme");
				byte[] d = new byte[(int) n];
				for (int q = 0; q < d.length; ) { int r = i.read(d, q, d.length - q); if (r < 0) throw new EOFException(); q += r; }
				if (op == 8) break;
				if (op == 9) { trama(o, 10, d, az); continue; }
				if (op > 2) continue;
				msg.write(d);
				if ((a & 0x80) == 0) continue;
				String m = msg.toString("UTF-8");
				msg.reset();
				synchronized (M) { if (g != gen) break; deServidor(m); M.notifyAll(); }
			}
		} catch (Exception e) { android.util.Log.i("yoyo", "red: " + e); }
		fin(g, s);
	}
	// ---------- Lo que llama el juego ----------
	// Para probar con un servidor local: adb shell setprop debug.smmwe.mp ws://10.0.2.2:8799/api/mp
	static String prop(String k) {
		try { return (String) Class.forName("android.os.SystemProperties").getMethod("get", String.class).invoke(null, "debug.smmwe." + k); }
		catch (Exception e) { return ""; }
	}
	static double conectar(String dir) {
		final String otra = prop("mp"), url = otra.isEmpty() ? dir : otra;
		synchronized (M) {
			final int g = ++gen;
			final LinkedBlockingQueue<String> q = new LinkedBlockingQueue<String>();
			salida = q; estado = 1; cola.clear(); npeers = 0;
			new Thread("smmwe-red") { @Override public void run() { corre(url, g, q); } }.start();
		}
		return 1;
	}
	static double estado() { synchronized (M) { return estado; } }
	static double enviar(String t) { synchronized (M) { if (estado == 2) salida.add(t); } return 1; }
	static String recibir() { synchronized (M) { return cola.isEmpty() ? "" : cola.poll(); } }
	static double cerrar() { synchronized (M) { gen++; estado = 0; activo = esperaGo = false; cola.clear(); npeers = 0; M.notifyAll(); } return 1; }
	static double retraso() { synchronized (M) { return Math.max(4, Math.min(10, (int) Math.ceil(rtt / 16.7) + 3)); } }
	static double ping() { synchronized (M) { return Math.round(rtt); } }
	static double empezar(double y, String s, double r) {
		synchronized (M) {
			yo = (int) y; retraso = Math.max(2, (int) r); F = 0; parado = 0; buf.clear(); fuera.clear(); pend.clear();
			ArrayList<Integer> l = new ArrayList<Integer>();
			for (String q : s.split(",")) if (q.length() > 0) l.add(Integer.parseInt(q));
			slots = new int[l.size()];
			for (int k = 0; k < slots.length; k++) { slots[k] = l.get(k); for (int f = 0; f < retraso; f++) de(slots[k]).put(f, 0); }
			activo = true; esperaGo = false;
		}
		return 1;
	}
	static double esperarGo() { synchronized (M) { esperaGo = true; } return 1; }
	static double terminar() { synchronized (M) { activo = esperaGo = false; M.notifyAll(); } return 1; }
	static double activo() { synchronized (M) { return activo ? 1 : 0; } }
	static double frame() { synchronized (M) { return F; } }
	private static boolean listo() {
		if (!activo || estado == 0) return true;
		if (esperaGo) return false;
		for (int s : slots) {
			Integer fu = fuera.get(s);
			HashMap<Integer, Integer> b = de(s);
			if ((fu != null && F > fu) || b.containsKey(F)) continue;
			if (fu != null && parado != 0 && System.currentTimeMillis() - parado > 1500) {   // se fue y sus últimos botones no llegaron
				for (int f = F; f <= fu; f++) if (!b.containsKey(f)) b.put(f, 0);
				continue;
			}
			if (parado == 0) parado = System.currentTimeMillis();
			return false;
		}
		parado = 0;
		return true;
	}
	// Para el juego hasta tener los botones de todos. Si la app pasa a segundo plano mientras espera, se sale de la
	// partida (Android cierra las apps que se quedan paradas)
	static double esperar() {
		synchronized (M) {
			long t = System.currentTimeMillis();
			while (!listo()) {
				if (pausada && System.currentTimeMillis() - t > 1000) { gen++; estado = 0; activo = esperaGo = false; cola.add("{\"t\":\"desconectado\"}"); break; }
				try { M.wait(20); } catch (InterruptedException e) { break; }
			}
		}
		return 1;
	}
	static double avanzar() {
		synchronized (M) { F++; for (HashMap<Integer, Integer> b : buf.values()) b.remove(F - 240); return F; }
	}
	static Boolean bot;
	static double local(double bits) {
		synchronized (M) {
			if (bot == null) bot = !prop("bot").isEmpty();       // (para probar: juega solo, igual que SMMWE_MP_BOT en PC)
			if (bot) {
				int h = (F / 23 + 1) * (int) 2654435761L ^ (yo + 1) * 40503; h ^= h >>> 13;
				bits = (Integer.remainderUnsigned(h, 9) != 0 ? 1 : 2) + ((h >>> 5 & 1) != 0 ? 16 : 0) + ((h >>> 7 & 1) != 0 ? 64 : 0) + ((h >>> 9 & 15) == 3 ? 8 : 0);
				if (F < 300) bits = 0;
			}
			int f = F + retraso;
			de(yo).put(f, (int) bits);
			pend.add((int) bits);
			if (pend.size() < 2) return 1;           // de dos en dos: la mitad de mensajes al servidor
			StringBuilder t = new StringBuilder("{\"t\":\"in\",\"f\":" + f + ",\"b\":[");
			for (int k = 0; k < pend.size(); k++) t.append(k > 0 ? "," : "").append(pend.get(k));
			pend.clear();
			if (estado == 2) salida.add(t.append("]}").toString());
		}
		return 1;
	}
	static double bits(double s, double f) {
		synchronized (M) {
			Integer fu = fuera.get((int) s);
			if (fu != null && f > fu) return -1;
			Integer b = de((int) s).get((int) f);
			return b == null ? 0 : b;
		}
	}
}
