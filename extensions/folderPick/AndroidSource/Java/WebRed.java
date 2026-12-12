package ${YYAndroidPackageName};

import android.app.Activity;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.MimeTypeMap;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

/**
 * Multijugador en red de la APK: la versión web del juego, integrada en la propia APK (carpeta
 * assets/web, la mete tools/build_android.sh), en una WebView (Chromium). La partida en red necesita
 * el motor web para ir igual en todos los aparatos; así la APK juega con la web en el mismo servidor.
 * Los archivos se sirven desde https://appassets.androidplatform.net/ (nada se descarga de internet).
 * Si un archivo no está en assets/web se busca en assets/ (los sonidos que ya trae el juego nativo).
 * La web recibe window.SMMWEApk: datos() (sesión, personaje e idioma en JSON) y cerrar().
 */
public class WebRed extends Activity {
	static final String HOST = "appassets.androidplatform.net";
	private WebView web;
	private String datos = "";

	public class Puente {
		@JavascriptInterface public String datos() { return datos; }
		@JavascriptInterface public void cerrar() {
			runOnUiThread(new Runnable() { public void run() { finish(); } });
		}
	}

	@Override
	protected void onCreate(Bundle estado) {
		super.onCreate(estado);
		String d = getIntent().getStringExtra("datos");
		if (d != null) datos = d;
		getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON | WindowManager.LayoutParams.FLAG_FULLSCREEN);
		if (Build.VERSION.SDK_INT >= 28) {
			WindowManager.LayoutParams p = getWindow().getAttributes();
			p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
			getWindow().setAttributes(p);
		}
		web = new WebView(this);
		web.setBackgroundColor(0xFF000000);
		setContentView(web);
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
				return servir(url);
			}
			@Override
			public boolean shouldOverrideUrlLoading(WebView vista, WebResourceRequest peticion) {
				return !HOST.equals(peticion.getUrl().getHost());
			}
		});
		web.loadUrl("https://" + HOST + "/index.html");
	}

	private InputStream abrir(String ruta) throws IOException {
		try { return getAssets().open("web/" + ruta); }
		catch (IOException e) {
			int b = ruta.lastIndexOf('/');
			return getAssets().open(b >= 0 ? ruta.substring(b + 1) : ruta);
		}
	}

	private WebResourceResponse servir(Uri url) {
		String ruta = url.getPath();
		if (ruta == null || ruta.isEmpty() || ruta.endsWith("/")) ruta = (ruta == null ? "/" : ruta) + "index.html";
		while (ruta.startsWith("/")) ruta = ruta.substring(1);
		Map<String, String> cab = new HashMap<>();
		cab.put("Access-Control-Allow-Origin", "*");
		try {
			WebResourceResponse r = new WebResourceResponse(tipo(ruta), null, abrir(ruta));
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

	@SuppressWarnings("deprecation")
	private void ocultarBarras() {
		getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
				| View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
				| View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
				| View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
	}

	@Override public void onWindowFocusChanged(boolean foco) { super.onWindowFocusChanged(foco); if (foco) ocultarBarras(); }
	@Override protected void onPause() { super.onPause(); if (web != null) web.onPause(); }
	@Override protected void onResume() { super.onResume(); if (web != null) web.onResume(); ocultarBarras(); }

	// Atrás del móvil = Escape en el juego (la web vuelve atrás en sus menús y, desde el menú del
	// multijugador en red, llama a SMMWEApk.cerrar())
	@Override
	@SuppressWarnings("deprecation")
	public void onBackPressed() {
		web.evaluateJavascript("(function(){if(typeof keyboard_key_press==='function'){keyboard_key_press(27);"
				+ "setTimeout(function(){keyboard_key_release(27);},100);}})()", null);
	}

	@Override
	protected void onDestroy() {
		if (web != null) {
			try { web.loadUrl("about:blank"); web.destroy(); } catch (Throwable e) { Log.i("yoyo", "WebRed: " + e); }
		}
		super.onDestroy();
	}
}
