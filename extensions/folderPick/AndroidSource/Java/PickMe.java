/*****************************************************************************************

folderPick extension for Android by Tom Traggis @ Roadhammer Gaming

this extension will allow you to make up to 4 folders that you can name in the main storage 
area of the users Android device and return the address of the folders. You can then use this 
address to save pictures or text created either by you or the user through your own code.

How to use:

There is no need to use an async event in your project! Just use a script, or a code in an alarm/
mouse pressed/ key pressed event etc, and simply call getDire1("Your_main_folder"); to make
1 folder, getDire2("Your_main_folder", "Your sub folder"); to make 2 folders, 
getDire3("Your_main_folder", "Your sub folder 1", "Your sub folder2"); to make 3 folders, and
if you need 4 folders getDire4("Your_main_folder", "Your sub folder 1", "Your sub folder2", "Your sub folder3");
from GameMaker: Studio Then you can use the result variable(s) in any operations you wish. 
Example:

//step event example
if(mouse_check_button_released(mb_left))
{
global.files = getDire2("Company name", "Game name");// Name your folders here
screen_save(global.files+"/Screenshot.png");// Put a FORWARD slash before your save name, 
//and the filetype after (.png, .txt). Also you don't need to use working_directory+
}

An example game is also included, import the project as a .gmz to use!

Author: Tom Traggis
Contact: RoadhammerGaming@gmail.com
Website: http://roadhammergaming.blogspot.com/p/news.html
Google Play: https://play.google.com/store/search?q=roadhammer%20gaming&hl=en

******************************************************************************************/

package ${YYAndroidPackageName};//Import the GM:S stuff
import ${YYAndroidPackageName}.R;
import com.yoyogames.runner.RunnerJNILib;

import android.util.Log;//Import android librarys
import java.io.File;
import java.io.FileReader;
import java.io.BufferedReader;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.lang.String;
import android.content.Context;
import android.os.Environment;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import android.content.pm.PackageManager;
import android.Manifest;
import android.os.Build;
import android.content.Intent;
import android.content.BroadcastReceiver;
import android.media.MediaScannerConnection;
import android.media.MediaScannerConnection.MediaScannerConnectionClient;
import static android.content.Intent.ACTION_MEDIA_SCANNER_SCAN_FILE;
import static android.net.Uri.fromFile;
import android.net.Uri;
import android.app.Activity;
import android.view.InputDevice;
import android.view.MotionEvent;
import android.view.KeyEvent;

public class PickMe extends ExtensionBase 
{
private static String msg;// Initialize the variables
private static String state;
private static File Root;
private static String fileNew;
private static File folder;
int Get_Permission = 20;

    	public String getDire1(String arg0)
	{
		        state = Environment.getExternalStorageState();
        if (Environment.MEDIA_MOUNTED.equals(state)) { // If the storage is not being used or removed
            Root = Environment.getExternalStorageDirectory();//Get the path to main storage area
            folder = new File(Root.getAbsolutePath() + "/" +arg0 + "/");//Put together and add new folder
			if (!folder.exists()) {// Make the folders if they don't allready exist
                folder.mkdirs();}		
		        msg = folder.toString();//Get the final address
			}
        	String myString = msg;
        	Log.i("yoyo", myString);

        	return myString;//Return the final folder address to GM:S
    }
	    	public String getDire2(String arg0, String arg1)
	{
		        state = Environment.getExternalStorageState();
        if (Environment.MEDIA_MOUNTED.equals(state)) { // If the storage is not being used or removed
            Root = Environment.getExternalStorageDirectory();//Get the path to main storage area
            folder = new File(Root.getAbsolutePath() + "/" +arg0 + "/" + arg1 + "/");//Put together and add new folders
			if (!folder.exists()) {// Make the folders if they don't allready exist
                folder.mkdirs();}		
		        msg = folder.toString();//Get the final address
			}
        	String myString = msg;
        	Log.i("yoyo", myString);

        	return myString;//Return the final folder address to GM:S
    }
	    	public String getDire3(String arg0, String arg1, String arg2)
	{
		        state = Environment.getExternalStorageState();
        if (Environment.MEDIA_MOUNTED.equals(state)) { // If the storage is not being used or removed
            Root = Environment.getExternalStorageDirectory();//Get the path to main storage area
            folder = new File(Root.getAbsolutePath() + "/" +arg0 + "/" + arg1 + "/" + arg2 + "/");//Put together and add new folders
			if (!folder.exists()) {// Make the folders if they don't allready exist
                folder.mkdirs();}		
		        msg = folder.toString();//Get the final address
			}
        	String myString = msg;
        	Log.i("yoyo", myString);

        	return myString;//Return the final folder address to GM:S
    }
	    	public String getDire4(String arg0, String arg1, String arg2, String arg3)
	{
		        state = Environment.getExternalStorageState();
        if (Environment.MEDIA_MOUNTED.equals(state)) { // If the storage is not being used or removed
            Root = Environment.getExternalStorageDirectory();//Get the path to main storage area
            folder = new File(Root.getAbsolutePath() + "/" +arg0 + "/" + arg1 + "/" +arg2 + "/" + arg3 + "/");//Put together and add new folders
			if (!folder.exists()) {// Make the folders if they don't allready exist
                folder.mkdirs();}		
		        msg = folder.toString();//Get the final address
			}
        	String myString = msg;
        	Log.i("yoyo", myString);

        	return myString;//Return the final folder address to GM:S
    }

    public final void osNotice(String fupdate)//Notify the OS that there's a new media file available
    {
		Log.i("yoyo", "New file to alert os-  "+fupdate);
		String alert = Environment.getExternalStorageState();
        if (Environment.MEDIA_MOUNTED.equals(alert)) 
		
		{
		Root = Environment.getExternalStorageDirectory();
		File file = new File(Root.getAbsolutePath() + "/" +fupdate);
		String abs = file.toString();
		Log.i("yoyo", "File ready to send- "+abs);
		RunnerActivity.CurrentActivity.sendBroadcast(new Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE, Uri.fromFile(file)));
        		Log.i("yoyo", "Updated sucessfully! "+abs);
		}
		else
        Log.i("yoyo", "Could not update file-  "+fupdate);
    }
		   
		   		public void WriteExtStor()// get permissions android M, call at game start!
	{
		if (android.os.Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
		{
            ActivityCompat.requestPermissions(RunnerActivity.CurrentActivity, new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE}, Get_Permission);
		}
    }
	
	public double ChkWriteExtStor()
	{
		if(ContextCompat.checkSelfPermission(RunnerActivity.CurrentActivity,Manifest.permission.WRITE_EXTERNAL_STORAGE)==0)
		return(1);
		return(0);
	}
	
			public void MountFile()
	{
		if (android.os.Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
		{
            ActivityCompat.requestPermissions(RunnerActivity.CurrentActivity, new String[]{Manifest.permission.MOUNT_UNMOUNT_FILESYSTEMS}, Get_Permission);
		}
    }
	
	public double ChkMountFile()
	{
		if(ContextCompat.checkSelfPermission(RunnerActivity.CurrentActivity,Manifest.permission.MOUNT_UNMOUNT_FILESYSTEMS)==0)
		return(1);
		return(0);
	}

	// ---------------------------------------------------------------------------------------
	// Actualizador del APK (SMMWE Web): mira el último release de GitHub y, si es más nuevo que
	// la versión instalada, pregunta si actualizar, descarga el APK de la misma variante
	// (desde la 4.0.0, "64bits" o "32bits", según el móvil) y abre el instalador de Android.
	// Desde GML: apkBuscarActualizacion(version_actual, idioma, url_api)
	// ---------------------------------------------------------------------------------------
	private static boolean apkBuscando = false;

	// Android TV: el banner con el gorro de Navidad en diciembre y el normal el resto del año, como la
	// imagen de la web en Discord. Son dos alias de la actividad (los añade tools/build_android.sh), cada
	// uno con su banner; se deja activo el que toca
	private static void apkBannerSegunFecha()
	{
		try {
			Activity act = RunnerActivity.CurrentActivity;
			android.content.pm.PackageManager pm = act.getPackageManager();
			boolean navidad = java.util.Calendar.getInstance().get(java.util.Calendar.MONTH) == java.util.Calendar.DECEMBER;
			String paq = act.getPackageName();
			android.content.ComponentName normal = new android.content.ComponentName(paq, paq + ".BannerNormal");
			android.content.ComponentName nav = new android.content.ComponentName(paq, paq + ".BannerNavidad");
			int si = android.content.pm.PackageManager.COMPONENT_ENABLED_STATE_ENABLED;
			int no = android.content.pm.PackageManager.COMPONENT_ENABLED_STATE_DISABLED;
			int quiero_nav = navidad ? si : no;
			if (pm.getComponentEnabledSetting(nav) == quiero_nav) return;
			// primero se activa el nuevo y luego se quita el otro, para que nunca se quede sin ninguno
			pm.setComponentEnabledSetting(navidad ? nav : normal, si, android.content.pm.PackageManager.DONT_KILL_APP);
			pm.setComponentEnabledSetting(navidad ? normal : nav, no, android.content.pm.PackageManager.DONT_KILL_APP);
		} catch (Throwable e) { Log.i("yoyo", "Banner: " + e); }
	}

	// Ajustes -> Pantalla: 1 16:9 con franjas, 2 4:3, 3 estirada, 4 completa sin estirar (scr_suave: apk_pantalla_paso).
	// Se cambia el tamaño de la vista del juego dentro de la pantalla. Si se ve más de los 384x216 (_dx, _dy píxeles
	// de más a cada lado), los toques se pasan a la medida de siempre: el motor cuenta 384x216 en toda la vista
	private static int pantModo = 1;
	private static volatile int pantAncho = 0, pantAlto = 0;
	private static volatile float pantDx = 0, pantDy = 0;
	private static boolean pantPuesta = false;

	private static void pantColocar()
	{
		Activity act = RunnerActivity.CurrentActivity;
		final android.view.View v = act.findViewById(R.id.demogl);
		if (v == null || !(v.getParent() instanceof android.view.View)) return;
		final android.view.View padre = (android.view.View) v.getParent();
		if (!pantPuesta)
		{
			pantPuesta = true;
			act.getWindow().getDecorView().setBackgroundColor(0xFF000000);
			padre.addOnLayoutChangeListener(new android.view.View.OnLayoutChangeListener() {
				public void onLayoutChange(android.view.View p, int l, int t, int r, int b, int ol, int ot, int or, int ob) {
					if (r - l != or - ol || b - t != ob - ot) p.post(new Runnable() { public void run() { pantColocar(); } });
				}
			});
			v.setOnTouchListener(new android.view.View.OnTouchListener() {
				public boolean onTouch(android.view.View w, MotionEvent e) { pantToque(w, e); return false; }
			});
			v.setOnGenericMotionListener(new android.view.View.OnGenericMotionListener() {
				public boolean onGenericMotion(android.view.View w, MotionEvent e) { if ((e.getSource() & InputDevice.SOURCE_CLASS_POINTER) != 0) pantToque(w, e); return false; }
			});
		}
		int pw = padre.getWidth(), ph = padre.getHeight();
		if (pw <= 0 || ph <= 0 || pw < ph) return;
		if (pw == pantAncho && ph < pantAlto * 3 / 4) return;   // el teclado abierto: no se encoge el juego
		pantAncho = pw;
		pantAlto = ph;
		int w = pw, h = ph;
		if (pantModo == 1 || pantModo == 2)
		{
			float r = pantModo == 1 ? 16f / 9f : 4f / 3f;
			if (pw > ph * r) w = Math.round(ph * r); else h = Math.round(pw / r);
		}
		android.view.ViewGroup.LayoutParams lp = v.getLayoutParams();
		if (lp.width == w && lp.height == h) return;
		v.setLayoutParams(new android.widget.FrameLayout.LayoutParams(w, h, android.view.Gravity.CENTER));
	}

	private static void pantToque(android.view.View v, MotionEvent e)
	{
		float dx = pantDx, dy = pantDy;
		if (dx == 0 && dy == 0) return;
		android.graphics.Matrix m = new android.graphics.Matrix();
		m.setScale((384 + 2 * dx) / 384, (216 + 2 * dy) / 216);
		m.postTranslate(-dx * v.getWidth() / 384, -dy * v.getHeight() / 216);
		e.transform(m);
	}

	public double apkPantalla(double modo, double dx, double dy)
	{
		final int m = (int) modo;
		pantDx = (float) dx;
		pantDy = (float) dy;
		RunnerActivity.CurrentActivity.runOnUiThread(new Runnable() {
			public void run() { pantModo = m; try { pantColocar(); } catch (Throwable e) { Log.i("yoyo", "Pantalla: " + e); } }
		});
		return 1;
	}
	public double apkPantallaAncho() { return pantAncho; }
	public double apkPantallaAlto() { return pantAlto; }

	public double apkBuscarActualizacion(String version, double idioma, String urlApi)
	{
		if (apkBuscando) return 0;
		apkBuscando = true;
		apkBannerSegunFecha();
		final String actual = version;
		final int idi = (int) idioma;
		final String api = urlApi;
		new Thread(new Runnable() {
			public void run() {
				try { apkBuscar(actual, idi, api); }
				catch (Throwable e) { Log.i("yoyo", "Actualizador: " + e); }
			}
		}).start();
		return 1;
	}

	private static String apkTexto(int idioma, String es, String en, String pt, String it)
	{
		if (idioma == 0) return es;
		if (idioma == 2) return pt;
		if (idioma == 3) return it;
		return en;
	}

	// >0 si a es más nueva que b ("1.4.10" > "1.4.9"; se ignora una "V" delante)
	private static int apkComparar(String a, String b)
	{
		String[] x = a.replaceAll("[^0-9.]", "").split("\\.");
		String[] y = b.replaceAll("[^0-9.]", "").split("\\.");
		for (int i = 0; i < Math.max(x.length, y.length); i++)
		{
			int p = 0, q = 0;
			try { if (i < x.length && x[i].length() > 0) p = Integer.parseInt(x[i]); } catch (Exception e) {}
			try { if (i < y.length && y[i].length() > 0) q = Integer.parseInt(y[i]); } catch (Exception e) {}
			if (p != q) return p - q;
		}
		return 0;
	}

	private static void apkBuscar(String actual, final int idioma, String api) throws Exception
	{
		final Activity act = RunnerActivity.CurrentActivity;
		if (act == null) return;
		java.net.HttpURLConnection c = (java.net.HttpURLConnection) new java.net.URL(api).openConnection();
		c.setRequestProperty("User-Agent", "SMMWE-Web-Android");
		c.setRequestProperty("Accept", "application/vnd.github+json");
		c.setConnectTimeout(10000);
		c.setReadTimeout(15000);
		if (c.getResponseCode() != 200) { Log.i("yoyo", "Actualizador: HTTP " + c.getResponseCode()); return; }
		StringBuilder sb = new StringBuilder();
		BufferedReader br = new BufferedReader(new java.io.InputStreamReader(c.getInputStream(), "UTF-8"));
		String linea;
		while ((linea = br.readLine()) != null) sb.append(linea).append('\n');
		br.close();
		org.json.JSONObject j = new org.json.JSONObject(sb.toString());
		final String tag = j.optString("tag_name", "");
		Log.i("yoyo", "Actualizador: instalada " + actual + ", última " + tag);
		if (tag.length() == 0 || apkComparar(tag, actual) <= 0) return;
		String variante = Build.SUPPORTED_64_BIT_ABIS.length > 0 ? "64bits" : "32bits";
		org.json.JSONArray assets = j.optJSONArray("assets");
		String url = null;
		if (assets != null)
			for (int i = 0; i < assets.length(); i++)
			{
				org.json.JSONObject a = assets.getJSONObject(i);
				String n = a.optString("name", "").toLowerCase();
				if (n.endsWith(".apk") && n.contains(variante)) { url = a.optString("browser_download_url", null); break; }
			}
		if (url == null) { Log.i("yoyo", "Actualizador: el release " + tag + " no tiene APK '" + variante + "'"); return; }
		final String urlApk = url;
		act.runOnUiThread(new Runnable() {
			public void run() {
				new android.app.AlertDialog.Builder(act)
					.setTitle(apkTexto(idioma, "Nueva versión", "New version", "Nova versão", "Nuova versione") + " " + tag)
					.setMessage(apkTexto(idioma,
						"Hay una versión nueva de SMMWE Web. ¿Descargarla e instalarla ahora? Tus niveles y ajustes se conservan.",
						"A new version of SMMWE Web is available. Download and install it now? Your levels and settings are kept.",
						"Há uma nova versão do SMMWE Web. Baixar e instalar agora? Seus níveis e ajustes são mantidos.",
						"È disponibile una nuova versione di SMMWE Web. Scaricarla e installarla ora? Livelli e impostazioni restano."))
					.setPositiveButton(apkTexto(idioma, "Actualizar", "Update", "Atualizar", "Aggiorna"), new android.content.DialogInterface.OnClickListener() {
						public void onClick(android.content.DialogInterface d, int w) { apkDescargar(act, urlApk, tag, idioma, 1); }
					})
					.setNegativeButton(apkTexto(idioma, "Ahora no", "Not now", "Agora não", "Non ora"), null)
					.show();
			}
		});
	}

	private static void apkDescargar(final Activity act, final String url, final String tag, final int idioma, final int intento)
	{
		try
		{
			final android.app.DownloadManager dm = (android.app.DownloadManager) act.getSystemService(Context.DOWNLOAD_SERVICE);
			String nombre = "SMMWE-Web-" + tag.replaceAll("[^0-9A-Za-z.]", "") + ".apk";
			File dir = act.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS);
			if (dir != null)
			{
				File[] viejos = dir.listFiles();
				if (viejos != null) for (File f : viejos) if (f.getName().endsWith(".apk")) f.delete();
			}
			android.app.DownloadManager.Request r = new android.app.DownloadManager.Request(Uri.parse(url));
			r.setTitle("SMMWE Web " + tag);
			r.setMimeType("application/vnd.android.package-archive");
			r.setNotificationVisibility(android.app.DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
			r.setDestinationInExternalFilesDir(act, Environment.DIRECTORY_DOWNLOADS, nombre);
			final long id = dm.enqueue(r);
			if (intento == 1) android.widget.Toast.makeText(act, apkTexto(idioma, "Descargando la actualización...", "Downloading the update...",
				"Baixando a atualização...", "Download dell'aggiornamento..."), android.widget.Toast.LENGTH_LONG).show();
			BroadcastReceiver rec = new BroadcastReceiver() {
				public void onReceive(Context ctx, Intent in) {
					if (in.getLongExtra(android.app.DownloadManager.EXTRA_DOWNLOAD_ID, -1) != id) return;
					try { ctx.unregisterReceiver(this); } catch (Exception e) {}
					android.database.Cursor cur = dm.query(new android.app.DownloadManager.Query().setFilterById(id));
					boolean ok = false;
					if (cur != null)
					{
						if (cur.moveToFirst())
							ok = cur.getInt(cur.getColumnIndexOrThrow(android.app.DownloadManager.COLUMN_STATUS)) == android.app.DownloadManager.STATUS_SUCCESSFUL;
						cur.close();
					}
					if (!ok)
					{
						Log.i("yoyo", "Actualizador: la descarga falló (intento " + intento + ")");
						dm.remove(id);
						if (intento < 3) apkDescargar(act, url, tag, idioma, intento + 1);
						else android.widget.Toast.makeText(act, apkTexto(idioma, "No se pudo descargar la actualización. Se volverá a intentar al abrir el juego.",
							"The update could not be downloaded. It will be tried again next time you open the game.",
							"Não foi possível baixar a atualização. Será tentado de novo ao abrir o jogo.",
							"Impossibile scaricare l'aggiornamento. Si riproverà alla prossima apertura."), android.widget.Toast.LENGTH_LONG).show();
						return;
					}
					Uri uri = dm.getUriForDownloadedFile(id);
					Intent inst = new Intent(Intent.ACTION_VIEW);
					inst.setDataAndType(uri, "application/vnd.android.package-archive");
					inst.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
					act.startActivity(inst);
				}
			};
			android.content.IntentFilter f = new android.content.IntentFilter(android.app.DownloadManager.ACTION_DOWNLOAD_COMPLETE);
			if (Build.VERSION.SDK_INT >= 33) act.getApplicationContext().registerReceiver(rec, f, Context.RECEIVER_EXPORTED);
			else act.getApplicationContext().registerReceiver(rec, f);
		}
		catch (Throwable e) { Log.i("yoyo", "Actualizador: " + e); }
	}

	// ---------------------------------------------------------------------------------------
	// Multijugador en red: abre la versión web integrada en la APK (WebRed, una WebView) con los
	// datos de la sesión en JSON. Desde GML: apkAbrirRed(json)
	// ---------------------------------------------------------------------------------------
	// Carga la web escondida al abrir la app (apkPrecargarRed) y dice si está a la vista (apkRedVisible)
	public double apkPrecargarRed(String datos)
	{
		try { WebCapa.precargar(RunnerActivity.CurrentActivity, datos); return 1; }
		catch (Throwable e) { Log.i("yoyo", "WebCapa: " + e); return 0; }
	}
	// ¿Es una tele (Android TV)? Ahí no van los controles táctiles
	public static boolean esTele()
	{
		try
		{
			Activity act = RunnerActivity.CurrentActivity;
			android.app.UiModeManager ui = (android.app.UiModeManager) act.getSystemService(Context.UI_MODE_SERVICE);
			if (ui != null && ui.getCurrentModeType() == android.content.res.Configuration.UI_MODE_TYPE_TELEVISION) return true;
			PackageManager pm = act.getPackageManager();
			return pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK) || !pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN);
		}
		catch (Throwable e) { return false; }
	}
	public double apkEsTele() { return esTele() ? 1 : 0; }
	public double apkRedVisible() { return WebCapa.estaVisible() ? 1 : 0; }
	// La pantalla que se eligió en el menú de la web al cerrarla ("" = ninguna); se lee una vez
	public String apkRedDestino() { return WebCapa.leerDestino(); }

	public double apkAbrirRed(String datos)
	{
		try
		{
			// en la misma ventana (WebCapa): ya está cargada desde que se abrió la app
			WebCapa.mostrar(RunnerActivity.CurrentActivity, datos);
			return 1;
		}
		catch (Throwable e) { Log.i("yoyo", "WebRed: " + e); return 0; }
	}

	// ---------------------------------------------------------------------------------------
	// Mando de la tele (Android TV): fuera de un nivel, las flechas y el botón central no van al
	// juego; se guardan y GML las lee con tvLeer() para ir seleccionando botones, y pulsa el
	// elegido con tvTocar(x, y) (un toque de pantalla en esos píxeles). Mientras se juega un
	// nivel (GML llama a tvCursor(0)) las teclas van al juego como siempre, y Atrás hace de
	// Enter (pausa).
	// ---------------------------------------------------------------------------------------
	private static volatile boolean tvModoMenu = true;
	private static final StringBuilder tvCola = new StringBuilder();
	private static final android.os.Handler tvHandler = new android.os.Handler(android.os.Looper.getMainLooper());

	public double tvCursor(double activo)
	{
		tvModoMenu = activo > 0.5;
		if (!tvModoMenu) synchronized (tvCola) { tvCola.setLength(0); }
		return 1;
	}

	// Pulsaciones pendientes: U D L R (flechas) y C (central / A / Enter), en orden
	public String tvLeer()
	{
		synchronized (tvCola) { String r = tvCola.toString(); tvCola.setLength(0); return r; }
	}

	private static void tvToque(Activity act, int accion, long bajada, float x, float y)
	{
		MotionEvent ev = MotionEvent.obtain(bajada, android.os.SystemClock.uptimeMillis(), accion, x, y, 0);
		ev.setSource(InputDevice.SOURCE_TOUCHSCREEN);
		try { act.dispatchTouchEvent(ev); } catch (Throwable e) { Log.i("yoyo", "tv toque: " + e); }
		ev.recycle();
	}

	public double tvTocar(final double x, final double y)
	{
		final Activity act = RunnerActivity.CurrentActivity;
		if (act == null) return 0;
		tvHandler.post(new Runnable() { public void run() {
			final long bajada = android.os.SystemClock.uptimeMillis();
			tvToque(act, MotionEvent.ACTION_DOWN, bajada, (float) x, (float) y);
			// soltar un par de frames después para que el juego vea la pulsación y la suelta
			tvHandler.postDelayed(new Runnable() { public void run() {
				tvToque(act, MotionEvent.ACTION_UP, bajada, (float) x, (float) y);
			}}, 50);
		}});
		return 1;
	}

	// Teclas del mando que se mantienen pulsadas ahora: 1 arriba, 2 abajo, 4 izquierda, 8 derecha,
	// 16 central, 32 atrás. GML lo lee cada paso con tvEstado() para mover a Mario en los niveles.
	private static volatile int tvBits = 0;

	public double tvEstado() { return tvBits; }

	// Teclas pulsadas desde la última lectura (para no perder toques más cortos que un frame)
	private static volatile int tvPuls = 0;
	public double tvPulsados() { int r = tvPuls; tvPuls = 0; return r; }

	// Toque por partes para el cursor del editor: 0 = bajar, 1 = mover, 2 = soltar
	private static long tvBajadaEd = 0;
	public double tvToqueEd(final double accion, final double x, final double y)
	{
		final Activity act = RunnerActivity.CurrentActivity;
		if (act == null) return 0;
		tvHandler.post(new Runnable() { public void run() {
			int a = (accion < 0.5) ? MotionEvent.ACTION_DOWN : ((accion < 1.5) ? MotionEvent.ACTION_MOVE : MotionEvent.ACTION_UP);
			if (a == MotionEvent.ACTION_DOWN) tvBajadaEd = android.os.SystemClock.uptimeMillis();
			tvToque(act, a, tvBajadaEd, (float) x, (float) y);
		}});
		return 1;
	}

	@Override
	public boolean dispatchKeyEvent(KeyEvent ev)
	{
		if (WebCapa.tecla(ev)) return true;   // con la web del multijugador en red a la vista, las teclas van a ella
		int k = ev.getKeyCode();
		boolean baja = ev.getAction() == KeyEvent.ACTION_DOWN;
		boolean sube = ev.getAction() == KeyEvent.ACTION_UP;
		char c = 0; int bit = 0;
		if (k == KeyEvent.KEYCODE_DPAD_UP) { c = 'U'; bit = 1; }
		else if (k == KeyEvent.KEYCODE_DPAD_DOWN) { c = 'D'; bit = 2; }
		else if (k == KeyEvent.KEYCODE_DPAD_LEFT) { c = 'L'; bit = 4; }
		else if (k == KeyEvent.KEYCODE_DPAD_RIGHT) { c = 'R'; bit = 8; }
		else if (k == KeyEvent.KEYCODE_DPAD_CENTER || k == KeyEvent.KEYCODE_ENTER || k == KeyEvent.KEYCODE_NUMPAD_ENTER || k == KeyEvent.KEYCODE_SPACE || k == KeyEvent.KEYCODE_BUTTON_A) { c = 'C'; bit = 16; }   // centro: según la tele, DPAD_CENTER, Enter o Espacio
		else if (k == KeyEvent.KEYCODE_BACK) { bit = 32; }
		if (bit == 0) return false;
		// solo el mando de la tele / teclado; los mandos de consola siguen yendo por su camino
		int src = ev.getSource();
		if ((src & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD || (src & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK)
			return false;
		// teclado de verdad conectado (USB / Bluetooth): fuera de los menús, sus teclas van tal cual al juego.
		// El teclado interno del emulador o de la tele no cuenta (es el mando), ni el botón del centro
		InputDevice dev = ev.getDevice();
		if (k == KeyEvent.KEYCODE_SPACE && dev != null && !dev.isVirtual() && dev.getKeyboardType() == InputDevice.KEYBOARD_TYPE_ALPHABETIC
			&& (android.os.Build.VERSION.SDK_INT < 29 || dev.isExternal()))
			return false;   // el espacio de un teclado de verdad es para escribir
		boolean externo = android.os.Build.VERSION.SDK_INT < 29 || (dev != null && dev.isExternal());
		if (!tvModoMenu && k != KeyEvent.KEYCODE_DPAD_CENTER && dev != null && !dev.isVirtual() && externo
			&& dev.getKeyboardType() == InputDevice.KEYBOARD_TYPE_ALPHABETIC)
			return false;
		if (baja) { tvBits |= bit; if (ev.getRepeatCount() == 0) tvPuls |= bit; }
		if (sube) tvBits &= ~bit;
		if (bit == 32) return !tvModoMenu;   // atrás: en los menús, lo de siempre; jugando, lo lleva GML (pausa / B)
		if (tvModoMenu && c != 0 && baja && (ev.getRepeatCount() == 0 || (c != 'C' && ev.getRepeatCount() % 3 == 0)))
			synchronized (tvCola) { if (tvCola.length() < 16) tvCola.append(c); }
		return true;
	}

	// Multijugador en red (RedNativa.java); las declara tools/nativo_mario.py en la copia que se compila
	public double nat_mp_conectar(String url) { return RedNativa.conectar(url); }
	public double nat_mp_estado() { return RedNativa.estado(); }
	public double nat_mp_enviar(String t) { return RedNativa.enviar(t); }
	public String nat_mp_recibir() { return RedNativa.recibir(); }
	public double nat_mp_cerrar() { return RedNativa.cerrar(); }
	public double nat_mp_retraso() { return RedNativa.retraso(); }
	public double nat_mp_ping() { return RedNativa.ping(); }
	public double nat_mp_directos() { return 0; }
	public double nat_mp_empezar(double yo, String slots, double retraso) { return RedNativa.empezar(yo, slots, retraso); }
	public double nat_mp_esperar_go() { return RedNativa.esperarGo(); }
	public double nat_mp_terminar() { return RedNativa.terminar(); }
	public double nat_mp_activo() { return RedNativa.activo(); }
	public double nat_mp_frame() { return RedNativa.frame(); }
	public double nat_mp_esperar() { return RedNativa.esperar(); }
	public double nat_mp_avanzar() { return RedNativa.avanzar(); }
	public double nat_mp_local(double bits) { return RedNativa.local(bits); }
	public double nat_mp_bits(double slot, double f) { return RedNativa.bits(slot, f); }
	public double nat_mp_suma(double f, double v) {
		if (!RedNativa.prop("mp").isEmpty()) android.util.Log.i("smmwe-suma", String.format(java.util.Locale.ROOT, "%.0f %.0f", f, v));
		return 0;
	}
	public double nat_mp_hd(double v) { return com.actermario.CambiaHD.pon(RunnerActivity.CurrentActivity, v); }
	public String nat_mp_prueba() { return RedNativa.prop("prueba"); }
	public String nat_mp_url() { return RedNativa.prop("url"); }
	@Override public void onPause() { super.onPause(); RedNativa.pausada = true; }
	@Override public void onResume() { super.onResume(); RedNativa.pausada = false; }
}
