# Cartas de la barra y de la lupa en Newer (snw_spr_cards_NSMBU): las de lo que cambia, con su dibujo de Newer
import sys,glob,re
sys.path[:0]=['tools/newer','tools']
from PIL import Image
from comp import fr
P='D:/Temp/newer_prep/'
def s(n,i=0):
    n='spr_NSMBU_'+n;p=(glob.glob(f'{P}extra/{n}_Strip*.png')+glob.glob(f'{P}ene/{n}_Strip*.png')+glob.glob(f'{P}{n}_Strip*.png')+glob.glob(f'{P}mario/{n}_Strip*.png'))[0];k=int(re.search(r'Strip(\d+)',p).group(1));im=Image.open(p).convert('RGBA');w=im.width//k
    return im.crop((i*w,0,i*w+w,im.height))
F=fr('spr_cards_NSMBU');V=F[63]
def en(i,im):   # donde está el dibujo de la carta original
    b=F[i].getbbox();im=im.crop(im.getbbox());c=Image.new('RGBA',F[i].size)
    if im.width>18 or im.height>18:k=18/max(im.size);im=im.resize((round(im.width*k),round(im.height*k)),Image.BOX)
    c.paste(im,((b[0]+b[2]-im.width)//2,b[3]-im.height),im);F[i]=c
def rampa(i,n):
    t=s(n,21);c=Image.new('RGBA',F[i].size)
    for k in range(17):
        for d in range(k+1):c.putpixel((4+k,26-k+d),t.getpixel((k%16,min(15,d)))[:3]+(255,))
    F[i]=c
for i,n,k in((13,'onoffplatform',1),(14,'onoffplatform_blue',1),(15,'onoffblock_on',0),(46,'coin',0),(63,'block_gold',0),(64,'block',0),(65,'block_night',0),(66,'block_dark',0),(67,'block',0),(68,'block_night',0),(93,'qblock',0),(154,'pblock',0),(134,'pipes',0),(135,'pipes',1),(136,'pipes',2),(137,'pipes',3),(182,'pblock',1),(235,'onoffplatform_verde',1),(236,'onoffplatform_rosa',1),(245,'onoffblock_verde',0),(246,'onoffplatform_verde',1),(247,'onoffplatform_rosa',1)):en(i,s(n,k))
for k in range(6):en(17+k,s('block_rock',k))
for i,n in((69,'goomba'),(94,'koopa'),(95,'koopa_red'),(35,'buzzybeetle'),(36,'buzzybeetle'),(127,'spiny'),(132,'thwomp'),(133,'boo_overworld'),(38,'cheepcheep'),(39,'cheepcheep2'),(130,'star')):en(i,s(n,0).transpose(Image.FLIP_LEFT_RIGHT))
# suelos: fila de cartas 72-85 y rampas, por el mismo orden que usa cartas_3dw.py
for i,n in {195:'ground',196:'ground2',197:'ground3',198:'ground3',199:'ground4',201:'ground5',202:'ground6',204:'ground7',205:'ground8',206:'ground9',207:'ground10'}.items():rampa(i,n)
for i,n in {72:'ground',73:'ground2',74:'ground3',75:'ground3',76:'ground4',78:'ground5',79:'ground6',81:'ground7',82:'ground8',83:'ground9',84:'ground10'}.items():
    b=F[i].getbbox();c=Image.new('RGBA',F[i].size);c.paste(s(n,44),((b[0]+b[2]-16)//2,b[3]-16));F[i]=c
q=Image.new('RGBA',(22*len(F),34))
for i,f in enumerate(F):q.paste(f,(i*22,0))
q.save(f'{P}extra/spr_cards_NSMBU_Strip{len(F)}.png')
o=Image.new('RGB',(30*50,9*72),(110,130,170))
for i,f in enumerate(F):f=f.resize((44,68),0);o.paste(f,(i%30*50,i//30*72),f)
o.save('D:/Temp/fotos/cards2.png')
