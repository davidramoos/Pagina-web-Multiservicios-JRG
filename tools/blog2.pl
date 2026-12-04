use utf8;
# ARTÍCULOS DEL BLOG, tanda 2 (3-dic-2026): mismo formato que tools/blog.pl (ver sus comentarios).
# Palabras clave que atacan: ver tools/keywords.md.
my @B;

push @B, { slug => 'importancia-del-cambio-de-aceite', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => '¿Por qué es importante cambiar el aceite del motor?',
  meta => 'La importancia del cambio de aceite: qué hace el aceite dentro del motor, qué pierde con el uso y cuánto te ahorras haciéndolo a tiempo. Guía del taller.',
  h1 => '¿Por qué es tan importante cambiar el aceite del motor?',
  lead => 'Es el mantenimiento más barato y el que más protege tu vehículo. Te explicamos qué pasa adentro del motor y por qué el cambio de aceite a tiempo vale cada peso.',
  kw => 'importancia del cambio de aceite, para qué sirve el aceite del motor, por qué cambiar el aceite, beneficios cambio de aceite, mantenimiento preventivo carro',
  rel => ['/cambio-de-aceite-bogota/', '/cotizar/'], wa => 'Hola, quiero cotizar un cambio de aceite.',
  faq => [['¿Qué pasa si nunca cambio el aceite?', 'El aceite pierde sus aditivos, se espesa y forma lodo. El motor se desgasta más rápido y puede llegar a fundirse.'],
          ['¿El cambio de aceite mejora el consumo de combustible?', 'Un aceite en buen estado reduce la fricción interna, así que el motor trabaja con menos esfuerzo. Con aceite viejo el consumo suele subir.'],
          ['¿Cada cuánto debo hacerlo?', 'Según el tipo de aceite: mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km, o por tiempo si el carro anda poco.']],
  body => <<'H' };
<h2>El aceite hace cuatro trabajos a la vez</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Lubrica</span><b>Sin roce</b><small>evita que metal toque metal</small></div>
<div class="bl-card"><span class="bl-tag semi">Enfría</span><b>Se lleva calor</b><small>de pistones y cojinetes</small></div>
<div class="bl-card"><span class="bl-tag sint">Limpia</span><b>Atrapa suciedad</b><small>y la lleva al filtro</small></div>
</div>
<p>Además <b>sella</b> (ayuda a los anillos a mantener la compresión) y <b>protege</b> contra la corrosión. Mientras el motor gira a miles de revoluciones por minuto, entre las piezas hay solo una película de aceite más delgada que un cabello. Esa película es lo único que evita el desgaste.</p>
<h2>¿Por qué no dura para siempre?</h2>
<p>Con cada kilómetro el aceite recibe calor, hollín, restos de combustible, humedad y partículas de metal. Sus aditivos (detergentes, antidesgaste, antioxidantes) se van gastando haciendo su trabajo. Llega un punto en que el aceite sigue ahí, pero ya no protege igual: está «cansado».</p>
<bolt>Pienso en el aceite como mi agua del bebedero: si no la cambian, se ensucia aunque todavía haya. ¡Al motor le pasa lo mismo!</bolt>
<h2>Lo que ganas con el cambio a tiempo</h2>
<ul>
<li><b>Más vida para el motor</b>: menos desgaste en cojinetes, cilindros y árbol de levas.</li>
<li><b>Menos consumo</b>: un aceite en buen estado reduce la fricción interna.</li>
<li><b>Menos ruido</b> y un arranque más suave en las mañanas frías de Bogotá.</li>
<li><b>Garantía y reventa</b>: un historial de cambios ordenado demuestra que el carro fue cuidado.</li>
<li><b>Menos sorpresas</b>: en cada cambio se revisan niveles y filtros, y se detectan fugas a tiempo.</li>
</ul>
<h2>Lo que cuesta no hacerlo</h2>
<p>Un cambio de aceite es una fracción mínima de lo que vale reparar un motor. El daño por aceite viejo no es inmediato: se acumula con cada cambio que se deja pasar, hasta que aparecen el lodo, el consumo de aceite o un cojinete golpeando. Lee <a href="/blog/que-pasa-si-no-cambio-el-aceite/">qué pasa si no cambias el aceite a tiempo</a>.</p>
<dato t="La regla del taller">Mineral o a granel: 5.000 km o 3–4 meses. Semisintético: 7.000 km o 7–9 meses. Sintético: 10.000 km o 12 meses. Cada vehículo se controla por kilometraje o por fecha, según cuánto ande.</dato>
<h2>Hazlo fácil</h2>
<p>En Multiservicios JRG guardamos cada cambio con tu placa en tu <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tarjeta de cambio virtual</a>, con el kilometraje del próximo. Y con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra es gratis. Cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'aceite-para-carro-de-alto-kilometraje', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite para carro de alto kilometraje (más de 100.000 km)',
  meta => '¿Qué aceite usar en un carro con más de 100.000 km? Viscosidad, aceites de alto kilometraje, consumo de aceite y cada cuánto cambiarlo. Guía del taller.',
  h1 => 'Aceite para carros de alto kilometraje: qué usar después de los 100.000 km',
  lead => 'Un motor con muchos kilómetros no está acabado: solo necesita un cuidado un poco distinto. Te contamos cuándo conviene cambiar de aceite y cuándo no.',
  kw => 'aceite alto kilometraje, aceite para carro con más de 100.000 km, aceite motor viejo, motor gasta aceite, aceite 20W50 alto kilometraje',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, mi carro tiene mucho kilometraje y quiero saber qué aceite le conviene.',
  faq => [['¿A partir de cuántos kilómetros se considera alto kilometraje?', 'En general se habla de alto kilometraje desde unos 100.000 a 120.000 km, aunque depende mucho de cómo se cuidó el motor.'],
          ['¿Debo subir la viscosidad del aceite cuando el carro tiene muchos kilómetros?', 'Solo si el motor consume aceite o tiene la presión baja, y después de revisarlo. Si el motor está sano, sigue con la viscosidad del manual.'],
          ['¿Sirven los aceites de alto kilometraje?', 'Traen acondicionadores de sellos que ayudan a reducir pequeñas fugas y consumo en motores con desgaste. No reparan un motor dañado.']],
  body => <<'H' };
<h2>¿Qué cambia en un motor con muchos kilómetros?</h2>
<p>Con los años, las piezas tienen un poco más de holgura, los retenes y empaques se endurecen y pueden aparecer pequeñas fugas o consumo de aceite. Nada de eso significa que el motor esté malo: un motor bien mantenido puede pasar con tranquilidad los 200.000 km.</p>
<h2>Las tres opciones según el estado del motor</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Estado del motor</th><th>Qué hacer con el aceite</th></tr></thead><tbody>
<tr><td><b>Sano</b>: no gasta aceite ni tiene fugas</td><td>Sigue con la viscosidad y el tipo del manual. No hay que cambiar nada.</td></tr>
<tr><td><b>Gasta un poco</b> o tiene fugas pequeñas</td><td>Un aceite «de alto kilometraje» (con acondicionador de sellos) de la misma viscosidad puede ayudar.</td></tr>
<tr><td><b>Consume bastante</b> o baja la presión</td><td>A veces se sube un grado (por ejemplo, de 15W40 a 20W50), pero primero hay que revisar el motor.</td></tr>
</tbody></table>
<bolt>¡Guau, los carros veteranos también merecen cariño! Lo más importante no es la marca del aceite, sino no estirar el cambio y vigilar el nivel cada semana.</bolt>
<h2>¿Mineral, semisintético o sintético?</h2>
<p>No hay una regla única. Muchos motores con kilometraje funcionan muy bien con <b>mineral 20W50</b>, sobre todo los carburados o de diseño antiguo. Si tu motor es moderno y siempre usó sintético, puede seguir con sintético aunque tenga muchos kilómetros. Lee <a href="/blog/aceite-mineral-semisintetico-o-sintetico/">mineral, semisintético o sintético</a> para comparar.</p>
<h2>Vigila el consumo</h2>
<p>En un motor con kilometraje, revisar la varilla cada semana es obligatorio. Si tienes que completar más de un cuarto entre cambios, averigua la causa: puede ser una fuga o desgaste de anillos o guías de válvulas. Te explicamos cómo en <a href="/blog/como-revisar-el-nivel-de-aceite/">cómo revisar el nivel de aceite</a> y en <a href="/blog/por-que-mi-motor-consume-aceite/">por qué mi motor consume aceite</a>.</p>
<dato t="No estires el cambio">Un motor con desgaste ensucia más el aceite (pasa más gas de combustión al cárter). Respeta el intervalo: mineral 5.000 km, semisintético 7.000 km, sintético 10.000 km.</dato>
<p>¿Dudas con el tuyo? Escríbenos con la marca, el modelo y el kilometraje, o cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'que-aceite-usar-segun-el-kilometraje', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => '¿Qué aceite usar según el kilometraje de tu carro?',
  meta => 'Qué aceite conviene a tu carro según su kilometraje: de 0 a 50.000 km, de 50.000 a 150.000 km y más de 150.000 km. Tabla fácil del taller.',
  h1 => '¿Qué aceite usar según el kilometraje de tu carro?',
  lead => 'El kilometraje no cambia la viscosidad que pide tu motor, pero sí cambia lo que hay que vigilar. Esta guía te ayuda a decidir por etapas.',
  kw => 'qué aceite usar según kilometraje, aceite recomendado kilometraje, aceite carro 50.000 km, aceite carro 150.000 km, mejor aceite para mi carro',
  rel => ['/cotizar/', '/productos/aceites-carro/'], wa => 'Hola, ¿qué aceite le conviene a mi carro según su kilometraje?',
  faq => [['¿El aceite depende del kilometraje del carro?', 'Lo principal es lo que pide el fabricante (viscosidad y norma). El kilometraje influye en el tipo de aceite que más conviene y en qué tanto hay que vigilar el nivel.'],
          ['¿Puedo seguir usando sintético en un carro viejo?', 'Sí, si el motor está sano. El sintético protege muy bien también en motores con kilometraje.'],
          ['¿Cuál es el mejor aceite para mi carro?', 'El que cumple la viscosidad y la norma del manual, de una marca reconocida, cambiado a tiempo. En el cotizador eliges tu modelo y te mostramos los que le sirven.']],
  body => <<'H' };
<h2>Primero lo que pide el fabricante</h2>
<p>La viscosidad (por ejemplo 5W30 o 20W50) y la norma (API SP, ACEA C3…) salen del manual o de la tapa del aceite. Eso no cambia con el kilometraje. Lo que sí cambia es la estrategia. Si no sabes cuál lleva tu carro, lee <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa 20W50, 10W30 o 5W30</a>.</p>
<h2>La guía por etapas</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Kilometraje</th><th>Recomendación</th><th>Qué vigilar</th></tr></thead><tbody>
<tr><td><b>0 a 50.000 km</b></td><td>Exactamente lo del manual. Si está en garantía, con la norma que exige la marca.</td><td>Cambios a tiempo y factura o registro de cada uno.</td></tr>
<tr><td><b>50.000 a 150.000 km</b></td><td>La misma viscosidad. Semisintético o sintético para uso diario en ciudad.</td><td>Nivel cada dos semanas, filtros, primeras fugas.</td></tr>
<tr><td><b>Más de 150.000 km</b></td><td>La misma viscosidad si no gasta; aceite de alto kilometraje si hay pequeño consumo o fugas.</td><td>Nivel cada semana, humo azul, presión de aceite.</td></tr>
</tbody></table>
<bolt>Yo no cambio de comida por cumplir años, ¡y tu motor tampoco necesita cambiar de aceite solo por kilómetros! Se cambia cuando el motor lo pide: si gasta, si tiene fugas o si así lo dice el manual.</bolt>
<h2>¿Y el tipo de aceite?</h2>
<ul>
<li><b>Mineral</b>: económico, ideal para motores con kilometraje y carburados. Cada 5.000 km.</li>
<li><b>Semisintético</b>: buen punto medio para el carro de todos los días. Cada 7.000 km.</li>
<li><b>Sintético</b>: obligatorio si el manual lo pide (0W20, 5W30…); dura 10.000 km.</li>
</ul>
<dato t="Un caso típico">Un carro con motor 1.6 y 120.000 km que siempre usó 10W30 semisintético y no gasta aceite: sigue igual. Si empieza a pedir medio cuarto entre cambios, puedes pasar a un 10W30 de alto kilometraje o consultar si conviene 15W40 o 20W50.</dato>
<p>En el <a href="/cotizar/">cotizador</a> eliges marca y modelo y te mostramos los aceites que le sirven a tu carro. Más detalles para motores veteranos en <a href="/blog/aceite-para-carro-de-alto-kilometraje/">aceite para alto kilometraje</a>.</p>
H

push @B, { slug => 'cuanto-cuesta-un-cambio-de-aceite-en-bogota', cat => 'Multiservicios JRG', fecha => '2026-12-03',
  title => '¿Cuánto cuesta un cambio de aceite en Bogotá?',
  meta => 'Cuánto vale un cambio de aceite en Bogotá: qué incluye el precio, aceite, filtros, mano de obra y cómo calcular el valor exacto para tu carro.',
  h1 => '¿Cuánto cuesta un cambio de aceite en Bogotá?',
  lead => 'El precio de un cambio de aceite depende de tres cosas: el aceite, cuántos cuartos lleva tu motor y los filtros. Aquí te explicamos cómo se calcula.',
  kw => 'cuánto cuesta un cambio de aceite, precio cambio de aceite Bogotá, cuánto vale cambio de aceite, cambio de aceite barato Bogotá, precio cambio de aceite y filtros',
  rel => ['/cambio-de-aceite-bogota/', '/cotizar/'], wa => 'Hola, quiero saber cuánto me sale el cambio de aceite de mi carro.',
  faq => [['¿Cuánto vale el aceite para un cambio?', 'En nuestro inventario, el aceite para 4 cuartos empieza en {{money:pmin}}. El valor final depende de la marca, el tipo y la cantidad que lleva tu motor.'],
          ['¿La mano de obra se cobra aparte?', 'En Multiservicios JRG la mano de obra es gratis con el cambio completo: aceite, filtro de aceite y filtro de aire.'],
          ['¿Dónde veo el precio exacto para mi carro?', 'En el cotizador de la página: eliges marca y modelo, el aceite y los filtros, y ves el total al instante.']],
  body => <<'H' };
<h2>Lo que suma el precio</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Aceite</span><b>desde {{money:pmin}}</b><small>4 cuartos, según marca y tipo</small></div>
<div class="bl-card"><span class="bl-tag semi">Filtro de aceite</span><b>desde {{money:fi_min}}</b><small>según el vehículo</small></div>
<div class="bl-card"><span class="bl-tag sint">Filtro de aire</span><b>desde {{money:fa_min}}</b><small>según el vehículo</small></div>
</div>
<p>Son precios de nuestro inventario y pueden cambiar. Con el cambio completo (aceite + filtro de aceite + filtro de aire) <b>la mano de obra es gratis</b>.</p>
<h2>Qué hace que suba o baje</h2>
<ul>
<li><b>El tipo de aceite</b>: mineral es el más económico; sintético cuesta más por cuarto pero dura el doble.</li>
<li><b>La cantidad</b>: un carro pequeño lleva alrededor de 3 a 4 cuartos; una camioneta diésel puede llevar 6 a 8 o más (<a href="/blog/cuantos-cuartos-de-aceite-lleva-mi-carro/">cuántos cuartos lleva mi carro</a>).</li>
<li><b>Sellado o a granel</b>: el granel sale del tambor y suele ser más económico; su valor puede variar (<a href="/blog/aceite-sellado-o-a-granel/">sellado o a granel</a>).</li>
<li><b>Los filtros</b>: cada modelo lleva su referencia; hay varias marcas con precios distintos.</li>
</ul>
<bolt>Mi consejo: no compares solo el precio del cambio, compara el precio por kilómetro. Un sintético que dura 10.000 km puede salir igual o mejor que dos cambios de mineral.</bolt>
<h2>Cuidado con lo «demasiado barato»</h2>
<p>Un cambio muy barato puede esconder aceite sin norma, filtro reutilizado o menos cuartos de los que lleva el motor. Pide siempre ver el aceite que te ponen y que te cambien el filtro.</p>
<dato t="Precio exacto en un minuto">En el <a href="/cotizar/">cotizador</a> eliges tu marca, modelo y aceite. Te mostramos los filtros que le sirven (marcamos el que más usamos en el taller) y el total estimado. Si ya nos visitaste, buscas tu placa.</dato>
<h2>Y la promoción</h2>
<p>Con la tarjeta de cambio, en carros y taxis el 6.º cambio paga la mitad; en camionetas y camiones, el 7.º. Lee <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">cómo funciona la tarjeta</a>. Estamos en Hacienda Los Molinos, sur de Bogotá: mira la <a href="/cambio-de-aceite-bogota/">página del cambio de aceite</a> con la tabla de precios por aceite.</p>
H

push @B, { slug => 'cambio-de-aceite-en-el-sur-de-bogota', cat => 'Multiservicios JRG', fecha => '2026-12-03',
  title => 'Cambio de aceite en el sur de Bogotá: Hacienda Los Molinos',
  meta => 'Cambio de aceite cerca de ti en el sur de Bogotá: Multiservicios JRG en Hacienda Los Molinos. Horarios, cómo llegar, qué hacemos y cómo agendar.',
  h1 => 'Cambio de aceite en el sur de Bogotá',
  lead => '¿Buscas dónde hacer el cambio de aceite cerca? Estamos en el barrio Hacienda Los Molinos, con máquina de succión, aceites de las mejores marcas y tu historial guardado con la placa.',
  kw => 'cambio de aceite cerca de mí, cambio de aceite sur de Bogotá, lubricentro sur de Bogotá, cambio de aceite Hacienda Los Molinos, cambiadero de aceite Bogotá',
  rel => ['/contacto/', '/cambio-de-aceite-bogota/', '/cotizar/'], wa => 'Hola, quiero agendar un cambio de aceite en el local.',
  faq => [['¿Dónde queda Multiservicios JRG?', 'En la Carrera 5L 49D-08 Sur, barrio Hacienda Los Molinos, en el sur de Bogotá.'],
          ['¿Qué horario tienen?', 'Lunes a sábado de 8:00 a.m. a 6:00 p.m. y domingos y festivos de 9:00 a.m. a 12:30 p.m.'],
          ['¿Necesito cita?', 'Puedes llegar en el horario de atención o agendar en la página para asegurar tu turno.']],
  body => <<'H' };
<h2>Dónde estamos</h2>
<p><b>Carrera 5L 49D-08 Sur, barrio Hacienda Los Molinos</b>, en el sur de Bogotá. Atendemos de <b>lunes a sábado de 8:00 a.m. a 6:00 p.m.</b> (jornada continua) y <b>domingos y festivos de 9:00 a.m. a 12:30 p.m.</b> <a href="https://maps.app.goo.gl/3RZc7joJsisa6xfs8" target="_blank" rel="noopener">Ver en Google Maps</a>.</p>
<h2>Qué hacemos</h2>
<ul>
<li><a href="/cambio-de-aceite-bogota/">Cambio de aceite</a> para carros, camionetas, camiones, taxis y <a href="/servicios/cambio-de-aceite-moto/">motos</a>, con máquina de succión.</li>
<li><a href="/servicios/cambio-de-filtros/">Filtros</a> de aceite, aire, combustible y cabina, con equivalencias de otras marcas.</li>
<li><a href="/liquidos/">Cambio de líquidos</a>: frenos, valvulina, refrigerante e hidráulico.</li>
<li><a href="/servicios/engrase-general/">Engrase</a> y <a href="/servicios/cambio-de-pastillas-de-frenos/">pastillas de freno</a>.</li>
<li><a href="/productos/">Tienda</a> de aceites, filtros, aditivos, ambientadores y más.</li>
</ul>
<bolt>Si vienes, ¡salúdame! Normalmente estoy por el taller con mi buzo azul supervisando que todo quede perfecto.</bolt>
<h2>Por qué nos eligen</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Gratis</span><b>Mano de obra</b><small>con el cambio completo</small></div>
<div class="bl-card"><span class="bl-tag semi">Historial</span><b>Con tu placa</b><small>tarjeta virtual en el celular</small></div>
<div class="bl-card"><span class="bl-tag sint">Fidelidad</span><b>Cambio a ½</b><small>6.º en carros, 7.º en camionetas</small></div>
</div>
<h2>Cómo agendar</h2>
<ol class="sv-pasos">
<li><b>Cotiza</b> en el <a href="/cotizar/">cotizador</a> con tu marca y modelo.</li>
<li><b>Agenda</b> el día y la hora que te sirvan, o escríbenos por WhatsApp al 312 552 9044.</li>
<li><b>Llega</b> y en menos de una hora sales con tu cambio registrado.</li>
</ol>
<dato t="¿Ya nos visitaste?">Busca tu placa en <a href="/registro/">registro</a> y mira cuándo te toca el próximo cambio.</dato>
H

push @B, { slug => 'aceite-para-carro-nuevo-y-garantia', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Cambio de aceite en carro nuevo: ¿pierdo la garantía?',
  meta => 'Cambio de aceite en un carro nuevo o en garantía: qué exige el fabricante, normas del aceite, cada cuánto y cómo guardar el respaldo de cada cambio.',
  h1 => 'Cambio de aceite en un carro nuevo o en garantía',
  lead => 'Muchas personas creen que solo el concesionario puede cambiar el aceite de un carro en garantía. Lo importante es cumplir lo que exige el fabricante y poder demostrarlo.',
  kw => 'cambio de aceite carro nuevo, cambio de aceite garantía, primer cambio de aceite, aceite recomendado por el fabricante, mantenimiento carro nuevo',
  rel => ['/cotizar/', '/registro/'], wa => 'Hola, mi carro es nuevo y quiero cotizar el cambio de aceite.',
  faq => [['¿Pierdo la garantía si cambio el aceite fuera del concesionario?', 'Las condiciones dependen de cada marca y están en el manual de garantía. En general lo que se exige es usar el aceite y el filtro con la especificación correcta, en el intervalo indicado, y conservar el soporte. Revisa tu manual.'],
          ['¿Cuándo es el primer cambio de aceite?', 'El que indique el manual. Algunos fabricantes piden un primer servicio temprano; otros no.'],
          ['¿Qué soporte debo guardar?', 'La factura o registro con fecha, kilometraje, aceite (marca, viscosidad y norma) y filtro usado.']],
  body => <<'H' };
<h2>Lo que exige el fabricante</h2>
<p>El manual de mantenimiento de tu carro dice tres cosas clave:</p>
<ol class="sv-pasos">
<li><b>La viscosidad</b> (por ejemplo 0W20 o 5W30).</li>
<li><b>La norma</b> que debe cumplir el aceite (API SP, ILSAC GF-6, ACEA C3 o una norma propia de la marca).</li>
<li><b>El intervalo</b> de cambio, en kilómetros y en tiempo.</li>
</ol>
<p>Las condiciones exactas de garantía varían según la marca y están escritas en tu manual. Léelas antes de decidir dónde hacer el mantenimiento.</p>
<bolt>Los carros nuevos son muy exigentes con el aceite: casi todos piden sintético de baja viscosidad. ¡No es lujo, es lo que el motor necesita para funcionar bien!</bolt>
<h2>Por qué los motores nuevos piden aceites delgados</h2>
<p>Los motores modernos tienen tolerancias muy finas, distribución variable y muchas veces turbo. Un aceite 0W20 o 5W30 llega en segundos a todas las piezas en el arranque. Ponerles un aceite más grueso (como 20W50) puede afectar esos sistemas. Lee <a href="/blog/aceite-5w30-para-que-carros-sirve/">para qué carros sirve el 5W30</a>.</p>
<h2>Guarda el soporte de cada cambio</h2>
<p>Pide siempre factura o registro con la fecha, el kilometraje, el aceite exacto y el filtro. En Multiservicios JRG cada cambio queda guardado con tu placa en tu <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tarjeta de cambio virtual</a>, que puedes consultar cuando quieras.</p>
<dato t="Carros que andan poco">Un carro nuevo que se usa solo los fines de semana igual necesita su cambio por tiempo: el sintético, una vez al año.</dato>
<h2>¿Y el rodaje?</h2>
<p>En los primeros kilómetros evita revolucionar el motor al máximo y cambiar mucho de velocidad bruscamente. Sigue lo que diga el manual sobre el periodo de rodaje.</p>
<p>Cotiza con tu modelo en el <a href="/cotizar/">cotizador</a>: te mostramos los aceites con la viscosidad que pide tu carro.</p>
H

push @B, { slug => 'aceite-para-motor-turbo', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite para motor turbo: cuál usar y cómo cuidar el turbo',
  meta => 'Por qué un motor turbo necesita aceite sintético, cada cuánto cambiarlo y los hábitos que alargan la vida del turbo. Guía para carros y camionetas.',
  h1 => 'Aceite para motor turbo: cómo cuidar el turbo',
  lead => 'El turbo gira a velocidades altísimas y se lubrica con el mismo aceite del motor. Un aceite viejo o equivocado es la causa número uno de turbos dañados.',
  kw => 'aceite para motor turbo, cuidar el turbo, aceite sintético turbo, turbo dañado aceite, camioneta turbo diésel aceite',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, mi vehículo es turbo y quiero cotizar el cambio de aceite.',
  faq => [['¿Un motor turbo necesita aceite sintético?', 'Casi siempre. El aceite que pasa por el turbo soporta temperaturas muy altas, y el sintético resiste mejor sin formar carbón. Revisa lo que pide tu manual.'],
          ['¿Hay que dejar el carro encendido antes de apagarlo?', 'Después de un trayecto exigente, conviene dejarlo en ralentí unos 30 a 60 segundos para que el turbo se enfríe con aceite circulando.'],
          ['¿Cada cuánto cambiar el aceite en un turbo?', 'Según el tipo de aceite y el manual; en uso exigente, no estires el intervalo.']],
  body => <<'H' };
<h2>Cómo trabaja el turbo</h2>
<p>El turbo aprovecha los gases de escape para mover una turbina que empuja más aire al motor. Esa turbina puede girar a más de 100.000 revoluciones por minuto y estar muy caliente. Su eje flota en una película de aceite del motor: si ese aceite está sucio, espeso o falta, el eje se raya en poco tiempo.</p>
<bolt>¡El turbo es como un perro corriendo a toda velocidad! Necesita agua fresca (aceite limpio) y descansar un ratico después de correr.</bolt>
<h2>El aceite correcto</h2>
<ul>
<li><b>Sintético</b> de la viscosidad del manual (5W30, 5W40, 0W30…).</li>
<li><b>Con la norma correcta</b>: en diésel modernos suelen pedir ACEA C3 o API CK-4; en gasolina, API SP o la norma de la marca.</li>
<li>Resistente a la temperatura: un aceite que se oxida forma «carbonilla» (coquización) en el eje del turbo.</li>
</ul>
<h2>Hábitos que alargan la vida del turbo</h2>
<ol class="sv-pasos">
<li><b>No aceleres fuerte en frío</b>: espera a que el motor tome temperatura.</li>
<li><b>Déjalo en ralentí 30 a 60 segundos</b> antes de apagarlo después de una subida o un trayecto en carretera.</li>
<li><b>Cambia el aceite a tiempo</b> y el filtro siempre.</li>
<li><b>Cuida el filtro de aire</b>: el polvo que pase llega directo a la turbina (<a href="/blog/filtro-de-aire-del-motor/">filtro de aire</a>).</li>
</ol>
<dato t="Señales de un turbo con problemas">Humo azul, silbido fuerte o metálico, pérdida de potencia o consumo de aceite. Revísalo pronto: un turbo dañado puede soltar pedazos al motor.</dato>
<p>Tenemos aceites sintéticos para motores turbo de gasolina y diésel. Míralos en <a href="/productos/aceites-carro/">aceites para carro</a> o cotiza con tu modelo en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'aceite-para-carros-hibridos', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite para carros híbridos: lo que debes saber',
  meta => '¿Los carros híbridos necesitan cambio de aceite? Sí. Viscosidades 0W20 y 0W16, cada cuánto cambiarlo y por qué el motor trabaja distinto.',
  h1 => 'Aceite para carros híbridos',
  lead => 'Un híbrido tiene motor de gasolina, y ese motor necesita aceite. Pero trabaja distinto: se prende y se apaga muchas veces, y eso cambia cómo se cuida.',
  kw => 'aceite carro híbrido, cambio de aceite híbrido, aceite 0W20 híbrido, mantenimiento carro híbrido Bogotá, aceite 0W16',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, tengo un carro híbrido y quiero cotizar el cambio de aceite.',
  faq => [['¿Los carros híbridos necesitan cambio de aceite?', 'Sí. Los híbridos tienen motor de combustión que necesita aceite y cambio periódico según el manual. Los carros 100 % eléctricos no usan aceite de motor.'],
          ['¿Qué aceite usa un híbrido?', 'Normalmente sintético de muy baja viscosidad, como 0W20 o 0W16. Usa exactamente el del manual.'],
          ['¿Se cambia menos seguido porque el motor anda menos?', 'El motor puede andar menos kilómetros, pero el aceite igual envejece. Por eso se controla también por tiempo.']],
  body => <<'H' };
<h2>Un motor que se prende y se apaga</h2>
<p>En un híbrido, el motor de gasolina se apaga en los trancones y a baja velocidad, y se enciende cuando hace falta. Eso significa muchos arranques, y en muchos de ellos el motor no alcanza a calentar del todo. El aceite frío acumula humedad y restos de combustible.</p>
<h2>Viscosidades muy bajas</h2>
<p>Para que el aceite llegue al instante en cada arranque y para ahorrar combustible, los híbridos suelen pedir <b>0W20, 0W16 o incluso 0W8</b>. Son aceites sintéticos muy delgados. Ponerle uno más grueso puede afectar el consumo y la lubricación en el arranque.</p>
<bolt>¡Los híbridos son silenciosos como yo cuando estoy dormido! Pero aunque no se escuche el motor, adentro el aceite está trabajando.</bolt>
<h2>¿Cada cuánto?</h2>
<p>Sigue el manual, tanto en kilómetros como en tiempo. En Bogotá, con trancones y trayectos cortos, conviene no estirar el intervalo y controlarlo por fecha si el carro anda poco: un sintético, una vez al año como mínimo.</p>
<dato t="¿Y los eléctricos?">Los carros 100 % eléctricos no tienen motor de combustión, así que no llevan aceite de motor. Sí tienen líquido de frenos, refrigerante de la batería y, en algunos, aceite de la reducción.</dato>
<h2>Lo demás también cuenta</h2>
<ul>
<li><a href="/blog/cambio-de-liquido-de-frenos/">Líquido de frenos</a>: absorbe humedad aunque el híbrido frene mucho con el motor eléctrico.</li>
<li><a href="/blog/filtro-de-aire-del-motor/">Filtro de aire</a> y filtro de cabina.</li>
<li><a href="/blog/refrigerante-del-carro-en-bogota/">Refrigerante</a> del motor y, si aplica, del sistema eléctrico.</li>
</ul>
<p>Cotiza con tu modelo en el <a href="/cotizar/">cotizador</a> o escríbenos con la referencia del aceite que pide tu manual.</p>
H

push @B, { slug => 'aceite-para-carros-a-gas-gnv', cat => 'Vehículos de trabajo', fecha => '2026-12-03',
  title => 'Aceite para carros a gas natural (GNV): guía práctica',
  meta => 'Qué aceite usar en un carro o taxi convertido a gas natural vehicular (GNV), por qué el motor trabaja distinto y cada cuánto cambiarlo.',
  h1 => 'Aceite para carros a gas natural (GNV)',
  lead => 'Muchos taxis y carros de trabajo en Bogotá andan a gas natural. El motor quema distinto y eso afecta al aceite. Esto es lo que conviene saber.',
  kw => 'aceite para carro a gas, aceite GNV, aceite taxi a gas, motor a gas natural aceite, cambio de aceite carro convertido a gas',
  rel => ['/cotizar/', '/blog/cambio-de-aceite-para-taxis-en-bogota/'], wa => 'Hola, mi carro anda a gas y quiero cotizar el cambio de aceite.',
  faq => [['¿Un carro a gas necesita un aceite especial?', 'Existen aceites formulados para gas natural, con bajo contenido de cenizas y buena resistencia a la oxidación. Pregúntanos cuál conviene a tu motor.'],
          ['¿El aceite dura más con gas?', 'El gas no diluye el aceite como la gasolina, pero la combustión más caliente lo oxida. No estires el intervalo.'],
          ['¿Puedo usar el mismo aceite que con gasolina?', 'Muchos carros convertidos lo hacen sin problema, siempre que se respeten la viscosidad y el intervalo. Un aceite para GNV da una protección extra.']],
  body => <<'H' };
<h2>Qué cambia con el gas</h2>
<p>El gas natural vehicular (GNV) se quema más seco y a mayor temperatura que la gasolina. Eso trae dos efectos sobre el motor y el aceite:</p>
<ul>
<li><b>Más calor y oxidación</b>: el aceite se envejece por temperatura y por compuestos de nitrógeno de la combustión.</li>
<li><b>Menos lubricación en válvulas</b>: el gas, al ser seco, no ayuda a lubricar asientos de válvula como lo hace en parte la gasolina.</li>
</ul>
<h2>El aceite recomendado</h2>
<p>Hay aceites formulados para motores a gas natural, con <b>bajas cenizas</b> (para no dejar depósitos en válvulas y bujías) y alta resistencia a la oxidación. Si tu carro es convertido, pregúntanos cuál conviene; si no, usa la viscosidad del manual y respeta el intervalo.</p>
<bolt>Los taxis a gas trabajan muchísimas horas. ¡Ese motor merece aceite fresco a tiempo y un vistazo al nivel cada semana!</bolt>
<h2>Cada cuánto</h2>
<p>Aplica la regla del taller según el tipo de aceite: mineral 5.000 km, semisintético 7.000 km y sintético 10.000 km. En taxis y vehículos de trabajo, que están en <b>servicio severo</b>, no estires el cambio.</p>
<dato t="Revisa también">Bujías (el gas exige más chispa), filtro de aire, refrigerante y el estado del sistema de gas en un taller autorizado.</dato>
<p>Más para taxistas en <a href="/blog/cambio-de-aceite-para-taxis-en-bogota/">cambio de aceite para taxis en Bogotá</a>. Cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'aceite-para-carros-viejos-y-carburados', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite para carros viejos y carburados: cuál usar',
  meta => 'Qué aceite usar en carros antiguos y de carburador: 20W50 y 25W50 mineral, cada cuánto cambiarlo y cuidados especiales del motor veterano.',
  h1 => 'Aceite para carros viejos y carburados',
  lead => 'Un Renault 4, un Chevrolet Sprint o un Corsa de carburador tienen motores diseñados con otra tecnología. Su aceite ideal suele ser distinto al de un carro moderno.',
  kw => 'aceite para carro viejo, aceite carro carburado, aceite 20W50 carro antiguo, aceite para motor antiguo, aceite Renault 4',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, mi carro es carburado y quiero cotizar el cambio de aceite.',
  faq => [['¿Qué aceite le pongo a un carro carburado?', 'Lo más común es mineral 20W50 o 25W50, salvo que el manual diga otra cosa.'],
          ['¿Puedo ponerle sintético a un carro viejo?', 'Se puede si el motor está en buen estado, pero en motores con empaques viejos a veces aparecen fugas que ya existían. Muchos prefieren mineral.'],
          ['¿Cuántos cuartos lleva un Corsa de carburador?', 'Un Chevrolet Corsa de carburador lleva 4 1/4 cuartos.']],
  body => <<'H' };
<h2>Motores con otra tecnología</h2>
<p>Los motores carburados y de diseño antiguo tienen más holgura entre piezas y muchos usan taqués planos. Funcionan muy bien con aceites de <b>viscosidad más alta</b> que los modernos.</p>
<h2>El aceite que suele ir</h2>
<ul>
<li><b>20W50 o 25W50 mineral</b>: el más usado en carburados y motores con kilometraje.</li>
<li><b>SAE 40 o SAE 50</b>: en algunos motores muy antiguos o de trabajo.</li>
<li>Siempre con <b>norma API</b> en el envase (por ejemplo SL o superior en gasolina).</li>
</ul>
<bolt>Los carros clásicos son como los perros abuelos: ¡tranquilos, nobles y con sus mañas! Con su aceite de siempre y cambios a tiempo, duran años.</bolt>
<h2>Cuidados especiales</h2>
<ol class="sv-pasos">
<li><b>Revisa el nivel cada semana</b>: los motores veteranos suelen consumir algo de aceite.</li>
<li><b>Cambia cada 5.000 km o cada 3 a 4 meses</b> con mineral, aunque ande poco.</li>
<li><b>Filtro de aire limpio</b>: el carburador es muy sensible a la mezcla de aire.</li>
<li><b>Vigila fugas</b>: empaques de tapa válvulas y cárter se endurecen con el tiempo.</li>
</ol>
<dato t="Un dato del taller">Un Chevrolet Corsa de carburador lleva <b>4 1/4 cuartos</b>, y en el taller no le ofrecemos filtros de diésel: cada motor con lo suyo.</dato>
<p>Mira los aceites 20W50 y 25W50 en <a href="/productos/aceites-carro/">aceites para carro</a> o lee <a href="/blog/aceite-20w50-cuando-usarlo/">cuándo usar 20W50</a>.</p>
H

push @B, { slug => 'aceite-para-moto-de-alto-cilindraje', cat => 'Motos', fecha => '2026-12-03',
  title => 'Aceite para moto de alto cilindraje: qué usar',
  meta => 'Aceite para motos de alto cilindraje y deportivas: sintético 10W40 o 10W50, norma JASO MA2, cada cuánto cambiarlo y cuidados del motor.',
  h1 => 'Aceite para moto de alto cilindraje',
  lead => 'Las motos grandes y deportivas trabajan a muchas revoluciones y altas temperaturas. Necesitan un aceite que aguante sin perder protección.',
  kw => 'aceite moto alto cilindraje, aceite sintético moto, aceite 10W40 moto, JASO MA2, aceite moto deportiva',
  rel => ['/productos/aceites-moto/', '/servicios/cambio-de-aceite-moto/'], wa => 'Hola, quiero cotizar aceite para mi moto de alto cilindraje.',
  faq => [['¿Qué aceite usa una moto de alto cilindraje?', 'Generalmente sintético 10W40, 10W50 o 15W50 con norma JASO MA2. Usa el del manual.'],
          ['¿Qué significa JASO MA2?', 'Es la norma japonesa para aceites de moto con embrague húmedo, con mayor exigencia de fricción que MA. Evita que el embrague patine.'],
          ['¿Cada cuánto se cambia?', 'Según el manual. En motos deportivas o de uso exigente suele ser más seguido que en una moto de trabajo con mineral.']],
  body => <<'H' };
<h2>Lo que exige un motor grande</h2>
<p>Motos de alto cilindraje y deportivas giran a muchas revoluciones, comparten el aceite entre motor, caja y embrague, y en muchos casos tienen refrigeración líquida y potencias altas. El aceite trabaja muy caliente y con mucha presión en los piñones de la caja.</p>
<h2>El aceite recomendado</h2>
<ul>
<li><b>Sintético</b> (o semisintético si el manual lo permite).</li>
<li><b>10W40, 10W50 o 15W50</b>, según el fabricante.</li>
<li><b>JASO MA2</b>: para que el embrague no patine.</li>
<li>Si es scooter de alto cilindraje, la norma cambia: lee <a href="/blog/aceite-para-scooter-y-motos-automaticas/">aceite para scooter</a>.</li>
</ul>
<bolt>¡Guau, esas motos rugen duro! Pero el ruido de un motor feliz depende de algo silencioso: un aceite sintético que no se rinde con el calor.</bolt>
<h2>Cuidados</h2>
<ol class="sv-pasos">
<li>Calienta el motor suave unos minutos antes de exigirlo.</li>
<li>Revisa el nivel con la moto derecha y en plano.</li>
<li>Cambia el filtro de aceite en cada cambio.</li>
<li>No mezcles aceite de carro: el de carro puede tener modificadores de fricción que hacen patinar el embrague.</li>
</ol>
<dato t="Para comparar">En la tienda tenemos aceites de moto Motul, Mobil, Castrol, Liqui Moly, Shell y Terpel, desde {{money:moto_min}} el cuarto. Míralos en <a href="/productos/aceites-moto/">aceites para moto</a>.</dato>
<p>Lee también la guía general <a href="/blog/aceite-para-moto-4t-y-2t/">aceite para moto 4T y 2T</a>.</p>
H

push @B, { slug => 'aceite-para-scooter-y-motos-automaticas', cat => 'Motos', fecha => '2026-12-03',
  title => 'Aceite para scooter y motos automáticas (JASO MB)',
  meta => 'Qué aceite usa una scooter o moto automática: norma JASO MB, viscosidad, aceite de transmisión y cada cuánto hacer el cambio.',
  h1 => 'Aceite para scooter y motos automáticas',
  lead => 'Las scooters tienen embrague en seco y transmisión automática (CVT). Por eso su aceite es distinto al de una moto de cambios, y además llevan un segundo aceite que muchos olvidan.',
  kw => 'aceite scooter, aceite moto automática, JASO MB, aceite transmisión scooter, cambio de aceite scooter Bogotá',
  rel => ['/productos/aceites-moto/', '/servicios/cambio-de-aceite-moto/'], wa => 'Hola, quiero cotizar el cambio de aceite de mi scooter.',
  faq => [['¿Qué norma de aceite usa una scooter?', 'Normalmente JASO MB, porque su embrague no trabaja bañado en aceite. Revisa el manual.'],
          ['¿La scooter tiene otro aceite además del motor?', 'Sí, la mayoría tiene aceite de transmisión final (caja de engranajes de la rueda trasera), en poca cantidad, que también se cambia periódicamente.'],
          ['¿Puedo usar aceite JASO MA en una scooter?', 'En muchos casos se puede, pero el fabricante recomienda MB por ahorro de combustible. Sigue el manual.']],
  body => <<'H' };
<h2>Moto de cambios vs. scooter</h2>
<div class="bl-vs"><div><h3>Moto de cambios</h3><p>Embrague bañado en aceite. Necesita JASO MA o MA2 para que no patine.</p></div><div><h3>Scooter automática</h3><p>Embrague en seco con transmisión CVT. Usa JASO MB, con aditivos que reducen la fricción y ahorran combustible.</p></div></div>
<h2>Los dos aceites de una scooter</h2>
<ol class="sv-pasos">
<li><b>Aceite de motor</b>: el que se cambia más seguido (normalmente 10W30 o 10W40 JASO MB).</li>
<li><b>Aceite de transmisión final</b>: un aceite de engranajes en poca cantidad (a veces menos de un cuarto de litro) para la caja de la rueda trasera. Se cambia con menos frecuencia, según el manual.</li>
</ol>
<bolt>Mucha gente cambia el aceite del motor de la scooter y se olvida del de la transmisión. ¡Pregúntanos y lo revisamos!</bolt>
<h2>¿Cada cuánto?</h2>
<p>El motor de una scooter lleva poco aceite y trabaja a muchas revoluciones. Sigue el manual y, como referencia, nuestras reglas: mineral 5.000 km, semisintético 7.000 km, sintético 10.000 km, o por tiempo si anda poco. En domicilios, antes.</p>
<dato t="La correa también cuenta">La transmisión CVT usa una correa que se desgasta. Si sientes que la scooter patina o vibra al arrancar, revisa la correa y los rodillos.</dato>
<p>Mira los aceites en <a href="/productos/aceites-moto/">aceites para moto</a> o el servicio de <a href="/servicios/cambio-de-aceite-moto/">cambio de aceite de moto</a>.</p>
H

push @B, { slug => 'aceite-para-motos-de-trabajo-y-domicilios', cat => 'Motos', fecha => '2026-12-03',
  title => 'Aceite para motos de trabajo y domicilios en Bogotá',
  meta => 'Guía de aceite para motos de domicilios y trabajo: qué aceite usar, cada cuánto cambiarlo cuando haces muchos kilómetros y cómo ahorrar sin dañar el motor.',
  h1 => 'Aceite para motos de trabajo y domicilios',
  lead => 'Si tu moto es tu herramienta de trabajo, cada día parado cuesta. Un buen plan de cambio de aceite es la forma más barata de evitar daños.',
  kw => 'aceite moto domicilios, aceite moto de trabajo, cada cuánto cambiar aceite moto, aceite 20W50 moto, mantenimiento moto domiciliario Bogotá',
  rel => ['/productos/aceites-moto/', '/servicios/cambio-de-aceite-moto/'], wa => 'Hola, trabajo en moto y quiero cotizar el cambio de aceite.',
  faq => [['¿Cada cuánto cambia el aceite una moto de domicilios?', 'Por kilometraje y según el aceite: mineral 5.000 km, semisintético 7.000 km y sintético 10.000 km. Con jornadas largas, antes si el manual lo indica para servicio severo.'],
          ['¿Qué aceite le conviene a una moto de trabajo?', 'El de la viscosidad del manual (muchas usan 20W50) con norma JASO MA o MA2.'],
          ['¿Es mejor semisintético para domicilios?', 'Aguanta mejor el calor del trancón y dura más kilómetros, lo que puede compensar su precio si haces muchos kilómetros.']],
  body => <<'H' };
<h2>Una moto de trabajo es servicio severo</h2>
<p>Muchas horas al día, trancones, arranques y paradas, lluvia y carga. El motor de una moto lleva poco aceite (casi siempre menos de un litro y medio), así que ese aceite se cansa rápido.</p>
<h2>Plan sencillo para no fallar</h2>
<ol class="sv-pasos">
<li><b>Anota el kilometraje</b> del cambio (o guárdalo en tu tarjeta con la placa).</li>
<li><b>Revisa el nivel cada semana</b>, con la moto derecha y en plano.</li>
<li><b>Cambia el aceite a tiempo</b> según su tipo.</li>
<li><b>Limpia o cambia el filtro de aire</b> seguido: el polvo de la calle lo tapa.</li>
<li><b>Revisa la cadena</b>: tensión y lubricación.</li>
</ol>
<bolt>Para los domiciliarios tengo un consejo de perro callejero: ¡el aceite barato que no tiene norma JASO sale carísimo cuando patina el embrague!</bolt>
<h2>¿Mineral o semisintético?</h2>
<div class="bl-vs"><div><h3>Mineral</h3><p>Más económico. Cambio cada 5.000 km. Bueno si haces el cambio puntual.</p></div><div><h3>Semisintético</h3><p>Cuesta un poco más pero dura 7.000 km y aguanta mejor el calor. Rinde si haces muchos kilómetros al mes.</p></div></div>
<dato t="Haz cuentas">Si haces 4.000 km al mes, con mineral cambias casi cada mes; con semisintético, cada mes y medio aproximadamente. Compara el costo por kilómetro.</dato>
<p>Aceites para moto desde {{money:moto_min}} el cuarto en <a href="/productos/aceites-moto/">aceites para moto</a>. Lee también <a href="/blog/aceite-para-moto-4t-y-2t/">aceite 4T y 2T</a>.</p>
H

push @B, { slug => 'mantenimiento-de-flotas-y-vehiculos-de-carga', cat => 'Vehículos de trabajo', fecha => '2026-12-03',
  title => 'Mantenimiento de flotas: plan de cambio de aceite',
  meta => 'Cómo organizar el cambio de aceite de una flota de camionetas, camiones o taxis: intervalos, registro por placa, filtros y menos tiempo parado.',
  h1 => 'Mantenimiento de flotas y vehículos de carga',
  lead => 'Cuando tienes varios vehículos trabajando, el reto no es solo cambiar el aceite: es saber cuál toca, cuándo y qué se le puso. Así lo organizamos.',
  kw => 'mantenimiento de flotas, cambio de aceite flota, mantenimiento vehículos de carga, cambio de aceite camiones Bogotá, plan de mantenimiento preventivo',
  rel => ['/cotizar/', '/registro/', '/productos/filtros-combustible/'], wa => 'Hola, tengo varios vehículos y quiero un plan de cambio de aceite.',
  faq => [['¿Cómo llevo el control de cambios de varios vehículos?', 'Con un registro por placa: fecha, kilometraje, aceite, filtros y próximo cambio. En nuestro taller queda guardado y se consulta en la tarjeta virtual de cada placa.'],
          ['¿Tienen promoción para camionetas y camiones?', 'Sí: en la tarjeta de cambio, por cada 6 cambios el séptimo paga la mitad.'],
          ['¿Qué aceite usan los camiones?', 'Normalmente diésel 15W40 o monogrado SAE 40/50, con norma API CK-4 o CI-4. Depende del motor.']],
  body => <<'H' };
<h2>Los tres pilares de una flota sin sorpresas</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Registro</span><b>Por placa</b><small>cada cambio con km y fecha</small></div>
<div class="bl-card"><span class="bl-tag semi">Intervalo</span><b>Fijo</b><small>según el aceite y el uso</small></div>
<div class="bl-card"><span class="bl-tag sint">Repuestos</span><b>Estandarizados</b><small>mismo aceite y filtros</small></div>
</div>
<h2>1. Un registro por placa</h2>
<p>Cada cambio que hacemos queda en el historial de la placa: aceite, cantidad, filtros con su referencia, kilometraje, valor y próximo cambio. El conductor o el dueño lo consulta en la <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tarjeta virtual</a> con solo la placa.</p>
<h2>2. Intervalos claros</h2>
<p>Usamos la misma regla para todos: mineral 5.000 km, semisintético 7.000 km, sintético 10.000 km, o por tiempo. Los vehículos de carga están en servicio severo: el intervalo se cumple, no se estira.</p>
<bolt>Me encanta cuando llegan las camionetas de una misma empresa: ya sé qué aceite llevan, qué filtro y cuándo vuelven. ¡Organización perruna!</bolt>
<h2>3. Repuestos estandarizados</h2>
<p>Si los vehículos son del mismo modelo, conviene usar siempre el mismo aceite y las mismas referencias de filtros. Manejamos Premium, Franig, Partmo, Elemfil y Fleetguard, y si tu flota usa referencias de Baldwin, Donaldson o Wix, encontramos el <a href="/blog/filtro-de-aceite-cuando-cambiarlo/">filtro equivalente</a>.</p>
<dato t="No olvides en diésel">Purga la <a href="/blog/filtro-de-combustible-y-trampa-de-agua/">trampa de agua</a>, revisa el engrase y el líquido de frenos. Un día parado cuesta más que el mantenimiento.</dato>
<p>Escríbenos con los modelos de tu flota y armamos el plan. También puedes cotizar cada vehículo en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'aceite-15w40-para-que-sirve', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite 15W40: para qué sirve y en qué motores usarlo',
  meta => 'Qué significa el aceite 15W40, para qué motores sirve (diésel, camionetas, gasolina con kilometraje), normas API CK-4 y CI-4 y cada cuánto cambiarlo.',
  h1 => 'Aceite 15W40: para qué sirve',
  lead => 'El 15W40 es el aceite clásico de los motores diésel de camionetas y camiones, pero no es exclusivo de ellos. Te explicamos cuándo conviene.',
  kw => 'aceite 15W40, para qué sirve el aceite 15W40, aceite 15W40 diésel, 15W40 en motor gasolina, aceite camioneta 15W40',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, ¿el aceite 15W40 le sirve a mi vehículo?',
  faq => [['¿Puedo usar 15W40 en un carro a gasolina?', 'Solo si el envase indica que cumple la norma de gasolina (API S…) y el manual permite esa viscosidad. Muchos 15W40 son para diésel (API C…).'],
          ['¿El 15W40 es mineral o semisintético?', 'Existe en ambos. En el taller lo consideramos del grupo semisintético para calcular el próximo cambio, salvo que el envase diga mineral.'],
          ['¿Qué norma debe tener un 15W40 diésel?', 'Para motores diésel modernos, API CK-4 o CI-4; revisa lo que pide tu manual.']],
  body => <<'H' };
<h2>Cómo se lee</h2>
<p><b>15W</b>: fluidez en frío (arranque). <b>40</b>: espesor con el motor caliente. Es más grueso en frío que un 5W30 o un 10W30, y con buen cuerpo en caliente. Más detalles en <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa la viscosidad</a>.</p>
<h2>¿Dónde se usa?</h2>
<ul>
<li><b>Motores diésel</b> de camionetas, camiones, buses y maquinaria: es su aceite más común.</li>
<li><b>Gasolina con kilometraje</b>: algunos carros que piden 10W40 o 20W50 aceptan 15W40 si el envase cumple la norma de gasolina.</li>
<li><b>Motores de trabajo</b> que operan con carga y temperatura alta.</li>
</ul>
<bolt>Si tu camioneta es diésel y el manual dice 15W40, ¡no le busques cinco patas al gato! Fíjate solo en que la norma sea la correcta (CK-4 o CI-4).</bolt>
<h2>La norma importa</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Norma en el envase</th><th>Para qué motor</th></tr></thead><tbody>
<tr><td>API CK-4 / CI-4</td><td>Diésel (CK-4 es la más reciente para servicio pesado)</td></tr>
<tr><td>API SN / SP</td><td>Gasolina</td></tr>
<tr><td>CK-4/SN (doble norma)</td><td>Sirve para ambos</td></tr>
</tbody></table>
<dato t="Marcas en la tienda">ACDelco, Castrol, Chevron Delo, Mobil Delvac, Shell Rimula, Terpel y más, en cuarto, galón y caneca. Míralas en <a href="/productos/aceites-carro/">aceites para carro</a>.</dato>
<p>Lee también <a href="/blog/aceite-para-camionetas-y-camiones-diesel/">aceite para camionetas y camiones diésel</a>.</p>
H

return \@B;
