# Parte la APK de todas las arquitecturas en tres: 64 bits (móviles de ahora, emuladores y Chromebook), 32 bits
# con HD y 32 bits sin HD (los móviles con poca memoria).
# Uso: python partir_apk.py <apk> <carpeta de build-tools> <clave.jks> <alias> <salida 64> <salida 32 con HD> <salida 32 sin HD> <datos sin HD>   (contraseña en KS_PASS)
import os, subprocess, sys, zipfile
apk, bt, ks, alias, s64, s32hd, s32 = sys.argv[1:8]
ligera = sys.argv[8] if len(sys.argv) > 8 else ""   # datos sin los gráficos HD
NO64 = ("lib/arm64-v8a/", "lib/x86_64/")
for sal, fuera in ((s64, ("lib/armeabi-v7a/",)), (s32hd, NO64), (s32, NO64)):
    tmp, ali = sal + ".tmp", sal + ".ali"
    # (los datos se copian enteros, con la misma compresión que traían)
    with zipfile.ZipFile(apk) as e, zipfile.ZipFile(tmp, "w", allowZip64=False) as s:
        for f in e.infolist():
            n = f.filename
            if n.startswith(fuera) or (n.startswith("META-INF/") and n.endswith((".SF", ".RSA", ".DSA", ".EC", "MANIFEST.MF"))): continue
            if ligera and sal == s32:
                if n == "assets/hdsd.dat" or n.endswith("/libcambiahd.so"): continue
                if n == "assets/game.droid": s.write(ligera, n, compress_type=f.compress_type); continue
            s.writestr(f, e.read(f), compress_type=f.compress_type)
    subprocess.run([bt + "/zipalign.exe", "-f", "-p", "4", tmp, ali], check=True)
    env = dict(os.environ)
    subprocess.run([bt + "/apksigner.bat", "sign", "--ks", ks, "--ks-key-alias", alias, "--ks-pass", "env:KS_PASS", "--v4-signing-enabled", "false", "--out", sal, ali], check=True, env=env)
    os.remove(tmp); os.remove(ali)
    print(os.path.basename(sal), os.path.getsize(sal) >> 20, "MB")
