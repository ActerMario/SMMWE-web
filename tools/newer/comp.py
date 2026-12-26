import re,json
from PIL import Image,ImageDraw
def fr(n):
    t=open(f'sprites/{n}/{n}.yy',encoding='utf-8').read();return [Image.open(f'sprites/{n}/{i}.png').convert('RGBA') for i in re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"',t)]
def hoja(F,cols,k,s=16):
    R=-(-len(F)//cols);c=s*k+4;o=Image.new('RGB',(cols*c,R*(c+10)),(200,60,160));d=ImageDraw.Draw(o)
    for i,f in enumerate(F):
        x=i%cols*c;y=i//cols*(c+10);q=f.resize((s*k,s*k),0);o.paste(q,(x,y+10),q);d.text((x,y),str(i),fill='white')
    return o
def suelo(n):   # 256 piezas de 24x24 en orden 16x16
    a=Image.open(f'D:/Temp/newer_mod/suelos/{n}.png');return [a.crop((i%32*32+4,i//32*32+4,i%32*32+28,i//32*32+28)) for i in range(256)]
if __name__=='__main__':
    hoja(fr('spr_NSMBU_ground'),16,3).save('D:/Temp/fotos/g1.png')
    hoja(suelo('Pa1_nohara'),16,2,24).save('D:/Temp/fotos/g2.png')
