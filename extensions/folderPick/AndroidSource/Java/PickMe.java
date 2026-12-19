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

public class PickMe extends Activity 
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
	// ("bordes" o "estirado", según el paquete) y abre el instalador de Android.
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
		String variante = act.getPackageName().endsWith("bordes") ? "bordes" : "estirado";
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
	public double apkAbrirRed(String datos)
	{
		try
		{
			final Activity act = RunnerActivity.CurrentActivity;
			Intent i = new Intent(act, WebRed.class);
			i.putExtra("datos", datos);
			act.startActivity(i);
			return 1;
		}
		catch (Throwable e) { Log.i("yoyo", "WebRed: " + e); return 0; }
	}
}
