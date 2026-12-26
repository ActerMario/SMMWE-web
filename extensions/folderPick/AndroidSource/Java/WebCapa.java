package ${YYAndroidPackageName};

import android.app.Activity;
import android.content.Context;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.ViewGroup;
import android.webkit.JavascriptInterface;
import android.webkit.MimeTypeMap;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

/**
 * Multijugador en red de la APK, dentro de la misma ventana del juego nativo: la versión web
 * integrada (assets/web) en una WebView puesta encima del juego. Se carga invisible nada más abrir la
 * app (así no se ve ni la advertencia ni el «cargando») y al entrar en el multijugador en red solo se
 * hace visible; al salir se vuelve a esconder. Escondida no recibe toques ni teclas y la web se calla
 * (pregunta visible() por window.SMMWEApk).
 */
public class WebCapa {
	static final String HOST = "appassets.androidplatform.net";
	private static final Handler hilo = new Handler(Looper.getMainLooper());
	private static CapaWeb web;
	private static volatile boolean visible = false;
	private static volatile String datos = "";
	private static volatile String destino = "";

	/** WebView que, escondida, deja pasar los toques al juego de debajo */
	static class CapaWeb extends WebView {
		CapaWeb(Context c) { super(c); }
		@Override public boolean dispatchTouchEvent(MotionEvent ev) { return visible && super.dispatchTouchEvent(ev); }
		@Override public boolean onGenericMotionEvent(MotionEvent ev) { return visible && super.onGenericMotionEvent(ev); }
	}

	public static class Puente {
		@JavascriptInterface public String datos() { return datos; }
		@JavascriptInterface public void cerrar() { hilo.post(new Runnable() { public void run() { ocultar(); } }); }
		/** Un botón del menú principal: se cierra la web y la app nativa va a esa pantalla */
		@JavascriptInterface public void irA(String d) { destino = d == null ? "" : d; cerrar(); }
		@JavascriptInterface public boolean visible() { return visible; }
		@JavascriptInterface public boolean esTele() { return PickMe.esTele(); }
	}

	static boolean estaVisible() { return visible; }
	static String leerDestino() { String d = destino; destino = ""; return d; }

	/** Crea la WebView escondida y empieza a cargar la web (una sola vez) */
	static void precargar(final Activity act, final String d) {
		if (d != null) datos = d;
		hilo.post(new Runnable() { public void run() {
			if (web != null) return;
			try {
				web = new CapaWeb(act);
				web.setBackgroundColor(0xFF000000);
				WebSettings s = web.getSettings();
				s.setJavaScriptEnabled(true);
				s.setDomStorageEnabled(true);
				s.setDatabaseEnabled(true);
				s.setMediaPlaybackRequiresUserGesture(false);
				s.setLoadWithOverviewMode(true);
				s.setUseWideViewPort(true);
				s.setSupportZoom(false);
				s.setBuiltInZoomControls(false);
				s.setAllowFileAccess(false);
				s.setAllowContentAccess(false);
				s.setTextZoom(100);
				web.addJavascriptInterface(new Puente(), "SMMWEApk");
				web.setWebChromeClient(new WebChromeClient());
				web.setWebViewClient(new WebViewClient() {
					@Override
					public WebResourceResponse shouldInterceptRequest(WebView vista, WebResourceRequest peticion) {
						Uri url = peticion.getUrl();
						if (!HOST.equals(url.getHost())) return null;
						return servir(act, url);
					}
					@Override
					public boolean shouldOverrideUrlLoading(WebView vista, WebResourceRequest peticion) {
						return !HOST.equals(peticion.getUrl().getHost());
					}
				});
				web.setAlpha(0f);
				web.setFocusable(false);
				web.setFocusableInTouchMode(false);
				act.addContentView(web, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
				web.loadUrl("https://" + HOST + "/index.html");
			} catch (Throwable e) { Log.i("yoyo", "WebCapa: " + e); web = null; }
		}});
	}

	/** Enseña la web (con la sesión, el personaje y el idioma de ahora) */
	static void mostrar(final Activity act, String d) {
		if (d != null) datos = d;
		if (web == null) precargar(act, d);
		hilo.post(new Runnable() { public void run() {
			if (web == null) return;
			destino = "";
			visible = true;
			web.bringToFront();
			web.setAlpha(1f);
			web.setFocusable(true);
			web.setFocusableInTouchMode(true);
			web.requestFocus();
		}});
	}

	static void ocultar() {
		visible = false;
		if (web == null) return;
		web.setAlpha(0f);
		web.clearFocus();
		web.setFocusable(false);
		web.setFocusableInTouchMode(false);
	}

	/** Teclas con la web a la vista: van a ella; Atrás la hace volver (como Escape en la web) */
	static boolean tecla(KeyEvent ev) {
		if (!visible || web == null) return false;
		if (ev.getKeyCode() == KeyEvent.KEYCODE_BACK) {
			if (ev.getAction() == KeyEvent.ACTION_UP)
				web.evaluateJavascript("window.web_apk_atras && window.web_apk_atras()", null);
			return true;
		}
		web.dispatchKeyEvent(ev);
		return true;
	}

	private static InputStream abrir(Activity act, String ruta) throws IOException {
		try { return act.getAssets().open("web/" + ruta); }
		catch (IOException e) {
			int b = ruta.lastIndexOf('/');
			return act.getAssets().open(b >= 0 ? ruta.substring(b + 1) : ruta);
		}
	}

	private static WebResourceResponse servir(Activity act, Uri url) {
		String ruta = url.getPath();
		if (ruta == null || ruta.isEmpty() || ruta.endsWith("/")) ruta = (ruta == null ? "/" : ruta) + "index.html";
		while (ruta.startsWith("/")) ruta = ruta.substring(1);
		Map<String, String> cab = new HashMap<>();
		cab.put("Access-Control-Allow-Origin", "*");
		try {
			WebResourceResponse r = new WebResourceResponse(tipo(ruta), null, abrir(act, ruta));
			r.setResponseHeaders(cab);
			return r;
		} catch (IOException e) {
			return new WebResourceResponse("text/plain", "utf-8", 404, "Not Found", cab, new ByteArrayInputStream(new byte[0]));
		}
	}

	private static String tipo(String ruta) {
		int punto = ruta.lastIndexOf('.');
		String ext = punto >= 0 ? ruta.substring(punto + 1).toLowerCase() : "";
		switch (ext) {
			case "html": return "text/html";
			case "js": return "text/javascript";
			case "css": return "text/css";
			case "json": return "application/json";
			case "png": return "image/png";
			case "ogg": return "audio/ogg";
			case "mp3": return "audio/mpeg";
			case "wav": return "audio/wav";
			case "ttf": return "font/ttf";
		}
		String t = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext);
		return t != null ? t : "application/octet-stream";
	}
}
