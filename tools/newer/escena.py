# Escena de muestra (384x216) por tema con las tiras y fondos ya hechos
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image,ImageDraw
from comp import fr,suelo
from suelos import r16
from tiras import MASC
import glob
D='D:/Temp/newer_prep/';inv={m:t for t,m in MASC.items() if t<47}
MAPA=["........................","........................","........................","........................","........................","........................","........................","................####....","................####....","#......................#","##....................##","###......#####.......###","##########..############","##########..############"]
T=dict(ground='',underground='2',castle='3',underwater='4',ghost='5',airship='6',forest='7',sky='8',desert='9',snow='10',fall='11',beach='12',mountain='13',volcano='14')
S=suelo('Pa0_jyotyu');B={'b':48,'q':49,'c':30,'d':54}
PON=[(5,8,'b'),(6,8,'q'),(7,8,'b'),(8,8,'q'),(9,8,'b'),(16,5,'c'),(17,5,'c'),(18,5,'c'),(19,5,'c'),(20,10,'d'),(6,5,'c'),(7,5,'c'),(8,5,'c')]
o=Image.new('RGB',(3*(576+6),5*(324+6)))
M=fr('spr_NSMBU_mario_big_idle')[0] if os.path.isdir('sprites/spr_NSMBU_mario_big_idle') else None
G=fr('spr_NSMBU_goomba')[0]
for n,(t,s) in enumerate(T.items()):
    im=Image.new('RGBA',(384,224))
    for f in sorted(glob.glob(f'{D}fondos/{t}_[0-9].png')): im.alpha_composite(Image.open(f).crop((0,208,384,432)))
    st=Image.open(glob.glob(f'{D}spr_NSMBU_ground{s}_Strip*.png')[0]);H,W=14,24;b=st.width//16-12
    g=lambda x,y:x<0 or x>=W or y>=H or (y>=0 and MAPA[y][x]=='#')
    p=lambda k,x,y:im.alpha_composite(st.crop((k*16,0,k*16+16,16)),(x*16,y*16))
    for y in range(H):
        for x in range(W):
            if MAPA[y][x]!='#': continue
            u,r,d,l=g(x,y-1),g(x+1,y),g(x,y+1),g(x-1,y);A=g(x-1,y-1);C=g(x+1,y-1);esq=0
            if not u and l and not r and g(x+1,y+1) and d and x<4: p(b+1,x,y);continue
            if not u and r and not l and g(x-1,y+1) and d and x>19: p(b,x,y);continue
            if u and x<4 and not C and not g(x,y-2): C=True;esq=3
            if u and x>19 and not A and not g(x,y-2): A=True;esq=2
            m=u|r<<1|d<<2|l<<3|(u and l and A)<<4|(u and r and C)<<5|(d and l and g(x-1,y+1))<<6|(d and r and g(x+1,y+1))<<7
            p(inv.get(m,43),x,y)
            if esq: p(b+esq,x,y)
    for x,y,k in PON: im.alpha_composite(Image.fromarray(r16(S[B[k]])),(x*16,y*16))
    if M: im.alpha_composite(M,(72,192-M.height))
    im.alpha_composite(G,(180,176-G.height+1))
    o.paste(im.crop((0,8,384,224)).resize((576,324),Image.LANCZOS).convert('RGB'),(n%3*582,n//3*330))
o.save('D:/Temp/fotos/newer_escenas.png')
