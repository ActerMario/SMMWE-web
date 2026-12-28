# Monta la HD aparte y la cambia al final de golpe, para que el 8768 nunca se vea a medias
A=D:/Temp/smmwe-hd-monta; mkdir -p $A; rm -f $A/html5game/hd*_*.png; cp -r D:/Temp/smmwe-out-hd/. $A/; cp D:/Temp/hd/voz/snd_SMM_intro.ogg D:/Temp/hd/voz/snd_SMM_intro.mp3 $A/html5game/
cd D:/Temp/hd; python hd.py $A spr vn fo pi nw dv ci of rs | grep -v "no est"; node --check $A/html5game/SMM_WE.js && cp -r $A/. D:/Temp/smmwe-hd/ && echo hd_lista
