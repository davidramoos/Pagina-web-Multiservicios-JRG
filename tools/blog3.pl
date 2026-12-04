use utf8;
# ARTÍCULOS DEL BLOG, tanda 3 (3-dic-2026): mismo formato que tools/blog.pl (ver sus comentarios).
my @B;

push @B, { slug => 'normas-api-acea-jaso-que-significan', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Normas del aceite API, ACEA, ILSAC y JASO explicadas',
  meta => 'Qué significan API SP, SN, CK-4, ACEA C3, ILSAC GF-6 y JASO MA en el envase del aceite, y cómo saber cuál pide tu motor. Explicado fácil.',
  h1 => 'Normas del aceite: API, ACEA, ILSAC y JASO explicadas',
  lead => 'Además de la viscosidad, cada envase trae unas siglas que dicen para qué motor está aprobado el aceite. Aprende a leerlas en dos minutos.',
  kw => 'norma API aceite, API SP, API SN, API CK-4, ACEA C3, ILSAC GF-6, JASO MA, qué significa API en el aceite',
  rel => ['/productos/aceites-carro/', '/productos/aceites-moto/'], wa => 'Hola, ¿qué norma de aceite pide mi vehículo?',
  faq => [['¿Qué significa API SP?', 'Es la categoría más reciente de API para motores a gasolina. Sirve también donde el manual pide categorías anteriores como SN o SM.'],
          ['¿Qué significa la «C» en API CK-4?', 'Las categorías que empiezan por C son para motores diésel; las que empiezan por S, para gasolina.'],
          ['¿Qué norma necesita una moto?', 'JASO MA o MA2 si tiene embrague húmedo (motos de cambios) y JASO MB si es scooter automática.']],
  body => <<'H' };
<h2>API: la más común en Colombia</h2>
<p>El Instituto Americano del Petróleo (API) clasifica los aceites con dos letras. La primera dice el tipo de motor y la segunda qué tan reciente es la norma:</p>
<table class="sv-tabla bl-tabla"><thead><tr><th>Sigla</th><th>Motor</th><th>Comentario</th></tr></thead><tbody>
<tr><td>API SP</td><td>Gasolina</td><td>La más reciente; cubre las anteriores (SN, SM, SL).</td></tr>
<tr><td>API SN</td><td>Gasolina</td><td>Muy común en el mercado.</td></tr>
<tr><td>API CK-4</td><td>Diésel</td><td>Servicio pesado moderno.</td></tr>
<tr><td>API CI-4</td><td>Diésel</td><td>Anterior a CK-4, aún muy usada.</td></tr>
</tbody></table>
<h2>ILSAC: ahorro de combustible</h2>
<p>ILSAC (por ejemplo <b>GF-6</b>) es una norma para carros a gasolina que pone énfasis en ahorro de combustible y protección. Es común en aceites 0W20 y 5W30 de carros japoneses, coreanos y americanos.</p>
<h2>ACEA: la norma europea</h2>
<p>Las marcas europeas suelen pedir ACEA. Las más vistas: <b>A3/B4</b> (gasolina y diésel de alto rendimiento) y <b>C2, C3</b> (motores con filtro de partículas o catalizadores sensibles, con bajas cenizas). Algunas marcas tienen además normas propias que aparecen en el envase.</p>
<bolt>Mi truco para no enredarme: S de «Spark» (chispa, gasolina) y C de «Compression» (diésel). ¡Con eso ya sabes la mitad!</bolt>
<h2>JASO: para motos</h2>
<ul>
<li><b>JASO MA / MA2</b>: motos con embrague húmedo (de cambios). Evita que el embrague patine.</li>
<li><b>JASO MB</b>: scooters con embrague seco.</li>
<li><b>JASO FC / FD</b>: aceites 2T.</li>
</ul>
<dato t="La regla de oro">Usa la norma que pide tu manual o una más reciente de la misma familia. Nunca una de otra familia (por ejemplo, un aceite solo diésel en un motor a gasolina).</dato>
<p>Mira las normas en cada producto de <a href="/productos/aceites-carro/">aceites para carro</a> y <a href="/productos/aceites-moto/">aceites para moto</a>.</p>
H

push @B, { slug => 'por-que-mi-motor-consume-aceite', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => '¿Por qué mi motor consume aceite? Causas y qué hacer',
  meta => 'Causas de que el motor gaste aceite (anillos, guías de válvulas, turbo, PCV, fugas), cuánto consumo es normal y qué hacer antes de que sea un daño mayor.',
  h1 => '¿Por qué mi motor consume aceite?',
  lead => 'Si cada vez que miras la varilla el nivel está más bajo, el aceite se está yendo por algún lado: o se quema o se sale. Te ayudamos a descubrir cuál.',
  kw => 'motor consume aceite, carro gasta aceite, por qué baja el aceite, humo azul escape, motor quema aceite',
  rel => ['/contacto/', '/cotizar/'], wa => 'Hola, mi carro está gastando aceite y quiero revisarlo.',
  faq => [['¿Es normal que un motor gaste algo de aceite?', 'Un consumo pequeño puede ser normal según el fabricante, sobre todo con kilometraje. Si tienes que completar más de un cuarto entre cambios, conviene revisarlo.'],
          ['¿Cómo sé si el aceite se quema o se sale?', 'Si hay manchas debajo del carro o el motor está untado, es una fuga. Si no hay manchas y sale humo azul por el escape, probablemente se quema.'],
          ['¿Un aceite más grueso soluciona el consumo?', 'A veces lo reduce en motores desgastados, pero no repara la causa. Primero hay que diagnosticar.']],
  body => <<'H' };
<h2>Dos caminos: se quema o se sale</h2>
<div class="bl-vs"><div><h3>Se quema</h3><ul><li>Humo azulado, sobre todo al arrancar o al acelerar después de bajar una pendiente.</li><li>Bujías con depósitos de aceite.</li><li>No hay manchas debajo del carro.</li></ul></div><div><h3>Se sale (fuga)</h3><ul><li>Manchas en el piso donde parqueas.</li><li>Motor untado de aceite.</li><li>Olor a aceite quemado si gotea sobre el escape.</li></ul></div></div>
<h2>Causas cuando se quema</h2>
<ul>
<li><b>Anillos gastados</b>: dejan pasar aceite a la cámara de combustión.</li>
<li><b>Retenes o guías de válvulas</b>: típico humo al arrancar.</li>
<li><b>Turbo con fugas internas</b>: humo azul y consumo rápido (<a href="/blog/aceite-para-motor-turbo/">cuidado del turbo</a>).</li>
<li><b>Válvula PCV tapada</b>: aumenta la presión en el cárter y empuja aceite a la admisión.</li>
<li><b>Exceso de aceite</b>: si se llena de más, el sobrante puede quemarse.</li>
</ul>
<bolt>Si tu carro está dejando «regalos» de aceite en el garaje, ¡no lo ignores! Una fuga pequeña hoy es un motor seco mañana.</bolt>
<h2>Qué hacer</h2>
<ol class="sv-pasos">
<li><b>Mide</b>: anota cuánto aceite completas y cada cuántos kilómetros.</li>
<li><b>Busca manchas</b> debajo del carro y revisa si el motor está untado.</li>
<li><b>Revisa la PCV</b> y que el nivel no esté por encima de MAX.</li>
<li><b>Diagnóstico</b>: si se quema, una prueba de compresión ayuda a saber si son anillos o válvulas.</li>
<li>Mientras tanto, <b>vigila el nivel cada semana</b> y no dejes que baje de MIN.</li>
</ol>
<dato t="Una ayuda temporal">En motores con desgaste, un aceite de alto kilometraje o un grado más de viscosidad puede reducir el consumo. Lee <a href="/blog/aceite-para-carro-de-alto-kilometraje/">aceite para alto kilometraje</a>.</dato>
<p>Si es una fuga, mira <a href="/blog/fuga-de-aceite-del-motor-que-hacer/">fuga de aceite: qué hacer</a>.</p>
H

push @B, { slug => 'fuga-de-aceite-del-motor-que-hacer', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => 'Fuga de aceite del motor: causas y qué hacer',
  meta => 'Manchas de aceite debajo del carro: de dónde salen las fugas más comunes (empaques, retenes, filtro, tapón del cárter) y qué hacer a tiempo.',
  h1 => 'Fuga de aceite del motor: causas y qué hacer',
  lead => 'Una mancha de aceite en el garaje es una alerta temprana. Encontrar el origen a tiempo evita quedarse sin aceite y daños mayores.',
  kw => 'fuga de aceite carro, mancha de aceite debajo del carro, empaque tapa válvulas, retén del cigüeñal fuga, carro bota aceite',
  rel => ['/contacto/', '/cotizar/'], wa => 'Hola, mi carro está botando aceite y quiero revisarlo.',
  faq => [['¿Puedo seguir manejando con una fuga de aceite?', 'Si es pequeña, con precaución y vigilando el nivel cada día. Si es grande o se prende el testigo de aceite, no lo manejes.'],
          ['¿Cómo sé si la mancha es aceite de motor?', 'El aceite de motor es café oscuro o negro y se siente grasoso. El refrigerante es verde, rosado o naranja; el líquido de frenos, amarillento; el ATF, rojizo.'],
          ['¿Un filtro mal puesto puede causar fuga?', 'Sí. Un filtro mal apretado, con el empaque viejo pegado o de referencia equivocada es una causa común de fuga después de un cambio.']],
  body => <<'H' };
<h2>Identifica qué está goteando</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Color de la mancha</th><th>Probable origen</th></tr></thead><tbody>
<tr><td>Café oscuro o negro, grasoso</td><td>Aceite de motor</td></tr>
<tr><td>Rojizo</td><td>ATF de caja automática o dirección hidráulica</td></tr>
<tr><td>Verde, rosado o naranja, olor dulce</td><td>Refrigerante</td></tr>
<tr><td>Amarillento, resbaloso</td><td>Líquido de frenos (¡revisa ya!)</td></tr>
<tr><td>Transparente, sin olor</td><td>Agua del aire acondicionado (normal)</td></tr>
</tbody></table>
<h2>Las fugas de aceite más comunes</h2>
<ul>
<li><b>Empaque de la tapa de válvulas</b>: arriba del motor; el aceite baja por los lados.</li>
<li><b>Empaque del cárter</b> y <b>tapón de drenaje</b>: debajo del motor.</li>
<li><b>Filtro de aceite</b>: mal apretado, empaque doble o referencia equivocada.</li>
<li><b>Retenes del cigüeñal</b> (adelante o atrás, entre motor y caja).</li>
<li><b>Sensor o bulbo de presión de aceite</b>.</li>
</ul>
<bolt>Truco de detective: pon un cartón limpio debajo del motor durante la noche. ¡La mancha te dice dónde está la fuga y de qué color es!</bolt>
<h2>Qué hacer</h2>
<ol class="sv-pasos">
<li>Revisa el nivel de aceite y completa si hace falta (<a href="/blog/como-revisar-el-nivel-de-aceite/">cómo hacerlo</a>).</li>
<li>Limpia la zona y observa después de andar unos días para encontrar el punto exacto.</li>
<li>Repara a tiempo: un empaque es mucho más barato que un motor sin aceite.</li>
</ol>
<dato t="Una ventaja de la succión">Con <a href="/blog/cambio-de-aceite-con-maquina-de-succion/">máquina de succión</a> no se destapa el tapón del cárter en cada cambio, lo que evita desgastar su rosca y su arandela con el tiempo.</dato>
<p>¿Ves manchas después de un cambio? Escríbenos y lo revisamos.</p>
H

push @B, { slug => 'cambio-de-aceite-con-maquina-de-succion', cat => 'Multiservicios JRG', fecha => '2026-12-03',
  title => 'Cambio de aceite con máquina de succión: cómo funciona',
  meta => 'Qué es el cambio de aceite con máquina de succión, cómo se hace por la bayoneta, sus ventajas frente al drenaje por el cárter y cuándo conviene cada uno.',
  h1 => 'Cambio de aceite con máquina de succión',
  lead => 'En Multiservicios JRG sacamos el aceite viejo con una bomba de succión por el tubo de la varilla. Te contamos cómo funciona y por qué lo hacemos así.',
  kw => 'cambio de aceite con succión, máquina de succión aceite, extracción de aceite por bayoneta, cambio de aceite sin bajar el tapón, succión vs drenaje',
  rel => ['/cambio-de-aceite-bogota/', '/cotizar/'], wa => 'Hola, quiero cotizar un cambio de aceite con succión.',
  faq => [['¿La succión saca todo el aceite?', 'Cuando la sonda llega al fondo del cárter y el aceite está tibio, se extrae prácticamente todo el aceite usado, de forma similar al drenaje por el tapón.'],
          ['¿Sirve para todos los vehículos?', 'Para la gran mayoría. En algunos motores el tubo de la varilla no llega al fondo; en esos casos se hace por el tapón del cárter.'],
          ['¿Qué ventajas tiene?', 'No se desmonta nada por debajo, no se desgasta la rosca del tapón, no hay regueros y el servicio es más rápido.']],
  body => <<'H' };
<h2>Cómo funciona</h2>
<ol class="sv-pasos">
<li><b>Calentamos un poco el motor</b> para que el aceite fluya mejor.</li>
<li><b>Metemos una sonda delgada</b> por el tubo de la varilla (la bayoneta) hasta el fondo del cárter.</li>
<li><b>La máquina aspira el aceite usado</b> a un tanque cerrado, sin regueros.</li>
<li><b>Cambiamos el filtro</b> y ponemos el aceite nuevo en la cantidad exacta.</li>
<li><b>Verificamos el nivel</b> con la varilla y guardamos el cambio con tu placa.</li>
</ol>
<h2>Succión vs. drenaje por el cárter</h2>
<div class="bl-vs"><div><h3>Máquina de succión</h3><ul><li>No se toca el tapón del cárter: cero riesgo de rosca barrida.</li><li>Limpio, sin goteos.</li><li>Más rápido.</li></ul></div><div><h3>Drenaje por el tapón</h3><ul><li>Método tradicional.</li><li>Necesario si la sonda no llega al fondo.</li><li>Cada destapada desgasta la rosca y la arandela.</li></ul></div></div>
<bolt>¡Me encanta el sonido de la máquina de succión! Es como cuando me tomo el agua con ganas: rápido y sin regar nada.</bolt>
<h2>¿Y la suciedad del fondo?</h2>
<p>Con el aceite tibio, la suciedad está en suspensión y sale con el aceite. Lo que de verdad limpia el motor es cambiar el aceite a tiempo, con su filtro, para que no se formen lodos.</p>
<dato t="Mano de obra gratis">Con el cambio completo (aceite, filtro de aceite y filtro de aire), la mano de obra no tiene costo.</dato>
<p>Conoce el servicio en <a href="/cambio-de-aceite-bogota/">cambio de aceite en Bogotá</a> o cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'manejar-en-bogota-y-el-aceite-del-motor', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => 'Trancón, altura y frío: cómo afecta Bogotá a tu motor',
  meta => 'Por qué manejar en Bogotá es servicio severo para el motor: trancones, trayectos cortos, altura de 2.600 m y mañanas frías. Qué hacer con el aceite.',
  h1 => 'Trancón, altura y frío: cómo afecta Bogotá a tu motor',
  lead => 'Bogotá es dura para los motores. Entender por qué te ayuda a elegir bien el aceite y a no estirar los cambios.',
  kw => 'manejar en Bogotá motor, servicio severo, trancón aceite motor, altura Bogotá motor, aceite clima frío Bogotá',
  rel => ['/cambio-de-aceite-bogota/', '/cotizar/'], wa => 'Hola, manejo mucho en trancón y quiero cotizar el cambio de aceite.',
  faq => [['¿Qué es servicio severo?', 'Es el uso que más exige al motor: trancones, trayectos cortos, polvo, carga, remolque o muchas horas de motor encendido. Los manuales piden intervalos más cortos en ese caso.'],
          ['¿La altura de Bogotá afecta al motor?', 'Sí: el aire tiene menos oxígeno, el motor pierde algo de potencia y el agua hierve a unos 91 °C, por eso el refrigerante es clave.'],
          ['¿El frío de la mañana desgasta el motor?', 'El arranque en frío es el momento de más desgaste. Un aceite con buen número en frío (la W) llega más rápido a todas las piezas.']],
  body => <<'H' };
<h2>Cuatro enemigos del motor en Bogotá</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Trancón</span><b>Ralentí largo</b><small>horas de motor sin kilómetros</small></div>
<div class="bl-card"><span class="bl-tag semi">Trayectos cortos</span><b>Motor frío</b><small>humedad y combustible en el aceite</small></div>
<div class="bl-card"><span class="bl-tag sint">Altura</span><b>2.600 m</b><small>menos oxígeno, agua hierve a ~91 °C</small></div>
</div>
<h2>Trancón: el motor trabaja aunque no avances</h2>
<p>Una hora de trancón puede sumar pocos kilómetros, pero el motor estuvo encendido, caliente y con el ventilador trabajando. El aceite se degrada por horas de uso, no solo por kilómetros. Por eso los taxis y vehículos de trabajo se consideran servicio severo.</p>
<h2>Trayectos cortos: el enemigo silencioso</h2>
<p>Si sales a hacer vueltas de 10 minutos, el motor nunca alcanza su temperatura. El vapor de agua y restos de combustible se quedan en el aceite y forman lodo. Una vez a la semana, conviene un recorrido más largo.</p>
<bolt>¡Yo también me pongo de mal humor en los trancones! Pero tu motor no se queja: solo envejece el aceite más rápido. Por eso no estires el cambio.</bolt>
<h2>Altura y frío</h2>
<ul>
<li>Con menos presión atmosférica, el refrigerante debe estar en buen estado para que el motor no se recaliente (<a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante en Bogotá</a>).</li>
<li>Las mañanas de 6 a 8 °C hacen que el arranque sea más exigente: un aceite con buen grado en frío ayuda (<a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa la W</a>).</li>
</ul>
<dato t="Qué hacer">Cumple los intervalos del taller sin estirarlos: mineral 5.000 km, semisintético 7.000 km, sintético 10.000 km. Si tu carro anda poco, contrólalo por fecha.</dato>
<p>Cotiza tu cambio en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'revision-antes-de-un-viaje-largo', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => 'Revisión antes de un viaje por carretera: lista completa',
  meta => 'Qué revisar antes de salir de viaje: aceite, refrigerante, frenos, llantas, filtros, luces y batería. Lista práctica para viajar seguro desde Bogotá.',
  h1 => 'Qué revisar antes de un viaje largo por carretera',
  lead => 'Salir de Bogotá implica subidas, bajadas largas y calor en tierra caliente. Una revisión de 20 minutos antes de viajar evita la mayoría de varadas.',
  kw => 'revisión antes de viajar, revisar carro antes de viaje, cambio de aceite antes de viajar, lista revisión carro carretera, viaje puente festivo carro',
  rel => ['/cotizar/', '/liquidos/', '/contacto/'], wa => 'Hola, voy a viajar y quiero revisar el carro.',
  faq => [['¿Debo cambiar el aceite antes de viajar?', 'Si te falta poco para el cambio (o el viaje te haría pasarte), hazlo antes de salir. Si acabas de cambiarlo, basta con revisar el nivel.'],
          ['¿Qué es lo más importante de revisar?', 'Aceite, refrigerante, líquido de frenos, llantas (presión y labrado) y luces.'],
          ['¿Por qué revisar los frenos antes de viajar?', 'Las bajadas largas que salen de Bogotá calientan mucho los frenos. Un líquido de frenos viejo puede hervir y perder eficacia.']],
  body => <<'H' };
<h2>Lista de revisión</h2>
<ol class="sv-pasos">
<li><b>Aceite</b>: nivel entre MIN y MAX. Si el cambio está cerca, hazlo antes de salir (<a href="/blog/como-revisar-el-nivel-de-aceite/">cómo revisar el nivel</a>).</li>
<li><b>Refrigerante</b>: nivel con el motor frío y sin fugas (<a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante</a>).</li>
<li><b>Frenos</b>: pastillas y líquido; el pedal debe sentirse firme (<a href="/blog/cambio-de-liquido-de-frenos/">líquido de frenos</a>).</li>
<li><b>Llantas</b>: presión en frío (incluido el repuesto) y labrado suficiente.</li>
<li><b>Luces</b>: altas, bajas, direccionales, stop y reversa.</li>
<li><b>Plumillas</b> y agua del limpiaparabrisas.</li>
<li><b>Batería</b>: bornes limpios y arranque firme.</li>
<li><b>Filtro de aire</b>: limpio, para no perder fuerza en las subidas.</li>
<li><b>Kit de carretera</b>: botiquín, extintor, tacos, chaleco, herramienta y gato.</li>
</ol>
<bolt>¡A mí me encantan los paseos! Pero antes de subirme al carro, me gusta que lo revisen. Así el viaje es puro disfrute y nada de varadas.</bolt>
<h2>Durante el viaje</h2>
<ul>
<li>En bajadas largas, usa el freno de motor (una marcha más baja) para no recalentar los frenos.</li>
<li>Mira la aguja de temperatura en las subidas.</li>
<li>Si el carro lleva carga, revisa la presión de llantas recomendada para carga.</li>
</ul>
<dato t="Puentes festivos">Antes de los puentes el taller se llena. Agenda tu revisión o tu cambio con anticipación en la página.</dato>
<p>Cotiza tu cambio de aceite en el <a href="/cotizar/">cotizador</a> o los <a href="/liquidos/">líquidos</a> que necesites.</p>
H

push @B, { slug => 'que-incluye-un-cambio-de-aceite-completo', cat => 'Multiservicios JRG', fecha => '2026-12-03',
  title => '¿Qué incluye un cambio de aceite completo?',
  meta => 'Qué es el cambio de aceite completo: aceite, filtro de aceite y filtro de aire, revisión de niveles y registro. Por qué la mano de obra sale gratis.',
  h1 => '¿Qué incluye un cambio de aceite completo?',
  lead => 'No todos los «cambios de aceite» son iguales. Te contamos qué hacemos en un cambio completo y qué deberías exigir en cualquier taller.',
  kw => 'cambio de aceite completo, qué incluye cambio de aceite, cambio de aceite y filtros, mano de obra gratis cambio de aceite, paquete cambio de aceite',
  rel => ['/cotizar/', '/cambio-de-aceite-bogota/', '/servicios/cambio-de-filtros/'], wa => 'Hola, quiero cotizar el cambio de aceite completo.',
  faq => [['¿Qué es el cambio completo?', 'Aceite nuevo, filtro de aceite y filtro de aire. Con esos tres, en Multiservicios JRG la mano de obra es gratis.'],
          ['¿Revisan otros niveles?', 'Sí: refrigerante, líquido de frenos, hidráulico y lo que el vehículo necesite, para avisarte a tiempo.'],
          ['¿Cuánto se demora?', 'Normalmente entre 30 y 45 minutos, según el vehículo y si se cambian filtros.']],
  body => <<'H' };
<h2>Los tres elementos del cambio completo</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">1</span><b>Aceite nuevo</b><small>de la viscosidad correcta</small></div>
<div class="bl-card"><span class="bl-tag semi">2</span><b>Filtro de aceite</b><small>siempre nuevo</small></div>
<div class="bl-card"><span class="bl-tag sint">3</span><b>Filtro de aire</b><small>para que el motor respire</small></div>
</div>
<p>Con estos tres, en Multiservicios JRG <b>la mano de obra es gratis</b>.</p>
<h2>Paso a paso</h2>
<ol class="sv-pasos">
<li>Verificamos el vehículo y el aceite que lleva (o te ayudamos a elegir).</li>
<li>Sacamos el aceite viejo con <a href="/blog/cambio-de-aceite-con-maquina-de-succion/">máquina de succión</a>.</li>
<li>Cambiamos el filtro de aceite y el filtro de aire.</li>
<li>Ponemos el aceite nuevo en la cantidad exacta y verificamos el nivel.</li>
<li>Revisamos niveles de refrigerante, frenos e hidráulico, y te contamos lo que vimos.</li>
<li>Guardamos el cambio con tu placa: aceite, filtros, kilometraje y próximo cambio.</li>
</ol>
<bolt>Yo superviso el paso 6 personalmente: ¡que ningún cambio se quede sin anotar en la tarjeta!</bolt>
<h2>Lo que deberías exigir en cualquier taller</h2>
<ul>
<li>Ver el aceite que te ponen (marca, viscosidad y norma).</li>
<li>Filtro de aceite nuevo, con la referencia correcta.</li>
<li>Un registro del cambio con kilometraje.</li>
</ul>
<dato t="¿Y el filtro de combustible?">No va en cada cambio; se cambia según el manual (lee <a href="/blog/filtro-de-combustible-y-trampa-de-agua/">filtro de combustible</a>). Te avisamos cuando toque.</dato>
<p>Cotiza tu cambio completo en el <a href="/cotizar/">cotizador</a>: el filtro más usado para tu modelo sale marcado por defecto.</p>
H

push @B, { slug => 'errores-comunes-al-cambiar-el-aceite', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => '8 errores comunes al cambiar el aceite (y cómo evitarlos)',
  meta => 'Errores frecuentes en el cambio de aceite: viscosidad equivocada, no cambiar el filtro, llenar de más, estirar el intervalo y más. Cómo evitarlos.',
  h1 => '8 errores comunes al cambiar el aceite',
  lead => 'Un cambio de aceite mal hecho puede ser peor que no hacerlo. Estos son los errores que más vemos llegar al taller.',
  kw => 'errores cambio de aceite, cambio de aceite mal hecho, aceite equivocado, exceso de aceite motor, cambiar aceite sin filtro',
  rel => ['/cotizar/'], wa => 'Hola, quiero hacer bien el cambio de aceite de mi carro.',
  faq => [['¿Qué pasa si le pongo la viscosidad equivocada?', 'Un aceite más grueso tarda en llegar en el arranque; uno más delgado de lo indicado puede no proteger bien con el motor caliente. Usa la del manual.'],
          ['¿Qué pasa si echo aceite de más?', 'El cigüeñal lo bate y forma espuma; puede subir la presión, dañar retenes y quemarse aceite.'],
          ['¿Puedo cambiar el filtro cada dos cambios?', 'No es recomendable: el filtro viejo contamina el aceite nuevo.']],
  body => <<'H' };
<div class="bl-mitos">
<div><h2>1. Usar la viscosidad equivocada</h2><p>Ponerle 20W50 a un motor que pide 5W30 «para que proteja más» es un error frecuente. Usa la del manual (<a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa la viscosidad</a>).</p></div>
<div><h2>2. No cambiar el filtro</h2><p>El filtro viejo guarda aceite sucio. Siempre filtro nuevo (<a href="/blog/filtro-de-aceite-cuando-cambiarlo/">más sobre el filtro</a>).</p></div>
<div><h2>3. Llenar de más</h2><p>Más aceite no es mejor. Debe quedar entre MIN y MAX, cerca del máximo.</p></div>
<div><h2>4. Quedarse corto</h2><p>Comprar un galón cuando el motor lleva 4 1/2 cuartos deja el nivel bajo. Pregunta cuántos cuartos lleva tu carro (<a href="/blog/cuantos-cuartos-de-aceite-lleva-mi-carro/">aquí te explicamos</a>).</p></div>
<div><h2>5. Estirar el intervalo</h2><p>«Le meto 2.000 km más» es el error más caro a largo plazo. Respeta el intervalo del tipo de aceite.</p></div>
<div><h2>6. Olvidar el tiempo</h2><p>Un carro que anda poco igual necesita cambio por fecha: el aceite se oxida aunque no ruede.</p></div>
<div><h2>7. Aceite sin norma</h2><p>Un aceite sin norma API (o JASO en motos) en el envase no garantiza protección. Desconfía de lo demasiado barato.</p></div>
<div><h2>8. Apretar mal filtro o tapón</h2><p>Muy flojo, fuga; muy apretado, rosca dañada o empaque mordido. Por eso preferimos la <a href="/blog/cambio-de-aceite-con-maquina-de-succion/">succión</a>, que no toca el tapón.</p></div>
</div>
<bolt>El error número 9 es mío: comerme la galleta antes de terminar el truco. ¡Pero ese no le hace daño a ningún motor!</bolt>
<dato t="La fórmula correcta">Aceite con la viscosidad y norma del manual + filtro nuevo + cantidad exacta + cambio a tiempo + registro con kilometraje.</dato>
<p>Haz tu cambio sin errores: cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'aceite-5w30-para-que-carros-sirve', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite 5W30: para qué carros sirve y cuándo usarlo',
  meta => 'Qué significa el aceite 5W30, para qué carros sirve, si es sintético, cada cuánto cambiarlo y si puedo reemplazarlo por 10W30 o 20W50.',
  h1 => 'Aceite 5W30: para qué carros sirve',
  lead => 'El 5W30 es una de las viscosidades más pedidas por los carros modernos. Te explicamos cuándo lo necesita tu motor y cuándo no.',
  kw => 'aceite 5W30, para qué sirve el aceite 5W30, 5W30 sintético, 5W30 o 10W30, aceite 5W30 precio Bogotá',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, mi carro usa 5W30 y quiero cotizar el cambio.',
  faq => [['¿El 5W30 es sintético?', 'Casi siempre es sintético o de base sintética. En el taller lo controlamos como sintético: cada 10.000 km o una vez al año.'],
          ['¿Puedo poner 10W30 en lugar de 5W30?', 'Si el manual pide 5W30, lo correcto es 5W30. Algunos manuales aceptan varias viscosidades según el clima; revisa el tuyo.'],
          ['¿Puedo poner 5W30 en un carro que pide 20W50?', 'No es recomendable en motores diseñados para aceites gruesos, sobre todo si tienen kilometraje: puede aumentar el consumo.']],
  body => <<'H' };
<h2>Cómo se lee</h2>
<p><b>5W</b>: fluye muy bien en frío, llega rápido a todo el motor al arrancar. <b>30</b>: espesor medio con el motor caliente. Es un aceite pensado para motores modernos de tolerancias finas.</p>
<h2>¿Qué carros lo usan?</h2>
<ul>
<li>Muchos carros a gasolina de los últimos años (compactos, sedanes, SUV).</li>
<li>Motores turbo de gasolina (<a href="/blog/aceite-para-motor-turbo/">aceite para turbo</a>).</li>
<li>Algunos diésel modernos con norma ACEA C3 (5W30 «low SAPS»).</li>
</ul>
<p>La forma segura de saberlo: el manual o la tapa de llenado del aceite. También puedes elegir tu modelo en el <a href="/cotizar/">cotizador</a>.</p>
<bolt>¡El 5W30 es como mi agua fresca en la mañana: llega rápido a todos lados! Por eso los motores modernos lo piden.</bolt>
<h2>Cada cuánto se cambia</h2>
<p>En el taller lo controlamos como sintético: <b>cada 10.000 km o una vez al año</b>. Si tu carro hace servicio severo (trancón, trayectos cortos, taxi), no estires el intervalo.</p>
<h2>Norma: el otro dato importante</h2>
<p>Dos aceites 5W30 pueden ser distintos: uno API SP para gasolina, otro ACEA C3 para diésel con filtro de partículas. Mira la norma que pide tu manual (<a href="/blog/normas-api-acea-jaso-que-significan/">normas explicadas</a>).</p>
<dato t="En la tienda">Mobil Super 3000, Chevron Supreme y otras marcas en 5W30, en cuarto y galón. Míralos en <a href="/productos/aceites-carro/">aceites para carro</a>.</dato>
H

push @B, { slug => 'aceite-20w50-cuando-usarlo', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite 20W50: cuándo usarlo y para qué motores',
  meta => 'Para qué sirve el aceite 20W50, en qué carros y motos se usa, si es mineral, cada cuánto cambiarlo y en qué motores NO conviene.',
  h1 => 'Aceite 20W50: cuándo usarlo',
  lead => 'El 20W50 es el aceite más tradicional en Colombia. Es ideal para muchos motores… y una mala idea para otros.',
  kw => 'aceite 20W50, para qué sirve el aceite 20W50, 20W50 mineral, 20W50 moto, 20W50 carro con kilometraje',
  rel => ['/productos/aceites-carro/', '/productos/aceites-moto/'], wa => 'Hola, ¿el 20W50 le sirve a mi vehículo?',
  faq => [['¿El 20W50 es mineral?', 'Normalmente sí. En el taller lo controlamos como mineral: cada 5.000 km o cada 3 a 4 meses.'],
          ['¿Sirve el 20W50 para moto?', 'Muchas motos de trabajo lo usan, pero debe ser aceite para moto con norma JASO MA, no aceite de carro.'],
          ['¿Puedo usar 20W50 en un carro moderno?', 'Si el manual pide 0W20 o 5W30, no: puede afectar la lubricación en el arranque y sistemas como la distribución variable.']],
  body => <<'H' };
<h2>Cómo se lee</h2>
<p><b>20W</b>: más espeso en frío que un 5W o 10W. <b>50</b>: mucho cuerpo con el motor caliente. Es un aceite que forma una película gruesa, útil cuando el motor tiene más holgura.</p>
<h2>Dónde funciona bien</h2>
<ul>
<li><b>Carros carburados y de diseño antiguo</b> (<a href="/blog/aceite-para-carros-viejos-y-carburados/">aceite para carros viejos</a>).</li>
<li><b>Motores con kilometraje</b> que piden viscosidades altas o consumen algo de aceite.</li>
<li><b>Motos de trabajo</b>, con aceite de moto JASO MA (<a href="/blog/aceite-para-motos-de-trabajo-y-domicilios/">motos de trabajo</a>).</li>
</ul>
<h2>Dónde NO conviene</h2>
<ul>
<li>Motores modernos que piden 0W20, 5W30 o 5W40.</li>
<li>Motores con distribución variable o turbo que exigen aceite delgado.</li>
<li>Carros en garantía con otra viscosidad en el manual.</li>
</ul>
<bolt>El 20W50 es como mi buzo grueso: ¡perfecto para el frío y para perros veteranos! Pero a un cachorro moderno lo acalora.</bolt>
<h2>Cada cuánto</h2>
<p>Como mineral: <b>cada 5.000 km o cada 3 a 4 meses</b>. Sellado o <a href="/blog/aceite-sellado-o-a-granel/">a granel</a>, la regla es la misma.</p>
<dato t="Marcas en la tienda">Terpel, Mobil Super 1000, Chevron Supreme, Havoline y más en 20W50, para carro y para moto. Míralos en <a href="/productos/aceites-carro/">aceites para carro</a>.</dato>
H

push @B, { slug => 'aceite-10w30-o-10w40-diferencias', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite 10W30 o 10W40: diferencias y cuál elegir',
  meta => 'Diferencias entre aceite 10W30 y 10W40, para qué carros sirve cada uno, si son semisintéticos y cada cuánto cambiarlos.',
  h1 => 'Aceite 10W30 o 10W40: ¿cuál elegir?',
  lead => 'Son dos de las viscosidades más comunes en carros de uso diario. Se parecen mucho, pero no son intercambiables en todos los motores.',
  kw => 'aceite 10W30, aceite 10W40, diferencia 10W30 y 10W40, 10W30 semisintético, qué aceite es mejor 10W30 o 10W40',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, ¿mi carro usa 10W30 o 10W40?',
  faq => [['¿Cuál es la diferencia entre 10W30 y 10W40?', 'En frío se comportan igual (10W). Con el motor caliente, el 10W40 es un poco más espeso que el 10W30.'],
          ['¿Son semisintéticos?', 'Muchos lo son. En el taller los controlamos como semisintéticos: cada 7.000 km o cada 7 a 9 meses.'],
          ['¿Puedo cambiar de 10W30 a 10W40?', 'Si el manual acepta ambos, sí. En motores con kilometraje que gastan un poco de aceite, a veces se pasa a 10W40.']],
  body => <<'H' };
<h2>La diferencia en una tabla</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th></th><th>10W30</th><th>10W40</th></tr></thead><tbody>
<tr><td><b>En frío</b></td><td>Igual (10W)</td><td>Igual (10W)</td></tr>
<tr><td><b>En caliente</b></td><td>Un poco más delgado</td><td>Un poco más grueso</td></tr>
<tr><td><b>Uso típico</b></td><td>Carros de uso diario, muchos japoneses, coreanos y americanos</td><td>Carros europeos de algunos años, motores con kilometraje</td></tr>
<tr><td><b>Intervalo en el taller</b></td><td>7.000 km / 7–9 meses</td><td>7.000 km / 7–9 meses</td></tr>
</tbody></table>
<h2>¿Cuál elegir?</h2>
<p>El que diga tu manual. Muchos manuales aceptan más de una viscosidad según la temperatura ambiente; en Bogotá cualquiera de las dos suele funcionar si el manual las permite. Si tu motor tiene muchos kilómetros y gasta algo de aceite, el 10W40 puede ayudar a reducir el consumo.</p>
<bolt>10W30 o 10W40… ¡es como elegir entre galleta de pollo o de carne! Las dos son buenas si son las que me recomendó el veterinario, es decir, el manual.</bolt>
<dato t="Marcas en la tienda">Castrol GTX, Havoline, Shell Helix HX7, Mobil Super 2000 y más. Míralos en <a href="/productos/aceites-carro/">aceites para carro</a> y lee <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa la viscosidad</a>.</dato>
<p>Cotiza con tu modelo en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'marcas-de-aceite-de-motor-en-colombia', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Marcas de aceite de motor en Colombia: cómo elegir',
  meta => 'Mobil, Castrol, Terpel, Chevron, Havoline, Shell, ACDelco, Liqui Moly, Motul: cómo elegir marca de aceite sin dejarte llevar solo por el nombre.',
  h1 => 'Marcas de aceite de motor en Colombia: cómo elegir',
  lead => '¿Cuál es la mejor marca de aceite? La pregunta más común en el taller tiene una respuesta sencilla: la mejor es la que cumple lo que pide tu motor.',
  kw => 'mejor marca de aceite, marcas de aceite Colombia, aceite Mobil, aceite Castrol, aceite Terpel, aceite Chevron, aceite Havoline',
  rel => ['/productos/aceites-carro/', '/productos/aceites-moto/'], wa => 'Hola, ¿qué marca de aceite me recomiendan para mi carro?',
  faq => [['¿Cuál es la mejor marca de aceite?', 'No hay una sola. Las marcas reconocidas fabrican aceites que cumplen normas internacionales. Lo importante es la viscosidad y la norma que pide tu motor.'],
          ['¿Puedo cambiar de marca de aceite?', 'Sí, mientras mantengas la viscosidad y la norma correctas.'],
          ['¿Qué marcas tienen en Multiservicios JRG?', 'Mobil, Terpel, Chevron, Havoline, Castrol, Shell, ACDelco, Liqui Moly, Motul y más, para carro y moto.']],
  body => <<'H' };
<h2>Lo que de verdad importa</h2>
<ol class="sv-pasos">
<li><b>La viscosidad</b> que pide tu motor (5W30, 10W30, 20W50…).</li>
<li><b>La norma</b> en el envase (API, ACEA, JASO) igual o superior a la del manual.</li>
<li><b>El tipo</b>: mineral, semisintético o sintético.</li>
<li><b>El intervalo</b>: que lo cambies a tiempo.</li>
</ol>
<p>Con esos cuatro puntos cumplidos, la marca pasa a ser una preferencia personal, de precio o de disponibilidad.</p>
<bolt>Yo tengo marca favorita de galletas, ¡pero lo que me mantiene sano es comer a mis horas! Con el aceite pasa igual: la clave es cambiarlo a tiempo.</bolt>
<h2>Marcas que manejamos</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Carro</span><b>Mobil · Terpel · Chevron</b><small>Havoline · Castrol · Shell · ACDelco</small></div>
<div class="bl-card"><span class="bl-tag semi">Moto</span><b>Motul · Castrol · Mobil</b><small>Liqui Moly · Shell · Terpel</small></div>
<div class="bl-card"><span class="bl-tag sint">Diésel</span><b>Delvac · Delo · Rimula</b><small>ACDelco · Castrol · Terpel</small></div>
</div>
<h2>Cuidado con las imitaciones</h2>
<p>Compra en sitios confiables. Revisa que el envase tenga sello, lote, norma y fecha, y desconfía de precios demasiado bajos para una marca reconocida.</p>
<dato t="Compara precios">En la tienda ves el precio de cada aceite por cuarto y por galón. Y en el <a href="/cotizar/">cotizador</a> comparas lo que te costaría el cambio con distintas marcas.</dato>
<p>Mira todos los <a href="/productos/aceites-carro/">aceites para carro</a> y <a href="/productos/aceites-moto/">aceites para moto</a>.</p>
H

push @B, { slug => 'color-del-aceite-que-significa', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => 'Color del aceite del motor: qué significa cada uno',
  meta => 'Aceite color miel, negro, lechoso, con brillo metálico u olor a gasolina: qué significa el color del aceite del motor y cuándo preocuparse.',
  h1 => 'El color del aceite del motor: qué significa',
  lead => 'Al revisar la varilla, el color y la textura del aceite te dan pistas sobre la salud de tu motor. Aprende a leerlas.',
  kw => 'color del aceite del motor, aceite negro motor, aceite lechoso, aceite con agua, aceite olor a gasolina',
  rel => ['/cotizar/', '/contacto/'], wa => 'Hola, el aceite de mi carro tiene un color raro.',
  faq => [['¿El aceite negro es malo?', 'No necesariamente: los detergentes atrapan la suciedad y lo oscurecen. En diésel se pone negro muy rápido. Guíate por el kilometraje.'],
          ['¿Qué significa el aceite lechoso?', 'Aceite color café con leche puede indicar refrigerante mezclado con el aceite (por ejemplo, empaque de culata). Hay que revisarlo pronto.'],
          ['¿Por qué el aceite huele a gasolina?', 'Puede haber dilución por combustible: trayectos muy cortos, inyectores goteando o mezcla rica. El aceite pierde viscosidad.']],
  body => <<'H' };
<h2>La guía de colores</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Lo que ves</th><th>Qué puede significar</th><th>Qué hacer</th></tr></thead><tbody>
<tr><td>Color miel, transparente</td><td>Aceite nuevo o reciente</td><td>Nada, ¡todo bien!</td></tr>
<tr><td>Café a negro, fluido</td><td>Aceite trabajando (normal)</td><td>Cambia según el kilometraje</td></tr>
<tr><td>Negro y espeso, como alquitrán</td><td>Aceite vencido, posible lodo</td><td>Cambio pronto</td></tr>
<tr><td>Lechoso, café con leche</td><td>Refrigerante o mucha humedad en el aceite</td><td>Revisión del motor</td></tr>
<tr><td>Con brillo metálico</td><td>Partículas de desgaste</td><td>Revisión del motor</td></tr>
<tr><td>Olor a gasolina</td><td>Dilución por combustible</td><td>Cambio y revisar la causa</td></tr>
</tbody></table>
<bolt>Mi nariz es muy buena… ¡y la tuya también sirve! Si el aceite huele a gasolina o a quemado, algo no anda bien.</bolt>
<h2>Un caso especial: el lechoso en carros que andan poco</h2>
<p>En carros que hacen trayectos muy cortos en clima frío, a veces aparece una espuma blanquecina en la tapa de llenado por condensación de humedad. Si solo está en la tapa y el aceite de la varilla se ve normal, un recorrido largo suele ayudar. Si el aceite de la varilla está lechoso o baja el refrigerante, hay que revisar el motor.</p>
<dato t="Cómo mirarlo bien">Saca la varilla, pon una gota sobre un papel blanco y mírala a la luz: verás mejor el color, las partículas y la mancha de agua si la hay. Paso a paso en <a href="/blog/como-revisar-el-nivel-de-aceite/">cómo revisar el nivel</a>.</dato>
<p>¿Dudas con lo que viste? Escríbenos por WhatsApp con una foto de la varilla.</p>
H

push @B, { slug => 'lavado-de-motor-flushing-sirve', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => 'Lavado interno del motor (flushing): ¿sirve o no?',
  meta => 'Qué es el flushing o lavado interno del motor antes del cambio de aceite, cuándo puede servir, sus riesgos y qué alternativa es más segura.',
  h1 => 'Lavado interno del motor (flushing): ¿sirve?',
  lead => 'Algunos talleres ofrecen «lavar el motor por dentro» antes del cambio de aceite. ¿Es necesario? Depende del motor, y no siempre es buena idea.',
  kw => 'flushing motor, lavado interno del motor, limpiar motor por dentro, lodo en el motor, aditivo limpiador motor',
  rel => ['/productos/aditivos/', '/cotizar/'], wa => 'Hola, ¿mi motor necesita lavado interno?',
  faq => [['¿Qué es el flushing?', 'Un líquido limpiador que se agrega al aceite viejo, se deja trabajar unos minutos con el motor en ralentí y se saca junto con el aceite antes de poner el nuevo.'],
          ['¿Es necesario en cada cambio?', 'No. En un motor que siempre ha tenido sus cambios a tiempo no hace falta.'],
          ['¿Tiene riesgos?', 'En motores con mucho lodo o mucho kilometraje, puede desprender depósitos que tapen conductos o el colador de la bomba. Debe evaluarlo un mecánico.']],
  body => <<'H' };
<h2>Qué es</h2>
<p>El flushing es un producto limpiador que se añade al aceite viejo justo antes del cambio. Con el motor en ralentí unos minutos, disuelve parte de los depósitos, que salen con el aceite usado.</p>
<h2>Cuándo puede servir</h2>
<ul>
<li>Motores con historial de cambios atrasados y algo de lodo.</li>
<li>Al cambiar de un aceite de baja calidad a uno mejor.</li>
<li>Vehículos usados cuyo mantenimiento anterior no conoces.</li>
</ul>
<h2>Cuándo NO conviene</h2>
<ul>
<li>Motores que siempre tuvieron sus cambios a tiempo: no lo necesitan.</li>
<li>Motores muy desgastados o con mucho lodo endurecido: los depósitos que se desprenden pueden tapar el colador de la bomba de aceite.</li>
<li>Si el fabricante lo desaconseja.</li>
</ul>
<bolt>¡Bañarse está bien, pero no todos los días! Al motor le pasa igual: el mejor «lavado» es cambiarle el aceite a tiempo.</bolt>
<h2>La alternativa más segura</h2>
<p>En motores con lodo, muchas veces es mejor hacer <b>dos cambios seguidos con intervalo corto</b>: los detergentes del aceite nuevo limpian de forma gradual, sin desprender todo de golpe.</p>
<dato t="Antes de decidir">Pide que te muestren el estado del motor (tapa de llenado, varilla). Y no confundas el flushing con los aditivos que se dejan dentro del aceite hasta el próximo cambio.</dato>
<p>Mira los <a href="/productos/aditivos/">aditivos</a> que manejamos o lee <a href="/blog/que-pasa-si-no-cambio-el-aceite/">qué pasa si no cambias el aceite</a>.</p>
H

push @B, { slug => 'mantenimiento-preventivo-por-kilometraje', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => 'Mantenimiento preventivo por kilometraje: tabla guía',
  meta => 'Qué mantenimiento hacer a tu carro cada 5.000, 10.000, 20.000, 40.000 y 60.000 km: aceite, filtros, frenos, refrigerante, valvulina y más.',
  h1 => 'Mantenimiento preventivo por kilometraje: tabla guía',
  lead => 'El cambio de aceite es el centro del mantenimiento, pero no es lo único. Esta tabla te ayuda a saber qué revisar en cada etapa.',
  kw => 'mantenimiento preventivo carro, mantenimiento por kilometraje, tabla mantenimiento carro, mantenimiento 10.000 km, mantenimiento 40.000 km',
  rel => ['/servicios/', '/liquidos/', '/cotizar/'], wa => 'Hola, quiero saber qué mantenimiento le toca a mi carro.',
  faq => [['¿Qué incluye el mantenimiento de 10.000 km?', 'Normalmente cambio de aceite y filtro de aceite, revisión o cambio del filtro de aire y revisión de niveles y frenos. Depende del manual.'],
          ['¿Cada cuánto se cambia el líquido de frenos?', 'La mayoría de fabricantes recomiendan cada 2 años, sin importar el kilometraje.'],
          ['¿La tabla aplica a todos los carros?', 'Es una guía general. El plan exacto está en el manual de tu vehículo.']],
  body => <<'H' };
<h2>La tabla guía</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Cuándo</th><th>Qué hacer</th></tr></thead><tbody>
<tr><td><b>Cada semana</b></td><td>Nivel de aceite, presión de llantas, luces.</td></tr>
<tr><td><b>Cada cambio de aceite</b> (5.000 / 7.000 / 10.000 km según el aceite)</td><td>Aceite y filtro de aceite; revisar filtro de aire, niveles de refrigerante, frenos e hidráulico.</td></tr>
<tr><td><b>Cada 1 a 2 cambios</b></td><td>Filtro de aire (más seguido con polvo).</td></tr>
<tr><td><b>Cada 20.000 a 40.000 km</b></td><td>Filtro de combustible (según el vehículo), filtro de cabina, revisión de pastillas.</td></tr>
<tr><td><b>Cada 2 años</b></td><td>Líquido de frenos.</td></tr>
<tr><td><b>Cada 2 años o 40.000 km</b></td><td>Refrigerante (o según manual; los de larga duración duran más).</td></tr>
<tr><td><b>Cada 40.000 a 60.000 km</b></td><td>Valvulina de caja y diferencial, bujías (según tipo), engrase en vehículos de carga.</td></tr>
<tr><td><b>Según el manual</b></td><td>Correa de distribución: es crítica; si se rompe puede dañar el motor.</td></tr>
</tbody></table>
<bolt>Me gusta tener mis vacunas al día, ¡y a tu carro le pasa igual! Con un plan sencillo evitas casi todas las sorpresas.</bolt>
<h2>Cómo no olvidarlo</h2>
<p>Cada vez que vienes, guardamos el cambio con tu placa y te decimos cuándo es el próximo. En tu <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tarjeta virtual</a> ves el historial completo.</p>
<dato t="Todo en un solo lugar">Aceite, filtros, <a href="/blog/cambio-de-liquido-de-frenos/">líquido de frenos</a>, <a href="/blog/cada-cuanto-cambiar-la-valvulina/">valvulina</a>, <a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante</a>, <a href="/blog/liquido-hidraulico-de-la-direccion/">hidráulico</a>, engrase y pastillas. Mira todos los <a href="/servicios/">servicios</a>.</dato>
<p>Cotiza en el <a href="/cotizar/">cotizador</a> o en <a href="/liquidos/">cambio de líquidos</a>.</p>
H

return \@B;
