# copia los fotogramas HD oficiales que encajan: spr/<nombre>/<i>.png
import re,os,io
t=open('D:/Temp/hd/enc.py').read()
t=t.replace("d.append(round(float(np.abs(h-m).mean()),1))","v=float(np.abs(h-m).mean());d.append(round(v,1));\n        if v<LIM.get(s,13): os.makedirs('D:/Temp/hd/spr/'+s,exist_ok=True); open('D:/Temp/hd/spr/%s/%d.png'%(s,i),'wb').write(z.read(os.path.dirname(yy[s])+'/'+a[i]+'.png'))")
t=t.replace("L=json.load","LIM={'spr_card_block_blocks':20}\nL=json.load",1)
exec(t)
