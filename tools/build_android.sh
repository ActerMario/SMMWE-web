#!/bin/bash
# Compila los APK nativos de Android (GameMaker, VM) para subirlos al release de GitHub:
#   SMMWE-Web-<versión>-64bits.apk  (casi todos los móviles; también emuladores y Chromebook)
#   SMMWE-Web-<versión>-32bits-con-hd.apk  (móviles antiguos)
#   SMMWE-Web-<versión>-32bits-sin-hd.apk  (móviles antiguos con poca memoria)
# Desde la 4.0.0 solo hay una app (paquete com.heiring.smmwewebbordes): 16:9, 4:3, estirada o completa se elige en
# Ajustes. Las apps instaladas buscan el último release y descargan el .apk de su móvil: la 4.0.0 y siguientes, el que
# lleva "64bits", "32bits-con-hd" o "32bits-sin-hd" (PickMe.java). La 1.7.1 busca "bordes" o "estirado" y no encuentra ninguno: se pasa a mano.
#
# Uso: bash tools/build_android.sh [carpeta_salida]     (desde la carpeta del proyecto)
# Variables opcionales:
#   APK_KEYSTORE, APK_KEYSTORE_PASS, APK_KEY_ALIAS, APK_KEY_PASS  (por defecto, la clave del empaquetador web;
#       SIEMPRE la misma, o Android no deja actualizar encima)
#   APK_TRUSTSTORE=archivo.jks  si un antivirus intercepta HTTPS (Avast) y Gradle falla con PKIX
# OJO: nada de --debug aquí: en Android el juego se queda esperando al depurador.
set -u
PROY="$(cd "$(dirname "$0")/.." && pwd)"
RUNTIME="C:/ProgramData/GameMakerStudio2-LTS2026/Cache/runtimes/runtime-2026.0.0.23"
USUARIO="C:/Users/localuser/AppData/Roaming/GameMakerStudio2-LTS2026/actermario_5137807"
SDK="${ANDROID_HOME:-C:/Users/localuser/AppData/Local/Android/Sdk}"
JDK="${APK_JDK:-C:/Program Files/Android/Android Studio/jbr}"
KS="${APK_KEYSTORE:-D:/Neizan/SMM_WE 3.5.1 Portable/empaquetador-web/claves/empaquetador.jks}"
KS_PASS="${APK_KEYSTORE_PASS:-empaquetador}"
KEY_ALIAS="${APK_KEY_ALIAS:-empaquetador}"
KEY_PASS="${APK_KEY_PASS:-$KS_PASS}"
TMP="${SMMWE_BUILD_TMP:-D:/Temp/smmwe-build-android}"
OPC="$PROY/options/android/options_android.yy"

VER=$(grep -o 'global.ver = "V[0-9.]*"' "$PROY/objects/obj_persistent/Create_0.gml" | grep -o '[0-9][0-9.]*')
[ -n "$VER" ] || { echo "No encuentro global.ver en obj_persistent/Create_0.gml"; exit 1; }
SALIDA="${1:-$PROY/build/android}"
mkdir -p "$TMP/usuario" "$SALIDA"
echo "Versión $VER -> $SALIDA"

# Carpeta de usuario de GameMaker para Igor: la licencia y las rutas del SDK/JDK (sin tocar las del IDE)
cp "$USUARIO/licence.plist" "$TMP/usuario/"
cat > "$TMP/usuario/local_settings.json" <<EOF
{
    "machine.Platform Settings.Android.Paths.sdk_location": "$SDK",
    "machine.Platform Settings.Android.Paths.jdk_location": "$JDK",
    "machine.Platform Settings.Android.Keystore.filename": "$KS",
    "machine.Platform Settings.Android.Keystore.alias": "$KEY_ALIAS",
    "version": "1.1"
}
EOF

export ANDROID_HOME="$SDK" JAVA_HOME="$JDK"
[ -n "${APK_TRUSTSTORE:-}" ] && export JAVA_TOOL_OPTIONS="-Djavax.net.ssl.trustStore=$APK_TRUSTSTORE -Djavax.net.ssl.trustStorePassword=changeit"

cp "$OPC" "$TMP/options_android.yy.orig"
restaurar() { cp "$TMP/options_android.yy.orig" "$OPC"; }
trap restaurar EXIT

# opcion valor  -> cambia "option_android_<opcion>":<valor> en el .yy
poner() { python -I - "$OPC" "$1" "$2" <<'EOF'
import re, sys
p, k, v = sys.argv[1:]
t = open(p, 'rb').read().decode('utf-8')
t, n = re.subn(r'("option_android_' + k + r'":)("[^"]*"|[0-9a-z]+)', lambda m: m.group(1) + v, t)
assert n == 1, k
open(p, 'wb').write(t.encode('utf-8'))
EOF
}

FALLOS=0
for VARIANTE in bordes; do
    restaurar
    poner version "\"$VER\""
    PROD=smmwewebbordes; NOMBRE="SMMWE Web"; poner scale 1   # (toda la vista; las franjas las pone PickMe.java)
    poner package_product "\"$PROD\""
    poner display_name "\"$NOMBRE\""
    # El banner de Android TV es el del proyecto (con ${base_options_dir} sale el logo de GameMaker)
    poner tv_banner '"${options_dir}/android/tv_banner.png"'
    # Sin el permiso de Bluetooth: el motor lo pedía en cada arranque y el diálogo pausaba la actividad a
    # mitad de la carga -> ANR (en Android TV, siempre). Los mandos van igual (los lee Android, no la app)
    poner permission_bluetooth false
    # El de escribir en el almacenamiento (carpeta SMM_WE) sigue en el manifiesto, pero que no lo pida el
    # motor al arrancar: abre la pantalla de permisos a mitad de la carga (otro ANR). Lo pide el juego ya
    # cargado (obj_persistent, Game Start: WriteExtStor)
    poner permission_write_external_storage false
    PAQ="com.heiring.$PROD"
    echo "== $VARIANTE ($PAQ)"
    LOG="$TMP/build-$VARIANTE.log"
    # Igor compila y llama a Gradle, pero firma con la contraseña mal descifrada (el IDE las guarda
    # cifradas); se deja fallar y se relanza Gradle con la contraseña buena.
    "$RUNTIME/bin/igor/windows/x64/Igor.exe" -j=8 --project="$PROY/SMM_WE.yyp" --user="$TMP/usuario" \
        --runtimePath="$RUNTIME" --runtime=VM --cache="$TMP/gmcache" --temp="$TMP/gmtemp" \
        --of="$TMP/igor-salida/SMMWE.apk" -- android Package > "$LOG" 2>&1
    if grep -q "error :" "$LOG"; then grep -n "error :" "$LOG" | head; FALLOS=1; continue; fi
    D="$TMP/gmcache/Android/Default"
    [ -f "$D/$PAQ/build.gradle" ] || { echo "Igor no generó el proyecto Gradle (mira $LOG)"; FALLOS=1; continue; }
    python -I - "$D/$PAQ/build.gradle" "$KS_PASS" "$KEY_PASS" <<'EOF'
import re, sys
p, sp, kp = sys.argv[1:]
t = open(p, encoding='utf-8').read()
t = re.sub(r'storePassword "[^"\n]*"', lambda m: 'storePassword "%s"' % sp, t)
t = re.sub(r'keyPassword "[^"\n]*"', lambda m: 'keyPassword "%s"' % kp, t)
open(p, 'w', encoding='utf-8').write(t)
EOF
    # Gráficos HD (4.0.0): APK_HD = carpeta de la capa HD. Cambia las texturas dentro de game.droid
    if [ -n "${APK_HD:-}" ]; then
        DROID="$D/$PAQ/src/main/assets/game.droid"
        [ -f "$DROID" ] || { echo "No encuentro $DROID"; FALLOS=1; continue; }
        (cd "$APK_HD" && python nativo/hd_droid.py "$DROID" "$TMP/game-hd.droid" spr vn fo pi nw dv ci of rs s3 gl ui) || { echo "Falló la capa HD"; FALLOS=1; continue; }
        mv "$TMP/hdsd.dat" "$TMP/hdsd-ok.dat"
        # una de las de 32 bits va sin HD (solo las letras): los datos se cargan enteros en memoria y esos móviles tienen poca
        (cd "$APK_HD" && python nativo/hd_droid.py "$DROID" "$TMP/game-ligera.droid") || { echo "Fallaron las letras"; FALLOS=1; continue; }
        cp "$TMP/game-hd.droid" "$DROID"
        # y lo que hace falta para poder quitarlo desde los ajustes
        cp "$TMP/hdsd-ok.dat" "$D/$PAQ/src/main/assets/hdsd.dat"
        mkdir -p "$D/$PAQ/src/main/jniLibs" "$D/$PAQ/src/main/java/com/actermario"
        cp -r "$PROY/tools/red_nativa/jni/"* "$D/$PAQ/src/main/jniLibs/"
        cp "$PROY/tools/red_nativa/CambiaHD.java" "$D/$PAQ/src/main/java/com/actermario/"
    fi
    # Multijugador en red: la versión web (compilada antes con tools/build.sh) va dentro de la APK, en
    # assets/web, y la abre WebRed.java. Sin los .mp3 (Chromium usa los .ogg) ni los archivos que ya
    # están iguales en assets/ (WebRed los busca allí)
    WEB="${APK_WEB:-}"   # (vacío = sin web dentro: el multijugador en red ya es nativo)
    [ -z "$WEB" ] || [ -f "$WEB/index.html" ] || { echo "Falta la versión web en $WEB (bash tools/build.sh)"; FALLOS=1; continue; }
    PROY="$(cygpath -m "$PROY")" python -I - "$WEB" "$D/$PAQ/src/main/assets" <<'EOF2'
import os, shutil, sys, subprocess, re
web, assets = sys.argv[1:]
dest = os.path.join(assets, "web")
shutil.rmtree(dest, ignore_errors=True)
n = tam = 0
for raiz, _, archivos in (os.walk(web) if web else ()):
    for a in archivos:
        if a.endswith(".mp3"): continue
        org = os.path.join(raiz, a)
        rel = os.path.relpath(org, web)
        nativo = os.path.join(assets, a)
        if os.path.dirname(rel) and os.path.isfile(nativo) and os.path.getsize(nativo) == os.path.getsize(org):
            continue
        d = os.path.join(dest, rel)
        os.makedirs(os.path.dirname(d), exist_ok=True)
        shutil.copyfile(org, d)
        n += 1; tam += os.path.getsize(org)
print("Web en la APK: %d archivos, %d MB" % (n, tam >> 20))
# La actividad de la WebView (las inyecciones de la extensión no llegan al manifiesto)
man = os.path.join(os.path.dirname(assets), "AndroidManifest.xml")
t = open(man, encoding="utf-8").read()
# Android TV: dos banners (el de la ficha de la web, normal y con el gorro de Navidad) en dos alias de la
# actividad; al arrancar, PickMe.apkBannerSegunFecha activa el que toca (en diciembre, el de Navidad)
res = os.path.join(os.path.dirname(assets), "res", "drawable")
gen = os.path.join(os.environ["PROY"], "tools", "gen_preview.py")
for nom, tipo in (("banner.png", "normal"), ("banner_navidad.png", "navidad")):
    subprocess.run([sys.executable, "-I", gen, os.path.join(res, nom), tipo, "320", "180"], check=True, stdout=subprocess.DEVNULL)
# Fuera los permisos de Bluetooth (el motor los pide en cada arranque y el diálogo da un ANR mientras
# carga); tools:node="remove" para que tampoco los meta ninguna librería al juntar los manifiestos
for perm in ("BLUETOOTH", "BLUETOOTH_CONNECT", "BLUETOOTH_SCAN", "BLUETOOTH_ADVERTISE"):
    t = re.sub(r'<uses-permission android:name="android\.permission\.%s"\s*/>' % perm, '', t)
    if 'permission.%s" tools:node="remove"' % perm not in t:
        t = t.replace("<application ", '<uses-permission android:name="android.permission.%s" tools:node="remove" />\n  <application ' % perm, 1)
open(man, "w", encoding="utf-8").write(t)
if "BannerNavidad" not in t:
    m = re.search(r'<activity android:name="([^"]+RunnerActivity)"', t)
    act_main = m.group(1)
    assert t.count('<category android:name="android.intent.category.LEANBACK_LAUNCHER"/>') == 1
    t = t.replace('<category android:name="android.intent.category.LEANBACK_LAUNCHER"/>', '')
    alias = ''
    for nombre, banner, activo in (("BannerNormal", "banner", "true"), ("BannerNavidad", "banner_navidad", "false")):
        alias += ('<activity-alias android:name=".%s" android:targetActivity="%s" android:exported="true"'
                  ' android:enabled="%s" android:banner="@drawable/%s" android:label="@string/app_name">'
                  '<intent-filter><action android:name="android.intent.action.MAIN"/>'
                  '<category android:name="android.intent.category.LEANBACK_LAUNCHER"/></intent-filter>'
                  '</activity-alias>\n') % (nombre, act_main, activo, banner)
    t = t.replace("</application>", alias + "</application>")
    open(man, "w", encoding="utf-8").write(t)
if web and "WebRed" not in t:
    act = ('<activity android:name=".WebRed" android:exported="false" android:hardwareAccelerated="true"'
           ' android:screenOrientation="sensorLandscape" android:theme="@android:style/Theme.NoTitleBar.Fullscreen"'
           ' android:configChanges="orientation|keyboardHidden|keyboard|screenSize|screenLayout|smallestScreenSize|uiMode|navigation" />\n')
    assert t.count("</application>") == 1
    t = t.replace("</application>", act + "</application>")
    open(man, "w", encoding="utf-8").write(t)
EOF2
    rm -f "$D/$PAQ/build/outputs/apk/release/"*.apk
    (cd "$D" && cmd //c "gradle\\gradlew.bat :$PAQ:assembleRelease") >> "$LOG" 2>&1
    APK="$D/$PAQ/build/outputs/apk/release/$PAQ-release.apk"
    if [ -f "$APK" ]; then
        BT=$(ls -d "$(cygpath -u "$SDK")"/build-tools/* | sort -V | tail -1)
        KS_PASS="$KS_PASS" python -I "$PROY/tools/partir_apk.py" "$APK" "$(cygpath -m "$BT")" "$KS" "$KEY_ALIAS" \
            "$SALIDA/SMMWE-Web-$VER-64bits.apk" "$SALIDA/SMMWE-Web-$VER-32bits-con-hd.apk" "$SALIDA/SMMWE-Web-$VER-32bits-sin-hd.apk" ${APK_HD:+"$TMP/game-ligera.droid"} || FALLOS=1
    else
        grep -A4 "What went wrong" "$LOG" | head; FALLOS=1
    fi
done
exit $FALLOS
