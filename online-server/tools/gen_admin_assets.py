# Genera src/admin_assets.js: sprites del juego (tiras horizontales en PNG) y la fuente
# del juego (fontcjk reducida a caracteres latinos) en base64, para el panel /admin.
# Uso: python tools/gen_admin_assets.py   (desde online-server/)
import base64, io, re, json
from PIL import Image
from fontTools import subset
from fontTools.ttLib import TTFont

RAIZ = "../"
SPRITES = ["bg_nivelesmundiales", "spr_nm_bg", "spr_nm_robot", "spr_nm_profile", "spr_nm_player", "spr_nm_tabs",
           "spr_nm_card_image", "spr_carteles_small", "spr_nm_icons", "spr_nm_btn_star", "spr_nm_btn_kaizo", "spr_nm_btn_delete",
           "spr_back_button_white", "spr_nm_mode_icon", "spr_nm_planet_1", "spr_nm_planet_2", "spr_nm_planet_3",
           "spr_nm_etiquetas_bg", "spr_load_image", "spr_nm_buttons_hover", "spr_nm_ministar", "spr_sid_button_arrow",
           "spr_SMB_mario_big_idle", "spr_SMB_luigi_big_idle", "spr_SMB_toad_big_idle", "spr_SMB_toadette_big_idle",
           "spr_nm_piel", "spr_nm_ropa", "spr_nm_noentiendo", "spr_nm_mauricio", "spr_nm_fantasma", "spr_nm_carita", "spr_nm_recorte"]

def frames(n):
    t = open(f"{RAIZ}sprites/{n}/{n}.yy", encoding="utf8").read()
    ids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)
    return [Image.open(f"{RAIZ}sprites/{n}/{i}.png").convert("RGBA") for i in ids]

def png64(im):
    b = io.BytesIO(); im.save(b, "PNG", optimize=True)
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()

out = {}
for n in SPRITES:
    f = frames(n)
    w, h = f[0].size
    tira = Image.new("RGBA", (w * len(f), h))
    for i, im in enumerate(f): tira.paste(im, (i * w, 0))
    out[n] = {"w": w, "h": h, "n": len(f), "src": png64(tira)}

# Cursores del juego (spr_cursor_*: fotograma 0, origen 4,4; se dibuja en mouse - 1) al doble, como PNG para CSS
out["cursores"] = []
for n in ["spr_cursor_mario", "spr_cursor_luigi", "spr_cursor_toad", "spr_cursor_toadette"]:
    im = frames(n)[0]
    out["cursores"].append(png64(im.resize((im.width * 2, im.height * 2), Image.NEAREST)))

fuente = TTFont(f"{RAIZ}datafiles/fontcjk.ttf")
op = subset.Options(); op.flavor = None; op.layout_features = []
s = subset.Subsetter(op)
s.populate(unicodes=list(range(0x20, 0x7F)) + list(range(0xA0, 0x180)) + [0x2014, 0x2026, 0x2605, 0x2606, 0x25C0, 0x25B6])
s.subset(fuente)
# Los puntos de las contraseñas (• y ●) se dibujan como "*", igual que el recuadro de contraseña del juego (obj_lp)
for t in fuente["cmap"].tables:
    if t.isUnicode() and 0x2A in t.cmap:
        t.cmap[0x2022] = t.cmap[0x2A]
        t.cmap[0x25CF] = t.cmap[0x2A]
b = io.BytesIO(); fuente.save(b)
out["fuente"] = "data:font/ttf;base64," + base64.b64encode(b.getvalue()).decode()

with open("src/admin_assets.js", "w", encoding="utf8") as fh:
    fh.write("// Generado por tools/gen_admin_assets.py: no editar a mano\n")
    fh.write("export const ASSETS = " + json.dumps(out) + ";\n")
print({k: (len(v["src"]) if isinstance(v, dict) else len(v)) for k, v in out.items()})
