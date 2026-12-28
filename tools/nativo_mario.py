# Prepara una COPIA del proyecto para compilarla nativa. Uso: python nativo_mario.py <copia del proyecto> <windows|android>
#  - "obj_mario.algo" pasa a "mj_uno().algo" (el Mario que toca en el multijugador local; en la web lo hace web_mj_instalar)
#  - el multijugador en red (web_mp_*, web_import.js) pasa a nat_mp_*: RedNativa.dll en Windows y RedNativa.java en Android
#  - draw_text*, string_width*... pasan a tx_*: las letras HD van a 4x y se reducen al dibujar (red_nativa/letras.gml)
#  - camera_get_view_* y el ratón pasan a vn_*: al dibujar, la cámara abierta (4:3, pantalla completa) sigue contando como 384x216
#  - current_time pasa a mp_reloj() (en una partida en red, el reloj va con los fotogramas, como en la web)
import sys, os, re, glob, shutil
R, PL = sys.argv[1:3]
AQ = os.path.dirname(os.path.abspath(__file__))
assert not os.path.exists(os.path.join(R, ".git")), "solo en una copia"
assert PL in ("windows", "android")
T = re.compile(r'"(?:[^"\\]|\\.)*"|//[^\n]*|/\*.*?\*/|\bobj_mario\.|\bweb_mp_(?=\w)|\bcurrent_time\b|\b(?:draw_text(?:_ext)?(?:_transformed)?(?:_colou?r)?|string_(?:width|height)(?:_ext)?|camera_get_view_(?:x|y|width|height)|device_mouse_[xy])(?=\s*\()|\bmouse_[xy]\b', re.S)
n = dict.fromkeys(("obj_mario.", "web_mp_", "current_time", "letras", "vista"), 0)
for f in glob.glob(R + "/scripts/*/*.gml") + glob.glob(R + "/objects/*/*.gml"):
    mj = os.path.basename(f) == "scr_multijugador.gml"
    s = open(f, encoding="utf8", newline="").read()
    def c(m):
        k = m[0]
        if k.startswith(("draw_text", "string_")):
            n["letras"] += 1
            return "tx_" + k.replace("colour", "color")
        if k.startswith(("camera_get", "device_mouse", "mouse_")):
            n["vista"] += 1
            return "vn_" + k + ("()" if k[:2] == "mo" else "")
        if k not in n or (mj and k == "obj_mario."): return k
        n[k] += 1
        return {"obj_mario.": "mj_uno().", "web_mp_": "nat_mp_", "current_time": "mp_reloj()"}[k]
    t = T.sub(c, s)
    if mj:
        t += "\n" + open(AQ + "/red_nativa/letras.gml", encoding="utf8").read()
        t += "\n// (solo en las versiones nativas: lo añade tools/nativo_mario.py)\nfunction mp_reloj() {\n" \
             "\tif (variable_global_exists(\"mp_red\") && global.mp_red) return 1000000 + floor(nat_mp_frame() * 1000 / 60)\n" \
             "\treturn current_time\n}\n"
    if t != s: open(f, "w", encoding="utf8", newline="").write(t)
# El juego se para al empezar cada fotograma hasta tener los botones de todos
f = R + "/objects/obj_persistent/Step_1.gml"
s = open(f, encoding="utf8", newline="").read()
a = "if (global.mp_red) mp_actualizar_entrada()"
assert s.count(a) == 1
open(f, "w", encoding="utf8", newline="").write(s.replace(a, "if (global.mp_red) { nat_mp_esperar(); mp_actualizar_entrada() }"))
# Para probar con un servidor local (SMMWE_URL en PC, "adb shell setprop debug.smmwe.url" en Android)
f = R + "/scripts/scr_online/scr_online.gml"
s = open(f, encoding="utf8", newline="").read()
a = "http_request(ONLINE_URL + _path"
assert s.count(a) == 1
open(f, "w", encoding="utf8", newline="").write(s.replace(a, "http_request(online_url_() + _path") + "\nfunction online_url_() {\n\tstatic _u = %s\n\treturn (_u == \"\") ? ONLINE_URL : _u\n}\n"
    % ('environment_get_variable("SMMWE_URL")' if PL == "windows" else "nat_mp_url()"))
# Las funciones: 1 = texto, 2 = número
F = [("conectar", "1", 2), ("estado", "", 2), ("enviar", "1", 2), ("recibir", "", 1), ("cerrar", "", 2), ("retraso", "", 2),
     ("ping", "", 2), ("directos", "", 2), ("empezar", "212", 2), ("esperar_go", "", 2), ("terminar", "", 2), ("activo", "", 2),
     ("frame", "", 2), ("esperar", "", 2), ("avanzar", "", 2), ("local", "2", 2), ("bits", "22", 2), ("suma", "22", 2), ("hd", "2", 2)]
def fun(kind):
    return "".join('        {"$GMExtensionFunction":"","%%Name":"%s","argCount":%d,"args":[%s],"documentation":"","externalName":"%s","help":"%s()","hidden":false,"kind":%d,"name":"%s","resourceType":"GMExtensionFunction","resourceVersion":"2.0","returnType":%d,},\n'
                   % (x, len(a), "".join(q + "," for q in a), x, x, kind, x, r) for x, a, r in ((("nat_" if y.startswith("pres_") else "nat_mp_") + y, a, r) for y, a, r in F))
if PL == "android":
    F.append(("prueba", "", 1))
    F.append(("url", "", 1))   # adb shell setprop debug.smmwe.prueba maker
    f = R + "/objects/obj_persistent/Create_0.gml"
    s = open(f, encoding="utf8", newline="").read()
    a = '(os_type == os_windows && !IS_WEB) ? environment_get_variable("SMMWE_PRUEBA") : ""'
    assert s.count(a) == 1
    open(f, "w", encoding="utf8", newline="").write(s.replace(a, "nat_mp_prueba()"))
    f = R + "/extensions/folderPick/folderPick.yy"
    s = open(f, encoding="utf8", newline="").read()
    i = s.index('"functions":[') + len('"functions":[')
    s = s[:i] + "\n" + fun(11) + s[i:].lstrip("\r\n")
    open(f, "w", encoding="utf8", newline="").write(s)
else:
    # "Jugando" en Discord
    F.append(("pres_poner", "11", 2))
    f = R + "/scripts/scr_multijugador/scr_multijugador.gml"
    open(f, "a", encoding="utf8", newline="").write(open(AQ + "/red_nativa/presencia.gml", encoding="utf8").read())
    open(R + "/objects/obj_persistent/Step_1.gml", "a", encoding="utf8", newline="").write("\npresencia_paso()\n")
    d = R + "/extensions/RedNativa"
    os.makedirs(d, exist_ok=True)
    shutil.copyfile(AQ + "/red_nativa/RedNativa.dll", d + "/RedNativa.dll")
    s = open(R + "/extensions/WebImport/WebImport.yy", encoding="utf8").read()
    i, j = s.index('"files":['), s.index('"gradleinject"') if '"gradleinject"' in s else s.index('"hasConvertedCodeInjection"')
    s = s[:i] + '"files":[\n    {"$GMExtensionFile":"v1","%Name":"RedNativa.dll","constants":[],"copyToTargets":64,"filename":"RedNativa.dll","final":"","functions":[\n' \
        + fun(1) + '      ],"init":"","kind":1,"name":"RedNativa.dll","origname":"","ProxyFiles":[],"resourceType":"GMExtensionFile","resourceVersion":"2.0","uncompress":false,"usesRunnerInterface":false,},\n  ],\n  ' + s[j:]
    s = s.replace("WebImport", "RedNativa")
    s = re.sub(r'"copyToTargets":32', '"copyToTargets":64', s)
    open(d + "/RedNativa.yy", "w", encoding="utf8").write(s)
    f = R + "/SMM_WE.yyp"
    s = open(f, encoding="utf8", newline="").read()
    m = re.search(r'    \{"id":\{"name":"WebImport"[^\n]*\n', s)
    s = s[:m.end()] + m[0].replace("WebImport", "RedNativa") + s[m.end():]
    open(f, "w", encoding="utf8", newline="").write(s)
open(R + "/objects/obj_persistent/Step_1.gml", "a", encoding="utf8", newline="").write("\nhd_paso()\n")
print("cambiados", n)
