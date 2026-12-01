# Multiservicios JRG — página web

Tienda y cotizador de cambio de aceite para Multiservicios JRG (Bogotá). Es una página estática: HTML, CSS y JavaScript, sin instalar nada.

## Cómo verla
Abre `index.html` con doble clic. **Las páginas dentro de carpetas** (`/cotizar/`, `/productos/aceites-carro/`, etc., ver «Páginas por carpeta para Google» abajo) **no se pueden abrir con doble clic**: usan rutas absolutas (`/css/...`, `/js/...`) que solo funcionan con un servidor. Para probar cualquier página como si estuviera publicada: `python -m http.server 8000` dentro de esta carpeta y entra a http://localhost:8000 (por ejemplo http://localhost:8000/cotizar/).

## Qué hay en la carpeta
- `index.html`, `css/`, `js/`, `img/`: la página (`img/bolt.webp` es Bolt, la mascota del Inicio; sus consejos están en `js/inicio.js`).
- `404.html`: página de «no encontrada» para el hosting. La vista de Términos y condiciones está en `index.html` (`#terminos`).
- `admin.html`: panel para editar precios, disponibilidad y fotos (solo en tu computador, no se publica).
- `apps_script_km.gs`: copia (versión 13) del script de Google que conecta la página con el Excel de control. El ID real de la hoja no está aquí.
- `generador-qr.html`: crea el QR del registro escribiendo la dirección de tu página (solo para ti, no se publica).
- `js/precios-servicios.js`: precios de frenos, refrigerante, hidráulico y mano de obra de valvulina (se editan con el Bloc de notas).
- `CLAUDE.md`: reglas del proyecto (fotos, tarjeta virtual, kilometraje, textos legales).

## Publicarla
Sube el contenido de esta carpeta al hosting (sin `admin.html`, `generador-qr.html`, `apps_script_km.gs`, `CLAUDE.md`, `README.md`, `tools/`, `_respaldo/`, `.zip` ni `.git`). La dirección del script de Google está en `js/config.js`.

## Datos de clientes
La página no guarda datos por su cuenta: los registros y kilometrajes llegan al Excel «INVENTARIO 2026 JRG» (pestañas REGISTRO WEB y KM WEB) como PENDIENTE hasta que el dueño los confirme.

## Agenda y órdenes en PDF
En Cotizar (cliente nuevo) y en Registro el cliente puede elegir día y hora en un calendario; los horarios salen según el servicio y el horario del taller. Las citas llegan a la pestaña CITAS del Excel como PENDIENTE; tú las confirmas cambiando ESTADO. El comprobante se descarga en PDF. Requiere publicar la versión nueva del Apps Script (ver `apps_script_km.gs`).

## Código QR del local
Abre la página con `#qr` al final (por ejemplo `https://tu-sitio.com/#qr`), revisa la dirección, imprime o descarga el QR. Quien lo escanea llega a `#ingreso`: escribe placa y kilometraje y ve su tarjeta de cambios, o se registra si es su primera vez.

## Páginas por carpeta para Google (SEO)
Además de `index.html`, hay una página real por cada sección importante: `/cotizar/`, `/productos/`, `/productos/<categoría>/` (18 categorías, ej. `/productos/aceites-carro/`), `/liquidos/`, `/nosotros/`, `/contacto/` y `/registro/`. Cada una es una copia completa de la página (misma app, mismos scripts) con su propio título, descripción y un texto explicando esa sección, para que Google la indexe por separado en vez de solo la portada. Al entrar, un script al final de la página abre automáticamente la vista correcta.

**Si cambias el menú, el pie de página o la lista de `<script>` de `index.html`**, esos 24 archivos quedan desactualizados: vuelve a generarlos con `perl tools/generar-paginas-seo.pl` (Perl ya viene instalado con Git Bash en Windows). El script no duplica nada si lo corres varias veces. Sube siempre estas carpetas al hosting junto con el resto; están en `sitemap.xml`.

**Cada producto tiene su propia página** (`/productos/<categoría>/<producto>/`, con foto, precio, descripción y botón de WhatsApp). Después de cambiar precios, productos o fotos en `admin.html`, vuelve a correr `perl tools/generar-paginas-seo.pl` (también rehace las páginas de producto y el `sitemap.xml`) y sube la carpeta `productos/` completa.

## Equivalencias de filtros
- Cada filtro de aceite, combustible, aire y agua muestra sus equivalencias en otras marcas: en la tienda con el botón de equivalencias y en su página de producto en la sección «Equivalencias». Las marcas son Baldwin, Fleetguard, Wix, Mann, Donaldson, Fram, Mahle, Napa, Purolator, Sakura, etc.
- Esas marcas son **solo referencia**: el local no las vende y no se borran de `js/equivalencias.js` (`EQ_DATA`). Las marcas que sí se venden están en `NUESTRAS` (Premium, Partmo, Franig, Elemfil, Filtraire, OEM; en combustible también Fleetguard). De Sakura solo se venden 8 referencias: A-7105SP, EF-13180, F-11141, SFC-5705, F-1111, FC-2904, SF-1911-30 y SFC-55200.
- En el buscador de la tienda se puede escribir la referencia de otra marca (ej. `B7034`, `Baldwin B7034`, `LF3669`) y sale el filtro nuestro equivalente.
- `tools/generar-paginas-seo.pl` toma el número `?v=` que tenga `index.html`. Si cambias ese número, no hay que tocar el script.
