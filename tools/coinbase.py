# Coinbase / Keybase: sprites de los bloques (recortados de capturas de la 3.5.1, en tools/recursos/coinbase)
# y la carta 248 (la base vacía) en las hojas de cartas. Se puede volver a ejecutar.
# Uso: python tools/coinbase.py
import os, re, uuid, shutil, subprocess, sys
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); REC = os.path.join(proj, 'tools', 'recursos', 'coinbase')
CARTA = 248
HOJAS = ['spr_cards_SMB', 'spr_cards_SMB3', 'spr_cards_SMW', 'spr_cards_NSMBU', 's3dw_spr_cards_NSMBU']
for nom, png in (('spr_base_vacia', 'base_vacia.png'), ('spr_coinbase', 'coinbase.png'), ('spr_keybase', 'keybase.png')):
    d = os.path.join(SP, nom)
    if os.path.isdir(d):
        for f in os.listdir(d):
            if f.endswith('.png'): shutil.copy(os.path.join(REC, png), os.path.join(d, f))
        for r, _, fs in os.walk(os.path.join(d, 'layers')):
            for f in fs: shutil.copy(os.path.join(REC, png), os.path.join(r, f))
    else:
        subprocess.check_call([sys.executable, os.path.join(proj, 'tools', 'nuevo_sprite.py'), 'spr_square_b', nom, os.path.join(REC, png), '0', '0'])
# Carta: la base vacía en 16x16, en (3, 9) como las demás
b = Image.open(os.path.join(REC, 'base_vacia.png')).convert('RGBA')
ic = b.resize((16, 16), Image.Resampling.BOX).convert('RGB').quantize(colors=10, dither=Image.Dither.NONE).convert('RGBA')
al = b.resize((16, 16), Image.Resampling.BOX).getchannel('A').point(lambda a: 255 if a > 128 else 0); ic.putalpha(al)
carta = Image.new('RGBA', (22, 34), (0, 0, 0, 0)); carta.alpha_composite(ic, (3, 9))
for h in HOJAS:
    p = os.path.join(SP, h, h + '.yy'); s = open(p, encoding='utf8').read()
    fr = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', s)
    capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', s).group(1)
    if len(fr) > CARTA:
        fid = fr[CARTA]
    else:
        assert len(fr) == CARTA, (h, len(fr))
        fid = str(uuid.uuid4())
        ult = fr[-1]
        lin = '{"$GMSpriteFrame":"v1","%%Name":"%s","name":"%s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},' % (ult, ult)
        i = s.index(lin) + len(lin)
        s = s[:i] + '\n    ' + lin.replace(ult, fid) + s[i:]
        k = s.rindex('"Key":%d.0' % (CARTA - 1))
        a = s.rindex('{"$Keyframe<SpriteFrameKeyframe>"', 0, k); z = s.index('"Stretch":false,},', k) + len('"Stretch":false,},')
        kf = s[a:z].replace(ult, fid).replace('"Key":%d.0' % (CARTA - 1), '"Key":%d.0' % CARTA)
        kf = re.sub(r'"id":"[0-9a-f-]{36}"', '"id":"%s"' % uuid.uuid4(), kf)
        s = s[:z] + '\n            ' + kf + s[z:]
        s = re.sub(r'"length":%d\.0' % CARTA, '"length":%d.0' % (CARTA + 1), s, count=1)
        open(p, 'w', encoding='utf8').write(s)
    carta.save(os.path.join(SP, h, fid + '.png'))
    ld = os.path.join(SP, h, 'layers', fid); os.makedirs(ld, exist_ok=True)
    carta.save(os.path.join(ld, capa + '.png'))
print('ok')
