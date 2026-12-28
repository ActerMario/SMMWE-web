# Parte la APK de todas las arquitecturas en dos: 64 bits (móviles de ahora, emuladores y Chromebook) y 32 bits.
# Uso: python partir_apk.py <apk> <carpeta de build-tools> <clave.jks> <alias> <salida 64> <salida 32>   (contraseña en KS_PASS)
import os, subprocess, sys, zipfile
apk, bt, ks, alias, s64, s32 = sys.argv[1:7]
ligera = sys.argv[7] if len(sys.argv) > 7 else ""   # datos sin los gráficos HD, para la de 32 bits
for sal, fuera in ((s64, ("lib/armeabi-v7a/",)), (s32, ("lib/arm64-v8a/", "lib/x86_64/"))):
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
