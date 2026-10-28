// App de administración del online de SMM:WE (web).
// Abre el panel /admin del servidor en su propia ventana de aplicación (Microsoft Edge en modo
// app, con un perfil aparte para que la sesión y la ventana sean solo de esta app).
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;
using Microsoft.Win32;

static class AdminSMMWE
{
    const string URL = "https://smmwe-online.smmwe-online.workers.dev/admin";

    static string Buscar(string exe, params string[] rutas)
    {
        foreach (var raiz in new[] { Registry.LocalMachine, Registry.CurrentUser })
        {
            using (var k = raiz.OpenSubKey(@"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\" + exe))
            {
                var v = k == null ? null : k.GetValue("") as string;
                if (!string.IsNullOrEmpty(v) && File.Exists(v)) return v;
            }
        }
        foreach (var r in rutas)
        {
            var p = Environment.ExpandEnvironmentVariables(r);
            if (File.Exists(p)) return p;
        }
        return null;
    }

    [STAThread]
    static void Main()
    {
        var navegador = Buscar("msedge.exe",
                            @"%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe",
                            @"%ProgramFiles%\Microsoft\Edge\Application\msedge.exe")
                     ?? Buscar("chrome.exe",
                            @"%ProgramFiles%\Google\Chrome\Application\chrome.exe",
                            @"%LocalAppData%\Google\Chrome\Application\chrome.exe");
        if (navegador == null)
        {
            MessageBox.Show("No se ha encontrado Microsoft Edge ni Google Chrome.\nEl panel se abrirá en el navegador.",
                            "Admin SMM:WE", MessageBoxButtons.OK, MessageBoxIcon.Information);
            Process.Start(URL);
            return;
        }
        var perfil = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "SMMWE-Admin");
        Directory.CreateDirectory(perfil);
        Process.Start(new ProcessStartInfo(navegador,
            "--app=\"" + URL + "\" --user-data-dir=\"" + perfil + "\" --window-size=1280,800 --no-first-run --no-default-browser-check")
            { UseShellExecute = false });
    }
}
