package com.actermario;
import android.app.Activity;
import java.io.*;
// Quitar y poner los gráficos HD sin reiniciar (ver cambia_hd.h). Lo copia tools/build_android.sh
public class CambiaHD {
	static boolean leido, hay;
	static native int pon(byte[] fichas, int hd);
	public static double pon(Activity a, double v) {
		byte[] d = null;
		if (!leido) {
			leido = true;
			try (InputStream e = a.getAssets().open("hdsd.dat")) {
				System.loadLibrary("cambiahd");
				ByteArrayOutputStream s = new ByteArrayOutputStream(1 << 20);
				byte[] b = new byte[65536];
				for (int n; (n = e.read(b)) > 0; ) s.write(b, 0, n);
				d = s.toByteArray(); hay = true;
			} catch (Throwable t) { android.util.Log.i("smmwe", "sin cambio de HD: " + t); }
		}
		int k = hay ? pon(d, (int) v) : 0;
		android.util.Log.i("smmwe", "HD " + (int) v + ": " + k);
		return k;
	}
}
