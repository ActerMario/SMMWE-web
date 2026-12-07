# Lista de sprites de interfaz (botones, cartas, paneles) para las texturas personalizadas.
# Si el pack cambia el tamaño de uno de estos, la zona de clic sigue al dibujo (scr_texturas).
# Son los sprites de objetos con clic del ratón que no son piezas del nivel, y que ningún objeto
# del juego usa. Reescribe la lista entre las marcas de scripts/scr_texturas/scr_texturas.gml.
# Uso: python -I tools/gen_tex_interfaz.py   (lo llama build.sh)
import os, re, glob

PROY = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
objs = {}
for d in os.listdir(os.path.join(PROY, "objects")):
    yy = os.path.join(PROY, "objects", d, d + ".yy")
    if not os.path.exists(yy):
        continue
    t = open(yy, encoding="utf-8").read()
    sp = re.search(r'"spriteId":\s*\{\s*"name":\s*"(\w+)"', t)
    par = re.search(r'"parentObjectId":\s*\{\s*"name":\s*"(\w+)"', t)
    gml = glob.glob(os.path.join(PROY, "objects", d, "*.gml"))
    objs[d] = dict(
        sp=sp.group(1) if sp else None,
        par=par.group(1) if par else None,
        ev=[os.path.basename(f) for f in gml if os.path.basename(f).startswith("Mouse_")],
        code="".join(open(f, encoding="utf-8", errors="ignore").read() for f in gml),
    )

def ancestros(o):
    r = []
    while o and o in objs and len(r) < 30:
        r.append(o)
        o = objs[o]["par"]
    return r

PIEZA = re.compile(r"(_res$|^obj_ground|^obj_slopes|^obj_semisolid|^obj_water_move|^obj_mario_editor$|^obj_cursor$|^obj_parent_resource$)")

def es_interfaz(o):
    a = ancestros(o)
    if any(PIEZA.search(x) for x in a):
        return False
    return any(e in ("Mouse_4.gml", "Mouse_10.gml", "Mouse_56.gml") for x in a for e in objs[x]["ev"])

ui, juego = set(), set()
for o, v in objs.items():
    s = set([v["sp"]] if v["sp"] else []) | set(re.findall(r"sprite_index\s*=\s*(spr_\w+)", v["code"]))
    (ui if es_interfaz(o) else juego).update(s)
lista = sorted(ui - juego)

ruta = os.path.join(PROY, "scripts", "scr_texturas", "scr_texturas.gml")
s = open(ruta, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in s else "\n"
a = s.index("// <interfaz>")
b = s.index("// </interfaz>")
lineas, linea = [], "\t"
for n in lista:
    if len(linea) + len(n) > 110:
        lineas.append(linea.rstrip())
        linea = "\t"
    linea += '"' + n + '", '
lineas.append(linea.rstrip().rstrip(","))
nuevo = "// <interfaz>" + nl + "function tex_sprites_interfaz() { return [" + nl + nl.join(lineas) + nl + "] }" + nl
if s[a:b] != nuevo:
    open(ruta, "w", encoding="utf-8", newline="").write(s[:a] + nuevo + s[b:])
print("sprites de interfaz:", len(lista))
