const fs=require('fs');let s=fs.readFileSync('scripts/scr_auto_tile/scr_auto_tile.gml','utf8').replace(/\r/g,'');
let a=s.indexOf('    if w_up\n'),b=s.indexOf('return tile',a);let c=s.slice(a,b).replace(/\bif (w_\w+)/g,'if ($1)');
const f=new Function('w_up','w_right','w_down','w_left','w_upleft','w_upright','w_downleft','w_downright','_cy','room_height','vent1','vent2','vent3','vent4','borde1','borde2','_cx','_obj','irandom','random','choose','var tile=44;'+c+';return tile');
const o={};for(let m=0;m<256;m++){const v=[...Array(8)].map((_,i)=>!!(m>>i&1));let t;try{t=f(...v,0,999,0,0,0,0,0,0,0,0,()=>0,()=>0,x=>x)}catch(e){console.log(e.message);break}
const [u,r,d,l,ul,ur,dl,dr]=v;const k=+u|r<<1|d<<2|l<<3|(ul&&u&&l)<<4|(ur&&u&&r)<<5|(dl&&d&&l)<<6|(dr&&d&&r)<<7;(o[t]=o[t]||new Set).add(k)}
const q={};for(const t in o)q[t]=[...o[t]];fs.writeFileSync(process.argv[2],JSON.stringify(q));console.log(Object.keys(q).length,JSON.stringify(q))
