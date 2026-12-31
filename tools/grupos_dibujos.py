# En qué grupo de láminas va cada dibujo en las versiones nativas (PC y Android). GameMaker sube la lámina entera (16 MB)
# en cuanto se usa un dibujo suyo: con todo mezclado, cada pantalla y cada estilo tocaban casi todas las láminas y se
# llenaba la memoria. Juntos los que salen a la vez, cada estilo carga solo lo suyo.
import re
FAM = r'(sgl|s3dw|snw|slui|s3dl|s3dt|s3de|stt|sto|snl|snt|sca|slc|snk|snc|sv)_'
MENU = 'lym game com stamps es rueda panel guardabot mw mg DSM timeup superado cards koop'.split()
def grupo(n):
    m = re.match(FAM, n)
    if m:
        f, r = m[1], n[m.end():]
        if f == 'sgl':
            if re.match('s3dw_|snw_', r): return 'sgl_' + r.split('_')[0]
            m = re.search('NSMBU|SMB3|SMB', r)
            return 'sgl_' + ('bg_' if r.startswith('bg') else '') + (m[0] if m else 'comun')
        if f == 's3dw' and r.startswith('bg_'): return 's3dw_bg'
        return f
    p = n.split('_')
    if p[0] == 'bgo' and len(p) > 2: return '_'.join(p[:3]) if p[1] != 'efx' else 'bgo_efx'
    if p[0] == 'bg' and len(p) > 1:
        if p[1] in ('NSMBU', 'newer') and len(p) > 2: return '_'.join(p[:3])
        return 'bg_' + p[1] if p[1] in ('SMB', 'SMB3', 'glitch', 'troll', 'DSM') else 'bg_SMW'
    if p[0] == 'spr' and len(p) > 1:
        if p[1] == 'NSMBU':
            return 'NSMBU_' + p[2] if len(p) > 2 and p[2] in ('mario', 'luigi', 'toad', 'toadette', 'yj') else 'NSMBU'
        if p[1] in ('SMB', 'SMB3'): return p[1]
        if p[1] in ('sfx', '3dw'): return 'spr_' + p[1]
        if p[1] in MENU: return 'menu_' + p[1]
    return 'comun'

def pon(R):
    """Mete los grupos en la copia del proyecto que se va a compilar (nunca en el proyecto)."""
    import glob, os
    G = set(); viejo = re.compile(r'"textureGroupId":\{\s*"name":"Default",\s*"path":"texturegroups/Default",?\s*\}')
    for f in glob.glob(R + '/sprites/*/*.yy'):
        n = os.path.basename(f)[:-3]; g = 'g_' + grupo(n)
        if g == 'g_comun': continue
        t = open(f, encoding='utf8', newline='').read()
        t, k = viejo.subn('"textureGroupId":{"name":"%s","path":"texturegroups/%s",}' % (g, g), t)
        assert k < 2, f
        if k: G.add(g); open(f, 'w', encoding='utf8', newline='').write(t)
    f = R + '/SMM_WE.yyp'; t = open(f, encoding='utf8', newline='').read()
    m = re.search(r'[ \t]*\{"\$GMTextureGroup":"","%Name":"Default".*?\},?\r?\n', t); assert m
    t = t[:m.end()] + ''.join(m[0].replace('"Default"', '"%s"' % g) for g in sorted(G)) + t[m.end():]
    open(f, 'w', encoding='utf8', newline='').write(t); print('grupos de dibujos:', len(G) + 1)
