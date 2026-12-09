/* ===== Buscador inteligente de la tienda (4-dic-2026) =====
   Lo usan el buscador de la cabecera (sugerencias, js/utilidades.js) y la tienda (js/tienda.js): window.JRGBuscar(texto) → {l:[productos], parcial}.
   Qué hace además de buscar las palabras en el nombre:
   - Ignora palabras de relleno («de», «para», «el»…), tildes, mayúsculas y plurales («filtros» = «filtro», «pastillas» = «pastilla»).
   - Entiende palabras de tipo de producto (SIN): «filtro» = cualquier filtro, «cabina/polen» = aire acondicionado, «gasolina» = combustible,
     «freno» = pastillas, «luz/led» = bombillos, etc.
   - Si una palabra es un VEHÍCULO de la lista del cotizador (VEH en js/vehiculos.js: «sail», «spark gt», «picanto»…), también trae los filtros
     que le sirven a ese vehículo aunque el nombre del filtro no diga el modelo (aceite, aire, cabina, combustible y trampa), con la misma lógica
     del cotizador (JRGOil.filtros en js/cotizador.js, que usa las referencias del taller de js/referencias-taller.js).
     Ej.: «filtro sail» → todos los filtros del Sail; «sail» solo → filtros + pastillas/plumillas/etc. que digan Sail.
   - Referencias de otras marcas (Baldwin, Fleetguard…) → filtros equivalentes nuestros (js/equivalencias.js).
   - «AIP1045» encuentra «AIP-1045» (compara también sin guiones ni espacios).
   - Si nada coincide con TODAS las palabras, muestra los que coinciden con más palabras (parcial = true).
   Orden: primero los que dicen el vehículo en el nombre, luego la referencia que más usa el taller (★), luego los que tienen existencias. */
(function(){
const nz=s=>String(s).normalize('NFD').replace(/[̀-ͯ]/g,'').toLowerCase();
const cmp=s=>s.replace(/[^a-z0-9]/g,'');
const STOP=new Set('de del la el los las lo para por con y o un una unos unas mi mis en al a que se su sus carro carros vehiculo vehiculos auto autos precio precios venta comprar busco necesito tienda bogota'.split(' '));
// Palabras de tipo de producto → qué productos cuentan como coincidencia (además del texto)
const SIN=[
 [/^filtr/,p=>/^f[aicw]$/.test(p.c)],
 [/^(aceite|lubricante|lubricant)/,p=>p.c==='ac'||p.c==='am'||p.c==='vh'||(p.c==='fi')],
 [/^(cabina|polen|acondicionado|antipolen)$/,p=>p.c==='fa'&&p.s==='Aire acondicionado'],
 [/^(gasolina|combustible|acpm)$/,p=>p.c==='fc'],
 [/^(trampa|separador)$/,p=>p.c==='fc'&&/TRAMPA|SEPARADOR/i.test(p.n)],
 [/^(valvulina|hidraulico|transmision|caja|atf)$/,p=>p.c==='vh'],
 [/^grasa/,p=>p.c==='gr'],
 [/^(ambientador|olor|aromatizante)/,p=>p.c==='amb'],
 [/^silicon/,p=>p.c==='sil'],
 [/^aditivo/,p=>p.c==='adi'],
 [/^(refrigerante|coolant|anticongelante|radiador)/,p=>p.c==='ref'],
 [/^(pastilla|freno|zapata|banda)/,p=>p.c==='fre'],
 [/^(bateria|acumulador)/,p=>p.c==='bat'],
 [/^(plumilla|limpiabrisa|escobilla|limpiaparabrisa)/,p=>p.c==='plu'],
 [/^(bombillo|luz|luces|led|farola|stop|exploradora)/,p=>p.c==='bom'],
 [/^(tuerca|perno|tornillo|birlo|llave|arandela)/,p=>p.c==='tor'],
 [/^(moto|motos)$/,p=>p.c==='am'||/moto/i.test(p.s)]];
const stem=w=>w.length>4&&/es$/.test(w)&&!/[aeiou]es$/.test(w.slice(-4))?w.slice(0,-2):w.length>3&&/s$/.test(w)?w.slice(0,-1):w;
const lab=k=>((typeof GRUPOS!=='undefined'?GRUPOS:[]).find(g=>g[0]===k)||[,''])[1];
const hay=p=>p._h||(p._h=nz(p.n+' '+p.b+' '+p.s+' '+p.v+' '+lab(p.c)));
const hayC=p=>p._hc||(p._hc=cmp(nz(p.n)));
// ¿la palabra w coincide con el producto?
function coincide(p,w){const h=hay(p);if(h.includes(w))return true;const s=stem(w);if(s!==w&&h.includes(s))return true;
 if(/\d/.test(w)&&w.length>=3&&hayC(p).includes(cmp(w)))return true;
 return SIN.some(([rx,f])=>(rx.test(w)||rx.test(s))&&f(p))}

/* ---------- vehículos ---------- */
const NOVEH=new Set(['super','grand','gran','new','nuevo','nueva','serie','all','turbo','plus','sport','max','pro','gt','life','city','family','camiones','camion']);
let IDX=null;
function indice(){if(IDX)return IDX;IDX=[];if(typeof VEH==='undefined')return IDX;
 for(const k in VEH)for(const m in VEH[k]){const w=nz(m.replace(/\s*\([^)]*\)/g,'')).split(/[^a-z0-9.\-]+/).filter(Boolean);if(w.length)IDX.push({k,m,w,b:nz(k).split(/\s+/)})}
 return IDX}
// Devuelve {veh:[{k,m}], usadas:Set(palabras del vehículo)}
function vehiculos(ws){const usadas=new Set();let c=indice().filter(v=>!NOVEH.has(v.w[0])&&(v.w[0].length>=3||/\d/.test(v.w[0]))&&ws.includes(v.w[0]));
 if(!c.length)return{veh:[],usadas};
 const marcas=ws.filter(w=>c.some(v=>v.b.includes(w)));if(marcas.length)c=c.filter(v=>v.b.some(b=>marcas.includes(b)));
 const full=c.filter(v=>v.w.every(x=>ws.includes(x)));if(full.length)c=full.filter(v=>v.w.length===Math.max(...full.map(x=>x.w.length)));
 c.forEach(v=>{v.w.forEach(x=>{if(ws.includes(x))usadas.add(x)});v.b.forEach(x=>{if(ws.includes(x))usadas.add(x)})});
 return{veh:c.slice(0,8),usadas}}
const CACHE={};
// Filtros que le sirven al vehículo (los mismos del cotizador); _rk = posición de la referencia más usada por el taller
function compatibles(v){const key=v.k+'|'+v.m;if(CACHE[key])return CACHE[key];const M=new Map();
 /* Solo cuentan: los que nombran el modelo, o los que tienen una referencia que el taller ya usó en ese modelo (REFV).
    No cuentan las «referencias» que son solo la rosca (RM20X1…) ni números cortos (pueden ser años): traerían filtros de cualquier carro. */
 const R=(typeof REFV!=='undefined'&&REFV[key])||{},toks=[].concat(R.fa||[],R.fi||[],R.fc||[]).map(t=>String(t).toUpperCase()).filter(t=>!/^RM\d/.test(t)&&!/^\d{1,4}$/.test(t));
 const vw=v.w.map(x=>x.toUpperCase()),nomb=p=>{const t=' '+p.n.toUpperCase().replace(/[^A-Z0-9]+/g,' ')+' ';return vw.every(x=>t.includes(' '+x.replace(/[^A-Z0-9]+/g,' ').trim()+' '))};
 const ref=p=>{const ts=p.n.toUpperCase().split(/[^A-Z0-9]+/).filter(Boolean);for(let i=0;i<toks.length;i++){const x=toks[i];if(ts.some(t=>t===x||(t.length>x.length&&t.endsWith(x)&&/^[A-Z]{1,4}$/.test(t.slice(0,t.length-x.length)))||(t.length>=4&&x.length>t.length&&x.endsWith(t)&&/^[A-Z]{1,4}$/.test(x.slice(0,x.length-t.length)))))return i}return -1};
 const O=window.JRGOil;if(O&&O.filtros){const cl=typeof claseDe==='function'?claseDe(v.k,v.m):'carro',f=(typeof esDiesel==='function'&&esDiesel(v.k,v.m))?'d':'g';
  ['fi','fa','cab','fc','ft'].forEach(id=>{try{(O.filtros(id,v.k,v.m,cl,f).ops||[]).forEach(p=>{const i=ref(p);if(i<0&&!nomb(p))return;const r=i>=0?i:60;if(!M.has(p.id)||M.get(p.id)>r)M.set(p.id,r)})}catch(e){}})}
 return CACHE[key]=M}

function buscar(q){const raw=nz(q||'').trim();if(!raw)return{l:P.slice(),parcial:false};
 let ws=raw.split(/[\s,;/]+/).map(w=>w.replace(/^[^a-z0-9]+|[^a-z0-9.]+$/g,'')).filter(w=>w&&!STOP.has(w));if(!ws.length)ws=[raw];
 const {veh,usadas}=vehiculos(ws),resto=ws.filter(w=>!usadas.has(w));
 const comp=new Map();veh.forEach(v=>compatibles(v).forEach((r,id)=>{if(!comp.has(id)||comp.get(id)>r)comp.set(id,r)}));
 const eq=(window.EQ&&EQ.ids)?EQ.ids(q):null;
 const sc=new Map();
 P.forEach(p=>{let s=-1;
  if(ws.every(w=>coincide(p,w)))s=usadas.size?3:2;                 // todas las palabras en el producto (y el vehículo en el nombre)
  else if(comp.has(p.id)&&resto.every(w=>coincide(p,w)))s=1;         // le sirve al vehículo aunque el nombre no lo diga
  else if(eq&&eq.has(p.id))s=2;                                      // referencia de otra marca equivalente
  if(s>=0)sc.set(p.id,s*1000+(comp.has(p.id)?100-comp.get(p.id):0)+(p.st?5:0))});
 let parcial=false;
 if(!sc.size&&ws.length>1){parcial=true;let best=0;const n=new Map();
  const tipo=w=>SIN.some(([rx])=>rx.test(w)||rx.test(stem(w)));
  // cuenta las palabras «de verdad» (marca, vehículo, referencia); las de tipo de producto solo ordenan (un filtro del Logan antes que unas pastillas del Logan)
  P.forEach(p=>{const k=ws.filter(w=>!tipo(w)&&(coincide(p,w)||(usadas.has(w)&&comp.has(p.id)))).length;if(k){n.set(p.id,k);if(k>best)best=k}});
  n.forEach((k,id)=>{if(k===best)sc.set(id,k*100+ws.filter(w=>tipo(w)&&coincide(P[id],w)).length*10+(P[id].st?5:0))})}
 // 8-dic-2026: si se escribió una referencia («OLP-047», «AIP562»), el producto que ES esa referencia va primero; los que solo la mencionan, después
 const cq=raw.replace(/[^a-z0-9]/g,'');
 if(cq.length>=4&&/\d/.test(cq)&&/[a-z]/.test(cq))sc.forEach((v,id)=>{const ts=nz(P[id].n).split(/\s+/).filter(w=>!/^(premium|franig|partmo|elemfil|filtraire|oem|sakura|fleetguard|oem:)$/.test(w));
  const c0=(ts[0]||'').replace(/[^a-z0-9]/g,''),cn=ts.join('').replace(/[^a-z0-9]/g,'');
  if(c0===cq)sc.set(id,v+700);else if(cn.includes(cq))sc.set(id,v+300)});
 const l=[...sc.keys()].map(id=>P[id]).sort((a,b)=>sc.get(b.id)-sc.get(a.id)||a.id-b.id);
 return{l,parcial,veh:veh.map(v=>v.k+' '+v.m)}}
window.JRGBuscar=buscar;
})();
