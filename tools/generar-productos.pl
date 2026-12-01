use strict;
use warnings;
use utf8;
use FindBin;
use File::Path qw(make_path remove_tree);
use JSON::PP;
use MIME::Base64;
use Unicode::Normalize;
use Encode qw(encode);
use POSIX qw(strftime floor);
binmode(STDOUT, ':encoding(UTF-8)');

# Genera una página propia por producto: /productos/<categoría>/<producto>/index.html
# Lee js/inventario.js (INV) y FOTOS de js/vehiculos.js, y usa el encabezado y el pie de index.html.
# También: pone la lista de productos en cada página de categoría, agrega los productos a sitemap.xml
# y saca a img/tienda/ las imágenes que solo existían dentro de js/imagenes.js (logo, WhatsApp...).
# Lo corre solo tools/generar-paginas-seo.pl al final; también se puede correr aparte:
#   perl tools/generar-productos.pl
# La dirección de cada producto debe coincidir con la que calcula js/utilidades.js (misma regla: categoría + nombre).
my $ROOT   = "$FindBin::Bin/..";
my $DOMAIN = 'https://multiserviciosjrg.com';
my $WA     = '573125529044';
my $HOY    = strftime('%Y-%m-%d', localtime);

sub rd { my $p = shift; open(my $f, '<:encoding(UTF-8)', $p) or die "no puedo leer $p: $!"; local $/; my $s = <$f>; close $f; $s }
sub wr { my ($p, $s) = @_; open(my $f, '>:encoding(UTF-8)', $p) or die "no puedo escribir $p: $!"; print $f $s; close $f }

# ---------- Categorías (mismo orden y carpetas que CATFOLDER en js/utilidades.js) ----------
my %CATF = (ac=>'aceites-carro', am=>'aceites-moto', vh=>'valvulinas-hidraulicos', fa=>'filtros-aire', fi=>'filtros-aceite',
  fc=>'filtros-combustible', fw=>'filtros-agua', gr=>'grasas', amb=>'ambientadores', sil=>'siliconas-brillo', bel=>'belleza-vehiculo',
  adi=>'aditivos', ref=>'refrigerantes', fre=>'frenos', bat=>'baterias', plu=>'plumillas', bom=>'bombillos-electricos', tor=>'tornilleria-seguridad');
my %CATN = (ac=>'Aceites para carro', am=>'Aceites para moto', vh=>'Valvulinas e hidráulicos', fa=>'Filtros de aire', fi=>'Filtros de aceite',
  fc=>'Filtros de combustible', fw=>'Filtros de agua', gr=>'Grasas', amb=>'Ambientadores', sil=>'Siliconas y brillo', bel=>'Belleza del vehículo',
  adi=>'Aditivos', ref=>'Refrigerantes', fre=>'Frenos', bat=>'Baterías', plu=>'Plumillas', bom=>'Bombillos y eléctricos', tor=>'Tornillería y seguridad');
my %LIQ = map { $_ => 1 } qw(ac am vh ref adi fre bel);   # solo en estas tiene sentido «presentación» y «litros»

# ---------- Inventario (con las mismas correcciones que hace js/vehiculos.js al cargar) ----------
my @INV;
my $json = JSON::PP->new->allow_nonref;
for my $l (split /\n/, rd("$ROOT/js/inventario.js")) { next unless $l =~ /^\[/; $l =~ s/,\s*$//; push @INV, $json->decode($l) }
die "inventario vacío" unless @INV > 100;
my $GEAR = qr/VALVULINA|\bATF\b|DEXRON|MERCON|HIDRAUL|HYDRAUL|SPIRAX|TRANSMISI|DIFERENCIAL|\bGEAR\b|\b(?:75W-?90|80W-?90|85W-?140)/i;
for my $r (@INV) {
  $r->[0] = 'bom' if ($r->[0] eq 'ac' || $r->[0] eq 'am') && $r->[3] =~ /PRO-LEDUSA|H7 12V/i;
  $r->[0] = 'vh'  if ($r->[0] eq 'ac' || $r->[0] eq 'am') && $r->[3] =~ $GEAR;
  $r->[6] = '80W-90' if ($r->[6] // '') eq '80W-901';
  $r->[6] ||= 'SAE 50' if $r->[3] =~ /DELVAC 1350/i;
  if (!$r->[6]) { my $n = uc $r->[3]; my @m;
    if (@m = $n =~ /(\d{1,2})W[\s\-]*(140|90|85|[0-9O]{2})(?![0-9])/) { (my $b = $m[1]) =~ s/O/0/g; $r->[6] = "$m[0]W-$b" }
    elsif (@m = ($n =~ /\bSAE[\s\-]*(\d{2,3})\b/)) { $r->[6] = "SAE $m[0]" }
    elsif (@m = ($n =~ /(?:TERGAS|OILTEC|ULTREK|MONOGRADO|LUBEOIL GALON|LUBEMOTOR|CAM)[A-Z\s\-]*?\b(30|40|50|90|140)\b/)) { $r->[6] = "SAE $m[0]" } }
}

my %FOTOS;
{ my ($fb) = rd("$ROOT/js/vehiculos.js") =~ /const FOTOS=\{(.*?)\n\};/s or die "no encontré FOTOS en js/vehiculos.js";
  while ($fb =~ /"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"/g) { $FOTOS{$1} = $2 } }

# ---------- Equivalencias de filtros (datos y reglas de js/equivalencias.js) ----------
# EQ_DATA trae también marcas que el local NO vende (Baldwin, Fleetguard, Wix, Mann…): sirven solo para reconocer el filtro que trae el cliente.
my (%EQ, %EQIDX);
{ my ($d) = rd("$ROOT/js/equivalencias.js") =~ /const EQ_DATA=(\{.*?\});\n/s or die "no encontré EQ_DATA en js/equivalencias.js";
  %EQ = %{ $json->decode($d) };
  for my $h (keys %EQ) { for my $b (keys %{ $EQ{$h} }) { for my $c (@{ $EQ{$h}{$b} }) { my $n = eqnorm($c); next if length $n < 2; $EQIDX{$n}{$h} = 1 } } } }
my %EQ_GRUPOS = map { $_ => 1 } qw(fa fi fc fw);
my @EQ_NUESTRAS = ('Premium', 'Partmo', 'Franig', 'Elemfil', 'Filtraire', 'OEM');        # mismo orden que NUESTRAS en js/equivalencias.js
my @EQ_ORDEN = (@EQ_NUESTRAS, 'Fleetguard', 'Baldwin', 'Donaldson', 'Donsson', 'Wix', 'Mann', 'Fram', 'Sakura', 'Mahle', 'Wega', 'Luber-finer',
  'Purolator', 'Hengst', 'Napa', 'Millard', 'Gonher', 'Premium Guard', 'Hifi Filter', 'Tecfil', 'Stp');
sub eqnorm { my $s = uc(shift // ''); $s =~ s/[^A-Z0-9]//g; $s }
sub eqok { my $n = shift; return length($n) >= 5 if $n =~ /^\d+$/; return ($n =~ /\d/ && $n =~ /[A-Z]/ && length($n) >= 3) ? 1 : 0 }
sub eqtokens {
  my ($name, $mej) = @_; my @raw = grep { length } split /[\s,;():]+/, uc $name; my @o;
  for my $i (0 .. $#raw) { my $t = $raw[$i]; push @o, $t; my $n = $raw[$i + 1];
    push @o, $t . $n if defined $n && $t =~ /[A-Z]/ && length($t) <= 4 && $n =~ /\d/;
    if ($t =~ m{[-/]}) { my @ps = grep { length } split m{[-/]}, $t; push @o, @ps;
      if ($mej) { for my $a (0 .. $#ps) { for my $l (2, 3) { push @o, join('', @ps[$a .. $a + $l - 1]) if $a + $l <= @ps } } } } }
  @o }
# Grupos de equivalencia de un producto: primero los códigos tal cual; si no hay cruce, segunda pasada (pedazos con guion y la forma «…SP»)
sub eq_hubs {
  my ($name) = @_; my (@h, %v);
  for my $mej (0, 1) { last if @h;
    for my $t (eqtokens($name, $mej)) { my $n = eqnorm($t); next unless eqok($n);
      my $k = $EQIDX{$n} ? $n : ($mej && $n =~ /^(?:PP|PM|A)[A-Z]{0,2}\d+$/ && $EQIDX{$n . 'SP'}) ? $n . 'SP' : next;
      for my $x (sort keys %{ $EQIDX{$k} }) { next if $v{$x}++; push @h, $x } } }
  @h = @h[0 .. 4] if @h > 5; @h }
# Tabla marca → códigos de esos grupos: primero las marcas que vendemos, luego las demás en el orden de @EQ_ORDEN
sub eq_tabla {
  my @hubs = @_; my %m;
  for my $h (@hubs) { for my $b (keys %{ $EQ{$h} }) { for my $c (@{ $EQ{$h}{$b} }) { my $n = eqnorm($c); next if length($n) < 3 || $n =~ /^0+$/;
    $m{$b}{$n} = $c if !exists $m{$b}{$n} || length($c) < length($m{$b}{$n}) } } }
  my %en = map { $_ => 1 } @EQ_ORDEN;
  my @ord = ((grep { $m{$_} } @EQ_ORDEN), (sort grep { !$en{$_} } keys %m));
  map { my $b = $_; [ $b, [ sort { length($a) <=> length($b) || $a cmp $b } values %{ $m{$b} } ] ] } @ord }

# ---------- Imágenes que solo estaban en js/imagenes.js (base64) -> archivos en img/tienda/ ----------
my %TIENDA;   # nombre en IMGS -> ruta /img/tienda/archivo
{ my $im = rd("$ROOT/js/imagenes.js");
  make_path("$ROOT/img/tienda");
  for my $k (qw(logomultijrg.png logowpp.png ambientador.jpg aditivo.jpg silicona.jpg cera.jpg)) {
    my ($mime, $b64) = $im =~ /"\Q$k\E":\s*"data:image\/([a-z+]+);base64,([^"]+)"/ or die "no encontré $k en js/imagenes.js";
    my $ext = $mime eq 'jpeg' ? 'jpg' : $mime eq 'svg+xml' ? 'svg' : $mime;
    (my $nom = $k) =~ s/\.[a-z]+$/.$ext/;
    open(my $o, '>:raw', "$ROOT/img/tienda/$nom") or die $!; print $o decode_base64($b64); close $o;
    $TIENDA{$k} = "/img/tienda/$nom";
  } }

# ---------- Utilidades ----------
sub slug { my $s = NFD(shift // ''); $s =~ s/[\x{300}-\x{36f}]//g; $s = lc $s; $s =~ s/[^a-z0-9]+/-/g; $s =~ s/^-|-$//g; $s }
sub esc  { my $s = shift // ''; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s =~ s/"/&quot;/g; $s }
sub money { my $n = sprintf('%.0f', shift); 1 while $n =~ s/^(\d+)(\d{3})/$1.$2/; "\$$n" }
sub litros { my $l = shift; my $s = sprintf('%.3f', $l); $s =~ s/\.?0+$//; $s =~ s/\./,/; "$s L" }
sub urlenc { my $s = encode('UTF-8', shift); $s =~ s/([^A-Za-z0-9\-_.~])/sprintf('%%%02X', ord $1)/ge; $s }
sub corta { my ($s, $max) = @_; return $s if length $s <= $max; $s = substr($s, 0, $max - 1); $s =~ s/\s+\S*$//; $s =~ s/[\s,.;:–-]+$//; "$s…" }

# Tipo de aceite: misma regla que js/kmcambio.js (palabras primero, luego viscosidad)
sub tipo_aceite {
  my $t = NFD(uc(shift // '')); $t =~ s/[\x{300}-\x{36f}]//g;
  $t =~ s/\bA\s+GRANEL\b|\bGRANEL\b|\bSELLADOS?\b/ /g;
  $t =~ s/(W\s*\d)O\b/${1}0/g;
  return '' if $t =~ /VALVULINA|HIDRAUL|HYDRAUL|\bATF\b|REFRIGERANTE|LIQUIDO|ENGRASE|GRASA|TRANSMISION|DIFERENCIAL/ && $t !~ /ACEITE (DE )?MOTOR/;
  return 'semi' if $t =~ /SEMI[\s-]*(SINT|SYNT)|TECHNOSYNTH|SYNTH(ETIC)?[\s-]*BLEND|\bSEMI\b/;
  return 'sintetico' if $t =~ /SINTETIC|SYNTHETIC|\bSYN\b|FULL[\s-]*(SINT|SYNT)|100\s*%\s*SINT/;
  return 'mineral' if $t =~ /MINERAL/;
  if ($t =~ /(?:^|[^0-9])(0|5|10|15|20|25)\s*W\s*[-\/ ]?\s*(\d{2,3})(?!\d)/ || $t =~ /(?:^|[^0-9])(0|5|10|15|20|25)\s*W(?![A-Z0-9])/) {
    return $1 <= 5 ? 'sintetico' : $1 <= 15 ? 'semi' : 'mineral' }
  return 'mineral' if $t =~ /\bSAE[\s-]*(30|40|50|60)\b|\b(30|40|50|60)\s*(SAE|MONOGRADO)\b|\b1350\b|\bHD[\s-]?(30|40|50|60)\b/;
  return 'mineral' if $t !~ /\b2T\b|\d\s*W\s*\d/ && $t =~ /(?:^|\s)(40|50|60)(?:\s|$)/;
  return '';
}
my %TIPO_TXT = (mineral=>'mineral', semi=>'semisintético', sintetico=>'sintético');
my %TIPO_KM  = (mineral=>'5.000', semi=>'7.000', sintetico=>'10.000');   # = KM en js/kmcambio.js

# Logo de la marca cuando no hay foto (misma idea que logoMarca en js/utilidades.js)
my %LOGO_MK = ('Motul'=>'motul','Castrol'=>'castrol','Shell'=>'shell','Mobil'=>'mobil','Mobilube'=>'mobil','Terpel'=>'terpel','Ultrek'=>'terpel',
  'Chevron'=>'chevron','Havoline'=>'havoline','Petrobras'=>'petrobras','Repsol'=>'repsol','Valvoline'=>'valvoline','Liqui Moly'=>'liqui-moly',
  'Kixx'=>'kixx','ACDelco'=>'acdelco','Hella'=>'hella','WD-40'=>'wd-40','3M'=>'3m','Honda'=>'honda','Nissan'=>'nissan','Mazda'=>'mazda',
  'Bajaj'=>'bajaj','Elf'=>'elf','Eni'=>'eni','Glade'=>'glade','Simoniz'=>'simoniz');
my @LOGO_NOM = ([qr/\bMOTUL\b/i,'motul'],[qr/\bCASTROL\b/i,'castrol'],[qr/\bSHELL\b/i,'shell'],[qr/\bMOBIL(UBE)?\b/i,'mobil'],[qr/\bTERPEL\b/i,'terpel'],
  [qr/\bCHEVRON\b/i,'chevron'],[qr/\bHAVOLINE\b/i,'havoline'],[qr/\bPETROBRAS\b/i,'petrobras'],[qr/\bREPSOL\b/i,'repsol'],[qr/\bVALVOLINE\b/i,'valvoline'],
  [qr/\bLIQUI MOLY\b/i,'liqui-moly'],[qr/\bKIXX\b/i,'kixx'],[qr/\bACDELCO\b/i,'acdelco'],[qr/\bHELLA\b/i,'hella'],[qr/\bWD-?40\b/i,'wd-40']);
sub logo_marca { my ($c, $b, $n) = @_;
  return $LOGO_MK{$b} if $LOGO_MK{$b};
  for (@LOGO_NOM) { return $_->[1] if $n =~ $_->[0] }
  return 'premium' if $n =~ /(^|[^A-Z0-9])(AIP|ACP|OLP|FLP|FCP)\b[\s-]*\d/i;
  return 'franig'  if $n =~ /(^|[^A-Z0-9])HC[XAC][\s-]?[A-Z0-9]/i;
  return 'filtraire' if $c eq 'fa' && $n =~ /(^|[^A-Z0-9])FT[\s-]?\d{2,}(?!W)|(^|[^A-Z0-9])FT(?![A-Z0-9])/i
    && $n !~ /BALDWIN|SAKURA|FRAM|WIX|DONALDSON|FLEETGUARD|RACOR|MANN|HENGST|BOSCH|GONHER|PREMIUM|CHAMPION|TECNIFIL|ELEMFIL|PARTMO/i;
  return '' }
sub imagen { my ($c, $b, $n) = @_;   # ruta desde la raíz, y si es foto real del producto
  return ("/$FOTOS{$n}", 1) if $FOTOS{$n};
  return ($TIENDA{'ambientador.jpg'}, 1) if $c eq 'amb' && $b eq 'Simoniz';
  return ($TIENDA{'silicona.jpg'}, 1)    if $c eq 'sil' && $n =~ /SILICONA/i;
  return ($TIENDA{'cera.jpg'}, 1)        if $c eq 'bel' && $n =~ /(^| )CERA( |$)/ && $b eq 'Simoniz';
  return ($TIENDA{'aditivo.jpg'}, 1)     if $c eq 'adi' && $b eq 'Liqui Moly';
  my $k = logo_marca($c, $b, $n);
  return ("/img/marcas/$k.webp", 0) if $k && -f "$ROOT/img/marcas/$k.webp";
  return ($TIENDA{'logomultijrg.png'}, 0) }

# ---------- Textos de cada producto ----------
my $LOCAL = 'Carrera 5L 49D-08 Sur, Bogotá';
sub textos {
  my ($r) = @_;
  my ($c, $s, $b, $n, $p, $st, $x, $pr, $L, $v) = @$r;
  my $marca = ($b && $b ne 'Otras marcas') ? $b : '';
  my $dm = $marca ? " de la marca $marca" : '';
  my $pres = ($LIQ{$c} && $pr && $pr =~ /^(Cuarto|Galón|Caneca|\d+(\.\d+)? L)$/) ? lc($pr) : '';
  $pres = 'presentación de ' . $pres if $pres =~ /^\d/;
  my $lit = ($LIQ{$c} && $L && $L > 0 && $L < 300) ? litros($L) : '';
  my $envase = $pres ? ($pres =~ /^presentación/ ? $pres : "presentación $pres") . ($lit && $pres !~ /^presentación de/ ? " ($lit)" : '') : '';
  my $paraV = $v ? " para vehículos $v" : '';
  my (@P, $corto, @faq);
  my $tipo = ($c eq 'ac' || $c eq 'am') ? tipo_aceite($n) : '';
  my $granel = $n =~ /GRANEL/i;

  if ($c eq 'ac') {
    my $t = $tipo ? " $TIPO_TXT{$tipo}" : '';
    $corto = "Aceite de motor$t" . ($x ? " $x" : '') . " para carro$dm" . ($envase ? ", $envase" : '') . '.';
    push @P, "El $n es un aceite de motor$t" . ($x ? " de viscosidad $x" : '') . " para carro$dm" . ($envase ? ", en $envase" : '') . '. Lo tenemos en Multiservicios JRG, en Bogotá, para llevar o para hacer el cambio en el taller.';
    push @P, ($tipo ? "Con un aceite $TIPO_TXT{$tipo} recomendamos hacer el cambio cada $TIPO_KM{$tipo} km, o antes si tu vehículo trabaja en condiciones exigentes (trancones, carga pesada o vías destapadas). " : '')
      . 'Antes de elegirlo revisa en el manual de tu vehículo la viscosidad y la norma recomendadas; si tienes dudas, te asesoramos según la marca, el modelo y el kilometraje de tu motor.';
    push @P, 'Hacemos el cambio con máquina de succión, sin derrames. Con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra es gratis, y llevamos el registro de tu cambio en tu tarjeta virtual.';
    push @P, 'Este aceite se vende a granel: el valor del cambio puede presentar variaciones.' if $granel;
    push @faq, ['¿Cada cuánto se cambia este aceite?', $tipo ? "Con aceite $TIPO_TXT{$tipo}, cada $TIPO_KM{$tipo} km aproximadamente, o según lo indique el manual de tu vehículo. Si tu carro se controla por tiempo y no por kilometraje, te decimos la fecha del próximo cambio." : 'Depende del tipo de aceite y del uso de tu vehículo: te lo indicamos en el taller y queda anotado en tu tarjeta de cambio.'];
    push @faq, ['¿Me lo cambian en el taller?', 'Sí. Cotiza tu cambio en línea en la sección «Cotizar cambio» o ven al local. Con el cambio completo la mano de obra es gratis.'];
  } elsif ($c eq 'am') {
    my $dos = $n =~ /\b2T\b|2 TIEMPOS/i;
    my $t = $tipo ? " $TIPO_TXT{$tipo}" : '';
    $corto = ($dos ? 'Aceite para moto de dos tiempos (2T)' : "Aceite$t para moto de cuatro tiempos (4T)") . ($x && !$dos ? " $x" : '') . "$dm" . ($envase ? ", $envase" : '') . '.';
    push @P, "El $n es un aceite " . ($dos ? 'para motores de dos tiempos (2T)' : "$t para motos de cuatro tiempos (4T)" =~ s/^ //r) . ($x && !$dos ? " de viscosidad $x" : '') . "$dm" . ($envase ? ", en $envase" : '') . '.';
    push @P, $dos ? 'El aceite 2T se mezcla con la gasolina o va al depósito de la bomba de aceite, según tu moto: revisa en el manual la proporción recomendada.'
                  : 'Las motos con embrague en baño de aceite necesitan un aceite para moto (norma JASO MA): un aceite de carro puede hacer patinar el embrague. Revisa en el manual la viscosidad que pide tu moto.';
    push @P, 'En Multiservicios JRG lo puedes llevar o hacer el cambio de aceite de tu moto en el taller, con el filtro si tu modelo lo usa.';
    push @faq, ['¿Le sirve a mi moto?', 'Revisa en el manual la viscosidad y la norma. Si no lo tienes a mano, escríbenos con la marca, el modelo y el cilindraje de tu moto y te decimos cuál le sirve.'];
  } elsif ($c eq 'vh') {
    my $atf = $n =~ /\bATF\b|DEXRON|MERCON/i; my $hid = $n =~ /HIDRAUL|HYDRAUL/i;
    my $que = $atf ? 'líquido para transmisión automática (ATF)' : $hid ? 'aceite hidráulico' : 'valvulina (aceite para caja y diferencial)';
    $corto = ucfirst($que) . ($x ? " $x" : '') . "$dm" . ($envase ? ", $envase" : '') . '.';
    push @P, "El $n es un $que" . ($x ? " de viscosidad $x" : '') . "$dm" . ($envase ? ", en $envase" : '') . '.';
    push @P, $atf ? 'El ATF se usa en cajas automáticas y en muchos sistemas de dirección hidráulica. Usa siempre la especificación que pide el fabricante (DEXRON, MERCON u otra).'
      : $hid ? 'El aceite hidráulico mantiene suave la dirección y protege la bomba. Si la dirección se pone dura o hace ruido al girar, revisa el nivel y el estado del líquido.'
      : 'La valvulina protege los engranajes de la caja y del diferencial, y evita ruidos y desgaste. Se cambia con menos frecuencia que el aceite de motor, pero no se debe olvidar.';
    push @P, 'En la sección «Cambio de líquidos» puedes cotizar el cambio de valvulina e hidráulico según tu vehículo, con la cantidad exacta que necesita.';
    push @faq, ['¿Cuánta cantidad necesita mi vehículo?', 'Depende de la caja o del sistema. En «Cambio de líquidos» calculas la cantidad para tu vehículo, o escríbenos y te decimos.'];
  } elsif ($c eq 'fa') {
    my $que = $s =~ /acondicionado/i ? 'filtro de aire acondicionado (de cabina)' : $s =~ /moto/i ? 'filtro de aire para moto' : 'filtro de aire de motor';
    $corto = ucfirst($que) . "$dm$paraV.";
    push @P, "El $n es un $que$dm$paraV.";
    push @P, $s =~ /acondicionado/i
      ? 'El filtro de cabina limpia el aire que entra al interior del vehículo por el aire acondicionado y la ventilación. Si sientes olor a humedad o sale poco aire, probablemente ya está sucio.'
      : 'El filtro de aire evita que el polvo y la arena entren al motor. Cuando está tapado, el motor pierde fuerza y gasta más combustible; por eso conviene revisarlo en cada cambio de aceite, sobre todo si manejas por vías destapadas.';
    push @P, 'Antes de comprarlo confirma que la referencia coincide con la de tu filtro actual o con tu vehículo (marca, modelo, motor y año). Si tienes dudas, escríbenos con la foto de tu filtro o los datos de tu vehículo.';
    push @faq, ['¿Cómo sé si le sirve a mi vehículo?', 'Compara la referencia con la de tu filtro actual o envíanos por WhatsApp la marca, el modelo, el motor y el año de tu vehículo, y te confirmamos.'];
  } elsif ($c eq 'fi') {
    my $que = $s =~ /moto/i ? 'filtro de aceite para moto' : $s =~ /carcasa/i ? 'filtro de aceite tipo elemento (va dentro de una carcasa)' : 'filtro de aceite';
    $corto = ucfirst($que) . "$dm$paraV.";
    push @P, "El $n es un $que$dm$paraV.";
    push @P, 'El filtro de aceite retiene las partículas que arrastra el aceite para que no desgasten el motor. Lo recomendable es cambiarlo en cada cambio de aceite: un filtro tapado deja pasar aceite sin filtrar.';
    push @P, 'Confirma que la referencia coincide con la de tu filtro actual o con tu vehículo. Con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra es gratis.';
    push @faq, ['¿Cada cuánto se cambia?', 'En cada cambio de aceite. Si lo cambias en nuestro taller, queda anotado en tu tarjeta de cambio junto con el aceite.'];
  } elsif ($c eq 'fc') {
    my $que = $s =~ /gasolina/i ? 'filtro de gasolina' : $s =~ /carcasa/i ? 'filtro de combustible tipo elemento (va dentro de una carcasa)' : 'filtro de combustible';
    $corto = ucfirst($que) . "$dm$paraV.";
    push @P, "El $n es un $que$dm$paraV.";
    push @P, 'El filtro de combustible retiene la suciedad y el agua antes de que lleguen a la bomba y a los inyectores. Si el vehículo se ahoga, tironea o pierde fuerza al acelerar, puede estar tapado.';
    push @P, 'Cámbialo según el manual de tu vehículo, y antes si el combustible no es de buena calidad. Confirma que la referencia coincide con la de tu filtro actual o con tu vehículo.';
    push @faq, ['¿Cómo sé si le sirve a mi vehículo?', 'Envíanos la referencia de tu filtro actual o la marca, el modelo y el motor (diésel o gasolina) de tu vehículo, y te confirmamos.'];
  } elsif ($c eq 'fw') {
    $corto = "Filtro separador de agua$dm para sistemas diésel.";
    push @P, "El $n es un filtro separador de agua$dm para sistemas de combustible diésel.";
    push @P, 'Separa el agua y las impurezas del diésel antes de que lleguen al motor, protegiendo la bomba de inyección y los inyectores.';
    push @P, 'Confirma que la referencia coincide con la de tu filtro actual o con tu vehículo antes de comprarlo.';
  } elsif ($c eq 'gr') {
    $corto = "Grasa lubricante$dm.";
    push @P, "La $n es una grasa lubricante$dm.";
    push @P, 'La grasa se usa en los puntos que necesitan lubricación constante y no aceite: rótulas, crucetas, bujes, rodamientos y el chasis.';
    push @P, 'Pide el engrase general en el taller junto con tu cambio de aceite y revisamos y engrasamos lo que tu vehículo necesite.';
  } elsif ($c eq 'amb') {
    $corto = "Ambientador para carro$dm.";
    push @P, "El $n es un ambientador para carro$dm.";
    push @P, 'Deja tu vehículo con buen olor por más tiempo. Manejamos ambientadores en spray, splash, gel y sachet en los aromas más buscados.';
    push @P, 'Llévalo solo o aprovecha tu cambio de aceite para dejar también el interior al día.';
  } elsif ($c eq 'sil') {
    $corto = "Silicona para tablero, plásticos y llantas$dm.";
    push @P, "La $n es una silicona para tablero, plásticos y llantas$dm.";
    push @P, 'Da brillo y protege las superficies del sol, para que el tablero y los plásticos no se resequen ni se decoloren.';
    push @P, 'Aplícala sobre la superficie limpia y seca, y retira el exceso con un paño de microfibra.';
  } elsif ($c eq 'bel') {
    $corto = "Producto para el cuidado y la presentación de tu vehículo$dm.";
    push @P, "El $n es un producto para el cuidado y la presentación de tu vehículo$dm" . ($envase ? ", en $envase" : '') . '.';
    push @P, 'Sigue las instrucciones de la etiqueta y pruébalo primero en una zona poco visible.';
    push @P, 'Llévalo solo o aprovecha tu visita al taller para dejar también la presentación de tu vehículo al día.';
  } elsif ($c eq 'adi') {
    my $urea = $s =~ /urea/i || $n =~ /UREA|AD ?BLUE/i;
    $corto = ($urea ? 'Urea automotriz (AdBlue) para vehículos diésel' : 'Aditivo y producto de mantenimiento') . "$dm.";
    push @P, "El $n es " . ($urea ? 'urea automotriz para vehículos diésel con sistema SCR' : 'un aditivo o producto de mantenimiento') . "$dm" . ($envase ? ", en $envase" : '') . '.';
    push @P, $urea ? 'La urea reduce las emisiones de los motores diésel con sistema SCR. Se carga en su propio depósito, nunca en el tanque de combustible.'
                   : 'Úsalo según las instrucciones de la etiqueta. Si no sabes cuál aditivo le sirve a tu vehículo, cuéntanos qué síntoma tiene y te orientamos.';
    push @P, 'Lo encuentras en Multiservicios JRG, en Bogotá, para llevar o para aplicarlo en el taller.';
  } elsif ($c eq 'ref') {
    my ($col) = $n =~ /\b(VERDE|ROJO|AZUL|ROSADO|AMARILLO|NARANJA|FUCSIA|MORADO)\b/i;
    $corto = 'Refrigerante para motor' . ($col ? ' color ' . lc $col : '') . "$dm" . ($envase ? ", $envase" : '') . '.';
    push @P, "El $n es un refrigerante para el sistema de enfriamiento del motor" . ($col ? ', color ' . lc $col : '') . "$dm" . ($envase ? ", en $envase" : '') . '.';
    push @P, 'No mezcles refrigerantes de distinta química: pueden formar gel y tapar el radiador. Antes de completar el nivel pregúntanos cuál lleva tu vehículo.';
    push @P, 'Hacemos el cambio de refrigerante con máquina de succión y aditivo limpiador cuando el sistema lo necesita; cotízalo en «Cambio de líquidos».';
    push @faq, ['¿Puedo mezclarlo con el que tiene mi carro?', 'Solo si es de la misma química. Si no sabes cuál tiene, lo mejor es hacer el cambio completo; te asesoramos en el taller.'];
  } elsif ($c eq 'fre') {
    if ($s =~ /quido/i) {
      my ($dot) = $n =~ /DOT\s*([345](?:\.1)?)/i;
      $corto = 'Líquido de frenos' . ($dot ? " DOT $dot" : '') . "$dm.";
      push @P, "El $n es un líquido de frenos" . ($dot ? " DOT $dot" : '') . "$dm" . ($envase ? ", en $envase" : '') . '.';
      push @P, 'El líquido de frenos absorbe humedad con el tiempo y pierde eficacia; por eso se cambia periódicamente según el manual. Usa siempre el tipo DOT que pide tu vehículo.';
      push @P, 'Cambiamos el líquido de frenos en el taller con las marcas ATE y Cofre; cotízalo en «Cambio de líquidos».';
    } else {
      my $cer = $n =~ /CERAMIC/i;
      $corto = 'Pastillas de freno' . ($cer ? ' cerámicas' : '') . "$dm$paraV.";
      push @P, "Las $n son pastillas de freno" . ($cer ? ' cerámicas' : '') . "$dm$paraV.";
      push @P, 'Si escuchas chillidos al frenar, el pedal vibra o el carro tarda más en detenerse, revisa las pastillas. En el cambio revisamos también los discos y el líquido de frenos.';
      push @P, 'Confirma que la referencia coincide con tu vehículo (marca, modelo y año) antes de comprarlas, o pide tu cita para el cambio de pastillas.';
      push @faq, ['¿Me las instalan?', 'Sí. Pide tu cita para el cambio de pastillas en la sección de contacto o por WhatsApp.'];
    }
  } elsif ($c eq 'bat') {
    if ($n =~ /AGUA/i) {
      $corto = 'Agua para batería' . "$dm.";
      push @P, "El $n es agua desmineralizada para completar el nivel de las baterías que lo permiten.";
      push @P, 'Nunca uses agua de la llave: sus minerales dañan las placas de la batería.';
      push @P, 'Si tu vehículo arranca con dificultad, en el taller revisamos la carga de la batería.';
    } else {
      $corto = "Batería para vehículo$dm.";
      push @P, "La $n es una batería para vehículo$dm.";
      push @P, 'Si el vehículo arranca cada vez más despacio o ves sulfato (polvo blanco o verde) en los bornes, la batería puede estar llegando al final de su vida útil.';
      push @P, 'Confirma que el tamaño, el amperaje y la posición de los bornes coinciden con los de tu batería actual. En el taller revisamos la carga y te decimos si realmente necesitas cambiarla.';
      push @faq, ['¿Cómo sé cuál batería le sirve a mi vehículo?', 'Envíanos una foto de la etiqueta de tu batería actual o la marca, el modelo y el año de tu vehículo, y te confirmamos.'];
    }
  } elsif ($c eq 'plu') {
    my ($pul) = $n =~ /(\d{2})\s*(?:"|''|PULG)/i;
    $corto = 'Plumilla limpiabrisas' . ($pul ? " de $pul pulgadas" : '') . "$dm.";
    push @P, "La $n es una plumilla limpiabrisas" . ($pul ? " de $pul pulgadas" : '') . "$dm.";
    push @P, 'Si la plumilla deja rayas, salta o hace ruido sobre el vidrio, ya es momento de cambiarla. Con lluvia, una buena plumilla es seguridad.';
    push @P, 'Mide la plumilla actual o dinos la marca y el modelo de tu vehículo para confirmarte la medida.';
  } elsif ($c eq 'bom') {
    my $que = $s =~ /buj/i ? 'bujía' : $s =~ /fusib/i ? 'fusible' : $s =~ /bombill/i ? 'bombillo' : 'repuesto eléctrico';
    $corto = ucfirst($que) . " para vehículo$dm$paraV.";
    push @P, "El $n es un $que para vehículo$dm$paraV." =~ s/^El (.*) es un bujía/La $1 es una bujía/r;
    push @P, $que eq 'bujía' ? 'Las bujías en mal estado causan fallas de encendido, tirones y mayor consumo de combustible. Cámbialas según el manual de tu vehículo.'
      : $que eq 'bombillo' ? 'Revisa la referencia de tu bombillo actual (por ejemplo H4, H7 o 1157) y el voltaje antes de comprarlo.'
      : 'Confirma la referencia y el amperaje con la pieza que vas a reemplazar.';
    push @P, 'Si tienes dudas, envíanos una foto de la pieza o los datos de tu vehículo y te confirmamos cuál necesitas.';
  } else { # tor
    $corto = (($s =~ /extint/i) ? 'Elemento de seguridad para tu vehículo' : 'Tornillería y accesorios para tu vehículo') . "$dm.";
    push @P, "$n: " . (($s =~ /extint/i) ? 'elemento de seguridad para tu vehículo' : 'pieza de tornillería para el mantenimiento de tu vehículo') . "$dm.";
    push @P, 'Te ayudamos a encontrar la medida o la referencia que necesitas cuando vengas a tu cambio o servicio.';
    push @P, 'Escríbenos por WhatsApp con la medida o una foto de la pieza y te confirmamos disponibilidad y precio.';
  }
  push @faq, ['¿Cómo lo pido?', "Escríbenos por WhatsApp al 312 552 9044 con el nombre del producto, agrégalo a tu pedido en la tienda en línea o cómpralo directamente en el local: $LOCAL."];
  push @faq, ['¿Está disponible?', $st ? 'Aparece con existencias en nuestro inventario. Igual te confirmamos antes de que vengas.' : 'Consulta disponibilidad: escríbenos y te confirmamos si lo tenemos o si lo podemos conseguir.'];
  push @faq, ['¿Cuál es el horario del taller?', 'Lunes a sábado de 8:00 a.m. a 6:00 p.m. (jornada continua). Domingos y festivos de 9:00 a.m. a 12:30 p.m.'];
  return { corto => $corto, parrafos => \@P, faq => \@faq, tipo => $tipo, pres => $pres, lit => $lit };
}

# ---------- Encabezado y pie de página tomados de index.html ----------
my $index = rd("$ROOT/index.html");
my ($VER)     = $index =~ /\?v=([0-9a-z]+)"/ or die "no encontré ?v= en index.html";
my ($FAVICON) = $index =~ /((?:<link rel="(?:icon|apple-touch-icon)"[^>]*>)+)/ or die "no encontré el favicon";
my ($HEAD)    = $index =~ /(<div class="topbar">.*?<nav class="mainnav".*?<\/nav>)/s or die "no encontré el menú";
my ($FOOT)    = $index =~ /(<footer class="jf">.*?<\/footer>\s*<a class="wafloat".*?<\/a>)/s or die "no encontré el pie de página";
for ($HEAD, $FOOT) {
  s/ role="button" tabindex="0"//g;
  s/<img data-i="([^"]+)"/<img src="$TIENDA{$1}"/g;
  die "imagen data-i sin archivo" if /data-i=/;
}
$HEAD =~ s{<button class="cartbtn" id="cartBtn">.*?</button>}{<a class="cartbtn" href="/productos/">Ir a la tienda</a>}s or die "no encontré el botón del pedido";
$HEAD =~ s{<form class="search" role="search">}{<form class="search" role="search" action="/productos/" method="get">} or die "no encontré el buscador";
$HEAD =~ s{(<a href="/productos/" data-go="productos")>}{$1 class="on">} or die "no encontré Productos en el menú";

# ---------- Direcciones de cada producto (misma regla que js/utilidades.js) ----------
my (%cuenta, @PR);
for my $i (0 .. $#INV) {
  my $r = $INV[$i]; my $c = $r->[0];
  next unless $CATF{$c};
  my $base = "/productos/$CATF{$c}/" . (slug($r->[3]) || 'producto');
  my $k = ++$cuenta{$base};
  push @PR, { i => $i, r => $r, url => $base . ($k > 1 ? "-$k" : '') . '/' };
}

# Borra las carpetas de productos viejas (productos quitados o renombrados); deja el index.html de cada categoría
for my $cf (values %CATF) {
  my $d = "$ROOT/productos/$cf";
  next unless -d $d;
  opendir(my $dh, $d) or die $!;
  for my $e (readdir $dh) { next if $e =~ /^\./; remove_tree("$d/$e") if -d "$d/$e" && -f "$d/$e/index.html" }
  closedir $dh;
}

# ---------- Generar cada página ----------
my $J = JSON::PP->new->canonical;
my %porcat;
push @{ $porcat{$_->{r}[0]} }, $_ for @PR;
my $n_pag = 0;
for my $it (@PR) {
  my ($c, $s, $bm, $n, $p, $st, $x, $pr, $L, $v) = @{ $it->{r} };
  my $T = textos($it->{r});
  my ($img, $real) = imagen($c, $bm, $n);
  my $url = $DOMAIN . $it->{url};
  my $marca = ($bm && $bm ne q{Otras marcas}) ? $bm : q{};
  my $catu = "/productos/$CATF{$c}/";
  my $title = corta("$n | $CATN{$c} | Multiservicios JRG", 110);
  my $wa = "https://wa.me/$WA?text=" . urlenc("Hola Multiservicios JRG, me interesa este producto: $n (" . money($p) . "). ¿Está disponible?\n$url");

  # Equivalencias (solo filtros): tabla con las marcas que vendemos y las de referencia, frase corta y pregunta frecuente
  my ($eqH, $eqLinea) = ('', '');
  if ($EQ_GRUPOS{$c}) {
    my @tab = eq_tabla(eq_hubs($n));
    if (@tab) {
      my %nos = map { $_ => 1 } @EQ_NUESTRAS;
      my $fila = sub { my ($b, $cs) = @{ $_[0] }; my $lim = 6; my @v = @$cs[0 .. ($#$cs < $lim - 1 ? $#$cs : $lim - 1)];
        '<tr><th scope="row">' . esc($b) . '</th><td>' . join(', ', map { esc($_) } @v) . (@$cs > $lim ? ' <em>+' . (@$cs - $lim) . ' más</em>' : '') . '</td></tr>' };
      my @a = grep { $nos{$_->[0]} } @tab; my @o = grep { !$nos{$_->[0]} } @tab;
      # frase corta: un código por cada marca de referencia más buscada (máx. 3)
      my @ref; for my $b (qw(Baldwin Fleetguard Donaldson Wix Mann)) { my ($t) = grep { $_->[0] eq $b } @o; push @ref, "$b $t->[1][0]" if $t && @ref < 3 }
      $eqLinea = 'Equivale a ' . ((@ref > 1) ? join(', ', @ref[0 .. $#ref - 1]) . ' y ' . $ref[-1] : $ref[0]) . '.' if @ref;
      $eqH = '<h2>Equivalencias</h2><p>' . ($eqLinea ? esc($eqLinea) . ' ' : '') . 'Son referencias de otras marcas que cumplen la misma función que este filtro; te sirven para reconocer el que traes. Las marcas de referencia no las manejamos. Verifica siempre con tu placa o con el filtro viejo antes de comprar.</p>'
        . '<table class="pp-ficha pp-eq"><tbody>' . join('', map { $fila->($_) } @a)
        . (@o ? '<tr class="pp-eqsep"><th colspan="2" scope="colgroup">Otras marcas (solo referencia)</th></tr>' . join('', map { $fila->($_) } @o) : '') . '</tbody></table>';
    } else {
      my $wq = "https://wa.me/$WA?text=" . urlenc("Hola Multiservicios JRG, quiero verificar la equivalencia del filtro: $n");
      $eqH = '<h2>Equivalencias</h2><p>Aún no tenemos publicado el cruce de esta referencia con otras marcas. <a href="' . esc($wq) . '" target="_blank" rel="noopener">Escríbenos por WhatsApp</a> y la verificamos contra el catálogo del fabricante.</p>';
    }
    push @{ $T->{faq} }, ['¿Con qué filtros de otras marcas equivale?', ($eqLinea ? "$eqLinea " : '') . 'Mira la tabla de equivalencias de esta página. Si traes un filtro de otra marca (Baldwin, Fleetguard, Wix, Mann…), dinos la referencia por WhatsApp y te confirmamos si tenemos el equivalente.'];
  }
  my $meta = corta("$n: " . lcfirst($T->{corto}) . ($eqLinea ? " $eqLinea" : '') . " Precio: " . money($p) . '. ' . ($st ? 'Disponible' : 'Consulta disponibilidad') . " en Multiservicios JRG, Bogotá. Pídelo por WhatsApp.", 160);

  # Ficha técnica
  my @ficha = (['Marca', $marca || 'Otras marcas'], ['Categoría', qq{<a href="$catu">} . esc($CATN{$c}) . '</a>', 1]);
  push @ficha, ['Tipo', $s] if $s;
  push @ficha, ['Viscosidad', $x] if $x && ($c eq 'ac' || $c eq 'am' || $c eq 'vh');
  push @ficha, ['Tipo de aceite', ucfirst $TIPO_TXT{$T->{tipo}}] if $T->{tipo};
  push @ficha, ['Cambio recomendado', "Cada $TIPO_KM{$T->{tipo}} km o según el manual"] if $T->{tipo} && $c eq 'ac';
  push @ficha, ['Presentación', ucfirst($T->{pres} =~ s/^presentación de //r)] if $T->{pres};
  push @ficha, ['Contenido', $T->{lit}] if $T->{lit};
  push @ficha, ['Marca del vehículo', $v] if $v;
  push @ficha, ['Disponibilidad', $st ? 'Con existencias' : 'Consultar disponibilidad'];
  push @ficha, ['Precio', money($p)];
  my $fichaH = join '', map { '<tr><th scope="row">' . esc($_->[0]) . '</th><td>' . ($_->[2] ? $_->[1] : esc($_->[1])) . '</td></tr>' } @ficha;

  # Relacionados: misma categoría, primero misma marca y tipo, luego los más cercanos en el inventario
  my @rel = map { $_->[1] } sort { $b->[0] <=> $a->[0] || $a->[2] <=> $b->[2] }
    map { [ ($_->{r}[2] eq $bm ? 2 : 0) + ($_->{r}[1] eq $s ? 1 : 0), $_, abs($_->{i} - $it->{i}) ] }
    grep { $_ != $it } @{ $porcat{$c} };
  @rel = @rel[0 .. ($#rel < 7 ? $#rel : 7)];
  my $relH = join '', map { my ($ri) = imagen($_->{r}[0], $_->{r}[2], $_->{r}[3]);
    '<a class="pp-card" href="' . $_->{url} . '"><img src="' . esc($ri) . '" alt="' . esc($_->{r}[3]) . '" loading="lazy" width="140" height="140"><span>' . esc($_->{r}[3]) . '</span><b>' . money($_->{r}[4]) . '</b></a>' } @rel;

  my $faqH = join '', map { '<details><summary>' . esc($_->[0]) . '</summary><p>' . esc($_->[1]) . '</p></details>' } @{ $T->{faq} };
  my $parH = join '', map { '<p>' . esc($_) . '</p>' } @{ $T->{parrafos} };
  my $cotiza = ($c eq 'ac' || $c eq 'am') ? '<a class="btn blue" href="/cotizar/">Cotizar mi cambio</a>'
    : ($c eq 'vh' || $c eq 'ref' || ($c eq 'fre' && $s =~ /quido/i)) ? '<a class="btn blue" href="/liquidos/">Cotizar el cambio</a>'
    : ($c eq 'fre') ? '<a class="btn blue" href="/contacto/">Pedir cita</a>' : '';

  my $ld = $J->encode({ '@context' => 'https://schema.org', '@graph' => [
    { '@type' => 'Product', name => $n, description => join(' ', @{ $T->{parrafos} }[0, 1], ($eqLinea ? $eqLinea : ())), image => [ $DOMAIN . $img ], sku => $it->{url} =~ s{^/productos/|/$}{}gr,
      category => $CATN{$c}, url => $url, ($marca ? (brand => { '@type' => 'Brand', name => $marca }) : ()),
      offers => { '@type' => 'Offer', url => $url, priceCurrency => 'COP', price => 0 + $p,
        availability => $st ? 'https://schema.org/InStock' : 'https://schema.org/LimitedAvailability', itemCondition => 'https://schema.org/NewCondition',
        seller => { '@type' => 'AutoPartsStore', name => 'Multiservicios JRG' } } },
    { '@type' => 'BreadcrumbList', itemListElement => [
      { '@type' => 'ListItem', position => 1, name => 'Inicio', item => "$DOMAIN/" },
      { '@type' => 'ListItem', position => 2, name => 'Productos', item => "$DOMAIN/productos/" },
      { '@type' => 'ListItem', position => 3, name => $CATN{$c}, item => $DOMAIN . $catu },
      { '@type' => 'ListItem', position => 4, name => $n, item => $url } ] } ] });
  $ld =~ s{</}{<\\/}g;

  my $ogimg = $DOMAIN . $img;
  my $html = qq{<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>} . esc($title) . qq{</title><meta name="description" content="} . esc($meta) . qq{"><link rel="canonical" href="$url"><meta name="theme-color" content="#0A2A66">$FAVICON
<meta name="robots" content="index,follow,max-image-preview:large"><meta property="og:type" content="product"><meta property="og:locale" content="es_CO"><meta property="og:site_name" content="Multiservicios JRG"><meta property="og:title" content="} . esc($title) . qq{"><meta property="og:description" content="} . esc($meta) . qq{"><meta property="og:url" content="$url"><meta property="og:image" content="} . esc($ogimg) . qq{"><meta name="twitter:card" content="summary">
<script type="application/ld+json">$ld</script>
<link rel="stylesheet" href="/css/styles.css?v=$VER"></head><body class="pp-body"><a class="skip" href="#main">Saltar al contenido</a>
$HEAD
<main id="main" tabindex="-1">
<nav class="pp-bc wrap" aria-label="Estás en"><a href="/">Inicio</a><span>›</span><a href="/productos/">Productos</a><span>›</span><a href="$catu">} . esc($CATN{$c}) . qq{</a><span>›</span><b>} . esc($n) . qq{</b></nav>
<section class="wrap pp"><div class="pp-img} . ($real ? '' : ' pp-logo') . qq{"><img src="} . esc($img) . qq{" alt="} . esc($n) . ($real ? '' : ' (foto no disponible, logo de la marca)') . qq{" width="480" height="480" fetchpriority="high"></div>
<div class="pp-info">} . ($marca ? '<span class="pp-brand">' . esc($marca) . '</span>' : '') . '<h1>' . esc($n) . '</h1><p class="pp-lead">' . esc($T->{corto}) . qq{</p>
<div class="price">} . money($p) . '</div>' . ($st ? '<span class="pp-ok">Con existencias</span>' : '<span class="tag">Consultar disponibilidad</span>') . qq{
<div class="cta pp-cta"><a class="btn wa" href="} . esc($wa) . qq{" target="_blank" rel="noopener">Pedir por WhatsApp</a><a class="btn blue" href="/productos/?q=} . urlenc($n) . qq{">Agregar al pedido en la tienda</a>$cotiza</div>
<p class="hint">Precio en pesos colombianos; puede cambiar sin previo aviso. Te lo confirmamos al pedir. Recógelo en $LOCAL.</p></div></section>
<section class="wrap pp-more"><div class="pp-desc"><h2>Descripción</h2>$parH<h2>Ficha técnica</h2><table class="pp-ficha">$fichaH</table>$eqH</div>
<div class="pp-faq"><h2>Preguntas frecuentes</h2>$faqH</div></section>
} . ($relH ? qq{<section class="wrap pp-rel"><h2>Productos relacionados</h2><div class="pp-grid">$relH</div><p><a class="btn blue" href="$catu">Ver todos: } . esc($CATN{$c}) . '</a></p></section>' : '') . qq{
</main>
$FOOT
<script src="/js/horario.js?v=$VER" defer></script>
<script>document.querySelector('a.skip').addEventListener('click',function(e){e.preventDefault();var m=document.getElementById('main');m.focus();m.scrollIntoView()});</script>
</body></html>
};
  my $dir = $ROOT . $it->{url};
  make_path($dir);
  wr("$dir/index.html", $html);
  $n_pag++;
}
print "páginas de producto: $n_pag\n";

# ---------- Lista de productos en cada página de categoría (para que Google encuentre todas las páginas) ----------
for my $c (sort keys %porcat) {
  my $f = "$ROOT/productos/$CATF{$c}/index.html";
  next unless -f $f;
  my $h = rd($f);
  $h =~ s{<!--lista-productos-->.*?<!--/lista-productos-->}{}s;
  my @l = sort { $a->{r}[3] cmp $b->{r}[3] } @{ $porcat{$c} };
  my $lista = '<!--lista-productos--><div class="wrap pp-lista"><details><summary>Ver la lista completa: ' . esc($CATN{$c}) . ' (' . scalar(@l) . ' productos)</summary><ul>'
    . join('', map { '<li><a href="' . $_->{url} . '">' . esc($_->{r}[3]) . '</a></li>' } @l) . '</ul></details></div><!--/lista-productos-->';
  $h =~ s{(<div class="wrap" style="padding:28px 0 36px"><h2>.*?</div>)}{$1$lista}s or die "no encontré el texto SEO en $f";
  wr($f, $h);
}
print "listas en categorías: ", scalar(keys %porcat), "\n";

# ---------- sitemap.xml: reemplaza el bloque de productos ----------
my $sm = rd("$ROOT/sitemap.xml");
$sm =~ s{\n?<!--productos-->.*?<!--/productos-->}{}s;
my $bloque = "\n<!--productos-->\n" . join('', map { "<url><loc>$DOMAIN$_->{url}</loc><lastmod>$HOY</lastmod><changefreq>monthly</changefreq><priority>0.5</priority></url>\n" } @PR) . '<!--/productos-->';
$sm =~ s{\n</urlset>}{$bloque\n</urlset>} or die "sitemap.xml sin </urlset>";
wr("$ROOT/sitemap.xml", $sm);
print "sitemap: ", scalar(@PR), " productos\n";
