#!/bin/bash
# Compila la versión web (HTML5) con Igor y aplica los parches de después.
# Uso: bash tools/build.sh   (desde la carpeta del proyecto)
# IGOR_EXTRA="--debug --dbgp=6509" para compilar en modo depuración (nombres legibles en SMM_WE.js).
# SMMWE_OUT=carpeta para compilar en otra carpeta (por defecto build/html5).
set -u
PROY="$(cd "$(dirname "$0")/.." && pwd)"
RUNTIME="C:/ProgramData/GameMakerStudio2-LTS2026/Cache/runtimes/runtime-2026.0.0.23"
USUARIO="C:/Users/localuser/AppData/Roaming/GameMakerStudio2-LTS2026/actermario_5137807"
TMP="${SMMWE_BUILD_TMP:-D:/Temp/smmwe-build}"
mkdir -p "$TMP"
python -I "$PROY/tools/gen_tex_interfaz.py"
"$RUNTIME/bin/igor/windows/x64/Igor.exe" ${IGOR_EXTRA:-} -j=8 --project="$PROY/SMM_WE.yyp" --user="$USUARIO" \
  --runtimePath="$RUNTIME" --runtime=VM --cache="$TMP/gmcache" --temp="$TMP/gmtemp" \
  --of="${SMMWE_OUT:-$PROY/build/html5}/index.html" -- html5 folder > "$TMP/build.log" 2>&1
grep -n -E "Error|error :|Failed" "$TMP/build.log" | grep -v "snd_es_error\|Options from Default" | head -30
JS="${SMMWE_OUT:-$PROY/build/html5}/html5game/SMM_WE.js"
ls -la "$JS"
python -I "$PROY/tools/cachebust_textures.py" "$JS"
python -I "$PROY/tools/fix_image_index.py" "$JS"
python -I "$PROY/tools/fix_sprite_assign.py" "$JS"
python -I "$PROY/tools/fix_vista.py" "$JS"
python -I "$PROY/tools/fix_float.py" "$JS"
python -I "$PROY/tools/fix_motor.py" "$JS"
python -I "$PROY/tools/fix_orden.py" "$JS"
python -I "$PROY/tools/fix_listas.py" "$JS"
python -I "$PROY/tools/fix_rapido.py" "$JS"
python -I "$PROY/tools/fix_orden.py" "$JS"   # (segunda pasada: una parte va sobre fix_rapido)
python -I "$PROY/tools/fix_duracion.py" "$JS"
python -I "$PROY/tools/fix_audio_stream.py" "$JS"
python -I "$PROY/tools/fix_calienta.py" "$JS"
python -I "$PROY/tools/fix_musica_compas.py" "$JS"
python "$PROY/tools/fix_rendijas.py" "$JS"
python -I "$PROY/tools/fix_audio_3dw.py" "$JS"
python -I "$PROY/tools/fix_debug_console.py" "$JS"
python -I "$PROY/tools/optimize_png.py" "$(dirname "$JS")"
SALIDA="${SMMWE_OUT:-$PROY/build/html5}"
python -I "$PROY/tools/gen_preview.py"
python -I "$PROY/tools/fix_meta.py" "$SALIDA/index.html"
cp "$PROY/tools/release/preview.png" "$SALIDA/preview.png"
# Imágenes de la ficha de Discord de la versión de PC (tools/red_nativa/presencia.gml las pide por su dirección en la web)
mkdir -p "$SALIDA/presencia"; cp "$PROY/tools/release/presencia/"*.png "$SALIDA/presencia/"
