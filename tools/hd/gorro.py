# Gorro de Papá Noel a medio píxel (38x26): la misma forma, colores y sombras que el pixelado de 19x13, con los escalones afinados; el borde cae por fuera de la S pero pegado a ella
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
W,H=38,26;Y,X=np.mgrid[:H,:W]+.5
R,RL,RO=(212,15,0),(255,18,0),(178,0,46);B,B1,B2=(255,255,255),(229,229,229),(204,204,204)
o=np.zeros((H,W,4),int)
def pol(P):
    i=Image.new('L',(W*8,H*8));ImageDraw.Draw(i).polygon([(x*8,y*8) for x,y in P],fill=255);return np.asarray(i.resize((W,H),Image.BOX))>127
def pon(m,c):o[m]=tuple(c)+(255,)
def cir(x,y,r):return np.hypot(X-x,Y-y)<r
def linea(P,r):   # banda de grosor r a lo largo de los puntos
    m=np.zeros((H,W),bool)
    for (a,b),(c,d) in zip(P,P[1:]):
        t=np.clip(((X-a)*(c-a)+(Y-b)*(d-b))/((c-a)**2+(d-b)**2),0,1);m|=np.hypot(X-a-t*(c-a),Y-b-t*(d-b))<r
    return m
tela=pol([(6,8),(6.6,6),(8,3.6),(10,2),(12,1),(14,0),(20,0),(22,1),(25,2),(28,4),(31,6),(33,9),(34,12),(34,14),(8,18),(8,14),(9,12),(8,10)])
pon(tela,R)
pon(tela&~pol([(6,10),(8,7),(10,4),(13,2),(20,2),(24,4),(40,4),(40,30),(0,30)]),RL)          # luz de arriba
pon(tela&pol([(24,1),(28,3),(33,7),(36,14),(32.4,14),(31.4,10),(29.4,7),(26.5,5),(24,4)]),RO)   # sombra derecha
pon(tela&pol([(8,9.6),(10,8),(12,8.4),(13,10.4),(16.6,12.6),(16.6,14),(8,18),(6,14)]),RO)     # hueco bajo la punta
# borde: el contorno del pixelado, con los escalones afinados
u=pol([(15,12),(36,12),(38,14),(38,18),(36,20),(20,20),(18,22),(15.6,22.6),(14.6,24),(14,26),(8,26),(6,24),(6,18),(8,16),(11,14)])
pon(u,B1)
pon(u&pol([(15,12),(36,12),(36,14),(16.4,14),(12.5,16),(8,18),(8,16),(11,14)]),B2)              # sombra de arriba
pon(u&pol([(18,16),(36,16),(36,18),(19,18),(15.5,20),(13.4,21.4),(12,24),(9,24),(8,23),(8,20),(10,18.6),(13.5,17.6)]),B)
b=cir(4,12,4.1);pon(b,B);pon(b&~cir(4,10.4,4.2),(214,214,214))
guarda('spr_gorro_navidad',[Image.fromarray(o.astype('uint8')).resize((W*2,H*2),0)])
def vis(g):
    f=Image.open('ui/bg_lg/0.png').convert('RGBA');q=Image.open('ui/spr_letters_super/1.png').convert('RGBA');f.alpha_composite(q,(384,144));f.alpha_composite(g,(356,108));return f.crop((345,95,480,215)).resize((810,720),0)
s=Image.new('RGB',(1640,720));s.paste(vis(fr('spr_gorro_navidad')[0].resize((76,52),0)).convert('RGB'),(0,0));s.paste(vis(Image.open('ui/spr_gorro_navidad/0.png').convert('RGBA')).convert('RGB'),(830,0));s.save('tit/gorro.png')
