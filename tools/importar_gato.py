# Mario gato y Luigi gato (estilo 3D World) a partir de hojas de sprites estilo SMB3:
#   hoja1 = Mario gato (PNG al doble, fondo blanco)            -> bola (agachado) y de espaldas (trepar)
#   hojam = "Cat Suit Mario" de MissingNumbers (fondo blanco)  -> el resto de Mario y la campana
#   hojal = "Cat Suit Luigi" de CrazySuriGamer (fila de arriba) -> Luigi
# Crea s3dw_spr_NSMBU_mario_arcon_* (Mario: en 3D World la campana ocupa el hueco de la Súper
# Bellota), s3dl_spr_NSMBU_mario_arcon_* (lo mismo para Luigi), los sprites propios del gato
# spr_NSMBU_mario_cat_* (+ s3dl_ de Luigi) y la campana (s3dw_spr_NSMBU_superacorn[_res]).
# Uso: python tools/importar_gato.py <hoja1.png> <hojam.png> <hojal.png> <carpeta temporal>
import sys, os, re, io, zipfile, subprocess, shutil
from collections import deque
from PIL import Image
import numpy as np
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
h1, hm, hl, tmp = sys.argv[1:5]
os.makedirs(tmp, exist_ok=True)
def sin_fondo(im, fondo, tol):
    a = np.array(im.convert('RGBA'))
    a[np.abs(a[..., :3].astype(int) - np.array(fondo)).sum(2) <= tol, 3] = 0
    return a
A1 = np.array(Image.open(h1).convert('RGBA').resize((500, 500), Image.NEAREST)); A1[(A1[..., :3] > 245).all(2), 3] = 0
AM = sin_fondo(Image.open(hm), (254, 254, 254), 60)
AL = sin_fondo(Image.open(hl), (140, 213, 247), 40)
# caja de cada dibujo en su hoja
C1 = {15: (204, 100, 224, 118), 17: (300, 106, 316, 128), 25: (352, 160, 386, 177)}
CM = {33: (23, 56, 35, 70), 38: (57, 65, 86, 87), 40: (89, 65, 117, 87), 41: (122, 63, 155, 87), 42: (163, 60, 184, 87),
      43: (186, 57, 209, 86), 44: (217, 57, 237, 86), 45: (244, 58, 268, 86), 46: (273, 58, 300, 86), 47: (8, 117, 30, 146),
      51: (39, 116, 61, 144), 54: (68, 115, 92, 148), 56: (101, 114, 130, 141), 57: (142, 116, 167, 142), 59: (169, 114, 195, 139),
      64: (200, 114, 225, 140), 68: (230, 116, 256, 141), 73: (262, 119, 291, 146), 21: (178, 27, 194, 48)}
LC = [(4, 36, 17, 49), (21, 36, 33, 50), (37, 36, 50, 49), (54, 28, 83, 50), (86, 27, 118, 50), (121, 26, 156, 50), (159, 21, 181, 50),
      (184, 18, 207, 50), (210, 15, 234, 50), (237, 19, 265, 50), (268, 20, 291, 50), (295, 20, 315, 50), (319, 20, 344, 49),
      (347, 18, 367, 50), (370, 23, 399, 50), (402, 24, 427, 50), (429, 22, 455, 47), (460, 22, 485, 48), (490, 24, 516, 49),
      (519, 21, 550, 50), (553, 36, 569, 50), (572, 28, 588, 50), (591, 29, 607, 50), (610, 33, 625, 49)]
# el mismo dibujo en la hoja de Luigi (van en otro orden)
M2L = {33: 1, 38: 3, 40: 4, 41: 5, 47: 6, 51: 7, 54: 8, 46: 9, 43: 10, 44: 11, 45: 12, 42: 13, 56: 14, 57: 15, 59: 16, 64: 17, 68: 18, 73: 19, 21: 21}
def recorta(a, c):
    f = a[c[1]:c[3], c[0]:c[2]].copy(); ys, xs = np.nonzero(f[..., 3])
    return Image.fromarray(f[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
def paleta(a, cajas):
    cs = set()
    for c in cajas:
        f = a[c[1]:c[3], c[0]:c[2]]; cs |= {tuple(p[:3]) for p in f.reshape(-1, 4) if p[3] > 0}
    return np.array(sorted(cs), dtype=int)
PAL_M = paleta(AM, [CM[38], CM[40], CM[57]])
PAL_L = paleta(AL, [LC[M2L[38]], LC[M2L[40]], LC[M2L[57]]])
def recolorea(im, luigi):
    # cada color al más parecido de la hoja nueva (Luigi: de su hoja; el verde/marrón de Mario pasa a los de Luigi)
    pal = PAL_L if luigi else PAL_M; a = np.array(im).copy()
    m = a[..., 3] > 0; px = a[m][:, :3].astype(int)
    a[m, :3] = pal[np.abs(px[:, None, :] - pal[None, :, :]).sum(2).argmin(1)]
    return Image.fromarray(a)
def dibujo(k, luigi):
    # k: número de la hoja de Mario, 'b'+n = de la hoja 1 (Luigi usa en su lugar el de LUIGI_EN_VEZ);
    # '-' delante = dado la vuelta (Mario mira a la derecha)
    vuelta = k.startswith('-'); k = k.lstrip('-')
    if k.startswith('b'):
        if luigi and k in LUIGI_EN_VEZ: return dibujo(('-' if vuelta else '') + LUIGI_EN_VEZ[k], True)
        f = recolorea(recorta(A1, C1[int(k[1:])]), luigi)
    else:
        f = recorta(AL, LC[M2L[int(k)]]) if luigi else recorta(AM, CM[int(k)])
    return f.transpose(Image.FLIP_LEFT_RIGHT) if vuelta else f
LUIGI_EN_VEZ = {'b17': '-47'}   # (la hoja de Luigi no tiene bola ni de espaldas)
QUIETO = ['38']   # (parado normal: el primer paso, a cuatro patas)
ANDAR = ['38', '40']
CORRER = ['40', '41']
BOLA = ['57', '59', '64', '68']
ESCALA = ['47', '51', '54', '51']   # (las manos hacia la pared, que está delante)
ANIM = {}
for n in ['idle', 'ground_idle', 'standup', 'standup_pole', 'transform', 'drybones', 'stun', 'hold', 'hold_ground', 'acrouch', 'flip_start', 'flip']: ANIM[n] = QUIETO   # flip = la espera larga (no da vueltas)
for n in ['kick']: ANIM[n] = ['46']
for n in ['walk', 'walkhold', 'walkhome', 'walkpipes', 'swim_walk']: ANIM[n] = ANDAR
for n in ['run', 'runmax']: ANIM[n] = CORRER
for n in ['skid', 'skid_left', 'skid_right']: ANIM[n] = ['42']
for n in ['jump1', 'jump2', 'jump3', 'crouch_jump', 'hold_jump', 'jump_star', 'triple_jump0', 'triple_jump1', 'triple_jump2', 'triple_jump3']: ANIM[n] = ['56']
for n in ['fall', 'fall_hold', 'crouch_fall', 'swim_fall', 'fly', 'fly_d', 'fly_fall', 'fly_start', 'fly_turn', 'flyhold', 'flyhold_start']: ANIM[n] = ['45']
for n in ['spinjump', 'airspin', 'hold_airspin', 'hold_spinjump', 'doblejump', 'groundpount', 'groundpound_canceled']: ANIM[n] = BOLA
for n in ['crouch', 'crouch_idle', 'spincrouch']: ANIM[n] = ['-b15']
for n in ['climb', 'climb_idle', 'climb_start', 'climb_pole', 'goalpole']: ANIM[n] = ['b17', '-b17']
for n in ['dead1', 'dead2']: ANIM[n] = ['21']
for n in ['swim', 'swim_idle', 'swim_float', 'swim_kick', 'swim_hold', 'swim_ground']: ANIM[n] = ['41', '56']
ANIM['wallslide_l'] = ESCALA; ANIM['wallslide_r'] = ESCALA
PROPIOS = [('spr_NSMBU_mario_cat_pared', ESCALA, 24 + 6), ('spr_NSMBU_mario_cat_arana', ['41'], 24),
           ('spr_NSMBU_mario_cat_picado', ['73'], 24), ('spr_NSMBU_mario_cat_tumbado', ['73'], 24)]
LADO = 48
DESPLAZA = {'wallslide_l': 6, 'wallslide_r': 6}   # (pared: cx = el borde de delante de Mario, x+6)   # (pegado a la pared, como spr_NSMBU_mario_cat_pared)
def lienzo(fr, cx, pie):
    c = Image.new('RGBA', (LADO, LADO), (0, 0, 0, 0)); c.paste(fr, (cx - fr.width // 2, pie - fr.height + 1), fr); return c
def num(s, k): return int(re.search(r'"%s":(-?\d+)' % k, s).group(1))
def fotogramas(seq, n, cx, pie, luigi):
    # en la pared (ESCALA) cx es el borde de delante: el dibujo se pega a él por la derecha
    def pon(fr):
        if seq is ESCALA: return lienzo(fr, cx - fr.width + 1 + fr.width // 2, pie)
        return lienzo(fr, cx, pie)
    return [pon(dibujo(seq[int(i * len(seq) / n)], luigi)) for i in range(n)]
def zip_de(pref, luigi):
    z = zipfile.ZipFile(os.path.join(tmp, pref + '.zip'), 'w'); nombres = []
    for suf, seq in ANIM.items():
        nom = 'spr_NSMBU_mario_arcon_' + suf
        p = os.path.join(proj, 'sprites', nom, nom + '.yy')
        if not os.path.exists(p): continue
        s = open(p, encoding='utf8').read()
        w, h, xo, yo = num(s, 'width'), num(s, 'height'), num(s, 'xorigin'), num(s, 'yorigin')
        n = len(re.findall(r'"\$GMSpriteFrame"', s))
        dx, dy = (LADO - w) // 2, (LADO - h) // 2   # (así lo coloca importar_3dw.py)
        frs = fotogramas(seq, n, xo + dx + DESPLAZA.get(suf, 0), yo + dy + 31, luigi)
        tira = Image.new('RGBA', (LADO * n, LADO))
        for i, f in enumerate(frs): tira.paste(f, (i * LADO, 0))
        b = io.BytesIO(); tira.save(b, 'PNG'); z.writestr('%s_Strip%d.png' % (nom, n), b.getvalue()); nombres.append(nom)
    z.close(); return nombres
# Mario: con importar_3dw.py (s3dw_)
nombres = zip_de('gato_mario', False)
subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'importar_3dw.py'), os.path.join(tmp, 'gato_mario.zip'), '-', ','.join(nombres)], check=True)
# Luigi: igual, y luego se renombran a s3dl_
nombres = zip_de('gato_luigi', True)
for nom in nombres:
    d = os.path.join(proj, 'sprites', 's3dw_' + nom); shutil.move(d, d + '_tmp_mario')
subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'importar_3dw.py'), os.path.join(tmp, 'gato_luigi.zip'), '-', ','.join(nombres)], check=True)
yyp = os.path.join(proj, 'SMM_WE.yyp'); Y = open(yyp, encoding='utf8', newline='').read(); nl = '\r\n' if '\r\n' in Y else '\n'
def renombra(viejo, nuevo):
    global Y
    d = os.path.join(proj, 'sprites', nuevo)
    if os.path.isdir(d): shutil.rmtree(d)
    os.rename(os.path.join(proj, 'sprites', viejo), d)
    os.rename(os.path.join(d, viejo + '.yy'), os.path.join(d, nuevo + '.yy'))
    p = os.path.join(d, nuevo + '.yy'); s = open(p, encoding='utf8').read()
    s = s.replace('"%s"' % viejo, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (viejo, viejo), 'sprites/%s/%s.yy' % (nuevo, nuevo))
    open(p, 'w', encoding='utf8').write(s)
    lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
    if lin not in Y:
        ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (viejo, viejo, viejo)
        assert ref in Y, viejo
        Y = Y.replace(ref, ref + nl + lin, 1)
for nom in nombres:
    renombra('s3dw_' + nom, 's3dl_' + nom)
    os.rename(os.path.join(proj, 'sprites', 's3dw_' + nom + '_tmp_mario'), os.path.join(proj, 'sprites', 's3dw_' + nom))
open(yyp, 'w', encoding='utf8', newline='').write(Y)
# sprites propios del gato (origen como Mario grande: los pies en la fila 31 desde el origen)
for luigi in (False, True):
    for nom, seq, cx in PROPIOS:
        pngs = []
        for i, f in enumerate(fotogramas(seq, len(seq), cx, 16 + 31, luigi)):
            q = os.path.join(tmp, '%s_%d_%d.png' % (nom, luigi, i)); f.save(q); pngs.append(q)
        destino = ('s3dl_' + nom) if luigi else nom
        subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'crear_sprite.py'), destino, '24', '16'] + pngs, check=True)
# la campana: quieta, el mismo dibujo en todos los fotogramas
camp = dibujo('33', True)
if len(sys.argv) > 5:   # la campana de antes (96x88 -> 24x22)
    camp = Image.open(sys.argv[5]).convert('RGBA').resize((24, 22), Image.NEAREST); camp = camp.crop(camp.getbbox())
c = Image.new('RGBA', (24, 22), (0, 0, 0, 0)); c.paste(camp, (12 - camp.width // 2 - (2 if len(sys.argv) <= 5 else 0), 22 - camp.height), camp)
# s3dw_spr_NSMBU_superacorn (origen 4,5: los pies donde los de la bellota) y _res (2 fotogramas)
for n, xo, yo, k in [('s3dw_spr_NSMBU_superacorn', 4, 5, 1), ('s3dw_spr_NSMBU_superacorn_res', 2, 6, 2)]:
    q = os.path.join(tmp, n + '.png'); c.save(q)
    subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'crear_sprite.py'), n, str(xo), str(yo)] + [q] * k, check=True)
print('listo')
