# 3D World: en la hoja del Mario del editor (s3dw_spr_NSMBU_mario_editor) los fotogramas 4 y 5 eran
# el Mario bellota y el pingüino de NSMBU. En 3D World esos poderes son la Súper Campana (Mario gato)
# y el Súper Martillo (Mario obrero): se ponen sus sprites de estar quieto, con los pies y el centro
# donde los tiene el Mario grande (fotograma 1).
import re, glob, os
from PIL import Image
def frames(s):
    t = open('sprites/%s/%s.yy' % (s, s), encoding='utf8').read()
    return re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)
def capa(s):
    t = open('sprites/%s/%s.yy' % (s, s), encoding='utf8').read()
    return re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', t).group(1)
ED = 's3dw_spr_NSMBU_mario_editor'
fe = frames(ED); ce = capa(ED)
base = Image.open('sprites/%s/%s.png' % (ED, fe[1])).convert('RGBA')
bb = base.getbbox(); cx = (bb[0] + bb[2]) / 2; pie = bb[3]
for n, src in ((4, 's3dw_spr_NSMBU_mario_arcon_idle'), (5, 's3dw_spr_NSMBU_mario_penguin_idle')):
    im = Image.open('sprites/%s/%s.png' % (src, frames(src)[0])).convert('RGBA')
    im = im.crop(im.getbbox())
    out = Image.new('RGBA', base.size, (0, 0, 0, 0))
    out.paste(im, (int(round(cx - im.width / 2)), pie - im.height), im)
    for p in ('sprites/%s/%s.png' % (ED, fe[n]), 'sprites/%s/layers/%s/%s.png' % (ED, fe[n], ce)):
        out.save(p)
    print(n, src, im.size)
