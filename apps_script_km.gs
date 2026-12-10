/**
 * MULTISERVICIOS JRG - Puente entre la página web y la hoja "INVENTARIO 2026 JRG"
 *
 *  - La hoja se queda PRIVADA. Solo este script la lee.
 *  - buscar    -> devuelve ÚNICAMENTE los datos de la placa consultada: todos sus cambios (CONTROL 2026 + REGISTRO WEB)
 *                 y los datos de contacto registrados con esa placa PARCIALMENTE OCULTOS (310***8877, l***@gmail.com).
 *  - registrar -> TODO se escribe SOLO en CONTROL 2026 (no se crea ninguna hoja más): placa nueva = bloque nuevo; placa que ya está = el cambio
 *                 va en el hueco libre de su propio bloque. Si deja correo, va en la fila «CORREO …» justo debajo del celular.
 *                 Solo mano de obra = se anota («MANO DE OBRA») y no cuenta como cambio. El cambio 6.º (carros y taxis) o 7.º (camionetas y camiones) paga el 50 %.
 *  - km        -> «Ya he cambiado aquí»: queda «PENDIENTE KM …» en la columna L del bloque; al escribir SÍ se agrega solo a la columna J. Si falta el celular, se registra.
 *  - Panel como el correo (versión 20, 2-dic-2026): cada pendiente muestra placa, vehículo y los datos que trae el correo, con botones ACEPTAR / RECHAZAR; menú JRG > «Autorizar el panel en esta cuenta» para otras cuentas de Google.
 *  - Aviso inmediato (versión 19, 2-dic-2026): al llegar un registro o un kilometraje, el panel del Excel (se abre solo al abrir el Excel) te lleva en segundos a la fila de esa placa.
 *  - Filtros (versión 18, 2-dic-2026): la página manda las referencias completas del filtro (la puesta + equivalentes + rosca, ej. «HCX-3387 - DO4120 - A-111 ROSCA M18X1,5»); C/D/E admiten hasta 100/100/140 caracteres.
 *  - Pendientes (versión 16): menú JRG > «Ver pendientes de la página» abre un panel que avisa (con sonido) y te lleva solo a la fila del kilometraje o registro nuevo,
 *                 con botones Ir / Aceptar / Descartar. Al abrir el Excel se abre solo si hay pendientes. El correo de aviso trae enlace directo a la fila.
 *  - correo    -> un cliente ya registrado agrega su correo desde la tarjeta (se verifica con su celular); queda también en CONTROL 2026.
 *  - enviarRecordatorios() -> corre sola cada día: manda un correo cada ~25 días a quien aceptó (máx. 6 seguidos sin
 *                 que haga un cambio nuevo). Cada correo trae un enlace para darse de baja.
 *  - Próximo cambio (columna K de CONTROL 2026): si J trae km → km + 5.000 (mineral/granel), 7.000 (semisintético) o 10.000 (sintético); si J trae una FECHA →
 *                 fecha + 3-4 meses (mineral), 7-9 (semisintético) o 12 (sintético). Se escribe solo (nunca pisa lo que escribas a mano) y también en REGISTRO WEB.
 *                 Menú JRG > Calcular próximo cambio (km o fecha).
 *  Cómo publicarlo: ver LEEME.txt.
 */
const SHEET_ID = 'PON_AQUI_EL_ID_DE_LA_HOJA';  // copia de la Versión 6 instalada; el ID real está solo en Apps Script (no subir a un repositorio público)
const HOJA_CONTROL = 'CONTROL 2026';      // pestaña donde llevan los cambios de aceite
const HOJA_REGISTRO = 'REGISTRO WEB';     // pestaña nueva: cambios registrados desde la página
const HOJA_AVISOS = 'RECORDATORIOS';      // lista diaria (con enlace de WhatsApp) de quién está por vencer
const MAX_CONSULTAS_POR_MINUTO = 60;      // freno básico contra consultas masivas
const COLUMNAS = 11;                      // A..K de CONTROL 2026

/* ---- Recordatorios por correo: ajusta a tu gusto ---- */
const DIAS_ENTRE_CORREOS = 25;            // un correo cada ~25 días (entre 20 y 30)
const MAX_CORREOS_SEGUIDOS = 6;           // si no hace un cambio nuevo, deja de escribirle después de 6 correos
const MESES_ENTRE_CAMBIOS = 3;            // si no se sabe el tipo de aceite: próximo cambio = último cambio + 3 meses. Si se sabe, se usa MESES_CAMBIO (mineral 3, semi 7, sintético 12)
const MAX_CORREOS_POR_DIA = 80;           // el límite gratis de Gmail es ~100 al día
const LISTA_VENCIDOS_MAX_DIAS = 60;       // la lista de WhatsApp incluye vencidos hasta 60 días atrás
const TEL_NEGOCIO = '3181212695';
const NOMBRE_NEGOCIO = 'Multiservicios JRG';
const HOJA_CORREOS = 'CORREOS';           // placa, celular, correo, estado (solo quien aceptó)

/* Columnas de REGISTRO WEB */
const ENC = ['FECHA REGISTRO', 'PLACA', 'TIPO', 'MARCA', 'MODELO', 'AÑO', 'PROPIETARIO', 'CELULAR', 'KM', 'ACEITE', 'CANTIDAD (cuartos)', 'FECHA DE CAMBIO', 'ACEPTA DATOS', 'ACEPTA CORREO', 'ESTADO', 'PRÓX. CAMBIO (KM)', 'VALOR'];
const EC = ['PLACA', 'CELULAR', 'CORREO', 'FECHA ACEPTA', 'ULTIMO ENVIO', 'ENVIOS SEGUIDOS', 'ESTADO', 'TOKEN'];
const CE = { placa: 1, cel: 2, correo: 3, acepta: 4, envio: 5, envios: 6, estado: 7, token: 8 };
const C = { reg: 1, placa: 2, tipo: 3, marca: 4, modelo: 5, anio: 6, nombre: 7, cel: 8, km: 9, aceite: 10, cant: 11, fecha: 12, datos: 13, correo: 14, estado: 15, prox: 16, valor: 17 };
const COL_WEB = 12;                       // columna L de CONTROL 2026: "PENDIENTE WEB" marca las filas que llegaron de la página y el dueño aún no confirma (bórrala para confirmar)
const MARCA_WEB = 'PENDIENTE WEB';
const CORREO_AVISOS = '';                // correo(s) donde llegan los avisos de registros, kilometrajes y citas (varios separados por coma). Vacío = el de la cuenta dueña del script.
function correoAviso_() { return String(CORREO_AVISOS || '').trim() || Session.getEffectiveUser().getEmail(); }
const AVISO_MODO = 'correo';              // cómo te avisa la página de un registro, kilometraje o cita nueva: 'hoja' = solo un mensaje en la pestaña «AVISOS DE LA PÁGINA»; 'correo' = solo correo; 'ambos' = los dos
const HOJA_MENSAJES = 'AVISOS DE LA PÁGINA';
function avisarDueno_(asunto, cuerpo, botones) {   // botones = HTML opcional (ACEPTAR / RECHAZAR) que va debajo del texto
  const m = String(AVISO_MODO || 'ambos').toLowerCase();
  if (m === 'hoja' || m === 'ambos') {
    try {
      const ss = SpreadsheetApp.openById(SHEET_ID); let sh = ss.getSheetByName(HOJA_MENSAJES);
      if (!sh) { sh = ss.insertSheet(HOJA_MENSAJES); sh.getRange(1, 1, 1, 4).setValues([['FECHA', 'AVISO', 'DETALLE', 'LEÍDO']]).setFontWeight('bold'); sh.setFrozenRows(1); sh.setColumnWidth(2, 280); sh.setColumnWidth(3, 520); }
      sh.insertRowAfter(1); sh.getRange(2, 1, 1, 4).setValues([[new Date(), asunto, cuerpo, '']]).setWrap(true).setVerticalAlignment('top'); sh.getRange(2, 1).setNumberFormat('dd/mm/yyyy HH:mm');
    } catch (err) { console.error(err); }
  }
  if (m === 'correo' || m === 'ambos') { try { MailApp.sendEmail(correoAviso_(), asunto, cuerpo, botones ? { htmlBody: '<div style="font-family:Arial,sans-serif;font-size:14px;white-space:pre-wrap">' + escH_(cuerpo).replace(/(https:\/\/\S+)/g, '<a href="$1">$1</a>') + '</div>' + botones } : {}); } catch (err) { console.error(err); } }
}
function miles_(n) { return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.'); }

/* ---------- Entradas web ---------- */
// Aquí entran las consultas de la página (GET): buscar placa, baja de correos, km pendiente, citas y ping.
// Si se agrega una acción nueva, se agrega su línea aquí y su función más abajo.
function doGet(e) {
  try {
    const p = (e && e.parameter) || {};
    if (p.action === 'buscar') return json_(buscar_(p.placa, p.celular));
    if (p.action === 'baja') return pagina_(baja_(p.t));
    if (p.action === 'resp') return paginaResp_(p);                    // botones ACEPTAR / RECHAZAR del correo de aviso
    if (p.action === 'kmpend') return json_(kmPendiente_(p.placa));
    if (p.action === 'citas') return json_(citas_(p.desde, p.hasta));
    if (p.action === 'ping') return json_(ping_());
    if (p.action === 'hola') return json_({ ok: true });            // la página lo llama al abrir el registro: «despierta» el script para que la búsqueda salga rápida
    if (p.action === 'panel') return json_(panelWeb_(p));           // el panel del Excel cuando la cuenta abierta no ha dado permiso (versión 21)
    return json_({ ok: true, servicio: 'JRG' });
  } catch (err) { console.error(err); return json_({ ok: false, error: 'error' }); }
}
function ping_() {                                       // abre  TU_URL?action=ping  en el navegador para ver si todo está conectado (no muestra datos de clientes)
  const out = { ok: true, servicio: 'JRG', version: '2026-12-01' };
  try {
    const ss = SpreadsheetApp.openById(SHEET_ID), c = ss.getSheetByName(HOJA_CONTROL), r = ss.getSheetByName(HOJA_REGISTRO), m = ss.getSheetByName(HOJA_CORREOS);
    out.hoja_control = c ? 'ok (' + c.getLastRow() + ' filas)' : 'NO ENCONTRADA: revisa HOJA_CONTROL = "' + HOJA_CONTROL + '"';
    out.hoja_registro_web = r ? 'ok (' + Math.max(0, r.getLastRow() - 1) + ' registros)' : 'se crea con el primer registro';
    const ci = ss.getSheetByName(HOJA_CITAS); out.hoja_citas = ci ? 'ok (' + Math.max(0, ci.getLastRow() - 1) + ' citas)' : 'se crea con la primera cita';
    out.hoja_correos = m ? 'ok (' + Math.max(0, m.getLastRow() - 1) + ' correos)' : 'se crea con el primer correo';
    out.recordatorios_programados = ScriptApp.getProjectTriggers().some(t => t.getHandlerFunction() === 'enviarRecordatorios') ? 'si' : 'NO: ejecuta activarRecordatorios';
  } catch (err) { out.ok = false; out.error = 'No se pudo abrir la hoja: ' + err.message; }
  return out;
}
// Aquí entran los formularios de la página (POST): registrar vehículo, correo, km y agendar cita.
function doPost(e) {
  try {
    const d = JSON.parse(e.postData.contents);
    if (d.action === 'registrar') return json_(registrar_(d));
    if (d.action === 'correo') return json_(correo_(d));
    if (d.action === 'km') return json_(registrarKm_(d));
    if (d.action === 'agendar') return json_(agendar_(d));
    return json_({ ok: false, error: 'accion' });
  } catch (err) { console.error(err); return json_({ ok: false, error: 'error' }); }
}
function json_(o) {
  return ContentService.createTextOutput(JSON.stringify(o)).setMimeType(ContentService.MimeType.JSON);
}

/* ---------- Utilidades ---------- */
function normPlaca_(x) { return String(x || '').toUpperCase().replace(/[^A-Z0-9]/g, ''); }
function placaGuion_(x) {                                   // 5-dic-2026: en el Excel la placa va con guion (ABC-123, motos ABC-12D), como las escribe el taller; la página la manda sin guion
  const p = normPlaca_(x), m = p.match(/^([A-Z]{3})(\d{2}[A-Z0-9])$/); return m ? m[1] + '-' + m[2] : p;
}
const RX_PLACA = /^[A-Z]{3}\d{2}[A-Z0-9]$/;              // carro ABC123 / moto ABC12D
function limite_() {
  const c = CacheService.getScriptCache(), k = 'rl_' + Math.floor(Date.now() / 60000);
  const n = (+c.get(k) || 0) + 1; c.put(k, String(n), 90);
  return n > MAX_CONSULTAS_POR_MINUTO;
}
function extraerPlaca_(t) {                              // la placa viene escrita al final del nombre del vehículo
  const s = String(t).toUpperCase(), re = /(?:^|[^A-Z0-9])([A-Z]{3})[\s-]?(\d{2}[A-Z0-9])(?![A-Z0-9])/g;
  let m, ult = ''; while ((m = re.exec(s))) ult = m[1] + m[2]; return ult;
}
function parseFecha_(t) {                                // dd/mm/aaaa, dd-mm-aa, aaaa-mm-dd o Date -> Date | null
  if (t instanceof Date) return isNaN(t) ? null : t;
  const s = String(t || ''); let m = /(\d{4})-(\d{2})-(\d{2})/.exec(s);
  if (m) return new Date(+m[1], +m[2] - 1, +m[3]);
  m = /(?<!\d)(\d{1,2})[\/.-](\d{1,2})[\/.-](\d{2,4})(?!\d)/.exec(s);
  if (m) { let y = +m[3]; if (y < 100) y += 2000; return new Date(y, +m[2] - 1, +m[1]); }
  return null;
}
function fechaNum_(s) { const d = parseFecha_(s); return d ? d.getFullYear() * 10000 + (d.getMonth() + 1) * 100 + d.getDate() : 0; }
function numAFecha_(n) { return new Date(Math.floor(n / 10000), Math.floor(n / 100) % 100 - 1, n % 100); }
function aISO_(v) { const d = parseFecha_(v); return d ? Utilities.formatDate(d, 'America/Bogota', 'yyyy-MM-dd') : ''; }
function mesesAviso_(tipo) { return (MESES_CAMBIO[tipo] || [MESES_ENTRE_CAMBIOS])[0]; }
function diasHasta_(d) { const h = new Date(); return Math.round((d - new Date(h.getFullYear(), h.getMonth(), h.getDate())) / 864e5); }
function sinTildes_(t) { return String(t || '').normalize('NFD').replace(/[̀-ͯ]/g, ''); }

/* Lee la columna A de CONTROL una sola vez por consulta (antes se leía 2 o 3 veces y tardaba más de 40 s) */
let _COLA = null;
function colA_() {
  if (_COLA) return _COLA;
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL);
  const last = sh ? sh.getLastRow() : 0;
  _COLA = { sh: sh, A: last < 2 ? [] : sh.getRange(2, 1, last - 1, 1).getDisplayValues().map(r => String(r[0]).trim()) };
  return _COLA;
}
/* ---------- Búsqueda RÁPIDA de una placa (versión 21, 2-dic-2026) ----------
   Antes se leía TODA la columna A de CONTROL 2026 (casi 20.000 filas) en cada consulta: tardaba ~15 s.
   Ahora se usa el buscador de Sheets (TextFinder), que encuentra la placa sin traer la hoja, y solo se leen
   las filas de su bloque. Misma regla de bloques de siempre: el bloque termina donde empieza el siguiente vehículo. */
let _SHC = null, _BLQ = {};
function hojaCtl_() { if (!_SHC) _SHC = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL); return _SHC; }
function rxPlaca_(placa) { return '(^|[^A-Za-z0-9])' + placa.slice(0, 3) + '[\\s-]?' + placa.slice(3) + '([^A-Za-z0-9]|$)'; }
function iniciosPlaca_(sh, placa) {                     // filas (1, 2, 3…) donde empieza un bloque de esa placa, en orden
  const last = sh.getLastRow(); if (last < 2) return [];
  return sh.getRange(2, 1, last - 1, 1).createTextFinder(rxPlaca_(placa)).useRegularExpression(true).matchCase(false).findAll()
    .map(r => ({ f: r.getRow(), t: String(r.getDisplayValue()).trim() }))
    .filter(x => x.t && !esCel_(x.t) && extraerPlaca_(x.t) === placa).map(x => x.f).sort((a, b) => a - b);
}
function leerBloque_(sh, fila0) {                        // columnas A..L del bloque que empieza en fila0 (hasta el siguiente vehículo)
  const last = sh.getLastRow(); let n = 60;
  for (;;) {
    const cnt = Math.max(1, Math.min(n, last - fila0 + 1)), V = sh.getRange(fila0, 1, cnt, COL_WEB).getDisplayValues();
    for (let i = 1; i < V.length; i++) { const a = String(V[i][0]).trim(); if (a && !esCel_(a)) return V.slice(0, i); }
    if (fila0 + cnt - 1 >= last) return V;
    n *= 4;
  }
}
function bloquesV_(placa) {                              // [{fila0, V}] de todos los bloques de esa placa (se recuerda durante la misma consulta)
  if (_BLQ[placa]) return _BLQ[placa];
  const sh = hojaCtl_(); if (!sh) return [];
  return (_BLQ[placa] = iniciosPlaca_(sh, placa).map(f => ({ fila0: f, V: leerBloque_(sh, f) })));
}

/* ---------- Hoja REGISTRO WEB ---------- */
function hojaReg_(crear) {
  const ss = SpreadsheetApp.openById(SHEET_ID); let sh = ss.getSheetByName(HOJA_REGISTRO);
  if (!sh && crear) { sh = ss.insertSheet(HOJA_REGISTRO); sh.setFrozenRows(1); }
  if (sh && String(sh.getRange(1, ENC.length).getValue()) !== ENC[ENC.length - 1]) sh.getRange(1, 1, 1, ENC.length).setValues([ENC]);   // deja los encabezados al día
  return sh;
}
function filasReg_(sh) {                                 // todas las filas de la hoja de registro
  if (!sh || sh.getLastRow() < 2) return [];
  return sh.getRange(2, 1, sh.getLastRow() - 1, ENC.length).getValues();
}

function hojaCorreos_(crear) {
  const ss = SpreadsheetApp.openById(SHEET_ID); let sh = ss.getSheetByName(HOJA_CORREOS);
  if (!sh && crear) { sh = ss.insertSheet(HOJA_CORREOS); sh.getRange(1, 1, 1, EC.length).setValues([EC]); sh.setFrozenRows(1); }
  return sh;
}
function filasCorreos_() { const sh = hojaCorreos_(false); return !sh || sh.getLastRow() < 2 ? [] : sh.getRange(2, 1, sh.getLastRow() - 1, EC.length).getValues(); }
function mascaraCel_(c) { c = String(c || '').replace(/\D/g, ''); return c.length === 10 ? c.slice(0, 3) + '***' + c.slice(6) : ''; }
function mascaraCorreo_(e) { e = String(e || ''); const i = e.indexOf('@'); return i < 1 ? '' : e[0] + '***' + e.slice(i); }
function mascaraNombre_(n) { const p = String(n || '').trim().split(/\s+/).filter(Boolean); return p.length ? p[0] + (p[1] ? ' ' + p[1][0] + '.' : '') : ''; }
/* ---------- Verificación por celular (para ver los datos completos y los demás vehículos del cliente) ---------- */
function celsDe_(placa) {                                // todos los celulares conocidos de esa placa (REGISTRO WEB y CONTROL)
  const out = [];
  filasReg_(hojaReg_(false)).forEach(v => { if (normPlaca_(v[C.placa - 1]) === placa) { const c = String(v[C.cel - 1]).replace(/\D/g, ''); if (/^3\d{9}$/.test(c) && out.indexOf(c) < 0) out.push(c); } });
  const k = celDeControl_(placa); if (k && out.indexOf(k) < 0) out.push(k);
  return out;
}
function verificarCel_(placa, cel) {                     // 'ok' | 'no' | 'sin' (placa sin celular) | 'bloq' (demasiados intentos)
  const cache = CacheService.getScriptCache(), k = 'f_' + placa, n = +cache.get(k) || 0;
  if (n >= 5) return 'bloq';                             // 5 intentos fallidos por placa cada hora: evita adivinar celulares
  if (!/^3\d{9}$/.test(cel)) return 'no';
  const cels = celsDe_(placa); if (!cels.length) return 'sin';
  if (cels.indexOf(cel) >= 0) return 'ok';
  cache.put(k, String(n + 1), 3600); return 'no';
}
function contactoCompleto_(placa) {                      // solo se entrega a quien confirmó el celular de esa placa
  const web = filasReg_(hojaReg_(false)).filter(v => normPlaca_(v[C.placa - 1]) === placa), w0 = web.length ? web[web.length - 1] : null;
  const ce = filasCorreos_().filter(v => normPlaca_(v[CE.placa - 1]) === placa && v[CE.estado - 1] === 'ACTIVO')[0];
  const cc = ce ? '' : correoDeControl_(placa);
  return { nombre: w0 ? String(w0[C.nombre - 1]) : '', celular: celsDe_(placa)[0] || '', correo: ce ? String(ce[CE.correo - 1]) : cc, tieneCorreo: !!(ce || cc) };
}
function placasPorCel_(cel, excepto) {                   // otros vehículos registrados con ese mismo celular
  const out = [], vistos = {}; vistos[excepto] = 1;
  const add = (p, v) => { if (p && !vistos[p] && out.length < 30) { vistos[p] = 1; out.push({ placa: p, vehiculo: v }); } };
  filasReg_(hojaReg_(false)).forEach(v => { if (String(v[C.cel - 1]).replace(/\D/g, '') === cel) add(normPlaca_(v[C.placa - 1]), [v[C.marca - 1], v[C.modelo - 1], v[C.anio - 1]].join(' ').replace(/\s+/g, ' ').trim()); });
  { const sh = hojaCtl_(), last = sh ? sh.getLastRow() : 0;            // TextFinder: busca el celular sin leer toda la hoja
    if (last >= 2) sh.getRange(2, 1, last - 1, 1).createTextFinder(cel).findAll().forEach(r => {
      const m = RX_CELNUM.exec(String(r.getDisplayValue()).trim()); if (!m || m[1] !== cel) return;
      const f = r.getRow(), i0 = Math.max(2, f - 60); if (f <= i0) return;
      const A = sh.getRange(i0, 1, f - i0, 1).getDisplayValues();
      for (let i = A.length - 1; i >= 0; i--) { const t = String(A[i][0]).trim(); if (t && !esCel_(t)) { add(extraerPlaca_(t), t.replace(/[\s-]*[A-Za-z]{3}[\s-]?\d{2}[A-Za-z0-9]\s*$/, '').trim()); break; } }
    });
  }
  return out;
}
function pagina_(msg) {
  return HtmlService.createHtmlOutput('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><body style="font-family:Arial,sans-serif;text-align:center;padding:48px 20px;color:#0A2A66"><h2>' + NOMBRE_NEGOCIO + '</h2><p style="font-size:1.1rem">' + msg + '</p></body>').setTitle(NOMBRE_NEGOCIO);
}
function celDeControl_(placa) {                          // celular de la fila "CEL ..." del bloque de esa placa (solo para verificar, nunca se devuelve completo)
  for (const b of bloquesV_(placa)) for (let i = 1; i < b.V.length; i++) { const m = RX_CELNUM.exec(String(b.V[i][0]).trim()); if (m) return m[1]; }
  return '';
}

/* ---------- Lectura de CONTROL 2026 (estructura por bloques de vehículo) ----------
   Fila del vehículo:  A=VEHICULO(+placa)  B=ACEITE  C=FILTRO AIRE  D=FILTRO ACEITE  E=FILTRO COMBUSTIBLE
                       F=CANTIDAD  G=FECHA  H=VALOR  I=TOTAL CAMBIOS  J=KM  K=PROX. CAMBIO
   Filas siguientes del mismo vehículo: A vacío (o "CEL ..." con el teléfono, que NO se expone).     */
function parseBloque_(titulo, vals) {                    // función pura: se puede probar sin la hoja
  const cambios = []; let aceite = '';
  vals.forEach(r => {
    const c = r.map(x => String(x == null ? '' : x).trim());
    if (c[1]) aceite = c[1];
    if (!c[6]) return;                                   // solo filas con fecha de cambio
    if (/^PENDIENTE/i.test(c[11] || '')) return;         // llegó de la página y el dueño aún no la confirma (columna L)
    if (esMano_(c)) return;           // solo mano de obra: se anota pero no cuenta como cambio
    cambios.push({ f: c[6], aceite: c[1] || aceite, cant: c[5], fa: c[2], fi: c[3], fc: c[4], valor: c[7], total: c[8], km: c[9], prox: c[10], pk: pkFila_(c[9], c[1] || aceite, c[10]) });
  });
  return { titulo: titulo, placa: extraerPlaca_(titulo), cambios: cambios };
}
function bloquesDe_(placa) {                             // solo los bloques de esa placa (A..L: la L marca lo pendiente de la web)
  return bloquesV_(placa).map(b => parseBloque_(String(b.V[0][0]).trim(), b.V));
}

/* ---------- buscar ---------- */
function buscar_(placaRaw, celRaw) {
  const placa = normPlaca_(placaRaw);
  if (!RX_PLACA.test(placa)) return { ok: false, error: 'placa' };
  if (limite_()) return { ok: false, error: 'ocupado' };
  const cache = CacheService.getScriptCache(), hit = cache.get('p_' + placa);
  if (hit) return conCelular_(JSON.parse(hit), placa, celRaw);
  const bl = bloquesDe_(placa);
  const web = filasReg_(hojaReg_(false)).filter(v => normPlaca_(v[C.placa - 1]) === placa);
  let res;
  if (!bl.length && !web.length) res = { ok: true, encontrado: false, registrada: false };
  else {
    let cambios = [].concat.apply([], bl.map(b => b.cambios));
    web.forEach(v => {
      const est = String(v[C.estado - 1] || '').toUpperCase();
      if (est === 'PENDIENTE' || est.indexOf('EN CONTROL') === 0) return;   // PENDIENTE: no entra a la tarjeta hasta que el dueño lo confirme; EN CONTROL: ya está en CONTROL 2026 (allí se confirma)
      const f = aISO_(v[C.fecha - 1]); if (!f) return;
      cambios.push({ f: f, aceite: String(v[C.aceite - 1] || ''), cant: String(v[C.cant - 1] || ''), fa: '', fi: '', fc: '', valor: String(v[C.valor - 1] || ''), total: '', km: String(v[C.km - 1] || ''), prox: '', pk: pkFila_(v[C.km - 1], v[C.aceite - 1], v[C.prox - 1]) });
    });
    cambios.sort((a, b) => fechaNum_(b.f) - fechaNum_(a.f));
    let vehiculo;
    if (bl.length) vehiculo = bl[0].titulo.replace(/[\s-]*[A-Za-z]{3}[\s-]?\d{2}[A-Za-z0-9]\s*$/, '').trim() || bl[0].titulo;
    else { const v = web[web.length - 1]; vehiculo = [v[C.marca - 1], v[C.modelo - 1], v[C.anio - 1]].join(' ').replace(/\s+/g, ' ').trim(); }
    const w0 = web.length ? web[web.length - 1] : null, ce = filasCorreos_().filter(v => normPlaca_(v[CE.placa - 1]) === placa && v[CE.estado - 1] === 'ACTIVO')[0];
    const cel = w0 ? String(w0[C.cel - 1]) : celDeControl_(placa), cc = ce ? '' : correoDeControl_(placa);
    const contacto = { nombre: w0 ? mascaraNombre_(w0[C.nombre - 1]) : '', celular: mascaraCel_(cel), correo: ce ? mascaraCorreo_(ce[CE.correo - 1]) : mascaraCorreo_(cc), tieneCorreo: !!(ce || cc), sinCel: !/^3\d{9}$/.test(String(cel).replace(/\D/g, '')) };
    res = cambios.length ? { ok: true, encontrado: true, placa: placa, vehiculo: vehiculo, cambios: cambios, contacto: contacto, sinCel: contacto.sinCel }
                         : { ok: true, encontrado: false, registrada: true, vehiculo: vehiculo, sinCel: contacto.sinCel };
  }
  res.kmp = kmpDe_(placa);                                // el km pendiente va en la misma respuesta: la página ya no hace una segunda consulta (versión 21)
  cache.put('p_' + placa, JSON.stringify(res), 120);
  return conCelular_(res, placa, celRaw);
}
function conCelular_(res, placa, celRaw) {            // la respuesta pública (con datos ocultos) se completa solo si confirman el celular
  const cel = String(celRaw || '').replace(/\D/g, '');
  if (!cel || !res.ok || !(res.encontrado || res.registrada)) return res;
  const v = verificarCel_(placa, cel);
  if (v !== 'ok') return Object.assign({}, res, { verificado: false, verif: v });
  return Object.assign({}, res, { verificado: true, contacto: contactoCompleto_(placa), otros: placasPorCel_(cel, placa) });
}

/* ---------- registrar ---------- */
function safe_(v, n) { v = String(v == null ? '' : v).trim().slice(0, n || 80); return /^[=+\-@]/.test(v) ? "'" + v : v; }
// TODO lo que llega de la página se escribe SOLO en la hoja CONTROL 2026 (no se crea ninguna hoja más):
//  - Placa nueva: bloque nuevo al final (vehículo, fila «CEL …» y, si dejó correo, la fila «CORREO …» justo debajo del celular).
//  - Placa que ya está: el cambio se escribe en el hueco libre de SU bloque (sobre el espacio que ya tenía); si no hay hueco se inserta una fila.
//  - Solo mano de obra: queda con «MANO DE OBRA» en la columna B y NO cuenta como cambio (no suma en TOTAL CAMBIOS ni en la tarjeta).
//  - Promoción: en el cambio 6.º (carros y taxis) o 7.º (camionetas y camiones) el valor se divide por 2 automáticamente.
// OJO: safe_ evita que alguien meta fórmulas en la hoja (=, +, -, @ al inicio).
function registrar_(d) {
  if (d.web) return { ok: true };                        // campo trampa: los bots lo llenan; se ignora en silencio
  if (limite_()) return { ok: false, error: 'ocupado' };
  const placa = normPlaca_(d.placa), cel = String(d.celular || '').replace(/\D/g, '');
  if (!RX_PLACA.test(placa)) return { ok: false, error: 'placa' };
  if (!/^3\d{9}$/.test(cel)) return { ok: false, error: 'celular' };
  const kmF = !!d.kmFecha, kmN = parseInt(String(d.km == null ? '' : d.km).replace(/\D/g, ''), 10);   // kmF: odómetro dañado → control POR FECHA (J = fecha del cambio)
  if (!kmF && !(kmN >= 1000 && kmN <= 999999)) return { ok: false, error: 'km' };          // el kilometraje es obligatorio (salvo control por fecha)
  const vlT = String(d.valor == null ? '' : d.valor).replace(/\D/g, ''), valor = vlT ? parseInt(vlT, 10) : '';
  if (vlT && !(valor >= 1000 && valor <= 99999999)) return { ok: false, error: 'valor' };
  if (!d.acepta) return { ok: false, error: 'acepta' };   // el nombre es opcional
  const f = parseFecha_(d.fecha), hoy = new Date();
  if (!f || f > new Date(hoy.getFullYear(), hoy.getMonth(), hoy.getDate() + 1) || f < new Date(hoy.getFullYear() - 5, 0, 1)) return { ok: false, error: 'fecha' };
  const cant = String(d.cantidad == null ? '' : d.cantidad).replace(',', '.').trim();
  if (cant && !/^\d{1,2}(\.\d{1,2})?$/.test(cant)) return { ok: false, error: 'cantidad' };
  const mail = String(d.correo || '').trim().toLowerCase(), quiere = !!d.recordar && validarCorreo_(mail);
  const lock = LockService.getScriptLock(); lock.waitLock(10000);
  try {
    const iso = Utilities.formatDate(f, 'America/Bogota', 'yyyy-MM-dd');
    const fsh = Utilities.parseDate(iso + ' 12:00', SpreadsheetApp.openById(SHEET_ID).getSpreadsheetTimeZone(), 'yyyy-MM-dd HH:mm');   // la fecha tal cual la escribió el cliente, sin correrse un día por la zona horaria de la hoja
    const mano = !!d.mano || /^MANO DE OBRA/i.test(String(d.aceite || ''));
    const r = escribirControl_({ placa: placa, tipo: safe_(d.tipo, 20), clase: String(d.clase || '').toLowerCase(), marca: safe_(d.marca, 40), modelo: safe_(d.modelo, 40), nombre: safe_(d.nombre, 80), cel: cel, correo: quiere ? mail : '',
      aceite: mano ? 'MANO DE OBRA' : safe_(d.aceite, 60), fa: safe_(d.fa, 100), fi: safe_(d.fi, 100), fc: safe_(d.fc, 140), cant: mano ? '' : cant, f: fsh, iso: iso, km: kmF ? Utilities.formatDate(f, 'America/Bogota', 'dd/MM/yy') : kmN, kmF: kmF, valor: valor, mano: mano });
    if (r.estado === 'duplicado') return { ok: true, duplicado: true };
    if (r.estado !== 'ok') return { ok: false, error: 'error' };
    CacheService.getScriptCache().remove('p_' + placa);
    marcarAviso_('registro', placa, r.fila);                // el panel del Excel lo ve en segundos y te lleva a la fila
    avisarDueno_('Nuevo registro en la página: ' + placa, 'Placa: ' + placa + '\nVehículo: ' + [d.tipo, d.marca, d.modelo].map(x => safe_(x, 40)).filter(Boolean).join(' ') + '\nCliente: ' + (safe_(d.nombre, 80) || '(sin nombre)') + '\nCelular: ' + cel + (quiere ? '\nCorreo: ' + mail : '') + '\nKilometraje: ' + (kmF ? 'POR FECHA' : miles_(kmN)) + (mano ? '\nSOLO MANO DE OBRA (no cuenta como cambio)' : '\nAceite: ' + safe_(d.aceite, 60) + '\nFiltros: ' + [d.fa, d.fi, d.fc].map(x => safe_(x, 40)).filter(Boolean).join(' / ')) + (valor ? '\nValor: $ ' + miles_(r.valor) : '') + (r.promo ? '\n¡PROMOCIÓN! Este cambio paga el 50 %.' : '') + '\n\nEstá en CONTROL 2026 (fila amarilla, columna L = PENDIENTE WEB). Borra esa marca para confirmarlo.' + enlaceFila_(placa), botonesCorreo_(placa));
    return { ok: true, nuevo: r.nuevo, promo: r.promo };
  } finally { lock.releaseLock(); }
}

/* ---------- Bloques de CONTROL 2026: leer, hallar hueco libre, escribir celular y correo ---------- */
function bloque_(placa) {                                // {sh, s, f, V, fila0} del ÚLTIMO bloque de esa placa o null. V = columnas A..L de sus filas
  _COLA = null; _BLQ = {};                               // siempre leído de nuevo: se usa para escribir
  const sh = hojaCtl_(); if (!sh) return null;
  const ini = iniciosPlaca_(sh, placa); if (!ini.length) return null;
  const f0 = ini[ini.length - 1], V = leerBloque_(sh, f0);
  return { sh: sh, s: f0 - 2, f: f0 - 2 + V.length, fila0: f0, V: V };
}
const RX_CORREO_FILA = /^(?:CORREO|E-?MAIL)(?![A-Z])/i;
const RX_MANO = /MANO\s+DE\s+OBRA/i;
const RX_NOCUENTA = /NO\s+CUENTA\s+COMO\s+CAMBIO/i;
const NOTA_PROMO = 'PROMOCIÓN APLICADA', NOTA_MANO = 'NO CUENTA COMO CAMBIO';   // observaciones en la columna E, como las escribe el dueño
function esMano_(r) { return RX_MANO.test(r[1]) || RX_NOCUENTA.test(r[4]); }   // fila de solo mano de obra (en B, o la observación en E)
function vacia_(r) { return !r.some(x => String(x).trim() !== ''); }
function filaPendKm_(bl) { for (let i = 0; i < bl.V.length; i++) if (/^PENDIENTE KM/i.test(String(bl.V[i][COL_WEB - 1]).trim())) return bl.fila0 + i; return 0; }
function filaLibre_(bl) {                                // fila donde escribir algo nuevo del bloque: JUSTO DEBAJO del último cambio (columnas B..L)
  // 9-dic-2026: se mira solo B..L. Antes contaba también la columna A («CEL …», «CORREO …») y el cambio nuevo podía quedar
  // una o dos filas más abajo, dejando un salto entre cambios. La columna A no se escribe (se usan B..L de esa fila).
  let ult = -1; bl.V.forEach((r, i) => { if (r.slice(1).some(x => String(x).trim() !== '')) ult = i; });
  const i = ult + 1;
  if (i < bl.V.length - 1) return bl.fila0 + i;          // queda al menos una fila vacía antes del siguiente vehículo
  bl.sh.insertRowAfter(bl.fila0 + Math.max(0, i - 1)); return bl.fila0 + i;
}
function ponerCel_(placa, cel, nombre) {                 // escribe el celular que falta en la fila «CEL …» del bloque. Devuelve 'puesto' | 'igual' | 'distinto' | 'no'
  const bl = bloque_(placa); if (!bl) return 'no';
  let ci = -1; bl.V.forEach((r, i) => { const a = String(r[0]).trim(); if (ci < 0 && esCel_(a) && !RX_CORREO_FILA.test(a)) ci = i; });
  if (ci >= 0) { const m = RX_CELNUM.exec(String(bl.V[ci][0]).trim()); if (m) return m[1] === cel ? 'igual' : 'distinto'; }
  const fila = ci >= 0 ? bl.fila0 + ci : (bl.sh.insertRowAfter(bl.fila0), bl.fila0 + 1);
  const rg = bl.sh.getRange(fila, 1); rg.setNumberFormat('@'); rg.setValue('CEL ' + cel + (nombre ? ' - ' + nombre : ''));
  _COLA = null; _BLQ = {}; return 'puesto';
}
function ponerCorreo_(placa, correo) {                    // el correo va en la fila de ABAJO del celular: «CORREO nombre@gmail.com». Si ya había uno, lo reemplaza
  const bl = bloque_(placa); if (!bl || !validarCorreo_(correo)) return false;
  let ci = -1, co = -1; bl.V.forEach((r, i) => { const a = String(r[0]).trim(); if (esCel_(a)) { if (RX_CORREO_FILA.test(a)) { if (co < 0) co = i; } else if (ci < 0) ci = i; } });
  let fila;
  if (co >= 0) fila = bl.fila0 + co;
  else {
    if (ci < 0) { bl.sh.insertRowAfter(bl.fila0); fila = bl.fila0 + 1; }                      // el bloque no tenía fila de celular: el correo queda en la segunda fila
    else { const t = ci + 1; if (t < bl.V.length && vacia_(bl.V[t])) fila = bl.fila0 + t; else { bl.sh.insertRowAfter(bl.fila0 + ci); fila = bl.fila0 + ci + 1; } }   // la fila de abajo del celular: si está libre se usa; si tiene un cambio, se inserta una fila propia para el correo
  }
  const rg = bl.sh.getRange(fila, 1); rg.setNumberFormat('@'); rg.setValue('CORREO ' + correo);
  _COLA = null; _BLQ = {}; CacheService.getScriptCache().remove('p_' + placa); return true;
}
function correoDeControl_(placa) {                        // correo de la fila «CORREO …» del bloque de esa placa ('' si no hay)
  for (const b of bloquesV_(placa)) for (let i = 1; i < b.V.length; i++) {
    const a = String(b.V[i][0]).trim();
    if (RX_CORREO_FILA.test(a)) { const m = /([^\s@]+@[^\s@]+\.[^\s@]{2,})/.exec(a); if (m) return m[1].toLowerCase(); }
  }
  return '';
}
const COLS_PROMO = { carro: 6, taxi: 6, camioneta: 7, camion: 7, 'camión': 7 };
function colsPromo_(o) {                                  // cada cuántos cambios hay promoción: 6 en carros y taxis, 7 en camionetas y camiones, 0 en motos
  let c = String(o.clase || '').toLowerCase().trim();
  if (!c) { const t = sinTildes_(o.tipo).toLowerCase(); c = /moto/.test(t) ? 'moto' : /camioneta/.test(t) ? 'camioneta' : /camion/.test(t) ? 'camion' : 'carro'; }
  return COLS_PROMO[c] || 0;
}
/* ---------- Conteo de la tarjeta de fidelidad (versión 24, 3-dic-2026) ----------
   La columna I (TOTAL CAMBIOS) va 1, 2, 3… hasta el cambio de la promoción (6.º en carros y taxis, 7.º en camionetas y
   camiones) y vuelve a empezar en 1, igual que la tarjeta de papel (así la lleva el dueño: …5, 6 (mitad), 1, 2, 3).
   Cuando el registro viene de la página se sabe la clase; si el dueño escribe a mano, el límite sale del historial del
   vehículo (si ya llegó a 7 → 7; si ya pasó de 6 a 1 → 6) y, si no hay historial, del nombre (camioneta/camión → 7). */
// 9-dic-2026: se agregaron los camiones y camionetas que faltaban (p. ej. «JMC CHR LCM-755» tomaba la promoción en el 6.º cambio y es camión: va en el 7.º)
const RX_CAMIONETA = new RegExp('(^|[^A-Z0-9])(?:' + [
  'CAMION', 'CAMIONETA', 'VOLQUETA', 'BUSETA', 'BUS', 'MICROBUS', 'FURGON', 'TRACTOCAMION', 'CAMPERO', 'PICK ?-?UP', 'DOBLE CABINA',
  'FOTON', 'JMC', 'JAC', 'HINO', 'DUTRO', 'FAW', 'SINOTRUK', 'HOWO', 'KENWORTH', 'FREIGHTLINER', 'INTERNATIONAL', 'MACK', 'SCANIA', 'AGRALE', 'IVECO', 'DAILY',
  'NHR', 'NKR', 'NPR', 'NQR', 'NLR', 'NMR', 'NPS', 'NNR', 'FRR', 'FSR', 'FTR', 'FVR', 'FVZ', 'CHR', 'LV ?150', 'KODIA[CK]', 'REWARD', 'CANTER', 'FUSO', 'CABSTAR', 'CONDOR',
  'HD ?\\d{2,3}', 'COUNTY', 'MIGHTY', 'PORTER', 'H-?100', 'H-?1', 'STAREX', 'BESTA', 'PREGIO', 'K ?2[57]00', 'K ?3000', 'DYNA', 'COASTER', 'HIACE', 'URVAN', 'SPRINTER', 'ATEGO', 'ACCELO', 'ACTROS',
  'CARGO', 'F-?\\d{3,4}', 'FORD 600', 'DELIVERY', 'WORKER', 'CONSTELLATION', 'CRAFTER', 'TRANSIT', 'MASTER', 'TRAFIC', 'DUCATO', 'BOXER', 'JUMPER', 'EXPERT', 'TOWNER', 'COMBI', 'TOPIC',
  'LUV', 'D-?MAX', 'DIMAX', 'TFR', 'HILUX', 'FRONTIER', 'NAVARA', 'NP ?300', 'D2[12]', 'RANGER', 'L200', 'L300', 'BT-?50', 'B ?1600', 'B ?1800', 'B ?2000', 'B ?2200', 'B ?2500', 'B ?2600', 'B ?2900',
  'AMAROK', 'SAVEIRO', 'STRADA', 'OROCH', 'ALASKAN', 'LANDTREK', 'TUNLAND', 'WINGLE', 'S-?10', 'COLORADO', 'SILVERADO', 'CHEYENNE', 'RAM', 'TACOMA', 'TUNDRA', 'MONTANA', 'COURIER', 'MAVERICK',
  'SPORTAGE', 'TUCSON', 'SANTA ?FE', 'SORENTO', 'MOHAVE', 'DUSTER', 'CAPTUR', 'KOLEOS', 'BRONCO', 'FORTUNER', 'PRADO', 'LAND ?CRUISER', 'MACHITO', '4RUNNER', 'FJ', 'RAV ?4', 'TRACKER', 'CAPTIVA', 'EQUINOX',
  'BLAZER', 'TRAILBLAZER', 'TAHOE', 'SUBURBAN', 'TROOPER', 'RODEO', 'GRAND ?VITARA', 'VITARA', 'SAMURAI', 'JIMNY', 'X-?TRAIL', 'PATHFINDER', 'PATROL', 'TERRANO', 'MURANO', 'QASHQAI', 'KICKS',
  'EXPLORER', 'EXPEDITION', 'ESCAPE', 'EDGE', 'ECOSPORT', 'TERRITORY', 'MONTERO', 'PAJERO', 'NATIVA', 'OUTLANDER', 'GALLOPER', 'TERRACAN', 'CRETA', 'KONA', 'SELTOS', 'CR-?V', 'HR-?V', 'PILOT',
  'CHEROKEE', 'WRANGLER', 'RENEGADE', 'COMPASS', 'WILLYS', 'JOURNEY', 'DURANGO', 'TIGUAN', 'TOUAREG', 'T-?CROSS', 'TAOS', 'FORESTER', 'OUTBACK', 'TIGGO', 'CX-?\\d{1,2}', 'TRIBUTE', 'REXTON', 'MUSSO', 'ACTYON', 'KORANDO', 'HAVAL', 'HOVER', 'TERIOS', 'FEROZA'
].join('|') + ')(?![A-Z0-9])', 'i');
const RX_MOTO_T = /PULSAR|AKT|YAMAHA|HONDA CB|MOTO|BOXER|APACHE|\bFZ\b|NMAX|GIXXER|DOMINAR/i;
function limiteBloque_(titulo, Is) {                       // 6, 7 o 0 (motos: sin promoción, solo se cuenta)
  if (RX_MOTO_T.test(String(titulo || ''))) return 0;
  if (Is.some(x => x === 7) && !Is.some(x => x > 7)) return 7;
  for (let i = 1; i < Is.length; i++) if (Is[i - 1] === 6 && Is[i] === 1) return 6;
  return RX_CAMIONETA.test(String(titulo || '')) ? 7 : 6;
}
function siguienteTotal_(ult, lim) { return lim > 0 ? (ult % lim) + 1 : ult + 1; }   // …5 → 6, 6 → 1 (vuelve a empezar), 7 → 1 en camionetas
function cicloHasta_(sh, r) {                              // {tit, Is, ult} del vehículo de la fila r, mirando las filas de arriba (hasta 80)
  const ini = Math.max(2, r - 80); if (r <= ini) return { tit: '', Is: [], ult: 0 };
  const V = sh.getRange(ini, 1, r - ini, 9).getDisplayValues(); let t = -1;
  for (let i = V.length - 1; i >= 0; i--) { const a = String(V[i][0]).trim(); if (a && !esCel_(a)) { t = i; break; } }
  const Is = []; for (let i = Math.max(0, t); i < V.length; i++) { const iv = String(V[i][8]).trim(); if (RX_TOTAL.test(iv)) Is.push(+iv); }
  return { tit: t >= 0 ? String(V[t][0]).trim() : '', Is: Is, ult: Is.length ? Is[Is.length - 1] : 0 };
}
function colFinal_() {                                    // solo el FINAL de la columna A (la placa nueva va debajo del último vehículo): rápido. A[i] = fila 2 + i, como colA_()
  const sh = hojaCtl_(), last = sh ? sh.getLastRow() : 0; if (last < 2) return colA_();
  const ini = Math.max(2, last - 400), Z = sh.getRange(ini, 1, last - ini + 1, COL_WEB).getDisplayValues(), B = Z.map(r => String(r[0]).trim());
  if (!B.some(a => a && !esCel_(a))) return colA_();
  const A = new Array(ini - 2).fill('').concat(B);
  // 4-dic-2026: última fila con algo en A..L (los cambios del último vehículo pueden seguir más abajo que su fila CEL, sin nada en A)
  let lastAny = 0; for (let i = Z.length - 1; i >= 0; i--) if (Z[i].some(x => String(x).trim() !== '')) { lastAny = ini + i; break; }
  return { sh: sh, A: A, lastAny: lastAny };
}
function escribirControl_(o) {                           // {estado:'ok'|'duplicado'|'no', nuevo, promo, valor}
  try {
    const verde = '#fff2cc', mano = !!o.mano;
    let bl = bloque_(o.placa);
    if (!bl) {                                           // ---- placa nueva: bloque al final de la hoja ----
      const c = colFinal_(), sh = c.sh, A = c.A; if (!sh) return { estado: 'no' };
      if (sh.getMaxColumns() < COL_WEB) sh.insertColumnsAfter(sh.getMaxColumns(), COL_WEB - sh.getMaxColumns());
      const inicios = []; for (let i = 0; i < A.length; i++) { const a = A[i]; if (a && !esCel_(a)) inicios.push(i); }
      const lastA = (() => { for (let i = A.length - 1; i >= 0; i--) if (A[i]) return 2 + i; return 1; })(), lastV = inicios.length ? 2 + inicios[inicios.length - 1] : 1;
      const fila = Math.max(lastV + 6, lastA + 5, (c.lastAny || 0) + 5, 2), nf = o.correo ? 3 : 2;                       // 6 filas debajo del último registro (4 vacías entre bloques)
      if (fila + nf > sh.getMaxRows()) sh.insertRowsAfter(sh.getMaxRows(), fila + nf - sh.getMaxRows());
      const k = mano ? '' : autoK_(o.km, o.aceite), kv = k === '' ? '' : (esKm_(o.km) ? Number(k) : k);
      const titulo = ([o.marca, o.modelo].filter(Boolean).join(' ') || o.tipo || 'VEHICULO').toUpperCase() + ' ' + placaGuion_(o.placa);
      sh.getRange(fila, 1, nf, COL_WEB).setBackground(verde); sh.getRange(fila, 1, nf, 1).setNumberFormat('@');
      sh.getRange(fila, 1, 1, COL_WEB).setValues([[titulo, o.aceite || '', mano ? '' : o.fa || '', mano ? '' : o.fi || '', mano ? NOTA_MANO : o.fc || '', o.cant === '' ? '' : Number(o.cant), '', o.valor === '' ? '' : o.valor, mano ? '' : 1, o.km, kv, MARCA_WEB + (mano ? ' · MANO DE OBRA (no cuenta como cambio)' : '')]]);
      sh.getRange(fila, 7).setValue(o.f).setNumberFormat('dd/MM/yy'); if (o.cant !== '') sh.getRange(fila, 6).setNumberFormat('# ?/?');
      if (o.kmF) sh.getRange(fila, 10).setValue(o.f).setNumberFormat('dd/MM/yy');   // control por fecha: J = fecha del cambio
      sh.getRange(fila + 1, 1).setValue('CEL ' + o.cel + (o.nombre ? ' - ' + o.nombre : ''));
      if (o.correo) sh.getRange(fila + 2, 1).setValue('CORREO ' + o.correo);
      _COLA = null; _BLQ = {}; return { estado: 'ok', nuevo: true, promo: false, valor: o.valor, fila: fila };
    }
    // ---- placa que ya está: se usa el espacio de su propio bloque ----
    const sh = bl.sh, celCtl = (() => { for (const r of bl.V) { const a = String(r[0]).trim(); if (esCel_(a)) { const m = RX_CELNUM.exec(a); if (m) return m[1]; } } return ''; })();
    const distinto = !!(celCtl && celCtl !== o.cel);        // celular distinto al de CONTROL: igual se escribe (amarillo y marcado), el dueño decide al confirmar
    let ultI = 0, aceiteBl = '', n = 0;
    bl.V.forEach(r => { if (String(r[1]).trim() && !RX_MANO.test(r[1])) aceiteBl = String(r[1]).trim(); if (RX_TOTAL.test(String(r[8]).trim())) ultI = +String(r[8]).trim(); if (String(r[6]).trim() !== '' && !esMano_(r)) n++;
      if (fechaNum_(r[6]) && aISO_(r[6]) === o.iso && esMano_(r) === mano && !/^PENDIENTE KM/i.test(String(r[COL_WEB - 1]))) n = -1e6; });
    if (n < 0) return { estado: 'duplicado' };
    const cols = colsPromo_(o), total = siguienteTotal_(ultI || (cols > 0 ? n % cols : n), cols);   // cuenta de la tarjeta: después del cambio de la promoción vuelve a 1
    const promo = !mano && o.valor !== '' && cols > 0 && total === cols, valor = promo ? Math.round(o.valor / 2) : o.valor;
    let fila = filaPendKm_(bl) || filaLibre_(bl);           // si había un km pendiente de esta placa, el cambio se escribe sobre esa fila
    const rg = sh.getRange(fila, 2, 1, COL_WEB - 1); rg.clearContent(); rg.setBackground(verde);   // 9-dic-2026: solo B..L (en A puede estar «CEL …» o «CORREO …»)
    const k = mano ? '' : autoK_(o.km, o.aceite || aceiteBl), kv = k === '' ? '' : (esKm_(o.km) ? Number(k) : k);
    rg.setValues([[o.aceite || '', mano ? '' : o.fa || '', mano ? '' : o.fi || '', mano ? NOTA_MANO : promo ? (o.fc ? o.fc + ' · ' : '') + NOTA_PROMO : o.fc || '', o.cant === '' ? '' : Number(o.cant), '', valor === '' ? '' : valor, mano ? '' : total, o.km, kv,
      MARCA_WEB + (distinto ? ' · CEL DIFERENTE' : '') + (mano ? ' · MANO DE OBRA (no cuenta como cambio)' : '') + (promo ? ' · PROMO 50 %' : '')]]);
    sh.getRange(fila, 7).setValue(o.f).setNumberFormat('dd/MM/yy'); if (o.cant !== '') sh.getRange(fila, 6).setNumberFormat('# ?/?');
    if (o.kmF) sh.getRange(fila, 10).setValue(o.f).setNumberFormat('dd/MM/yy');
    if (promo) sh.getRange(fila, 5).setBackground('#e06666').setFontColor('#ffffff').setFontWeight('bold');   // celda roja «PROMOCIÓN APLICADA»
    _COLA = null; _BLQ = {};
    if (!celCtl) ponerCel_(o.placa, o.cel, o.nombre);        // «a clientes que no hayan registrado el celular»: queda como dato faltante ya registrado
    if (o.correo) ponerCorreo_(o.placa, o.correo);
    return { estado: 'ok', nuevo: false, promo: promo, valor: valor, fila: fila };
  } catch (err) { console.error(err); return { estado: 'no' }; }
}

function validarCorreo_(c) { return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(c) && c.length <= 80; }
function correo_(d) {                                    // un cliente agrega su correo desde la tarjeta: queda en CONTROL 2026, debajo de su celular
  if (limite_()) return { ok: false, error: 'ocupado' };
  const placa = normPlaca_(d.placa), cel = String(d.celular || '').replace(/\D/g, ''), mail = String(d.correo || '').trim().toLowerCase();
  if (!RX_PLACA.test(placa) || !/^3\d{9}$/.test(cel) || !validarCorreo_(mail) || !d.acepta) return { ok: false, error: 'datos' };
  const lock = LockService.getScriptLock(); lock.waitLock(10000);
  try {
    const v = verificarCel_(placa, cel);
    if (v === 'sin') return { ok: false, error: 'sin_celular' };
    if (v === 'bloq') return { ok: false, error: 'ocupado' };
    if (v !== 'ok') return { ok: false, error: 'celular_distinto' };   // solo quien conoce el celular registrado puede poner el correo
    return ponerCorreo_(placa, mail) ? { ok: true } : { ok: false, error: 'error' };
  } finally { lock.releaseLock(); }
}
function baja_(token) {
  token = String(token || '').trim(); if (!/^[0-9a-f-]{36}$/i.test(token)) return 'Enlace no válido.';
  const Pr = PropertiesService.getScriptProperties(), pl = Pr.getProperty('bj_' + token);   // correo escrito en CONTROL 2026
  if (pl) { let st = {}; try { st = JSON.parse(Pr.getProperty('er_' + pl) || '{}'); } catch (e) { st = {}; } st.baja = true; Pr.setProperty('er_' + pl, JSON.stringify(st)); return 'Listo, no te enviaremos más recordatorios.'; }
  const sh = hojaCorreos_(false); if (!sh || sh.getLastRow() < 2) return 'Enlace no válido.';
  const T = sh.getRange(2, CE.token, sh.getLastRow() - 1, 1).getValues();
  for (let i = 0; i < T.length; i++) if (T[i][0] === token) { sh.getRange(i + 2, CE.estado).setValue('BAJA'); CacheService.getScriptCache().remove('p_' + normPlaca_(sh.getRange(i + 2, CE.placa).getValue())); return 'Listo, no te enviaremos más recordatorios.'; }
  return 'Enlace no válido.';
}

/* ---------- Recordatorios (se ejecutan solos cada día) ---------- */
function ultimasFechas_() {                              // placa -> {n: última fecha numérica, cel: celular de CONTROL}
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), out = {};
  if (!sh || sh.getLastRow() < 2) return out;
  const V = sh.getRange(2, 1, sh.getLastRow() - 1, COLUMNAS).getDisplayValues(); let placa = '', titulo = '', aceite = '';
  V.forEach(r => {
    const a = String(r[0]).trim();
    if (a && !esCel_(a)) { placa = extraerPlaca_(a); titulo = a; aceite = ''; if (placa && !out[placa]) out[placa] = { n: 0, cel: '', veh: titulo, t: '' }; }
    if (String(r[1]).trim()) aceite = String(r[1]).trim();
    const m = RX_CELNUM.exec(a); if (m && placa && out[placa]) out[placa].cel = m[1];
    if (placa && out[placa] && RX_CORREO_FILA.test(a)) { const me = /([^\s@]+@[^\s@]+\.[^\s@]{2,})/.exec(a); if (me) out[placa].correo = me[1].toLowerCase(); }
    const n = fechaNum_(r[6]); if (placa && out[placa] && n > out[placa].n) { out[placa].n = n; out[placa].t = tipoAceite_(aceite); }
  });
  return out;
}
function contactos_() {                                  // para la lista de WhatsApp: web + clientes de CONTROL con celular
  const ctl = ultimasFechas_(), mapa = {};
  filasReg_(hojaReg_(false)).forEach(v => {
    const p = normPlaca_(v[C.placa - 1]), f = parseFecha_(v[C.fecha - 1]);
    const x = mapa[p] || (mapa[p] = { placa: p, nombre: v[C.nombre - 1], cel: String(v[C.cel - 1]).replace(/\D/g, ''), veh: [v[C.marca - 1], v[C.modelo - 1]].join(' ').trim(), ult: null, t: '' });
    if (f && (!x.ult || f > x.ult)) { x.ult = f; x.t = tipoAceite_(v[C.aceite - 1]); }
  });
  Object.keys(ctl).forEach(p => {
    const c = ctl[p], f = c.n ? numAFecha_(c.n) : null;
    if (mapa[p]) { if (f && (!mapa[p].ult || f > mapa[p].ult)) { mapa[p].ult = f; mapa[p].t = c.t; } }
    else if (c.cel) mapa[p] = { placa: p, nombre: '', cel: c.cel, veh: c.veh, ult: f, t: c.t };
  });
  return Object.keys(mapa).map(k => mapa[k]).filter(x => x.ult && /^3\d{9}$/.test(x.cel));
}
function ultimaFecha_(placa, ctl, web) {                 // última fecha de cambio de una placa (CONTROL + REGISTRO WEB)
  let u = ctl[placa] && ctl[placa].n ? numAFecha_(ctl[placa].n) : null; if (u) u.tipo = ctl[placa].t;
  web.forEach(v => { if (normPlaca_(v[C.placa - 1]) === placa) { const f = parseFecha_(v[C.fecha - 1]); if (f && (!u || f > u)) { u = f; u.tipo = tipoAceite_(v[C.aceite - 1]); } } });
  return u;
}
// La corre el activador diario (se crea con activarRecordatorios). Respeta MAX_CORREOS_POR_DIA para no pasarse del límite de Gmail.
// Correos: los de la fila «CORREO …» de CONTROL 2026 (los nuevos) y, además, los que ya estaban en la pestaña CORREOS (clientes anteriores).
function enviarRecordatorios() {
  const hoy = new Date(), ctl = ultimasFechas_(), web = filasReg_(hojaReg_(false)), sh = hojaCorreos_(false), F = sh && sh.getLastRow() > 1 ? filasCorreos_() : [], Pr = PropertiesService.getScriptProperties(), ya = {};
  let n = 0;
  F.forEach(v => { if (v[CE.estado - 1] === 'ACTIVO') ya[normPlaca_(v[CE.placa - 1])] = 1; });
  F.forEach((v, i) => {
    if (v[CE.estado - 1] !== 'ACTIVO' || !validarCorreo_(String(v[CE.correo - 1]))) return;
    const placa = normPlaca_(v[CE.placa - 1]), ult = ultimaFecha_(placa, ctl, web); if (!ult) return;
    let env = v[CE.envio - 1] instanceof Date ? v[CE.envio - 1] : null, seguidos = +v[CE.envios - 1] || 0;
    if (env && ult > env) { seguidos = 0; env = null; sh.getRange(i + 2, CE.envios).setValue(0); }   // hizo un cambio nuevo: se reinicia
    const desdeCambio = Math.round((hoy - ult) / 864e5), desdeEnvio = env ? Math.round((hoy - env) / 864e5) : 999;
    if (desdeCambio < DIAS_ENTRE_CORREOS || desdeEnvio < DIAS_ENTRE_CORREOS || seguidos >= MAX_CORREOS_SEGUIDOS) return;
    if (n >= Math.min(MAX_CORREOS_POR_DIA, MailApp.getRemainingDailyQuota())) return;
    const w = web.filter(r => normPlaca_(r[C.placa - 1]) === placa).pop(), veh = (w ? [w[C.marca - 1], w[C.modelo - 1]].join(' ').trim() : (ctl[placa] || {}).veh) || 'tu vehículo';
    let tok = String(v[CE.token - 1] || ''); if (!tok) { tok = Utilities.getUuid(); sh.getRange(i + 2, CE.token).setValue(tok); }   // sirve también para correos que escribas a mano en la pestaña CORREOS
    enviarCorreo_(String(v[CE.correo - 1]), veh, placa, ult, tok);
    sh.getRange(i + 2, CE.envio, 1, 2).setValues([[hoy, seguidos + 1]]); n++;
  });
  Object.keys(ctl).forEach(placa => {                    // correos escritos en CONTROL 2026; su estado (último envío, baja) se guarda en las propiedades del script, no en una hoja
    const c = ctl[placa]; if (!c.correo || ya[placa] || !validarCorreo_(c.correo)) return;
    let st = {}; try { st = JSON.parse(Pr.getProperty('er_' + placa) || '{}'); } catch (e) { st = {}; }
    if (st.baja) return;
    const ult = ultimaFecha_(placa, ctl, web); if (!ult) return;
    let env = st.env ? new Date(st.env) : null, seguidos = st.seg || 0;
    if (env && ult > env) { seguidos = 0; env = null; }
    const desdeCambio = Math.round((hoy - ult) / 864e5), desdeEnvio = env ? Math.round((hoy - env) / 864e5) : 999;
    if (desdeCambio < DIAS_ENTRE_CORREOS || desdeEnvio < DIAS_ENTRE_CORREOS || seguidos >= MAX_CORREOS_SEGUIDOS) return;
    if (n >= Math.min(MAX_CORREOS_POR_DIA, MailApp.getRemainingDailyQuota())) return;
    if (!st.tok) { st.tok = Utilities.getUuid(); Pr.setProperty('bj_' + st.tok, placa); }
    enviarCorreo_(c.correo, c.veh || 'tu vehículo', placa, ult, st.tok);
    st.env = hoy.toISOString(); st.seg = seguidos + 1; Pr.setProperty('er_' + placa, JSON.stringify(st)); n++;
  });
  console.log('Correos enviados: ' + n);
  listaWhatsApp_();
}
function enviarCorreo_(to, veh, placa, ult, token) {
  const sig = sumarMeses_(ult, mesesAviso_(ult.tipo)), dias = diasHasta_(sig), f = d => Utilities.formatDate(d, 'America/Bogota', 'dd/MM/yyyy');
  const fr = dias < 0 ? 'Tu cambio de aceite ya pasó hace ' + (-dias) + ' días. ¡No lo dejes pasar!' : dias === 0 ? 'Tu cambio de aceite es hoy.' : 'Faltan ' + dias + ' días para tu próximo cambio de aceite.';
  const baja = ScriptApp.getService().getUrl() + '?action=baja&t=' + token;
  MailApp.sendEmail({
    to: to, name: NOMBRE_NEGOCIO, subject: 'Acuérdate de tu cambio de aceite · ' + placa,
    htmlBody: '<div style="font-family:Arial,sans-serif;color:#0A2A66;max-width:480px"><h2 style="margin-bottom:6px">' + NOMBRE_NEGOCIO + '</h2><p>Te hablamos desde ' + NOMBRE_NEGOCIO + ': acuérdate de tu cambio de aceite, no lo dejes pasar.</p><div style="background:#0A2A66;color:#fff;border-radius:14px;padding:18px"><div style="opacity:.8;font-size:12px">TARJETA DE CAMBIO</div><div style="font-size:20px;font-weight:bold">' + escH_(veh) + ' · ' + escH_(placa) + '</div><p>Último cambio: <b>' + f(ult) + '</b><br>Próximo cambio: <b>' + f(sig) + '</b></p><p style="font-size:16px;margin:0"><b>' + fr + '</b></p></div><p>Escríbenos por WhatsApp al <b>' + TEL_NEGOCIO + '</b> y te cotizamos. Con el cambio completo la mano de obra es gratis.</p><p style="color:#778;font-size:12px">Si ya no quieres recibir estos mensajes, <a href="' + baja + '">date de baja aquí</a>.</p></div>'
  });
}
function escH_(t) { return String(t == null ? '' : t).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])); }
function listaWhatsApp_() {                              // pestaña RECORDATORIOS: quién está por vencer, con enlace de WhatsApp ya escrito (gratis, lo envías tú)
  const filas = [];
  contactos_().forEach(x => {
    const sig = sumarMeses_(x.ult, mesesAviso_(x.t)), dias = diasHasta_(sig); if (dias > 15 || dias < -LISTA_VENCIDOS_MAX_DIAS) return;
    const txt = 'Hola' + (x.nombre ? ' ' + String(x.nombre).split(' ')[0] : '') + ', te hablamos desde ' + NOMBRE_NEGOCIO + ': acuérdate de tu cambio de aceite (' + x.placa + '), no lo dejes pasar. ' + (dias < 0 ? 'Ya está vencido.' : 'Faltan ' + dias + ' días.') + ' ¿Te lo cotizamos?';
    filas.push([x.placa, x.nombre, x.cel, Utilities.formatDate(sig, 'America/Bogota', 'dd/MM/yyyy'), dias, '=HYPERLINK("https://wa.me/57' + x.cel + '?text=' + encodeURIComponent(txt) + '";"Enviar WhatsApp")']);
  });
  filas.sort((a, b) => a[4] - b[4]);
  const ss = SpreadsheetApp.openById(SHEET_ID), h = ss.getSheetByName(HOJA_AVISOS) || ss.insertSheet(HOJA_AVISOS);
  h.clear(); h.getRange(1, 1, 1, 6).setValues([['PLACA', 'PROPIETARIO', 'CELULAR', 'PRÓXIMO CAMBIO', 'DÍAS (negativo = vencido)', 'WHATSAPP']]); h.setFrozenRows(1);
  if (filas.length) h.getRange(2, 1, filas.length, 6).setValues(filas);
}
function activarRecordatorios() {                        // ejecútala UNA vez a mano: crea el disparador diario (9 a. m.)
  ScriptApp.getProjectTriggers().filter(t => t.getHandlerFunction() === 'enviarRecordatorios').forEach(t => ScriptApp.deleteTrigger(t));
  ScriptApp.newTrigger('enviarRecordatorios').timeBased().everyDays(1).atHour(9).inTimezone('America/Bogota').create();
  console.log('Listo: se revisa todos los días a las 9 a. m.');
}

/* ---------- Ayudas para el dueño (ejecutar a mano desde el editor) ---------- */
function probar() {                                      // cuenta vehículos y avisa cuántos no tienen placa legible
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL);
  const A = sh.getRange(2, 1, sh.getLastRow() - 1, 1).getDisplayValues();
  let total = 0, sin = 0;
  A.forEach(r => { const a = String(r[0]).trim(); if (a && !esCel_(a)) { total++; if (!extraerPlaca_(a)) sin++; } });
  console.log('Vehículos en CONTROL: ' + total + ' | sin placa legible: ' + sin);
}
function probarCorreo() {                                // te envía a TI un correo de ejemplo para comprobar que Gmail funciona
  const yo = Session.getEffectiveUser().getEmail();
  enviarCorreo_(yo, 'Chevrolet Aveo (ejemplo)', 'ABC123', sumarMeses_(new Date(), -2), 'prueba');
  console.log('Correo de ejemplo enviado a ' + yo + '. Cupo diario restante: ' + MailApp.getRemainingDailyQuota());
}

/* ---------- PRÓXIMO cambio: por KILÓMETROS o por FECHA, siempre en la misma columna K ----------
   J = KM ACTUAL · K = PROX. CAMBIO. Se calcula solo, según el tipo de aceite, y NUNCA pisa lo que escribas a mano.
   - Si en J hay un número (km):  K = km + 5.000 (mineral / granel) · 7.000 (semisintético) · 10.000 (full sintético).
   - Si en J hay una FECHA (carros que se controlan por tiempo, no por km): K = esa fecha + meses:
     mineral 3 a 4 · semisintético 7 a 9 · full sintético 12  →  ej. J 21/05/26 mineral = K 21/08/26 a 21/09/26 · sintético = K 21/05/27.
   "SELLADO" y "GRANEL" solo diferencian la presentación del mismo aceite: el tipo (mineral, semi, sintético) sale de la marca y la viscosidad.
   Para cambiar las reglas edita SOLO KM_PROX y MESES_CAMBIO (y las mismas constantes en js/kmcambio.js de la página). */
const KM_PROX = { mineral: 5000, semi: 7000, sintetico: 10000 };   // semisintético: 7.000 desde 27-nov-2026 (antes 6.000)
const MESES_CAMBIO = { mineral: [3, 4], semi: [7, 9], sintetico: [12, 12] };   // [mínimo, máximo]
const ENC_PROX_FECHA = 'PRÓX. CAMBIO (FECHA)';           // encabezado de la columna M que se usó antes (quitarColumnaM la limpia)
const RX_FECHA_TXT = /\d{1,2}[\/.-]\d{1,2}[\/.-]\d{2,4}|\d{4}-\d{2}-\d{2}/;
/* Fila de celular dentro del bloque de un vehículo: "CEL 3101234567", "CELU 3101234567", "CELULAR ...", "CELUL", "CELUI", "CELI", "CELDU" (así se ha escrito en la hoja).
   OJO: antes solo se reconocía "CEL", y toda fila que empezara con "CELU" se tomaba como un vehículo NUEVO: se perdía el aceite y no se calculaba el próximo cambio (K). */
const RX_CEL = /^(?:CEL(?:ULAR|UL|UI|DU|U|I)?(?![A-Z])|CORREO(?![A-Z])|E-?MAIL(?![A-Z]))/i;   // también la fila «CORREO …» (debajo del celular) es del bloque, no un vehículo nuevo
const RX_CELNUM = /^CEL[A-Z]{0,5}\s*[:.\-]?\s*(3\d{9})/i;
function esCel_(a) { return RX_CEL.test(String(a == null ? '' : a).trim()); }
function tipoBase_(txt) {
  let t = String(txt == null ? '' : txt).normalize('NFD').replace(/[̀-ͯ]/g, '').toUpperCase().replace(/(W\s*\d)O\b/g, '$10').replace(/\b(MX|DELO|RIMULA)\s*145W/g, '$1 15W');
  if (!t.trim()) return '';
  if (/VALVULINA|HIDRAUL|HYDRAUL|\bATF\b|REFRIGERANTE|LIQUIDO|ENGRASE|GRASA|TRANSMISION|DIFERENCIAL/.test(t) && !/ACEITE (DE )?MOTOR/.test(t)) return '';
  if (/SEMI[\s-]*(SINT|SYNT)|TECHNOSYNTH|SYNTH(ETIC)?[\s-]*BLEND|\bSEMI\b/.test(t)) return 'semi';
  if (/SINTETIC|SYNTHETIC|\bSYN\b|FULL[\s-]*(SINT|SYNT)|100\s*%\s*SINT/.test(t)) return 'sintetico';
  if (/MINERAL/.test(t)) return 'mineral';
  const v = /(?:^|[^0-9])(0|5|10|15|20|25)\s*W\s*[-\/ ]?\s*(\d{2,3})(?!\d)/.exec(t) || /(?:^|[^0-9])(0|5|10|15|20|25)\s*W(?![A-Z0-9])/.exec(t);
  if (v) { const w = +v[1]; return w <= 5 ? 'sintetico' : w <= 15 ? 'semi' : 'mineral'; }
  if (/\bSAE[\s-]*(30|40|50|60)\b|\b(30|40|50|60)\s*(SAE|MONOGRADO)\b|\b1350\b|\bHD[\s-]?(30|40|50|60)\b/.test(t)) return 'mineral';
  if (!/\b2T\b|\d\s*W\s*\d/.test(t) && /(?:^|\s)(40|50|60)(?:\s|$)/.test(t)) return 'mineral';
  return '';
}
function tipoAceite_(txt) {                               // 'mineral' | 'semi' | 'sintetico' | ''  (SELLADO y GRANEL no cambian el tipo)
  const s = String(txt == null ? '' : txt), t = tipoBase_(s.replace(/\bA\s+GRANEL\b|\bGRANEL\b|\bSELLADOS?\b/gi, ' '));
  if (t) return t;
  return /GRANEL/i.test(s) && !/VALVULINA|HIDRAUL|HYDRAUL|\bATF\b|REFRIGERANTE|LIQUIDO|ENGRASE|GRASA|TRANSMISION|DIFERENCIAL/i.test(s) ? 'mineral' : '';
}
function incKm_(txt) { return KM_PROX[tipoAceite_(txt)] || 0; }
function esKm_(s) { s = String(s == null ? '' : s).trim(); return /^\d[\d.,\s]*(km|kms|kilometros)?[\s.,\/-]*$/i.test(s) && !RX_FECHA_TXT.test(s) && parseInt(s.replace(/\D/g, ''), 10) >= 1000; }
function esFecha_(s) { s = String(s == null ? '' : s).trim(); return s !== '' && RX_FECHA_TXT.test(s) && !!parseFecha_(s); }
function pkFila_(kmVal, aceite, proxVal) {              // km del próximo cambio (número) o 0 si no se puede saber
  const pr = String(proxVal == null ? '' : proxVal).trim();
  if (/^\d[\d.,\s]*$/.test(pr) && !RX_FECHA_TXT.test(pr)) { const n = parseInt(pr.replace(/\D/g, ''), 10); if (n >= 1000) return n; }   // si el taller escribió los km a mano, se respeta
  const i = incKm_(aceite);
  return esKm_(kmVal) && i ? parseInt(String(kmVal).replace(/\D/g, ''), 10) + i : 0;
}
function fmtF_(d, sep) { return Utilities.formatDate(d, 'America/Bogota', sep === '-' ? 'dd-MM-yy' : 'dd/MM/yy'); }
function pfFila_(fecha, aceite) {                       // texto del próximo cambio por tiempo: "21/08/26 a 21/09/26" (o una sola fecha), '' si no se puede saber
  const f = parseFecha_(fecha), m = MESES_CAMBIO[tipoAceite_(aceite)];
  if (!f || !m) return '';
  const sep = /^\s*\d{1,2}-\d{1,2}-\d{2,4}\s*$/.test(String(fecha)) ? '-' : '/';   // escribe igual que tú: 25-10-26 o 25/10/26
  const a = sumarMeses_(f, m[0]), b = sumarMeses_(f, m[1]);
  return m[0] === m[1] ? fmtF_(a, sep) : fmtF_(a, sep) + ' a ' + fmtF_(b, sep);
}
function autoK_(j, aceite) {                             // lo que el sistema escribiría en K para ese J y ese aceite ('' si nada)
  if (esKm_(j)) { const p = pkFila_(j, aceite, ''); return p ? String(p) : ''; }
  if (esFecha_(j)) return pfFila_(j, aceite);
  return '';
}
function mismoK_(a, b) {                                 // compara dos textos de K ignorando el formato de fecha (21/11/26 = 21/11/2026)
  const n = t => { t = String(t == null ? '' : t).trim(); const m = t.match(/\d{1,2}[\/.-]\d{1,2}[\/.-]\d{2,4}/g); return m ? m.map(fechaNum_).join('|') : t; };
  return n(a) === n(b);
}
function sumarMeses_(d, n) {                             // suma meses sin saltarse de mes (31 ene + 1 mes = 28/29 feb)
  const dia = d.getDate(), x = new Date(d.getFullYear(), d.getMonth() + n, 1), ult = new Date(x.getFullYear(), x.getMonth() + 1, 0).getDate();
  x.setDate(Math.min(dia, ult)); return x;
}
function actualizarProximoKm() { return pkEnHojas_(SpreadsheetApp.openById(SHEET_ID), false); }   // rellena los PRÓX. CAMBIO (K) vacíos de CONTROL 2026 (km o fecha) y la columna de REGISTRO WEB
function simularProximoKm() { return pkEnHojas_(SpreadsheetApp.openById(SHEET_ID), true); }       // solo cuenta y muestra ejemplos en el registro; no escribe nada
function aceiteBloque_(V, i) {                              // aceite del bloque del vehículo al que pertenece la fila i (hasta 60 filas arriba)
  for (let k = i; k >= 0 && k > i - 60; k--) {
    if (String(V[k][1]).trim()) return String(V[k][1]).trim();
    const a = String(V[k][0]).trim(); if (a && !esCel_(a)) return '';
  }
  return '';
}
function aceiteDeFila_(sh, fila) {                        // se conserva por compatibilidad
  const ini = Math.max(2, fila - 60), V = sh.getRange(ini, 1, fila - ini + 1, 2).getDisplayValues();
  return aceiteBloque_(V, V.length - 1);
}
function colMezcla_(sh, col, n, cambios) {               // columna completa conservando fórmulas y valores; solo cambia las celdas de 'cambios' {fila: valor}
  const rg = sh.getRange(2, col, n, 1), v = rg.getValues(), f = rg.getFormulas();
  for (let i = 0; i < n; i++) v[i][0] = cambios[i] !== undefined ? cambios[i] : (f[i][0] || v[i][0]);
  rg.setValues(v);
}
function pkEnHojas_(ss, simular) {
  const out = { control: 0, fechas: 0, totales: 0, registro: 0, jKm: 0, jFecha: 0, jOtro: 0, kConDato: 0, ejemplos: [], otros: [], ejTotales: [] };
  const sh = ss.getSheetByName(HOJA_CONTROL);
  if (sh && sh.getLastRow() >= 2) {
    const n = sh.getLastRow() - 1, V = sh.getRange(2, 1, n, COLUMNAS).getDisplayValues(); let aceite = ''; const K = {};
    for (let i = 0; i < n; i++) {
      const r = V[i], a = String(r[0]).trim(); if (a && !esCel_(a)) aceite = '';
      if (String(r[1]).trim()) aceite = String(r[1]).trim();
      const j = String(r[9]).trim(), k = String(r[10]).trim();
      if (j === '') continue;
      if (esKm_(j)) out.jKm++; else if (esFecha_(j)) out.jFecha++; else { out.jOtro++; if (out.otros.length < 8) out.otros.push((i + 2) + ': ' + j); }
      if (k !== '') { out.kConDato++; continue; }
      const nuevo = autoK_(j, aceite);
      if (nuevo) {
        K[i] = esKm_(j) ? Number(nuevo) : nuevo; if (esKm_(j)) out.control++; else out.fechas++;
        if (out.ejemplos.length < 10 && (out.control + out.fechas) % 150 === 1) out.ejemplos.push((i + 2) + ': ' + j + ' + ' + aceite + ' = ' + nuevo);
      }
    }
    if (!simular && (out.control + out.fechas)) colMezcla_(sh, 11, n, K);
    const t = totalesControl_(sh, simular); out.totales = t.cnt; out.ejTotales = t.ej;
  }
  const rg = ss.getSheetByName(HOJA_REGISTRO);
  if (rg && rg.getLastRow() >= 2) {
    const F = rg.getRange(2, 1, rg.getLastRow() - 1, ENC.length).getValues(), vals = F.map(v => {
      const cur = String(v[C.prox - 1] == null ? '' : v[C.prox - 1]).trim();
      return [cur !== '' ? v[C.prox - 1] : (pkFila_(v[C.km - 1], v[C.aceite - 1], '') || '')];   // no pisa lo que ya esté escrito
    });
    out.registro = vals.filter(v => v[0] !== '').length;
    if (!simular) rg.getRange(2, C.prox, vals.length, 1).setValues(vals);
  }
  console.log(JSON.stringify(out));
  return out;
}
/* Al escribir en CONTROL 2026 (columnas B..J) se rellenan SOLOS, al instante:
   - K  PRÓX. CAMBIO (km o fecha) cuando cambias el aceite (B) o el km/fecha (J).
   - I  TOTAL CAMBIOS: el número de cambio del vehículo (1, 2, 3...) cuando la fila tiene FECHA (G) o VALOR (H) y la I está vacía.
   Una sola lectura y pocas escrituras. Funciona también al pegar o arrastrar hasta 500 filas.
   NUNCA pisa lo que escribas a mano: K solo se corrige si lo puso el sistema o si es el valor "de la fila anterior" (km viejo + 5.000/6.000/7.000/10.000, o fecha vieja + 3 a 12 meses). */
function derivadoDe_(k, j) {                              // ¿K es el "próximo cambio" calculado a partir del J ANTERIOR? (así se corrige al cambiar J)
  k = String(k == null ? '' : k).trim(); j = String(j == null ? '' : j).trim();
  if (esKm_(k) && esKm_(j)) { const d = parseInt(k.replace(/\D/g, ''), 10) - parseInt(j.replace(/\D/g, ''), 10); return d === 5000 || d === 6000 || d === 7000 || d === 10000; }   // 6000 = regla anterior del semisintético: así se corrige solo al tocar J o B
  if (esFecha_(j) && RX_FECHA_TXT.test(k)) { const kd = parseFecha_(k.match(RX_FECHA_TXT)[0]), jd = parseFecha_(j); if (!kd || !jd) return false; const m = (kd - jd) / (30.44 * 864e5); return m >= 2.5 && m <= 12.5; }
  return false;
}
const RX_TOTAL = /^\d{1,3}$/;
function esFilaCambio_(r) { return (String(r[6]).trim() !== '' || String(r[7]).trim() !== '') && !esMano_(r); }   // tiene FECHA (G) o VALOR (H)
function escribirCol_(sh, col, ini, len, cambios) {       // cambios {índice: valor}; pocas celdas -> una a una, muchas -> la columna entera (conserva fórmulas)
  const ks = Object.keys(cambios); if (!ks.length) return;
  if (ks.length <= 12) { ks.forEach(k => sh.getRange(ini + (+k), col).setValue(cambios[k])); return; }
  const rg = sh.getRange(ini, col, len, 1), v = rg.getValues(), f = rg.getFormulas();
  for (let i = 0; i < len; i++) v[i][0] = cambios[i] !== undefined ? cambios[i] : (f[i][0] || v[i][0]);
  rg.setValues(v);
}
// Se ejecuta sola al editar la hoja: rellena el próximo cambio (K) cuando se escribe km o fecha, sin pisar lo escrito a mano.
function onEdit(e) {
  try {
    const rg = e && e.range, sh = rg && rg.getSheet(); if (!sh || sh.getName() !== HOJA_CONTROL) return;
    const c0 = rg.getColumn(), c1 = rg.getLastColumn(), r0 = rg.getRow(), nr = rg.getNumRows();
    if (r0 < 2 || nr > 500 || c1 < 2 || c0 > 10) return;                                           // solo columnas B..J
    const tocaB = c0 <= 2 && c1 >= 2, tocaJ = c0 <= 10 && c1 >= 10, calcK = (tocaB || tocaJ) && c1 < 11;
    const ini = Math.max(2, r0 - 80), fin = Math.min(sh.getLastRow(), r0 + nr - 1 + (tocaB ? 40 : 0));
    const V = sh.getRange(ini, 1, fin - ini + 1, COLUMNAS).getDisplayValues();                    // UNA sola lectura (A..K)
    const uno = nr === 1 && c0 === c1, old = uno && e.oldValue !== undefined ? String(e.oldValue) : null, f0 = r0 - ini;
    const tocaH = c0 <= 8 && c1 >= 8 && nr <= 3, vH = uno && tocaH ? Number(String(e.value === undefined ? '' : e.value).replace(/[^\d]/g, '')) : 0;
    // 4-dic-2026: Google a veces NO avisa la edición del VALOR (H) cuando se escribe justo después de la FECHA (G), o junta las dos en una sola.
    // Por eso el valor se lee de la celda H de las filas editadas; en una fila nueva (su TOTAL CAMBIOS se calcula ahora) se revisa la promoción aunque no se haya tocado H.
    const HV = nr <= 3 && !(uno && tocaH) ? sh.getRange(r0, 8, nr, 1).getValues().map(x => typeof x[0] === 'number' ? Math.round(x[0]) : (Number(String(x[0]).replace(/[^\d]/g, '')) || 0)) : null;   // escribió el VALOR (H) de una fila
    let aceite = '', ultI = 0, tit = '', Is = [], promoH = null; const KW = {}, IW = {};
    for (let i = 0; i < V.length; i++) {
      const r = V[i], a = String(r[0]).trim(), propio = String(r[1]).trim(), editada = i >= f0 && i < f0 + nr;
      if (a && !esCel_(a)) { aceite = ''; ultI = 0; tit = a; Is = []; if (i >= f0 + nr) break; }   // empezó otro vehículo: terminó el bloque
      if (propio) aceite = propio;
      const iv = String(r[8]).trim(); if (RX_TOTAL.test(iv)) { ultI = +iv; Is.push(ultI); }
      if (editada && iv === '' && esFilaCambio_(r)) { ultI = siguienteTotal_(ultI, limiteBloque_(tit, Is)); Is.push(ultI); IW[i] = ultI; }   // TOTAL CAMBIOS: el anterior + 1; después del de la promoción, vuelve a 1
      const vHi = uno && tocaH ? vH : (HV && editada ? (HV[i - f0] || 0) : 0);
      if (editada && (tocaH || IW[i] !== undefined) && vHi >= 1000 && !esMano_(r)) {                                          // ¿es el cambio de la promoción (6.º carros/taxis, 7.º camionetas/camiones)? → el valor se divide
        const tot = IW[i] !== undefined ? IW[i] : (RX_TOTAL.test(iv) ? +iv : 0), lim = limiteBloque_(tit, Is);
        if (lim > 0 && tot === lim) promoH = { i: i, tot: tot, e: String(r[4]).trim(), v: vHi };
      }
      if (!calcK || i < f0 || (!editada && propio)) continue;                                       // K: filas siguientes solo si no tienen su propio aceite
      const aceiteAnt = editada && tocaB && old !== null ? (old.trim() || aceite) : aceite;
      const jAnt = editada && tocaJ && old !== null ? old : r[9], kAct = String(r[10]).trim(), sabeAnt = editada && old !== null;
      const nuevo = autoK_(r[9], aceite), auto = kAct === '' || (sabeAnt && (mismoK_(kAct, autoK_(jAnt, aceiteAnt)) || derivadoDe_(kAct, jAnt)));
      if (nuevo && auto && !mismoK_(nuevo, kAct)) KW[i] = esKm_(r[9]) ? Number(nuevo) : nuevo;
    }
    escribirCol_(sh, 9, ini, V.length, IW);
    escribirCol_(sh, 11, ini, V.length, KW);
    if (promoH) {                                                                                     // versión 25 (3-dic-2026): el dueño escribe el valor TOTAL y el Excel lo deja a la mitad
      const f = ini + promoH.i, mitad = Math.round(promoH.v / 2);
      sh.getRange(f, 8).setValue(mitad);
      const ce = sh.getRange(f, 5); if (!/PROMOCI/i.test(promoH.e)) ce.setValue(promoH.e ? promoH.e + ' · ' + NOTA_PROMO : NOTA_PROMO);
      ce.setBackground('#e06666').setFontColor('#ffffff').setFontWeight('bold');
      toast_('Cambio n.º ' + promoH.tot + ' = PROMOCIÓN 50 %: ' + miles_(promoH.v) + ' → ' + miles_(mitad), 8);
    }
  } catch (err) { console.error(err); }
}
function totalesControl_(sh, simular) {                  // rellena la I (TOTAL CAMBIOS) vacía de las filas con fecha o valor: 1, 2, 3... por vehículo. No toca las que ya tienen algo.
  const n = sh.getLastRow() - 1, V = sh.getRange(2, 1, n, COLUMNAS).getDisplayValues(), IW = {}, ej = []; let ultI = 0, tit = '', Is = [];
  for (let i = 0; i < n; i++) {
    const r = V[i], a = String(r[0]).trim(); if (a && !esCel_(a)) { ultI = 0; tit = a; Is = []; }
    const iv = String(r[8]).trim(); if (RX_TOTAL.test(iv)) { ultI = +iv; Is.push(ultI); }
    if (iv === '' && esFilaCambio_(r)) { ultI = siguienteTotal_(ultI, limiteBloque_(tit, Is)); Is.push(ultI); IW[i] = ultI; if (ej.length < 8) ej.push((i + 2) + ' = ' + ultI); }   // 1…6 (o 7) y vuelve a 1
  }
  const cnt = Object.keys(IW).length;
  if (!simular && cnt) { const rg = sh.getRange(2, 9, n, 1), v = rg.getValues(), f = rg.getFormulas(); for (let i = 0; i < n; i++) v[i][0] = IW[i] !== undefined ? IW[i] : (f[i][0] || v[i][0]); rg.setValues(v); }
  return { cnt: cnt, ej: ej };
}
/* ---------- Mensaje de confirmación dentro del Excel ----------
   - KM WEB: al poner ESTADO = CONFIRMADO pregunta «¿Aceptas agregar el kilometraje?»; si dices NO vuelve a PENDIENTE.
   - CONTROL 2026: al borrar «PENDIENTE WEB» (columna L) pregunta «Este carro se está registrando, ¿deseas registrarlo?»; SÍ = queda confirmado
     (se quita el amarillo y la tarjeta del cliente ya lo muestra); NO = vuelve a PENDIENTE WEB.
   Devuelve true si la edición era de ese tipo (así onEdit no hace nada más). */
function confirmarWeb_(e) {
  try {
    const rg = e && e.range, sh = rg && rg.getSheet(); if (!sh || rg.getNumRows() !== 1 || rg.getNumColumns() !== 1) return false;
    const nom = sh.getName(), r = rg.getRow(), c = rg.getColumn(), viejo = typeof e.oldValue === 'string' ? e.oldValue : '', nuevo = String(rg.getDisplayValue());   // el valor se lee de la celda (e.value falla al borrar con Suprimir)
    if (nom === HOJA_KM && c === 4 && r >= 2 && /^CONFIRMADO$/i.test(nuevo.trim())) {
      const f = sh.getRange(r, 1, 1, 4).getValues()[0], ui = SpreadsheetApp.getUi();
      const resp = ui.alert('Kilometraje enviado desde la página', '¿Aceptas agregar el kilometraje?\n\nPlaca: ' + f[1] + '\nKilometraje: ' + miles_(Number(f[2]) || f[2]) + ' km', ui.ButtonSet.YES_NO);
      if (resp !== ui.Button.YES) rg.setValue('PENDIENTE');
      return true;
    }
    if (nom === HOJA_CONTROL && c === COL_WEB && r >= 2 && /^PENDIENTE KM/i.test(viejo)) return confirmarKm_(sh, r, viejo, nuevo);   // SÍ / NO del kilometraje pendiente
    if (nom === HOJA_CONTROL && c === COL_WEB && r >= 2 && !/^PENDIENTE/i.test(nuevo) && (/^PENDIENTE/i.test(viejo) || rg.getBackground() === '#fff2cc')) {   // la fila amarilla = llegó de la página
      const A = sh.getRange(2, 1, r - 1, 1).getDisplayValues(); let ini = -1;
      for (let i = A.length - 1; i >= 0; i--) { const a = String(A[i][0]).trim(); if (a && !esCel_(a)) { ini = i; break; } }
      const titulo = ini >= 0 ? String(A[ini][0]).trim() : '', g = sh.getRange(r, 7, 1, 4).getDisplayValues()[0], ui = SpreadsheetApp.getUi();
      const resp = ui.alert('Registro enviado desde la página', 'Este carro se está registrando, ¿deseas registrarlo?\n\nVehículo: ' + titulo + '\nCambio del ' + g[0] + ' · ' + miles_(String(g[3]).replace(/\D/g, '') || g[3]) + ' km' + (g[1] ? ' · valor ' + g[1] : '') + (/CEL DIFERENTE/i.test(viejo) ? '\n\nOJO: el celular enviado es distinto al que ya tiene este carro en CONTROL.' : ''), ui.ButtonSet.YES_NO);
      if (resp !== ui.Button.YES) { rg.setValue(/^PENDIENTE/i.test(viejo) ? viejo : MARCA_WEB); return true; }
      rg.clearContent();
      if (ini >= 0) quitarAmarillo_(sh, 2 + ini);
      toast_('Registro confirmado' + (extraerPlaca_(titulo) ? ': ' + extraerPlaca_(titulo) : ''), 5);
      return true;
    }
  } catch (err) { console.error(err); }
  return false;
}
function alEditarConfirmar(e) { confirmarWeb_(e); }      // activador INSTALABLE: los sencillos (onEdit) no pueden mostrar mensajes con botones SÍ/NO
function instalarConfirmacion() {                         // se ejecuta UNA vez desde el editor: crea el activador que muestra los mensajes de confirmación
  ScriptApp.getProjectTriggers().forEach(t => { if (t.getHandlerFunction() === 'alEditarConfirmar' || t.getHandlerFunction() === 'alAbrirHoja') ScriptApp.deleteTrigger(t); });
  ScriptApp.newTrigger('alEditarConfirmar').forSpreadsheet(SpreadsheetApp.openById(SHEET_ID)).onEdit().create();
  ScriptApp.newTrigger('alAbrirHoja').forSpreadsheet(SpreadsheetApp.openById(SHEET_ID)).onOpen().create();   // al abrir el Excel: si hay pendientes, abre el panel y te lleva al primero
  console.log('Activadores instalados: confirmación (al editar) y panel de pendientes (al abrir)');
}
function onOpen() {
  try { SpreadsheetApp.getUi().createMenu('JRG').addItem('Ver pendientes de la página (kilometrajes y registros)', 'panelPendientes').addItem('Ir al siguiente pendiente', 'irAlPendiente').addItem('Autorizar el panel en esta cuenta (solo la primera vez)', 'autorizarPanel').addSeparator().addItem('Panel: mostrarlo SOLO cuando llegue algo', 'modoPanelAviso').addItem('Panel: mostrarlo siempre', 'modoPanelSiempre').addSeparator().addItem('Calcular próximo cambio y total de cambios', 'actualizarProximoKm').addItem('Ordenar los cambios de cada vehículo por fecha', 'ordenarCambios').addItem('Organizar: cambios en orden y sin filas vacías entre ellos', 'organizarControl').addToUi(); } catch (err) { console.error(err); }
}

function quitarAmarillo_(sh, filaTitulo) {                // quita el amarillo de las filas ya confirmadas del bloque que empieza en filaTitulo
  const n = Math.min(40, sh.getLastRow() - filaTitulo + 1); if (n < 1) return;
  const B = sh.getRange(filaTitulo, 1, n, COL_WEB), bg = B.getBackgrounds(), V = B.getDisplayValues();
  for (let k = 0; k < n; k++) {
    const a = String(V[k][0]).trim(); if (k > 0 && a && !esCel_(a)) break;
    if (bg[k][0] === '#fff2cc' && !/^PENDIENTE/i.test(String(V[k][COL_WEB - 1]))) sh.getRange(filaTitulo + k, 1, 1, COL_WEB).setBackground(null);
  }
}

/* ---------- Aviso de pendientes dentro del Excel (versión 16, 1-dic-2026) ----------
   Cuando un cliente envía su kilometraje («Ya he cambiado aquí») o un registro nuevo, no hay que buscar la placa:
   - Menú JRG > «Ver pendientes de la página»: abre un panel a la derecha con la lista (placa, vehículo, kilometraje) y botones
     «Ir» (te lleva a la fila), «Aceptar» y «Descartar». El panel revisa cada 15 segundos: si llega uno nuevo, suena, lo muestra arriba
     y te lleva solo a esa fila (se puede apagar con la casilla «Llevarme automáticamente»).
   - Al abrir el Excel (activador «alAbrirHoja», lo crea instalarConfirmacion()) se abre el panel SIEMPRE (desde la versión 19) y, si hay pendientes, te lleva al primero.
   - El correo de aviso trae un enlace que abre el Excel directamente en esa fila.
   Solo funciona en el computador (Google Sheets en el navegador); en la app del celular no hay panel ni menú, pero el enlace del correo sí abre la hoja. */
function hojaControlActiva_() { return SpreadsheetApp.getActiveSpreadsheet() || SpreadsheetApp.openById(SHEET_ID); }
function enlaceFila_(placa) {                              // enlace que abre CONTROL 2026 en la fila PENDIENTE de esa placa ('' si no se puede)
  try {
    const bl = bloque_(placa); if (!bl) return '';
    let fila = 0; bl.V.forEach((r, i) => { if (/^PENDIENTE/i.test(String(r[COL_WEB - 1]).trim())) fila = bl.fila0 + i; });
    if (!fila) return '';
    const ss = SpreadsheetApp.openById(SHEET_ID), sh = ss.getSheetByName(HOJA_CONTROL);
    return '\n\nAbrir directo en la fila ' + fila + ':\n' + ss.getUrl().replace(/\/edit.*$/, '') + '/edit#gid=' + sh.getSheetId() + '&range=A' + fila + ':L' + fila;
  } catch (err) { console.error(err); return ''; }
}
function pendientesWeb() {                                 // lista de lo que está pendiente en CONTROL 2026 (columna L), lo más reciente primero
  const sh = hojaControlActiva_().getSheetByName(HOJA_CONTROL), last = sh.getLastRow(); if (last < 2) return [];
  const out = [];                                          // TextFinder en la columna L: no lee toda la hoja (versión 21)
  sh.getRange(2, COL_WEB, last - 1, 1).createTextFinder('^\\s*PENDIENTE').useRegularExpression(true).matchCase(false).findAll().forEach(r => {
    const fila = r.getRow(), l = String(r.getDisplayValue()).trim(), i0 = Math.max(2, fila - 60);
    const A = sh.getRange(i0, 1, fila - i0 + 1, 1).getDisplayValues(); let titulo = '';
    for (let i = A.length - 1; i >= 0; i--) { const a = String(A[i][0]).trim(); if (a && !esCel_(a)) { titulo = a; break; } }
    const km = /^PENDIENTE KM\s+([\d.]+|POR FECHA)\s*(?:·\s*(\d{2}\/\d{2}\/\d{2}))?/i.exec(l);
    out.push({ fila: fila, tipo: km ? 'km' : 'registro', placa: extraerPlaca_(titulo) || '', vehiculo: titulo, km: km ? km[1] : '', fecha: km && km[2] ? km[2] : '', marca: l });
  });
  out.sort((a, b) => b.fila - a.fila);                                           // los bloques nuevos van al final de la hoja: así salen primero
  out.slice(0, 15).forEach(p => { try { p.det = detallePend_(sh, p); } catch (err) { p.det = []; } });   // lo mismo que dice el correo
  return out;
}
/* Detalle de un pendiente para el panel (versión 20): las mismas líneas que trae el correo de aviso. */
function detallePend_(sh, p) {
  const ini = Math.max(2, p.fila - 40), V = sh.getRange(ini, 1, p.fila - ini + 1, COL_WEB).getDisplayValues(), r = V[V.length - 1], d = [];
  let cel = '', tit = -1;
  for (let i = V.length - 1; i >= 0; i--) { const a = String(V[i][0]).trim(); if (a && !esCel_(a)) { tit = i; break; } }
  for (let i = Math.max(0, tit); i < V.length; i++) { const a = String(V[i][0]).trim(); if (esCel_(a)) { cel = a.replace(/^\D+/, ''); break; } }
  const t = (k, v) => { v = String(v || '').trim(); if (v) d.push(k + ': ' + v); };
  if (p.tipo === 'km') { t('Kilometraje informado', /FECHA/i.test(p.km) ? 'Control por fecha' : p.km + ' km'); t('Enviado el', p.fecha); }
  else { t('Aceite', r[1]); t('Cantidad', r[5]); t('Filtro de aire', r[2]); t('Filtro de aceite', r[3]); t('Filtro de combustible', r[4]); t('Fecha', r[6]); t('Valor', r[7]); t('Kilometraje', r[9]); t('Próximo cambio', r[10]); }
  t('Celular', cel); if (/DIFERENTE/i.test(p.marca)) d.push('⚠ El celular no coincide con el que ya estaba en la hoja');
  return d;
}
function autorizarPanel() {                                // menú JRG: la primera vez que otra cuenta de Google usa el Excel, Google pide permiso aquí
  PropertiesService.getScriptProperties().getProperty('ULT_AVISO'); pendientesWeb();
  SpreadsheetApp.getActiveSpreadsheet().toast('Listo: el panel ya puede llevarte a la placa en esta cuenta.', 'JRG', 8); panelPendientes();
}
function irAFila(fila) {                                   // lleva a la fila de esa placa: selecciona de A a L (la placa y la marca PENDIENTE quedan a la vista)
  const ss = SpreadsheetApp.getActiveSpreadsheet(), sh = ss.getSheetByName(HOJA_CONTROL);
  ss.setActiveSheet(sh); sh.setActiveRange(sh.getRange(fila, 1, 1, COL_WEB));
  return true;
}
/* ---------- Aviso inmediato al panel (versión 19, 2-dic-2026) ----------
   Cuando la página escribe un registro o un kilometraje, deja en las Propiedades del script un aviso corto
   {t, tipo, placa, fila}. El panel del Excel lo pregunta cada 4 segundos (leer una propiedad es instantáneo, no lee la hoja)
   y, si cambió, salta a esa fila, suena y muestra la placa. La lista completa se sigue revisando cada minuto. */
function marcarAviso_(tipo, placa, fila) {
  try { PropertiesService.getScriptProperties().setProperty('ULT_AVISO', JSON.stringify({ t: Date.now(), tipo: tipo, placa: placa, fila: fila || 0 })); } catch (err) { console.error(err); }
}
function ultimoAviso() { return PropertiesService.getScriptProperties().getProperty('ULT_AVISO') || ''; }
function irAlPendiente() {                                 // menú JRG > Ir al siguiente pendiente
  const p = pendientesWeb(), ss = SpreadsheetApp.getActiveSpreadsheet();
  if (!p.length) { ss.toast('No hay kilometrajes ni registros pendientes', 'JRG', 5); return; }
  irAFila(p[0].fila);
  ss.toast((p[0].tipo === 'km' ? (/FECHA/i.test(p[0].km) ? 'Visita (control por fecha)' : 'Kilometraje ' + p[0].km + ' km') : 'Registro nuevo') + ' · ' + (p[0].placa || p[0].vehiculo) + (p.length > 1 ? ' (quedan ' + p.length + ')' : ''), 'JRG', 8);
}
function toast_(msg, seg) { try { const a = SpreadsheetApp.getActive(); if (a) a.toast(msg, 'JRG', seg || 5); } catch (err) { } }   // en la página web / el correo no hay hoja abierta: no hace nada
function aceptarPendiente(fila, aceptar) {                 // botones «Aceptar» / «Descartar» / «Rechazar» del panel
  return responderPendiente_(SpreadsheetApp.getActiveSpreadsheet().getSheetByName(HOJA_CONTROL), fila, aceptar);
}
function responderPendiente_(sh, fila, aceptar) {          // lo usan el panel del Excel y los botones del correo
  const c = sh.getRange(fila, COL_WEB), v = String(c.getDisplayValue()).trim();
  if (!/^PENDIENTE/i.test(v)) return { ok: false, msg: 'Ya no está pendiente (ya se aceptó o rechazó)' };
  const placa = placaDeFila_(sh, fila);
  if (/^PENDIENTE KM/i.test(v)) { confirmarKm_(sh, fila, v, aceptar ? 'SÍ' : 'NO'); CacheService.getScriptCache().remove('p_' + placa); return { ok: true, tipo: 'km', placa: placa }; }
  if (!aceptar) { rechazarRegistro_(sh, fila); CacheService.getScriptCache().remove('p_' + placa); toast_('Registro rechazado', 5); return { ok: true, tipo: 'registro', placa: placa }; }
  c.clearContent();                                         // registro: igual que borrar «PENDIENTE WEB»
  const A = sh.getRange(2, 1, fila - 1, 1).getDisplayValues();
  for (let i = A.length - 1; i >= 0; i--) { const a = String(A[i][0]).trim(); if (a && !esCel_(a)) { quitarAmarillo_(sh, 2 + i); break; } }
  CacheService.getScriptCache().remove('p_' + placa);
  toast_('Registro confirmado', 5);
  return { ok: true, tipo: 'registro', placa: placa };
}
function placaDeFila_(sh, fila) {                          // placa del bloque al que pertenece la fila
  const ini = Math.max(2, fila - 80), A = sh.getRange(ini, 1, fila - ini + 1, 1).getDisplayValues();
  for (let i = A.length - 1; i >= 0; i--) { const a = String(A[i][0]).trim(); if (a && !esCel_(a)) return extraerPlaca_(a) || ''; }
  return '';
}
function rechazarRegistro_(sh, fila) {                     // borra lo que escribió la página: el cambio (fila amarilla) o, si era placa nueva, su bloque (vehículo + CEL + CORREO)
  const a = String(sh.getRange(fila, 1).getDisplayValue()).trim();
  let n = 1;
  if (a && !esCel_(a)) {                                    // placa nueva: la fila del vehículo y las de CEL/CORREO de abajo
    const V = sh.getRange(fila + 1, 1, 3, 1).getDisplayValues();
    for (let i = 0; i < 3; i++) { if (esCel_(String(V[i][0]).trim())) n++; else break; }
  }
  const rg = sh.getRange(fila, 1, n, COL_WEB); rg.clearContent(); rg.setBackground(null);
  sh.getRange(fila, 5).setFontColor(null).setFontWeight(null);
}

/* ---------- Aceptar o rechazar desde el CORREO (alternativa; lo principal es el Excel) ----------
   Cada aviso de registro o kilometraje trae dos botones: ACEPTAR y RECHAZAR. El enlace abre una página del script que pide
   confirmar con otro botón (así los programas que revisan enlaces en el correo no lo aceptan solos). El enlace lleva una firma
   (HMAC) de la fila, la placa y la marca de la columna L: si la fila ya se atendió en el Excel o se movió, no hace nada. */
function secreto_() {
  const pr = PropertiesService.getScriptProperties(); let k = pr.getProperty('CLAVE_CORREO');
  if (!k) { k = Utilities.getUuid() + Utilities.getUuid(); pr.setProperty('CLAVE_CORREO', k); }
  return k;
}
function firma_(fila, placa, marca, a) {
  const b = Utilities.computeHmacSha256Signature(fila + '|' + placa + '|' + marca + '|' + a, secreto_());
  return Utilities.base64EncodeWebSafe(b).replace(/=+$/, '').slice(0, 32);
}
function filaPend_(placa) {                                // {fila, marca} de la fila PENDIENTE de esa placa (la última), o null
  const bl = bloque_(placa); if (!bl) return null;
  let r = null; bl.V.forEach((x, i) => { const l = String(x[COL_WEB - 1]).trim(); if (/^PENDIENTE/i.test(l)) r = { fila: bl.fila0 + i, marca: l }; });
  return r;
}
function botonesCorreo_(placa) {                           // HTML con los botones ACEPTAR / RECHAZAR ('' si no hay fila pendiente o no hay URL)
  try {
    const p = filaPend_(placa), url = ScriptApp.getService().getUrl(); if (!p || !url) return '';
    const u = a => url + '?action=resp&f=' + p.fila + '&p=' + encodeURIComponent(placa) + '&a=' + a + '&t=' + firma_(p.fila, placa, p.marca, a);
    const b = (txt, col, a) => '<a href="' + u(a) + '" style="display:inline-block;padding:12px 22px;margin:6px 8px 6px 0;border-radius:8px;background:' + col + ';color:#fff;font-weight:bold;text-decoration:none;font-family:Arial,sans-serif">' + txt + '</a>';
    return '<p style="margin:18px 0 6px;font-family:Arial,sans-serif">También puedes responder desde aquí (lo principal sigue siendo el Excel):</p>' + b('ACEPTAR', '#1e8e3e', 1) + b('RECHAZAR', '#b3261e', 0);
  } catch (err) { console.error(err); return ''; }
}
function paginaResp_(p) {                                  // GET ?action=resp: pide confirmar con un botón (no actúa solo al abrir el enlace)
  const f = parseInt(p.f, 10), placa = normPlaca_(p.p), a = p.a === '1' ? 1 : 0;
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL);
  const marca = f >= 2 ? String(sh.getRange(f, COL_WEB).getDisplayValue()).trim() : '';
  if (!/^PENDIENTE/i.test(marca) || placaDeFila_(sh, f) !== placa || firma_(f, placa, marca, a) !== String(p.t || ''))
    return pagina_('Este aviso ya fue atendido o cambió en el Excel (' + escH_(placa) + '). Revísalo en CONTROL 2026.');
  const km = /^PENDIENTE KM\s+([\d.]+|POR FECHA)/i.exec(marca), que = km ? (/FECHA/i.test(km[1]) ? 'la visita (control por fecha)' : 'el kilometraje ' + km[1] + ' km') : 'el registro';
  const html = '<!doctype html><html><head><base target="_top"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body style="font-family:Arial,sans-serif;text-align:center;padding:40px 20px;color:#0A2A66">' +
    '<h2>' + NOMBRE_NEGOCIO + '</h2><p style="font-size:1.15rem">¿' + (a ? 'Aceptar' : 'Rechazar') + ' ' + que + ' de la placa <b>' + escH_(placa) + '</b>?</p>' +
    '<button id="b" style="font-size:1.1rem;padding:14px 28px;border:0;border-radius:10px;color:#fff;background:' + (a ? '#1e8e3e' : '#b3261e') + '">Sí, ' + (a ? 'aceptar' : 'rechazar') + '</button><p id="m" style="font-size:1.1rem;margin-top:18px"></p>' +
    '<script>document.getElementById("b").onclick=function(){var b=this;b.disabled=true;b.textContent="Guardando…";google.script.run.withSuccessHandler(function(r){b.style.display="none";document.getElementById("m").textContent=r.msg}).withFailureHandler(function(e){b.disabled=false;b.textContent="Intentar de nuevo";document.getElementById("m").textContent="No se pudo: "+e.message}).responderCorreo(' + JSON.stringify({ f: f, p: placa, a: a, t: String(p.t) }) + ')}</script></body></html>';
  return HtmlService.createHtmlOutput(html).setTitle(NOMBRE_NEGOCIO);
}
function responderCorreo(d) {                              // botón de la página de confirmación (corre como el dueño del script)
  const lock = LockService.getScriptLock(); lock.waitLock(15000);
  try {
    const f = parseInt(d.f, 10), placa = normPlaca_(d.p), a = d.a ? 1 : 0, sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL);
    const marca = f >= 2 ? String(sh.getRange(f, COL_WEB).getDisplayValue()).trim() : '';
    if (!/^PENDIENTE/i.test(marca) || placaDeFila_(sh, f) !== placa || firma_(f, placa, marca, a) !== String(d.t || '')) return { ok: false, msg: 'Este aviso ya fue atendido o cambió en el Excel. Revísalo en CONTROL 2026.' };
    const r = responderPendiente_(sh, f, !!a);
    return { ok: r.ok, msg: r.ok ? (a ? '✓ Aceptado: ' : '✓ Rechazado: ') + (r.tipo === 'km' ? 'kilometraje' : 'registro') + ' de ' + placa + '. Ya quedó en el Excel.' : r.msg };
  } finally { lock.releaseLock(); }
}
function panelPendientes() {                               // menú JRG > Ver pendientes de la página
  let cfg = {};
  try {
    const ss = SpreadsheetApp.getActiveSpreadsheet() || SpreadsheetApp.openById(SHEET_ID), sh = ss.getSheetByName(HOJA_CONTROL);
    cfg = { modo: modoPanel_(), app: urlApp_(), k: clavePanel_(), hoja: ss.getUrl().replace(/\/edit.*$/, '') + '/edit', gid: sh ? sh.getSheetId() : 0 };
  } catch (err) { console.error(err); }
  SpreadsheetApp.getUi().showSidebar(HtmlService.createHtmlOutput(PANEL_HTML_.replace('/*CFG*/{}', JSON.stringify(cfg))).setTitle('Pendientes de la página'));
}
/* ---------- Panel SIN permiso de la cuenta (versión 21, 2-dic-2026) ----------
   Si la cuenta de Google que tiene abierto el Excel (p. ej. la del local) no ha dado el permiso, google.script.run falla
   («Se necesita autorización»). Entonces el panel pide lo mismo a la aplicación web (corre como el dueño del script),
   con una clave que solo va dentro del panel, y lleva a la fila cambiando la dirección de la hoja (#gid=…&range=A…),
   que Sheets entiende sin recargar. Así funciona en cualquier cuenta que pueda editar el Excel. */
const URL_APP = 'https://script.google.com/macros/s/AKfycbxQF2d3CUIfk1kc0auwWs4HdXfrYBB0uc_MXoq7InF-TLc4YOrCHe50rXpT-zEvceK-/exec';   // la misma de js/config.js (es pública)
function urlApp_() { try { const u = ScriptApp.getService().getUrl(); if (u && /\/exec$/.test(u)) return u; } catch (err) { } return URL_APP; }
function clavePanel_() { return Utilities.base64EncodeWebSafe(Utilities.computeHmacSha256Signature('panel-jrg', secreto_())).replace(/=+$/, '').slice(0, 40); }
function panelWeb_(p) {
  if (String(p.k || '') !== clavePanel_()) return { ok: false, error: 'clave' };
  if (p.op === 'aviso') return { ok: true, r: ultimoAviso() };
  if (p.op === 'lista') return { ok: true, r: pendientesWeb() };
  if (p.op === 'resp') {
    const lock = LockService.getScriptLock(); lock.waitLock(15000);
    try { return { ok: true, r: responderPendiente_(SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), parseInt(p.f, 10), p.a === '1') }; }
    finally { lock.releaseLock(); }
  }
  return { ok: false, error: 'op' };
}
function alAbrirHoja() {                                   // activador INSTALABLE al abrir el Excel
  try {
    const hay = pendientesWeb().length;
    if (modoPanel_() === 'aviso' && !hay) { vigia(); return; }        // nada pendiente: solo el cuadrito «Vigilando»; el panel sale cuando llegue algo
    panelPendientes(); if (hay) irAlPendiente();
  } catch (err) { console.error(err); }
}
/* ---------- Panel solo cuando llega algo (versión 23, 3-dic-2026) ----------
   Google no deja que el servidor abra el panel por su cuenta: algo tiene que quedar abierto en el navegador escuchando.
   En el modo «aviso» (el normal) lo que queda abierto es un cuadrito pequeño («Vigilando la página»). Cuando llega un
   registro o un kilometraje, el cuadrito abre el panel completo y lleva a la placa; al aceptar/rechazar el último
   pendiente, el panel se cierra solo y vuelve el cuadrito. Menú JRG para cambiar entre «solo cuando llegue algo» y «siempre». */
function modoPanel_() { return PropertiesService.getDocumentProperties().getProperty('MODO_PANEL') || 'aviso'; }
function modoPanelAviso() { PropertiesService.getDocumentProperties().setProperty('MODO_PANEL', 'aviso'); toast_('El panel saldrá solo cuando llegue un registro o un kilometraje', 6); if (!pendientesWeb().length) vigia(); }
function modoPanelSiempre() { PropertiesService.getDocumentProperties().setProperty('MODO_PANEL', 'siempre'); panelPendientes(); }
function vigia() {
  SpreadsheetApp.getUi().showModelessDialog(HtmlService.createHtmlOutput(VIGIA_HTML_).setWidth(230).setHeight(48), 'JRG');
}
function cuantosPendientes() {                             // el cuadrito lo pregunta cada 30 s por si se perdió un aviso: solo cuenta (TextFinder en la columna L, rápido)
  const sh = hojaControlActiva_().getSheetByName(HOJA_CONTROL), last = sh.getLastRow(); if (last < 2) return 0;
  return sh.getRange(2, COL_WEB, last - 1, 1).createTextFinder('^\\s*PENDIENTE').useRegularExpression(true).matchCase(false).findAll().length;
}
function abrirPorAviso(fila) {                             // lo llama el cuadrito cuando llega algo: abre el panel y lleva a la placa
  panelPendientes(); if (fila) irAFila(fila); else irAlPendiente();
}
const VIGIA_HTML_ = `<!doctype html><html><head><base target="_top"><style>
html,body{overflow:hidden}body{font-family:Arial,sans-serif;margin:0;padding:4px 8px;font-size:13px;color:#1b2a4a;white-space:nowrap}
.p{display:inline-block;width:9px;height:9px;border-radius:50%;background:#1e8e3e;margin-right:6px;animation:a 2s infinite}
@keyframes a{50%{opacity:.3}}#e{color:#b3261e;font-size:12px}
</style></head><body><span class="p"></span>Vigilando la página… <span id="e"></span>
<script>
var ultimo=null;
function bip(){try{var c=new(window.AudioContext||window.webkitAudioContext)(),o=c.createOscillator(),g=c.createGain();o.connect(g);g.connect(c.destination);o.frequency.value=880;g.gain.value=.15;o.start();setTimeout(function(){o.stop();c.close()},350)}catch(e){}}
var abriendo=false;
function abrir(f){if(abriendo)return;abriendo=true;bip();google.script.run.withSuccessHandler(function(){google.script.host.close()}).withFailureHandler(function(){abriendo=false}).abrirPorAviso(f||0)}
function vigilar(){google.script.run.withSuccessHandler(function(s){document.getElementById('e').textContent='';
 if(ultimo===null){ultimo=s;return}
 if(s&&s!==ultimo){ultimo=s;var a={};try{a=JSON.parse(s)}catch(e){}abrir(a.fila)}
 }).withFailureHandler(function(e){document.getElementById('e').textContent='(sin conexión)'}).ultimoAviso()}
function revisar(){google.script.run.withSuccessHandler(function(n){if(n>0)abrir(0)}).cuantosPendientes()}   /* respaldo: si se perdió un aviso, igual abre el panel */
vigilar();revisar();setInterval(vigilar,4000);setInterval(revisar,30000);
document.addEventListener('visibilitychange',function(){if(!document.hidden){vigilar();revisar()}});   /* al volver a la pestaña revisa de una vez (Chrome frena las pestañas de atrás) */
</script></body></html>`;
const PANEL_HTML_ = `<!doctype html><html><head><base target="_top"><style>
body{font-family:Arial,sans-serif;margin:10px;color:#1b2a4a;font-size:14px}
h3{margin:0 0 6px;font-size:16px}.hint{color:#667;font-size:12px;margin:4px 0 10px}
.it{border:1px solid #d7deea;border-radius:10px;padding:10px;margin:0 0 10px;background:#fff}
.it.km{border-left:6px solid #f1c232}.it.reg{border-left:6px solid #3c78d8}.it.nuevo{background:#fff8d6;animation:pul 1s 3}
@keyframes pul{50%{background:#ffe48a}}
.as{font-weight:bold;font-size:14px;margin:0 0 4px}.pl{font-size:20px;font-weight:bold;letter-spacing:.5px;margin:0 0 2px}
.s{color:#445;font-size:12px;margin:0 0 6px}.d{font-size:13px;line-height:1.45;margin:0 0 8px;white-space:pre-wrap}
.bt{display:flex;gap:8px;flex-wrap:wrap}
button{font-size:13px;padding:6px 10px;border-radius:8px;border:1px solid #9aa;background:#f4f6fa;cursor:pointer}
button.ok,button.no{font-size:15px;font-weight:bold;padding:10px 18px;color:#fff;border:0}
button.ok{background:#1e8e3e}button.no{background:#b3261e}
#av{display:none;background:#e6f4ea;border:1px solid #1e8e3e;padding:8px;border-radius:8px;margin-bottom:8px;font-weight:bold}
#err{display:none;background:#fdecea;border:1px solid #b3261e;color:#7a1c14;padding:10px;border-radius:8px;margin-bottom:8px;font-size:13px;line-height:1.4}
#vacio{color:#667;padding:20px 0;text-align:center}label{font-size:13px}
</style></head><body>
<h3>Pendientes de la página</h3>
<label><input type="checkbox" id="auto" checked> Llevarme automáticamente al nuevo</label>
<p class="hint">Deja este panel abierto: en cuanto un cliente registra su vehículo o su kilometraje en la página, el Excel te lleva solo a esa placa (revisa cada 4 segundos). <span id="hora"></span></p>
<div id="err"></div><div id="av"></div><div id="lista">Cargando…</div>
<script>
var CFG=/*CFG*/{},WEB=false,vistos=null,avK='';
function web(op,q,ok,ko){if(!CFG.app||!CFG.k){ko(new Error('Se necesita autorización'));return}
 fetch(CFG.app+'?action=panel&op='+op+'&k='+encodeURIComponent(CFG.k)+(q||'')).then(function(r){return r.json()}).then(function(j){if(!j.ok)throw new Error(j.error||'error');ok(j.r)}).catch(ko)}
function llamar(fn,args,ok,ko){
 if(WEB){var op={pendientesWeb:'lista',ultimoAviso:'aviso',aceptarPendiente:'resp'}[fn];if(!op){ko(new Error('web'));return}
  web(op,op==='resp'?'&f='+args[0]+'&a='+(args[1]?1:0):'',ok,ko);return}
 var r=google.script.run.withSuccessHandler(ok).withFailureHandler(function(e){
  if(/autoriz|authoriz|permis|PERMISSION/i.test(String(e&&e.message||e))&&CFG.app){WEB=true;llamar(fn,args,ok,ko)}else ko(e)});
 r[fn].apply(r,args)}
function irWeb(f){var u=CFG.hoja+'?gid='+CFG.gid+'#gid='+CFG.gid+'&range=A'+f+':L'+f;try{window.top.location.href=u}catch(e){window.open(u,'_top')}}
function esc(t){return String(t==null?'':t).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})}
function clave(p){return p.fila+'|'+p.marca}
function bip(){try{var c=new(window.AudioContext||window.webkitAudioContext)(),o=c.createOscillator(),g=c.createGain();o.connect(g);g.connect(c.destination);o.frequency.value=880;g.gain.value=.15;o.start();setTimeout(function(){o.stop();c.close()},350)}catch(e){}}
function fallo(e){var m=String(e&&e.message||e);var b=document.getElementById('err');b.style.display='block';
 b.innerHTML=/autoriz|authoriz|permis/i.test(m)?'<b>Falta dar permiso en esta cuenta de Google.</b><br>Ve al menú <b>JRG &gt; Autorizar el panel en esta cuenta</b>, elige la cuenta y toca «Permitir». Es solo una vez.<br>Si ya lo hiciste y sigue saliendo, abre el Excel en una ventana de Chrome que tenga solo esta cuenta de Google.':'No pude revisar: '+esc(m)}
function ok(){document.getElementById('err').style.display='none'}
function pintar(L){ok();
 document.getElementById('hora').textContent='Última revisión: '+new Date().toLocaleTimeString();
 var nuevos=[];if(vistos)L.forEach(function(p){if(!vistos[clave(p)])nuevos.push(p)});
 vistos={};L.forEach(function(p){vistos[clave(p)]=1});
 if(avK&&!vistos[avK]){avK='';document.getElementById('av').style.display='none'}
 if(!L.length){document.getElementById('av').style.display='none';document.getElementById('lista').innerHTML='<div id="vacio">No hay nada pendiente ✓</div>';
  if(cerrar&&CFG.modo==='aviso'&&!WEB){cerrar=false;google.script.run.withSuccessHandler(function(){google.script.host.close()}).vigia()}return}
 document.getElementById('lista').innerHTML=L.map(function(p){var n=nuevos.some(function(x){return clave(x)===clave(p)});
  return '<div class="it '+(p.tipo==='km'?'km':'reg')+(n?' nuevo':'')+'">'+
  '<div class="as">'+(p.tipo==='km'?'Nuevo kilometraje en la página':'Nuevo registro en la página')+'</div>'+
  '<div class="pl">'+esc(p.placa||'(sin placa)')+'</div><div class="s">'+esc(p.vehiculo)+' · fila '+p.fila+'</div>'+
  '<div class="d">'+esc((p.det||[]).join('\\n'))+'</div>'+
  '<div class="bt"><button class="ok" onclick="resp('+p.fila+',true)">ACEPTAR</button><button class="no" onclick="resp('+p.fila+',false,\\''+p.tipo+'\\')">RECHAZAR</button><button onclick="ir('+p.fila+')">Ir a la fila</button></div></div>'}).join('');
 if(nuevos.length){var p=nuevos[0];bip();var av=document.getElementById('av');av.style.display='block';
  avK=clave(p);av.textContent='¡Nuevo! '+(p.placa||'')+' · '+(p.tipo==='km'?(/FECHA/i.test(p.km)?'por fecha':p.km+' km'):'registro')+(WEB?' — toca aquí para ir a la placa':'');av.onclick=function(){ir(p.fila)};av.style.cursor='pointer';
  if(document.getElementById('auto').checked)ir(p.fila)}
}
function cargar(){llamar('pendientesWeb',[],pintar,fallo)}
function ir(f){if(WEB){irWeb(f);return}llamar('irAFila',[f],function(){},function(e){if(CFG.hoja){WEB=true;irWeb(f)}else fallo(e)})}
var ultimo=null;
function vigilar(){llamar('ultimoAviso',[],function(s){ok();if(ultimo===null){ultimo=s;return}if(s&&s!==ultimo){ultimo=s;var a={};try{a=JSON.parse(s)}catch(e){}
 if(a.fila&&document.getElementById('auto').checked)ir(a.fila);cargar()}},fallo)}
var cerrar=false;
function resp(f,a,t){if(!a&&t==='registro'&&!confirm('¿Rechazar? Si es un registro, se borra lo que escribió la página.'))return;llamar('aceptarPendiente',[f,a],function(r){if(r&&!r.ok&&r.msg)alert(r.msg);cerrar=true;cargar()},fallo)}
cargar();vigilar();setInterval(vigilar,4000);setInterval(cargar,60000);
document.addEventListener('visibilitychange',function(){if(!document.hidden){vigilar();cargar()}});
</script></body></html>`;

/* ---------- Limpieza de la columna M (se había usado para las fechas; ahora van en K) ---------- */
function mioM_(t) { return /^(entre )?\d{2}\/\d{2}\/\d{4}( y \d{2}\/\d{2}\/\d{4})?$/.test(String(t).trim()); }
function simularQuitarM() { return quitarM_(true); }
function quitarColumnaM() { return quitarM_(false); }
function quitarM_(simular) {
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), n = sh.getLastRow() - 1;
  const V = sh.getRange(2, 13, n, 1).getDisplayValues(), cambios = {}, otros = []; let c = 0;
  for (let i = 0; i < n; i++) { const t = String(V[i][0]).trim(); if (!t) continue; if (mioM_(t)) { cambios[i] = ''; c++; } else otros.push((i + 2) + ': ' + t.slice(0, 40)); }
  const enc = String(sh.getRange(1, 13).getValue()).trim() === ENC_PROX_FECHA;
  if (!simular) { if (c) colMezcla_(sh, 13, n, cambios); if (enc) sh.getRange(1, 13).clearContent(); }
  const out = { quitar: c, encabezado: enc, otros: otros.slice(0, 10), m24633: n >= 24632 ? String(V[24631][0]) : '' };
  console.log(JSON.stringify(out)); return out;
}

const HOJA_KM = 'KM WEB';                            // ya no se crea ni se usa para escribir: la página manda todo a CONTROL 2026
/* ---------- Kilometraje del cliente ----------
   Todo queda en CONTROL 2026 (ninguna hoja aparte). El cliente envía placa + km desde «Ya he cambiado aquí» y en el bloque de su vehículo aparece una fila amarilla
   con «PENDIENTE KM 85.000 · 01/12/26» en la columna L (en el hueco libre de su propio bloque).
   Si escribes SÍ en esa celda, el kilometraje se agrega solo a la columna J (y la fecha a G y el próximo cambio a K). Si escribes NO, se borra.
   Si el vehículo no tenía celular en la hoja, el que el cliente escribe queda en la fila «CEL …»; el correo (opcional) queda en la fila de abajo. */
function registrarKm_(d) {
  if (d.web) return { ok: true };                        // campo trampa de bots
  const placa = normPlaca_(d.placa), kmF = !!d.kmFecha, km = parseInt(String(d.km || '').replace(/\D/g, ''), 10);   // kmF: odómetro dañado → control por fecha
  if (!RX_PLACA.test(placa)) return { ok: false, error: 'placa' };
  if (!kmF && (!km || km < 100 || km > 999999)) return { ok: false, error: 'km' };
  if (limite_()) return { ok: false, error: 'ocupado' };
  const cache = CacheService.getScriptCache(), key = 'km_' + placa, n = +(cache.get(key) || 0);
  if (n >= 5) return { ok: false, error: 'ocupado' };    // máximo 5 envíos por placa y por hora
  cache.put(key, String(n + 1), 3600);
  const lock = LockService.getScriptLock(); lock.waitLock(10000);
  try {
    let bl = bloque_(placa);
    if (!bl) return { ok: false, error: 'no_registrada' };
    const cel = String(d.celular || '').replace(/\D/g, ''), mail = String(d.correo || '').trim().toLowerCase();
    let celRes = '';
    if (/^3\d{9}$/.test(cel)) celRes = ponerCel_(placa, cel, '');                       // 'puesto' = faltaba y se registró; 'igual'; 'distinto' (no se toca)
    if (d.acepta && validarCorreo_(mail) && (celRes === 'puesto' || celRes === 'igual')) ponerCorreo_(placa, mail);
    bl = bloque_(placa);
    const hoy = Utilities.formatDate(new Date(), 'America/Bogota', 'dd/MM/yy'), marca = 'PENDIENTE KM ' + (kmF ? 'POR FECHA' : miles_(km)) + ' · ' + hoy;
    const fila = filaPendKm_(bl) || filaLibre_(bl), rg = bl.sh.getRange(fila, 2, 1, COL_WEB - 1);   // solo B..L
    if (!filaPendKm_(bl)) { rg.clearContent(); }
    rg.setBackground('#fff2cc'); bl.sh.getRange(fila, COL_WEB).setValue(marca);
    _COLA = null; _BLQ = {}; cache.remove('p_' + placa);
    marcarAviso_('km', placa, fila);                        // el panel del Excel lo ve en segundos y te lleva a la fila
    avisarDueno_('Nuevo kilometraje en la página: ' + placa, 'Placa: ' + placa + (kmF ? '\nControl POR FECHA: vino hoy ' + hoy : '\nKilometraje informado: ' + miles_(km) + ' km') + (celRes === 'puesto' ? '\nCelular que faltaba (ya quedó en la fila CEL): ' + cel : '') + '\n\nEn CONTROL 2026, columna L del bloque de esa placa dice «' + marca + '». Escribe SÍ en esa celda y el kilometraje se agrega solo.' + enlaceFila_(placa), botonesCorreo_(placa));
    return { ok: true, celular: celRes };
  } finally { lock.releaseLock(); }
}
function kmpDe_(placa) {                                  // igual que kmPendiente_ pero con los bloques ya leídos en esta consulta
  const B = bloquesV_(placa), b = B.length ? B[B.length - 1] : null; if (!b) return { ok: true, km: null };
  for (let i = b.V.length - 1; i >= 0; i--) {
    const m = /^PENDIENTE KM\s+([\d.]+|POR FECHA)\s*(?:·\s*(\d{2})\/(\d{2})\/(\d{2}))?/i.exec(String(b.V[i][COL_WEB - 1]).trim());
    if (m) return { ok: true, km: parseInt(m[1].replace(/\./g, ''), 10) || null, f: m[2] ? '20' + m[4] + '-' + m[3] + '-' + m[2] : '' };
  }
  return { ok: true, km: null };
}
function kmPendiente_(placaRaw) {                        // último km PENDIENTE de la placa (sin datos personales), leído de CONTROL 2026
  const placa = normPlaca_(placaRaw);
  if (!RX_PLACA.test(placa)) return { ok: false, error: 'placa' };
  if (limite_()) return { ok: false, error: 'ocupado' };
  const bl = bloque_(placa); if (!bl) return { ok: true, km: null };
  for (let i = bl.V.length - 1; i >= 0; i--) {
    const m = /^PENDIENTE KM\s+([\d.]+|POR FECHA)\s*(?:·\s*(\d{2})\/(\d{2})\/(\d{2}))?/i.exec(String(bl.V[i][COL_WEB - 1]).trim());
    if (m) return { ok: true, km: parseInt(m[1].replace(/\./g, ''), 10) || null, f: m[2] ? '20' + m[4] + '-' + m[3] + '-' + m[2] : '' };
  }
  return { ok: true, km: null };
}
function confirmarKm_(sh, r, viejo, nuevo) {             // el dueño escribió SÍ o NO en la celda «PENDIENTE KM …» (columna L). Devuelve true si era de este tipo
  if (!/^PENDIENTE KM/i.test(viejo)) return false;
  const rg = sh.getRange(r, 1, 1, COL_WEB);
  if (/^\s*NO\b/i.test(nuevo)) { rg.setBackground(null); sh.getRange(r, COL_WEB).clearContent(); toast_('Kilometraje descartado', 4); return true; }
  if (!/^\s*(S[IÍ]|SI|OK|YES|S)\s*$/i.test(nuevo)) { sh.getRange(r, COL_WEB).setValue(viejo); toast_('Escribe SÍ para agregar el kilometraje o NO para descartarlo', 6); return true; }
  const m = /^PENDIENTE KM\s+([\d.]+|POR FECHA)\s*(?:·\s*(\d{2}\/\d{2}\/\d{2}))?/i.exec(viejo), porF = !!(m && /POR FECHA/i.test(m[1])), kmN = m && !porF ? parseInt(m[1].replace(/\./g, ''), 10) : 0;
  if (!kmN && !porF) { sh.getRange(r, COL_WEB).setValue(viejo); toast_('No pude leer el kilometraje de esa celda', 6); return true; }
  const V = rg.getDisplayValues()[0]; let aceite = '';
  const ini = Math.max(2, r - 60), B = sh.getRange(ini, 1, r - ini + 1, 2).getDisplayValues();
  for (let i = B.length - 1; i >= 0; i--) { if (String(B[i][1]).trim() && !RX_MANO.test(B[i][1])) { aceite = String(B[i][1]).trim(); break; } const a = String(B[i][0]).trim(); if (a && !esCel_(a)) break; }
  const fJ = porF ? ((m[2] && parseFecha_(m[2])) || new Date()) : null;
  if (porF) sh.getRange(r, 10).setValue(fJ).setNumberFormat('dd/MM/yy'); else sh.getRange(r, 10).setValue(kmN);   // J = KM ACTUAL (o la fecha, si el control es por fecha)
  if (!String(V[6]).trim()) { const f = m && m[2] ? parseFecha_(m[2]) : new Date(); sh.getRange(r, 7).setValue(f || new Date()).setNumberFormat('dd/MM/yy'); }   // G = fecha en que el cliente lo informó
  const k = porF ? autoK_(Utilities.formatDate(fJ, 'America/Bogota', 'dd/MM/yy'), aceite) : autoK_(kmN, aceite);
  if (k !== '' && !String(V[10]).trim()) sh.getRange(r, 11).setValue(porF ? k : Number(k));   // K = próximo cambio según el último aceite del vehículo (se recalcula al escribir el aceite nuevo)
  let msg = '', promoE = false;
  if (!String(V[8]).trim() && !esMano_(V)) {                                             // I = TOTAL CAMBIOS: sigue la cuenta de la tarjeta y vuelve a 1 después del cambio de la promoción
    const cy = cicloHasta_(sh, r), lim = limiteBloque_(cy.tit, cy.Is), tot = siguienteTotal_(cy.ult, lim);
    sh.getRange(r, 9).setValue(tot);
    if (lim > 0 && tot === lim) { msg = ' · cambio n.º ' + tot + ': PROMOCIÓN 50 %'; promoE = !String(V[4]).trim(); }
    else msg = ' · cambio n.º ' + tot + (lim > 0 ? ' de ' + lim : '');
  }
  sh.getRange(r, COL_WEB).clearContent(); rg.setBackground(null);
  if (promoE) sh.getRange(r, 5).setValue(NOTA_PROMO).setBackground('#e06666').setFontColor('#ffffff').setFontWeight('bold');   // celda roja «PROMOCIÓN APLICADA», como en los registros de la página
  toast_((porF ? 'Visita agregada (control por fecha)' : 'Kilometraje agregado: ' + miles_(kmN) + ' km') + msg, 6);
  return true;
}

/* ---------- Archivar los vehículos que no han vuelto ----------
   Un vehículo se ARCHIVA (pasa a la pestaña "ARCHIVO 2021-2023" y sale de CONTROL 2026) cuando su ÚLTIMO cambio es anterior al 1/ene/2024
   y su placa no aparece en REGISTRO WEB ni en KM WEB. Nada se pierde: queda copiado en la pestaña de archivo.
   Primero corre simularArchivo() (solo cuenta); luego archivarInactivos(). Requiere el servicio "Google Sheets API" (Servicios +). */
const HOJA_ARCHIVO = 'ARCHIVO 2021-2023';
const CORTE_ARCHIVO = 20240101;                           // aaaammdd: se archivan los que su último cambio es ANTERIOR a esta fecha
const ANCHO_ARCHIVO = 12;                                 // columnas A..L
function bloquesControl_(sh) {
  const n = sh.getLastRow() - 1, V = sh.getRange(2, 1, n, 7).getDisplayValues(), bl = []; let cur = null;
  for (let i = 0; i < n; i++) {
    const a = String(V[i][0]).trim();
    if (a && !esCel_(a)) { cur = { ini: i + 2, fin: i + 2, titulo: a, placa: extraerPlaca_(a), ult: 0 }; bl.push(cur); }
    if (!cur) continue;
    cur.fin = i + 2;
    const f = fechaNum_(V[i][6]); if (f > cur.ult) cur.ult = f;
  }
  return bl;
}
function placasActivas_(ss) {                             // placas que ya usaron la página (REGISTRO WEB y KM WEB)
  const s = {};
  [HOJA_REGISTRO, HOJA_KM].forEach(h => {
    const sh = ss.getSheetByName(h);
    if (sh && sh.getLastRow() > 1) sh.getRange(2, 1, sh.getLastRow() - 1, 4).getValues().forEach(r => r.forEach(x => { const p = normPlaca_(x); if (RX_PLACA.test(p)) s[p] = 1; }));
  });
  return s;
}
function planArchivo_(ss) {
  const sh = ss.getSheetByName(HOJA_CONTROL), bl = bloquesControl_(sh), act = placasActivas_(ss), maxP = {};
  bl.forEach(b => { if (b.placa) maxP[b.placa] = Math.max(maxP[b.placa] || 0, b.ult); });
  const arch = bl.filter(b => { const u = b.placa ? maxP[b.placa] : b.ult; return b.ult && u >= 20190101 && u < CORTE_ARCHIVO && !(b.placa && act[b.placa]); });   // fechas anteriores a 2019 se tratan como error de digitación y no se archivan
  const runs = []; arch.forEach(b => { const u = runs[runs.length - 1]; if (u && u.fin + 1 === b.ini) u.fin = b.fin; else runs.push({ ini: b.ini, fin: b.fin }); });
  return { sh: sh, bl: bl, arch: arch, runs: runs };
}
function simularArchivo() {
  const ss = SpreadsheetApp.openById(SHEET_ID), p = planArchivo_(ss), porAnio = {}; let filas = 0;
  p.arch.forEach(b => { const y = Math.floor(b.ult / 10000); porAnio[y] = (porAnio[y] || 0) + 1; filas += b.fin - b.ini + 1; });
  const fuera = datosFuera_(p.sh), enArch = fuera.filter(c => p.runs.some(r => c.fila >= r.ini && c.fila <= r.fin));
  const out = { bloques: p.bl.length, archivar: p.arch.length, filas: filas, filasTotales: p.sh.getLastRow() - 1, porAnio: porAnio, tramos: p.runs.length,
    sinFechaOFechaRara: p.bl.filter(b => !b.ult || b.ult < 20190101).length, datosEnMasAllaDeL: fuera.length, enFilasAArchivar: enArch.length, ancho: anchoDatos_(fuera),
    cols: Object.keys(fuera.reduce((o, c) => { o[c.col] = 1; return o; }, {})).slice(0, 12), ejemplos: p.arch.filter((b, i) => i % Math.max(1, Math.floor(p.arch.length / 6)) === 0).slice(0, 6).map(b => b.ini + '-' + b.fin + ' ' + b.titulo.slice(0, 30) + ' ult ' + b.ult) };
  console.log(JSON.stringify(out)); return out;
}
function datosFuera_(sh) {                                // celdas con datos en la columna M o más allá: [{fila, col}]
  const lc = sh.getLastColumn(); if (lc < 13) return [];
  return sh.getRange(1, 13, sh.getLastRow(), lc - 12).createTextFinder('.').useRegularExpression(true).findAll().map(r => ({ fila: r.getRow(), col: r.getColumn() }));
}
function anchoDatos_(fuera) { return Math.max(ANCHO_ARCHIVO, fuera.reduce((m, c) => Math.max(m, c.col), 0)); }
function archivarInactivos() {
  const ss = SpreadsheetApp.openById(SHEET_ID), p = planArchivo_(ss);
  if (!p.arch.length) { console.log('Nada que archivar'); return; }
  if (typeof Sheets === 'undefined') { console.log('FALTA activar el servicio Google Sheets API en Servicios (+)'); return; }
  const W = anchoDatos_(datosFuera_(p.sh)), n = p.sh.getLastRow() - 1, V = p.sh.getRange(2, 1, n, W).getValues();
  const filas = []; p.arch.forEach(b => { for (let r = b.ini; r <= b.fin; r++) filas.push(V[r - 2]); });
  let ar = ss.getSheetByName(HOJA_ARCHIVO);
  if (!ar) { ar = ss.insertSheet(HOJA_ARCHIVO); ar.getRange(1, 1, 1, W).setValues(p.sh.getRange(1, 1, 1, W).getValues()).setFontWeight('bold'); ar.setFrozenRows(1); }
  const ini = Math.max(2, ar.getLastRow() + 1);
  for (let k = 0; k < filas.length; k += 4000) ar.getRange(ini + k, 1, Math.min(4000, filas.length - k), W).setValues(filas.slice(k, k + 4000));
  ar.getRange(ini, 7, filas.length, 1).setNumberFormat('dd/MM/yyyy'); ar.getRange(ini, 8, filas.length, 1).setNumberFormat('$#,##0');
  SpreadsheetApp.flush();
  if (ar.getLastRow() < ini + filas.length - 1) { console.log('El archivo no quedó completo; NO se borró nada'); return; }
  const id = p.sh.getSheetId(), reqs = p.runs.slice().reverse().map(r => ({ deleteDimension: { range: { sheetId: id, dimension: 'ROWS', startIndex: r.ini - 1, endIndex: r.fin } } }));
  for (let k = 0; k < reqs.length; k += 300) Sheets.Spreadsheets.batchUpdate({ requests: reqs.slice(k, k + 300) }, ss.getId());
  console.log(JSON.stringify({ vehiculos: p.arch.length, filasArchivadas: filas.length, controlAntes: n, controlAhora: p.sh.getLastRow() - 1, archivoFilas: ar.getLastRow() - 1 }));
}
function muestraFechas() {                                // solo para revisar: filas donde J (KM ACTUAL) es una fecha
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), n = sh.getLastRow() - 1, V = sh.getRange(2, 1, n, COLUMNAS).getDisplayValues(), out = [];
  for (let i = 0; i < n && out.length < 30; i++) { const j = String(V[i][9]).trim(); if (j && !esKm_(j) && out.length < 30 && (esFecha_(j) || /^\d+[-\/]/.test(j))) out.push((i + 2) + ' | ' + V[i][1].slice(0, 22) + ' | J ' + j + ' | K ' + V[i][10] + ' | G ' + V[i][6]); }
  console.log(out.join('\n'));
}

/* ---------- Citas (calendario de la página) ----------
   Pestaña CITAS: una fila por cita. Los clientes quedan PENDIENTE hasta que el taller las confirme (cambia ESTADO a CONFIRMADA o CANCELADA).
   La página solo recibe fecha, hora y duración de las citas ocupadas (nunca nombres ni celulares).  */
const HOJA_CITAS = 'CITAS';
const ENC_CITAS = ['FECHA REGISTRO', 'FECHA', 'HORA', 'DURACIÓN (min)', 'FIN', 'NOMBRE', 'CELULAR', 'PLACA', 'SERVICIO', 'DETALLE', 'ESTADO'];
const CUPOS_CITA = 2;                                    // vehículos que se atienden a la vez (igual que CUPOS en js/agenda.js)
const DIAS_MAX_CITA = 60;                                // hasta cuántos días adelante se acepta una cita
const ANTELACION_MIN = 30;                               // minutos mínimos de anticipación (la página pide 60; aquí se deja holgura)
const MAX_CITAS_POR_CEL = 3;                             // citas pendientes a futuro por celular
const HORARIO_SEMANA = [8 * 60, 17 * 60 + 30], HORARIO_MIERCOLES = [8 * 60, 17 * 60 + 30], HORARIO_FESTIVO = [9 * 60, 12 * 60 + 30];   // igual al Perfil de Google y a js/horario.js (4-dic-2026)
function hojaCitas_(crear) {
  const ss = SpreadsheetApp.openById(SHEET_ID); let sh = ss.getSheetByName(HOJA_CITAS);
  if (!sh && crear) {
    sh = ss.insertSheet(HOJA_CITAS); sh.getRange(1, 1, 1, ENC_CITAS.length).setValues([ENC_CITAS]).setFontWeight('bold'); sh.setFrozenRows(1);
    sh.getRange(2, 2, 2000, 3).setNumberFormat('@'); sh.getRange(2, 5, 2000, 1).setNumberFormat('@'); sh.getRange(2, 7, 2000, 1).setNumberFormat('@');   // fecha, hora, duración, fin y celular como texto
  }
  return sh;
}
function festivosCO_(y) {                                // mismos festivos que js/horario.js (ley Emiliani + Semana Santa)
  const P = pascuaUTC_(y), K = d => Utilities.formatDate(d, 'UTC', 'yyyy-MM-dd'), U = (m, d) => new Date(Date.UTC(y, m - 1, d)), S = (d, n) => new Date(d.getTime() + n * 864e5);
  const lun = d => { const w = d.getUTCDay(); return w === 1 ? d : S(d, (8 - w) % 7); }, s = {};
  [[1, 1], [5, 1], [7, 20], [8, 7], [12, 8], [12, 25]].forEach(x => s[K(U(x[0], x[1]))] = 1);
  [[1, 6], [3, 19], [6, 29], [8, 15], [10, 12], [11, 1], [11, 11]].forEach(x => s[K(lun(U(x[0], x[1])))] = 1);
  s[K(S(P, -3))] = 1; s[K(S(P, -2))] = 1; [43, 64, 71].forEach(n => s[K(S(P, n))] = 1);
  return s;
}
function pascuaUTC_(y) {
  const a = y % 19, b = Math.floor(y / 100), c = y % 100, d = Math.floor(b / 4), e = b % 4, f = Math.floor((b + 8) / 25), g = Math.floor((b - f + 1) / 3), h = (19 * a + b - d - g + 15) % 30, i = Math.floor(c / 4), k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7, m = Math.floor((a + 11 * h + 22 * l) / 451), mes = Math.floor((h + l - 7 * m + 114) / 31), dia = ((h + l - 7 * m + 114) % 31) + 1;
  return new Date(Date.UTC(y, mes - 1, dia));
}
function horarioDia_(iso) {                              // [apertura, cierre] en minutos del día de esa fecha
  const p = iso.split('-').map(Number), d = new Date(Date.UTC(p[0], p[1] - 1, p[2]));
  return d.getUTCDay() === 0 || festivosCO_(p[0])[iso] ? HORARIO_FESTIVO : d.getUTCDay() === 3 ? HORARIO_MIERCOLES : HORARIO_SEMANA;
}
function minDe_(hhmm) { const m = /^(\d{1,2}):(\d{2})$/.exec(String(hhmm || '').trim()); return m && +m[1] < 24 && +m[2] < 60 ? +m[1] * 60 + +m[2] : null; }
function hmDe_(min) { return ('0' + Math.floor(min / 60)).slice(-2) + ':' + ('0' + min % 60).slice(-2); }
function citasOcupadas_(desde, hasta) {                  // [{f, h, d}] sin datos personales
  const sh = hojaCitas_(false); if (!sh || sh.getLastRow() < 2) return [];
  const V = sh.getRange(2, 1, sh.getLastRow() - 1, ENC_CITAS.length).getDisplayValues(), out = [];
  V.forEach(r => { const f = String(r[1]).trim(), est = String(r[10]).trim().toUpperCase(); if (est === 'CANCELADA' || f < desde || f > hasta || minDe_(r[2]) == null) return; out.push({ f: f, h: String(r[2]).trim(), d: +r[3] || 30 }); });
  return out;
}
function citas_(desde, hasta) {
  if (limite_()) return { ok: false, error: 'ocupado' };
  const rx = /^\d{4}-\d{2}-\d{2}$/; if (!rx.test(desde) || !rx.test(hasta) || hasta < desde) return { ok: false, error: 'fecha' };
  return { ok: true, citas: citasOcupadas_(desde, hasta) };
}
// Valida y guarda una cita: cupos por horario, antelación mínima, máximo de citas por celular y horario del día (festivos incluidos).
function agendar_(d) {
  if (d.web) return { ok: true };                        // campo trampa
  if (limite_()) return { ok: false, error: 'ocupado' };
  const fecha = String(d.fecha || '').trim(), ini = minDe_(d.hora), dur = Math.round(+d.dur || 0), cel = String(d.celular || '').replace(/\D/g, ''), nombre = String(d.nombre || '').trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(fecha) || ini == null) return { ok: false, error: 'fecha' };
  if (!(dur >= 10 && dur <= 120) || ini % 5) return { ok: false, error: 'duracion' };
  if (nombre.length < 3) return { ok: false, error: 'nombre' };
  if (!/^3\d{9}$/.test(cel)) return { ok: false, error: 'celular' };
  const ahora = new Date(), hoy = Utilities.formatDate(ahora, 'America/Bogota', 'yyyy-MM-dd'), minAhora = +Utilities.formatDate(ahora, 'America/Bogota', 'H') * 60 + +Utilities.formatDate(ahora, 'America/Bogota', 'm');
  const limite = Utilities.formatDate(new Date(ahora.getTime() + DIAS_MAX_CITA * 864e5), 'America/Bogota', 'yyyy-MM-dd');
  if (fecha < hoy || fecha > limite || (fecha === hoy && ini < minAhora + ANTELACION_MIN)) return { ok: false, error: 'fecha' };
  const hr = horarioDia_(fecha); if (ini < hr[0] || ini + dur > hr[1]) return { ok: false, error: 'fuera_horario' };
  const placa = normPlaca_(d.placa), lock = LockService.getScriptLock();
  try { lock.waitLock(20000); } catch (e) { return { ok: false, error: 'ocupado' }; }
  try {
    const sh = hojaCitas_(true), n = sh.getLastRow() - 1, V = n > 0 ? sh.getRange(2, 1, n, ENC_CITAS.length).getDisplayValues() : [];
    let solapan = 0, delCel = 0, repetida = false;
    V.forEach(r => {
      if (String(r[10]).trim().toUpperCase() === 'CANCELADA') return;
      const f = String(r[1]).trim(), a = minDe_(r[2]), du = +r[3] || 30, mismoCel = String(r[6]).replace(/\D/g, '') === cel;
      if (f >= hoy && mismoCel) delCel++;
      if (f !== fecha || a == null) return;
      if (ini < a + du && ini + dur > a) { solapan++; if (mismoCel && a === ini) repetida = true; }
    });
    if (repetida) return { ok: true, repetida: true };   // el mismo cliente tocó dos veces: no se duplica
    if (delCel >= MAX_CITAS_POR_CEL) return { ok: false, error: 'demasiadas' };
    if (solapan >= CUPOS_CITA) return { ok: false, error: 'horario_ocupado' };
    sh.appendRow([Utilities.formatDate(ahora, 'America/Bogota', 'yyyy-MM-dd HH:mm'), fecha, hmDe_(ini), String(dur), hmDe_(ini + dur), safe_(nombre, 60), cel, RX_PLACA.test(placa) ? placa : '', safe_(d.servicio, 80), safe_(d.detalle, 300), 'PENDIENTE']);
    const fila = sh.getLastRow(); sh.getRange(fila, 2, 1, 4).setNumberFormat('@'); sh.getRange(fila, 7).setNumberFormat('@');
  } finally { lock.releaseLock(); }
  try { avisarDueno_('Nueva cita en la página: ' + fecha + ' ' + hmDe_(ini), 'Cliente: ' + nombre + '\nCelular: ' + cel + (placa ? '\nPlaca: ' + placa : '') + '\nServicio: ' + String(d.servicio || '') + '\nDía y hora: ' + fecha + ' ' + hmDe_(ini) + ' a ' + hmDe_(ini + dur) + '\n\nConfírmala en la pestaña CITAS (columna ESTADO).'); } catch (e) { console.error(e); }
  return { ok: true };
}
function probarCitas() {                                 // ejecútala a mano: crea la pestaña CITAS y prueba una cita falsa (se borra sola)
  const sh = hojaCitas_(true), mañana = Utilities.formatDate(new Date(Date.now() + 2 * 864e5), 'America/Bogota', 'yyyy-MM-dd');
  console.log('horario ' + mañana + ': ' + JSON.stringify(horarioDia_(mañana)));
  const r = agendar_({ fecha: mañana, hora: '10:00', dur: 30, nombre: 'PRUEBA JRG', celular: '3000000000', servicio: 'prueba', detalle: 'prueba', web: '' });
  console.log('agendar: ' + JSON.stringify(r) + ' | ocupadas: ' + JSON.stringify(citasOcupadas_(mañana, mañana)));
  for (let i = sh.getLastRow(); i >= 2; i--) if (String(sh.getRange(i, 6).getValue()) === 'PRUEBA JRG') sh.deleteRow(i);
  console.log('prueba borrada; filas: ' + sh.getLastRow());
}

/* ---------- CORRECCIÓN de K ya escritos (una sola vez, o cuando cambies las reglas) ----------
   1) Semisintético con K = J + 6.000 (regla anterior)  ->  J + 7.000   (todas las filas de CONTROL 2026 y de REGISTRO WEB).
   2) Filas RECIENTES (FECHA desde 01/07/2026) con K claramente mal digitado (K menor o igual al km, a más de 15.000 km, o no en miles redondos ni en un K redondo)  ->  se pone el valor de la regla.
   Los K en miles redondos distintos de la regla (+5.000, +8.000...) y los K por fecha se RESPETAN: son decisión del taller.
   Antes de escribir guarda el valor anterior en la pestaña "RESPALDO K" (fila, J, aceite, K anterior, K nuevo, motivo).
   simularCorreccionK() solo cuenta y muestra ejemplos; corregirProximoK() escribe. */
const K_RECIENTE_DESDE = 20260701;
function numK_(s) { return parseInt(String(s == null ? '' : s).replace(/\D/g, ''), 10); }
function primeraFechaK_(t) { const m = String(t == null ? '' : t).match(/\d{1,2}[\/.-]\d{1,2}[\/.-]\d{2,4}/); return m ? fechaNum_(m[0]) : 0; }
function simularCorreccionK() { return corregirK_(true); }
function corregirProximoK() { return corregirK_(false); }
function corregirK_(simular) {
  const ss = SpreadsheetApp.openById(SHEET_ID), sh = ss.getSheetByName(HOJA_CONTROL), n = sh.getLastRow() - 1;
  const V = sh.getRange(2, 1, n, COLUMNAS).getDisplayValues(); let aceite = ''; const K = {}, resp = [], out = { semi7000: 0, recientes: 0, registro: 0, dejados: 0, ejemplos: [] };
  for (let i = 0; i < n; i++) {
    const r = V[i], a = String(r[0]).trim(); if (a && !esCel_(a)) aceite = '';
    if (String(r[1]).trim()) aceite = String(r[1]).trim();
    const j = String(r[9]).trim(), k = String(r[10]).trim(); if (!j || !k) continue;
    const esp = autoK_(j, aceite); if (!esp || mismoK_(esp, k)) continue;
    let motivo = '';
    if (esKm_(j) && esKm_(k) && tipoAceite_(aceite) === 'semi' && numK_(k) - numK_(j) === 6000) { motivo = 'semi +6.000 -> +7.000'; out.semi7000++; }
    else if (fechaNum_(r[6]) >= K_RECIENTE_DESDE) {
      if (esKm_(j) && esKm_(k)) {                          // solo se corrigen los K que son claramente un error de digitación: menores o iguales al km, de más de 15.000 km, o que no son miles redondos ni caen en un K redondo (4.998, 9.105...)
        const d = numK_(k) - numK_(j);
        if (d <= 0 || d > 15000 || (d % 1000 !== 0 && numK_(k) % 1000 !== 0)) { motivo = 'K con error de digitación'; out.recientes++; } else out.dejados++;   // +5.000, +8.000, etc. redondos se respetan: es la costumbre del taller para ese vehículo
      } else out.dejados++;                                  // K por fecha distinta a la regla (3 a 12 meses): se respeta
    }
    if (!motivo) continue;
    K[i] = esKm_(j) ? Number(esp) : esp; resp.push([i + 2, j, aceite, k, esp, motivo]);
    if (out.ejemplos.length < 14 && resp.length % 12 === 1) out.ejemplos.push((i + 2) + ': J=' + j + ' | ' + aceite + ' | K ' + k + ' -> ' + esp + ' | ' + motivo);
  }
  const rg = ss.getSheetByName(HOJA_REGISTRO); let vr = null;
  if (rg && rg.getLastRow() >= 2) {
    const F = rg.getRange(2, 1, rg.getLastRow() - 1, ENC.length).getValues(); let cambios = 0;
    vr = F.map((v, x) => { const cur = v[C.prox - 1], km = v[C.km - 1];
      if (esKm_(km) && esKm_(cur) && tipoAceite_(v[C.aceite - 1]) === 'semi' && numK_(cur) - numK_(km) === 6000) { cambios++; resp.push(['REGISTRO ' + (x + 2), km, v[C.aceite - 1], cur, numK_(km) + 7000, 'semi +6.000 -> +7.000']); return [numK_(km) + 7000]; }
      return [cur]; });
    out.registro = cambios; if (!cambios) vr = null;
  }
  if (!simular && resp.length) {
    let hr = ss.getSheetByName('RESPALDO K'); if (!hr) hr = ss.insertSheet('RESPALDO K');
    const base = hr.getLastRow();
    if (!base) { hr.getRange(1, 1, 1, 7).setValues([['FECHA', 'FILA', 'KM ACTUAL (J)', 'ACEITE', 'K ANTERIOR', 'K NUEVO', 'MOTIVO']]); hr.setFrozenRows(1); }
    const hoy = Utilities.formatDate(new Date(), 'America/Bogota', 'dd/MM/yyyy HH:mm');
    hr.getRange((base || 1) + 1, 1, resp.length, 7).setValues(resp.map(x => [hoy, String(x[0]), String(x[1]), x[2], String(x[3]), String(x[4]), x[5]]));
    if (Object.keys(K).length) colMezcla_(sh, 11, n, K);
    if (vr) rg.getRange(2, C.prox, vr.length, 1).setValues(vr);
  }
  out.total = resp.length; console.log(JSON.stringify(out)); return out;
}

/* ---------- Ordenar los cambios de cada vehículo por fecha (4-dic-2026) ----------
   En CONTROL 2026 cada fila con FECHA (G) es un cambio; B..L de esa fila son los datos de ese cambio (aceite, filtros,
   cantidad, fecha, valor, total, km, próximo, marca web). La columna A (vehículo / CEL / CORREO) NO se mueve.
   Dentro de cada vehículo, las filas con fecha se reordenan de la más vieja a la más nueva copiando B..L completas
   (valores, colores y notas: la celda roja «PROMOCIÓN APLICADA» viaja con su cambio). El TOTAL CAMBIOS (I) que escribió
   el dueño viaja con su fila (no se recalcula). Como el aceite (B) vacío significa «el mismo de arriba», si al ordenar
   una fila quedara heredando otro aceite, se le escribe el que tenía.
   No toca: vehículos con algo PENDIENTE de la página (columna L), con una fecha que no se entiende, ni filas sin fecha.
   simularOrdenCambios() solo cuenta; ordenarCambios() hace primero una copia de la hoja («RESPALDO ORDEN …») y luego ordena
   (si se acaba el tiempo de Google, se vuelve a ejecutar y sigue donde iba). */
function simularOrdenCambios() { return ordenCambios_(true); }
function ordenarCambios() { return ordenCambios_(false); }
function ordenCambios_(simular) {
  const ss = SpreadsheetApp.openById(SHEET_ID), sh = ss.getSheetByName(HOJA_CONTROL), t0 = Date.now();
  const n = sh.getLastRow() - 1, D = sh.getRange(2, 1, n, COL_WEB).getDisplayValues();
  const P = PropertiesService.getScriptProperties(), desde = simular ? 0 : Number(P.getProperty('ORDEN_DESDE') || 0);
  if (!simular && !desde) {                                   // respaldo completo antes de mover nada
    const nombre = 'RESPALDO ORDEN ' + Utilities.formatDate(new Date(), 'America/Bogota', 'yyyy-MM-dd HH.mm');
    sh.copyTo(ss).setName(nombre); ss.setActiveSheet(sh);
  }
  const bloques = []; let cur = null;
  for (let i = 0; i < n; i++) { const a = String(D[i][0]).trim(); if (a && !esCel_(a)) { cur = { i0: i, i1: i }; bloques.push(cur); } else if (cur) cur.i1 = i; }
  let revisados = 0, ordenados = 0, saltados = 0, filasMov = 0, aceites = 0; const ej = [];
  let tmp = null;
  for (let b = 0; b < bloques.length; b++) {
    const bl = bloques[b], fila0 = bl.i0 + 2;                 // fila real de la hoja
    if (!simular && fila0 < desde) continue;
    if (!simular && Date.now() - t0 > 300000) { P.setProperty('ORDEN_DESDE', String(fila0)); console.log('Se acabó el tiempo: vuelve a ejecutar ordenarCambios() para seguir desde la fila ' + fila0); return { sigue: fila0, ordenados: ordenados }; }
    revisados++;
    const filas = []; for (let i = bl.i0; i <= bl.i1; i++) filas.push(i);
    if (filas.some(i => /PENDIENTE/i.test(String(D[i][COL_WEB - 1])))) { saltados++; continue; }
    const conF = filas.filter(i => String(D[i][6]).trim() !== '');
    const nums = conF.map(i => fechaNum_(D[i][6]));
    if (nums.some(x => !x)) { saltados++; continue; }
    let ok = true; for (let k = 1; k < nums.length; k++) if (nums[k] < nums[k - 1]) { ok = false; break; }
    if (ok) continue;
    const orden = conF.map((i, k) => ({ i: i, f: nums[k], k: k })).sort((x, y) => x.f - y.f || x.k - y.k).map(o => o.i);
    // aceite efectivo de cada fila con fecha ANTES de mover (B vacío = el de arriba)
    const efect = {}; let ac = '';
    for (const i of filas) { const bb = String(D[i][1]).trim(); if (bb) ac = bb; efect[i] = ac; }
    ordenados++; if (ej.length < 10) ej.push((fila0) + ' ' + String(D[bl.i0][0]).trim() + ': ' + conF.map(i => D[i][6]).join(' ') + ' → ' + orden.map(i => D[i][6]).join(' '));
    // aceite que quedaría heredando cada destino DESPUÉS de mover, para ver dónde hay que escribirlo
    const nuevoB = {}; filas.forEach(i => nuevoB[i] = String(D[i][1]).trim());
    conF.forEach((dst, k) => { nuevoB[dst] = String(D[orden[k]][1]).trim(); });
    const escribirB = {}; ac = '';
    for (const i of filas) {
      const k = conF.indexOf(i); let b2 = nuevoB[i];
      if (k >= 0 && !b2) { const quiere = efect[orden[k]]; if (quiere && quiere !== ac) { b2 = quiere; escribirB[i] = quiere; aceites++; } }
      if (b2) ac = b2;
    }
    conF.forEach((dst, k) => { if (orden[k] !== dst) filasMov++; });
    if (simular) continue;
    if (!tmp) { tmp = ss.getSheetByName('TMP ORDEN') || ss.insertSheet('TMP ORDEN'); tmp.hideSheet(); }
    const nfil = bl.i1 - bl.i0 + 1;
    tmp.clear(); sh.getRange(fila0, 2, nfil, 11).copyTo(tmp.getRange(1, 1));            // B..L del vehículo, con formato
    conF.forEach((dst, k) => { const src = orden[k]; if (src !== dst) tmp.getRange(src - bl.i0 + 1, 1, 1, 11).copyTo(sh.getRange(dst + 2, 2, 1, 11)); });
    Object.keys(escribirB).forEach(i => sh.getRange(+i + 2, 2).setValue(escribirB[i]));
  }
  if (!simular) { P.deleteProperty('ORDEN_DESDE'); if (tmp) ss.deleteSheet(tmp); _BLQ = {}; _COLA = null; }
  const res = { simular: simular, vehiculos: bloques.length, revisados: revisados, desordenados: ordenados, filasMovidas: filasMov, aceitesEscritos: aceites, saltados: saltados, ejemplos: ej };
  console.log(JSON.stringify(res, null, 1));
  return res;
}

/* ---------- Organizar CONTROL 2026: cambios en orden y SIN saltos (9-dic-2026, orden del dueño) ----------
   Igual que ordenarCambios() (ordena por fecha las filas con fecha, columnas B..L, la A no se mueve), y además junta los
   cambios: si entre dos cambios del mismo vehículo quedó una fila vacía (B..L sin nada), los de abajo suben para que queden
   seguidos, empezando en la fila donde estaba el primer cambio del vehículo. Las filas sin fecha que tienen algo (p. ej. un
   filtro escrito en dos renglones) no se ordenan: suben con su posición. Si un vehículo tiene filas sin fecha, solo se juntan
   los saltos (no se ordena por fecha). No toca vehículos con algo PENDIENTE de la página.
   No se juntan saltos de 3 o más filas ni los que separan una etapa nueva (aceite escrito y TOTAL = 1), y no se toca un vehículo con dos filas «CEL …».
   simularOrganizar() solo cuenta; organizarControl() hace primero una copia («RESPALDO ORGANIZAR …») y sigue donde iba
   si se acaba el tiempo de Google (volver a ejecutarla hasta que diga «listo»). */
function simularOrganizar() { return organizar_(true); }
function organizarControl() { return organizar_(false); }
function organizar_(simular) {
  const ss = SpreadsheetApp.openById(SHEET_ID), sh = ss.getSheetByName(HOJA_CONTROL), t0 = Date.now();
  const n = sh.getLastRow() - 1, D = sh.getRange(2, 1, n, COL_WEB).getDisplayValues();
  const P = PropertiesService.getScriptProperties(), desde = simular ? 0 : Number(P.getProperty('ORGANIZAR_DESDE') || 0);
  if (!simular && !desde) { sh.copyTo(ss).setName('RESPALDO ORGANIZAR ' + Utilities.formatDate(new Date(), 'America/Bogota', 'yyyy-MM-dd HH.mm')); ss.setActiveSheet(sh); }
  const bloques = []; let cur = null;
  for (let i = 0; i < n; i++) { const a = String(D[i][0]).trim(); if (a && !esCel_(a)) { cur = { i0: i, i1: i }; bloques.push(cur); } else if (cur) cur.i1 = i; }
  const tiene = i => D[i].slice(1).some(x => String(x).trim() !== '');
  let tocados = 0, saltos = 0, ordenados = 0, filasMov = 0, saltados = 0, tmp = null; const ej = [];
  for (const bl of bloques) {
    const fila0 = bl.i0 + 2;
    if (!simular && fila0 < desde) continue;
    if (!simular && Date.now() - t0 > 300000) { P.setProperty('ORGANIZAR_DESDE', String(fila0)); console.log('Falta: vuelve a ejecutar organizarControl() (sigue en la fila ' + fila0 + ')'); return { sigue: fila0, tocados: tocados }; }
    const filas = []; for (let i = bl.i0; i <= bl.i1; i++) filas.push(i);
    if (filas.some(i => /PENDIENTE/i.test(String(D[i][COL_WEB - 1])))) { saltados++; continue; }
    if (!extraerPlaca_(String(D[bl.i0][0]).trim()) || filas.filter(i => esCel_(String(D[i][0]).trim())).length > 1) { saltados++; continue; }   // sin placa (notas) o dos filas «CEL …» (parecen dos vehículos): no se toca   // dos filas «CEL …»: parecen dos vehículos juntos, no se toca
    const dat = filas.filter(tiene); if (dat.length < 2) continue;
    // Grupos: un salto de 3 o más filas, o un cambio que vuelve a empezar (aceite escrito y TOTAL = 1) después de un salto, separa
    // etapas que el dueño dejó aparte a propósito; esos saltos se respetan. Dentro de cada grupo se junta y se ordena por fecha.
    const grupos = [[dat[0]]];
    for (let k = 1; k < dat.length; k++) {
      const gap = dat[k] - dat[k - 1] - 1, nueva = String(D[dat[k]][1]).trim() !== '' && String(D[dat[k]][8]).trim() === '1';
      if (gap >= 3 || (gap > 0 && nueva)) grupos.push([dat[k]]); else grupos[grupos.length - 1].push(dat[k]);
    }
    const seq = [], dst = [];
    let ord = false, hueco = false;
    for (const g of grupos) {
      let gs = g.slice(); const nums = g.map(i => fechaNum_(D[i][6]));
      if (nums.every(x => x)) gs = g.map((i, k) => ({ i: i, f: nums[k], k: k })).sort((x, y) => x.f - y.f || x.k - y.k).map(o => o.i);
      if (gs.some((i, k) => i !== g[k])) ord = true;
      if (g[g.length - 1] - g[0] + 1 !== g.length) hueco = true;
      gs.forEach((src, k) => { seq.push(src); dst.push(g[0] + k); });
    }
    if (!ord && !hueco) continue;
    tocados++; if (ord) ordenados++; if (hueco) saltos++;
    // aceite: B vacío = «el mismo de arriba». Si al mover una fila cambiara lo que hereda, se le escribe el suyo
    const efect = {}; let ac = ''; for (const i of filas) { const b = String(D[i][1]).trim(); if (b) ac = b; efect[i] = ac; }
    const escribirB = {}, nuevoB = {}; filas.forEach(i => { nuevoB[i] = String(D[i][1]).trim(); });
    dat.forEach(i => { nuevoB[i] = ''; }); seq.forEach((src, k) => { nuevoB[dst[k]] = String(D[src][1]).trim(); });
    const efSrc = {}; seq.forEach((src, k) => { efSrc[dst[k]] = efect[src]; });
    ac = ''; for (const i of filas) { let b = nuevoB[i]; if (!b && efSrc[i] && efSrc[i] !== ac) { b = efSrc[i]; escribirB[i] = b; } if (b) ac = b; }
    seq.forEach((src, k) => { if (src !== dst[k]) filasMov++; });
    if (ej.length < 12) ej.push(fila0 + ' ' + String(D[bl.i0][0]).trim() + (ord ? ' [orden]' : '') + (hueco ? ' [saltos]' : ''));
    if (simular) continue;
    if (!tmp) { tmp = ss.getSheetByName('TMP ORGANIZAR') || ss.insertSheet('TMP ORGANIZAR'); tmp.hideSheet(); }
    const nfil = bl.i1 - bl.i0 + 1;
    tmp.clear(); sh.getRange(fila0, 2, nfil, COL_WEB - 1).copyTo(tmp.getRange(1, 1));   // B..L del vehículo, con formato
    seq.forEach((src, k) => { if (src !== dst[k]) tmp.getRange(src - bl.i0 + 1, 1, 1, COL_WEB - 1).copyTo(sh.getRange(dst[k] + 2, 2, 1, COL_WEB - 1)); });
    const ocup = new Set(dst);                                 // filas que quedan vacías después de juntar
    for (const i of dat) if (!ocup.has(i)) { const r = sh.getRange(i + 2, 2, 1, COL_WEB - 1); r.clearContent(); r.setBackground(null); r.setFontColor(null); r.setFontWeight(null); r.clearNote(); }
    Object.keys(escribirB).forEach(i => sh.getRange(+i + 2, 2).setValue(escribirB[i]));
  }
  if (!simular) { P.deleteProperty('ORGANIZAR_DESDE'); if (tmp) ss.deleteSheet(tmp); _BLQ = {}; _COLA = null; }
  const res = { simular: simular, listo: true, vehiculos: bloques.length, tocados: tocados, conSaltos: saltos, desordenados: ordenados, filasMovidas: filasMov, saltadosPorPendiente: saltados, ejemplos: ej };
  console.log(JSON.stringify(res, null, 1)); return res;
}

/* ---------- Promoción en el 6.º cambio de camiones y camionetas (9-dic-2026) ----------
   Antes de la versión 31 algunos camiones (p. ej. «JMC CHR») no se reconocían y la hoja les ponía la promoción en el 6.º cambio.
   simularPromoCamiones() lista los casos (fila con TOTAL CAMBIOS = 6 y «PROMOCIÓN APLICADA» en un vehículo que es camión o
   camioneta y que nunca ha llegado a 7); corregirPromoCamiones() quita la marca roja y devuelve el valor completo (H × 2),
   solo en los cambios desde el 1-dic-2026 (cuando la hoja empezó a poner la mitad sola). */
function simularPromoCamiones() { return promoCamiones_(true); }
function corregirPromoCamiones() { return promoCamiones_(false); }
function promoCamiones_(simular) {
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), n = sh.getLastRow() - 1, D = sh.getRange(2, 1, n, COL_WEB).getDisplayValues();
  const H = sh.getRange(2, 8, n, 1).getValues(), out = [];
  let tit = '', Is = [];
  const casos = [];
  for (let i = 0; i < n; i++) {
    const a = String(D[i][0]).trim(); if (a && !esCel_(a)) { tit = a; Is = []; }
    const iv = String(D[i][8]).trim(); if (RX_TOTAL.test(iv)) Is.push(+iv);
    if (iv === '6' && RX_PROMO_E_.test(String(D[i][4])) && RX_CAMIONETA.test(tit) && !RX_MOTO_T.test(tit)) casos.push({ i: i, tit: tit, f: D[i][6], h: H[i][0], e: String(D[i][4]) });
  }
  // solo los que no tienen un 7 en su historial (si el vehículo ya va por 7, el dueño lo lleva a 7 y esto no aplica)
  for (const c of casos) {
    let j = c.i, siete = false; for (let k = c.i; k >= 0; k--) { const a = String(D[k][0]).trim(); if (String(D[k][8]).trim() === '7') siete = true; if (a && !esCel_(a)) break; }
    for (let k = c.i + 1; k < n; k++) { const a = String(D[k][0]).trim(); if (a && !esCel_(a)) break; if (String(D[k][8]).trim() === '7') siete = true; }
    if (siete) continue;
    const f = fechaNum_(c.f), reciente = f >= 20261201;
    out.push((c.i + 2) + ' ' + c.tit + ' · ' + c.f + ' · valor ' + c.h + (reciente ? '' : ' (anterior al 1-dic: no se toca)'));
    if (simular || !reciente) continue;
    const e = c.e.replace(/\s*·?\s*PROMOCI[ÓO]N APLICADA/i, '').trim();
    sh.getRange(c.i + 2, 5).setValue(e).setBackground(null).setFontColor(null).setFontWeight(null);
    if (typeof c.h === 'number' && c.h > 0) sh.getRange(c.i + 2, 8).setValue(c.h * 2);
    const l = sh.getRange(c.i + 2, COL_WEB), lv = String(l.getDisplayValue()); if (/PROMO 50/i.test(lv)) l.setValue(lv.replace(/\s*·\s*PROMO 50 %/i, ''));
  }
  console.log(JSON.stringify(out, null, 1)); return out;
}
const RX_PROMO_E_ = /PROMOCI[ÓO]N APLICADA/i;

/* ---------- Placas con guion (5-dic-2026) ----------
   La página manda la placa sin guion (ABC123) y desde la versión 30 el registro la escribe con guion (ABC-123), como el resto del Excel.
   ponerGuionPlacas() corrige una sola vez los vehículos que ya estaban sin guion: solo cambia la placa cuando es la ÚLTIMA palabra del nombre
   del vehículo (columna A de CONTROL 2026), escrita pegada (ABC123 / ABC12D). simularGuionPlacas() solo cuenta y muestra ejemplos. */
function simularGuionPlacas() { return guionPlacas_(true); }
function ponerGuionPlacas() { return guionPlacas_(false); }
function guionPlacas_(simular) {
  const sh = SpreadsheetApp.openById(SHEET_ID).getSheetByName(HOJA_CONTROL), n = sh.getLastRow() - 1;
  const R = sh.getRange(2, 1, n, 1), A = R.getValues(), rx = /(^|[^A-Z0-9-])([A-Z]{3})(\d{2}[A-Z0-9])\s*$/;
  let c = 0; const ej = [], cambios = [];
  for (let i = 0; i < n; i++) {
    const a = String(A[i][0]); if (!a.trim() || esCel_(a.trim()) || typeof A[i][0] !== 'string') continue;
    if (!rx.test(a.toUpperCase())) continue;
    const nuevo = a.replace(/([A-Za-z]{3})(\d{2}[A-Za-z0-9])\s*$/, (m, x, y) => x.toUpperCase() + '-' + y.toUpperCase());
    if (nuevo !== a) { c++; if (ej.length < 15) ej.push((i + 2) + ': ' + a + ' → ' + nuevo); cambios.push([i + 2, nuevo]); }
  }
  if (!simular) { cambios.forEach(x => sh.getRange(x[0], 1).setValue(x[1])); _BLQ = {}; _COLA = null; }   // solo las celdas que cambian
  const res = { simular: simular, corregidas: c, ejemplos: ej }; console.log(JSON.stringify(res, null, 1)); return res;
}
