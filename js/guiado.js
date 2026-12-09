/* ===== Registro paso a paso (lo abre el código QR del local, en /ingreso/) · reemplaza a js/ingreso.js, que se queda solo para las páginas viejas del servidor =====
   Dos caminos, con letra grande y una sola pregunta por pantalla (pensado también para personas mayores):
   - «Es mi primera vez»   → placa, vehículo, qué se hizo, aceite (sellado o a granel; marca y viscosidad de una lista), cantidad y filtros
                             (los mismos del cotizador), datos del cliente y resumen. Todo llega a la hoja CONTROL 2026 ya con valores.
   - «Ya he cambiado aquí» → placa + kilometraje. Si en la hoja falta el celular, se le pide (el correo es opcional).
                             El kilometraje queda PENDIENTE en CONTROL 2026 (columna L) hasta que el taller escribe SÍ.
   Usa las mismas listas del cotizador: VEH, REFV, MOT, QOILS, P y JRGOil (js/cotizador.js). */
(function(){
const WA='573181212695';
const num=v=>{const n=parseInt(String(v==null?'':v).replace(/\D/g,''),10);return isNaN(n)?0:n};
const miles=n=>n?Number(n).toLocaleString('es-CO'):'';
const hoy=()=>{const d=new Date(),p=n=>String(n).padStart(2,'0');return d.getFullYear()+'-'+p(d.getMonth()+1)+'-'+p(d.getDate())};
const q4=n=>Math.round(n*4)/4;
// 4.25 -> "4 1/4"  (como se escribe la cantidad en la hoja)
const frac=n=>{n=q4(n);const e=Math.floor(n),r=Math.round((n-e)*4);return((e||!r?e:'')+(r?(e?' ':'')+['','1/4','1/2','3/4'][r]:'')).toString().trim()};
const wa=t=>'https://wa.me/'+WA+'?text='+encodeURIComponent(t);
const MSG={placa:'Revisa la placa: debe verse como ABC123 (carro) o ABC12D (moto).',celular:'Escribe un celular colombiano de 10 dígitos que empiece por 3.',km:'Escribe el kilometraje que marca tu tablero (solo números, por ejemplo 48000).',fecha:'Revisa la fecha del cambio (no puede ser futura).',acepta:'Debes aceptar el tratamiento de datos para registrarte.',valor:'Revisa el valor (solo números, por ejemplo 20000).',cantidad:'Revisa la cantidad de aceite.',celular_distinto:'Esa placa ya está registrada con otro celular. Escribe el mismo celular con el que te registraste o escríbenos por WhatsApp.',ocupado:'Hay muchas solicitudes en este momento. Intenta de nuevo en un minuto.',sin_api:'El registro en línea todavía no está activado. Escríbenos por WhatsApp y te registramos.',red:'No pudimos enviar tu registro. Revisa tu conexión e intenta de nuevo.',error:'No pudimos guardar tu registro. Intenta de nuevo o escríbenos por WhatsApp.'};
let S={};
const err=t=>{const e=$('#gerr');e.innerHTML=t||'';e.hidden=!t};
const cls2tipo=c=>({carro:'Carro',camioneta:'Camioneta',camion:'Camión',moto:'Moto'}[c]||'Carro');
const HTML={},ON={},CHK={};
/* ---------- pasos de cada camino ---------- */
const pasos=()=>S.modo==='cliente'?['ckm'].concat(S.pedirCel?['ccel']:[])
 :['placa','veh','hizo'].concat(S.hizo==='mano'?['mano']:['aceite','cant']).concat(['datos','resumen']);
/* ---------- códigos cortos de filtros para la hoja (como los escribe el taller: DO4905, HCX3387, FT529…) ---------- */
const MARCAS_F=/^(PREMIUM|FRANIG|PARTMO|ELEMFIL|FILTRAIRE|OEM|FLEETGUARD|SAKURA|FILTRO|ACEITE|AIRE|GASOLINA|DIESEL)$/;
function codigo(p,id){if(!p)return'';const R=REFV[S.marca+'|'+S.modelo],rec=((R&&R[id==='ft'?'fc':id])||[]).slice().sort((a,b)=>b.length-a.length),t=String(p.n).toUpperCase().split(/\s+/);
 for(const w of t){const N=w.replace(/[^A-Z0-9]/g,'');if(!/\d/.test(N))continue;const c=rec.find(x=>N===x||(N.length>x.length&&N.endsWith(x)));if(c)return c}   // si el taller ya usa esa referencia en este modelo, se escribe como la escribe el taller
 for(let i=0;i<t.length;i++){const w=t[i];if(MARCAS_F.test(w))continue;
  if(/^[A-Z]{1,4}$/.test(w)&&/^\d{2,}[A-Z0-9]*$/.test(t[i+1]||''))return(w+t[i+1]).replace(/[^A-Z0-9]/g,'');
  if(/\d/.test(w)&&!/[.:]/.test(w)&&/^[A-Z]{0,6}-?\d{2,}[A-Z0-9-]*$/.test(w))return w.replace(/[^A-Z0-9]/g,'')}
 return''}
/* ---------- referencias completas del filtro para la hoja, como las escribe el taller (orden del dueño 2-dic-2026) ----------
   Ej. Aveo: aire «AIP-679 - FT AVEO», aceite «HCX-3387 - DO4120 - A-111 ROSCA M18X1,5».
   Primero el filtro que se puso; luego los nuestros que son la MISMA pieza (mismo grupo en EQ_DATA de js/equivalencias.js)
   y los otros que el cotizador ofrece para ese modelo; al final la rosca (sale del nombre del producto: «R:M18X1.5», «ROSCA M20x1.5»). */
const MARCA_INI=/^(PREMIUM|FRANIG|PARTMO|ELEMFIL|FILTRAIRE|SAKURA|FLEETGUARD|OEM)\s+/;
function refDe(p,id){if(!p)return'';const n=String(p.n).toUpperCase().replace(MARCA_INI,'').replace(/\s+/g,' ').trim();
 if(p.b==='Filtraire'||/(^|\s)FT(\s|-|$)/.test(n)){const m=n.match(/\bFT[\s-]*(\d{3,})\b/)||n.match(/\b(\d{3,})[\s-]*FT\b/);if(m)return'FT-'+m[1];const w=n.match(/\bFT\s+([A-Z]{3,})/);if(w)return'FT '+w[1]}
 const t=n.split(' ');
 for(let i=0;i<t.length;i++){const w=t[i].replace(/^-+|-+$/g,'');if(!w||MARCAS_F.test(w)||MARCAS_V().has((t[i-1]||'').replace(/-+$/,'')))continue;   // «MAZDA BT-50» es el modelo, no la referencia
  if(/^[A-Z]{1,4}$/.test(w)&&/^\d{2,}[A-Z0-9]*$/.test((t[i+1]||'').replace(/-+$/,'')))return w+'-'+t[i+1].replace(/-+$/,'');   // «HCX 3387» → HCX-3387
  if(/\d/.test(w)&&!/[.:\/]/.test(w)&&/^[A-Z]{0,6}-?[A-Z]?\d{2,}[A-Z0-9-]*$/.test(w))return w}
 return''}
let _mv=null;const MARCAS_V=()=>_mv||(_mv=new Set(Object.keys(VEH).map(k=>k.toUpperCase().split(' ')[0])));
const normRef=s=>String(s).toUpperCase().replace(/[^A-Z0-9]/g,'');
function roscaDe(l){for(const p of l){const m=String(p&&p.n||'').toUpperCase().match(/(?:R:\s*|ROSCA\s+)(M\s*\d+\s*X\s*\d+(?:[.,]\d+)?|\d+\s*-?\s*\d+\/\d+\s*(?:X\s*\d+)?|\d+\/\d+\s*X\s*\d+|\d+)(?=\s|"|\\|$)/);
  if(m)return'ROSCA '+m[1].replace(/\s+/g,'').replace(/(M\d+X\d+)\.(\d+)/,'$1,$2')}return''}
function celdaFiltro(f,id){if(!f||!f.on)return'';const p=f.ops.find(o=>String(o.id)===String(f.sel));
 if(!p)return'';const hubs=(window.EQ&&EQ.filas&&EQ.filas[p.id])||[],mismo=o=>{const h=(window.EQ&&EQ.filas&&EQ.filas[o.id])||[];return h.some(x=>hubs.includes(x))};
 const refs=[],vistos=new Set(),add=r=>{const k=normRef(r);if(!r||k.length<3||vistos.has(k))return;vistos.add(k);refs.push(r)};
 add(refDe(p,id)||nomAceite(p.n).replace(/^(FILTRO\s+)?(DE\s+)?(AIRE|ACEITE|COMBUSTIBLE|GASOLINA)\s+/,'').slice(0,30));
 f.ops.filter(o=>o!==p&&mismo(o)).forEach(o=>add(refDe(o,id)));          // la misma pieza en otra marca que sí tenemos
 if(window.EQ&&hubs.length){const m=EQ.porMarca(hubs);['Elemfil','Franig','Premium','Partmo','Filtraire'].forEach(b=>{const c=m[b]&&[...m[b].values()][0];if(c&&refs.length<3)add(String(c).toUpperCase())})}
 f.ops.filter(o=>o!==p&&!mismo(o)&&(o._rec||o._mm)).forEach(o=>{if(refs.length<4)add(refDe(o,id))});   // las otras que le sirven a este modelo (las que ya usó el taller van primero en f.ops)
 const r=id==='fi'?roscaDe([p].concat(f.ops.filter(mismo))):'';
 return(f.n>1?f.n+' x ':'')+refs.slice(0,4).join(' - ')+(r?' '+r:'')}
/* ---------- aceite: una sola fila por aceite (cuarto y galón juntos, como en el cotizador) ---------- */
const nomAceite=n=>String(n).toUpperCase().replace(/\b(CUARTOS?|GALON(ES)?|GLN|CTO|PRESENTACION|SELLADO|GRANEL)\b/g,' ').replace(/(^|\s)1\/4(?=\s|$)/g,' ').replace(/\s+/g,' ').trim();
const limpiaAceite=(n,pres)=>nomAceite(n)+(pres==='granel'?' GRANEL':' SELLADO');
/* ---------- precio del cambio (igual que el cotizador: aceite + filtros) ---------- */
function calc(){let aceite=0;try{if(S.oil)aceite=JRGOil.costoAceite(S.oil,S.cant,'mix').costo}catch(e){console.warn(e)}
 let fil=0;Object.keys(S.f||{}).forEach(id=>{const f=S.f[id];if(!f||!f.on)return;const p=f.ops.find(o=>String(o.id)===String(f.sel));fil+=(f.n||1)*(p?p.p:f.ref||0)});
 return{aceite,fil,total:Math.round(aceite+fil)}}
const nombreVeh=()=>[S.marca,S.modelo].filter(Boolean).join(' ');
/* ---------- pantalla de inicio y navegación ---------- */
function inicio(){S={};const t=$('#rpane2');if(t)t.hidden=true;$('#g0').hidden=false;$('#gw').hidden=true;$('#gok').hidden=true;err('')}
function empezar(modo,pre){S=Object.assign({modo:modo,f:{},cant:0,pres:'sellado',hizo:'aceite',hoyOk:true,fecha:hoy()},pre||{});S.p=pasos()[0];$('#g0').hidden=true;$('#gok').hidden=true;$('#gw').hidden=false;pintar();try{$('#gw').scrollIntoView({block:'start'})}catch(e){}}
window.ingresoIniciar=inicio;window.guiado=empezar;
$$('#g0 [data-g]').forEach(b=>b.onclick=()=>empezar(b.dataset.g));
const boton=()=>{const b=$('#gnext');b.disabled=false;b.textContent=S.p==='resumen'?'Registrar mi cambio':S.p==='ckm'?'Continuar':S.p==='ccel'?'Enviar kilometraje':'Siguiente'};
function pintar(){err('');const l=pasos(),i=l.indexOf(S.p),n=l.length;
 $('#gprog').textContent='Paso '+(i+1)+' de '+n;$('#gbar').style.width=Math.round((i+1)/n*100)+'%';
 $('#gs').innerHTML=HTML[S.p]();boton();if(ON[S.p])ON[S.p]();
 const f=$('#gs input:not([type=checkbox]):not([type=hidden]):not(.hp)');if(f&&!/Android|iPhone|Mobile/i.test(navigator.userAgent))try{f.focus({preventScroll:true})}catch(e){}}
function final(html){$('#gw').hidden=true;const o=$('#gok');o.hidden=false;o.innerHTML=html;const x=$('#g_otro');if(x)x.onclick=inicio;try{o.scrollIntoView({block:'start',behavior:'smooth'})}catch(e){}}
/* --- primera vez: placa --- */
HTML.placa=()=>`<h2 class="gt">¿Cuál es la placa de tu vehículo?</h2><p class="hint">Escríbela sin espacios. Ejemplo: ABC123 (carro) o ABC12D (moto).</p><input id="g_placa" maxlength="8" autocomplete="off" autocapitalize="characters" placeholder="ABC123" value="${esc(S.placa||'')}">`;
ON.placa=()=>{$('#g_placa').oninput=e=>{e.target.value=e.target.value.toUpperCase().replace(/[^A-Z0-9]/g,'')}};
CHK.placa=()=>{const pl=$('#g_placa').value.toUpperCase().replace(/[^A-Z0-9]/g,'');if(!/^[A-Z]{3}\d{2}[A-Z0-9]$/.test(pl))return MSG.placa;
 if(S.placa!==pl){S.placa=pl;S.exist=null;JRG.consultar(pl).then(r=>{if(S.placa===pl&&r&&r.ok&&(r.encontrado||r.registrada))S.exist=r}).catch(()=>{})}};
/* --- primera vez: vehículo (marca, modelo, tipo y motor) --- */
HTML.veh=()=>{const ks=Object.keys(VEH).sort((a,b)=>isMoto(a)-isMoto(b)||a.localeCompare(b,'es'));
 // 3-dic-2026: marca y modelo con la MISMA barra de opciones del cotizador (se toca para ver la lista y, si se quiere, se escribe para filtrarla); el cliente solo elige de la lista
 return`<h2 class="gt">¿Qué vehículo es?</h2><label for="g_marca">Marca</label><div class="gcb"><input id="g_marca" autocomplete="off" placeholder="Toca y elige: Chevrolet, Renault…" value="${esc(S.marca||'')}"></div><label for="g_modelo">Modelo</label><div class="gcb"><input id="g_modelo" autocomplete="off" placeholder="${S.marca?'Toca y elige el modelo':'Primero elige la marca'}" value="${esc(S.modelo||'')}"></div><div id="g_cls"></div><div id="g_mot"></div>`};
const sinT=t=>String(t||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().trim();
const marcasG=()=>Object.keys(VEH).sort((a,b)=>isMoto(a)-isMoto(b)||a.localeCompare(b,'es'));
const exacto=(v,l)=>l.find(o=>sinT(o)===sinT(v))||'';
// Lista desplegable igual a la del cotizador (js/cotizador.js → combo): muestra todas las opciones al tocar y filtra lo que se escriba
function gcombo(inp,opts,pick){const box=document.createElement('div');box.className='cb';inp.parentNode.style.position='relative';inp.parentNode.append(box);
 const draw=()=>{const q=sinT(inp.value),todas=opts(),l=todas.filter(o=>!q||sinT(o).includes(q)||exacto(inp.value,todas));box.innerHTML=l.map(o=>`<button type="button">${esc(o)}</button>`).join('')||(todas.length?'<em>Sin resultados. Borra y toca de nuevo para ver la lista.</em>':'<em>Primero elige la marca.</em>');box.classList.add('on')};
 inp.addEventListener('focus',draw);inp.addEventListener('click',draw);inp.addEventListener('input',()=>{draw();pick(false)});
 box.onmousedown=e=>{const bt=e.target.closest('button');if(!bt)return;e.preventDefault();inp.value=bt.textContent;box.classList.remove('on');pick(true)};
 inp.addEventListener('blur',()=>setTimeout(()=>box.classList.remove('on'),150))}
function datosVeh(){const k=S.marca,m=S.modelo;if(!k||!m){$('#g_cls').innerHTML='';$('#g_mot').innerHTML='';return}
 const R=REFV[k+'|'+m];S.clase=claseDe(k,m);S.fuel=esDiesel(k,m)?'d':'g';S.motor=null;S.cant=q4((R&&R.cu)||VEH[k][m]||4);S.fKey='';pintaCls()}
function pintaCls(){const k=S.marca,m=S.modelo,c=S.clase,ch=(v,t)=>`<button type="button" class="chip${c===v?' on':''}" data-c="${v}">${t}</button>`;
 $('#g_cls').innerHTML=isMoto(k)?'':`<label>Tipo de vehículo</label><div class="chips">${ch('carro','Carro o taxi')}${ch('camioneta','Camioneta')}${ch('camion','Camión')}</div>`+(c==='camioneta'||c==='camion'?`<label>Combustible</label><div class="chips"><button type="button" class="chip${S.fuel==='d'?' on':''}" data-f="d">Diésel</button><button type="button" class="chip${S.fuel==='g'?' on':''}" data-f="g">Gasolina</button></div>`:'');
 const mt=MOT[k+'|'+m];$('#g_mot').innerHTML=mt?`<label>Motor <small style="font-weight:400">(cambia la cantidad de aceite)</small></label><div class="chips">${mt.map((x,i)=>`<button type="button" class="chip${S.motor===x?' on':''}" data-m="${i}">${esc(x.n)}</button>`).join('')}<button type="button" class="chip${S.motor===null?' on':''}" data-m="-1">No sé / otro</button></div>`:''}
ON.veh=()=>{if(S.marca&&S.modelo)pintaCls();
 gcombo($('#g_marca'),marcasG,fin=>{const k=exacto($('#g_marca').value,marcasG());if(k!==S.marca){S.marca=k;S.modelo='';$('#g_modelo').value='';$('#g_modelo').placeholder=k?'Toca y elige el modelo':'Primero elige la marca';datosVeh()}if(fin&&k)setTimeout(()=>$('#g_modelo').focus(),50)});
 gcombo($('#g_modelo'),()=>S.marca?Object.keys(VEH[S.marca]):[],()=>{const m=S.marca?exacto($('#g_modelo').value,Object.keys(VEH[S.marca])):'';if(m!==S.modelo){S.modelo=m;datosVeh()}});
 $('#g_cls').onclick=e=>{const b=e.target.closest('button');if(!b)return;if(b.dataset.c){S.clase=b.dataset.c;S.fuel=S.clase==='carro'?'g':S.clase==='camion'?'d':S.fuel}else S.fuel=b.dataset.f;S.fKey='';pintaCls()};
 $('#g_mot').onclick=e=>{const b=e.target.closest('button');if(!b)return;const i=+b.dataset.m,R=REFV[S.marca+'|'+S.modelo];S.motor=i<0?null:MOT[S.marca+'|'+S.modelo][i];S.cant=q4(S.motor?S.motor.q:((R&&R.cu)||VEH[S.marca][S.modelo]||4));pintaCls()}};
CHK.veh=()=>{if(!S.marca)return'Toca la casilla de la marca y elige tu marca de la lista.';if(!S.modelo)return'Toca la casilla del modelo y elige tu modelo de la lista.'};
/* --- primera vez: ¿qué se hizo? --- */
HTML.hizo=()=>`<h2 class="gt">¿Qué hicimos hoy?</h2><div class="gbig"><button type="button" class="ropt${S.hizo==='aceite'?' sel':''}" data-h="aceite"><b>Cambio de aceite</b><span>Con el aceite y los filtros del taller.</span></button><button type="button" class="ropt${S.hizo==='mano'?' sel':''}" data-h="mano"><b>Solo mano de obra</b><span>Traje mi propio aceite o repuestos. Queda anotado y no cuenta como cambio.</span></button></div>`;
ON.hizo=()=>{$$('#gs [data-h]').forEach(b=>b.onclick=()=>{S.hizo=b.dataset.h;$$('#gs [data-h]').forEach(x=>x.classList.toggle('sel',x===b))})};
/* --- primera vez: aceite (sellado o a granel; marca y viscosidad de una lista, sin escribir el nombre) --- */
/* A granel (orden del dueño 2-dic-2026): NO se listan los «ACEITE GRANEL …» del inventario; se muestra la misma lista y el aceite
   elegido queda con «GRANEL» al final (ej. «MOBIL SUPER 20W50 GRANEL»). El precio es el estimado de ese aceite; el taller confirma el valor. */
let _pool=null,_poolK='';
const pool=()=>{const k=isMoto(S.marca)?'m':'c';if(_pool&&_poolK===k)return _pool;const fam=new Map();
 QOILS.filter(o=>(o.c==='am')===isMoto(S.marca)&&!/GRANEL/i.test(o.n)).forEach(o=>{const key=JRGOil.famKey(o),g=fam.get(key);
  if(!g)fam.set(key,{id:o.id,o:o,b:o.b,x:o.x,n:nomAceite(o.n),c:null,g:null});const e=fam.get(key);if(o.Lq<2){if(!e.c){e.c=o;e.id=o.id;e.o=o}}else if(!e.g)e.g=o});
 _poolK=k;return(_pool=[...fam.values()])};
const precioFam=e=>[e.c&&'cuarto '+money(e.c.p),e.g&&'galón '+money(e.g.p)].filter(Boolean).join(' · ');   // el número grande de la derecha es el precio del cuarto (o del galón si no hay cuarto)
HTML.aceite=()=>`<h2 class="gt">¿Qué aceite le pusimos?</h2><label style="margin-top:6px">¿Sellado o a granel?</label><div class="chips" id="g_pres"><button type="button" class="chip${S.pres==='sellado'?' on':''}" data-p="sellado">Sellado (cuarto o galón cerrado)</button><button type="button" class="chip${S.pres==='granel'?' on':''}" data-p="granel">A granel</button></div>
<div class="two"><div><label for="g_ob">Marca del aceite</label><select id="g_ob"></select></div><div><label for="g_ov">Viscosidad</label><select id="g_ov"></select></div></div><p class="hint" id="g_oc"></p><div class="oils" id="g_oils"></div>`;
function pintaAceites(){const pl=pool(),ob=$('#g_ob'),ov=$('#g_ov'),cb=ob.value,cv=ov.value;
 const bs=[...new Set(pl.map(o=>o.b))].sort((a,b)=>a.localeCompare(b,'es')),vs=[...new Set(pl.map(o=>o.x).filter(Boolean))].sort((a,b)=>a.localeCompare(b,'es',{numeric:true}));
 ob.innerHTML='<option value="">Todas las marcas ('+pl.length+')</option>'+bs.map(b=>`<option value="${esc(b)}">${esc(b)} (${pl.filter(o=>o.b===b).length})</option>`).join('');
 ov.innerHTML='<option value="">Toda viscosidad</option>'+vs.map(v=>`<option>${esc(v)}</option>`).join('');if(bs.includes(cb))ob.value=cb;if(vs.includes(cv))ov.value=cv;lista()}
function lista(){const b=$('#g_ob').value,v=$('#g_ov').value,l=pool().filter(o=>(!b||o.b===b)&&(!v||o.x===v));
 $('#g_oc').textContent=l.length?l.length+(l.length===1?' aceite':' aceites')+(b?' de '+b:'')+(v?' '+v:'')+'. Toca el que usamos:':'No hay aceites con esa combinación. Cambia la marca o la viscosidad.';
 const gr=S.pres==='granel',sel=S.oil&&JRGOil.famKey(S.oil);
 $('#g_oils').innerHTML=(gr?'<p class="hint" style="margin:0 0 8px">A granel: toca el aceite que le pusimos y queda anotado como «… GRANEL». El valor a granel puede variar un poco; el taller confirma el valor final.</p>':'')+l.map(o=>`<button type="button" class="oil${sel&&sel===JRGOil.famKey(o.o)?' sel':''}" data-id="${o.id}"><span>${esc(o.n+(gr?' GRANEL':''))}<small>${esc([o.x,precioFam(o)].filter(Boolean).join(' · '))}</small></span><b>${money((o.c||o.g).p)}</b></button>`).join('')}
ON.aceite=()=>{pintaAceites();$('#g_ob').onchange=lista;$('#g_ov').onchange=lista;
 $('#g_pres').onclick=e=>{const b=e.target.closest('[data-p]');if(!b)return;S.pres=b.dataset.p;$$('#g_pres .chip').forEach(x=>x.classList.toggle('on',x===b));lista()};   // el aceite elegido se conserva: solo cambia «SELLADO» / «GRANEL»
 $('#g_oils').onclick=e=>{const b=e.target.closest('.oil');if(!b)return;S.oil=P[b.dataset.id];$$('#g_oils .oil').forEach(x=>x.classList.toggle('sel',x===b))}};
CHK.aceite=()=>{if(!S.oil)return'Toca en la lista el aceite que usamos.'};
/* --- primera vez: cantidad y filtros (los del cotizador) --- */
function armarFiltros(){const k=S.marca,m=S.modelo,key=k+'|'+m+'|'+S.clase+'|'+S.fuel;if(S.fKey===key)return;S.fKey=key;S.f={};
 const ids=isMoto(k)?['fi','fa']:(S.clase!=='carro'&&S.fuel==='d')?['fi','fa','fc','ft']:['fi','fa','fc'];
 ids.forEach(id=>{const r=JRGOil.filtros(id,k,m,S.clase,S.fuel);let ops=r.ops.slice();
  const R=REFV[k+'|'+m];   // Ford: casi todos usan el DO4905 (y sus referencias) → va de primero, salvo que el modelo ya tenga filtros propios del taller
  if(id==='fi'&&k==='Ford'&&!(R&&R.fi&&R.fi.length)){const d=P.filter(p=>p.c==='fi'&&/DO4905/i.test(p.n)&&!/moto/i.test(p.s));ops=d.concat(ops.filter(o=>d.indexOf(o)<0))}
  S.f[id]={on:id==='fi'||id==='fa',n:1,ops:ops,sel:ops[0]?ops[0].id:'',ref:r.ref}})}
const FNOM={fi:'Filtro de aceite',fa:'Filtro de aire del motor',fc:'Filtro de combustible',ft:'Filtro de trampa de agua'};
HTML.cant=()=>{armarFiltros();return`<h2 class="gt">Cantidad y filtros</h2><label style="margin-top:6px">Cantidad de aceite (cuartos)</label><div class="gqty"><select id="g_qi" aria-label="Cuartos enteros">${Array.from({length:41},(_,i)=>`<option${i===Math.floor(S.cant)?' selected':''}>${i}</option>`).join('')}</select><span>y</span><select id="g_qf" aria-label="Fracción">${[['0','—'],['0.25','1/4'],['0.5','1/2'],['0.75','3/4']].map(x=>`<option value="${x[0]}"${+x[0]===q4(S.cant-Math.floor(S.cant))?' selected':''}>${x[1]}</option>`).join('')}</select><b id="g_qt"></b></div><p class="hint">Es la cantidad que lleva normalmente tu vehículo. Puedes cambiarla.</p><h3 class="sub">Filtros que le pusimos</h3><div id="g_fil"></div><div class="gtot" id="g_tot"></div>`};
function pintaFiltros(){$('#g_fil').innerHTML=Object.keys(S.f).map(id=>{const f=S.f[id],sel=f.ops.length?`<select data-s="${id}" aria-label="${FNOM[id]}">${f.ops.map(p=>`<option value="${p.id}"${String(p.id)===String(f.sel)?' selected':''}>${p._rec?'★ ':''}${esc(p.n)} · ${money(p.p)}</option>`).join('')}</select>`:`<p class="hint">No tenemos uno registrado para este modelo${f.ref?': usamos un valor promedio ('+money(f.ref)+')':''}. El taller lo anota.</p>`;
  return`<div class="fb"><div class="fh"><label class="check" style="margin-top:0"><input type="checkbox" data-o="${id}"${f.on?' checked':''}${!f.ops.length&&!f.ref?' disabled':''}> ${FNOM[id]}</label>${f.on?`<label class="fq">Cantidad <select data-n="${id}">${[1,2,3].map(x=>`<option${x===f.n?' selected':''}>${x}</option>`).join('')}</select></label>`:''}</div>${f.on?sel:''}</div>`}).join('');totales()}
function totales(){S.cant=Number($('#g_qi').value)+Number($('#g_qf').value);$('#g_qt').textContent=frac(S.cant)+' cuartos';const t=calc();$('#g_tot').innerHTML='Valor estimado del cambio: '+money(t.total)+'<br><small style="font-weight:600;color:var(--steel)">Aceite '+money(t.aceite)+' · filtros '+money(t.fil)+'. Con el cambio completo la mano de obra no tiene costo.<br>Estos son <b>valores aproximados</b>: los filtros marcados con ★ son los que más usamos en tu modelo y el taller confirma el valor final.</small>'}
ON.cant=()=>{pintaFiltros();$('#g_qi').onchange=totales;$('#g_qf').onchange=totales;
 $('#g_fil').onchange=e=>{const t=e.target,id=t.dataset.o||t.dataset.n||t.dataset.s;if(t.dataset.o){S.f[id].on=t.checked;pintaFiltros()}else if(t.dataset.n){S.f[id].n=+t.value;totales()}else{S.f[id].sel=t.value;totales()}}};
/* --- primera vez: solo mano de obra --- */
HTML.mano=()=>`<h2 class="gt">Mano de obra</h2><p class="hint">Queda anotado en tu registro como «MANO DE OBRA» y <b>no cuenta como cambio</b> para tu tarjeta.</p><label for="g_vm">Valor pagado (opcional)</label><input id="g_vm" inputmode="numeric" placeholder="Ej: 20000" value="${esc(S.vmano||'')}">`;
CHK.mano=()=>{S.vmano=num($('#g_vm').value)||'';if(S.vmano&&S.vmano<1000)return MSG.valor};
/* --- primera vez: datos del cliente --- */
/* 9-dic-2026: control POR FECHA para carros con el odómetro dañado: no se escribe km, queda la fecha del cambio (en el Excel va en la columna J) */
const kmModo=id=>`<label style="margin-top:14px">¿Cómo llevamos el control de tu cambio?</label><div class="chips" id="${id}"><button type="button" class="chip${S.kmF?'':' on'}" data-kf="0">Por kilometraje</button><button type="button" class="chip${S.kmF?' on':''}" data-kf="1">Por fecha (odómetro dañado)</button></div>`;
const kmModoOn=(id,box)=>{$('#'+id).onclick=e=>{const b=e.target.closest('[data-kf]');if(!b)return;S.kmF=b.dataset.kf==='1';$$('#'+id+' .chip').forEach(x=>x.classList.toggle('on',x===b));$('#'+box).hidden=S.kmF}};
const kmTxt=()=>S.kmF?'Por fecha (odómetro dañado)':miles(S.km)+' km';
HTML.datos=()=>`<h2 class="gt">Tus datos</h2>${S.exist?'<div class="tok">Ya teníamos tu placa registrada: este cambio se agrega a tu historial.</div>':''}${kmModo('g_kmm')}<div id="g_kmw"${S.kmF?' hidden':''}><label for="g_km">Kilometraje actual (el que marca tu tablero) *</label><input id="g_km" inputmode="numeric" placeholder="Ej: 48000" value="${esc(S.km||'')}"></div><p class="hint" style="margin-top:6px">Si tu tablero no marca el kilometraje, elige «Por fecha»: tu próximo cambio se calcula por tiempo desde la fecha del cambio.</p><label for="g_cel">Celular *</label><input id="g_cel" inputmode="tel" autocomplete="tel" placeholder="3001234567" value="${esc(S.cel||'')}"><label for="g_nom">Tu nombre (opcional)</label><input id="g_nom" autocomplete="name" value="${esc(S.nombre||'')}"><label for="g_cor">Correo (opcional, para recordarte tu próximo cambio)</label><input id="g_cor" type="email" autocomplete="email" placeholder="tucorreo@gmail.com" value="${esc(S.correo||'')}">
<label style="margin-top:18px">¿El cambio fue hoy?</label><div class="chips" id="g_hoy"><button type="button" class="chip${S.hoyOk?' on':''}" data-h="1">Sí, hoy</button><button type="button" class="chip${S.hoyOk?'':' on'}" data-h="0">Otra fecha</button></div><div id="g_fw"${S.hoyOk?' hidden':''}><input id="g_fec" type="date" max="${hoy()}" value="${esc(S.fecha||hoy())}"></div>
<input id="g_web" class="hp" tabindex="-1" autocomplete="off" aria-hidden="true"><label class="check" style="align-items:flex-start;margin-top:18px"><input type="checkbox" id="g_ok"${S.acepta?' checked':''}> <span>Autorizo a Multiservicios JRG a guardar estos datos para llevar el registro de mis cambios y contactarme sobre mi vehículo, según el <a role="button" tabindex="0" href="/datos/" data-go="datos">tratamiento de datos personales</a>. *</span></label>`;
ON.datos=()=>{kmModoOn('g_kmm','g_kmw');$('#g_hoy').onclick=e=>{const b=e.target.closest('[data-h]');if(!b)return;S.hoyOk=b.dataset.h==='1';$$('#g_hoy .chip').forEach(x=>x.classList.toggle('on',x===b));$('#g_fw').hidden=S.hoyOk;if(S.hoyOk)S.fecha=hoy()}};
CHK.datos=()=>{S.km=S.kmF?'':String(num($('#g_km').value)||'');S.cel=$('#g_cel').value.replace(/\D/g,'');S.nombre=$('#g_nom').value.trim();S.correo=$('#g_cor').value.trim();S.acepta=$('#g_ok').checked;S.web=$('#g_web').value;if(!S.hoyOk)S.fecha=$('#g_fec').value;
 if(!S.kmF&&!(+S.km>=1000&&+S.km<=999999))return MSG.km;if(!/^3\d{9}$/.test(S.cel))return MSG.celular;
 if(S.correo&&!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(S.correo))return'Revisa el correo: debe verse como nombre@gmail.com (o déjalo vacío).';
 if(!S.fecha||S.fecha>hoy())return MSG.fecha;if(!S.acepta)return MSG.acepta};
/* --- primera vez: resumen y envío --- */
HTML.resumen=()=>{const t=calc(),F=Object.keys(S.f||{}).filter(id=>S.f[id].on).map(id=>{const f=S.f[id],p=f.ops.find(o=>String(o.id)===String(f.sel));const c=celdaFiltro(Object.assign({},f,{n:1}),id);return(f.n>1?f.n+' × ':'')+FNOM[id].toLowerCase()+(c?': '+c:'')}),L=[['Placa',S.placa],['Vehículo',nombreVeh()+' · '+cls2tipo(isMoto(S.marca)?'moto':S.clase)]];
 if(S.hizo==='mano')L.push(['Servicio','Solo mano de obra'+(S.vmano?' · '+money(S.vmano):'')]);else L.push(['Aceite',limpiaAceite(S.oil.n,S.pres)],['Cantidad',frac(S.cant)+' cuartos'],['Filtros',F.join(" · ")||'ninguno'],['Valor estimado',money(t.total)]);
 L.push(['Kilometraje',kmTxt()],['Fecha',S.fecha.split('-').reverse().join('/')],['Celular',S.cel]);if(S.nombre)L.push(['Nombre',S.nombre]);if(S.correo)L.push(['Correo',S.correo]);
 return`<h2 class="gt">Revisa y registra</h2><dl class="gsum">${L.map(x=>`<dt>${x[0]}</dt><dd>${esc(String(x[1]))}</dd>`).join('')}</dl><p class="hint">Si algo está mal, toca «Atrás». Quedará anotado en la hoja de control del taller.</p>`};
async function enviarPrimera(){const t=calc(),mano=S.hizo==='mano',cod=id=>celdaFiltro((S.f||{})[id],id);
 const pay={placa:S.placa,tipo:cls2tipo(isMoto(S.marca)?'moto':S.clase),clase:isMoto(S.marca)?'moto':S.clase,marca:S.marca,modelo:S.modelo,nombre:S.nombre,celular:S.cel,km:S.km,kmFecha:!!S.kmF,valor:String(mano?(S.vmano||''):(t.total||'')),aceite:mano?'MANO DE OBRA':limpiaAceite(S.oil.n,S.pres),cantidad:mano?'':String(S.cant),pres:mano?'':S.pres,mano:mano,fa:mano?'':cod('fa'),fi:mano?'':cod('fi'),fc:mano?'':[cod('fc'),cod('ft')].filter(Boolean).join(' + '),fecha:S.fecha,correo:S.correo,recordar:!!S.correo,acepta:true,web:S.web||''};
 return{pay,r:await JRG.registrar(pay)}}
async function terminarPrimera(){const b=$('#gnext');b.disabled=true;b.textContent='Guardando…';const{pay,r}=await enviarPrimera();boton();
 if(!r||!r.ok)return err(MSG[r&&r.error]||MSG.error);
 const nu=!r.duplicado&&r.nuevo!==false;let tj='';try{if(window.JRGTarjeta&&nu&&!pay.mano)tj=JRGTarjeta.html({vehiculo:nombreVeh()||'Mi vehículo',contacto:{nombre:S.nombre},cambios:[{f:pay.fecha,aceite:pay.aceite,cant:pay.cantidad,km:pay.kmFecha?pay.fecha:pay.km,valor:pay.valor}]},pay.placa,{status:false,reg:true})}catch(x){console.warn(x)}
 const pr=r.promo?'<div class="tok">¡Este cambio tiene la promoción! El taller te cobra la mitad del valor.</div>':'',d=r.duplicado?'Ese cambio ya estaba registrado para esta placa.':pay.mano?'Anotamos la mano de obra en tu registro. No cuenta como cambio.':r.nuevo===false?'Listo, agregamos este cambio al historial de tu vehículo.':'Tu vehículo quedó registrado. Ya puedes buscar tu historial con tu placa cuando quieras.';
 const pl=pay.placa,ce=pay.celular;
 final(`<h3 class="gt">¡Listo!</h3><p style="font:400 1.6rem 'Alfa Slab One';color:var(--red);margin:6px 0">${esc(pl)}</p><p>${d}</p>${pr}${tj}<div class="cta" style="margin:16px 0 0"><button class="btn red" type="button" id="g_h">Ver mi tarjeta de cambio</button><button class="btn blue" type="button" data-go="cotizar">Cotizar mi próximo cambio</button><button class="chip" type="button" id="g_otro">Registrar otro vehículo</button></div>`);
 $('#g_h').onclick=()=>verTarjeta(pl,ce)}
/* ---------- camino «Ya he cambiado aquí»: placa + kilometraje ---------- */
HTML.ckm=()=>`<h2 class="gt">Tu placa y tu kilometraje</h2><p class="hint">Escribe la placa y el kilometraje que marca tu tablero. Así el taller lo tiene listo cuando hagamos tu cambio.</p><label for="g_cp">Placa *</label><input id="g_cp" maxlength="8" autocomplete="off" autocapitalize="characters" placeholder="ABC123" value="${esc(S.placa||'')}">${kmModo('g_ckm')}<div id="g_ckw"${S.kmF?' hidden':''}><label for="g_ck">Kilometraje actual *</label><input id="g_ck" inputmode="numeric" autocomplete="off" placeholder="Ej: 48000" value="${esc(S.km||'')}"></div><div id="g_nf"></div>`;
ON.ckm=()=>{kmModoOn('g_ckm','g_ckw');$('#g_cp').oninput=e=>{e.target.value=e.target.value.toUpperCase().replace(/[^A-Z0-9]/g,'')}};
HTML.ccel=()=>`<h2 class="gt">Nos falta tu celular</h2><p class="hint">En tu registro no tenemos tu número. Escríbelo para poder avisarte de tu próximo cambio.</p><label for="g_cc">Celular *</label><input id="g_cc" inputmode="tel" autocomplete="tel" placeholder="3001234567" value="${esc(S.cel||'')}"><label for="g_ce">Correo (opcional)</label><input id="g_ce" type="email" autocomplete="email" placeholder="tucorreo@gmail.com" value="${esc(S.correo||'')}"><p class="hint"><button type="button" id="g_skip" style="background:none;border:0;color:var(--blue);font:inherit;text-decoration:underline;cursor:pointer;padding:0">Ahora no, solo enviar el kilometraje</button></p>`;
ON.ccel=()=>{$('#g_skip').onclick=()=>{S.cel='';S.correo='';enviarKm()}};
async function consultarKm(){const pl=$('#g_cp').value.toUpperCase().replace(/[^A-Z0-9]/g,''),k=S.kmF?0:num($('#g_ck').value);
 if(!/^[A-Z]{3}\d{2}[A-Z0-9]$/.test(pl))return err(MSG.placa);if(!S.kmF&&(!k||k<100))return err(MSG.km);if(k>999999)return err('Ese kilometraje parece muy alto. Revísalo.');
 S.placa=pl;S.km=S.kmF?'':String(k);const b=$('#gnext');b.disabled=true;b.textContent='Buscando…';$('#g_nf').innerHTML='<p class="hint">Consultando la placa '+pl+'… la primera vez puede tardar unos 15 segundos.</p>';
 const r=await JRG.consultar(pl);boton();$('#g_nf').innerHTML='';
 if(!r||!r.ok)return err('No pudimos consultar el registro en este momento. Intenta de nuevo o <a class="lk" target="_blank" rel="noopener" href="'+wa('Hola, mi placa es '+pl+' y mi kilometraje actual es '+miles(k)+' km.')+'">envíanos la placa y el kilometraje por WhatsApp</a>.');
 if(!r.encontrado&&!r.registrada){$('#g_nf').innerHTML='<div class="panel" style="margin-top:16px"><h3 style="color:var(--navy);font-size:1.3rem">No encontramos la placa '+esc(pl)+'</h3><p>Si es tu primera vez en Multiservicios JRG, regístrate: ya llevamos tu placa y tu kilometraje escritos.</p><div class="cta" style="margin:14px 0 0"><button class="btn red" type="button" id="g_nr">Es mi primera vez</button><button class="chip" type="button" id="g_rv">Revisar la placa</button></div></div>';
  $('#g_nr').onclick=()=>empezar('primera',{placa:pl,km:S.kmF?'':String(k),kmF:S.kmF});$('#g_rv').onclick=()=>{$('#g_cp').focus();$('#g_cp').select()};return}
 const cam=r.cambios||[],ult=window.JRGKm?JRGKm.kmNum(cam[0]&&cam[0].km):num(cam[0]&&cam[0].km);
 if(!S.kmF&&ult&&k<ult)return err('El kilometraje no puede ser menor al último confirmado ('+miles(ult)+' km). Revísalo.');
 S.exist=r;S.pedirCel=!!r.sinCel;if(S.pedirCel){S.p='ccel';pintar();return}
 await enviarKm()}
async function enviarKm(){const b=$('#gnext');b.disabled=true;b.textContent='Enviando…';
 const d=S.kmF?{placa:S.placa,kmFecha:true}:{placa:S.placa,km:Number(S.km)};if(S.cel){d.celular=S.cel;if(S.correo){d.correo=S.correo;d.acepta=true}}
 const q=await JRG.km(d);boton();
 if(q&&q.error==='ocupado')return err('Ya enviaste varios kilometrajes con esta placa. Intenta de nuevo en una hora o díselo al técnico.');
 if(q&&q.error==='celular_distinto')return err(MSG.celular_distinto);
 if(q&&q.error==='no_registrada'){S.pedirCel=false;S.p='ckm';pintar();return err('No encontramos esa placa. Revísala o elige «Es mi primera vez».')}
 const cam=(S.exist&&S.exist.cambios)||[];let tj='';
 if(cam.length&&window.JRGTarjeta){try{tj=JRGTarjeta.html(S.exist,S.placa,{status:false,kmp:q&&q.ok&&!S.kmF?{ok:true,km:Number(S.km),f:hoy()}:null})}catch(e){console.warn(e)}}
 const ok=q&&q.ok,pl=S.placa,msg=ok?`<h3 class="gt">${S.kmF?'¡Gracias! Anotamos tu visita de hoy (control por fecha)':'¡Gracias! Recibimos '+miles(S.km)+' km'}</h3><p>Quedó anotado para la placa <b>${esc(pl)}</b>. El taller lo agrega a tu cambio${S.cel?' y ya tenemos tu celular':''}.</p>`
  :`<h3 class="gt">Casi listo</h3><p>Por ahora no pudimos guardar el kilometraje directamente. Envíanoslo por WhatsApp (ya va escrito) y lo anotamos.</p><div class="cta" style="margin:14px 0 0"><a class="btn wa" target="_blank" rel="noopener" href="${wa(S.kmF?'Hola, mi placa es '+pl+'. Mi vehículo tiene el odómetro dañado: llevamos el control por fecha.':'Hola, mi placa es '+pl+' y mi kilometraje actual es '+miles(S.km)+' km.')}">Enviar por WhatsApp</a></div>`;
 final(msg+tj+`<div class="cta" style="margin:16px 0 0">${cam.length?'<button class="btn blue" type="button" id="g_h">Ver mi historial completo</button>':''}<button class="btn red" type="button" data-go="cotizar">Cotizar mi cambio</button><button class="chip" type="button" id="g_otro">Registrar otro vehículo</button></div>`);
 const h=$('#g_h');if(h)h.onclick=()=>verTarjeta(pl,'')}
/* ---------- botones Atrás / Siguiente ---------- */
$('#gnext').onclick=async()=>{err('');
 if(S.p==='ckm')return consultarKm();
 if(S.p==='ccel'){S.cel=$('#g_cc').value.replace(/\D/g,'');S.correo=$('#g_ce').value.trim();if(!/^3\d{9}$/.test(S.cel))return err(MSG.celular);if(S.correo&&!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(S.correo))return err('Revisa el correo (o déjalo vacío).');return enviarKm()}
 const e=CHK[S.p]&&CHK[S.p]();if(e)return err(e);
 if(S.p==='resumen')return terminarPrimera();
 const l=pasos();S.p=l[l.indexOf(S.p)+1];pintar();try{$('#gw').scrollIntoView({block:'start'})}catch(x){}};
$('#gback').onclick=()=>{err('');const l=pasos(),i=l.indexOf(S.p);if(i<=0)return inicio();S.p=l[i-1];if(S.p==='ckm')S.pedirCel=false;pintar()};
window.JRGRegistro={celdaFiltro,refDe,roscaDe,nomAceite};   // también para revisar desde la consola
inicio();
})();
