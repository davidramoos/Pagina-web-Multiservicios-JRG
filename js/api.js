/* ===== Conexión con la hoja de Google (vía Apps Script) =====
   Si JRG_API está vacío, la página usa los datos de ejemplo de registro.js. */
// Conexión con el Apps Script (la hoja de Google). La URL está en js/config.js.
// Si no hay URL, la página funciona en modo demo con los datos de registro.js
(function(){
const api=()=>(window.JRG_API||'').trim();
const demo=p=>{const r=(typeof REGISTRO!=='undefined')&&REGISTRO[p];
 if(!r)return{ok:true,encontrado:false,registrada:false};
 return{ok:true,encontrado:true,placa:p,vehiculo:r.marca+' '+r.modelo+' '+r.anio,
  cambios:r.cambios.map(c=>({f:c.f,aceite:c.aceite,cant:'',fa:'',fi:c.filtro?'incluido':'',fc:'',valor:c.total,total:'',km:String(c.km),prox:''}))}};
// Pide con un tope de 60 s para que la página no se quede cargando para siempre si el script demora
async function pedir(url,opt){const ac=new AbortController(),t=setTimeout(()=>ac.abort(),60000);
 let r;try{r=await fetch(url,Object.assign({signal:ac.signal},opt||{}))}catch(e){console.warn('JRG: no se pudo contactar el script',e);return{ok:false,error:'red'}}finally{clearTimeout(t)}
 try{return await r.json()}catch(e){console.warn('JRG: el script no devolvió JSON (revisa que esté implementado como "Cualquier persona")',r&&r.status);return{ok:false,error:'formato'}}}
// Todo lo que la página le pide a la hoja pasa por aquí: consultar placa, registrar vehículo, km, correo y citas
window.JRG={
 conectado:()=>!!api(),
 async consultar(placa,cel){if(!api())return demo(placa);
  return pedir(api()+'?action=buscar&placa='+encodeURIComponent(placa)+(cel?'&celular='+encodeURIComponent(cel):''))},
 async correo(d){if(!api())return{ok:false,error:'sin_api'};
  return pedir(api(),{method:'POST',body:JSON.stringify(Object.assign({action:'correo'},d))})},
 async kmPend(placa){if(!api())return{ok:false};try{return await pedir(api()+'?action=kmpend&placa='+encodeURIComponent(placa))}catch(e){return{ok:false}}},
 async km(d){if(!api())return{ok:false,error:'sin_api'};
  return pedir(api(),{method:'POST',body:JSON.stringify(Object.assign({action:'km'},d))})},
 async citas(desde,hasta){if(!api())return{ok:false,error:'sin_api'};
  return pedir(api()+'?action=citas&desde='+encodeURIComponent(desde)+'&hasta='+encodeURIComponent(hasta))},
 async agendar(d){if(!api())return{ok:false,error:'sin_api'};
  return pedir(api(),{method:'POST',body:JSON.stringify(Object.assign({action:'agendar'},d))})},
 async registrar(d){if(!api())return{ok:false,error:'sin_api'};
  return pedir(api(),{method:'POST',body:JSON.stringify(Object.assign({action:'registrar'},d))})}
};
})();
