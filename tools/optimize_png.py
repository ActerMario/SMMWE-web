# Vuelve a guardar las imágenes PNG del juego compiladas (páginas de texturas...) con la compresión
# máxima de PNG. No cambia ni un píxel (es sin pérdida), pero ocupan casi la mitad: el juego tarda
# mucho menos en cargar, sobre todo desde el móvil.
# Uso: python tools/optimize_png.py <carpeta html5game>
import glob, io, os, sys
from PIL import Image

carpeta = sys.argv[1]
antes = despues = 0
for f in glob.glob(os.path.join(carpeta, "**", "*.png"), recursive=True):
    with Image.open(f) as im:
        im.load()
        datos = io.BytesIO()
        im.save(datos, "PNG", optimize=True)
    nuevo = datos.getvalue()
    viejo = os.path.getsize(f)
    antes += viejo
    if len(nuevo) < viejo:
        with open(f, "wb") as g:
            g.write(nuevo)
        despues += len(nuevo)
    else:
        despues += viejo
print("imagenes: %d KB -> %d KB" % (antes // 1024, despues // 1024))
