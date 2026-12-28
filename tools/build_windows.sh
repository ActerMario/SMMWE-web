#!/bin/bash
# Compila la versión de PC (Windows de 64 bits, GameMaker VM) y le mete los gráficos HD.
#   build/windows/SMMWE-Web-<versión>-windows.zip   (descomprimir y abrir SMMWE-Web.exe; no hace falta instalar)
# Uso: PC_HD=<carpeta de la capa HD> bash tools/build_windows.sh [carpeta_salida]
# OJO: cambia options/windows del proyecto mientras compila (lo restaura al acabar). Nada de --debug aquí.
set -u
PROY="$(cd "$(dirname "$0")/.." && pwd)"
RUNTIME="C:/ProgramData/GameMakerStudio2-LTS2026/Cache/runtimes/runtime-2026.0.0.23"
USUARIO="C:/Users/localuser/AppData/Roaming/GameMakerStudio2-LTS2026/actermario_5137807"
TMP="${SMMWE_BUILD_TMP:-D:/Temp/smmwe-build-win}"
OPC="$PROY/options/windows/options_windows.yy"
VER=$(grep -o 'global.ver = "V[0-9.]*"' "$PROY/objects/obj_persistent/Create_0.gml" | grep -o '[0-9][0-9.]*')
[ -n "$VER" ] || { echo "No encuentro global.ver"; exit 1; }
SALIDA="${1:-$PROY/build/windows}"
NOM="SMMWE-Web-$VER-windows"
mkdir -p "$TMP" "$SALIDA"
cp "$OPC" "$TMP/options_windows.yy.orig"
trap 'cp "$TMP/options_windows.yy.orig" "$OPC"' EXIT
python -I - "$OPC" "$VER" <<'EOF'
import re, sys
p, v = sys.argv[1:]
t = open(p, encoding='utf-8', newline='').read()
for k, x in (('executable_name', 'SMMWE-Web.exe'), ('display_name', 'SMM:WE Web'), ('product_info', 'SMM:WE Web'), ('company_info', 'ActerMario'),
             ('description_info', 'SMM:WE Web'), ('version', v + '.0')):
    t, n = re.subn(r'("option_windows_' + k + r'":)"[^"]*"', lambda m: m.group(1) + '"' + x + '"', t)
    assert n == 1, k
open(p, 'w', encoding='utf-8', newline='').write(t)
EOF
echo "PC $VER"
# Igor deja el juego en la carpeta del --of (y luego la comprime): carpeta solo para eso, con el registro fuera
if [ -z "${PC_SIN_IGOR:-}" ]; then   # (PC_SIN_IGOR=1: repetir solo la capa HD y el .zip con lo ya compilado)
rm -rf "$TMP/juego"; mkdir -p "$TMP/juego"
"$RUNTIME/bin/igor/windows/x64/Igor.exe" -j=8 --project="$PROY/SMM_WE.yyp" --user="$USUARIO" \
  --runtimePath="$RUNTIME" --runtime=VM --cache="$TMP/gmcache" --temp="$TMP/gmtemp" \
  --of="$TMP/juego/igor.zip" --tf="$TMP/juego/igor.zip" -- windows PackageZip > "$TMP/build.log" 2>&1
if grep -a -E "error :|Failed to load file" "$TMP/build.log" | head -5 | grep .; then echo PC_MAL; exit 1; fi
fi
[ -f "$TMP/juego/data.win" ] && [ -f "$TMP/juego/SMMWE-Web.exe" ] || { echo "Igor no dio el juego"; tail -5 "$TMP/build.log"; echo PC_MAL; exit 1; }
D="$TMP/$NOM"
python -I - "$TMP/juego" "$D" <<'EOF'
import os, shutil, sys
o, d = sys.argv[1:]
shutil.rmtree(d, ignore_errors=True)
shutil.copytree(o, d, ignore=shutil.ignore_patterns('igor.zip', 'igor.output.manifest', '*.log', '*.orig', 'gmcache', 'gmtemp'))
print(len(os.listdir(d)), 'archivos')
EOF
if [ -n "${PC_HD:-}" ]; then
  (cd "$PC_HD" && python nativo/hd_droid.py "$D/data.win" "$TMP/data-hd.win" spr vn fo pi nw dv ci of rs s3 gl ui) || { echo "Falló la capa HD"; echo PC_MAL; exit 1; }
  mv "$TMP/data-hd.win" "$D/data.win"; mv "$TMP/hdsd.dat" "$D/hdsd.dat"
fi
python -I - "$D" "$SALIDA/$NOM.zip" <<'EOF'
import os, sys, zipfile
d, s = sys.argv[1:]
b = os.path.basename(d)
with zipfile.ZipFile(s, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for r, _, fs in os.walk(d):
        for f in fs:
            p = os.path.join(r, f)
            z.write(p, b + '/' + os.path.relpath(p, d), zipfile.ZIP_STORED if f.endswith(('.ogg', '.png')) else None)
print('%s %d MB' % (s, os.path.getsize(s) >> 20))
EOF
echo pc_lista
