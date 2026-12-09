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
my $WA     = '573181212695';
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
# Guías del blog que se enlazan desde cada página de producto, por categoría (tools/blog*.pl; si se cambia un slug, cambiarlo aquí)
my %GUIAS = (
  ac  => [['cada-cuanto-cambiar-el-aceite', '¿Cada cuánto cambiar el aceite?'], ['que-significa-la-viscosidad-del-aceite', 'Qué significa 20W50, 10W30 o 5W30'], ['aceite-mineral-semisintetico-o-sintetico', 'Mineral, semisintético o sintético']],
  am  => [['aceite-para-moto-4t-y-2t', 'Aceite para moto 4T y 2T']],
  vh  => [['cada-cuanto-cambiar-la-valvulina', 'Cada cuánto cambiar la valvulina'], ['liquido-hidraulico-de-la-direccion', 'Líquido hidráulico de la dirección']],
  fa  => [['filtro-de-aire-del-motor', 'Cuándo cambiar el filtro de aire']],
  fi  => [['filtro-de-aceite-cuando-cambiarlo', 'Filtro de aceite: cuándo cambiarlo']],
  fc  => [['filtro-de-combustible-y-trampa-de-agua', 'Filtro de combustible y trampa de agua']],
  fw  => [['filtro-de-combustible-y-trampa-de-agua', 'Filtro de combustible y trampa de agua']],
  ref => [['refrigerante-del-carro-en-bogota', 'Refrigerante del carro en Bogotá']],
  fre => [['cambio-de-liquido-de-frenos', 'Cada cuánto cambiar el líquido de frenos']],
  adi => [['mitos-del-cambio-de-aceite', 'Mitos del cambio de aceite']],
);
# Para qué sirve cada viscosidad (mismo criterio que el artículo del blog «qué significa la viscosidad»)
my @VISC = ([qr/^(0W|5W)-?\d/, 'Es una viscosidad delgada en frío, propia de motores modernos (muchos con inyección, distribución variable o turbo); suele ser sintética o semisintética.'],
            [qr/^10W-?(30|40)/, 'Es una viscosidad muy común en carros de uso diario; protege bien en el arranque de las mañanas frías de Bogotá.'],
            [qr/^15W-?40/, 'Es la viscosidad clásica de los motores diésel de camionetas y camiones, y también la usan motores a gasolina con kilometraje: fíjate que la norma del envase sea la de tu motor (diésel o gasolina).'],
            [qr/^(20W|25W)-?\d/, 'Es una viscosidad gruesa, para motores con kilometraje, carburados o con más holgura; un motor moderno que pide 5W30 o 10W30 no debe usarla.'],
            [qr/^SAE\s*(40|50)/, 'Es un aceite monogrado, usado en motores diésel de trabajo pesado y en motores antiguos.']);
# Uso de cada viscosidad en aceites para MOTO (páginas de producto «am»; no inventa normas del envase)
my @VISCM = ([qr/^25W-?60/, 'Es una viscosidad muy gruesa, para motores de moto con mucho desgaste o que trabajan muy calientes; úsala solo si el manual la indica.'],
             [qr/^(20W|25W)-?50/, 'Es la viscosidad más común en las motos de trabajo y de baja y media cilindrada en Colombia, sobre todo en motores enfriados por aire o con kilometraje.'],
             [qr/^(5W|10W)-?(30|40)/, 'Es más delgada en frío: la piden muchas motos modernas, de inyección o de mayor cilindrada, y varias scooter.'],
             [qr/^(10W|15W)-?50/, 'La piden algunas motos de mayor cilindrada o de alto rendimiento que trabajan más calientes; úsala solo si el manual la indica.']);
sub uso_visc_m { my $x = shift // ''; for (@VISCM) { return $_->[1] if $x =~ $_->[0] } '' }
sub uso_visc { my $x = shift // ''; for (@VISC) { return $_->[1] if $x =~ $_->[0] } '' }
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
  map { my $mk = $_; [ $mk, [ sort { length($a) <=> length($b) || $a cmp $b } values %{ $m{$mk} } ] ] } @ord }   # $mk (no $b): $b es la variable del sort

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
my $LOCAL = 'Carrera 5L 49D-08 Sur, barrio Hacienda Los Molinos, Bogotá';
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
  my (@P, $corto, @faq, @guia);   # @guia: guías del blog extra para este producto [slug, texto]
  my $tipo = ($c eq 'ac' || $c eq 'am') ? tipo_aceite($n) : '';
  my $granel = $n =~ /GRANEL/i;

  if ($c eq 'ac') {
    my $t = $tipo ? " $TIPO_TXT{$tipo}" : '';
    $corto = "Aceite de motor$t" . ($x ? " $x" : '') . " para carro$dm" . ($envase ? ", $envase" : '') . '.';
    push @P, "El $n es un aceite de motor$t" . ($x ? " de viscosidad $x" : '') . " para carro$dm" . ($envase ? ", en $envase" : '') . '. Lo tenemos en Multiservicios JRG, en Bogotá, para llevar o para hacer el cambio en el taller.';
    push @P, ($tipo ? "Con un aceite $TIPO_TXT{$tipo} recomendamos hacer el cambio cada $TIPO_KM{$tipo} km, o antes si tu vehículo trabaja en condiciones exigentes (trancones, carga pesada o vías destapadas). " : '')
      . 'Antes de elegirlo revisa en el manual de tu vehículo la viscosidad y la norma recomendadas; si tienes dudas, te asesoramos según la marca, el modelo y el kilometraje de tu motor.';
    if (my $u = uso_visc($x)) { push @P, "¿Para qué sirve un aceite $x? $u"; push @faq, ["¿Para qué sirve el aceite $x?", "$u Usa siempre la viscosidad que pide el manual de tu vehículo."] }
    # Líneas de aceite para motor diésel de trabajo (por el nombre de la línea, no por la norma del envase) y aceites para gas natural
    if ($n =~ /\b(DELVAC|DELO|RIMULA|URSA|TURBOMAX|TEKMA|ULTREK|CRB MULTI)\b|TURBO DIESEL/i && $n !~ /ULTREK 25W50 ALTO/i) {
      push @P, 'Es de una línea de aceites para motores diésel de trabajo: camionetas, camiones, buses y maquinaria. Antes de ponerlo revisa en el manual la norma que pide tu motor (por ejemplo API CK-4 o CI-4) y compárala con la del envase; los motores diésel modernos con filtro de partículas pueden pedir otra viscosidad.';
      push @faq, ['¿Le sirve a mi camioneta o camión diésel?', 'Es de una línea para motores diésel, pero la norma y la viscosidad las manda el manual de tu motor. Escríbenos con la marca, el modelo y el año y te confirmamos. En camionetas y camiones, por cada 6 cambios en la tarjeta el séptimo paga la mitad.'];
      push @guia, ['aceite-para-camionetas-y-camiones-diesel', 'Aceite para camionetas y camiones diésel'];
    } elsif ($n =~ /\bGNV\b|TERGAS/i) {
      push @P, 'Es de una línea de aceites para motores a gas natural vehicular (GNV), como los de muchos taxis convertidos a gas en Bogotá. Revisa que la viscosidad sea la que pide tu motor.';
      push @faq, ['¿Sirve para taxi a gas?', 'Es de una línea para motores a gas natural vehicular (GNV). Ponle la viscosidad que pide el manual; si tu taxi está convertido y tienes dudas, escríbenos y te asesoramos. Los taxis tienen la misma promoción que los carros: el sexto cambio de la tarjeta paga la mitad.'];
      push @guia, ['cambio-de-aceite-para-taxis-en-bogota', 'Cambio de aceite para taxis en Bogotá'];
    }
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
    if (!$dos and my $u = uso_visc_m($x)) { push @P, "¿Para qué moto sirve un aceite $x? $u"; push @faq, ["¿Para qué moto sirve el aceite $x?", "$u Ponle siempre la viscosidad que pide el manual de tu moto."] }
    push @P, 'Si tu moto es scooter automática, revisa en el manual si pide norma JASO MA o JASO MB y compárala con la del envase.' if !$dos && $n =~ /SCOOTER/i;
    push @P, 'En Multiservicios JRG lo puedes llevar o hacer el cambio de aceite de tu moto en el taller, con el filtro si tu modelo lo usa.';
    push @faq, ['¿Cada cuánto se cambia el aceite de la moto?', 'Lo que diga el manual de tu moto. Como referencia, en el taller usamos mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km, o por tiempo si la moto rueda poco. Si trabajas en ella todo el día (domicilios, mensajería), ese kilometraje llega rápido: revisa el nivel cada semana.'] unless $dos;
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
    my $que = $s =~ /acondicionado/i ? 'filtro de aire acondicionado (de cabina)' : $s =~ /\bmotos?\b/i ? 'filtro de aire para moto' : 'filtro de aire de motor';
    $corto = ucfirst($que) . "$dm$paraV.";
    push @P, "El $n es un $que$dm$paraV.";
    push @P, $s =~ /acondicionado/i
      ? 'El filtro de cabina limpia el aire que entra al interior del vehículo por el aire acondicionado y la ventilación. Si sientes olor a humedad o sale poco aire, probablemente ya está sucio.'
      : 'El filtro de aire evita que el polvo y la arena entren al motor. Cuando está tapado, el motor pierde fuerza y gasta más combustible; por eso conviene revisarlo en cada cambio de aceite, sobre todo si manejas por vías destapadas.';
    push @P, 'Antes de comprarlo confirma que la referencia coincide con la de tu filtro actual o con tu vehículo (marca, modelo, motor y año). Si tienes dudas, escríbenos con la foto de tu filtro o los datos de tu vehículo.';
    push @faq, ['¿Cómo sé si le sirve a mi vehículo?', 'Compara la referencia con la de tu filtro actual o envíanos por WhatsApp la marca, el modelo, el motor y el año de tu vehículo, y te confirmamos.'];
  } elsif ($c eq 'fi') {
    my $que = $s =~ /\bmotos?\b/i ? 'filtro de aceite para moto' : $s =~ /carcasa/i ? 'filtro de aceite tipo elemento (va dentro de una carcasa)' : 'filtro de aceite';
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
  push @faq, ['¿Cómo lo pido?', "Escríbenos por WhatsApp al 318 121 2695 con el nombre del producto, agrégalo a tu pedido en la tienda en línea o cómpralo directamente en el local: $LOCAL."];
  push @faq, ['¿Está disponible?', $st ? 'Aparece con existencias en nuestro inventario. Igual te confirmamos antes de que vengas.' : 'Consulta disponibilidad: escríbenos y te confirmamos si lo tenemos o si lo podemos conseguir.'];
  push @faq, ['¿Cuál es el horario del taller?', 'Lunes a sábado de 8:00 a.m. a 5:30 p.m., jornada continua. Domingos y festivos de 9:00 a.m. a 12:30 p.m.'];
  return { corto => $corto, parrafos => \@P, faq => \@faq, guias => \@guia, tipo => $tipo, pres => $pres, lit => $lit };
}

# ---------- Encabezado y pie de página tomados de index.html ----------
my $index = rd("$ROOT/index.html");
my ($VER)     = $index =~ /horario\.js\?v=([0-9a-z]+)"/ or die "no encontré horario.js?v= en index.html";   # versión de js/horario.js (las páginas generadas solo cargan ese script)
my ($CSSV)    = $index =~ /styles\.css\?v=([0-9a-z]+)"/ or die "no encontré la versión de css/styles.css en index.html";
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

# 9-dic-2026: productos NUESTROS por grupo de equivalencia (para mostrar foto de los equivalentes que sí tenemos, marca por marca)
my %HUBPR;
for my $it (@PR) { next unless $EQ_GRUPOS{$it->{r}[0]}; my @h = eq_hubs($it->{r}[3]); $it->{hubs} = \@h; push @{ $HUBPR{$_} }, $it for @h }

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
  my $title = length("$n: precio en Bogotá | Multiservicios JRG") <= 72 ? "$n: precio en Bogotá | Multiservicios JRG" : corta("$n | Multiservicios JRG", 90);   # palabras que busca la gente: precio + Bogotá
  my $wa = "https://wa.me/$WA?text=" . urlenc("Hola Multiservicios JRG, me interesa este producto: $n (" . money($p) . "). ¿Está disponible?\n$url");

  # Equivalencias (solo filtros): tabla con las marcas que vendemos y las de referencia, frase corta y pregunta frecuente
  my ($eqH, $eqLinea) = ('', '');
  if ($EQ_GRUPOS{$c}) {
    my @tab = eq_tabla(@{ $it->{hubs} || [] });
    # 9-dic-2026: UNA sola referencia por marca (la que aparece en el nombre del producto; si no, la más corta). Igual que unaPorMarca() en js/equivalencias.js
    { my $nn = eqnorm($n); for my $r (@tab) { my ($e) = grep { my $k = eqnorm($_); length($k) >= 3 && index($nn, $k) >= 0 } @{ $r->[1] }; $r->[1] = [ $e // $r->[1][0] ] } }
    if (@tab) {
      my %nos = map { $_ => 1 } @EQ_NUESTRAS;
      # 9-dic-2026: equivalentes que SÍ tenemos (otros productos del inventario en los mismos grupos), por marca, con foto. Igual que js/equivalencias.js
      my (%vis, %eqp); $vis{$it} = 1;
      for my $h (@{ $it->{hubs} }) { for my $o (@{ $HUBPR{$h} || [] }) { next if $vis{$o}++; push @{ $eqp{$o->{r}[2]} }, $o } }
      for my $k (keys %eqp) { $eqp{$k} = [ sort { ($b->{r}[5] ? 1 : 0) <=> ($a->{r}[5] ? 1 : 0) || $a->{r}[4] <=> $b->{r}[4] } @{ $eqp{$k} } ] }
      my $tarj = sub { my ($o) = @_; my ($oi) = imagen($o->{r}[0], $o->{r}[2], $o->{r}[3]);
        '<a class="pp-eqp" href="' . $o->{url} . '"><img src="' . esc($oi) . '" alt="' . esc($o->{r}[3]) . '" loading="lazy" width="64" height="64"><span><b>' . esc($o->{r}[3]) . '</b><small>' . money($o->{r}[4]) . ' · ' . ($o->{r}[5] ? 'Disponible' : 'Consultar disponibilidad') . '</small></span></a>' };
      for my $r (@tab) { my $ps = $eqp{$r->[0]} or next; my $pn = eqnorm($ps->[0]{r}[3]);   # la referencia que se muestra = la de nuestro producto
        my ($e) = sort { length($b) <=> length($a) } grep { my $k = eqnorm($_); length($k) >= 3 && index($pn, $k) >= 0 } map { @{ $EQ{$_}{$r->[0]} || [] } } @{ $it->{hubs} };
        $r->[1] = [ $e ] if $e && index(eqnorm($n), eqnorm($r->[1][0])) < 0 }
      my %entab = map { $_->[0] => 1 } @tab;
      my $fila = sub { my ($b, $cs) = @{ $_[0] }; my $lim = 6; my @v = @$cs[0 .. ($#$cs < $lim - 1 ? $#$cs : $lim - 1)];
        my $ps = $nos{$b} ? $eqp{$b} : undef;
        '<tr><th scope="row">' . esc($b) . '</th><td>' . join(', ', map { esc($_) } @v) . (@$cs > $lim ? ' <em>+' . (@$cs - $lim) . ' más</em>' : '')
          . ($ps ? '<div class="pp-eqps">' . join('', map { $tarj->($_) } @$ps[0 .. ($#$ps < 3 ? $#$ps : 3)]) . '</div>' : '') . '</td></tr>' };
      my @a = grep { $nos{$_->[0]} } @tab; my @o = grep { !$nos{$_->[0]} } @tab;
      push @a, map { [ $_, [] ] } grep { !$entab{$_} && $eqp{$_} } @EQ_NUESTRAS;   # marca nuestra con producto equivalente pero sin código en la tabla
      my @disp = grep { $eqp{$_->[0]} } @a;
      # frase corta: un código por cada marca de referencia más buscada (máx. 3)
      my @ref; for my $b (qw(Baldwin Fleetguard Donaldson Wix Mann)) { my ($t) = grep { $_->[0] eq $b } @o; push @ref, "$b $t->[1][0]" if $t && @ref < 3 }
      $eqLinea = 'Equivale a ' . ((@ref > 1) ? join(', ', @ref[0 .. $#ref - 1]) . ' y ' . $ref[-1] : $ref[0]) . '.' if @ref;
      $eqH = '<h2>Equivalencias</h2><p>' . ($eqLinea ? esc($eqLinea) . ' ' : '') . 'Son referencias de otras marcas que cumplen la misma función que este filtro; te sirven para reconocer el que traes. Las marcas de referencia no las manejamos. Verifica siempre con tu placa o con el filtro viejo antes de comprar.</p>'
        . (@disp ? '<p class="pp-eqdisp"><b>Equivalencias de esta referencia que tenemos disponibles en estas marcas:</b> ' . join(', ', map { esc($_->[0]) } @disp) . '. Toca la foto para ver el producto.</p>' : '')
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
  my @gs = (@{ $GUIAS{$c} || [] }, @{ $T->{guias} || [] });   # guías de la categoría + las del producto (diésel, GNV)
  if (@gs) { my $gs = \@gs; $parH .= '<p class="pp-guias"><b>Guías del blog:</b> ' . join(' · ', map { '<a href="/blog/' . $_->[0] . '/">' . esc($_->[1]) . '</a>' } @$gs) . '</p>' }   # enlaces internos a artículos (SEO)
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
<link rel="stylesheet" href="/css/styles.css?v=$CSSV"></head><body class="pp-body"><a class="skip" href="#main">Saltar al contenido</a>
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

# =====================================================================================================
# Páginas de SERVICIOS y CONSEJOS (plan SEO 1-dic-2026): /cambio-de-aceite-bogota/, /servicios/…, /consejos/
# Páginas livianas con el mismo encabezado y pie de index.html. Precios tomados del inventario (INV) y de
# js/precios-servicios.js, así que se actualizan solos cada vez que se corre el generador.
# Los consejos salen del arreglo T de js/inicio.js (los de Bolt). Agrega sus direcciones a sitemap.xml (bloque <!--servicios-->).
# =====================================================================================================
{
my $HEADS = $HEAD; $HEADS =~ s{(<a href="/productos/" data-go="productos") class="on">}{$1>};
my %PS; { my $t = rd("$ROOT/js/precios-servicios.js"); while ($t =~ /'?([a-z_-]+)'?\s*:\s*(\d+)/g) { $PS{$1} = $2 } }
for my $k (qw(fr-ate fr-cofre rf-fl rf-mo rf-si rf-lu rf-ac rf-lm hi-bas hi-ac mano_obra_valvulina)) { die "falta $k en js/precios-servicios.js" unless $PS{$k} }
my $WAURL = sub { "https://wa.me/$WA?text=" . urlenc(shift) };
my $ld_enc = sub { my $x = $J->encode(shift); $x =~ s{</}{<\\/}g; $x };
my $HOYTXT = strftime('%d/%m/%Y', localtime);

# ---- precios de ejemplo del cambio de aceite (galón + cuarto del mismo aceite) ----
my (%gal, %cto);
for my $r (@INV) { next unless $r->[0] eq 'ac' && $r->[4] > 0; my $n = uc $r->[3];
  if ($n =~ /\bGALON\b/) { (my $k = $n) =~ s/\s*\bGALON\b\s*/ /; $k =~ s/\s+/ /g; $k =~ s/^ | $//g; $gal{$k} = $r }
  elsif ($n =~ /\bCUARTO\b/ && $n !~ /MEDIO/) { (my $k = $n) =~ s/\s*\bCUARTO\b\s*/ /; $k =~ s/\s+/ /g; $k =~ s/^ | $//g; $cto{$k} = $r } }
my @EJ = ('TERPEL OILTEC TERGAS 20W50', 'CHEVRON SUPREME SAE 20W50', 'MOBIL SUPER 1000 20W50', 'CASTROL GTX 10W30', 'HAVOLINE SAE 10W30',
          'SHELL HELIX HX7 10W30', 'MOBIL SUPER 2000 10W40', 'CHEVRON SUPREME SAE 5W30', 'MOBIL SUPER 3000 5W30');
my @filas;
for my $k (@EJ) { next unless $gal{$k} && $cto{$k}; my ($g, $c) = ($gal{$k}[4], $cto{$k}[4]); my $t = tipo_aceite($k);
  push @filas, { n => $k, tipo => $TIPO_TXT{$t} // '', km => $TIPO_KM{$t} // '', c4 => $g, c5 => $g + $c } }
die "no encontré aceites de ejemplo para los precios" unless @filas >= 4;
my $minp = sub { my ($cat, $f) = @_; my @p = sort { $a <=> $b } map { $_->[4] } grep { $_->[0] eq $cat && $_->[5] > 0 && $_->[4] >= 5000 && (!$f || $f->($_)) } @INV; @p ? $p[0] : 0 };
my $fi_min = $minp->('fi'); my $fa_min = $minp->('fa', sub { $_[0][1] !~ /acondicionado|cabina/i });
my $moto_min = $minp->('am', sub { $_[0][3] =~ /CUARTO/i && $_[0][3] !~ /MEDIO|2T/i });
my $pas_min = $minp->('fre', sub { $_[0][1] =~ /pastilla/i });
my $nprod = scalar @PR;
my %marcas; $marcas{$_->[2]}++ for grep { ($_->[0] eq 'ac' || $_->[0] eq 'am') && $_->[2] && $_->[2] ne 'Otras marcas' } @INV;
my $nmarcas = scalar keys %marcas;

my $tabla = '<table class="sv-tabla"><thead><tr><th>Aceite</th><th>Tipo</th><th>4 cuartos (1 galón)</th><th>5 cuartos (1 galón + 1 cuarto)</th></tr></thead><tbody>'
  . join('', map { '<tr><td>' . esc($_->{n}) . '</td><td>' . esc($_->{tipo}) . '</td><td>' . money($_->{c4}) . '</td><td>' . money($_->{c5}) . '</td></tr>' } sort { $a->{c4} <=> $b->{c4} } @filas)
  . '</tbody></table>';
my ($pmin) = sort { $a <=> $b } map { $_->{c4} } @filas; my ($pmax) = sort { $b <=> $a } map { $_->{c5} } @filas;

my $HORARIO = 'lunes a sábado de 8:00 a.m. a 5:30 p.m., jornada continua, y domingos y festivos de 9:00 a.m. a 12:30 p.m.';
my $DONDE = qq{<p>Estamos en la <b>Carrera 5L 49D-08 Sur, barrio Hacienda Los Molinos</b>, en el sur de Bogotá. Atendemos $HORARIO <a href="https://maps.app.goo.gl/3RZc7joJsisa6xfs8" target="_blank" rel="noopener">Ver en Google Maps</a>.</p>};
my $CTA = sub { my ($txt) = @_; qq{<div class="cta sv-cta"><a class="btn red" href="/cotizar/">Cotizar mi cambio</a><a class="btn wa" href="} . esc($WAURL->($txt)) . qq{" target="_blank" rel="noopener">Escribir por WhatsApp</a><a class="btn blue" href="/contacto/">Agendar cita</a></div>} };

my %CONS;   # consejos de Bolt (js/inicio.js) para enlazar desde los servicios
my @T;
{ my ($tb) = rd("$ROOT/js/inicio.js") =~ /const T=\[(.*?)\];\n/s or die "no encontré los consejos (const T) en js/inicio.js";
  while ($tb =~ /\['((?:[^'\\]|\\.)*)','((?:[^'\\]|\\.)*)'\]/g) { push @T, [$1, $2] } }
die "consejos incompletos" unless @T >= 20;

# ---- definición de las páginas ----
my @SV = (
 { path => '/cambio-de-aceite-bogota/', nombre => 'Cambio de aceite en Bogotá', svc => 'Cambio de aceite',
   title => 'Cambio de aceite en Bogotá: precios y máquina de succión | Multiservicios JRG',
   meta  => 'Precio del cambio de aceite en Bogotá (Hacienda Los Molinos): mineral, semisintético o sintético, con filtros y succión. Mano de obra gratis en cambio completo.',
   h1 => 'Cambio de aceite en Bogotá', lead => 'Cambio de aceite para carro, camioneta, camión y moto con máquina de succión, en el barrio Hacienda Los Molinos, sur de Bogotá. Con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra es gratis.',
   wa => 'Hola Multiservicios JRG, quiero cotizar un cambio de aceite.',
   body => qq{<h2>¿Cuánto vale un cambio de aceite?</h2>
<p>El valor depende del aceite que elijas y de cuántos cuartos lleva tu motor (la mayoría de carros usa entre 4 y 5). Con los precios de nuestro inventario, el aceite solo va de <b>} . money($pmin) . '</b> a <b>' . money($pmax) . qq{</b>. Cobramos por cuartos enteros: si tu motor lleva 4 1/4, se cobra como 4.</p>
$tabla
<p>Para el cambio completo súmale el filtro de aceite (desde } . money($fi_min) . ') y el filtro de aire (desde ' . money($fa_min) . qq{), y la mano de obra queda gratis. Precios del inventario al $HOYTXT; pueden cambiar. El valor exacto para tu vehículo lo ves en el <a href="/cotizar/">cotizador</a>, con tu marca, modelo y los filtros que le sirven.</p>
<h2>¿Qué incluye el cambio de aceite y cuánto se demora?</h2>
<p>El cambio incluye el aceite nuevo en la cantidad que lleva tu motor, la extracción del aceite viejo con máquina de succión, la revisión de niveles y el registro del cambio con tu placa. Los filtros se cobran aparte: si cambias el <b>filtro de aceite y el filtro de aire</b> junto con el aceite (cambio completo), la mano de obra no tiene costo. Solo el aceite toma unos <b>30 minutos</b>; con filtros, unos <b>45 minutos</b>.</p>
<h2>¿Cómo es el cambio de aceite con nosotros?</h2>
<ol class="sv-pasos"><li><b>Cotizas en la página</b> o nos escribes: eliges tu vehículo y el aceite, o buscas tu placa si ya nos visitaste.</li><li><b>Revisamos tu vehículo</b>: niveles, filtros y lo que necesite, sin sorpresas.</li><li><b>Sacamos el aceite viejo con máquina de succión</b> por la bayoneta, sin desmontar nada por debajo y sin regueros.</li><li><b>Ponemos el aceite nuevo y guardamos el cambio con tu placa</b>: queda en tu tarjeta de cambio, con el kilometraje del próximo.</li></ol>
<h2>Tipos de aceite que manejamos</h2>
<ul><li><b>Mineral</b> (por ejemplo 20W50, 25W50, SAE 50): el más económico; se cambia cada 5.000 km o cada 3 a 4 meses.</li><li><b>Semisintético</b> (10W30, 10W40, 15W40): más protección; cada 7.000 km o cada 7 a 9 meses.</li><li><b>Sintético</b> (0W20, 5W30, 5W40): el que más dura; cada 10.000 km o una vez al año.</li></ul>
<p>¿Cuál le pongo a mi carro? La viscosidad (5W30, 10W30, 10W40, 20W50…) y la norma las indica el manual o la tapa del aceite del motor; en el <a href="/cotizar/">cotizador</a> eliges tu carro y te mostramos los que le sirven. Lee <a href="/blog/que-significa-la-viscosidad-del-aceite/">qué significa 20W50, 10W30 o 5W30</a>.</p>
<p>Lo tenemos sellado y también a granel (el cambio a granel puede presentar variaciones en el valor). Manejamos $nmarcas marcas de aceite, entre ellas Mobil, Terpel, Chevron, Havoline, Castrol, Shell, ACDelco y Liqui Moly. Mira todos en <a href="/productos/aceites-carro/">aceites para carro</a> y <a href="/productos/aceites-moto/">aceites para moto</a>.</p>
<h2>Carros, camionetas, camiones y motos</h2>
<p>Atendemos todo tipo de vehículo. Premiamos la fidelidad: en carros y taxis, por cada 5 cambios el sexto paga la mitad; en camionetas y camiones, por cada 6 cambios el séptimo paga la mitad. Para motos tenemos <a href="/servicios/cambio-de-aceite-moto/">cambio de aceite de moto</a>.</p>
<p><b>Taxis:</b> un taxi trabaja muchas horas, en trancón y con arranques continuos, así que el cambio no se debe estirar; tenemos aceites para motores a gas natural (GNV). Lee <a href="/blog/cambio-de-aceite-para-taxis-en-bogota/">cambio de aceite para taxis en Bogotá</a>.</p>
<p><b>Camionetas, camiones y diésel:</b> manejamos aceites 15W40 y SAE 50 de líneas diésel (Mobil Delvac, Chevron Delo y Ursa, Shell Rimula, Castrol CRB, Terpel Ultrek, Motul Tekma), por cuarto, galón y caneca, y filtros de combustible y trampas de agua. Lee <a href="/blog/aceite-para-camionetas-y-camiones-diesel/">aceite para camionetas y camiones diésel</a>.</p>
<p><b>Flotas y vehículos de empresa:</b> cada placa queda con su historial en la tarjeta de cambio, así sabes cuándo le toca el próximo cambio a cada vehículo. Escríbenos por WhatsApp para coordinar varios vehículos.</p>
<h2>¿Dónde hacer el cambio de aceite en el sur de Bogotá?</h2>
$DONDE},
   faq => [
     ['¿Cuánto vale un cambio de aceite en Multiservicios JRG?', 'Depende del aceite y de cuántos cuartos lleva tu motor. Con nuestro inventario, el aceite para 4 cuartos va desde ' . money($pmin) . '. En el cotizador de la página ves el valor exacto para tu vehículo, con los filtros incluidos si los necesitas.'],
     ['¿Cobran la mano de obra?', 'No, cuando haces el cambio completo: aceite, filtro de aceite y filtro de aire.'],
     ['¿El precio del cambio incluye los filtros?', 'El valor del aceite no incluye filtros. El filtro de aceite empieza en ' . money($fi_min) . ' y el de aire en ' . money($fa_min) . '; si cambias los dos con el aceite, la mano de obra es gratis.'],
     ['¿Cuánto se demora el cambio de aceite?', 'Unos 30 minutos si es solo el aceite y unos 45 minutos con filtros.'],
     ['¿Qué aceite le pongo a mi carro?', 'El que pide el manual o la tapa del aceite del motor (viscosidad y norma). En el cotizador eliges tu marca y modelo y te mostramos los aceites que le sirven.'],
     ['¿Hacen cambio de aceite a camionetas y camiones diésel?', 'Sí. Tenemos aceites 15W40 y SAE 50 para diésel, por cuarto, galón y caneca, y filtros de aceite, aire y combustible. En camionetas y camiones, por cada 6 cambios el séptimo paga la mitad.'],
     ['¿Tienen promoción para taxis?', 'Sí, la misma de los carros: en la tarjeta de cambio, por cada 5 cambios el sexto paga la mitad. También tenemos aceites para taxis a gas natural (GNV).'],
     ['¿Atienden flotas de vehículos?', 'Sí. Cada placa lleva su historial en la tarjeta de cambio. Escríbenos por WhatsApp para coordinar los cambios de varios vehículos.'],
     ['¿Qué es el cambio con máquina de succión?', 'Extraemos el aceite viejo por la bayoneta con una bomba, sin desmontar nada por debajo y sin regueros.'],
     ['¿Cada cuánto debo cambiar el aceite?', 'Mineral o a granel cada 5.000 km (o 3 a 4 meses), semisintético cada 7.000 km (o 7 a 9 meses) y sintético cada 10.000 km (o una vez al año). Si tu carro se controla por fecha, te avisamos por tiempo.'],
     ['¿Necesito cita?', "Puedes llegar en nuestro horario ($HORARIO) o agendar tu cita en la página para asegurar el turno."],
     ['¿Guardan el historial de mis cambios?', 'Sí. Cada cambio queda con tu placa y lo consultas en tu tarjeta de cambio en la página.'] ] },

 { path => '/servicios/cambio-de-aceite-moto/', nombre => 'Cambio de aceite para moto', svc => 'Cambio de aceite para moto',
   title => 'Cambio de aceite para moto en Bogotá: 4T, 2T y precios | Multiservicios JRG',
   meta  => 'Cambio de aceite para moto 4T y 2T en Bogotá (Hacienda Los Molinos): Motul, Mobil, Castrol, Liqui Moly y más. Aceites para moto desde ' . money($moto_min) . ' el cuarto.',
   h1 => 'Cambio de aceite para moto en Bogotá', lead => 'Aceite para moto de 4 tiempos y 2 tiempos, con la viscosidad que pide tu moto y registro del cambio con tu placa.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de aceite de mi moto.',
   body => qq{<h2>Aceite de moto, no de carro</h2><p>Las motos con embrague en baño de aceite necesitan aceite para moto (norma JASO MA). El de carro puede hacer patinar el embrague. Por eso manejamos aceites 4T específicos para moto y aceites 2T para motores de dos tiempos.</p>
<h2>¿Cuánto vale?</h2><p>Los aceites para moto empiezan en } . money($moto_min) . qq{ el cuarto. Mira marcas, viscosidades y precios en <a href="/productos/aceites-moto/">aceites para moto</a> o cotiza con el modelo de tu moto en el <a href="/cotizar/">cotizador</a>.</p>
<h2>¿Qué aceite le pongo a mi moto?</h2><p>La viscosidad y la norma las indica el manual. Las más comunes son <b>20W50</b>, en motos de trabajo y de baja y media cilindrada, y <b>10W40</b> o <b>10W30</b>, en motos más modernas y scooter. Si tu moto es de cambios, busca en el envase la norma <b>JASO MA o MA2</b>; las scooter automáticas pueden pedir <b>JASO MB</b>. Tenemos Motul, Castrol, Yamalube, Honda, Mobil, Liqui Moly, Shell, Repsol y Terpel, en cuarto y algunos en medio cuarto.</p>
<h2>¿Cada cuánto?</h2><p>Sigue lo que indica el manual de tu moto. Como referencia usamos las mismas reglas del taller: mineral cada 5.000 km, semisintético cada 7.000 km y sintético cada 10.000 km, o por tiempo si la moto rueda poco. Si haces domicilios o mensajería, ese kilometraje se cumple en pocas semanas: revisa el nivel cada semana y no dejes pasar el cambio. Lee la guía <a href="/blog/aceite-para-moto-4t-y-2t/">aceite para moto 4T y 2T</a>.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Puedo usar aceite de carro en mi moto?', 'No es recomendable en motos con embrague en baño de aceite: necesitan aceite para moto (JASO MA) para que el embrague no patine.'],
            ['¿Cuánto vale el aceite para moto?', 'Desde ' . money($moto_min) . ' el cuarto, según la marca y la viscosidad.'],
            ['¿Qué aceite le pongo a mi moto?', 'El que pide el manual: viscosidad (20W50, 10W40, 10W30…) y norma JASO. Si no lo tienes, escríbenos por WhatsApp con la marca, el modelo y el cilindraje y te decimos cuál le sirve.'],
            ['¿Es mejor 20W50 o 10W40 para la moto?', 'Ninguno es mejor para todas: el 20W50 es más grueso y lo piden muchas motos de trabajo y de motor enfriado por aire; el 10W40 es más delgado en frío y lo piden motos más modernas. Ponle el que indica el manual.'],
            ['¿Qué aceite usa una scooter?', 'Depende del modelo: muchas piden 10W30 o 10W40, y algunas automáticas, norma JASO MB en lugar de MA. Revisa el manual o la tapa del aceite.'],
            ['¿Cada cuánto cambio el aceite si hago domicilios?', 'Por kilometraje, igual que cualquier moto (mineral 5.000 km, semisintético 7.000, sintético 10.000, o lo que diga el manual). Como recorres mucho, llega rápido: revisa el nivel cada semana.'] ] },

 { path => '/servicios/cambio-de-pastillas-de-frenos/', nombre => 'Cambio de pastillas de frenos', svc => 'Cambio de pastillas de frenos',
   title => 'Cambio de pastillas de frenos en Bogotá | Multiservicios JRG',
   meta  => 'Cambio de pastillas de frenos en Bogotá (Hacienda Los Molinos): revisamos discos y líquido de frenos. Pastillas desde ' . money($pas_min) . '. Agenda tu cita.',
   h1 => 'Cambio de pastillas de frenos en Bogotá', lead => 'Cambiamos las pastillas de tu carro y revisamos discos y líquido de frenos para que frenes seguro.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de pastillas de frenos.',
   body => qq{<h2>¿Cuándo cambiar las pastillas?</h2><p>Si oyes chirridos al frenar, sientes el pedal más largo o el carro tarda más en detenerse, es momento de revisarlas. En cada cambio de aceite te podemos decir cómo van.</p>
<h2>Precios</h2><p>Tenemos pastillas para los carros más comunes desde } . money($pas_min) . qq{ (cerámicas y de marcas como Ecobrex y Xtender). Míralas en <a href="/productos/frenos/">frenos</a>. El valor de la instalación te lo confirmamos por WhatsApp o al revisar el vehículo.</p>
<h2>Líquido de frenos</h2><p>El líquido de frenos absorbe humedad con el tiempo y pierde eficacia. Lo cambiamos con ATE DOT 4 (} . money($PS{'fr-ate'}) . ') o Cofre DOT 4 (' . money($PS{'fr-cofre'}) . qq{), litro incluido: <a href="/servicios/cambio-de-liquido-de-frenos/">cambio de líquido de frenos</a>.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cuánto valen las pastillas de freno?', 'Desde ' . money($pas_min) . ' según el vehículo y la marca. La instalación te la confirmamos al revisar el carro.'],
            ['¿Revisan también los discos?', 'Sí. Al cambiar las pastillas revisamos discos y líquido de frenos.'] ] },

 { path => '/servicios/engrase-general/', nombre => 'Engrase general', svc => 'Engrase general',
   title => 'Engrase general de suspensión y dirección en Bogotá | Multiservicios JRG',
   meta  => 'Engrase general en Bogotá (Hacienda Los Molinos): suspensión, dirección y chasis sin ruidos. Agenda tu cita o escríbenos por WhatsApp.',
   h1 => 'Engrase general en Bogotá', lead => 'Engrasamos los puntos de suspensión, dirección y chasis que lo necesitan, para que tu vehículo ande sin ruidos y sus piezas duren más.',
   wa => 'Hola Multiservicios JRG, quiero cotizar un engrase general.',
   body => qq{<h2>¿Para qué sirve el engrase?</h2><p>Las rótulas, terminales y crucetas trabajan con grasa. Cuando se seca, aparecen ruidos y desgaste. El engrase general es clave en camionetas, camiones y vehículos que andan por vías destapadas.</p>
<h2>Grasas que usamos</h2><p>Manejamos grasas de litio y multipropósito; míralas en <a href="/productos/grasas/">grasas</a>. Te confirmamos el valor del servicio según tu vehículo por WhatsApp.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cada cuánto hacer engrase general?', 'Depende del uso: en vehículos de carga o que andan por vías destapadas conviene en cada cambio de aceite. Te recomendamos según tu caso.'] ] },

 { path => '/servicios/cambio-de-filtros/', nombre => 'Cambio de filtros', svc => 'Cambio de filtros',
   title => 'Cambio de filtros de aceite, aire y combustible en Bogotá | Multiservicios JRG',
   meta  => 'Filtros de aceite, aire y combustible Premium, Franig, Partmo, Elemfil, Filtraire y OEM, con equivalencias. Filtro de aceite desde ' . money($fi_min) . '. Bogotá.',
   h1 => 'Cambio de filtros en Bogotá', lead => 'Filtros de aceite, aire, combustible y cabina para tu vehículo, con la referencia exacta y sus equivalencias de otras marcas.',
   wa => 'Hola Multiservicios JRG, quiero cotizar filtros para mi vehículo.',
   body => qq{<h2>Los filtros que manejamos</h2><ul><li><a href="/productos/filtros-aceite/">Filtros de aceite</a>: desde } . money($fi_min) . qq{.</li><li><a href="/productos/filtros-aire/">Filtros de aire</a>: desde } . money($fa_min) . qq{.</li><li><a href="/productos/filtros-combustible/">Filtros de combustible</a> y <a href="/productos/filtros-agua/">filtros de agua</a>.</li></ul>
<p>Trabajamos con Premium, Franig, Partmo, Elemfil, Filtraire y OEM. Si traes la referencia de otra marca (Baldwin, Fleetguard, Wix, Mann, Donaldson…), búscala en la <a href="/productos/">tienda</a> y te mostramos el filtro equivalente que tenemos.</p>
<h2>¿Por qué cambiar el filtro con el aceite?</h2><p>Un filtro viejo ensucia el aceite nuevo. Por eso en el cotizador puedes agregar los filtros a tu cambio, y con el cambio completo (aceite, filtro de aceite y filtro de aire) la mano de obra es gratis.</p>
<p>Un filtro de aire tapado hace que el motor respire peor, pierda fuerza y gaste más combustible. Si el carro se ahoga o tironea al acelerar, el filtro de combustible puede estar tapado.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Tienen el equivalente del filtro que traigo?', 'Seguramente sí: escribe la referencia (por ejemplo de Baldwin, Fleetguard o Wix) en el buscador de la tienda y te mostramos el filtro equivalente que manejamos.'],
            ['¿Cuánto vale un filtro de aceite?', 'Desde ' . money($fi_min) . ', según el vehículo y la marca.'] ] },

 { path => '/servicios/cambio-de-liquido-de-frenos/', nombre => 'Cambio de líquido de frenos', svc => 'Cambio de líquido de frenos',
   title => 'Cambio de líquido de frenos en Bogotá | Multiservicios JRG',
   meta  => 'Cambio de líquido de frenos DOT 4 en Bogotá: ATE ' . money($PS{'fr-ate'}) . ' o Cofre ' . money($PS{'fr-cofre'}) . ', litro incluido. Hacienda Los Molinos.',
   h1 => 'Cambio de líquido de frenos en Bogotá', lead => 'Cambiamos el líquido de frenos con DOT 4 de la marca que elijas, con el litro incluido en el precio.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de líquido de frenos.',
   body => qq{<h2>Precios</h2><table class="sv-tabla"><thead><tr><th>Líquido</th><th>Valor del cambio</th></tr></thead><tbody><tr><td>ATE SL DOT 4 (alemán)</td><td>} . money($PS{'fr-ate'}) . '</td></tr><tr><td>Cofre DOT 4</td><td>' . money($PS{'fr-cofre'}) . qq{</td></tr></tbody></table>
<p>Precios con el litro incluido. Cotízalo y agéndalo en <a href="/liquidos/">cambio de líquidos</a>.</p>
<h2>¿Por qué cambiarlo?</h2><p>El líquido de frenos absorbe humedad con el tiempo: hierve a menor temperatura y frena peor cuando más lo necesitas. Si el pedal se siente esponjoso, revísalo.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cuánto vale el cambio de líquido de frenos?', 'Con ATE DOT 4, ' . money($PS{'fr-ate'}) . '; con Cofre DOT 4, ' . money($PS{'fr-cofre'}) . '. El litro está incluido.'] ] },

 { path => '/servicios/cambio-de-valvulina/', nombre => 'Cambio de valvulina', svc => 'Cambio de valvulina',
   title => 'Cambio de valvulina de caja y diferencial en Bogotá | Multiservicios JRG',
   meta  => 'Cambio de valvulina de caja y diferencial en Bogotá: cotiza por vehículo con la marca que elijas. Mano de obra ' . money($PS{mano_obra_valvulina}) . '. Hacienda Los Molinos.',
   h1 => 'Cambio de valvulina en Bogotá', lead => 'Cambiamos la valvulina de caja y diferencial con la cantidad que lleva tu vehículo y la marca que prefieras.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de valvulina.',
   body => qq{<h2>¿Cuánto vale?</h2><p>Depende de los litros que lleva tu caja y de la valvulina que elijas. La mano de obra es de } . money($PS{mano_obra_valvulina}) . qq{ y se suma al valor de la valvulina. Cotízalo con tu vehículo en <a href="/liquidos/">cambio de líquidos</a> y mira las marcas en <a href="/productos/valvulinas-hidraulicos/">valvulinas e hidráulicos</a>.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cuánto cobran de mano de obra por cambiar la valvulina?', money($PS{mano_obra_valvulina}) . ', más el valor de la valvulina según los litros que lleva tu vehículo.'] ] },

 { path => '/servicios/cambio-de-refrigerante/', nombre => 'Cambio de refrigerante', svc => 'Cambio de refrigerante',
   title => 'Cambio de refrigerante con máquina de succión en Bogotá | Multiservicios JRG',
   meta  => 'Cambio de refrigerante en Bogotá con aditivo limpiador Liqui Moly y máquina de succión: de ' . money($PS{'rf-fl'}) . ' a ' . money($PS{'rf-lm'}) . ' según la marca.',
   h1 => 'Cambio de refrigerante en Bogotá', lead => 'Cambiamos el refrigerante con máquina de succión y aditivo limpiador Liqui Moly incluido, con la marca que elijas.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de refrigerante.',
   body => qq{<h2>Precios por marca</h2><table class="sv-tabla"><thead><tr><th>Refrigerante</th><th>Valor del cambio</th></tr></thead><tbody>}
     . join('', map { '<tr><td>' . $_->[0] . '</td><td>' . money($PS{$_->[1]}) . '</td></tr>' } (['Full Line','rf-fl'],['Mobil o Terpel','rf-mo'],['Simoniz','rf-si'],['Lubristone','rf-lu'],['ACDelco','rf-ac'],['Liqui Moly','rf-lm']))
     . qq{</tbody></table><p>Cada precio incluye el aditivo limpiador Liqui Moly y la máquina de succión. Cotízalo en <a href="/liquidos/">cambio de líquidos</a>.</p>
<h2>Cuidado al mezclar refrigerantes</h2><p>Los de distinta química pueden formar gel y tapar el sistema. Pregúntanos cuál lleva tu carro antes de completar. Y nunca abras el radiador caliente: el refrigerante sale a presión.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cuánto vale el cambio de refrigerante?', 'De ' . money($PS{'rf-fl'}) . ' a ' . money($PS{'rf-lm'}) . ' según la marca, con aditivo limpiador Liqui Moly y máquina de succión incluidos.'] ] },

 { path => '/servicios/cambio-de-hidraulico/', nombre => 'Cambio de líquido hidráulico', svc => 'Cambio de líquido hidráulico',
   title => 'Cambio de líquido hidráulico de dirección en Bogotá | Multiservicios JRG',
   meta  => 'Cambio de líquido hidráulico de dirección en Bogotá: económico ' . money($PS{'hi-bas'}) . ' o ACDelco ATF 3 ' . money($PS{'hi-ac'}) . ', con lavado repetitivo.',
   h1 => 'Cambio de líquido hidráulico en Bogotá', lead => 'Cambiamos el líquido de la dirección hidráulica con lavado repetitivo, para sacar el líquido viejo por completo.',
   wa => 'Hola Multiservicios JRG, quiero cotizar el cambio de líquido hidráulico.',
   body => qq{<h2>Precios</h2><table class="sv-tabla"><thead><tr><th>Líquido</th><th>Valor del cambio</th></tr></thead><tbody><tr><td>Hidráulico económico</td><td>} . money($PS{'hi-bas'}) . '</td></tr><tr><td>ACDelco ATF 3</td><td>' . money($PS{'hi-ac'}) . qq{</td></tr></tbody></table>
<p>Cotízalo y agéndalo en <a href="/liquidos/">cambio de líquidos</a>.</p>
<h2>Dónde estamos</h2>$DONDE},
   faq => [ ['¿Cuánto vale el cambio de hidráulico?', 'El económico, ' . money($PS{'hi-bas'}) . '; con ACDelco ATF 3, ' . money($PS{'hi-ac'}) . '.'] ] },
);

# ---- hub de servicios y consejos ----
my @hubitems = map { [$_->{path}, $_->{nombre}, $_->{lead}] } @SV;
splice @hubitems, 2, 0, ['/liquidos/', 'Cambio de líquidos', 'Frenos, valvulina, refrigerante e hidráulico: cotiza cada uno por marca y vehículo.'];
push @SV, { path => '/servicios/', nombre => 'Servicios', title => 'Servicios de mantenimiento automotriz en Bogotá | Multiservicios JRG',
  meta => 'Cambio de aceite, filtros, frenos, engrase, valvulina, refrigerante e hidráulico en el barrio Hacienda Los Molinos, sur de Bogotá. Precios y citas en línea.',
  h1 => 'Servicios de mantenimiento en Bogotá', lead => 'Todo lo que le hacemos a tu carro, camioneta, camión o moto en Multiservicios JRG, con precios y citas en línea.',
  wa => 'Hola Multiservicios JRG, quiero información de sus servicios.',
  body => '<div class="sv-cards">' . join('', map { '<a class="sv-card" href="' . $_->[0] . '"><h2>' . esc($_->[1]) . '</h2><p>' . esc($_->[2]) . '</p><span>Ver más ›</span></a>' } @hubitems) . "</div>\n<h2>Dónde estamos</h2>$DONDE", faq => [] };

my %GRUPO = ('Cambio de aceite' => qr/aceite|cuarto|«W»|sintético|semisint|mineral|varilla|historial|filtro tiene/i, 'Filtros' => qr/filtro/i,
  'Temperatura y refrigerante' => qr/radiador|temperatura|refrigerante/i, 'Motor y manejo' => qr/motor|turbo|check|correa/i, 'Batería, llantas y motos' => qr/bater|llanta|moto/i);
my @GORD = ('Cambio de aceite', 'Filtros', 'Temperatura y refrigerante', 'Motor y manejo', 'Batería, llantas y motos');
my (%porg, @faqc);
for my $t (@T) { my $txt = "$t->[0] $t->[1]"; my $g = 'Motor y manejo';
  for my $k ('Filtros', 'Temperatura y refrigerante', 'Batería, llantas y motos', 'Cambio de aceite', 'Motor y manejo') { if ($txt =~ $GRUPO{$k}) { $g = $k; last } }
  push @{ $porg{$g} }, $t; push @faqc, [$t->[0], $t->[1]] if $t->[0] =~ /^¿/ }
my $cbody = join('', map { my $g = $_; $porg{$g} ? '<h2 id="' . slug($g) . '">' . esc($g) . '</h2><div class="sv-tips">' . join('', map { '<div class="tip"><h3>' . esc($_->[0]) . '</h3><p>' . esc($_->[1]) . '</p></div>' } @{ $porg{$g} }) . '</div>' : '' } @GORD);
push @SV, { path => '/consejos/', nombre => 'Consejos', title => 'Consejos para cuidar tu carro y tu moto | Multiservicios JRG',
  meta => 'Cada cuánto cambiar el aceite, mineral o sintético, filtros, temperatura, batería y llantas: ' . scalar(@T) . ' consejos prácticos de Bolt y el taller Multiservicios JRG.',
  h1 => 'Consejos para cuidar tu vehículo', lead => scalar(@T) . ' consejos prácticos del taller (y de Bolt, nuestra mascota) para que el motor dure más y gastes menos.',
  wa => 'Hola Multiservicios JRG, tengo una pregunta sobre mi vehículo.', img => '/img/bolt.webp',
  body => '<p class="sv-indice">' . join(' · ', map { '<a href="#' . slug($_) . '">' . esc($_) . '</a>' } grep { $porg{$_} } @GORD) . "</p>$cbody", faq => \@faqc };

# ---- BLOG (3-dic-2026): artículos en tools/blog.pl, imágenes en img/blog/ (tools/blog-imagenes.py) ----
my @BL;   # tools/blog.pl, blog2.pl, blog3.pl… (en ese orden; el primero es el destacado del índice)
for my $bf (sort { ($a =~ /(\d+)/ ? $1 : 1) <=> ($b =~ /(\d+)/ ? $1 : 1) } glob("$FindBin::Bin/blog*.pl")) {
  my $r = do $bf; die "no pude leer $bf: " . ($@ || $!) unless ref $r eq 'ARRAY'; push @BL, @$r }
my %MON = (%PS, fi_min => $fi_min, fa_min => $fa_min, moto_min => $moto_min, pmin => $pmin);
# tamaño real de un .webp (las ilustraciones del blog no son todas 1200x896; p. ej. la de «señales» es un banner ancho)
sub webp_dim { my $f = shift; open my $fh, '<:raw', $f or die "no pude abrir $f"; read $fh, my $b, 40; close $fh;
  my $t = substr($b, 12, 4);
  if ($t eq 'VP8 ') { my ($w, $h) = unpack('v v', substr($b, 26, 4)); return ($w & 0x3fff, $h & 0x3fff) }
  if ($t eq 'VP8L') { my $v = unpack('V', substr($b, 21, 4)); return (($v & 0x3fff) + 1, (($v >> 14) & 0x3fff) + 1) }
  if ($t eq 'VP8X') { my @x = unpack('C6', substr($b, 24, 6)); return (1 + $x[0] + ($x[1] << 8) + ($x[2] << 16), 1 + $x[3] + ($x[4] << 8) + ($x[5] << 16)) }
  die "formato webp desconocido en $f" }
my $BLIMGV = '20261204';   # súbelo si cambian las imágenes del blog (el navegador las guarda 7 días)
my %BLS; for my $a (@BL) { die "artículo repetido $a->{slug}" if $BLS{$a->{slug}}++; # imagen: foto de Bolt (img/blog/<slug>.webp 1200x896 + <slug>-600.webp para tarjetas) o, si no hay, la ilustración SVG de tools/blog-imagenes.py
  if (-f "$ROOT/img/blog/$a->{slug}.webp") { my ($w, $h) = webp_dim("$ROOT/img/blog/$a->{slug}.webp"); @$a{qw(hero card w h ch)} = ("/img/blog/$a->{slug}.webp?v=$BLIMGV", "/img/blog/$a->{slug}-600.webp?v=$BLIMGV", $w, $h, 448) }
  elsif (-f "$ROOT/img/blog/$a->{slug}.svg") { @$a{qw(hero card w h ch)} = ("/img/blog/$a->{slug}.svg", "/img/blog/$a->{slug}.svg", 1200, 630, 630) }
  else { die "falta la imagen de img/blog/$a->{slug} (.webp o .svg)" } }
my %MESES = (1=>'enero',2=>'febrero',3=>'marzo',4=>'abril',5=>'mayo',6=>'junio',7=>'julio',8=>'agosto',9=>'septiembre',10=>'octubre',11=>'noviembre',12=>'diciembre');
my $fecha_txt = sub { my ($y, $m, $d) = split /-/, shift; ($d + 0) . " de $MESES{$m + 0} de $y" };
my $bl_money = sub { my $h = shift; $h =~ s/\{\{money:([\w-]+)\}\}/exists $MON{$1} ? money($MON{$1}) : die "precio desconocido en el blog: $1\n"/ge; $h };
for my $a (@BL) {
  my $h = $bl_money->($a->{body});
  $h =~ s{<bolt>(.*?)</bolt>}{<aside class="bl-bolt"><img src="/img/bolt.webp" alt="Bolt, la mascota de Multiservicios JRG" width="96" height="105" loading="lazy"><div><b>Bolt dice</b><p>$1</p></div></aside>}gs;
  $h =~ s{<dato t="([^"]*)">(.*?)</dato>}{<div class="bl-dato"><b>$1</b><p>$2</p></div>}gs;
  my (@toc, %ids);
  $h =~ s{<h2>(.*?)</h2>}{ my $t = $1; (my $p = $t) =~ s/<[^>]+>//g; my $id = slug($p); $id = substr($id, 0, 60); $id =~ s/-$//; $id .= '-' . (++$ids{$id}) if $ids{$id}++; push @toc, [$id, $p]; qq{<h2 id="$id">$t</h2>} }ge;
  $a->{html} = $h; $a->{toc} = \@toc;
  $a->{faq} = [ map { [$_->[0], $bl_money->($_->[1])] } @{ $a->{faq} || [] } ];
  (my $txt = $h) =~ s/<[^>]+>/ /g; my $n = () = $txt =~ /\S+/g; $a->{min} = $n / 200 < 3 ? 3 : int($n / 200 + 0.5); $a->{palabras} = $n;
  $a->{url} = "/blog/$a->{slug}/";
}
my $bl_card = sub { my ($a, $cls) = @_; '<a class="bl-card2' . ($cls ? " $cls" : '') . '" href="' . $a->{url} . '" data-cat="' . slug($a->{cat}) . '"><img src="' . $a->{card} . '" width="' . ($a->{ch} == 448 ? 600 : 1200) . '" height="' . $a->{ch} . '" loading="lazy" alt=""><span class="bl-c">' . esc($a->{cat}) . '</span><h3>' . esc($a->{h1}) . '</h3><p>' . esc($a->{lead}) . '</p><b>Leer · ' . $a->{min} . ' min ›</b></a>' };

# ---- generar ----
my @SVURL;
for my $s (@SV) {
  my $url = $DOMAIN . $s->{path};
  my @migas = ({ n => 'Inicio', u => '/' });
  push @migas, { n => 'Servicios', u => '/servicios/' } if $s->{path} =~ m{^/servicios/.+};
  push @migas, { n => $s->{nombre}, u => $s->{path} };
  my @graph = ({ '@type' => 'BreadcrumbList', itemListElement => [ map { { '@type' => 'ListItem', position => $_ + 1, name => $migas[$_]{n}, item => $DOMAIN . $migas[$_]{u} } } 0 .. $#migas ] });
  push @graph, { '@type' => 'Service', name => $s->{svc}, serviceType => $s->{svc}, url => $url, description => $s->{meta}, areaServed => { '@type' => 'City', name => 'Bogotá' },
    provider => { '@type' => ['AutoRepair', 'Store'], '@id' => "$DOMAIN/#negocio", name => 'Multiservicios JRG', telephone => '+573181212695',
      address => { '@type' => 'PostalAddress', streetAddress => 'Carrera 5L 49D-08 Sur, Hacienda Los Molinos', addressLocality => 'Bogotá', addressCountry => 'CO' } } } if $s->{svc};
  push @graph, { '@type' => 'FAQPage', mainEntity => [ map { { '@type' => 'Question', name => $_->[0], acceptedAnswer => { '@type' => 'Answer', text => $_->[1] } } } @{ $s->{faq} } ] } if @{ $s->{faq} };
  my $ld = $ld_enc->({ '@context' => 'https://schema.org', '@graph' => \@graph });
  my $bc = join('<span>›</span>', map { $_ == $#migas ? '<b>' . esc($migas[$_]{n}) . '</b>' : '<a href="' . $migas[$_]{u} . '">' . esc($migas[$_]{n}) . '</a>' } 0 .. $#migas);
  my $faqH = @{ $s->{faq} } ? '<section class="wrap sv-faq pp-faq"><h2>Preguntas frecuentes</h2>' . join('', map { '<details><summary>' . esc($_->[0]) . '</summary><p>' . esc($_->[1]) . '</p></details>' } @{ $s->{faq} }) . '</section>' : '';
  my $otros = join('', map { '<a href="' . $_->{path} . '">' . esc($_->{nombre}) . '</a>' } grep { $_->{path} ne $s->{path} && $_->{svc} } @SV);
  my @blr = $s->{path} eq '/consejos/' || $s->{path} eq '/servicios/' ? @BL[0 .. 5] : grep { my $a = $_; grep { $_ eq $s->{path} } @{ $a->{rel} } } @BL;
  my $delblog = @blr ? '<section class="wrap bl-rel"><h2>Del blog</h2><div class="bl-cards">' . join('', map { $bl_card->($_) } @blr[0 .. ($#blr < 2 ? $#blr : 2)]) . '</div><p><a class="btn blue" href="/blog/">Ver todos los artículos</a></p></section>' : '';
  my $html = qq{<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>} . esc($s->{title}) . qq{</title><meta name="description" content="} . esc($s->{meta}) . qq{"><link rel="canonical" href="$url"><meta name="theme-color" content="#0A2A66">$FAVICON
<meta name="robots" content="index,follow,max-image-preview:large"><meta property="og:type" content="website"><meta property="og:locale" content="es_CO"><meta property="og:site_name" content="Multiservicios JRG"><meta property="og:title" content="} . esc($s->{title}) . qq{"><meta property="og:description" content="} . esc($s->{meta}) . qq{"><meta property="og:url" content="$url"><meta property="og:image" content="$DOMAIN/img/tienda/og-multiservicios-jrg.jpg"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630"><meta name="twitter:card" content="summary_large_image">
<script type="application/ld+json">$ld</script>
<link rel="stylesheet" href="/css/styles.css?v=$CSSV"></head><body class="pp-body"><a class="skip" href="#main">Saltar al contenido</a>
$HEADS
<main id="main" tabindex="-1">
<nav class="pp-bc wrap" aria-label="Estás en">$bc</nav>
<section class="wrap sv-hero"><div><h1>} . esc($s->{h1}) . '</h1><p class="lead">' . esc($s->{lead}) . '</p>' . $CTA->($s->{wa}) . '</div>'
  . ($s->{img} ? '<img src="' . $s->{img} . '" alt="Bolt, la mascota de Multiservicios JRG, en el taller" width="320" height="350" loading="lazy">' : '') . qq{</section>
<section class="wrap sv-body">$s->{body}</section>
$faqH
$delblog
<section class="wrap sv-otros"><h2>Otros servicios</h2><nav class="sv-links"><a href="/servicios/">Todos los servicios</a>$otros<a href="/consejos/">Consejos</a><a href="/blog/">Blog</a><a href="/productos/">Tienda</a></nav></section>
</main>
$FOOT
<script src="/js/horario.js?v=$VER" defer></script>
<script>document.querySelector('a.skip').addEventListener('click',function(e){e.preventDefault();var m=document.getElementById('main');m.focus();m.scrollIntoView()});</script>
</body></html>
};
  my $dir = $ROOT . $s->{path}; make_path($dir); wr("$dir/index.html", $html);
  push @SVURL, $s->{path};
}
print "páginas de servicios y consejos: ", scalar(@SV), "\n";

# ---- páginas del BLOG: /blog/ y /blog/<slug>/ ----
my $ORG = { '@type' => 'Organization', '@id' => "$DOMAIN/#negocio", name => 'Multiservicios JRG', url => "$DOMAIN/", logo => { '@type' => 'ImageObject', url => "$DOMAIN/img/tienda/logomultijrg.webp" } };
my $bl_page = sub { my (%o) = @_;
  my $url = $DOMAIN . $o{path};
  my $bc = join('<span>›</span>', map { $_ == $#{ $o{migas} } ? '<b>' . esc($o{migas}[$_]{n}) . '</b>' : '<a href="' . $o{migas}[$_]{u} . '">' . esc($o{migas}[$_]{n}) . '</a>' } 0 .. $#{ $o{migas} });
  my $ld = $ld_enc->({ '@context' => 'https://schema.org', '@graph' => [
    { '@type' => 'BreadcrumbList', itemListElement => [ map { { '@type' => 'ListItem', position => $_ + 1, name => $o{migas}[$_]{n}, item => $DOMAIN . $o{migas}[$_]{u} } } 0 .. $#{ $o{migas} } ] }, @{ $o{graph} } ] });
  my $html = qq{<!DOCTYPE html>
<html lang="es-CO"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>} . esc($o{title}) . qq{</title><meta name="description" content="} . esc($o{meta}) . qq{"><link rel="canonical" href="$url"><meta name="theme-color" content="#0A2A66">$FAVICON
<meta name="robots" content="index,follow,max-image-preview:large">} . ($o{kw} ? '<meta name="keywords" content="' . esc($o{kw}) . '">' : '') . qq{<meta property="og:type" content="$o{ogtype}"><meta property="og:locale" content="es_CO"><meta property="og:site_name" content="Multiservicios JRG"><meta property="og:title" content="} . esc($o{title}) . qq{"><meta property="og:description" content="} . esc($o{meta}) . qq{"><meta property="og:url" content="$url"><meta property="og:image" content="$o{img}"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="$o{imgh}"><meta name="twitter:card" content="summary_large_image">$o{extra}
<link rel="alternate" type="application/rss+xml" title="Blog de Multiservicios JRG" href="/blog/rss.xml">
<script type="application/ld+json">$ld</script>
<link rel="stylesheet" href="/css/styles.css?v=$CSSV"></head><body class="pp-body bl-page"><a class="skip" href="#main">Saltar al contenido</a>
$HEADS
<main id="main" tabindex="-1">
<nav class="pp-bc wrap" aria-label="Estás en">$bc</nav>
$o{main}
</main>
$FOOT
<script src="/js/horario.js?v=$VER" defer></script>
<script>document.querySelector('a.skip').addEventListener('click',function(e){e.preventDefault();var m=document.getElementById('main');m.focus();m.scrollIntoView()});
document.querySelectorAll('.bl-copiar').forEach(function(b){b.addEventListener('click',function(){var u=location.href.split('#')[0];(navigator.clipboard?navigator.clipboard.writeText(u):Promise.reject()).then(function(){b.textContent='¡Enlace copiado!'},function(){prompt('Copia el enlace:',u)})})});
document.querySelectorAll('.bl-filtros button').forEach(function(b){b.addEventListener('click',function(){var c=b.dataset.c;document.querySelectorAll('.bl-filtros button').forEach(function(x){x.classList.toggle('on',x===b)});document.querySelectorAll('.bl-lista .bl-card2').forEach(function(k){k.hidden=c&&k.dataset.cat!==c})})});</script>
</body></html>
};
  my $dir = $ROOT . $o{path}; make_path($dir); wr("$dir/index.html", $html);
};
my @BLURL;
for my $i (0 .. $#BL) {
  my $a = $BL[$i];
  my @rel = grep { $_ != $a } ((grep { $_->{cat} eq $a->{cat} } @BL), @BL[$i + 1 .. $#BL], @BL[0 .. $i]);
  my %vis; @rel = grep { !$vis{$_->{slug}}++ } @rel; @rel = @rel[0 .. 2];
  my $img = "$DOMAIN/img/blog/$a->{slug}.jpg";
  my $wa = esc($WAURL->($a->{wa} || 'Hola Multiservicios JRG, leí el blog y tengo una pregunta.'));
  my $share = urlenc("$DOMAIN$a->{url}");
  my %RELN = ('/cambio-de-aceite-bogota/' => 'Cambio de aceite en Bogotá', '/cotizar/' => 'Cotizar mi cambio', '/registro/' => 'Mi tarjeta de cambio', '/contacto/' => 'Agendar cita', '/liquidos/' => 'Cambio de líquidos', '/consejos/' => 'Consejos de Bolt');
  my $relsv = join('', map { my $p = $_; my ($s) = grep { $_->{path} eq $p } @SV; my $n = $s ? $s->{nombre} : $RELN{$p}; if (!$n && $p =~ m{^/productos/([^/]+)/$}) { my ($k) = grep { $CATF{$_} eq $1 } keys %CATF; $n = $k ? $CATN{$k} : undef }
    $n ? '<a href="' . $p . '">' . esc($n) . '</a>' : () } @{ $a->{rel} });
  my $faqH = @{ $a->{faq} } ? '<section class="bl-faq pp-faq"><h2 id="preguntas-frecuentes">Preguntas frecuentes</h2>' . join('', map { '<details><summary>' . esc($_->[0]) . '</summary><p>' . esc($_->[1]) . '</p></details>' } @{ $a->{faq} }) . '</section>' : '';
  my $toc = '<nav class="bl-toc" aria-label="En este artículo"><b>En este artículo</b><ol>' . join('', map { '<li><a href="#' . $_->[0] . '">' . esc($_->[1]) . '</a></li>' } @{ $a->{toc} }) . ($faqH ? '<li><a href="#preguntas-frecuentes">Preguntas frecuentes</a></li>' : '') . '</ol></nav>';
  my $main = qq{<article class="wrap bl-art">
<header class="bl-head"><a class="bl-cat" href="/blog/#} . slug($a->{cat}) . '">' . esc($a->{cat}) . '</a><h1>' . esc($a->{h1}) . '</h1><p class="lead">' . esc($a->{lead}) . qq{</p>
<div class="bl-meta"><img src="/img/bolt.webp" width="44" height="48" alt=""><span>Por el equipo de <b>Multiservicios JRG</b> (con Bolt, Caray y Lisa)<br><time datetime="$a->{fecha}">} . $fecha_txt->($a->{fecha}) . "</time> · $a->{min} min de lectura</span></div></header>
<figure class=\"bl-hero\"><img src=\"$a->{hero}\" width=\"$a->{w}\" height=\"$a->{h}\" alt=\"Las mascotas del taller Multiservicios JRG (Bolt, Caray y Lisa): " . esc($a->{h1}) . qq{" fetchpriority="high"></figure>
<div class="bl-layout"><div class="bl-body">
$toc
$a->{html}
$faqH
<div class="bl-share"><b>¿Te sirvió? Compártelo:</b><a class="wa" href="https://wa.me/?text=} . urlenc($a->{h1} . ' ') . $share . qq{" target="_blank" rel="noopener">WhatsApp</a><a class="fb" href="https://www.facebook.com/sharer/sharer.php?u=$share" target="_blank" rel="noopener">Facebook</a><a class="x" href="https://twitter.com/intent/tweet?url=$share&amp;text=} . urlenc($a->{h1}) . qq{" target="_blank" rel="noopener">X</a><button type="button" class="bl-copiar">Copiar enlace</button></div>
</div>
<aside class="bl-side"><div class="bl-sidecard"><img src="/img/bolt.webp" width="120" height="131" alt="Bolt, la mascota de Multiservicios JRG" loading="lazy"><b>¿Te toca el cambio?</b><p>Cotiza en línea con tu marca y modelo, o escríbenos. Estamos en Hacienda Los Molinos, sur de Bogotá.</p><a class="btn red" href="/cotizar/">Cotizar mi cambio</a><a class="btn wa" href="$wa" target="_blank" rel="noopener">WhatsApp</a></div>
} . ($relsv ? '<div class="bl-sidecard bl-sidelinks"><b>Te puede servir</b>' . $relsv . '</div>' : '') . qq{</aside></div>
</article>
<section class="wrap bl-banda"><div><h2>Haz tu cambio de aceite en el sur de Bogotá</h2>$DONDE</div>} . $CTA->($a->{wa} || 'Hola Multiservicios JRG, quiero cotizar un cambio de aceite.') . qq{</section>
<section class="wrap bl-rel"><h2>Sigue leyendo</h2><div class="bl-cards">} . join('', map { $bl_card->($_) } @rel) . qq{</div><p><a class="btn blue" href="/blog/">Ver todos los artículos</a></p></section>};
  my @graph = ({ '@type' => 'BlogPosting', '@id' => "$DOMAIN$a->{url}#articulo", headline => $a->{h1}, name => $a->{title}, description => $a->{meta}, image => [$img, "$DOMAIN$a->{hero}"],
    datePublished => $a->{fecha}, dateModified => $HOY, inLanguage => 'es-CO', articleSection => $a->{cat}, keywords => $a->{kw}, wordCount => $a->{palabras},
    author => $ORG, publisher => $ORG, mainEntityOfPage => "$DOMAIN$a->{url}", isPartOf => { '@type' => 'Blog', '@id' => "$DOMAIN/blog/#blog" }, about => { '@type' => 'Thing', name => 'Mantenimiento automotriz' } });
  push @graph, { '@type' => 'FAQPage', mainEntity => [ map { { '@type' => 'Question', name => $_->[0], acceptedAnswer => { '@type' => 'Answer', text => $_->[1] } } } @{ $a->{faq} } ] } if @{ $a->{faq} };
  $bl_page->(path => $a->{url}, title => "$a->{title} | Multiservicios JRG", meta => $a->{meta}, kw => $a->{kw}, ogtype => 'article', img => $img, imgh => ($a->{h} < 630 ? 630 : $a->{h}),   # el .jpg de redes del banner ancho es 1200x630
   
    extra => qq{<meta property="article:published_time" content="$a->{fecha}"><meta property="article:section" content="} . esc($a->{cat}) . '">',
    migas => [{ n => 'Inicio', u => '/' }, { n => 'Blog', u => '/blog/' }, { n => $a->{h1}, u => $a->{url} }], graph => \@graph, main => $main);
  push @BLURL, $a->{url};
}
{ # índice del blog
  my %cats; my @cats = grep { !$cats{$_}++ } map { $_->{cat} } @BL;
  my $fil = '<div class="bl-filtros" role="group" aria-label="Filtrar por tema"><button type="button" class="on" data-c="">Todos (' . scalar(@BL) . ')</button>' . join('', map { my $c = $_; '<button type="button" id="' . slug($c) . '" data-c="' . slug($c) . '">' . esc($c) . ' (' . scalar(grep { $_->{cat} eq $c } @BL) . ')</button>' } @cats) . '</div>';
  my $main = qq{<section class="wrap bl-ihero"><div><span class="bl-kicker">Blog del taller</span><h1>Blog de cambio de aceite y mantenimiento</h1><p class="lead">Guías claras y prácticas sobre aceite, filtros, líquidos y cuidado de carros, camionetas, camiones, taxis y motos, escritas por el taller Multiservicios JRG en el sur de Bogotá. Con consejos de Bolt, Caray y Lisa, las mascotas del taller.</p>} . $CTA->('Hola Multiservicios JRG, leí el blog y tengo una pregunta.') . qq{</div><img src="/img/blog/bienvenida-bolt-caray-lisa.webp?v=$BLIMGV" width="1200" height="896" alt="Bolt, Caray y Lisa, las mascotas de Multiservicios JRG, dan la bienvenida al blog en el taller" fetchpriority="high"></section>
<section class="wrap bl-destacado">} . $bl_card->($BL[0], 'grande') . qq{</section>
<section class="wrap"><h2 class="bl-h2">Todos los artículos</h2>$fil<div class="bl-cards bl-lista">} . join('', map { $bl_card->($_) } @BL[1 .. $#BL]) . qq{</div></section>
<section class="wrap bl-banda"><div><h2>¿Prefieres que lo revisemos nosotros?</h2>$DONDE</div>} . $CTA->('Hola Multiservicios JRG, quiero cotizar un cambio de aceite.') . '</section>';
  my @graph = ({ '@type' => 'Blog', '@id' => "$DOMAIN/blog/#blog", name => 'Blog de Multiservicios JRG', url => "$DOMAIN/blog/", inLanguage => 'es-CO', publisher => $ORG,
    description => 'Guías de cambio de aceite, filtros y líquidos para carros, motos, taxis y camiones en Bogotá.',
    blogPost => [ map { { '@type' => 'BlogPosting', headline => $_->{h1}, url => "$DOMAIN$_->{url}", datePublished => $_->{fecha}, image => "$DOMAIN/img/blog/$_->{slug}.jpg" } } @BL ] });
  $bl_page->(path => '/blog/', title => 'Blog de cambio de aceite y mantenimiento automotriz en Bogotá | Multiservicios JRG',
    meta => 'Cada cuánto cambiar el aceite, mineral o sintético, filtros, valvulina, frenos y refrigerante: ' . scalar(@BL) . ' guías del taller para carros, motos, taxis y camiones en Bogotá.',
    kw => 'blog cambio de aceite, mantenimiento automotriz, consejos aceite carro, aceite moto, taller Bogotá', ogtype => 'website', img => "$DOMAIN/img/tienda/og-multiservicios-jrg.jpg", imgh => 630, extra => '',
    migas => [{ n => 'Inicio', u => '/' }, { n => 'Blog', u => '/blog/' }], graph => \@graph, main => $main);
  unshift @BLURL, '/blog/';
  # RSS
  my $x = sub { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s };
  wr("$ROOT/blog/rss.xml", qq{<?xml version="1.0" encoding="UTF-8"?>\n<rss version="2.0"><channel><title>Blog de Multiservicios JRG</title><link>$DOMAIN/blog/</link><description>Guías de cambio de aceite y mantenimiento en Bogotá</description><language>es-co</language>\n}
    . join('', map { my ($y, $m, $d) = split /-/, $_->{fecha}; my $pd = strftime('%a, %d %b %Y 12:00:00 -0500', 0, 0, 12, $d, $m - 1, $y - 1900);
      "<item><title>" . $x->($_->{h1}) . "</title><link>$DOMAIN$_->{url}</link><guid>$DOMAIN$_->{url}</guid><pubDate>$pd</pubDate><description>" . $x->($_->{meta}) . "</description></item>\n" } @BL) . "</channel></rss>\n");
}
print "blog: ", scalar(@BL), " artículos\n";

my $sm2 = rd("$ROOT/sitemap.xml");
$sm2 =~ s{\n?<!--servicios-->.*?<!--/servicios-->}{}s;
my $bl2 = "\n<!--servicios-->\n" . join('', map { "<url><loc>$DOMAIN$_</loc><lastmod>$HOY</lastmod><changefreq>weekly</changefreq><priority>" . ($_ eq '/cambio-de-aceite-bogota/' ? '0.9' : '0.7') . "</priority></url>\n" } @SVURL) . '<!--/servicios-->';
$sm2 =~ s{\n<!--productos-->}{$bl2\n<!--productos-->} or die "sitemap.xml sin bloque de productos";
$sm2 =~ s{\n?<!--blog-->.*?<!--/blog-->}{}s;
my $bl3 = "\n<!--blog-->\n" . join('', map { "<url><loc>$DOMAIN$_</loc><lastmod>$HOY</lastmod><changefreq>monthly</changefreq><priority>" . ($_ eq '/blog/' ? '0.8' : '0.7') . "</priority></url>\n" } @BLURL) . '<!--/blog-->';
$sm2 =~ s{\n<!--servicios-->}{$bl3\n<!--servicios-->} or die "sitemap.xml sin bloque de servicios";
wr("$ROOT/sitemap.xml", $sm2);
print "sitemap: ", scalar(@SVURL), " servicios y consejos, ", scalar(@BLURL), " del blog\n";
}
