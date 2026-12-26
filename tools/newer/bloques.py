# Bloques de Newer (Pa0_jyotyu y sus variantes) a 16x16, comparados con los sprites del juego
import sys,os,glob,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
from comp import fr,suelo
from suelos import r16
N=sys.argv[1:]
F=[]
for n in N:
    try: f=fr(n)
    except Exception as e: print('no',n);continue
    F.append((n,f));print(n,f[0].size,len(f))
o=Image.new('RGB',(40*18*2,sum(max(f[0].height,16)+3 for _,f in F)*2+60),(110,130,170));y=0
S=suelo('Pa0_jyotyu')
for i,k in enumerate([48,49,50,51,52,54,55,56,57,58,83,85,87,89,30,150,151,137]):
    q=Image.fromarray(r16(S[k])).resize((48,48),0);o.paste(q,(i*52,0),q)
y=56
for n,f in F:
    x=0
    for q in f[:40]: q=q.resize((q.width*2,q.height*2),0);o.paste(q,(x,y),q);x+=q.width+4
    y+=max(f[0].height,16)*2+6
o.save('D:/Temp/fotos/bl.png')
