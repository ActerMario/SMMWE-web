# Qué dibujos de menús (objetos que no son del nivel) siguen sin versión HD
import re,os,glob,json,sys
from PIL import Image,ImageDraw
R='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/'
S={d for d in os.listdir(R+'sprites')}
def tam(s):
    t=open(R+'sprites/%s/%s.yy'%(s,s),encoding='utf8').read();fr=re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"',t);return int(re.search(r'"width":(\d+)',t)[1]),int(re.search(r'"height":(\d+)',t)[1]),fr
hd=set()
for f in('spr','vn','fo','pi','nw','ui'):hd|=set(os.listdir('D:/Temp/hd/'+f))
use={}
par={}
for d in os.listdir(R+'objects'):
    y=R+'objects/%s/%s.yy'%(d,d)
    if not os.path.exists(y):continue
    t=open(y,encoding='utf8').read();m=re.search(r'"parentObjectId":\{[^}]*"name":"(\w+)"',t) or re.search(r'"parentObjectId":(null)',t);par[d]=m and m[1]
    m=re.search(r'"spriteId":\{[^}]*"name":"(\w+)"',t);q=set([m[1]] if m else [])
    for g in glob.glob(R+'objects/%s/*.gml'%d):q|=set(re.findall(r'\b(spr_\w+|bg_\w+)\b',open(g,encoding='utf8',errors='replace').read()))
    for s in q&S:use.setdefault(s,set()).add(d)
for g in glob.glob(R+'scripts/*/*.gml'):
    n=os.path.basename(g)[:-4]
    if re.search('lista|language|textur|newer|estilo_3dw|luigi|global_object',n):continue
    for s in set(re.findall(r'\b(spr_\w+|bg_\w+)\b',open(g,encoding='utf8',errors='replace').read()))&S:use.setdefault(s,set()).add('#'+n)
L=[]
for s in sorted(use):
    if s in hd or re.search(r'(^|_)(SMB3?|SMW|NSMBU|3DW)(_|$)|mask|mario|luigi|toad|_px$|_res$',s):continue
    w,h,f=tam(s);L.append((s,w,h,len(f),sorted(use[s])[:4]))
json.dump(L,open('D:/Temp/hd/inv.json','w'));print(len(L))
for a in L:print(a[0],'%dx%dx%d'%a[1:4],','.join(a[4])[:70])
