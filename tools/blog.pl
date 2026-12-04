use utf8;
# =====================================================================================================
# ARTÍCULOS DEL BLOG (/blog/<slug>/). Los lee tools/generar-productos.pl (sección «BLOG») con `do`.
# Cada artículo: slug (carpeta), cat (categoría), title (<title>, ~60 letras), meta (descripción, ~155),
# h1, lead (entrada), kw (palabras clave), fecha (AAAA-MM-DD), rel (páginas del sitio relacionadas),
# wa (mensaje de WhatsApp), faq ([pregunta, respuesta]...) y body (HTML).
# Marcas dentro de body que el generador convierte:
#   <bolt>…</bolt>              → recuadro de Bolt hablando (con su foto)
#   <dato t="Título">…</dato>   → recuadro de dato importante
#   {{money:clave}}             → precio de js/precios-servicios.js o del inventario (fi_min, fa_min, moto_min, pmin)
# La imagen principal es img/blog/<slug>.svg (y .jpg para redes); las dibuja tools/blog-imagenes.py.
# NO inventar precios ni reglas: los intervalos son los del taller (js/kmcambio.js) y la promoción la de la tarjeta.
# =====================================================================================================
my @B;

push @B, { slug => 'cada-cuanto-cambiar-el-aceite', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => '¿Cada cuánto cambiar el aceite del carro? Guía por km y tiempo',
  meta => 'Cada cuánto se cambia el aceite del carro según sea mineral, semisintético o sintético: kilómetros, meses y señales. Guía del taller en Bogotá.',
  h1 => '¿Cada cuánto se debe cambiar el aceite del carro?',
  lead => 'La respuesta corta: depende del tipo de aceite. La larga incluye cómo usas el carro, si anda poco y cómo saber cuándo te toca. Aquí te lo explicamos con las mismas reglas que usamos en el taller.',
  kw => 'cada cuánto cambiar el aceite, cambio de aceite kilometraje, cambio de aceite por tiempo, intervalo cambio de aceite, cambio de aceite Bogotá',
  rel => ['/cambio-de-aceite-bogota/', '/cotizar/', '/registro/'], wa => 'Hola, quiero saber cuándo me toca el cambio de aceite.',
  faq => [['¿Cada cuántos kilómetros se cambia el aceite mineral?', 'Cada 5.000 km, o cada 3 a 4 meses si el carro anda poco.'],
          ['¿Cada cuánto se cambia el aceite sintético?', 'Cada 10.000 km, o una vez al año si el carro se controla por tiempo.'],
          ['¿El aceite se vence aunque el carro no ande?', 'Sí. El aceite se oxida y absorbe humedad con el tiempo, por eso los carros que andan poco se controlan por fecha y no por kilometraje.']],
  body => <<'H' };
<h2>La regla del taller: por kilómetros o por fecha</h2>
<p>El aceite pierde sus propiedades por dos caminos: por el trabajo del motor (kilómetros) y por el paso del tiempo (oxidación y humedad). Por eso en Multiservicios JRG controlamos cada vehículo de <b>una de dos formas</b>, nunca las dos a la vez:</p>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Mineral o a granel</span><b>5.000 km</b><small>o cada 3 a 4 meses</small></div>
<div class="bl-card"><span class="bl-tag semi">Semisintético</span><b>7.000 km</b><small>o cada 7 a 9 meses</small></div>
<div class="bl-card"><span class="bl-tag sint">Sintético</span><b>10.000 km</b><small>o una vez al año</small></div>
</div>
<p>Si tu carro rueda todos los días, lo controlamos por kilometraje. Si casi no sale del garaje, lo controlamos por fecha: un carro que hace 2.000 km en seis meses igual necesita su cambio, porque el aceite viejo ya no protege igual.</p>
<bolt>¡Guau! Yo veo carros que llegan con el aceite «nuevo» porque casi no han andado… pero llevan un año con él. El aceite también se pone viejo esperando. Si tu carro duerme mucho, pídenos que lo controlemos por fecha.</bolt>
<h2>¿Y lo que dice el manual?</h2>
<p>El manual de tu vehículo manda. Algunos fabricantes hablan de intervalos más largos, pero suelen aclarar que en <b>«servicio severo»</b> hay que acortarlos. En Bogotá casi todos manejamos en servicio severo sin saberlo:</p>
<ul>
<li>Trancones largos y muchos arranques y paradas.</li>
<li>Trayectos cortos en los que el motor no alcanza a calentar.</li>
<li>Polvo, vías destapadas o subidas fuertes.</li>
<li>Carro cargado, con remolque o que trabaja muchas horas (taxis, domicilios, vehículos de carga).</li>
</ul>
<p>Si tu uso se parece a esa lista, quédate con los intervalos del taller o incluso un poco antes.</p>
<h2>Cómo saber cuándo te toca</h2>
<p>Lo más fácil es no tener que acordarte. Cada vez que haces el cambio con nosotros lo guardamos con tu placa, y en tu <a href="/registro/">tarjeta de cambio virtual</a> ves el kilometraje del próximo. Si te gusta llevarlo tú, anota el kilometraje del tablero el día del cambio y súmale el intervalo de tu aceite.</p>
<dato t="Ejemplo rápido">Hiciste el cambio con aceite semisintético a los 84.300 km. Tu próximo cambio es a los 91.300 km (84.300 + 7.000), o a los 7 a 9 meses si el carro anda poco.</dato>
<h2>Señales de que ya te pasaste</h2>
<p>Si notas el motor más ruidoso, el aceite muy oscuro y espeso en la varilla, el nivel bajo o se prende el testigo de aceite en el tablero, no esperes: mira nuestra guía de <a href="/blog/senales-de-que-necesitas-cambio-de-aceite/">señales de que necesitas cambio de aceite</a>. Y si el testigo se enciende con el motor andando, apaga el carro apenas puedas y revisa el nivel.</p>
<h2>¿Y el filtro?</h2>
<p>El filtro de aceite se cambia con cada cambio de aceite: un filtro viejo ensucia el aceite nuevo desde el primer kilómetro. El filtro de aire se revisa en cada visita y se cambia cuando está sucio (en Bogotá, con tanto polvo, suele ser seguido). Con el cambio completo —aceite, filtro de aceite y filtro de aire— <b>la mano de obra es gratis</b>.</p>
H

push @B, { slug => 'aceite-mineral-semisintetico-o-sintetico', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite mineral, semisintético o sintético: ¿cuál le pongo a mi carro?',
  meta => 'Diferencias entre aceite mineral, semisintético y sintético: protección, duración, precio y cuál conviene a tu carro. Explicado por el taller.',
  h1 => 'Aceite mineral, semisintético o sintético: ¿cuál es mejor para tu carro?',
  lead => 'Los tres lubrican, pero no duran lo mismo ni protegen igual. Elegir bien depende del motor, del uso y de cuánto quieres esperar entre cambios.',
  kw => 'aceite mineral vs sintético, aceite semisintético, qué aceite ponerle al carro, diferencia aceite sintético, mejor aceite para carro',
  rel => ['/productos/aceites-carro/', '/cotizar/', '/cambio-de-aceite-bogota/'], wa => 'Hola, quiero saber qué tipo de aceite le sirve a mi carro.',
  faq => [['¿Puedo pasar de aceite mineral a sintético?', 'Sí. Los aceites modernos son compatibles; solo hazlo en un cambio completo y respeta la viscosidad que pide el motor.'],
          ['¿Puedo volver de sintético a mineral?', 'También se puede, pero el intervalo de cambio vuelve a ser el del mineral (5.000 km) y pierdes protección en frío y a alta temperatura.'],
          ['¿El aceite sintético sale más caro?', 'El litro cuesta más, pero dura el doble que el mineral (10.000 km contra 5.000), así que por kilómetro la diferencia es menor de lo que parece.']],
  body => <<'H' };
<h2>Qué cambia entre uno y otro</h2>
<p>Todo aceite de motor es una base más un paquete de aditivos (detergentes, antidesgaste, antioxidantes). La diferencia está en la base:</p>
<table class="sv-tabla bl-tabla"><thead><tr><th></th><th>Mineral</th><th>Semisintético</th><th>Sintético</th></tr></thead><tbody>
<tr><td><b>Base</b></td><td>Refinada del petróleo</td><td>Mezcla de mineral y sintética</td><td>Fabricada en laboratorio</td></tr>
<tr><td><b>Duración</b></td><td>5.000 km / 3–4 meses</td><td>7.000 km / 7–9 meses</td><td>10.000 km / 12 meses</td></tr>
<tr><td><b>Protección en frío</b></td><td>Buena</td><td>Muy buena</td><td>Excelente</td></tr>
<tr><td><b>Viscosidades típicas</b></td><td>20W50, 25W50, SAE 40/50</td><td>10W30, 10W40, 15W40</td><td>0W20, 5W30, 5W40</td></tr>
<tr><td><b>Ideal para</b></td><td>Motores con kilometraje y carburados</td><td>Uso diario mixto</td><td>Motores modernos, turbo, uso exigente</td></tr>
</tbody></table>
<h2>Aceite mineral: económico y confiable</h2>
<p>Es el más usado en motores con bastante kilometraje, carros carburados y vehículos de trabajo que hacen cambios seguidos. Su punto débil es que se degrada más rápido con el calor, por eso su intervalo es más corto.</p>
<h2>Semisintético: el punto medio</h2>
<p>Combina precio razonable con mejor resistencia a la temperatura y a la oxidación. Es una buena opción para carros de uso diario en ciudad que no exigen sintético en el manual.</p>
<h2>Sintético: más protección y más kilómetros</h2>
<p>Sus moléculas son uniformes: fluye rápido en el arranque (que es cuando más se desgasta un motor) y aguanta mejor el calor. Muchos motores modernos, con turbo o con tolerancias muy finas, <b>lo exigen</b>; ponerles mineral es ahorrar hoy y pagar después.</p>
<bolt>Mi truco: mira la tapa del aceite o el manual. Si dice 0W20 o 5W30, tu motor pide sintético y no hay discusión. Si dice 20W50, puedes elegir según tu bolsillo y cada cuánto quieres venir.</bolt>
<h2>¿Cómo elegir?</h2>
<ol class="sv-pasos">
<li><b>Primero la viscosidad del manual</b> (lee <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa 20W50 o 5W30</a>).</li>
<li><b>Luego el tipo</b>: si el manual pide sintético, sintético. Si no, decide según el uso.</li>
<li><b>Haz cuentas por kilómetro</b>, no por galón: un sintético que dura 10.000 km puede salir parecido a dos cambios de mineral.</li>
</ol>
<dato t="¿Mezclar marcas o tipos?">Para completar el nivel en una emergencia se puede usar otro aceite de la misma viscosidad. Pero lo ideal es mantener el mismo aceite hasta el próximo cambio.</dato>
<p>En la <a href="/productos/aceites-carro/">tienda</a> tenemos Mobil, Terpel, Chevron, Havoline, Castrol, Shell, ACDelco, Liqui Moly y más, en los tres tipos. En el <a href="/cotizar/">cotizador</a> eliges tu vehículo y ves cuánto te queda cada opción.</p>
H

push @B, { slug => 'que-significa-la-viscosidad-del-aceite', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => '¿Qué significa 20W50, 10W30 o 5W30? La viscosidad explicada',
  meta => 'Qué significan los números del aceite (20W50, 10W30, 5W30, SAE 40): la W, el frío, el calor y por qué no conviene poner un aceite más grueso.',
  h1 => '¿Qué significa 20W50, 10W30 o 5W30 en el aceite?',
  lead => 'Esos números son la viscosidad: qué tan espeso es el aceite en frío y en caliente. Entenderlos te evita uno de los errores más comunes al cambiar el aceite.',
  kw => 'qué significa 20W50, viscosidad del aceite, 10W30, 5W30, qué significa la W en el aceite, aceite SAE 40',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, ¿qué viscosidad de aceite le sirve a mi carro?',
  faq => [['¿Qué significa la W en el aceite?', 'Viene de «winter» (invierno). El número antes de la W indica cómo fluye el aceite en frío: entre más bajo, más rápido llega a todo el motor en el arranque.'],
          ['¿Es malo ponerle 20W50 a un carro que pide 5W30?', 'Sí. Un aceite más grueso tarda más en llegar a las piezas en el arranque y puede afectar sistemas como la distribución variable. Usa la viscosidad del manual.'],
          ['¿Qué es un aceite monogrado como SAE 50?', 'Es un aceite con un solo grado de viscosidad, sin la parte «W». Se usa sobre todo en motores diésel de trabajo pesado y motores antiguos.']],
  body => <<'H' };
<h2>Cómo se lee: 20W50</h2>
<div class="bl-visc" aria-label="Cómo se lee la viscosidad 20W50"><div><b>20</b><span>Fluidez en <b>frío</b> (arranque). Entre más bajo, mejor fluye.</span></div><div class="w"><b>W</b><span>«Winter»: invierno</span></div><div><b>50</b><span>Espesor en <b>caliente</b> (motor a 100 °C). Entre más alto, más grueso.</span></div></div>
<p>Un aceite multigrado se comporta como dos aceites en uno: delgado al arrancar para llegar rápido a todo el motor y con cuerpo suficiente cuando está caliente para mantener una película entre las piezas.</p>
<h2>Las viscosidades más comunes</h2>
<ul>
<li><b>0W20 y 5W30</b>: motores modernos, muchos con tolerancias finas, distribución variable o turbo. Suelen ser sintéticos.</li>
<li><b>10W30 y 10W40</b>: muy comunes en carros de uso diario; normalmente semisintéticos.</li>
<li><b>15W40</b>: el clásico de los motores diésel de camionetas y camiones.</li>
<li><b>20W50 y 25W50</b>: motores con kilometraje, carburados o con más holgura. Generalmente minerales.</li>
<li><b>SAE 40 y SAE 50</b> (monogrados): motores diésel de trabajo pesado y motores antiguos.</li>
</ul>
<bolt>Un mito que escucho mucho: «Póngale uno más grueso que así protege más». ¡No! Si tu motor pide 5W30 y le pones 20W50, en el arranque el aceite tarda más en llegar arriba. Y el arranque es cuando más se gasta el motor.</bolt>
<h2>¿Importa el frío de Bogotá?</h2>
<p>Bogotá no tiene inviernos de nieve, así que el número de la W no es tan crítico como en otros países. Pero las mañanas frías, de 6 a 8 °C, sí hacen que un aceite más delgado en frío proteja mejor durante los primeros segundos. Por eso la recomendación es simple: <b>usa la viscosidad que pide el manual</b> o la que viene marcada en la tapa del aceite.</p>
<h2>¿Y si mi motor consume aceite?</h2>
<p>En motores con mucho kilometraje que gastan aceite, a veces se sube un grado (por ejemplo, de 15W40 a 20W50) para reducir el consumo. Es una decisión que conviene tomar con un mecánico de confianza después de revisar el motor, no al azar.</p>
<dato t="Además de la viscosidad, mira la norma">En el envase verás normas como API SP, SN o CK-4 (diésel) y, en motos, JASO MA. La norma dice para qué tipo de motor está aprobado el aceite. Si tu manual pide una, el aceite debe cumplirla.</dato>
<p>¿No sabes cuál lleva el tuyo? En el <a href="/cotizar/">cotizador</a> eliges la marca y el modelo y te mostramos los aceites que le sirven.</p>
H

push @B, { slug => 'aceite-sellado-o-a-granel', cat => 'Aceite de motor', fecha => '2026-12-03',
  title => 'Aceite sellado o a granel: diferencias, precio y cuál elegir',
  meta => '¿Aceite a granel o sellado? Qué es cada uno, por qué el granel es más económico, cada cuánto se cambia y cuándo conviene. Te lo explica el taller.',
  h1 => 'Aceite sellado o a granel: ¿cuál conviene?',
  lead => 'Es el mismo aceite en distinta presentación: uno viene en su envase cerrado y el otro sale de un tambor. La diferencia está en el precio, la trazabilidad y el intervalo de cambio.',
  kw => 'aceite a granel, aceite sellado, aceite a granel es bueno, cambio de aceite económico Bogotá, aceite en tambor',
  rel => ['/cotizar/', '/cambio-de-aceite-bogota/'], wa => 'Hola, quiero cotizar un cambio de aceite a granel.',
  faq => [['¿El aceite a granel es malo?', 'No, si sale de un tambor de marca, bien cerrado y almacenado. Es el mismo producto que viene sellado; se vende por cantidad y por eso es más económico.'],
          ['¿Cada cuánto se cambia el aceite a granel?', 'Cada 5.000 km o cada 3 a 4 meses, igual que el mineral.'],
          ['¿Por qué el precio del cambio a granel puede variar?', 'Porque se mide y se sirve del tambor según lo que lleva tu motor; el valor final te lo confirmamos en el taller.']],
  body => <<'H' };
<h2>¿Qué es el aceite a granel?</h2>
<p>Los fabricantes venden su aceite en envases de cuarto y galón, y también en tambores grandes para talleres y flotas. «A granel» significa que el aceite se sirve de ese tambor directamente a tu motor, en la cantidad exacta. Al no pagar el envase individual, sale más económico.</p>
<div class="bl-vs"><div><h3>Sellado</h3><ul><li>Envase cerrado de fábrica: ves la marca, el lote y la norma.</li><li>Te lo puedes llevar y guardar el sobrante.</li><li>Intervalo según su tipo (mineral, semi o sintético).</li></ul></div><div><h3>A granel</h3><ul><li>Sale del tambor del taller: más económico.</li><li>Se sirve la cantidad justa, sin sobrantes.</li><li>Lo controlamos como mineral: 5.000 km o 3–4 meses.</li></ul></div></div>
<h2>¿Cuándo conviene cada uno?</h2>
<p><b>A granel</b> es ideal si haces cambios seguidos, si tu vehículo es de trabajo o si quieres el cambio más económico con un aceite de marca. <b>Sellado</b> conviene si tu motor pide un aceite específico (por ejemplo un sintético 5W30 con norma del fabricante), si quieres ver el envase o si te gusta tener una reserva en casa.</p>
<bolt>Aquí no hay misterio: el granel sale del tambor frente a ti y queda anotado en tu tarjeta como «granel». Así sabemos que tu próximo cambio es a los 5.000 km.</bolt>
<h2>Lo que debes saber antes de pedirlo</h2>
<ul>
<li><b>El valor puede variar</b>: el cambio a granel se mide según lo que lleva tu motor y se cobra un poco distinto al sellado. Te confirmamos el valor final en el taller.</li>
<li><b>Mismo aceite, misma viscosidad</b>: pide la viscosidad que lleva tu motor, igual que con el sellado.</li>
<li><b>Pregunta de dónde sale</b>: un buen taller te dice qué aceite tiene en el tambor.</li>
</ul>
<dato t="En el cotizador">Al elegir tu aceite puedes escoger «sellado» o «a granel». Es el mismo aceite de la lista; cambia la presentación y el valor estimado.</dato>
<p>Cotiza las dos opciones en el <a href="/cotizar/">cotizador</a> y compara.</p>
H

push @B, { slug => 'aceite-para-moto-4t-y-2t', cat => 'Motos', fecha => '2026-12-03',
  title => 'Aceite para moto 4T y 2T: cuál usar y cada cuánto cambiarlo',
  meta => 'Guía del aceite para moto: 4T y 2T, norma JASO MA, viscosidades 10W40 y 20W50, por qué no usar aceite de carro y cada cuánto cambiarlo.',
  h1 => 'Aceite para moto: 4T, 2T, JASO y cada cuánto cambiarlo',
  lead => 'La moto no es un carro pequeño: en muchas, el mismo aceite lubrica el motor, la caja y el embrague. Por eso necesita un aceite pensado para ella.',
  kw => 'aceite para moto, aceite 4T, aceite 2T, JASO MA, cada cuánto cambiar aceite moto, cambio de aceite moto Bogotá',
  rel => ['/servicios/cambio-de-aceite-moto/', '/productos/aceites-moto/'], wa => 'Hola, quiero cotizar el aceite para mi moto.',
  faq => [['¿Puedo usar aceite de carro en la moto?', 'No es recomendable en motos con embrague en baño de aceite: algunos aceites de carro tienen modificadores de fricción que hacen patinar el embrague. Usa aceite para moto con norma JASO MA o MA2.'],
          ['¿Qué diferencia hay entre aceite 4T y 2T?', 'El 4T lubrica motores de cuatro tiempos y se cambia cada cierto kilometraje. El 2T se mezcla con la gasolina (o va en un tanque aparte) y se quema con ella.'],
          ['¿Cuánto vale el aceite para moto?', 'En nuestra tienda los aceites para moto empiezan en {{money:moto_min}} el cuarto, según marca y viscosidad.']],
  body => <<'H' };
<h2>4T y 2T: dos aceites muy distintos</h2>
<div class="bl-vs"><div><h3>4T (cuatro tiempos)</h3><p>La gran mayoría de motos de calle. El aceite va en el cárter, lubrica motor, caja y embrague, y se cambia por kilometraje.</p></div><div><h3>2T (dos tiempos)</h3><p>Motores pequeños y algunos clásicos. El aceite se mezcla con la gasolina o va en un tanque aparte, y se quema. Busca norma JASO FC o FD.</p></div></div>
<h2>¿Qué es JASO MA y por qué importa?</h2>
<p>JASO es la norma japonesa para aceites de moto. <b>JASO MA y MA2</b> garantizan que el aceite no hace patinar el embrague húmedo (el que trabaja bañado en aceite). <b>JASO MB</b> es para scooters automáticas, que tienen el embrague en seco. Si tu moto es de cambios, busca MA o MA2 en el envase.</p>
<bolt>Una moto que «patina» al acelerar en cambios altos muchas veces no tiene el embrague dañado: tiene aceite de carro. ¡Pon el aceite correcto antes de cambiar discos!</bolt>
<h2>Viscosidad: lo que diga el manual</h2>
<p>Las más comunes en Colombia son <b>20W50</b> (motos de trabajo y motores con kilometraje) y <b>10W40</b> (motos más modernas o de alto rendimiento). Algunas de alta cilindrada piden 10W50 o 15W50. Usa la del manual; si no lo tienes, pregúntanos con el modelo de tu moto.</p>
<h2>¿Cada cuánto se cambia?</h2>
<p>Las motos trabajan a muchas revoluciones y con poco aceite (casi siempre menos de un litro y medio), así que el aceite se cansa rápido. Sigue el manual y, como referencia, usamos las reglas del taller: <b>mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km</b>, o por tiempo si la moto rueda poco. Si haces domicilios o trabajas todo el día en ella, mejor antes.</p>
<dato t="Revisa el nivel cada semana">Con la moto derecha (no en el gato lateral) y en suelo plano, mira la mirilla o la varilla. Una moto que gasta aceite se queda sin él muy rápido porque lleva poco.</dato>
<h2>Marcas que manejamos</h2>
<p>Motul, Mobil, Castrol, Liqui Moly, Shell, Terpel y más, en 4T y 2T. Mira todos los <a href="/productos/aceites-moto/">aceites para moto</a> o pide tu <a href="/servicios/cambio-de-aceite-moto/">cambio de aceite de moto</a> en el taller.</p>
H

push @B, { slug => 'aceite-para-camionetas-y-camiones-diesel', cat => 'Vehículos de trabajo', fecha => '2026-12-03',
  title => 'Aceite para camionetas y camiones diésel: guía de cambio',
  meta => 'Qué aceite usar en camionetas y camiones diésel (15W40, SAE 50, API CK-4), por qué se pone negro rápido, filtros y trampa de agua. Guía del taller.',
  h1 => 'Aceite para camionetas y camiones diésel: lo que debes saber',
  lead => 'Un motor diésel trabaja con más compresión, más hollín y más carga. Necesita aceite diésel, filtros en buen estado y un control de cambios juicioso.',
  kw => 'aceite para camión diésel, aceite 15W40, aceite diésel camioneta, Delvac 1350, cambio de aceite camión Bogotá, API CK-4',
  rel => ['/cotizar/', '/productos/filtros-combustible/', '/productos/aceites-carro/'], wa => 'Hola, quiero cotizar el cambio de aceite de mi camioneta/camión.',
  faq => [['¿Por qué el aceite del diésel se pone negro tan rápido?', 'Por el hollín de la combustión. El aceite diésel tiene detergentes que lo atrapan y lo mantienen en suspensión; que esté negro no significa por sí solo que ya no sirva.'],
          ['¿Puedo usar aceite de gasolina en un diésel?', 'Solo si el envase indica que también cumple la norma diésel (por ejemplo API CK-4 o CI-4). Lo correcto es usar aceite formulado para diésel.'],
          ['¿Hay promoción para camionetas y camiones?', 'Sí: en la tarjeta de cambio, por cada 6 cambios el séptimo paga la mitad.']],
  body => <<'H' };
<h2>¿Qué tiene de especial un motor diésel?</h2>
<p>El diésel no usa bujías: enciende el combustible comprimiendo el aire hasta que se calienta. Eso significa presiones más altas y más hollín (carbonilla) que termina en el aceite. Por eso el aceite diésel trae más detergentes y dispersantes, y una reserva alcalina mayor para neutralizar los ácidos de la combustión.</p>
<h2>Viscosidades y normas</h2>
<ul>
<li><b>15W40</b>: la más común en camionetas y camiones diésel. Busca normas <b>API CK-4 o CI-4</b>.</li>
<li><b>SAE 50 y SAE 40 monogrado</b> (como el Mobil Delvac 1350): motores de trabajo pesado y flotas que así lo manejan.</li>
<li><b>5W30 o 10W30 diésel</b>: camionetas modernas con filtro de partículas o sistemas que exigen aceites «low SAPS». Aquí manda el manual.</li>
</ul>
<bolt>¿Tu camioneta saca el aceite negro a los pocos días? Tranquilo: es el hollín, y el aceite lo está atrapando como debe. Lo que sí me preocupa es el nivel: un diésel que consume aceite hay que vigilarlo cada semana.</bolt>
<h2>Cada cuánto cambiarlo</h2>
<p>Depende del tipo de aceite y del trabajo. En el taller usamos la misma regla para todos los vehículos: <b>mineral 5.000 km, semisintético 7.000 km y sintético 10.000 km</b> (o por tiempo). Un camión que trabaja con carga, en trancones o en vías destapadas está en servicio severo: no estires el cambio.</p>
<h2>Los filtros, más importantes que nunca</h2>
<p>En un diésel el filtro de combustible protege la bomba y los inyectores, que son piezas costosas. Muchos tienen <b>trampa de agua</b>: un vaso o separador donde se acumula el agua del combustible y que hay que purgar. Lee más en nuestra guía del <a href="/blog/filtro-de-combustible-y-trampa-de-agua/">filtro de combustible y trampa de agua</a>.</p>
<dato t="Para flotas y vehículos de trabajo">Cada cambio queda guardado con la placa: ves el historial y el próximo cambio de cada vehículo en su tarjeta, sin papeles. Y en camionetas y camiones, por cada 6 cambios el 7.º paga la mitad.</dato>
<p>Manejamos aceites diésel Mobil Delvac, Chevron Delo, Shell Rimula, Terpel y más, y filtros Premium, Franig, Partmo, Elemfil y Fleetguard. Cotiza en el <a href="/cotizar/">cotizador</a> con tu modelo.</p>
H

push @B, { slug => 'filtro-de-aceite-cuando-cambiarlo', cat => 'Filtros', fecha => '2026-12-03',
  title => 'Filtro de aceite: para qué sirve y cuándo cambiarlo',
  meta => 'Qué hace el filtro de aceite, por qué se cambia en cada cambio de aceite, cómo elegir la referencia correcta y sus equivalencias de otras marcas.',
  h1 => 'Filtro de aceite: para qué sirve y cuándo se cambia',
  lead => 'Es una pieza pequeña y barata comparada con el motor que protege. Un filtro viejo o equivocado deja pasar suciedad o deja al motor sin presión.',
  kw => 'filtro de aceite, cuándo cambiar filtro de aceite, filtro de aceite equivalencias, referencia filtro de aceite, filtro de aceite Bogotá',
  rel => ['/productos/filtros-aceite/', '/servicios/cambio-de-filtros/', '/cotizar/'], wa => 'Hola, necesito el filtro de aceite para mi vehículo.',
  faq => [['¿Se puede cambiar el aceite sin cambiar el filtro?', 'Se puede, pero no conviene: el filtro viejo guarda suciedad y aceite usado que contamina el aceite nuevo desde el primer kilómetro.'],
          ['¿Cuánto vale un filtro de aceite?', 'En nuestra tienda desde {{money:fi_min}}, según el vehículo y la marca.'],
          ['¿Sirve un filtro de otra marca con la misma rosca?', 'Solo si es una referencia equivalente: además de la rosca importan el empaque, la válvula de alivio, la válvula antirretorno y la capacidad de filtrado.']],
  body => <<'H' };
<h2>¿Qué hace el filtro de aceite?</h2>
<p>El aceite recoge partículas de metal, hollín y polvo mientras circula. El filtro las retiene para que no vuelvan a pasar entre las piezas del motor. Por dentro tiene:</p>
<ul>
<li><b>Papel filtrante</b> plegado, que atrapa las partículas.</li>
<li><b>Válvula antirretorno</b>, que evita que el filtro se vacíe con el motor apagado (así el aceite llega rápido al arrancar).</li>
<li><b>Válvula de alivio</b>, que deja pasar aceite si el filtro se tapa, para que el motor nunca se quede sin lubricación.</li>
</ul>
<h2>¿Cada cuánto se cambia?</h2>
<p><b>En cada cambio de aceite.</b> Un filtro usado puede guardar hasta un cuarto de litro de aceite viejo y toda la suciedad que atrapó. Si pones aceite nuevo con filtro viejo, el aceite nuevo empieza sucio.</p>
<bolt>Si el filtro se tapa, la válvula de alivio abre y el aceite pasa… ¡sin filtrar! El motor sigue lubricado, pero con aceite sucio. Por eso nunca hay que estirar el filtro.</bolt>
<h2>La referencia correcta y sus equivalencias</h2>
<p>Cada motor lleva una referencia específica: rosca, tamaño del empaque, presión de la válvula y capacidad. Las marcas usan códigos distintos para el mismo filtro. Por ejemplo, el filtro que una marca llama de una forma, otra lo vende con otro código, y son la misma pieza.</p>
<dato t="¿Traes la referencia de otra marca?">Escribe el código (Baldwin, Fleetguard, Wix, Mann, Donaldson, Fram…) en el buscador de la <a href="/productos/">tienda</a> y te mostramos el filtro equivalente que tenemos: Premium, Franig, Partmo o Elemfil.</dato>
<h2>Señales de un filtro en mal estado</h2>
<ul>
<li>Fugas de aceite alrededor del filtro (empaque mal asentado o filtro equivocado).</li>
<li>Ruido de golpeteo los primeros segundos al arrancar (la válvula antirretorno no sostiene el aceite).</li>
<li>Testigo de presión de aceite que parpadea.</li>
</ul>
<p>En el <a href="/cotizar/">cotizador</a> te mostramos los filtros que le sirven a tu modelo, con el más usado en el taller marcado por defecto. Con el cambio completo (aceite, filtro de aceite y filtro de aire), la mano de obra es gratis.</p>
H

push @B, { slug => 'filtro-de-aire-del-motor', cat => 'Filtros', fecha => '2026-12-03',
  title => 'Filtro de aire del carro: cuándo cambiarlo y cómo saber si está sucio',
  meta => 'Para qué sirve el filtro de aire del motor, cada cuánto cambiarlo en Bogotá, señales de que está tapado y diferencia con el filtro de cabina.',
  h1 => 'Filtro de aire del motor: cuándo cambiarlo',
  lead => 'Tu motor respira miles de litros de aire por kilómetro. El filtro de aire evita que ese aire entre con polvo, que desgasta el motor por dentro como una lija.',
  kw => 'filtro de aire carro, cuándo cambiar filtro de aire, filtro de aire sucio síntomas, filtro de aire motor, filtro de cabina',
  rel => ['/productos/filtros-aire/', '/servicios/cambio-de-filtros/'], wa => 'Hola, necesito el filtro de aire para mi carro.',
  faq => [['¿Cada cuánto se cambia el filtro de aire?', 'Se revisa en cada cambio de aceite y se cambia cuando está sucio. En ciudad con polvo, como Bogotá, suele ser cada uno o dos cambios de aceite.'],
          ['¿Se puede limpiar el filtro de aire con aire comprimido?', 'Se puede sacudir para sacar polvo suelto, pero el papel se puede romper y el polvo fino queda incrustado. Lo recomendable es cambiarlo.'],
          ['¿El filtro de aire es lo mismo que el filtro de cabina?', 'No. El de aire protege el motor; el de cabina (o de aire acondicionado) limpia el aire que respiras dentro del carro.']],
  body => <<'H' };
<h2>¿Para qué sirve?</h2>
<p>Para quemar un litro de gasolina, el motor necesita cerca de diez mil litros de aire. Ese aire pasa por el filtro, que retiene el polvo, la arena y el hollín. Sin filtro, o con uno roto, esas partículas rayan cilindros, pistones y válvulas.</p>
<h2>Señales de un filtro de aire tapado</h2>
<ul>
<li>El carro pierde fuerza, sobre todo en subidas.</li>
<li>Aumenta el consumo de combustible.</li>
<li>Acelera «ahogado» o tironea.</li>
<li>Al sacarlo, el papel está gris o negro y no deja pasar la luz.</li>
</ul>
<bolt>Prueba fácil que hacemos en el taller: ponemos el filtro contra la luz. Si casi no se ve la claridad entre los pliegues, ya cumplió. Te lo mostramos para que lo veas tú mismo.</bolt>
<h2>¿Cada cuánto se cambia en Bogotá?</h2>
<p>El manual suele hablar de cada 10.000 a 20.000 km, pero eso es en condiciones normales. En Bogotá hay polvo, obras y vías destapadas en muchas zonas, así que lo mejor es <b>revisarlo en cada cambio de aceite</b> y cambiarlo cuando esté sucio. Por eso lo incluimos en el cambio completo: aceite, filtro de aceite y filtro de aire, con <b>mano de obra gratis</b>.</p>
<h2>Filtro de aire vs. filtro de cabina</h2>
<div class="bl-vs"><div><h3>Filtro de aire del motor</h3><p>Está en la caja del filtro, en el motor. Protege el motor. Afecta potencia y consumo.</p></div><div><h3>Filtro de cabina</h3><p>Está detrás de la guantera o bajo el parabrisas. Limpia el aire del aire acondicionado o la ventilación. Afecta olores y alergias.</p></div></div>
<dato t="Marcas que manejamos">Elemfil, Premium, Filtraire, Franig y OEM. Desde {{money:fa_min}}. Si traes la referencia de otra marca, búscala en la tienda y te mostramos el equivalente.</dato>
<p>Míralos en <a href="/productos/filtros-aire/">filtros de aire</a>.</p>
H

push @B, { slug => 'filtro-de-combustible-y-trampa-de-agua', cat => 'Filtros', fecha => '2026-12-03',
  title => 'Filtro de combustible y trampa de agua: cuándo cambiarlos',
  meta => 'Qué hace el filtro de combustible en carros a gasolina y diésel, qué es la trampa de agua, cada cuánto cambiarlos y síntomas de un filtro tapado.',
  h1 => 'Filtro de combustible y trampa de agua',
  lead => 'El combustible puede traer sedimentos y agua. El filtro de combustible protege la bomba y los inyectores, y en los diésel es una de las piezas más importantes del mantenimiento.',
  kw => 'filtro de combustible, trampa de agua diésel, cuándo cambiar filtro de gasolina, filtro de combustible síntomas, separador de agua',
  rel => ['/productos/filtros-combustible/', '/servicios/cambio-de-filtros/'], wa => 'Hola, necesito el filtro de combustible para mi vehículo.',
  faq => [['¿Cada cuánto se cambia el filtro de combustible?', 'Depende del vehículo: en muchos carros a gasolina entre 20.000 y 40.000 km; en diésel suele ser más seguido. Revisa el manual o pregúntanos con tu modelo.'],
          ['¿Qué es la trampa de agua?', 'Es un separador que retiene el agua del combustible diésel en un vaso. Hay que purgarlo periódicamente para que el agua no llegue a la bomba y los inyectores.'],
          ['¿Todos los carros tienen filtro de combustible cambiable?', 'No. En muchos carros modernos a gasolina el filtro va dentro del tanque, junto a la bomba, y se cambia con ella.']],
  body => <<'H' };
<h2>¿Qué hace el filtro de combustible?</h2>
<p>Retiene partículas, óxido del tanque y sedimentos antes de que lleguen a los inyectores. Un inyector tapado hace que el motor queme mal, pierda fuerza y gaste más. En los diésel, además, la bomba de alta presión es muy sensible a la suciedad y al agua.</p>
<h2>Gasolina vs. diésel</h2>
<div class="bl-vs"><div><h3>Gasolina</h3><p>El filtro puede ir en la línea (debajo del carro o en el motor) o dentro del tanque con la bomba. Se cambia por kilometraje según el manual.</p></div><div><h3>Diésel</h3><p>Suele tener filtro primario y secundario, y un separador o trampa de agua. Se cambia más seguido y la trampa se purga.</p></div></div>
<h2>La trampa de agua</h2>
<p>El agua llega al tanque por condensación o en el combustible mismo. Como es más pesada que el diésel, se va al fondo del vaso separador. Muchos vehículos tienen un testigo en el tablero que avisa cuando hay agua. Si se prende, hay que <b>purgar el separador</b> (abrir el tapón inferior hasta que salga diésel limpio) lo antes posible.</p>
<bolt>¡Guau, el agua y el diésel no son amigos! Si se prende el testigo de agua en el combustible, no sigas andando días así. Un inyector diésel cuesta mucho más que una purga.</bolt>
<h2>Síntomas de un filtro de combustible tapado</h2>
<ul>
<li>El motor se ahoga o tironea al acelerar, sobre todo en subidas o con carga.</li>
<li>Arranque difícil.</li>
<li>Pérdida de potencia a velocidad constante.</li>
<li>En diésel, humo negro o apagones.</li>
</ul>
<dato t="Marcas que manejamos">Partmo, Premium, Elemfil, Franig y Fleetguard, con equivalencias de Baldwin, Donaldson, Wix y otras marcas. Escribe la referencia que traes en el buscador de la <a href="/productos/">tienda</a>.</dato>
<p>Mira los <a href="/productos/filtros-combustible/">filtros de combustible</a> o pídenos que lo revisemos en tu próximo cambio de aceite.</p>
H

push @B, { slug => 'senales-de-que-necesitas-cambio-de-aceite', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => '7 señales de que tu carro necesita cambio de aceite',
  meta => 'Testigo de aceite, ruido del motor, aceite negro y espeso, olor a quemado, humo azul y más: 7 señales de que ya te toca el cambio de aceite.',
  h1 => '7 señales de que tu carro necesita cambio de aceite',
  lead => 'El carro avisa antes de dañarse. Aprende a reconocer estas señales para no llegar tarde al cambio de aceite (y para saber cuándo es algo más serio).',
  kw => 'señales cambio de aceite, testigo de aceite encendido, aceite negro motor, ruido del motor aceite, humo azul escape',
  rel => ['/cotizar/', '/contacto/', '/cambio-de-aceite-bogota/'], wa => 'Hola, creo que mi carro necesita cambio de aceite.',
  faq => [['¿Qué hago si se prende el testigo de aceite?', 'Si es el testigo rojo de presión (la aceitera), detén el carro en un lugar seguro, apaga el motor y revisa el nivel. Si el nivel está bien y sigue prendido, no lo manejes: llévalo a revisar.'],
          ['¿Que el aceite esté negro significa que hay que cambiarlo?', 'No siempre: en motores diésel se oscurece rápido por el hollín. Guíate por el kilometraje o la fecha y por el nivel.'],
          ['¿El humo azul es por el aceite?', 'Sí, el humo azulado suele indicar que el motor está quemando aceite. No se arregla con el cambio de aceite, pero hay que revisarlo.']],
  body => <<'H' };
<h2>1. Se prende el testigo de aceite</h2>
<p>La aceitera roja del tablero indica <b>baja presión de aceite</b>. No es un recordatorio de cambio: es una alarma. Detén el carro, apaga el motor y revisa el nivel con la varilla. Algunos carros tienen además un aviso de «servicio» o una llave que sí es recordatorio de mantenimiento.</p>
<bolt>Si la aceitera roja se prende andando, ¡para ya! Un motor sin presión de aceite se puede fundir en minutos. Mejor una grúa que un motor nuevo.</bolt>
<h2>2. Ya pasaste el kilometraje o la fecha</h2>
<p>La señal más simple. Mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km, o por tiempo si el carro anda poco. Más detalles en <a href="/blog/cada-cuanto-cambiar-el-aceite/">cada cuánto cambiar el aceite</a>.</p>
<h2>3. El aceite está negro, espeso o arenoso</h2>
<p>El aceite nuevo es color miel. Con el uso se oscurece, y eso es normal. Lo preocupante es cuando está <b>espeso como alquitrán</b> o se siente arenoso entre los dedos: ya no está protegiendo.</p>
<h2>4. El motor suena más</h2>
<p>Un golpeteo o un ruido metálico, sobre todo al arrancar, puede ser falta de lubricación. Con aceite viejo las piezas trabajan con menos película entre ellas.</p>
<h2>5. El nivel está bajo</h2>
<p>Si en la varilla el aceite está cerca o por debajo de la marca MIN, completa y averigua por qué baja: fuga o consumo. Aprende a <a href="/blog/como-revisar-el-nivel-de-aceite/">revisar el nivel de aceite</a> en un minuto.</p>
<h2>6. Olor a aceite quemado</h2>
<p>Suele ser aceite que gotea sobre el escape o el motor caliente. Revisa debajo del carro si hay manchas. Una fuga pequeña hoy es un motor sin aceite mañana.</p>
<h2>7. Humo azul por el escape</h2>
<p>El humo azulado indica que el motor está quemando aceite (anillos o retenes de válvulas gastados). El cambio de aceite no lo soluciona, pero sí debes vigilar el nivel mucho más seguido.</p>
<dato t="Lista rápida">Testigo rojo → para y revisa. Kilometraje cumplido → cambio. Aceite espeso o arenoso → cambio. Nivel bajo → completa y busca la causa. Humo azul u olor a quemado → revisión.</dato>
<p>¿Te identificaste con alguna? Cotiza tu cambio en el <a href="/cotizar/">cotizador</a> o <a href="/contacto/">agenda tu cita</a>.</p>
H

push @B, { slug => 'cuantos-cuartos-de-aceite-lleva-mi-carro', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => '¿Cuántos cuartos de aceite lleva mi carro? Cuartos, galones y litros',
  meta => 'Cuántos cuartos de aceite lleva un carro, una camioneta o una moto; equivalencias entre cuarto, galón y litro, y por qué no hay que llenar de más.',
  h1 => '¿Cuántos cuartos de aceite lleva mi carro?',
  lead => 'En Colombia el aceite se vende por cuartos y galones, pero los manuales hablan en litros. Te explicamos las equivalencias y cuánto lleva cada tipo de vehículo.',
  kw => 'cuántos cuartos de aceite lleva mi carro, cuarto de aceite litros, galón de aceite cuartos, capacidad aceite motor, cuánto aceite lleva',
  rel => ['/cotizar/', '/productos/aceites-carro/'], wa => 'Hola, ¿cuántos cuartos de aceite lleva mi carro?',
  faq => [['¿Cuántos litros tiene un cuarto de aceite?', 'Un cuarto equivale a 0,946 litros, casi un litro.'],
          ['¿Cuántos cuartos trae un galón?', 'Un galón trae 4 cuartos, unos 3,78 litros.'],
          ['¿Qué pasa si le pongo aceite de más?', 'El exceso puede hacer que el cigüeñal bata el aceite y forme espuma, sube la presión y puede dañar retenes. Siempre debe quedar entre MIN y MAX.']],
  body => <<'H' };
<h2>Las equivalencias que necesitas</h2>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">1 cuarto</span><b>0,946 L</b><small>casi un litro</small></div>
<div class="bl-card"><span class="bl-tag semi">1 galón</span><b>4 cuartos</b><small>3,78 litros</small></div>
<div class="bl-card"><span class="bl-tag sint">5 cuartos</span><b>4,73 L</b><small>1 galón + 1 cuarto</small></div>
</div>
<p>Si tu manual dice «capacidad con filtro: 4,2 litros», eso son unos 4 cuartos y medio. La capacidad <b>con filtro</b> es la que importa, porque en el cambio también se cambia el filtro y este se llena de aceite.</p>
<h2>¿Cuánto lleva cada tipo de vehículo?</h2>
<p>Como referencia general (siempre manda el manual de tu modelo):</p>
<ul>
<li><b>Carros pequeños</b> (motores de 1.0 a 1.4): alrededor de 3 a 4 cuartos.</li>
<li><b>Carros medianos</b> (1.6 a 2.0): alrededor de 4 a 5 cuartos.</li>
<li><b>Camionetas diésel</b>: con frecuencia 6 a 8 cuartos o más.</li>
<li><b>Camiones</b>: pueden pasar de dos galones.</li>
<li><b>Motos</b>: normalmente menos de un litro y medio.</li>
</ul>
<dato t="Un ejemplo real del taller">Un Chevrolet Corsa de carburador lleva <b>4 1/4 cuartos</b>. Por eso en el taller no siempre se usa un galón exacto: se mide lo que pide cada motor.</dato>
<bolt>No me gusta adivinar y a ti tampoco te conviene. En el cotizador eliges tu marca y modelo y ya sabemos cuántos cuartos lleva. ¡Sin sobrantes ni faltantes!</bolt>
<h2>Ni de menos ni de más</h2>
<p>Con <b>poco aceite</b>, el que queda trabaja más caliente y se degrada rápido; en curvas o subidas la bomba puede chupar aire. Con <b>aceite de más</b>, el cigüeñal lo bate y se forma espuma, que lubrica mal, y la presión extra puede dañar retenes y empaques. Lo correcto es que en la varilla quede entre MIN y MAX, cerca del máximo.</p>
<h2>¿Y si me sobra aceite?</h2>
<p>Si compras sellado y sobra, guarda el envase bien cerrado, en un lugar fresco y sin sol. Te sirve para completar el nivel entre cambios. Con aceite <a href="/blog/aceite-sellado-o-a-granel/">a granel</a> se sirve la cantidad justa.</p>
<p>Calcula tu cambio con la cantidad exacta en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'que-pasa-si-no-cambio-el-aceite', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => '¿Qué pasa si no cambio el aceite del carro a tiempo?',
  meta => 'Qué le pasa al motor si no cambias el aceite: lodos, desgaste, recalentamiento y motor fundido. Por qué el cambio a tiempo es lo más barato.',
  h1 => '¿Qué pasa si no cambio el aceite a tiempo?',
  lead => 'Estirar el cambio de aceite parece un ahorro. En realidad, es la forma más común de acortar la vida de un motor. Esto es lo que ocurre por dentro.',
  kw => 'qué pasa si no cambio el aceite, motor fundido, lodo en el motor, desgaste del motor, aceite vencido',
  rel => ['/cotizar/', '/cambio-de-aceite-bogota/'], wa => 'Hola, ya me pasé del cambio de aceite, quiero cotizar.',
  faq => [['¿Cuánto me puedo pasar del cambio de aceite?', 'Lo ideal es no pasarse. Unos cientos de kilómetros no dañan el motor, pero el aceite ya está trabajando al límite. Haz el cambio lo antes posible.'],
          ['¿Se puede fundir el motor por no cambiar el aceite?', 'Sí. Sin lubricación suficiente las piezas se rozan, se calientan y pueden soldarse o romperse. Es la avería más costosa de un motor.'],
          ['¿Un aditivo reemplaza el cambio de aceite?', 'No. Ningún aditivo devuelve al aceite viejo sus propiedades ni saca la suciedad que tiene. El cambio es la única solución.']],
  body => <<'H' };
<h2>Lo que hace el aceite (y deja de hacer)</h2>
<p>El aceite cumple cuatro funciones: <b>lubrica</b> (evita el roce entre metales), <b>enfría</b> (se lleva calor de pistones y cojinetes), <b>limpia</b> (arrastra hollín y partículas al filtro) y <b>sella</b> (ayuda a los anillos a mantener la compresión). Con el tiempo pierde viscosidad, se oxida y sus aditivos se agotan. Deja de hacer bien las cuatro cosas.</p>
<h2>La cadena del daño</h2>
<ol class="bl-cadena">
<li><b>El aceite se espesa y se ensucia.</b> Los detergentes se agotan y la suciedad empieza a pegarse.</li>
<li><b>Se forman lodos.</b> Una pasta negra que tapa conductos finos, el colador de la bomba y los taqués.</li>
<li><b>Aumenta el desgaste.</b> Cojinetes, árbol de levas y cilindros trabajan con menos protección.</li>
<li><b>El motor se calienta más.</b> El aceite ya no se lleva el calor como debe.</li>
<li><b>Fallas graves.</b> Consumo de aceite, pérdida de compresión, cojinetes golpeando… y, en el peor caso, motor fundido.</li>
</ol>
<bolt>He visto motores abiertos con lodo como si fuera chocolate espeso. Ese motor no se dañó en un día: se dañó con cada cambio que se dejó pasar. ¡El cambio a tiempo es lo más barato que le puedes hacer a tu carro!</bolt>
<h2>Las cuentas no mienten</h2>
<p>Un cambio de aceite cuesta una fracción mínima de una reparación de motor. Y los daños por falta de mantenimiento muchas veces no los cubre la garantía de un vehículo nuevo: los fabricantes piden demostrar que los cambios se hicieron a tiempo.</p>
<dato t="Tu historial, siempre a mano">Cada cambio que haces con nosotros queda guardado con tu placa en tu <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tarjeta de cambio virtual</a>: fecha, aceite, filtros y kilometraje. Te sirve como respaldo cuando vendas el carro.</dato>
<h2>¿Ya te pasaste?</h2>
<p>No entres en pánico: haz el cambio cuanto antes y, si el motor tiene mucho lodo, pregúntanos. A veces conviene hacer el siguiente cambio más pronto para terminar de limpiarlo. Cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'como-revisar-el-nivel-de-aceite', cat => 'Guías prácticas', fecha => '2026-12-03',
  title => 'Cómo revisar el nivel de aceite del carro paso a paso',
  meta => 'Aprende a revisar el nivel de aceite con la varilla en 1 minuto: cuándo hacerlo, cómo leer MIN y MAX, qué color debe tener y cómo completar.',
  h1 => 'Cómo revisar el nivel de aceite paso a paso',
  lead => 'Es la revisión más importante que puedes hacer tú mismo y toma menos de un minuto. Hazla cada semana o antes de un viaje.',
  kw => 'cómo revisar el nivel de aceite, varilla de aceite, nivel de aceite MIN MAX, medir aceite del carro, completar aceite',
  rel => ['/productos/aceites-carro/', '/cotizar/'], wa => 'Hola, revisé el aceite y tengo una duda.',
  faq => [['¿Se revisa el aceite con el motor frío o caliente?', 'Con el carro en plano y el motor apagado. Si estaba andando, espera unos 5 a 10 minutos para que el aceite baje al cárter. En frío también se puede.'],
          ['¿Cuánto aceite hay entre MIN y MAX?', 'En la mayoría de carros, alrededor de un litro (un cuarto). Por eso se completa de a poco y se vuelve a medir.'],
          ['¿Cada cuánto debo revisar el aceite?', 'Cada semana o cada dos tanqueadas, y siempre antes de un viaje largo.']],
  body => <<'H' };
<h2>Lo que necesitas</h2>
<p>Un trapo o papel limpio y, si vas a completar, aceite de la misma viscosidad que tiene tu motor.</p>
<h2>Paso a paso</h2>
<figure class="bl-fig"><svg viewBox="0 0 640 120" role="img" aria-label="Varilla de aceite con las marcas MIN y MAX"><rect x="20" y="52" width="600" height="16" rx="8" fill="#C9D6EC"/><circle cx="30" cy="60" r="26" fill="#E2231A"/><rect x="420" y="46" width="160" height="28" rx="6" fill="#F5E3A3" opacity=".9"/><rect x="420" y="46" width="118" height="28" rx="6" fill="#D9A21B"/><line x1="440" y1="30" x2="440" y2="90" stroke="#0A2A66" stroke-width="4"/><line x1="560" y1="30" x2="560" y2="90" stroke="#0A2A66" stroke-width="4"/><text x="440" y="110" text-anchor="middle" font-family="Figtree,Arial" font-weight="800" font-size="18" fill="#0A2A66">MAX</text><text x="560" y="110" text-anchor="middle" font-family="Figtree,Arial" font-weight="800" font-size="18" fill="#0A2A66">MIN</text><text x="500" y="24" text-anchor="middle" font-family="Figtree,Arial" font-weight="700" font-size="16" fill="#1565C0">aquí debe quedar</text></svg><figcaption>La mancha de aceite debe quedar entre las dos marcas, idealmente cerca de MAX.</figcaption></figure>
<ol class="sv-pasos">
<li><b>Parquea en plano</b> y apaga el motor. Si venías andando, espera 5 a 10 minutos.</li>
<li><b>Abre el capó y busca la varilla</b>: casi siempre tiene la manija amarilla o naranja.</li>
<li><b>Sácala y límpiala</b> con el trapo, de arriba abajo.</li>
<li><b>Métela hasta el fondo</b> y vuelve a sacarla.</li>
<li><b>Lee el nivel</b>: la marca del aceite debe quedar entre MIN y MAX (pueden ser dos puntos, dos rayas o una zona rayada).</li>
<li><b>Mira el color y la textura</b>: miel a café oscuro es normal; espeso, arenoso o con aspecto de café con leche no.</li>
</ol>
<bolt>Si el aceite se ve como café con leche o mayonesa, ¡alerta! Puede ser refrigerante mezclado con el aceite. No sigas andando y llévalo a revisar.</bolt>
<h2>Si el nivel está bajo</h2>
<p>Quita la tapa de llenado (arriba del motor, con el dibujo de la aceitera) y agrega aceite de la <b>misma viscosidad</b> de a medio cuarto. Espera un minuto y vuelve a medir. No llenes por encima de MAX.</p>
<dato t="¿Baja mucho entre cambios?">Si tienes que completar más de un cuarto entre cambio y cambio, hay una fuga o el motor está consumiendo aceite. Revisa si hay manchas debajo del carro o humo azul y pregúntanos.</dato>
<p>¿Necesitas aceite para completar? Míralo en <a href="/productos/aceites-carro/">aceites para carro</a>.</p>
H

push @B, { slug => 'cambio-de-aceite-para-taxis-en-bogota', cat => 'Vehículos de trabajo', fecha => '2026-12-03',
  title => 'Cambio de aceite para taxis en Bogotá: cada cuánto y qué aceite',
  meta => 'Guía de cambio de aceite para taxistas en Bogotá: servicio severo, kilometraje, aceite para taxi a gas, filtros y promoción para taxis en la tarjeta.',
  h1 => 'Cambio de aceite para taxis en Bogotá',
  lead => 'Un taxi en Bogotá trabaja en las peores condiciones para un motor: muchas horas, trancones, arranques y paradas. Con el aceite correcto y el cambio a tiempo, el motor rinde muchos más kilómetros.',
  kw => 'cambio de aceite taxi Bogotá, aceite para taxi, aceite taxi a gas, GNV aceite, mantenimiento taxi',
  rel => ['/cotizar/', '/registro/', '/cambio-de-aceite-bogota/'], wa => 'Hola, soy taxista y quiero cotizar el cambio de aceite.',
  faq => [['¿Cada cuánto debe cambiar el aceite un taxi?', 'Por kilometraje y según el aceite: mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km. Por el uso intenso, nunca lo estires.'],
          ['¿Hay aceite especial para taxis a gas?', 'Hay aceites formulados para motores a gas natural vehicular (GNV). Si tu taxi está convertido, pregúntanos cuál le conviene.'],
          ['¿Los taxis tienen promoción?', 'Sí: en la tarjeta de cambio, por cada 5 cambios el sexto paga la mitad, igual que los carros particulares.']],
  body => <<'H' };
<h2>Un taxi siempre está en «servicio severo»</h2>
<p>Los manuales distinguen el servicio normal del severo. Un taxi cumple todas las condiciones del severo: muchas horas de motor encendido, trancones, ralentí prolongado y arranques continuos. Un motor puede pasar horas encendido sin sumar muchos kilómetros, y el aceite igual se desgasta.</p>
<h2>¿Qué aceite usar?</h2>
<ul>
<li><b>La viscosidad del manual</b>: en los taxis más comunes suele ser 10W30, 5W30 o 20W50, según el motor y su kilometraje.</li>
<li><b>Semisintético o sintético</b> si haces muchos kilómetros al mes: aguantan mejor el calor del trancón.</li>
<li><b>A gas (GNV)</b>: existen aceites formulados para motores a gas natural. Si tu taxi está convertido, pregúntanos.</li>
</ul>
<bolt>Los taxistas son de mis clientes favoritos: vienen seguido y saben lo que es cuidar la herramienta de trabajo. Y como cada cambio queda en la tarjeta, ¡el sexto les sale a mitad de precio!</bolt>
<h2>Controla por kilometraje, no por memoria</h2>
<p>Un taxi puede hacer 5.000 km en pocas semanas. Anota el kilometraje del cambio o, mejor, deja que lo guardemos: en tu <a href="/registro/">tarjeta de cambio virtual</a> ves cuándo te toca el próximo con solo tu placa.</p>
<h2>No te olvides de</h2>
<ul>
<li><b>Filtro de aceite</b> en cada cambio.</li>
<li><b>Filtro de aire</b> revisado en cada visita: el polvo de la calle lo tapa rápido.</li>
<li><b>Refrigerante</b> en buen nivel: el trancón calienta el motor (lee <a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante en Bogotá</a>).</li>
<li><b>Pastillas de freno</b>: un taxi frena miles de veces al día.</li>
</ul>
<dato t="Promoción de la tarjeta">Carros y taxis: por cada 5 cambios, el 6.º paga la mitad. Y con el cambio completo (aceite, filtro de aceite y filtro de aire), la mano de obra es gratis.</dato>
<p>Atendemos de lunes a sábado de 8:00 a.m. a 5:30 p.m. (miércoles de 8:00 a.m. a 6:00 p.m.) y domingos y festivos de 9:00 a.m. a 12:30 p.m., en Hacienda Los Molinos. Cotiza en el <a href="/cotizar/">cotizador</a>.</p>
H

push @B, { slug => 'cada-cuanto-cambiar-la-valvulina', cat => 'Líquidos', fecha => '2026-12-03',
  title => 'Valvulina: qué es y cada cuánto cambiarla (caja y diferencial)',
  meta => 'Qué es la valvulina, para qué sirve en la caja de cambios y el diferencial, cada cuánto cambiarla, síntomas y diferencia con el ATF.',
  h1 => 'Valvulina: qué es y cada cuánto cambiarla',
  lead => 'El aceite de motor no es el único que tu carro necesita. La caja de cambios y el diferencial tienen su propio aceite: la valvulina.',
  kw => 'valvulina, cambio de valvulina, cada cuánto cambiar la valvulina, aceite de caja, 80W90, valvulina diferencial',
  rel => ['/servicios/cambio-de-valvulina/', '/liquidos/', '/productos/valvulinas-hidraulicos/'], wa => 'Hola, quiero cotizar el cambio de valvulina.',
  faq => [['¿Cada cuánto se cambia la valvulina?', 'Depende del fabricante: muchos indican entre 40.000 y 60.000 km, y antes si el vehículo trabaja con carga o en condiciones severas. Revisa el manual.'],
          ['¿La valvulina es lo mismo que el aceite de caja automática?', 'No. Las cajas manuales y los diferenciales usan valvulina (por ejemplo 75W90 u 80W90); las automáticas usan ATF, un aceite distinto.'],
          ['¿Cuánto cobran por cambiar la valvulina?', 'La mano de obra es de {{money:mano_obra_valvulina}}, más la valvulina según los litros que lleva tu vehículo.']],
  body => <<'H' };
<h2>¿Qué es la valvulina?</h2>
<p>Es un aceite más grueso que el de motor, con aditivos de extrema presión, pensado para los engranajes. En las cajas manuales lubrica los piñones y los sincronizadores; en el diferencial, la corona y el piñón, que trabajan con muchísima presión.</p>
<h2>Normas y viscosidades</h2>
<ul>
<li><b>75W90 y 80W90</b>: las más comunes en cajas manuales y diferenciales.</li>
<li><b>85W140</b>: diferenciales de vehículos pesados.</li>
<li><b>API GL-4 o GL-5</b>: el manual dice cuál. Muchas cajas manuales piden GL-4, porque los aditivos de la GL-5 pueden afectar los sincronizadores de bronce.</li>
</ul>
<bolt>Si los cambios entran duros, sobre todo en frío, o la caja suena más de lo normal, puede ser la valvulina. Pregúntanos antes de pensar en una reparación de caja.</bolt>
<h2>¿Cada cuánto se cambia?</h2>
<p>Muchos fabricantes indican entre <b>40.000 y 60.000 km</b>, y algunos la dan «de por vida». En la práctica, con trancones, carga o remolque, conviene cambiarla. La valvulina vieja pierde sus aditivos y acumula partículas metálicas del desgaste.</p>
<h2>Síntomas de valvulina gastada o baja</h2>
<ul>
<li>Cambios duros o que raspan.</li>
<li>Zumbido o aullido que aumenta con la velocidad (diferencial).</li>
<li>Olor a quemado o fugas por los retenes.</li>
</ul>
<dato t="Cómo lo cotizas">En <a href="/liquidos/">cambio de líquidos</a> eliges tu vehículo y la marca de valvulina, y calculamos los litros y cuartos que lleva. La mano de obra es de {{money:mano_obra_valvulina}}.</dato>
<p>Más información en <a href="/servicios/cambio-de-valvulina/">cambio de valvulina</a>.</p>
H

push @B, { slug => 'cambio-de-liquido-de-frenos', cat => 'Líquidos', fecha => '2026-12-03',
  title => 'Líquido de frenos: cada cuánto cambiarlo y por qué es clave',
  meta => 'Por qué el líquido de frenos absorbe humedad, cada cuánto cambiarlo, DOT 3, DOT 4 y DOT 5.1, síntomas y precios del cambio en Bogotá.',
  h1 => 'Líquido de frenos: cada cuánto cambiarlo',
  lead => 'Casi nadie se acuerda del líquido de frenos hasta que el pedal se siente raro. Y es, literalmente, lo que hace que tu carro se detenga.',
  kw => 'líquido de frenos, cada cuánto cambiar líquido de frenos, DOT 4, cambio líquido de frenos Bogotá, pedal de freno esponjoso',
  rel => ['/servicios/cambio-de-liquido-de-frenos/', '/liquidos/', '/servicios/cambio-de-pastillas-de-frenos/'], wa => 'Hola, quiero cotizar el cambio de líquido de frenos.',
  faq => [['¿Cada cuánto se cambia el líquido de frenos?', 'La mayoría de fabricantes recomiendan cada 2 años, sin importar el kilometraje, porque absorbe humedad con el tiempo.'],
          ['¿Puedo mezclar DOT 3 y DOT 4?', 'DOT 3, DOT 4 y DOT 5.1 son compatibles entre sí, pero lo ideal es usar el que indica el fabricante. El DOT 5 (silicona) no se mezcla con ninguno.'],
          ['¿Cuánto vale el cambio de líquido de frenos?', 'Con ATE DOT 4, {{money:fr-ate}}; con Cofre DOT 4, {{money:fr-cofre}}. El litro está incluido.']],
  body => <<'H' };
<h2>¿Por qué se cambia si no se gasta?</h2>
<p>El líquido de frenos es <b>higroscópico</b>: absorbe la humedad del aire con el tiempo. Con agua, su punto de ebullición baja mucho. En una bajada larga o una frenada fuerte, el líquido se calienta, se forman burbujas de vapor y el pedal se va al fondo. Por eso se cambia por tiempo, no por kilometraje.</p>
<dato t="El dato técnico">Un DOT 4 nuevo hierve por encima de 230 °C. Con humedad acumulada puede bajar a unos 155 °C. Las bajadas largas de las vías que salen de Bogotá ponen a prueba esa diferencia.</dato>
<h2>DOT 3, DOT 4 y DOT 5.1</h2>
<ul>
<li><b>DOT 3</b>: el más básico, punto de ebullición menor.</li>
<li><b>DOT 4</b>: el más usado en carros modernos, con ABS.</li>
<li><b>DOT 5.1</b>: mayor resistencia a la temperatura; compatible con los anteriores.</li>
<li><b>DOT 5</b>: a base de silicona, <b>no se mezcla</b> con los demás.</li>
</ul>
<bolt>Si al frenar sientes el pedal esponjoso o tienes que bombearlo, no es normal. ¡Con los frenos no se juega! Revisa el líquido y las pastillas.</bolt>
<h2>Síntomas</h2>
<ul>
<li>Pedal blando, esponjoso o que baja más de lo normal.</li>
<li>Líquido oscuro en el depósito (el nuevo es casi transparente o ámbar claro).</li>
<li>Nivel bajo: puede indicar pastillas gastadas o una fuga.</li>
</ul>
<h2>Precios del cambio</h2>
<table class="sv-tabla bl-tabla"><thead><tr><th>Líquido</th><th>Valor del cambio</th></tr></thead><tbody><tr><td>ATE SL DOT 4</td><td>{{money:fr-ate}}</td></tr><tr><td>Cofre DOT 4</td><td>{{money:fr-cofre}}</td></tr></tbody></table>
<p>Con el litro incluido. Cotízalo y agéndalo en <a href="/liquidos/">cambio de líquidos</a> o mira el servicio de <a href="/servicios/cambio-de-liquido-de-frenos/">cambio de líquido de frenos</a>.</p>
H

push @B, { slug => 'refrigerante-del-carro-en-bogota', cat => 'Líquidos', fecha => '2026-12-03',
  title => 'Refrigerante del carro en Bogotá: por qué no basta el agua',
  meta => 'Por qué el carro necesita refrigerante y no agua en Bogotá (a 2.600 m el agua hierve a unos 91 °C), cada cuánto cambiarlo y cómo no mezclarlo mal.',
  h1 => 'Refrigerante del carro en Bogotá: por qué no basta con agua',
  lead => 'En Bogotá el agua hierve antes que a nivel del mar. Y el sistema de enfriamiento no solo enfría: también protege contra la corrosión. Por eso el refrigerante importa.',
  kw => 'refrigerante carro, refrigerante Bogotá, cambio de refrigerante, agua en el radiador, carro recalentado, anticongelante',
  rel => ['/servicios/cambio-de-refrigerante/', '/liquidos/', '/productos/refrigerantes/'], wa => 'Hola, quiero cotizar el cambio de refrigerante.',
  faq => [['¿Puedo echarle solo agua al radiador?', 'En una emergencia, para llegar al taller. Pero el agua sola hierve antes, oxida el sistema y deja sarro. Lo correcto es refrigerante.'],
          ['¿Cada cuánto se cambia el refrigerante?', 'Muchos fabricantes recomiendan cada 2 años o 40.000 km; los de larga duración pueden durar más. Revisa el manual.'],
          ['¿Cuánto vale el cambio de refrigerante?', 'De {{money:rf-fl}} a {{money:rf-lm}} según la marca, con aditivo limpiador Liqui Moly y máquina de succión incluidos.']],
  body => <<'H' };
<h2>Bogotá y el punto de ebullición</h2>
<p>A nivel del mar el agua hierve a 100 °C. En Bogotá, a unos 2.600 metros de altura, la presión del aire es menor y el agua hierve a unos <b>91 °C</b>. Un motor trabaja normalmente entre 85 y 105 °C. ¿Ves el problema?</p>
<p>El sistema de enfriamiento está presurizado (la tapa del radiador sube el punto de ebullición) y el refrigerante, a base de glicol, lo sube aún más. Con agua sola, el margen se reduce y en un trancón o una subida el motor se puede recalentar.</p>
<bolt>Nunca, nunca abras la tapa del radiador con el motor caliente. El líquido sale a presión y quema. Espera a que enfríe o pásate por el taller.</bolt>
<h2>No solo enfría</h2>
<ul>
<li><b>Anticorrosión</b>: protege el radiador, la bomba de agua y el bloque del óxido.</li>
<li><b>Lubrica</b> el sello de la bomba de agua.</li>
<li><b>Evita el sarro</b> que dejan los minerales del agua de la llave.</li>
</ul>
<h2>Cuidado al mezclar</h2>
<p>Hay refrigerantes de distinta química (orgánicos, inorgánicos, híbridos). Algunos, mezclados, forman una especie de gel que tapa el radiador. Si vas a completar, usa el mismo tipo o pregúntanos.</p>
<dato t="Señales de alerta">Aguja de temperatura más alta de lo normal, olor dulce, manchas verdes, rosadas o naranjas debajo del carro, o tener que completar el depósito a menudo.</dato>
<h2>Cómo lo cambiamos</h2>
<p>Con <b>máquina de succión</b> y <b>aditivo limpiador Liqui Moly</b> incluido, para sacar el refrigerante viejo y la suciedad del sistema. Precios según la marca: de {{money:rf-fl}} a {{money:rf-lm}}. Cotízalo en <a href="/liquidos/">cambio de líquidos</a>.</p>
H

push @B, { slug => 'liquido-hidraulico-de-la-direccion', cat => 'Líquidos', fecha => '2026-12-03',
  title => 'Líquido hidráulico de la dirección: síntomas y cuándo cambiarlo',
  meta => 'Para qué sirve el líquido de la dirección hidráulica, síntomas de que está bajo o viejo (ruido al girar, timón duro) y cuándo cambiarlo.',
  h1 => 'Líquido hidráulico de la dirección: cuándo cambiarlo',
  lead => 'Si tu carro tiene dirección hidráulica, un líquido limpio es la diferencia entre un timón suave y una bomba ruidosa y costosa.',
  kw => 'líquido hidráulico dirección, dirección hidráulica ruido, timón duro, cambio de hidráulico, ATF dirección',
  rel => ['/servicios/cambio-de-hidraulico/', '/liquidos/'], wa => 'Hola, quiero cotizar el cambio de líquido hidráulico.',
  faq => [['¿Todos los carros tienen líquido de dirección?', 'No. Muchos carros modernos tienen dirección eléctrica (EPS), que no usa líquido. Si tu carro tiene depósito de dirección, es hidráulica.'],
          ['¿Por qué suena la dirección al girar?', 'Un zumbido o chillido al girar suele indicar líquido bajo, viejo o aire en el sistema. Revisa el nivel lo antes posible.'],
          ['¿Cuánto vale el cambio de hidráulico?', 'El económico, {{money:hi-bas}}; con ACDelco ATF 3, {{money:hi-ac}}, con lavado repetitivo.']],
  body => <<'H' };
<h2>¿Cómo funciona?</h2>
<p>Una bomba movida por el motor empuja líquido a presión hacia la caja de dirección y te ayuda a girar el timón. Ese líquido transmite la fuerza, lubrica la bomba y protege los sellos.</p>
<h2>¿Mi carro lo tiene?</h2>
<p>Abre el capó y busca un depósito pequeño, con tapa que suele tener el dibujo de un timón. Si no lo encuentras, puede que tu carro tenga <b>dirección eléctrica</b>, que no usa líquido.</p>
<bolt>¿Tu timón chilla cuando lo giras a fondo al parquear? Eso me molesta en los oídos… y a la bomba le molesta todavía más. Revisa el nivel.</bolt>
<h2>Síntomas de un líquido bajo o viejo</h2>
<ul>
<li>Zumbido o chillido al girar, sobre todo a fondo.</li>
<li>Timón duro o que se siente a saltos.</li>
<li>Líquido oscuro o con olor a quemado en el depósito.</li>
<li>Manchas rojizas debajo del carro.</li>
</ul>
<h2>¿Cuándo cambiarlo?</h2>
<p>Muchos fabricantes no le ponen un intervalo fijo, pero el líquido se contamina con el desgaste de la bomba y los sellos. Si está oscuro, huele a quemado o tiene más de unos años, conviene cambiarlo. Usa el tipo que pide el fabricante: muchos sistemas usan <b>ATF</b> (Dexron) y otros un líquido específico.</p>
<dato t="Lavado repetitivo">Al cambiarlo hacemos lavado repetitivo: sacamos y ponemos líquido varias veces hasta que sale limpio, porque con una sola pasada queda líquido viejo en la caja y las mangueras.</dato>
<p>Precios: económico {{money:hi-bas}} o ACDelco ATF 3 {{money:hi-ac}}. Cotízalo en <a href="/liquidos/">cambio de líquidos</a>.</p>
H

push @B, { slug => 'mitos-del-cambio-de-aceite', cat => 'Mantenimiento', fecha => '2026-12-03',
  title => '10 mitos del cambio de aceite que te salen caros',
  meta => '¿El aceite negro hay que cambiarlo? ¿El sintético causa fugas? ¿Más grueso protege más? Desmentimos 10 mitos del cambio de aceite.',
  h1 => '10 mitos del cambio de aceite (y la verdad)',
  lead => 'Entre consejos de vecino, foros y lo que «siempre se ha hecho», hay mucha información errada sobre el aceite. Estos son los mitos que más escuchamos en el taller.',
  kw => 'mitos del aceite, aceite sintético fugas, aceite negro cambiar, aceite más grueso, mitos cambio de aceite',
  rel => ['/cotizar/', '/consejos/'], wa => 'Hola, tengo una duda sobre el aceite de mi carro.',
  faq => [['¿Es verdad que el aceite sintético causa fugas?', 'No. El sintético no daña empaques. Si un motor viejo ya tenía empaques endurecidos, el sintético puede encontrar la fuga que ya existía.'],
          ['¿Hay que dejar calentar el carro varios minutos?', 'No hace falta: basta con 30 segundos a un minuto y luego andar suave los primeros kilómetros.'],
          ['¿Un aceite más caro siempre es mejor?', 'No necesariamente. El mejor aceite es el que cumple la viscosidad y la norma que pide tu motor.']],
  body => <<'H' };
<div class="bl-mitos">
<div><h2>1. «Si el aceite está negro, hay que cambiarlo»</h2><p><b>Falso.</b> El aceite se oscurece porque sus detergentes atrapan la suciedad, que es su trabajo. En diésel se pone negro en días. Guíate por kilometraje, fecha y nivel.</p></div>
<div><h2>2. «Más grueso protege más»</h2><p><b>Falso.</b> Un aceite más espeso que el indicado tarda más en llegar a las piezas al arrancar. Usa la viscosidad del manual (lee <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa 20W50</a>).</p></div>
<div><h2>3. «El sintético daña los empaques y causa fugas»</h2><p><b>Falso.</b> Los sintéticos modernos son compatibles con los sellos. En motores con empaques ya endurecidos puede aparecer una fuga que ya existía.</p></div>
<div><h2>4. «Si pasé a sintético no puedo volver a mineral»</h2><p><b>Falso.</b> Se puede. Solo recuerda que el intervalo vuelve a ser el del mineral.</p></div>
<div><h2>5. «Si el nivel está bien, no hay que cambiarlo»</h2><p><b>Falso.</b> El nivel dice cuánto aceite hay, no en qué estado está. El aceite viejo pierde aditivos aunque esté completo.</p></div>
<div><h2>6. «Hay que cambiarlo cada 3.000 km siempre»</h2><p><b>Depende.</b> Era así con aceites antiguos. Hoy el intervalo depende del tipo: 5.000, 7.000 o 10.000 km según sea mineral, semisintético o sintético.</p></div>
<div><h2>7. «Un aditivo hace que el aceite dure el doble»</h2><p><b>Falso.</b> Los aceites ya traen su paquete de aditivos. Ningún frasco reemplaza un cambio a tiempo.</p></div>
<div><h2>8. «Si el carro anda poco, el aceite no se gasta»</h2><p><b>Falso.</b> El aceite se oxida y absorbe humedad con el tiempo. Por eso existen los intervalos por fecha.</p></div>
<div><h2>9. «Hay que calentar el motor 10 minutos»</h2><p><b>Falso.</b> Con 30 segundos a un minuto basta; después anda suave hasta que la temperatura suba. El ralentí largo gasta combustible y diluye el aceite.</p></div>
<div><h2>10. «El filtro se puede cambiar cada dos cambios»</h2><p><b>Mala idea.</b> El filtro viejo guarda aceite sucio que contamina el nuevo. Cámbialo siempre (<a href="/blog/filtro-de-aceite-cuando-cambiarlo/">más sobre el filtro</a>).</p></div>
</div>
<bolt>Mi mito favorito es el del «aceite milagroso que nunca se cambia». ¡Guau, ojalá existiera! Mientras tanto, lo que funciona es el aceite correcto, el filtro nuevo y el cambio a tiempo.</bolt>
<p>¿Tienes otra duda? Mira los <a href="/consejos/">consejos de Bolt</a> o escríbenos por WhatsApp.</p>
H

push @B, { slug => 'tarjeta-de-cambio-de-aceite-virtual', cat => 'Multiservicios JRG', fecha => '2026-12-03',
  title => 'Tarjeta de cambio de aceite virtual: historial con tu placa',
  meta => 'Consulta tu historial de cambios de aceite con tu placa, el próximo cambio y la promoción de fidelidad: el 6.º o 7.º cambio a mitad de precio.',
  h1 => 'Tu tarjeta de cambio de aceite, ahora virtual',
  lead => 'La tarjeta de papel se pierde, se moja o se queda en la guantera. En Multiservicios JRG tu historial queda guardado con tu placa y lo consultas desde el celular.',
  kw => 'tarjeta de cambio de aceite, historial cambio de aceite placa, promoción cambio de aceite, cambio de aceite gratis, fidelidad taller Bogotá',
  rel => ['/registro/', '/cotizar/'], wa => 'Hola, quiero registrar mi vehículo en la tarjeta de cambio.',
  faq => [['¿Cómo consulto mi tarjeta?', 'Entra a la sección de registro de la página, toca «Solo quiero ver mi tarjeta de cambio» y escribe tu placa.'],
          ['¿Cómo funciona la promoción?', 'En carros y taxis, por cada 5 cambios el sexto paga la mitad. En camionetas y camiones, por cada 6 cambios el séptimo paga la mitad. Después de la promoción la cuenta vuelve a empezar. Las motos no aplican.'],
          ['¿Mis datos quedan públicos?', 'No. La tarjeta muestra el celular y el correo parcialmente ocultos, y solo el taller puede modificarla.']],
  body => <<'H' };
<h2>Qué ves en tu tarjeta</h2>
<ul>
<li><b>Cada cambio</b>: fecha, aceite, cantidad, filtros de aire, aceite y combustible, kilometraje y valor.</li>
<li><b>El próximo cambio</b>: en kilómetros o por fecha, según cómo controlemos tu vehículo.</li>
<li><b>Tus sellos de la promoción</b>: cuántos cambios llevas y cuántos te faltan para el de mitad de precio.</li>
</ul>
<p>Es de <b>solo lectura</b>: la llena el taller y nadie más puede cambiarla. Así tu historial es confiable, también como respaldo cuando vendas el carro.</p>
<h2>La promoción de fidelidad</h2>
<div class="bl-sellos" aria-label="Ejemplo de la tarjeta de carros y taxis"><span>1</span><span>2</span><span>3</span><span>4</span><span>5</span><span class="m">6<small>½</small></span></div>
<div class="bl-grid3">
<div class="bl-card"><span class="bl-tag min">Carros y taxis</span><b>6.º cambio</b><small>a mitad de precio</small></div>
<div class="bl-card"><span class="bl-tag semi">Camionetas y camiones</span><b>7.º cambio</b><small>a mitad de precio</small></div>
<div class="bl-card"><span class="bl-tag sint">Siempre</span><b>Mano de obra gratis</b><small>con el cambio completo</small></div>
</div>
<p>Después del cambio de la promoción, la cuenta vuelve a empezar en 1, igual que con la tarjeta de papel. (Las motos no aplican para la promoción, pero su historial también queda guardado).</p>
<bolt>Yo llevo la cuenta de todos los carros del barrio… bueno, la lleva el sistema, pero yo superviso. ¡Cuando te toque el de mitad de precio, te lo decimos!</bolt>
<h2>Cómo registrarte</h2>
<ol class="sv-pasos">
<li><b>Escanea el QR</b> en el local o entra a <a href="/registro/">registro</a>.</li>
<li>Elige <b>«Es mi primera vez»</b> o <b>«Ya he cambiado aquí»</b>.</li>
<li>Responde paso a paso: placa, vehículo, aceite y kilometraje. Todo se elige de listas, sin escribir de más.</li>
<li>El taller confirma tu registro y queda en tu tarjeta.</li>
</ol>
<dato t="¿Solo quieres verla?">En <a href="/registro/">registro</a>, toca «Solo quiero ver mi tarjeta de cambio» y escribe tu placa. Tu celular y correo aparecen parcialmente ocultos para cuidar tus datos.</dato>
H

return \@B;
