# Decisiones

Formato: `### D-n · título · fecha · estado`, la más reciente arriba. En una rama de la fábrica se escribe `D-NEW` y
el orquestador la numera al fusionar. La decisión más reciente manda sobre `SPEC.md`.

### D-49 · HTTPS por el bastión de Isard en el proxy · 2026-11-20 · vigente
Petición: "Para activar bastion en isard hay que cambiar la config de nginx para que use el nombre de [la URL del
bastión] y use https, con ssl activado luego yo lanzo el comando que crea los certificados en el servers", hecho antes
en `server_isard_som` y después "vamos a aplicar estos mismos cambios a proyecto intermodular con la url de bation
https://6cd521d2-ded4-48c0-9fa6.d80bd018307d.vdi.fpzornotzalh.eus". Se hace así:
- El proxy escucha en el 80 y el 443. Con el nombre del bastión (`DOMINIO`, en el `docker-compose.yml` de la raíz) el
  HTTP redirige a HTTPS; por IP (VPN, `desplegar.sh`, e2e) sigue en HTTP, y el reto de Let's Encrypt se sirve sin redirigir.
- `proxy/nginx.conf` pasa a ser plantilla de la imagen de nginx (solo cambia `${DOMINIO}`).
- `proxy/certificado.sh` elige al arrancar el certificado de `certificados/` del repo (ahí lo copia el
  `--deploy-hook` de certbot; el Docker de snap del servidor no puede montar `/etc/letsencrypt` ni `/var/www`) o, si no existe, uno
  autofirmado, para que el despliegue no falle antes de crear el bueno. El certificado lo crea Mikel en el servidor
  (certbot, en `servidor/LEEME.md`).
- No se toca: la cookie de sesión sigue sin `Secure` (la web también se sirve por HTTP en la VPN) y por el bastión
  todas las visitas llegan con la IP del bastión (el límite de intentos de login por IP las cuenta juntas).

### D-48 · Tarjetas sin caja, proyectos de ejemplo marcados y enlace al fork · 2026-11-13 · vigente
Peticiones: "la pagina principal me gusta pero las tarejatas de proyecto no tanto"; tras ver el prototipo y la revisión
con tasteskill, "Aplica todos los cambios y desplega"; y "Indica en la web que los proyectos son EJEMPLOS para que quede
claro cuales son de usuarios. Luego cuando ya haya al menos uno de cada haz que no se vean. En la explicación de como
publicar tu proyecto añadir enlace a github donde se indica haz FORK. La parte de enlaces utiles para que necesitan la
galeria??". Antes se fusionaron a mano los jobs 025 (D-46) y 026 (D-47), y esta decisión hace también el 027. Se hace así:
- **Tarjetas (sustituye a D-45).** La portada (1200×675) de fondo en una tarjeta vertical se recortaba por los lados y
  el velo tapaba su mitad de abajo (en la del SMR se veía un destello, no el móvil); el pie juntaba diez piezas
  pequeñas con borde. Ahora `TarjetaProyecto` es un `<article>` sin caja, sin velo y sin `SpotlightCard` (sin caja no
  hay borde que iluminar; el destacado lo conserva). `PortadaProyecto` es el enlace a la landing en `aspect-video`, con
  la foto entera, la insignia y el menú de tres puntos encima; al pasar el ratón la foto se acerca (`scale 1.04`) y el
  título se pone menta. Debajo, sobre el fondo de la página: título, autoría, resumen, etiquetas como texto (siguen
  filtrando, D-41; la activa en menta y subrayada) y el corazón de D-47 con el total y el resumen, también en la
  galería: desaparece la fila de cinco píldoras (`Reacciones`), la galería reacciona en optimista como la portada y el
  error lo enseña el corazón. Rejillas con `gap-x-8 gap-y-14`; Tendencias con `auto-fit`, para que dos tarjetas ocupen
  el ancho en vez de dejar vacío el tercio derecho.
- **Destacado:** la línea de autoría pasa de mayúsculas espaciadas a texto normal en `texto-2`.
- **Cabecera en móvil:** por debajo de 768 px "Iniciar sesión" se queda en su icono (44 px, el texto en `sr-only`), así
  marca, idioma y sesión caben en la primera fila a 390 px (antes la sesión bajaba a una tercera: 163 px fijos).
- **Login:** el título va a lo ancho de las dos columnas, más corto ("Entra para reaccionar", EU "Sartu eta
  erreakzionatu") y con `clamp(40px,7vw,96px)`: dos líneas como mucho a 1440, 768 y 390 px sin partir palabras en
  euskera (antes, cuatro líneas a 1440).
- **Proyecto individual** (decisión del 12/11): fuera "grupo" de la galería, el login y el buscador ("nombre" en vez de
  "equipo"); la entradilla de la portada cambia "una defensa de cinco minutos" (ahora opcional) por "un vídeo que lo
  cuenta". La plantilla de landing, las tres landings de ejemplo y la regla de `equipo` (1 a 6 nombres) siguen pensadas
  para grupos: es un pendiente aparte, porque cambia lo que se pide al alumnado.
- **Ejemplos:** `"ejemplo": true` en el `proyecto.json` de los tres del repo (el validador lo admite y exige booleano).
  La API lo envía y `visibles()` los quita de `GET /api/proyectos` cuando cada ciclo de `CICLOS` tiene al menos un
  proyecto sin la marca; sus landings se siguen sirviendo. La web pinta "Ejemplo" (EU "Adibidea") en índigo junto a la
  insignia del ciclo, en la tarjeta y en el destacado, y sus landings dicen "Proyecto de ejemplo". Las cifras de la
  portada siguen contando los ejemplos.
- **Fork:** en la llamada a publicar, "fork de `proyectos_intermodulares`" enlaza a la página de fork de GitHub
  (`…/proyectos_intermodulares/fork`, `FORK` en `Llamada.jsx`; el texto EU pasa a singular). En `proyectos/LEEME.md`
  el paso 1 enlaza igual y dice "una vez" en vez de "una vez por grupo".
- **"Enlaces útiles en tu landing"**: la ruta a la galería sobraba (la plantilla ya trae "← Todos los proyectos"); la
  sección queda en "Imágenes de tu landing" y se añade otra que explica los ejemplos.
- El rectángulo gris que salía en el login en las capturas de tasteskill era el `Orb` en el Chrome sin cabeza de
  Windows; en Chromium (e2e) se pinta bien. No se toca.

### D-47 · Reaccionar desde la portada con el corazón y su abanico · 2026-11-09 · vigente
Petición: "Reaccionar desde la portada con un botón corazón: en el bloque "Proyecto destacado" (`Destacado` en
`Tarjeta.jsx`) y en las tres tarjetas "Destacados" de `Portada.jsx` (modo portada de `TarjetaProyecto`, hoy solo una
píldora con el total), un botón con el icono corazón que al pulsarlo despliega en abanico, animadas una tras otra, las
cinco reacciones (👏 💡 🚀 🔥 ❤️, con los iconos de la web), sin círculo, píldora ni fondo alrededor de cada una: solo
el icono, con una sombra paralela ligera y sutil (`drop-shadow`) para que sobresalga de la tarjeta; lo mismo en el
resumen de reacciones. Cada alumno tiene una sola reacción por proyecto (ítem anterior). Al elegir una: un ligero
wiggle de esa reacción, el total sube en uno al momento (si ya tenía otra, el total no cambia y se cambia la reacción)
y esa reacción se queda en color en el resumen de reacciones del proyecto (la del usuario en color, `mias`; el resto
en gris), y el corazón cerrado muestra la reacción elegida; pulsar otra vez la ya elegida la quita (`POST
/api/reacciones`). Hacerlo como un componente propio en `componentes/` (sin librerías, animación CSS) para
reutilizarlo en la galería; se cierra al elegir, con Escape o al pulsar fuera; accesible con teclado y nombres en ES y
EU; sin sesión, el corazón lleva a `/entrar`; en el proyecto propio no se despliega y dice "Es tu proyecto"; con
`prefers-reduced-motion`, sin abanico ni wiggle (aparecen sin más). Comprobar a 390 y 1280 px." Se hace así:
`componentes/Abanico.jsx` exporta `Abanico` (el corazón y su abanico) y `ResumenReacciones`, listos para la galería
(job 034). El corazón es un disclosure como el menú de tres puntos: `<button>` de 44 px con `aria-expanded` y
`aria-controls`, que se cierra con Escape (el foco vuelve al corazón), al pulsar fuera, al pulsar otra vez y al elegir;
sin sesión es un `Link` a `/entrar?volver=/`; en el proyecto propio, un corazón atenuado y "Es tu proyecto", sin botón.
Cerrado muestra la reacción elegida en menta (el último elemento de `mias`) y se llama "Tu reacción: …"; sin ella,
"Reaccionar". El abanico es un `role="group"` con los cinco botones en un cuarto de círculo de 116 px de radio, de
arriba a la derecha del corazón (unos 45 px entre centros), porque el corazón va a la izquierda de su fila y
`SpotlightCard` recorta: así cabe en la tarjeta a 390 px. Cada reacción es solo el icono con `drop-shadow-icono`
(token nuevo de `@theme`, sombra de ónice), y sale del corazón con el keyframe `abanico`, escalonada 50 ms. Al elegir
(añadir o cambiar), el icono del corazón cerrado hace el wiggle (`menear`, 0,4 s de giros pequeños); al quitar, no.
Con "reducir movimiento" los dos van con `motion-safe:` y además se anulan en el bloque `prefers-reduced-motion`: los
iconos aparecen en su sitio y no hay meneo. La portada reacciona en optimista: `conReaccion` (`datos.js`) aplica al
momento la regla de una reacción por alumno, y después manda la respuesta del servidor (con error vuelve el proyecto
de antes y el corazón enseña el texto en un `role="alert"`). Esa regla la pone la API del job 025: sin ella, una
segunda reacción se suma y la web acaba enseñando las dos. El orden de la portada se fija al llegar la lista: el
destacado se guarda por id y reaccionar no cambia el destacado, ni las tendencias, ni su orden; solo los números y las
cifras. Matiza D-20 (el resumen del destacado pierde las píldoras y enseña todas las reacciones con votos, no tres) y
D-28 (en Tendencias, la píldora del total pasa a corazón + total + resumen). Es un control propio con keyframes CSS,
como el menú de D-28, pedido así por Mikel, y no un componente de React Bits reimplementado (SPEC §6, D-07).

### D-46 · Una sola reacción por alumno y proyecto · 2026-11-08 · vigente
Petición: "Una sola reacción por alumno y proyecto (hoy se pueden poner las cinco): en `reaccionar` de
`apps/proyectos/api/server.js`, elegir una reacción distinta sustituye a la anterior (el total no cambia), repetir la
misma la quita y elegir la primera la añade; `mias` pasa a tener como mucho un elemento. Al cargar `reacciones.json`,
si un usuario tiene varias en el mismo proyecto, quedarse con la más reciente (`fecha`) y guardar." Cambia la regla de
reacciones de D-01. Se hace así: `reaccionar` busca la reacción del usuario en el proyecto (cualquier emoji); si no hay,
la añade; si es la misma, la quita; si es otra, sustituye su emoji y su `fecha` en el mismo registro. Al arrancar, la
API deduplica `reacciones.json` por `login` + `proyecto` quedándose con la de `fecha` más reciente (a igual fecha o
sin fecha, la última del fichero), y solo si quitó alguna reescribe el fichero y lo avisa por consola. `mias` sigue
siendo una lista, ahora de como mucho un emoji. La web no cambia: la fila de cinco píldoras enciende como mucho una.

### D-45 · La portada como fondo de las tarjetas · 2026-11-09 · sustituida por D-48
Petición: "Integrar la imagen en las tarjetas (`TarjetaProyecto` en `Tarjeta.jsx`, galería y "Destacados" de la
portada): en vez de una franja de portada arriba y el texto debajo sobre superficie, la portada ocupa toda la tarjeta
como fondo (`object-cover`) con un degradado de ónice desde abajo (transparente arriba, `#01010D` casi opaco en la zona
del texto) y el texto (título, equipo, resumen, etiquetas, reacciones) va abajo encima del degradado, legible a 4,5:1
sobre cualquier foto. Sin portada o si no carga, el fondo de iniciales de siempre (`PortadaProyecto` con su `onError`,
job 004). Que todas las tarjetas de una fila sigan teniendo el mismo alto, que la insignia del ciclo y el botón de tres
puntos queden arriba sobre la imagen, y que el foco de `SpotlightCard` siga funcionando (no se edita, D-07). Comprobar
con las tres portadas de ejemplo y una sin imagen, a 390 y 1280 px." Se hace así, en `Tarjeta.jsx`:
`PortadaProyecto` pinta dos hijos directos de `SpotlightCard`. El primero es la capa de fondo, `absolute inset-0 -z-20
bg-superficie-2`, posicionada contra la raíz de `SpotlightCard` (que la recorta a las esquinas), con el `<img
object-cover>` si hay portada; sin portada o tras `onError` (`usePortada` sin cambios, D-22) se queda en
`superficie-2`. El segundo es el enlace `Ver proyecto: <título>` (mismo `aria-label` y `href`), en flujo y transparente,
`aspect-video grow`: la zona de arriba, de 16:9 como mínimo, que se queda con el alto que sobre si la fila estira la
tarjeta; lleva la insignia (`top-[18px] left-[18px]`) y, sin foto, las iniciales centradas. `MenuProyecto` pasa a ser
hermano directo de los dos, posicionado también contra la raíz (mismas coordenadas): desaparece el envoltorio
`relative` que describía D-28. Debajo, un bloque en flujo con el texto y `Reacciones` lleva el velo como fondo,
`linear-gradient(transparent, rgba(1,1,13,0.9) 3rem)` con `pt-12`: fundido de 48 px encima del título y α 0,9 desde ahí
hasta el borde inferior, ligado al bloque y no al alto de la tarjeta, así que vale con cualquier largo de título y
resumen. Con α 0,9 el texto más apagado (`texto-4`) da 5,0:1 sobre una foto blanca. Capas, de abajo arriba: fondo
(-20), luz de `SpotlightCard` (-10), velo y texto (en flujo), borde y su brillo (`z-[1]`), menú (`z-[2]`). Al revés que
antes, la luz del foco brilla sobre la foto y queda velada bajo el texto (encima del velo, `texto-4` bajaría a ~3,7:1).
`SpotlightCard.jsx`, `ESTILO_TARJETA`, los props de la tarjeta y `Destacado` no cambian. La tarjeta crece 48 px (el
fundido).

### D-44 · Compartir la landing desde la tarjeta de la galería · 2026-11-08 · vigente
Petición: "En la tarjeta de la galería, enlace "Compartir" que copie la URL de la landing al portapapeles y lo confirme
en pantalla (sin librerías)." Se hace así: el menú de tres puntos (D-28) de las tarjetas de la galería lleva un cuarto
botón redondo, el último, con el icono nuevo `enlace` y `aria-label`/`title` "Compartir" (EU "Partekatu");
`TarjetaProyecto` pasa `compartir` a `MenuProyecto` solo con `modo === 'galeria'`, así que las tarjetas de Tendencias
no lo llevan. Es un `<button>` (ejecuta una acción, no navega). Copia la URL absoluta,
`new URL(ruta(p.url), window.location.href).href`, porque una ruta relativa no sirve pegada en un chat. Usa
`navigator.clipboard.writeText` y, si no existe o falla, un `<textarea>` fuera de pantalla con
`document.execCommand('copy')`: producción va por HTTP dentro de la VPN, donde `navigator.clipboard` no existe
(atajo marcado con `shortcut:`, se quita al pasar a HTTPS). Al pulsar, el menú se cierra y el foco vuelve a "Más
opciones". La confirmación vive en la tarjeta: una región `role="status"` siempre montada a la izquierda del
disparador muestra 2,5 s una `pildora` con `check` menta y "Enlace copiado" (EU "Esteka kopiatuta"), o "No se ha
podido copiar el enlace" (EU "Ezin izan da esteka kopiatu") si fallan las dos vías. Sin `navigator.share` ni toasts
globales.

### D-43 · Botón para ver u ocultar la contraseña · 2026-11-08 · vigente
Petición: "En la página de entrar, botón para ver u ocultar la contraseña, accesible con teclado y con su texto en ES y
EU." Se hace así: en `Entrar.jsx` el campo de contraseña va en un contenedor `relative` con un `<button type="button">`
a la derecha, dentro del campo (`pr-24` en el input para que el texto no quede debajo), que alterna el `type` entre
`password` y `text` con `useState` (empieza oculto). Su nombre accesible es su texto visible (`Mostrar`/`Ocultar`, EU
`Erakutsi`/`Ezkutatu`, claves `ver_contrasena` y `ocultar_contrasena`), con `aria-controls="contrasena"`, sin
`aria-label` ni `aria-pressed`: el texto ya cambia con el estado, y un `aria-label` con "contraseña" rompería los
`getByLabel('Contraseña')` de los e2e, que buscan por subcadena. Botón nativo (Enter y Espacio, nunca envía), 44 px,
foco global, `pulsable`, sin fondo menta. No cambia `name`, `id`, `autoComplete` ni el envío.

### D-42 · Cada página en su propio trozo de JS · 2026-11-08 · vigente
Petición: "En la portada, dividir el JS en trozos por página (`React.lazy` en las tres rutas) para que la portada no
cargue DotGrid ni Orb: el bundle actual pasa de 600 kB." Motivo: la portada no usa DotGrid (galería) ni Orb (entrar),
pero los descargaba porque todo iba en un solo fichero. Se hace así: `App.jsx` carga `Portada`, `Galeria` y `Entrar`
con `React.lazy` y envuelve `<Routes>` en `<Suspense fallback={null}>`; `NoEncontrada`, las redirecciones, la
cabecera, el pie y los providers siguen estáticos. `Desplazamiento` ya no sale si el ancla aún no existe: la busca
otra vez con el mismo `ResizeObserver` de dos segundos, para que "Cómo publicar" desde una galería abierta
directamente llegue a `#publicar` aunque la portada no se haya descargado. Build antes: un único `index-*.js` de
541,34 kB (185,90 kB gzip). Después: entrada `index-*.js` de 404,62 kB (139,37 kB gzip), `Portada` 82,54 kB, `Galeria`
16,29 kB, `Entrar` 17,08 kB y `Tarjeta` 21,59 kB (compartido por portada y galería). Siguiente paso posible, no hecho:
separar `gsap`/`motion`/React en trozos de vendor si hace falta bajar más la entrada. Una página nueva se añade igual,
con `lazy(() => import(...))` en `App.jsx`.

### D-41 · Etiquetas de la tarjeta filtrables · 2026-11-08 · vigente
Petición: "En la galería, que las etiquetas de cada tarjeta sean pulsables y filtren por esa etiqueta (como los chips
de ciclo), con la etiqueta activa visible y en la URL (`?etiqueta=`)." Se hace así: en `TarjetaProyecto` (modo
galería) cada etiqueta es un `<button aria-pressed>` con nombre "Filtrar por la etiqueta <e>", `min-h-9` como las
reacciones y su estado activo en menta; pulsarla pone `?etiqueta=<e>` (con `replace`) y pulsar la activa la quita.
`Galeria.jsx` filtra por ciclo, etiqueta (comparación exacta) y búsqueda a la vez; los chips de ciclo y la etiqueta se
conservan entre sí en la URL (`?ciclo=WG&etiqueta=mysql`). Con etiqueta activa, la barra de filtros pinta un chip
"Etiqueta: <e> ×" (nombre "Quitar el filtro de etiqueta <e>") que la quita. Los recuentos de ciclo no cambian; una
sola etiqueta a la vez; la portada no cambia.

### D-40 · Entrada escalonada por sección y respuesta al pulsar · 2026-11-08 · vigente
Petición: "Movimiento: entrada escalonada de título, texto y tarjetas al entrar cada sección (`AnimatedContent` con
`stagger`, 60-90 ms) en portada, galería y login, y respuesta al pasar el ratón o pulsar en botones, chips y tarjetas;
todo con `prefers-reduced-motion` respetado. Hoy la galería mueve 13 elementos y el login 1." (tasteskill:
still-page.) Se hace así, con el `AnimatedContent` de React Bits sin tocar (D-07) en lugar del `div` que agrupaba los
hijos y con sus mismas clases: en la portada, la cabecera de "Proyecto destacado" (`h2` y nota) y la de "Tendencias"
(`h2` y enlace), por scroll; en la galería, la franja (`h1` y entradilla) con `trigger="mount"`; en el login, la
columna de texto (`h1`, `p`, `ul`) con `trigger="mount"` y el formulario detrás con `delay={0.24}`; y en `Llamada`, el
texto y el botón. Todos con `stagger={0.08}`, `distance={16}`, `duration={0.55}`; el destacado, la rejilla de
tendencias (`0.08`) y la de la galería (`0.06`) siguen igual, y el héroe también (D-33). Nueva utilidad `pulsable` en
`index.css` (transición de escala y colores en 150 ms, `motion-safe:active:not-disabled:scale-[0.97]`) en `Boton`
(salvo `pendiente`, sustituye a `active:translate-y-px`), los chips de ciclo (que ganan `hover:text-texto`), "Enséñame
otro" y las reacciones. Las tarjetas (`TarjetaProyecto` y `Destacado`) suben 4 px al pasar y vuelven al pulsar, con
`motion-safe:`. Con "reducir movimiento" `AnimatedContent` lo enseña todo al momento y solo quedan los cambios de color.

### D-39 · Primera pantalla del login: título grande y dos columnas iguales · 2026-11-08 · vigente
Petición: "Primera pantalla del login (`Entrar.jsx`): el título a tamaño de portada (clamp 48-96 px, Impact con
tracking 0.03em), dos columnas iguales para que los márgenes izquierdo y derecho coincidan (hoy 104 y 121 px a 1440),
el formulario como superficie rellena sin borde de 1 px, y la píldora "Solo alumnado y profesorado" convertida en la
primera frase de apoyo (ES y EU)." (tasteskill: focal-point, off-centre, outlined-box, eyebrow.) Se hace así: el `h1`
pasa a `font-titulo text-[clamp(48px,7vw,96px)] leading-[0.92] tracking-[0.03em]`, en caja normal; 96 px queda fuera
de la escala de D-32 y va como valor arbitrario con su comentario de excepción, sin sexto token en el tema; lleva `hyphens-auto [overflow-wrap:anywhere]` para que "erreakzionatzeko" (EU) se parta con
guion en vez de pisar el formulario. Las dos
columnas son una rejilla `md:grid-cols-2` centrada (`max-w-[1040px] mx-auto`, `gap-12`), una sola columna en móvil,
sin anchos distintos por columna. El `<form>` pierde `border border-borde-2` y se queda en `bg-superficie` (escalón de
tono de D-35; los campos conservan su borde). La píldora y la clave `solo_centro` desaparecen y su contenido abre
`sesion_texto`: ES "Solo para alumnado y profesorado. Ver los proyectos es libre. …", EU "Ikasle eta irakasleentzat
bakarrik. Proiektuak ikustea librea da. …" (euskera pendiente de revisión).

### D-38 · Tarjetas sin sombra en reposo · 2026-11-08 · vigente
Petición: "Quitar la sombra de las tarjetas en reposo: `--spotlight-card-shadow` a `none` en `ESTILO_TARJETA`
(`Tarjeta.jsx`), sin tocar el componente `SpotlightCard` (D-07); el brillo del foco al pasar el ratón se queda."
(tasteskill: shadow.) Se hace así: la variable pasa a `none` en `ESTILO_TARJETA`, lo que alcanza también al destacado,
que hereda ese objeto; el foco menta y el brillo del borde son capas aparte y quedan intactos, igual que el
`hover:-translate-y-0.5`. `SpotlightCard.jsx` no se toca (D-07).

### D-37 · Texto corrido en texto pleno · 2026-11-07 · vigente
Petición: "El texto corrido de las tres páginas en `texto` pleno (#F3F2FF) y `texto-2` solo para notas y pies: hoy el
cuerpo va en gris suave (6,2:1 sobre ónice) y se lee apagado. Resúmenes de tarjeta, entradillas y párrafos del
login." (tasteskill: grey-body.) Se hace así, sin tocar el tema: pasan de `text-texto-2` a `text-texto` el resumen de
la tarjeta y el del destacado (`Tarjeta.jsx`), la entradilla de la galería (`Galeria.jsx`), el párrafo de la llamada a
publicar (`Llamada.jsx`) y la entradilla y la lista de puntos del login (`Entrar.jsx`). Se quedan en `texto-2` las
notas (frase bajo "Proyecto destacado" en `Portada.jsx`), las etiquetas de los campos del login y los controles
(botones de reacción sin marcar y enlaces discretos del destacado). La cifra 6,2:1 no cuadra con `texto-2` (unos 13:1);
se sigue la lista de textos de la petición.

### D-36 · Microetiquetas de la portada en caja normal · 2026-11-07 · vigente
Petición: "La lista del héroe de la portada ("Una landing por proyecto"…) y las etiquetas de las cifras
(`Portada.jsx`), hoy en mayúsculas de 12 px con tracking, pasan a caja normal a 14-15 px, legibles; la insignia del
ciclo en las tarjetas (`insignia`, 11 px) sube a 12-13 px." (tasteskill: micro-labels.) Se hace así: la lista del
héroe y las etiquetas de las cifras (`<dt>`) pierden `uppercase` y `tracking-[…]` y pasan de `text-pequeno` (13 px) a
`text-cuerpo` (16 px), porque la escala de D-32 no tiene 14-15 px y no se añade un sexto tamaño. La insignia se queda
como está: desde D-32 ya mide 13 px (`text-pequeno`), dentro de lo pedido.

### D-35 · Sin filetes de 1 px: espacio o escalón de tono · 2026-11-07 · vigente
Petición: "Sustituir los filetes de 1 px por espacio o un escalón de tono: la lista del héroe de la portada (`border-b`
entre líneas), la fila de cifras (`border-t`), la cabecera cuando está fija (`border-b`), la llamada a publicar
(`border-y`), la fila de reacciones de la tarjeta (`border-t`) y la franja de la galería (`border-b`). Los bordes de
los campos del formulario se quedan." (tasteskill: hairlines.) Se hace así, sin colores nuevos en el tema:
- Lista del héroe (`Portada.jsx`): espacio; los `<li>` pierden `border-b border-blanco/30 last:border-b-0` y quedan con `py-2.5`.
- Fila de cifras (`Portada.jsx`): espacio; ya no tenía `border-t` (separa con `pt-6`), no cambia.
- Cabecera fija (`Cabecera.jsx`): tono; quita `border-b border-borde` y el fondo pasa de `bg-onice/90` a `bg-superficie/90`.
- Llamada a publicar (`Llamada.jsx`): tono; quita `border-y border-borde` y conserva `bg-superficie` sobre `onice`.
- Reacciones de la tarjeta (`Tarjeta.jsx`): espacio; quita `border-t border-borde` y conserva `px-5 py-2.5`.
- Franja de la galería (`Galeria.jsx`): tono; quita `border-b border-borde` y conserva `bg-superficie` sobre `onice`.
Se quedan los bordes de campos, buscador, filtros, píldoras, botones, insignias, `vacio`, selector de idioma y SpotlightCard.

### D-34 · Sin etiquetas monoespaciadas ni IBM Plex Mono · 2026-11-07 · vigente
Petición: "Quitar las etiquetas monoespaciadas sobre los títulos (`etiqueta-mono`: "Entre los diez más votados", "Lo
que más está gustando", "CIFP Zornotza LHII · Curso 2026-27" en la galería) metiendo lo que aporten en el título o en
la frase de apoyo, poner las coordenadas del pie en la fuente de texto, y dejar de cargar IBM Plex Mono (solo `<code>`
la necesita; usar la del sistema). ES y EU." (tasteskill: eyebrows y mono fuera de código; la web pasa de 4
tipografías a 3.) Se hace así: desaparece la utilidad `etiqueta-mono`. En la portada, "Entre los diez más votados" pasa
a una frase de apoyo bajo "Proyecto destacado" (`destacado_texto`: "Uno al azar entre los diez más votados." / EU
"Bozkatuenen hamarren arteko bat, ausaz.", `text-cuerpo text-texto-2`); "Lo que más está gustando" se quita sin
sustituto (repetía "Tendencias"); en la galería "CIFP Zornotza LHII · Curso 2026-27" se quita sin sustituto (el curso
está en la cabecera y el centro en el pie). Se borran `destacado_etiqueta`, `destacados_etiqueta` y `portada_etiqueta`.
Las coordenadas del pie y la línea equipo · ciclo del destacado (`Tarjeta.jsx`) pierden `font-mono` y heredan IBM Plex
Sans. `index.html` deja de pedir IBM Plex Mono a Google Fonts y `--font-mono` pasa a la pila del sistema
(`ui-monospace, SFMono-Regular, Menlo, Consolas, monospace`), que solo usa `code`. El e2e de la portada comprueba la
frase del destacado en lugar del texto de la galería. La plantilla del alumnado (`proyectos/_plantilla/`) no cambia.

### D-33 · H1 visible en la portada · 2026-11-07 · vigente
Petición: "En la portada, que el título partido ("PROYECTOS intermodulares / 26·27 Zornotza LHII", `Portada.jsx`) sea
el `h1` visible de la página, pintado en el primer frame (sin esperar a `animate-aparecer`), y desaparezca el `h1`
oculto `sr-only`; el texto accesible completo sigue siendo "Proyectos intermodulares 26-27" (D-05)." (tasteskill: "sin
h1 visible" y "título no legible a 1,2 s".) Se hace así: la rejilla del título del héroe pasa a ser el `h1`, con las
mismas clases (más `tracking-normal`, para que el estilo global de `h1` no cambie el espaciado de las líneas en serif);
las dos columnas y el envoltorio de la mascota pasan a `span` con `aria-hidden`, y dentro va un `span.sr-only` con
`portada_titulo` (el texto de D-05, ES y EU), que es el nombre accesible. Las columnas del título pierden
`animate-aparecer`: se pintan en el primer frame; la mascota, la entradilla, la lista y las cifras conservan su
animación. Sustituye la parte "en `sr-only`" de D-17. Las pruebas e2e comprueban el nombre accesible del `h1`.

### D-32 · Escala tipográfica de cinco tamaños · 2026-11-06 · vigente
Petición: "Tipografía del cuerpo en toda la web: una escala de cinco tamaños (display, título, entradilla 18 px, cuerpo
16 px, pequeño 13 px) en vez de los 12 que conviven hoy en la portada (11 a 137 px), y nada legible por debajo de 13 px
(las etiquetas, "Es tu proyecto", "Inicia sesión para reaccionar" y el subtítulo de la cabecera van a 12 y 11).
`index.css` y componentes; sin tocar las fuentes de los títulos (D-10, D-17)." (Evaluación de diseño, punto 9.) Se hace
así: `@theme` quita la escala de Tailwind (`--text-*: initial`) y define cinco tokens con su interlineado:
`--text-display` `clamp(48px,7vw,112px)` / 0.92, `--text-titulo` `clamp(24px,3vw,32px)` / 1.18, `--text-entradilla`
18 px / 1.5, `--text-cuerpo` 16 px / 1.55 y `--text-pequeno` 13 px / 1.45, el mínimo para cualquier texto legible.
Todo `src/` (fuera de `reactbits/`) usa solo `text-display`, `text-titulo`, `text-entradilla`, `text-cuerpo` o
`text-pequeno`; los elementos que ya fijaban su `leading-*` lo conservan. Dos excepciones, comentadas en el código: las
cuatro líneas del título del héroe (composición de D-17) y las iniciales de sustitución de las portadas (decorativas,
`aria-hidden`). Cambios visibles: el h3 de la tarjeta pasa de 20 a 24-32 px, el total de reacciones del destacado baja
a 24-32 px, el 404 sube a display, botones, navegación y filtros suben de 14-15 a 16 px, y la insignia de 11 a 13 px.

### D-31 · Ejemplo de usuario como ayuda bajo el campo en Entrar · 2026-11-06 · vigente
Petición: "En la página de entrar, el ejemplo "ane.garcia" pasa a texto de ayuda bajo el campo ("por ejemplo,
ane.garcia", en ES y EU) en vez de placeholder, que en un campo oscuro parece un valor ya escrito." (Evaluación de
diseño, punto 11.) Se hace así: el input Usuario pierde el `placeholder`; debajo, en el mismo bloque, un
`<p id="usuario-ayuda" class="text-[13px] text-texto-3">` con la clave `usuario_ayuda` ("Por ejemplo, ane.garcia" /
"Adibidez, ane.garcia"), enlazado con `aria-describedby` para que los lectores de pantalla lo lean.

### D-30 · Cabecera móvil en dos filas, sin "Cómo publicar" · 2026-11-06 · vigente
Petición: "En la cabecera en móvil (`Cabecera.jsx`, menos de 768 px): dos filas en vez de tres, marca, idioma y sesión
en la primera y la navegación en la segunda, y sin "Cómo publicar" (ya está en la llamada del final de cada página)."
(Evaluación de diseño, punto 14.) Se hace así: el `<nav aria-label="Principal">` lleva solo la navegación; ES/EU y la
sesión salen de él como hermanos dentro de la misma fila flex, con la marca empujando a la derecha (`mr-auto`), así
que en escritorio se ve como antes. Por debajo de `md` el `nav` pasa a la segunda fila (`max-md:order-last
max-md:basis-full`) y "Cómo publicar" se oculta (`max-md:hidden`, fuera también del árbol accesible). Para que la
primera fila quepa en 364 px: la marca se queda solo con el logo (40 px de alto; nombre y subtítulo en `sr-only`, el
nombre accesible del enlace no cambia) y con sesión se ven el avatar y "Salir" (nombre y ciclo en `sr-only`). En
Entrar (`sencilla`) el `nav` con "Volver a los proyectos" va al final: en escritorio a la derecha de ES/EU, como
antes, y en móvil en la segunda fila.

### D-29 · Página 404 con cabecera, pie y llamada a publicar · 2026-11-06 · vigente
Petición: "La página 404 (`NoEncontrada` en `App.jsx`) con cabecera y pie como las demás y un texto de doble uso en ES
y EU, "Este proyecto todavía no existe. ¿Es el tuyo?", con el enlace a la guía de publicación además del de la
portada." (Evaluación de diseño, punto 4.) Se hace así: `NoEncontrada` sigue en `App.jsx` y se envuelve en
`<Cabecera />` (completa, con navegación) y `<Pie />` (centrado); conserva el `<h1>404</h1>`; la clave `no_encontrada`
pasa a "Este proyecto todavía no existe. ¿Es el tuyo?" / "Proiektu hau oraindik ez da existitzen. Zurea al da?"
(euskera pendiente de revisión); debajo, `Boton` menta a `GUIA` (de `Llamada.jsx`, externo) con `t('guia')` como
acción principal y `Boton` con borde a la portada. Un solo texto para todo 404 de la web; los de `/p/` y `/api/` siguen
siendo de nginx y de la API.

### D-28 · Acciones de las tarjetas en un menú de tres puntos · 2026-11-06 · vigente
Petición: "En todas las tarjetas de proyecto (`TarjetaProyecto` en `Tarjeta.jsx`: las de la galería y las tres de
"Destacados" de la portada), quitar los botones "Ver proyecto", "Vídeo" y "Código" […] y llevarlos arriba a un botón
de tres puntos en la esquina superior derecha de la tarjeta, sobre la portada […]". Se hace así: `MenuProyecto` en
`Tarjeta.jsx`, hermano del `<a>` de `PortadaProyecto` dentro de un envoltorio `relative` (`absolute top-[18px]
right-[18px] z-[2]`); disclosure (`aria-expanded`, `aria-controls` con `useId`, no `role="menu"`) con un disparador
redondo de 44 px (icono nuevo `puntos`, texto `mas_opciones`) que despliega en columna flecha (landing), play (vídeo,
o `<button disabled>` "Vídeo pendiente") y código (solo con repo). Se cierra con Escape (el foco vuelve al
disparador), con un `pointerdown` fuera, al pulsar de nuevo o al elegir. Animación `--animate-desplegar` (0,18 s,
escalonada con `animationDelay`), aplicada con `motion-safe:` y anulada en el bloque `prefers-reduced-motion`.
La píldora del total de las tendencias se queda; `BotonesProyecto` desaparece; el hero `Destacado` no cambia.

### D-27 · El tablero de la fábrica enseña el backlog y las métricas · 2026-11-06 · vigente
Petición: "¿Por qué no se muestran los jobs en la interfaz de la factory?" → "en el panel local no se ve el backlog";
y, entre reescribir el tablero como la pestaña Factory de mikels-core o ampliarlo, "dejar el tablero actual y
añadirle paneles". Se hace así: `factory/dashboard/server.mjs` añade a `GET /api/state` el `backlog` (las líneas
`- [ ]` / `- [x] … → job` de `backlog.md`, DATOS.md §1) y ya devolvía `metrics`; `index.html` pinta bajo el tablero
un panel Backlog (orden de la cola, *Siguiente* en la primera pendiente, las reclamadas tachadas y en una línea con
su job delante, que abre su panel) y otro Métricas (totales y medias, una magnitud por job a elegir, reparto de
modelos), con los mismos paneles que la página de mikels-core pero sin dependencias. El mismo tablero se copia a
factory-boilerplate, que es de donde vino. Hecho a mano en `main`, comprobado con captura.

### D-26 · Títulos de las landings en Impact sin negrita falsa y con aire · 2026-11-06 · vigente
Petición (captura de un h2 de una landing): "Muchos subtítulos siguen con Impact y se ven mal", y "Impact bien
ajustado" al preguntar si se dejaba Impact. En `proyectos/_plantilla/index.html` y las tres landings de ejemplo, el h1
de la portada llevaba `font-weight: 800` y los h2 de sección `700` sobre Impact, que no tiene negrita: el navegador la
engordaba y emborronaba la letra. Se quitan esos pesos (Impact siempre a 400, D-10) y h1, h2 y h3 llevan el mismo aire
que la web: `letter-spacing: 0.025em` en los tres y, en h2 y h3, `0.05em` con `line-height: 1.18` (D-25). Sin cambiar
fuente ni tamaños. Hecho a mano en `main` (sin job), comprobado con captura a 1400 px.

### D-25 · Más aire en los subtítulos en Impact · 2026-11-06 · vigente
Petición: "Los subtítulos en Impact (h2 y h3 de 20 a 32 px) quedan muy pegados: las letras casi se tocan y, cuando
ocupan dos líneas, las líneas también. Darles más aire entre letras (en torno a 0.05em) y algo más de interlineado
(1.15-1.2), con una regla para los subtítulos en `index.css` en vez de clases sueltas." Se hace así: en `@layer base`
una regla `h2, h3` con `tracking-[0.05em]` y `leading-[1.18]`, detrás de la común de títulos; el h3 de la tarjeta
pierde su `leading-[1.22]`. Los h1 y los títulos grandes no cambian: el h3 del destacado lleva ahora
`tracking-[0.025em]` explícito (lo que heredaba). Sigue Impact (D-10). Matiza D-17, no la sustituye.

### D-24 · Placeholder "Buscar" y sin "Cambia en cada visita" · 2026-11-06 · vigente
Petición: "Quitar dos textos que no aportan, en ES y EU: el placeholder del buscador de la galería pasa a "Buscar" (el
texto largo se queda como etiqueta accesible, hoy se corta en pantalla) y desaparece "Cambia en cada visita" junto a
"Enséñame otro" en la portada. (Evaluación de diseño, puntos 3 y 5.)" Se hace así: clave nueva `buscar_corto`
("Buscar" / "Bilatu") para el `placeholder`; el `<span>` sr-only con `buscar` sigue dando el nombre accesible largo; se
borra `destacado_nota` y el botón "Enséñame otro" queda solo, a la derecha del título.

### D-23 · Fila de reacciones sin ceros y con "Es tu proyecto" en línea · 2026-11-06 · vigente
Petición: "En la fila de reacciones de la tarjeta (`Reacciones` en `Tarjeta.jsx`): no pintar el número cuando es 0
(solo el icono), iconos a 18 px con algo más de contraste en reposo, y "Es tu proyecto" en la misma línea que las
píldoras, en el sitio del enlace de login, para que el pie de esa tarjeta no quede más alto que el de las vecinas.
(Evaluación de diseño, puntos 2, 8 y 10.)" Se hace así: cada botón pinta el `<span>` del número solo si es mayor que
0; el icono pasa de 15 a 18 px; en reposo el botón pasa de `border-borde-2 text-texto-3` a `border-borde-claro
text-texto-2` (hover a `text-texto`); marcado y deshabilitado no cambian. "Es tu proyecto" gana `whitespace-nowrap`
y sigue con `ml-auto`: sin los ceros las píldoras caben con él en una línea a 1280 px, y el pie mide lo mismo que el
de las vecinas.

### D-22 · Iniciales cuando la portada no carga · 2026-11-06 · vigente
Petición: "En la tarjeta y en el destacado (`PortadaProyecto` en `Tarjeta.jsx`), si la imagen de portada no carga,
enseñar las iniciales sobre superficie igual que cuando no hay portada (`onError`), en vez del icono de imagen rota del
navegador. (Evaluación de diseño del 5/11, punto 1.)" Se hace así: un hook `usePortada(p)` en `Tarjeta.jsx`, que usan
`PortadaProyecto` y `Destacado`, guarda la ruta cuyo `<img>` disparó `onError` y pinta las iniciales de siempre
mientras `p.portada` sea esa ruta; otro proyecto (otra ruta) vuelve a probar su imagen.

### D-21 · Contraste de la cabecera transparente sobre el héroe índigo · 2026-11-05 · vigente
Petición: "En la cabecera de la portada sobre el héroe índigo (`Cabecera.jsx` en su estado transparente, antes de
hacer scroll), los textos no tienen contraste suficiente: el subtítulo bajo el logo, los enlaces de navegación y el
selector de idioma usan `text-texto-3` (pensado para el fondo ónice) y sobre índigo `#6331FB` quedan apagados. Que
sobre el índigo lleguen a 4,5:1 (blanco pleno o `texto` con opacidad alta), sin tocar la cabecera fija (fondo
ónice), ni tamaños, ni disposición; en ES y EU igual." Se hace así:
- `Cabecera` gana la prop `sobreIndigo` (por defecto `false`); solo la pasa `Portada.jsx`. Galería y Entrar no cambian.
- Con `sobreIndigo` y en estado `'libre'`, el subtítulo, los enlaces inactivos, el botón de idioma inactivo y el ciclo
  del usuario pasan de `text-texto-3` (unos 2,6:1) a `text-texto/90` (unos 4,9:1 sobre `#6331FB`), con
  `hover:text-texto` para que el hover se siga notando. No `/85`: da unos 4,47:1.
- En `fija` y `saliendo` (fondo ónice) siguen en `text-texto-3`. Se aplica en todos los anchos: en móvil el héroe no
  sube bajo la cabecera, pero sobre ónice `texto/90` contrasta aún más.

### D-20 · El destacado de la portada como hero section · 2026-11-05 · vigente
"Rehacer el bloque "Proyecto destacado" de la portada […] como una hero section memorable, no como una tarjeta más",
más alto, con la portada del proyecto dominando el bloque y el texto encima, un efecto de React Bits, mucha más
variedad de tamaños de texto y los botones menos llamativos:
- **Imagen a sangre, texto encima**: `Destacado` (`Tarjeta.jsx`) deja las dos columnas; la foto cubre todo el bloque
  (`min-h-[min(80vh,720px)]`, 560 px en móvil) y el texto va abajo a la izquierda sobre un degradado de ónice. Sin
  portada propia, fondo `superficie-2` con las iniciales enormes en índigo claro. La foto ya no es un enlace (no hay
  enlaces anidados: el título y "Ver proyecto" llevan a la landing); `PortadaProyecto` y `BotonesProyecto` pierden su
  variante `grande`.
- **Escala**: título en Impact a `clamp(48px,7vw,112px)` que parte palabras antes que desbordar; la cifra de
  reacciones en Impact grande y menta con "reacciones en total" pequeño al lado (clave nueva
  `reacciones_total_texto`, para que el elemento siga diciendo exactamente `reacciones_total`); resumen a 19 px y
  60 ch; equipo y ciclo en mono de 12 px en mayúsculas.
- **Efecto**: sigue el `SpotlightCard` (brillo del borde) y sobre la foto va `Noise`, el mismo grano del héroe índigo,
  quieto con `prefers-reduced-motion`. Ningún componente de React Bits nuevo ni modificado.
- **Acciones**: "Ver proyecto" es la única en menta; "Vídeo · 5 min" y "Código" pasan a enlaces discretos de 44 px y
  "Vídeo pendiente" a texto atenuado. La galería no cambia.

### D-19 · Medidas de seguridad de la evaluación del 5-11 · 2026-11-05 · vigente
"aplica las medidas de seguridad", tras la evaluación hecha antes de subir el repo (sin secretos ni datos en el
histórico; cuatro riesgos de diseño):
- **Landings en sandbox**: `apps/proyectos/web/nginx.conf` manda `Content-Security-Policy: sandbox …` sin
  `allow-same-origin` en `/p/`. El HTML y JS del alumnado deja de compartir origen con la web y la API: no ve la
  cookie de sesión, no puede reaccionar ni cerrar sesión en nombre de quien lo visita (las reacciones deciden la
  portada) ni usar `localStorage`. Avisado en `proyectos/LEEME.md`.
- **`validar-pr.yml` sin inyección**: las salidas derivadas de los nombres de fichero de la PR entran al paso "Solo
  tu carpeta" por `env` y no interpoladas en el shell; delimitador aleatorio en `GITHUB_OUTPUT`. Y `main`
  protegida en GitHub: el check `comprobar` es obligatorio para las PR (los administradores pueden seguir
  haciendo push directo; si no, las fusiones de la fábrica no entrarían).
- **IP real en la API**: el nginx de la web usa `set_real_ip_from 172.16.0.0/12` + `real_ip_header X-Real-IP`,
  así el límite de diez intentos de login por IP es por visitante y no por todo el centro; solo se cree la cabecera
  cuando viene de la red de Docker (el proxy), no si alguien entra directo por el :8080.
- **Clave de admin en tiempo constante** (`timingSafeEqual`), como ya se hacía con contraseñas y firmas.
- Queda documentado y sin hacer: TLS (la cookie sin `Secure`) antes de abrir la web fuera de la VPN.

### D-18 · Sin filete en la costura del héroe con el destacado · 2026-11-05 · vigente
Mikel, en el backlog: "La costura entre el héroe de la portada y la sección "Proyecto destacado" (`Portada.jsx`) sigue
marcada por una línea sólida de lado a lado: el filete `border-t border-blanco/30` de la fila de cifras cruza las patas
desvanecidas de la mascota y señala el corte; desde que la mascota está más abajo queda peor. Quitar esa línea (o
sustituirla por espacio o un escalón de tono)". La fila de cifras pierde el filete y se separa solo con espacio (`pt-6`)
para que mascota, héroe y ónice se fundan: el degradado ya acaba en ónice opaco, así que un escalón de tono añadiría
otro corte. No cambian el degradado, ni la mascota (posición, `Magnet`, máscara), ni los filetes de la lista del héroe.

### D-17 · Portada como la referencia: campo índigo plano y título partido · 2026-11-05 · vigente
Mikel manda una captura (WhatsApp, 5/11 14:43) con la paleta de D-04 y una portada que le gusta ("una página web de
ejemplo con los colores que quiero y un estilo de página principal que me gusta"): héroe de índigo eléctrico plano,
título enorme en condensada partido a los dos lados de un retrato en duotono, una palabra en serif itálica por línea,
botón menta en píldora, lista corta con filetes a la derecha y fila de logos abajo. Se aplica así:
- **Colores**: vuelven los valores de D-04 para fondo, superficies y bordes (ónice `#01010D`…); D-15 queda solo en
  la menta (`#70FBB7`, más saturada). Lo que faltaba de azul no era el fondo sino un campo índigo grande: el héroe.
- **Héroe**: `bg-indigo` plano, sin degradado (sustituye a D-09) y sin LiquidEther (sale de la lista de D-07; el
  fichero se queda en `reactbits/` por si vuelve). Título partido: "PROYECTOS / *intermodulares*" a la izquierda y
  "26·27 / *Zornotza LHII*" a la derecha (Impact + Instrument Serif itálica, Google Fonts; el `h1` sigue siendo
  "Proyectos intermodulares 26-27", D-05, en `sr-only` (sustituido por D-33)). En medio, la portada del proyecto destacado teñida de
  índigo con `mix-blend-luminosity` y una máscara radial: la foto cambia en cada visita, como el destacado.
  Debajo, la entradilla y los dos botones (textos de D-05), la lista de lo que se pide a cada grupo (`hero_1..4`) y
  las cifras como fila de cierre. BlurText deja de usarse en la portada.
- **Botones en píldora** (`rounded-full`) en toda la web, como los chips y las reacciones; variante `claro` (borde
  blanco) para el índigo.
- La captura no entra en el repo (es una pantalla de un vídeo ajeno con una persona); queda en Descargas de Mikel.
- Segunda vuelta, con la primera versión a la vista: "las secciones de héroes quedan muy poco memorables, tienen poca
  altura, las imágenes no se están integrando bien y el texto tampoco se ve bien porque las letras de Impact están
  demasiado juntas y brillan mucho". Héroe a pantalla completa (`100vh` menos la cabecera), título a 9,5 vw con
  `tracking 0.03em` y blanco al 90 %, la foto grande detrás del título (46 vw, máscara radial amplia, las letras pisan
  sus bordes), tracking global de h1-h3 a 0.025em, y la franja de la galería a 46 vh con su título a tamaño de
  portada. El job del backlog que pedía bajar esa franja a la mitad se retira: Mikel decide lo contrario.
- Tercera vuelta: "Reemplaza la imagen esa por la de img/patata y agrega un par de gradientes onyx desde abajo, ahora
  se ve azul plano la página principal", "que no tiene sentido que esté ahí". La foto del destacado sale del héroe;
  en su lugar, la mascota `img/patata.png` (recorte 3D con fondo transparente, ya en índigo y menta; copiada a
  `apps/proyectos/web/public/img/`), sin máscara ni mezcla, detrás del título. Y dos degradados de ónice desde
  abajo (uno vertical y otro radial desde la esquina inferior izquierda): la regla "sin degradado" de arriba queda
  anulada por Mikel. El PNG pesa 890 KB; conviene pasarlo a WebP cuando se cierre la mascota. Mikel manda después otro recorte
  ("reemplaza por esta", mismas medidas, 748 KB), que sustituye al anterior.
- Cabecera: "haz que la cabecera sea transparente y cuando deje de verse por el scroll esta aparece desde arriba con
  una animación, ease-in", "al volver a subir esta desaparece y deja ver la cabecera transparente". `Cabecera.jsx`
  escucha el scroll: en reposo es transparente y el héroe sube hasta debajo (`-mt-20 pt-20` en escritorio); pasada
  su altura, la misma cabecera se vuelve fija con fondo ónice y entra con `animate-bajar` (0,35 s, ease-in; sin
  animación con `prefers-reduced-motion`), dejando un hueco de su alto para que la página no salte; al volver arriba
  deja de ser fija y vuelve la transparente.
- Cuarta vuelta, con las capturas a la vista: "Las partes no se funden bien" (la costura entre el héroe y la sección
  siguiente). El degradado vertical acababa en ónice al 92 %, con lo que la última fila del héroe quedaba violácea
  sobre el fondo ónice puro; ahora acaba en ónice opaco y el héroe se funde con la página.
- Quinta vuelta: "El gradiente está bien, que no sea lineal, pero la patata tiene que ser más grande y estar más
  abajo, casi fundiéndose con la parte negra (…) casi el doble grande". El degradado vertical pasa a curva en S (seis
  paradas: arranca despacio, acelera en el centro, remata en ónice opaco). La mascota deja de centrarse en el bloque
  del título: ocupa el alto del héroe (`100vh - 40px`, tope 1040 px, ancho automático), con la cola bajo la
  cabecera transparente y las patas en la zona oscura, justo encima de la fila de cifras. A 1080p mide 832 px de
  ancho (1,8 veces los 460 de antes); a 900 px de alto, 688. En móvil no cambia. Después, "Mueven un poco más
  abajo": 64 px más abajo, y la fila de cifras baja otros 64 (`md:mt-16`) para que las patas no la pisen.
- Sexta vuelta: "agrega alguno de los efectos de React Bits sin afectar al mood o al tono general". Entran en la lista
  de D-07 dos componentes sin dependencias, copiados de `src/tailwind/` del repo: **Noise** (grano de película sobre
  el héroe, `soft-light` al 14 %, 12 fps, quieto con `prefers-reduced-motion`: textura sin cambiar el color) y
  **Magnet** alrededor de la mascota (se desplaza hasta 28 px hacia el cursor, sin inclinación 3D: "La imagen se ha
  deformado"; nada en táctil ni con
  reduced-motion). SplitText se descarta porque pide `@gsap/react`, que no está instalado.
- Séptima vuelta: "Más grande y más abajo la imagen y no deformarla". La deformación era real: al envolverla en Magnet,
  la caja del envoltorio salía más estrecha que la imagen y el `max-width: 100%` del preflight de Tailwind la
  aplastaba en horizontal (la altura estaba fijada). Ahora la mascota se posiciona respecto al contenedor del héroe
  (`inset-0`, centrada con flex), con el alto en cadena hasta la imagen (`h-full`), `max-w-none` y ancho automático:
  ocupa todo el alto del héroe, cola bajo la cabecera y patas en el borde inferior, por detrás de la fila de cifras
  (`relative`, sin el margen extra de la vuelta anterior). La capa de la mascota no recibe el puntero. El test
  "Enséñame otro" espera al destacado antes de leer el primer `h3`: leía a veces una tendencia y fallaba al azar.
  Después, "Mueve la patata hacia abajo un poquito, muy poco, lo justo para que se fundan las patas": 40 px más abajo
  (`top-10 -bottom-10`) y una máscara (`mask-b-from-80%`) que desvanece el 20 % inferior de la mascota: las patas se
  funden con el ónice en vez de cortarse en el borde del héroe, y las cifras se leen mejor encima.
- Octava vuelta: "La barra de menú, igual que aparece, tiene que desaparecer con una animación, y esta tiene que
  ser más sutil". La cabecera fija pasa por tres estados (`libre`, `fija`, `saliendo`): al volver arriba sale con
  `animate-subir` (la inversa de la entrada) y al acabar vuelve a ser la transparente. Las dos animaciones se
  acortan a 12 px con fundido (0,28 s la entrada, 0,22 s la salida, ease-in las dos); con `prefers-reduced-motion`
  duran 0,01 ms en vez de anularse, para que `animationend` siga disparándose.

### D-16 · La fábrica completa, según la guía del boilerplate · 2026-11-05 · vigente
"Integrame bien la factory mira en factory boilerplate", "asi es como tienes que hacerlo". Se sigue §11 de
`DOCUMENTACION.md` ("Instalación en tu proyecto") y SCAFFOLD §3.2 (app existente) tomando como referencia
`origin/main` de `mikeldalmauc/factory-boilerplate` (el clon local iba cuatro commits por detrás; los agentes y la
skill `factory` del repo ya eran los de esa versión y no se tocan). Entran: `factory/dashboard/` nuevo (botones
"Aprobar y fusionar" y pausa, que escriben `factory/approvals/<job>` y `factory/PAUSED`), `factory/cron/factory-next.sh`
(fusiona lo aprobado y encadena `/factory next`; corre en Linux: servidor o contenedor), `docker/` (Dockerfile y
compose de la fábrica desatendida, con `REPO_DIR_NAME` por defecto `proyectos_intermodulares`), `factory/examples/`
(tres jobs de muestra para `--examples`), `factory-doc/DOCUMENTACION.md` y `DATOS.md`, y `factory/worktrees/` en
`.gitignore`. Quedan fuera a propósito `nuevo-proyecto` y `bin/nuevo-proyecto.sh` (crear un proyecto desde cero) y
las plantillas de SPEC y DECISIONS (ya existen los nuestros). Aprobar desde la interfaz requiere el cron en marcha;
sin cron, `/factory approve <id>` en una sesión abierta dentro del repo. Completa D-12.

### D-15 · Paleta con más azul, menos negro y la menta más saturada · 2026-11-05 · vigente
"los colores no me gustan, tiene poco azul y mucho negro y el verde tiene que ser ligerametne más saturado". El fondo
pasa de ónice casi negro (`#01010D`) a índigo profundo (`#0B0A36`) y las superficies y bordes suben en la misma
dirección (`#15134A`, `#1E1B5A`, `#2A2670`, `#332E7E`, `#5A54A8`); el degradado del héroe arranca en ese azul y
pasa por `#1E1570`; la menta pasa de `#88F9C0` a `#70FBB7` (un punto más saturada y menos pastel; su clara, a
`#8FFCC6`). El índigo eléctrico `#6331FB` y los textos no cambian. Los nombres de los tokens (`onice`, `menta`…) se
mantienen para no tocar los componentes. Cambiado también en favicon, `theme-color`, `portada-defecto.svg`, la
plantilla del alumnado y las tres landings de ejemplo, para que la landing no desentone al abrirla desde la tarjeta.
Sustituye los valores de D-04; la idea (una sola acción principal en menta) sigue.

### D-14 · Fotos de prueba en los proyectos de ejemplo · 2026-11-05 · vigente
"Añade unas imagenes de prueba para los proyectos de ejemplo": los tres ejemplos de `proyectos/` llevan una foto
real como `portada.jpg` (1200×750, menos de 110 KB cada una) en vez del `portada.svg` esquemático, y sus landings la
usan también. Son fotos de Unsplash servidas por picsum.photos (ids 160, 180 y 42; licencia Unsplash, sin atribución
obligatoria). `_plantilla/` conserva su `portada.svg` y `proyectos/LEEME.md` sigue valiendo tal cual.

### D-13 · Pruebas de extremo a extremo con Playwright en Docker · 2026-11-05 · vigente
"prueba la web con playwright tienes docker", "prepara multiples tests", "luego levántala aquí en local para que
vea cómo ha quedado". Carpeta `e2e/` con su propio `package.json` (solo `@playwright/test`, misma versión que la
imagen oficial `mcr.microsoft.com/playwright`): la web no gana dependencias (D-07). Las pruebas corren en un
contenedor unido a la red de la pila y atacan `http://proxy/proyectos/`, como un navegador real; en serie (las
reacciones son estado compartido) y con dos proyectos, escritorio y móvil (Pixel 7). Un setup importa las cuentas de
ejemplo con `CLAVE_ADMIN`, vacía las reacciones y guarda una sesión para no gastar el límite de 10 intentos por IP.
La primera pasada destapó un fallo que los tests unitarios no veían: `Desplazamiento` (`App.jsx`) devolvía el
resultado de `window.scrollTo` desde el `useEffect`; en jsdom es `undefined`, en Chromium no, y React lo ejecutaba
como limpieza al cambiar de página → `TypeError` y la app entera en negro al ir a `/entrar` o pulsar un ancla.
Corregido en la misma ronda, igual que el segundo que salió en móvil: al llegar a `/#publicar` desde otra página,
la lista de proyectos se pintaba después del scroll y empujaba el ancla (se acababa en el destacado); ahora
`Desplazamiento` recoloca el ancla mientras cambie la altura de la página durante dos segundos. Fallo conocido que
dejan documentado con `test.fail()`: una landing sin barra final
(`/proyectos/p/WG/x`) redirige sin el prefijo `/proyectos` y acaba en 404 (el `location /p/` de
`apps/proyectos/web/nginx.conf` no usa `X-Forwarded-Prefix`); arreglo pendiente de Mikel por ser zona de despliegue.

### D-12 · La fábrica va dentro del repo · 2026-11-05 · vigente
Agentes, skills (ponytail, thermo-nuclear) y `factory/` copiados de `mikeldalmauc/factory-boilerplate`, como en
mikels-core. Nivel ponytail `full`. Las carpetas de `proyectos/` quedan fuera de lo que la fábrica puede tocar.

### D-11 · Etiqueta de la tarjeta solo con el ciclo · 2026-11-05 · vigente
"quita la etiqueta de grado solo deja DAM DAW o MS": la insignia de cada tarjeta lleva solo `ciclo_nombre` (SMR, DAW,
DAM). El grado sigue saliendo de la carpeta del ciclo en la API por si hace falta.

### D-10 · Títulos en Impact · 2026-11-05 · vigente
"Esto no es IMPACT": todos los títulos (h1, h2, h3, cifras, iniciales) en Impact, peso 400, con Anton (Google Fonts)
como respaldo para Linux y Android. Sustituye a Syne. Texto IBM Plex Sans, etiquetas IBM Plex Mono.

### D-09 · Gradiente índigo en la portada · 2026-11-05 · vigente
"No estás metiendo electric indigo de fondo, crea un gradiente": la portada lleva `linear-gradient(135deg, #01010D,
#150C4A 45%, #6331FB)` debajo de la animación; el velo oscuro de la izquierda se mantiene por legibilidad.

### D-08 · Títulos de landing cortos · 2026-11-05 · vigente
"Demasiado texto para un título": el h1 de cada landing es una línea que dice qué resuelve; la plantilla lo indica.

### D-07 · Web en React con Tailwind y componentes de React Bits sin inventar ninguno · 2026-11-05 · vigente
"convierte la web en una de React", "No te inventes componentes", "Usa ponytail". React 19 + Vite 6 + Tailwind 4 +
react-router 7; componentes de React Bits (variante JS-Tailwind) copiados tal cual en `src/reactbits/` con su licencia
(MIT + Commons Clause): LiquidEther (portada), BlurText, CountUp, SpotlightCard, DotGrid (galería), Orb (login),
AnimatedContent. Chroma Current es de pago y no se copia; LiquidEther es el equivalente gratuito. Sustituye a la web
vanilla (HTML + JS sin dependencias).

### D-06 · Base `/proyectos/` fijada en la compilación · 2026-11-05 · vigente
El proxy quita el prefijo `/proyectos` y la web se compila con `base: '/proyectos/'` (`vite.config.js`); rutas
`/`, `/galeria`, `/entrar`, con redirección de los nombres antiguos (`proyectos.html`, `login.html`). Si la web cambia
de ruta en el proxy, se cambia la base y se reconstruye.

### D-05 · Portada: destacado al azar entre los diez más votados y tres tendencias · 2026-11-05 · vigente
Textos fijados por Mikel en el lienzo: "Proyecto destacado", "Tendencias", "Descubre los proyectos", "¿No has
publicado todavía tu proyecto?", h1 "Proyectos intermodulares 26-27". Botón "Enséñame otro" cambia el destacado sin
recargar.

### D-04 · Paleta ónice, índigo eléctrico y menta tropical · 2026-11-05 · vigente
Ónice `#01010D` y electric indigo `#6331FB` principales (mood), tropical mint `#88F9C0` como acento: una sola acción
principal (menta) por bloque. Logo oficial del centro en blanco sobre transparente.

### D-03 · Publicación por pull request y despliegue al fusionar · 2026-11-04 · vigente
Cada grupo copia `proyectos/_plantilla/` a `proyectos/<ciclo>/<slug>/` y abre una PR; `validar-pr.yml` comprueba solo
esa carpeta; al fusionar en `main`, `desplegar.yml` despliega por el bastión de Isard. El ciclo y el grado salen de la
carpeta, no de lo que escriba el alumno.

### D-02 · Servidor calcado de server_isard_som · 2026-11-04 · vigente
Ubuntu en IsardVDI, Docker Compose con `include`, proxy nginx con `resolver 127.0.0.11`, scripts idempotentes en
castellano, `.env.ejemplo` con `__ALEATORIA__`, sin configurar red (bastión y WireGuard ya existen).

### D-01 · API Node sin dependencias y datos en JSON · 2026-11-04 · vigente
Proyectos leídos de las carpetas (no hay BD); usuarios (scrypt) y reacciones en `datos/*.json`; sesión en cookie HMAC;
administración con `X-Clave-Admin` desde `admin.sh`. Nadie reacciona a su propio proyecto (`autores`).
