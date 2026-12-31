# Vuelve a guardar las imágenes PNG del juego compiladas (páginas de texturas...) con la compresión
# máxima de PNG. No cambia ni un píxel (es sin pérdida), pero ocupan casi la mitad: el juego tarda
# mucho menos en cargar, sobre todo desde el móvil.
# Uso: python tools/optimize_png.py <carpeta html5game>
import glob, io, os, sys
from multiprocessing import Pool
from PIL import Image


def una(f):
    with Image.open(f) as im:
        im.load()
        datos = io.BytesIO()
        im.save(datos, "PNG", optimize=True)
    nuevo = datos.getvalue()
    viejo = os.path.getsize(f)
    if len(nuevo) < viejo:
        with open(f, "wb") as g:
            g.write(nuevo)
        return viejo, len(nuevo)
    return viejo, viejo


if __name__ == "__main__":
    lista = glob.glob(os.path.join(sys.argv[1], "**", "*.png"), recursive=True)
    with Pool(4) as p:
        r = p.map(una, lista, chunksize=4)
    print("imagenes: %d KB -> %d KB" % (sum(a for a, _ in r) // 1024, sum(b for _, b in r) // 1024))
