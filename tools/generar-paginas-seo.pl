use strict;
use warnings;
use utf8;
use File::Path qw(make_path);
use FindBin;
binmode(STDOUT, ':encoding(UTF-8)');

# Genera las páginas SEO por carpeta (/cotizar/, /productos/<categoría>/, etc.) a partir de index.html.
# Vuelve a correrlo cada vez que cambie el menú, el pie de página o la lista de <script> de index.html:
# es idempotente (no duplica los href= ni el canonical si ya existen). Requiere Perl (ya viene con Git Bash).
#   perl tools/generar-paginas-seo.pl
my $ROOT = "$FindBin::Bin/..";
my $DOMAIN = 'https://multiserviciosjrg.com';

open(my $fh, '<:encoding(UTF-8)', "$ROOT/index.html") or die "no puedo leer index.html: $!";
my $orig = do { local $/; <$fh> };
close $fh;

# ---------- 1) Agregar href= real a los enlaces de navegación (data-go) ----------
my %hrefmap = (
  'inicio'                 => '/',
  'cotizar'                => '/cotizar/',
  'productos'              => '/productos/',
  'liquidos'               => '/liquidos/',
  'nosotros'               => '/nosotros/',
  'contacto'               => '/contacto/',
  'registro'               => '/registro/',
  'productos?cat=ac'       => '/productos/aceites-carro/',
  'productos?cat=am'       => '/productos/aceites-moto/',
  'productos?cat=vh'       => '/productos/valvulinas-hidraulicos/',
  'productos?cat=fa'       => '/productos/filtros-aire/',
  'productos?cat=fi'       => '/productos/filtros-aceite/',
  'productos?cat=fc'       => '/productos/filtros-combustible/',
  'productos?cat=fw'       => '/productos/filtros-agua/',
  'productos?cat=gr'       => '/productos/grasas/',
  'productos?cat=amb'      => '/productos/ambientadores/',
  'productos?cat=sil'      => '/productos/siliconas-brillo/',
  'productos?cat=bel'      => '/productos/belleza-vehiculo/',
  'productos?cat=adi'      => '/productos/aditivos/',
  'productos?cat=ref'      => '/productos/refrigerantes/',
  'productos?cat=fre'      => '/productos/frenos/',
  'productos?cat=bat'      => '/productos/baterias/',
  'productos?cat=plu'      => '/productos/plumillas/',
  'productos?cat=bom'      => '/productos/bombillos-electricos/',
  'productos?cat=tor'      => '/productos/tornilleria-seguridad/',
  'datos'                  => '/datos/',
  'terminos'               => '/terminos/',
);
# Carpeta de cada vista, para los enlaces <a data-go="vista?parametros"> (ej. contacto?to=cita -> /contacto/)
my %viewfolder = (inicio=>'/', cotizar=>'/cotizar/', productos=>'/productos/', liquidos=>'/liquidos/',
  nosotros=>'/nosotros/', contacto=>'/contacto/', registro=>'/registro/', datos=>'/datos/',
  terminos=>'/terminos/', qr=>'/qr/', ingreso=>'/ingreso/');
my $base = $orig;
my $nrepl = 0;
for my $k (sort keys %hrefmap) {
  my $old = qq{data-go="$k"};
  my $already = qq{href="$hrefmap{$k}" data-go="$k"};
  next if index($base,$already) >= 0;   # ya tiene su href: no duplicar
  my $c = () = $base =~ /\Q$old\E/g;
  die "no encontre '$old' en index.html" if $c < 1;
  $nrepl += $c;
  $base =~ s/\Q$old\E/$already/g;
}
# Enlaces <a> con data-go y parámetros que aún no tienen href: se les pone la carpeta de su vista
$base =~ s{(<a\b)([^>]*>)}{
  my ($t,$rest) = ($1,$2);
  if ($rest !~ /\bhref=/ && $rest =~ /data-go="([a-z]+)\?/ && $viewfolder{$1}) { $nrepl++; qq{$t href="$viewfolder{$1}"$rest} } else { "$t$rest" }
}ge;
print "hrefs agregados: $nrepl\n";

# ---------- 2) Agregar canonical a la portada (index.html en vivo), si no lo tiene ----------
my $home_old = q{<title>Cambio de aceite y lubricación en Bogotá | Multiservicios JRG</title><meta name="description" content="Cambio de aceite en el sur de Bogotá (Hacienda Los Molinos) con máquina de succión: filtros, frenos, líquidos y lubricantes para carro, moto, taxi y camión. Cotiza en línea.">};
if (index($base, qq{<link rel="canonical" href="$DOMAIN/">}) >= 0) {
  print "index.html: canonical ya estaba\n";
} else {
  die "no encontre el bloque title/description" unless index($base,$home_old) >= 0;
  my $home_new = $home_old . qq{<link rel="canonical" href="$DOMAIN/">};
  $base =~ s/\Q$home_old\E/$home_new/;
  print "index.html: canonical agregado\n";
}
open(my $outh, '>:encoding(UTF-8)', "$ROOT/index.html") or die $!;
print $outh $base;
close $outh;

# ---------- 3) Anclas compartidas para las páginas clon ----------
my $anchor_head = q{<title>Cambio de aceite y lubricación en Bogotá | Multiservicios JRG</title><meta name="description" content="Cambio de aceite en el sur de Bogotá (Hacienda Los Molinos) con máquina de succión: filtros, frenos, líquidos y lubricantes para carro, moto, taxi y camión. Cotiza en línea.">};
my $anchor_og   = q{<meta property="og:title" content="Multiservicios JRG: cambio de aceite, lubricación y tienda automotriz en Bogotá"><meta property="og:description" content="Cambio de aceite en el sur de Bogotá (Hacienda Los Molinos) con máquina de succión: filtros, frenos, líquidos y lubricantes para carro, moto, taxi y camión. Cotiza en línea."><meta property="og:url" content="https://multiserviciosjrg.com/">};
my ($navver) = $base =~ m{<script src="js/navidad\.js\?v=([0-9a-z]+)" defer></script>};
die "no encontre la version de js/navidad.js en index.html" unless $navver;
my $anchor_boot_tag = qq{<script src="js/navidad.js?v=$navver" defer></script>};

my $anchor_cotizar  = q{<section class="view" id="v-cotizar"><div class="pagehead"><div class="wrap"><h1>Cotiza tu cambio de aceite</h1><p>Elige tu vehículo y tu aceite y recibe el valor estimado en segundos. Con el cambio completo, la mano de obra es gratis.</p></div></div>};
my $anchor_nosotros = q{<section class="view" id="v-nosotros"><div class="pagehead"><div class="wrap"><h1>Quiénes somos</h1><p>Experiencia en lubricación y mantenimiento automotriz, con un servicio transparente y cercano.</p></div></div>};
my $anchor_contacto = q{<section class="view" id="v-contacto"><div class="pagehead"><div class="wrap"><h1>Hablemos</h1><p>Solicita tu cita desde aquí o escríbenos con el botón de WhatsApp.</p></div></div>};
my $anchor_liquidos = q{<section class="view" id="v-liquidos"><div class="pagehead"><div class="wrap"><h1>Cambio de líquidos</h1><p>Frenos, valvulina, refrigerante e hidráulico, con máquina de succión y el producto que tú elijas. Mira la marca, el valor y todo lo que le hacemos a tu vehículo.</p></div></div>};
my $anchor_registro = q{<section class="view" id="v-registro"><div class="pagehead"><div class="wrap"><h1>Registra tu cambio de aceite</h1><p>Elige una opción. Es rápido y te vamos guiando paso a paso. Aquí también ves tu tarjeta de cambio y tu kilometraje.</p></div></div>};
my $anchor_productos = q{<section class="view" id="v-productos"><div class="pagehead"><div class="wrap"><h1>Tienda JRG</h1><p>Nuestro inventario completo con precios. Busca por nombre, marca, referencia, viscosidad o vehículo.</p><input id="pq" class="bigsearch" type="search" placeholder="Buscar producto: Castrol 20W50, filtro Kia Picanto, ambientador…" aria-label="Buscar producto"></div></div>};
my $anchor_datos    = q{<section class="view" id="v-datos"><div class="pagehead"><div class="wrap"><h1>Tratamiento de datos personales</h1>};
my $anchor_terminos = q{<section class="view" id="v-terminos"><div class="pagehead"><div class="wrap"><h1>Términos y condiciones</h1>};
my $anchor_qr       = q{<section class="view" id="v-qr"><div class="pagehead"><div class="wrap"><h1>Código QR del registro</h1>};
my $productos_h1p = q{<h1>Tienda JRG</h1><p>Nuestro inventario completo con precios. Busca por nombre, marca, referencia, viscosidad o vehículo.</p>};

for my $a ($anchor_head,$anchor_og,$anchor_boot_tag,$anchor_cotizar,$anchor_nosotros,$anchor_contacto,$anchor_liquidos,$anchor_registro,$anchor_productos) {
  die "ancla no encontrada:\n$a\n" unless index($base,$a) >= 0;
}

sub hesc { my $t = shift // ''; $t =~ s/&/&amp;/g; $t =~ s/</&lt;/g; $t =~ s/>/&gt;/g; $t =~ s/"/&quot;/g; $t }
sub jesc { my $t = shift // ''; $t =~ s/\\/\\\\/g; $t =~ s/"/\\"/g; $t =~ s{</}{<\\/}g; $t }
# JSON-LD FAQPage para una lista de [pregunta, respuesta]
sub faq_ld {
  my ($faq) = @_;
  return '' unless $faq && @$faq;
  return '<script type="application/ld+json">{"@context":"https://schema.org","@type":"FAQPage","mainEntity":[' .
    join(',', map { '{"@type":"Question","name":"' . jesc($_->[0]) . '","acceptedAnswer":{"@type":"Answer","text":"' . jesc($_->[1]) . '"}}' } @$faq) . ']}</script>';
}
sub seo_block {
  my ($h2,$p1,$p2,$faq) = @_;
  my $f = ($faq && @$faq) ? '<div class="seo-faq"><h3>Preguntas frecuentes</h3>' . join('', map { '<details><summary>' . hesc($_->[0]) . '</summary><p>' . hesc($_->[1]) . '</p></details>' } @$faq) . '</div>' . faq_ld($faq) : '';
  return qq{<div class="wrap" style="padding:28px 0 36px"><h2>$h2</h2><p>$p1</p><p>$p2</p>$f</div>};
}
# Precios de los líquidos (js/precios-servicios.js) para las preguntas frecuentes
my %PS;
{ open(my $pf, '<:encoding(UTF-8)', "$ROOT/js/precios-servicios.js") or die $!; local $/; my $t = <$pf>; close $pf; while ($t =~ /'?([a-z_-]+)'?\s*:\s*(\d+)/g) { $PS{$1} = $2 } }
sub pesos { my $n = shift; 1 while $n =~ s/^(\d+)(\d{3})/$1.$2/; "\$$n" }
my $HORARIO = 'lunes a sábado de 8:00 a.m. a 5:30 p.m. y domingos y festivos de 9:00 a.m. a 12:30 p.m.';

# ---------- 4) Páginas principales ----------
my @main = (
 { folder=>'cotizar', view=>'cotizar', anchor=>$anchor_cotizar,
   title=>'Cotizar cambio de aceite en Bogotá: precio al instante | Multiservicios JRG',
   meta=>'¿Cuánto cuesta el cambio de aceite? Elige vehículo, aceite y filtros y mira el precio al instante. Mano de obra gratis con el cambio completo. Sur de Bogotá.',
   h2=>'Cotizador de cambio de aceite en Bogotá',
   p1=>'En Multiservicios JRG cotizas tu cambio de aceite en línea, sin filas ni llamadas: eliges tu vehículo y el aceite —mineral, semisintético o sintético— y el cotizador te muestra el valor exacto, con filtros incluidos si los necesitas.',
   p2=>'Con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra no tiene costo. Usamos máquina de succión, así que el aceite usado sale limpio, sin derrames ni demoras. Si ya eres cliente, en <a href="/registro/">Registro y tarjeta de cambio</a> consultas tu historial con tu placa, envías tu kilometraje y ves cuándo te toca el próximo cambio. Mira ejemplos de precios en <a href="/cambio-de-aceite-bogota/">cambio de aceite en Bogotá</a>. Lee también en el blog: <a href="/blog/cuantos-cuartos-de-aceite-lleva-mi-carro/">¿Cuántos cuartos de aceite lleva mi carro?</a>.',
   faq=>[['¿Cuánto vale un cambio de aceite?','Depende del aceite que elijas y de cuántos cuartos lleva tu motor. Elige tu vehículo en el cotizador y ves el valor exacto, con los filtros si los necesitas.'],
         ['¿Cobran la mano de obra?','No, cuando haces el cambio completo: aceite, filtro de aceite y filtro de aire.'],
         ['¿Cobran fracciones de cuarto?','No. Cobramos por cuartos enteros: si tu motor lleva 4 1/4 cuartos, se cobra como 4 (un galón).'],
         ['¿Cuánto se demora el cambio de aceite?','Unos 30 minutos si es solo el aceite y unos 45 con filtros. Si agendas tu cita desde el cotizador, el horario ya tiene en cuenta ese tiempo.'],
         ['¿Necesito cita?',"Puedes llegar en nuestro horario ($HORARIO) o agendar tu cita desde el cotizador."],
         ['Ya cambié aquí, ¿qué hago?','Entra a Registro (el botón «Ya he cambiado aquí» o «Solo quiero ver mi tarjeta de cambio») y escribe tu placa: ves tus cambios anteriores, cuándo te toca el próximo y puedes enviar tu kilometraje.']] },

 { folder=>'productos', view=>'productos', anchor=>$anchor_productos,
   title=>'Tienda de aceites, filtros y lubricantes en el sur de Bogotá | Multiservicios JRG',
   meta=>'Aceites, filtros, frenos, baterías y más para carro y moto, con precio visible y disponibilidad. Consulta y pide por WhatsApp en Bogotá.',
   h2=>'Tienda de repuestos y lubricantes para carro y moto',
   p1=>'Encuentra aceites de motor, filtros, valvulinas, líquido de frenos, refrigerante, baterías, plumillas y accesorios para tu vehículo, con el precio visible desde el primer momento.',
   p2=>'Filtra por marca, viscosidad o el modelo exacto de tu carro o moto para encontrar lo que necesitas sin perder tiempo. Si un producto no tiene existencias, igual lo puedes consultar: muchas veces lo conseguimos por encargo. Lee también en el blog: <a href="/blog/aceite-mineral-semisintetico-o-sintetico/">aceite mineral, semisintético o sintético: ¿cuál es mejor para tu carro?</a>, <a href="/blog/filtro-de-aceite-cuando-cambiarlo/">filtro de aceite: para qué sirve y cuándo se cambia</a>.' },

 { folder=>'liquidos', view=>'liquidos', anchor=>$anchor_liquidos,
   title=>'Cambio de líquidos: frenos, valvulina, refrigerante e hidráulico | Multiservicios JRG',
   meta=>'Cambio de líquido de frenos, valvulina, refrigerante e hidráulico en Bogotá, con máquina de succión y precios claros por marca.',
   h2=>'Cambio de líquidos para tu vehículo en Bogotá',
   p1=>'Además del aceite de motor, tu vehículo necesita otros líquidos al día: líquido de frenos, valvulina de caja y diferencial, refrigerante y líquido hidráulico de dirección.',
   p2=>'Cotiza cada uno por marca y vehículo, con máquina de succión para el cambio de refrigerante y aditivo limpiador cuando se necesita. Agenda el día y la hora que más te convenga. Lee también en el blog: <a href="/blog/cada-cuanto-cambiar-la-valvulina/">valvulina: qué es y cada cuánto cambiarla</a>, <a href="/blog/cambio-de-liquido-de-frenos/">líquido de frenos: cada cuánto cambiarlo</a>, <a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante del carro en Bogotá: por qué no basta con agua</a>, <a href="/blog/liquido-hidraulico-de-la-direccion/">líquido hidráulico de la dirección: cuándo cambiarlo</a>.',
   faq=>[['¿Cuánto vale el cambio de líquido de frenos?','Con ATE DOT 4, ' . pesos($PS{'fr-ate'}) . '; con Cofre DOT 4, ' . pesos($PS{'fr-cofre'}) . '. El litro está incluido.'],
         ['¿Cuánto vale el cambio de refrigerante?','De ' . pesos($PS{'rf-fl'}) . ' a ' . pesos($PS{'rf-lm'}) . ' según la marca, con aditivo limpiador Liqui Moly y máquina de succión incluidos.'],
         ['¿Cuánto vale el cambio de hidráulico?','El económico, ' . pesos($PS{'hi-bas'}) . '; con ACDelco ATF 3, ' . pesos($PS{'hi-ac'}) . '.'],
         ['¿Cuánto vale el cambio de valvulina?','Depende de los litros que lleva tu caja y de la valvulina que elijas; la mano de obra es de ' . pesos($PS{mano_obra_valvulina}) . '.']] },

 { folder=>'nosotros', view=>'nosotros', anchor=>$anchor_nosotros,
   title=>'Quiénes somos: cambiadero de aceite en el sur de Bogotá | Multiservicios JRG',
   meta=>'Multiservicios JRG: taller de cambio de aceite y mantenimiento automotriz en Bogotá, con experiencia en carros, motos, camionetas y camiones.',
   h2=>'Un taller de confianza en Bogotá',
   p1=>'Multiservicios JRG atiende carros, motos, camionetas y camiones en el sur de Bogotá, con un enfoque claro: que cada vehículo reciba el producto correcto y cada cliente sepa qué se le hizo y por qué.',
   p2=>'Trabajamos con máquina de succión para el cambio de aceite, llevamos el historial de cada vehículo por placa y premiamos la fidelidad: desde el quinto o sexto cambio, el siguiente sale con descuento. Lee también en el blog: <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tu tarjeta de cambio de aceite, ahora virtual</a>.' },

 { folder=>'contacto', view=>'contacto', anchor=>$anchor_contacto,
   title=>'Contacto: taller en Hacienda Los Molinos, sur de Bogotá | Multiservicios JRG',
   meta=>'Escríbenos por WhatsApp, llama o agenda tu cita de cambio de aceite, filtros o frenos en Multiservicios JRG: Carrera 5L 49D-08 Sur, Hacienda Los Molinos, Bogotá.', faqidx=>1,
   h2=>'Agenda tu cita o escríbenos',
   p1=>'Si prefieres una respuesta inmediata, escríbenos por WhatsApp. Si quieres asegurar un horario, agenda tu cita aquí mismo: elige el servicio, el día y la hora, y te confirmamos.',
   p2=>'Estamos en la Carrera 5L 49D-08 Sur, barrio Hacienda Los Molinos, en el sur de Bogotá, de lunes a sábado de 8:00 a.m. a 5:30 p.m. y domingos y festivos de 9:00 a.m. a 12:30 p.m.' },

 { folder=>'registro', view=>'registro', anchor=>$anchor_registro,
   title=>'Tarjeta de cambio de aceite: historial con tu placa | Multiservicios JRG',
   meta=>'Registra tu vehículo y consulta tu historial de cambios de aceite con la placa: próximo cambio, kilometraje y promoción de fidelidad en el celular.',
   h2=>'Tu tarjeta de cambio de aceite en el celular',
   p1=>'Olvídate de la tarjeta de papel: regístrate una vez con tu placa y celular, y guardamos tu historial de cambios, el aceite que usas y cuándo te toca el próximo, por kilometraje o por fecha.',
   p2=>'Si ya cambiaste aquí, solo escribes tu placa y tu kilometraje; si es tu primera vez, eliges tu vehículo y tu aceite de listas, sin escribir nada a mano. Lee también en el blog: <a href="/blog/tarjeta-de-cambio-de-aceite-virtual/">tu tarjeta de cambio de aceite, ahora virtual</a>, <a href="/blog/cada-cuanto-cambiar-el-aceite/">¿Cada cuánto se debe cambiar el aceite del carro?</a>.',
   faq=>[['¿Para qué registro mi vehículo?','Para guardar tu historial de cambios con tu placa y saber cuándo te toca el próximo, por kilometraje o por fecha.'],
         ['¿Qué datos piden?','Tu placa, el vehículo, el aceite, el kilometraje y tu celular. El nombre y el correo son opcionales.'],
         ['¿Puedo cambiar los datos de mi tarjeta?','La tarjeta es de solo lectura: la actualiza el taller. Tú puedes enviar tu kilometraje actual y nosotros lo confirmamos.'],
         ['¿Hay beneficios por cambiar aquí?','Sí. En carros y taxis, por cada 5 cambios el sexto paga la mitad; en camionetas y camiones, por cada 6 el séptimo paga la mitad.']] },

 # Páginas sin texto SEO extra (legales y del local). qr e ingreso no se indexan (noindex).
 { folder=>'datos', view=>'datos', anchor=>$anchor_datos,
   title=>'Tratamiento de datos personales | Multiservicios JRG',
   meta=>'Política de tratamiento de datos personales de Multiservicios JRG (Ley 1581 de 2012): qué datos guardamos, para qué y cómo ejercer tus derechos.' },
 { folder=>'terminos', view=>'terminos', anchor=>$anchor_terminos,
   title=>'Términos y condiciones | Multiservicios JRG',
   meta=>'Términos y condiciones para usar la página de Multiservicios JRG, comprar productos y pedir servicios en Bogotá.' },
 { folder=>'qr', view=>'qr', anchor=>$anchor_qr, noindex=>1,
   title=>'Código QR del registro | Multiservicios JRG',
   meta=>'Código QR del local de Multiservicios JRG para el ingreso de clientes.' },
 { folder=>'ingreso', view=>'registro', anchor=>$anchor_registro, noindex=>1,   # alias de /registro/ (QR antiguos)
   title=>'Ingreso al taller | Multiservicios JRG',
   meta=>'Escribe tu placa y tu kilometraje para ver tu tarjeta de cambios o registrar tu vehículo en Multiservicios JRG.' },
);

# ---------- 5) Categorías de productos ----------
my @cats = (
 { slug=>'aceites-carro', cat=>'ac',
   title=>'Aceite para carro en Bogotá: 5W30, 10W30, 10W40, 20W50 | Multiservicios JRG',
   meta=>'Aceite para carro 5W30, 10W30, 10W40, 15W40 y 20W50: mineral, semisintético y sintético de Mobil, Terpel, Chevron, Castrol y más, en el sur de Bogotá.',
   h1=>'Aceites para carro en Bogotá', intro=>'Aceite mineral, semisintético y sintético para carro, de las marcas que manejamos —ACDelco, Mobil, Chevron Havoline, Castrol y más—, sellado o a granel.',
   h2=>'Aceite de motor para carro: ¿cuál elegir?',
   p1=>'El aceite mineral y a granel se cambia cada 5.000 km, el semisintético cada 7.000 km y el sintético cada 10.000 km (o por tiempo, si tu vehículo se controla así). La viscosidad la manda tu motor: los modernos suelen pedir 5W30 o 0W20; los de uso diario, 10W30 o 10W40; los diésel, 15W40, y los que tienen más kilometraje o son carburados, 20W50. Si tienes dudas, te ayudamos según tu manual.',
   p2=>'Puedes comprar el aceite solo o cotizar el cambio completo con filtro de aceite y de aire, con mano de obra gratis. Consulta el precio por cuarto o por galón. Lee también en el blog: <a href="/blog/cada-cuanto-cambiar-el-aceite/">¿Cada cuánto se debe cambiar el aceite del carro?</a>, <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa 20W50, 10W30 o 5W30</a> y <a href="/blog/aceite-mineral-semisintetico-o-sintetico/">aceite mineral, semisintético o sintético</a>.',
   faq=>[['¿Qué aceite le pongo a mi carro?','El que pide el manual o el que viene marcado en la tapa del aceite del motor: viscosidad (por ejemplo 10W30) y norma (por ejemplo API SP). En el cotizador eliges la marca y el modelo y te mostramos los aceites que le sirven.'],
         ['¿Es mejor 10W40 o 20W50?','No hay uno mejor para todos. El 10W40 es más delgado en frío y es común en carros de uso diario; el 20W50 es más grueso y se usa en motores con kilometraje, carburados o con más holgura. Pon el que pide tu motor: uno más grueso no protege más y en el arranque tarda más en llegar arriba.'],
         ['¿5W30 o 10W30 en Bogotá?','Usa el que pide el manual. Las mañanas frías de Bogotá favorecen un aceite más delgado en frío (el número antes de la W), pero no hay que cambiar de viscosidad por la ciudad: si tu carro pide 10W30, ponle 10W30.'],
         ['¿Venden el aceite por cuarto y por galón?','Sí. Muchos aceites los tenemos en cuarto y en galón, y también a granel. En el cotizador se arma la cantidad con galón y cuartos, que sale más económico.'],
         ['¿Puedo mezclar dos aceites distintos?','Para completar el nivel en una emergencia es mejor eso que andar con poco aceite, pero luego haz el cambio completo con un solo aceite, de la viscosidad que pide tu motor.']] },

 { slug=>'aceites-moto', cat=>'am',
   title=>'Aceite para moto en Bogotá: 20W50, 10W40, 4T y 2T | Multiservicios JRG',
   meta=>'Aceite para moto 4T y 2T: 20W50, 10W40, 10W30 y scooter, de Motul, Castrol, Yamalube, Honda, Mobil y Terpel. Por cuarto, en el sur de Bogotá.',
   h1=>'Aceites para moto en Bogotá', intro=>'Aceite 4T y 2T para moto de Castrol, Motul, Liqui Moly, Mobil y Terpel, en la viscosidad y presentación que tu moto necesita.',
   h2=>'Aceite de motor para moto',
   p1=>'Las motos con embrague en baño de aceite necesitan un aceite para moto (norma JASO MA o MA2): el aceite de carro puede hacer patinar el embrague; las scooter automáticas pueden pedir JASO MB. La viscosidad la manda el manual: 20W50 en muchas motos de trabajo y de baja cilindrada, 10W40 o 10W30 en motos más modernas y scooter, y 15W50 o 10W50 en algunas de alto cilindraje. Tenemos 4T para uso diario y de alto rendimiento, y 2T para motos de dos tiempos.',
   p2=>'Cotiza tu <a href="/servicios/cambio-de-aceite-moto/">cambio de aceite de moto</a> con nosotros, con filtro si tu modelo lo usa, y lleva tu historial por placa igual que con un carro. Lee también en el blog: <a href="/blog/aceite-para-moto-4t-y-2t/">aceite para moto: 4T, 2T, JASO y cada cuánto cambiarlo</a>.',
   faq=>[['¿Qué aceite le pongo a mi moto?','El que pide el manual: la viscosidad (20W50, 10W40, 10W30…) y la norma JASO. Si no lo tienes, escríbenos con la marca, el modelo y el cilindraje y te decimos cuál le sirve.'],
         ['¿Es mejor 20W50 o 10W40 para la moto?','No hay uno mejor para todas. El 20W50 es más grueso y lo usan muchas motos de trabajo y de motor enfriado por aire; el 10W40 es más delgado en frío y lo piden motos más modernas. Ponle el del manual.'],
         ['¿Puedo usar aceite de carro en la moto?','No es recomendable en motos con embrague en baño de aceite: puede hacer patinar el embrague. Usa aceite para moto con norma JASO MA o MA2.'],
         ['¿Qué es JASO MA y JASO MB?','Son normas para aceite de moto 4T. MA y MA2 son para motos con embrague húmedo (las de cambios); MB es para muchas scooter automáticas. Úsalo según lo que diga el manual.'],
         ['¿Cada cuánto se cambia el aceite de la moto?','Lo que diga el manual. Como referencia, en el taller usamos mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km. Si haces domicilios, ese kilometraje llega rápido: revisa el nivel cada semana.']] },

 { slug=>'valvulinas-hidraulicos', cat=>'vh',
   title=>'Valvulina y líquido hidráulico en Bogotá | Multiservicios JRG',
   meta=>'Valvulina para caja y diferencial, y líquido hidráulico de dirección, para carro, camioneta y camión. Cotiza por vehículo. Bogotá.',
   h1=>'Valvulinas y líquidos hidráulicos en Bogotá', intro=>'Valvulina para caja y diferencial, y líquido hidráulico de dirección, para carro, camioneta y camión.',
   h2=>'Valvulina e hidráulico para tu vehículo',
   p1=>'La valvulina de caja y diferencial se cambia con menos frecuencia que el aceite de motor, pero es igual de importante: protege los engranajes y evita ruidos y desgaste prematuro. Cotiza la cantidad exacta según tu vehículo en nuestro cotizador de líquidos.',
   p2=>'También manejamos líquido hidráulico de dirección, desde la opción económica hasta ACDelco ATF 3, con lavado del sistema cuando se necesita. Lee también en el blog: <a href="/blog/cada-cuanto-cambiar-la-valvulina/">valvulina: qué es y cada cuánto cambiarla</a>, <a href="/blog/liquido-hidraulico-de-la-direccion/">líquido hidráulico de la dirección: cuándo cambiarlo</a>.' },

 { slug=>'filtros-aire', cat=>'fa',
   title=>'Filtros de aire para carro y moto en Bogotá | Multiservicios JRG',
   meta=>'Filtros de aire de motor para carro y moto: Premium, Franig, Partmo, Elemfil, Filtraire y OEM. Consulta la referencia de tu vehículo. Bogotá.',
   h1=>'Filtros de aire en Bogotá', intro=>'Filtros de aire de motor para carro y moto, de Premium, Franig, Partmo, Elemfil, Filtraire y OEM.',
   h2=>'Filtro de aire: cámbialo con el aceite',
   p1=>'Un filtro de aire tapado hace que el motor respire peor, pierda fuerza y gaste más combustible, sobre todo si manejas por vías destapadas. Lo ideal es revisarlo en cada cambio de aceite.',
   p2=>'Trabajamos con marcas reconocidas para filtro de aire; dinos la referencia o el modelo de tu vehículo y te confirmamos cuál necesitas y el precio. Lee también en el blog: <a href="/blog/filtro-de-aire-del-motor/">filtro de aire del motor: cuándo cambiarlo</a>.' },

 { slug=>'filtros-aceite', cat=>'fi',
   title=>'Filtros de aceite en Bogotá con equivalencias | Multiservicios JRG',
   meta=>'Filtros de aceite para carro, moto, camioneta y camión: Partmo, Premium, Elemfil y Franig. Cámbialo junto con tu aceite. Bogotá.',
   h1=>'Filtros de aceite en Bogotá', intro=>'Filtros de aceite para carro, moto, camioneta y camión, de Partmo, Premium, Elemfil y Franig.',
   h2=>'Filtro de aceite: no alargues el cambio',
   p1=>'Tu filtro de aceite tiene una válvula de emergencia: si se tapa, deja pasar aceite sin filtrar para no dejar el motor sin lubricación. Por eso no conviene estirar el cambio más de lo recomendado.',
   p2=>'Pide el filtro junto con tu cambio de aceite y te queda todo al día en una sola visita, con mano de obra gratis si haces el cambio completo. Lee también en el blog: <a href="/blog/filtro-de-aceite-cuando-cambiarlo/">filtro de aceite: para qué sirve y cuándo se cambia</a>.' },

 { slug=>'filtros-combustible', cat=>'fc',
   title=>'Filtros de combustible en Bogotá | Multiservicios JRG',
   meta=>'Filtros de combustible para diésel y gasolina: Partmo, Premium, Elemfil, Franig y Fleetguard. Consulta tu referencia. Bogotá.',
   h1=>'Filtros de combustible en Bogotá', intro=>'Filtros de combustible para diésel y gasolina, de Partmo, Premium, Elemfil, Franig y Fleetguard.',
   h2=>'Filtro de combustible: señales de que está sucio',
   p1=>'Si tu carro se ahoga, tironea o pierde fuerza al acelerar, el filtro de combustible puede estar tapado. Es un cambio sencillo que evita daños mayores en la bomba o el sistema de inyección.',
   p2=>'Dinos la marca, el modelo y si es diésel o gasolina, y te confirmamos la referencia exacta y el precio. Lee también en el blog: <a href="/blog/filtro-de-combustible-y-trampa-de-agua/">filtro de combustible y trampa de agua</a>, <a href="/blog/aceite-para-camionetas-y-camiones-diesel/">aceite para camionetas y camiones diésel: lo que debes saber</a>.' },

 { slug=>'filtros-agua', cat=>'fw',
   title=>'Filtros de agua en Bogotá | Multiservicios JRG',
   meta=>'Filtros de agua y separadores para sistemas diésel, referencias AW y FMW disponibles en Bogotá.',
   h1=>'Filtros de agua en Bogotá', intro=>'Filtros de agua / separadores para sistemas diésel, en referencias AW y FMW.',
   h2=>'Filtro de agua para motores diésel',
   p1=>'El filtro de agua separa el agua y las impurezas del combustible diésel antes de que lleguen al motor, protegiendo la bomba de inyección.',
   p2=>'Tenemos referencias para camioneta y camión; consúltanos la que corresponde a tu vehículo. Lee también en el blog: <a href="/blog/filtro-de-combustible-y-trampa-de-agua/">filtro de combustible y trampa de agua</a>.' },

 { slug=>'grasas', cat=>'gr',
   title=>'Grasas lubricantes en Bogotá | Multiservicios JRG',
   meta=>'Grasas de litio para engrase general de carro, moto y maquinaria, en Multiservicios JRG, Bogotá.',
   h1=>'Grasas lubricantes en Bogotá', intro=>'Grasas de litio para engrase general de carro, moto y maquinaria.',
   h2=>'Grasa para engrase general',
   p1=>'La grasa de litio se usa para engrasar rótulas, crucetas, bujes y otros puntos de tu vehículo que necesitan lubricación constante, no aceite.',
   p2=>'Pide el engrase general junto con tu cambio de aceite para que el taller revise y engrase lo que tu vehículo necesite.' },

 { slug=>'ambientadores', cat=>'amb',
   title=>'Ambientadores para carro en Bogotá | Multiservicios JRG',
   meta=>'Ambientadores Simoniz en spray, splash y gel, y Lubristone en varios aromas, para tu carro o moto. Bogotá.',
   h1=>'Ambientadores para carro en Bogotá', intro=>'Ambientadores Simoniz en spray, splash y gel, y Lubristone en varios aromas.',
   h2=>'Ambientadores para tu vehículo',
   p1=>'Manejamos ambientadores en spray, splash, gel y sachet, en los aromas más buscados, para que tu carro o moto huela bien por más tiempo.',
   p2=>'Pregúntanos por el aroma disponible el día de tu visita; los puedes llevar solos o junto con tu cambio de aceite.' },

 { slug=>'siliconas-brillo', cat=>'sil',
   title=>'Siliconas y brillo para tu vehículo en Bogotá | Multiservicios JRG',
   meta=>'Siliconas para tablero, llantas y plásticos, para un acabado brillante en tu carro o moto. Bogotá.',
   h1=>'Siliconas y productos de brillo en Bogotá', intro=>'Siliconas para tablero, llantas y plásticos, para dejar tu vehículo con un acabado brillante.',
   h2=>'Silicona para tablero y llantas',
   p1=>'La silicona protege y da brillo al tablero, los plásticos y las llantas de tu vehículo, además de ayudar a prevenir que se resequen con el sol.',
   p2=>'Consulta las presentaciones disponibles y aprovecha tu visita al taller para dejar también la parte estética al día.' },

 { slug=>'belleza-vehiculo', cat=>'bel',
   title=>'Productos de belleza para tu vehículo en Bogotá | Multiservicios JRG',
   meta=>'Betunes, limpiadores y productos de presentación para el cuidado estético de tu carro o moto. Bogotá.',
   h1=>'Productos de belleza para tu vehículo en Bogotá', intro=>'Betunes, limpiadores y productos de presentación para carro y moto.',
   h2=>'Cuidado estético de tu vehículo',
   p1=>'Además de la lubricación, manejamos productos para la presentación de tu vehículo: betunes, limpiadores y otros productos de cuidado exterior e interior.',
   p2=>'Pregunta disponibilidad y precio de la referencia que buscas.' },

 { slug=>'aditivos', cat=>'adi',
   title=>'Aditivos para motor y combustible en Bogotá | Multiservicios JRG',
   meta=>'Aditivos limpiadores de motor, de inyectores y urea para sistemas diésel, en Multiservicios JRG, Bogotá.',
   h1=>'Aditivos para motor y combustible en Bogotá', intro=>'Aditivos limpiadores de motor, de inyectores y urea para sistemas diésel.',
   h2=>'Aditivos: limpieza y protección adicional',
   p1=>'Los aditivos limpiadores ayudan a remover residuos del motor o del sistema de inyección, y la urea es necesaria para los vehículos diésel con sistema SCR.',
   p2=>'Te orientamos sobre cuál aditivo le sirve a tu vehículo según el síntoma o la necesidad que tengas. Lee también en el blog: <a href="/blog/mitos-del-cambio-de-aceite/">10 mitos del cambio de aceite (y la verdad)</a>.' },

 { slug=>'refrigerantes', cat=>'ref',
   title=>'Refrigerante para carro en Bogotá | Multiservicios JRG',
   meta=>'Cambio de refrigerante de 6 marcas, con máquina de succión y aditivo limpiador cuando se necesita. Bogotá.',
   h1=>'Refrigerantes para carro en Bogotá', intro=>'Refrigerante de 6 marcas, con cambio con máquina de succión y aditivo limpiador cuando se necesita.',
   h2=>'Cambio de refrigerante: cuidado al mezclar marcas',
   p1=>'Los refrigerantes de distinta química pueden formar gel y tapar el sistema de enfriamiento si se mezclan. Antes de completar el nivel, pregúntanos cuál lleva tu vehículo.',
   p2=>'Hacemos el cambio con máquina de succión y aditivo limpiador Liqui Moly cuando el sistema lo necesita, para sacar el refrigerante viejo sin dejar residuos. Lee también en el blog: <a href="/blog/refrigerante-del-carro-en-bogota/">refrigerante del carro en Bogotá: por qué no basta con agua</a>.' },

 { slug=>'frenos', cat=>'fre',
   title=>'Pastillas y líquido de frenos en Bogotá | Multiservicios JRG',
   meta=>'Pastillas de freno por referencia y líquido de frenos ATE y Cofre, para carro y camioneta. Bogotá.',
   h1=>'Pastillas y líquido de frenos en Bogotá', intro=>'Pastillas de freno por referencia y líquido de frenos ATE y Cofre.',
   h2=>'Frenos: pastillas y líquido',
   p1=>'Cambiamos pastillas de freno según la referencia exacta de tu vehículo, y el líquido de frenos con las marcas ATE y Cofre.',
   p2=>'Dinos tu marca y modelo, o la referencia de tus pastillas actuales, y te confirmamos disponibilidad y precio. Lee también en el blog: <a href="/blog/cambio-de-liquido-de-frenos/">líquido de frenos: cada cuánto cambiarlo</a>.' },

 { slug=>'baterias', cat=>'bat',
   title=>'Baterías para carro y moto en Bogotá | Multiservicios JRG',
   meta=>'Baterías y agua de batería, con revisión y carga de baterías en el taller. Bogotá.',
   h1=>'Baterías para carro y moto en Bogotá', intro=>'Baterías y agua de batería, con revisión de carga en el taller.',
   h2=>'Batería: señales de que ya debes cambiarla',
   p1=>'El polvo blanco o verdoso en los bornes, o que el carro arranque cada vez más despacio, son señales de que la batería está llegando al final de su vida útil.',
   p2=>'En el taller hacemos carga de baterías y te orientamos si realmente necesitas cambiarla o solo limpiarla y ajustarla.' },

 { slug=>'plumillas', cat=>'plu',
   title=>'Plumillas para carro en Bogotá | Multiservicios JRG',
   meta=>'Plumillas limpiabrisas por medida, para que tu parabrisas quede limpio sin rayas. Bogotá.',
   h1=>'Plumillas para carro en Bogotá', intro=>'Plumillas limpiabrisas por medida, para que tu parabrisas quede limpio sin rayas.',
   h2=>'Plumillas: cuándo cambiarlas',
   p1=>'Si tu plumilla deja rayas, hace ruido o no limpia bien el parabrisas con lluvia, es momento de cambiarla.',
   p2=>'Trabajamos con la medida exacta de tu vehículo; dinos la marca y el modelo para confirmarte cuál necesitas.' },

 { slug=>'bombillos-electricos', cat=>'bom',
   title=>'Bombillos y repuestos eléctricos en Bogotá | Multiservicios JRG',
   meta=>'Bombillos para luces altas, bajas y direccionales, y repuestos eléctricos básicos para tu vehículo. Bogotá.',
   h1=>'Bombillos y repuestos eléctricos en Bogotá', intro=>'Bombillos para luces altas, bajas, direccionales y otros repuestos eléctricos básicos.',
   h2=>'Bombillos para tu vehículo',
   p1=>'Manejamos bombillos para los distintos tipos de luces de carro y moto, además de otros repuestos eléctricos básicos.',
   p2=>'Dinos la referencia de tu bombillo actual o el modelo de tu vehículo para confirmarte cuál necesitas.' },

 { slug=>'tornilleria-seguridad', cat=>'tor',
   title=>'Tornillería y seguridad para tu vehículo en Bogotá | Multiservicios JRG',
   meta=>'Tornillería, tuercas y elementos de seguridad para el mantenimiento de tu vehículo, en Multiservicios JRG, Bogotá.',
   h1=>'Tornillería y seguridad en Bogotá', intro=>'Tornillería, tuercas y elementos de seguridad para el mantenimiento de tu vehículo.',
   h2=>'Tornillería para tu vehículo',
   p1=>'Durante un cambio de aceite o de filtros a veces se necesita cambiar algún tornillo o tuerca; manejamos la tornillería básica para que no tengas que buscarla en otro lado.',
   p2=>'Pregúntanos por la referencia que necesitas cuando vengas a tu cambio o servicio.' },
);

# ---------- 6) Función que genera un archivo clon ----------
sub write_page {
  my (%p) = @_; # folder, title, meta, boot_js, anchor_old, anchor_new
  my $html = $base;
  die "ancla de vista no encontrada para $p{folder}" unless index($html,$p{anchor_old}) >= 0;
  $html =~ s/\Q$p{anchor_old}\E/$p{anchor_new}/;
  my $url = "$DOMAIN/$p{folder}/";
  if ($p{noindex}) {
    $html =~ s/<meta name="robots" content="[^"]*">/<meta name="robots" content="noindex">/ or die "no encontre meta robots en index.html";
  }
  (my $h2 = $html) =~ s/\Q$anchor_head\E/<title>$p{title}<\/title><meta name="description" content="$p{meta}"><link rel="canonical" href="$url">/;
  die "ancla head no aplicada en $p{folder}" if $h2 eq $html;
  $html = $h2;
  (my $h3 = $html) =~ s/\Q$anchor_og\E/<meta property="og:title" content="$p{title}"><meta property="og:description" content="$p{meta}"><meta property="og:url" content="$url">/;
  die "ancla og no aplicada en $p{folder}" if $h3 eq $html;
  $html = $h3;
  (my $h5 = $html) =~ s/\Q$anchor_boot_tag\E/$anchor_boot_tag<script>$p{boot_js}<\/script>/;
  die "ancla boot no aplicada en $p{folder}" if $h5 eq $html;
  $html = $h5;
  # Rutas relativas a css/js/img -> absolutas desde la raíz (la página vive en una subcarpeta)
  $html =~ s/(href|src|poster)="(css\/|js\/|img\/|video\/)/$1="\/$2/g;
  my $dir = "$ROOT/$p{folder}";
  make_path($dir);
  open(my $out, '>:encoding(UTF-8)', "$dir/index.html") or die $!;
  print $out $html;
  close $out;
  print "escrito: $p{folder}/index.html\n";
}

# ?q= y ?marca= de la dirección (p. ej. «Agregar al pedido en la tienda» desde una página de producto) se pasan a la vista al cargar
my $QS = q{(function(){var s=(history.state&&history.state.p)||{},u=new URLSearchParams(location.search),o={};['q','marca'].forEach(function(k){var v=u.get(k)||s[k];if(v)o[k]=v});return o})()};   # js/inicio.js ya pudo quitar el ?q de la dirección: se lee también de history.state

for my $m (@main) {
  my $seo = $m->{h2} ? seo_block($m->{h2},$m->{p1},$m->{p2},$m->{faq}) : '';
  if ($m->{faqidx}) {   # contacto: las preguntas frecuentes ya están visibles en la vista (div#faq de index.html); solo se agrega el JSON-LD
    my ($fq) = $base =~ m{<div class="faq" id="faq"[^>]*>(.*?)</div>}s or die "no encontré las preguntas frecuentes (div#faq) en index.html";
    my @f; while ($fq =~ m{<details><summary>(.*?)</summary><p>(.*?)</p></details>}gs) { my ($q,$a) = ($1,$2); s/<[^>]+>//g for ($q,$a); push @f, [$q,$a] }
    die "sin preguntas en div#faq" unless @f;
    $seo .= faq_ld(\@f);
  }
  write_page(
    folder=>$m->{folder}, noindex=>$m->{noindex},
    title=>$m->{title}, meta=>$m->{meta},
    boot_js=>qq{go('$m->{view}',$QS,'replace');document.title='$m->{title}';},
    anchor_old=>$m->{anchor}, anchor_new=>($m->{anchor}.$seo),
  );
}

for my $c (@cats) {
  my $new_h1p = qq{<h1>$c->{h1}</h1><p>$c->{intro}</p>};
  (my $anchor_new = $anchor_productos) =~ s/\Q$productos_h1p\E/$new_h1p/;
  die "no pude reemplazar h1/p de productos para $c->{slug}" if $anchor_new eq $anchor_productos;
  $anchor_new .= seo_block($c->{h2},$c->{p1},$c->{p2},$c->{faq});   # faq opcional (visible + FAQPage)
  write_page(
    folder=>"productos/$c->{slug}",
    title=>$c->{title}, meta=>$c->{meta},
    boot_js=>qq{go('productos',Object.assign($QS,{cat:'$c->{cat}'}),'replace');document.title='$c->{title}';},
    anchor_old=>$anchor_productos, anchor_new=>$anchor_new,
  );
}

print "listo\n";

# Páginas de cada producto, listas por categoría y productos del sitemap
system($^X, "$FindBin::Bin/generar-productos.pl") == 0 or die "falló generar-productos.pl";
