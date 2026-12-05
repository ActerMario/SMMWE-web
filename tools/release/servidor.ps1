# Servidor local para jugar a SMMWE Web sin instalar nada (usa el HttpListener que trae Windows).
# Sirve la carpeta donde está este archivo en http://localhost:8765 (o el siguiente puerto libre)
# y abre el juego en el navegador. Para cerrarlo, cierra esta ventana.
# -NoAbrir: no abre el navegador (para probar el servidor).
param([switch]$NoAbrir)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
$tipos = @{
    '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'; '.css' = 'text/css'
    '.json' = 'application/json'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.gif' = 'image/gif'
    '.ico' = 'image/x-icon'; '.svg' = 'image/svg+xml'; '.ogg' = 'audio/ogg'; '.mp3' = 'audio/mpeg'
    '.wav' = 'audio/wav'; '.ttf' = 'font/ttf'; '.woff' = 'font/woff'; '.woff2' = 'font/woff2'
    '.txt' = 'text/plain; charset=utf-8'; '.ini' = 'text/plain; charset=utf-8'; '.wasm' = 'application/wasm'
}

# Busca un puerto libre a partir del 8765
$servidor = $null
foreach ($puerto in 8765..8785) {
    $prueba = New-Object System.Net.HttpListener
    $prueba.Prefixes.Add("http://localhost:$puerto/")
    try { $prueba.Start(); $servidor = $prueba; break } catch { $prueba.Close() }
}
if ($null -eq $servidor) {
    Write-Host 'No se ha encontrado ningún puerto libre entre el 8765 y el 8785.' -ForegroundColor Red
    Read-Host 'Pulsa Enter para salir'
    exit 1
}

$url = "http://localhost:$puerto/"
$Host.UI.RawUI.WindowTitle = "SMMWE Web - $url"
Write-Host ''
Write-Host '  SMMWE Web' -ForegroundColor Yellow
Write-Host "  Jugando en $url"
Write-Host '  No cierres esta ventana mientras juegas. Para apagar el servidor, ciérrala.'
Write-Host ''
if (-not $NoAbrir) { Start-Process $url }

while ($servidor.IsListening) {
    try { $ctx = $servidor.GetContext() } catch { break }
    $resp = $ctx.Response
    try {
        $ruta = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
        if ($ruta -eq '') { $ruta = 'index.html' }
        $archivo = [System.IO.Path]::GetFullPath((Join-Path $raiz $ruta))
        # Solo archivos de dentro de esta carpeta
        if (-not $archivo.StartsWith($raiz, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $archivo -PathType Leaf)) {
            $resp.StatusCode = 404
            $bytes = [Text.Encoding]::UTF8.GetBytes('No encontrado')
            $resp.OutputStream.Write($bytes, 0, $bytes.Length)
        }
        else {
            $ext = [System.IO.Path]::GetExtension($archivo).ToLower()
            $resp.ContentType = if ($tipos.ContainsKey($ext)) { $tipos[$ext] } else { 'application/octet-stream' }
            # Que el navegador no se quede con versiones viejas del juego
            $resp.AddHeader('Cache-Control', 'no-cache')
            $fs = [System.IO.File]::OpenRead($archivo)
            try { $resp.ContentLength64 = $fs.Length; $fs.CopyTo($resp.OutputStream) } finally { $fs.Close() }
        }
    }
    catch { }
    finally { try { $resp.Close() } catch { } }
}
