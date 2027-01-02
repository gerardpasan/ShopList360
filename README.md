# ShopList360 by GpM1978

**ShopList360** forma parte de **[Appsis360](https://appsis360.com)**, el catálogo de apps de Gerard Pasan Mora.

Usar la app: [shoplist360.appsis360.com](https://shoplist360.appsis360.com) · Ficha y capturas: [appsis360.com/apps/shoplist360/](https://appsis360.com/apps/shoplist360/) · Manual: [appsis360.com/apps/shoplist360/manual/](https://appsis360.com/apps/shoplist360/manual/)

La lista de la compra compartida de la familia. Hermana de StatBench360 y Time360.

- **Compra semanal**: la lista de siempre. Se añaden productos, se tachan al comprarlos y lo comprado se puede retirar de la lista sin perderlo.
- **Cesta especial**: para algo concreto (regalos de Navidad, una fiesta, un viaje). Cada producto puede tener asignado quién lo compra; se cierra al acabar y queda guardada.
- **Grupos**: familia, piso, amigos, hermanos… Cada cesta se comparte con **un solo grupo** (o es privada) y solo las personas de ese grupo la ven.
- **Gastos y reparto** opcional en cada cesta: precios, totales por persona y quién paga a quién.
- Cada acción queda registrada: quién añadió, quién compró, cuándo y a qué precio.
- Funciona **sin cobertura** y se instala en el móvil como una app.

**Versión actual: v58 (02/01/2027).** Aparece en el pie de la app.

---

## Historial de versiones

### v58 · 02/01/2027 · Al quitar a alguien, el grupo cambia de clave
- Quien quita (o pulsa **Grupos → Seguridad del grupo → Cambiar la clave**) genera una clave nueva y la deja cifrada para el móvil de cada miembro que sigue; la antigua solo devuelve ese aviso. Pasan a la nueva todos los cambios, fotos y códigos de Siri; los enlaces «solo ver» se anulan.
- Servidor: `supabase-renovar.sql` (tabla `sl360_renovados`, función `sl360_renovar`, y topes por conexión en `sl360_push` y `sl360_foto_subir`).

### v57 · 02/01/2027 · Foto del ticket y álbum del viaje
- **Foto del ticket en cada gasto de viaje:** toca el gasto → **Hacer o elegir foto**. La app la **reduce antes de subirla** (como mucho unos 280 KB; una foto de móvil de 7 MB queda en unos 220 KB). La ve todo el grupo tocando el gasto (icono de cámara en la lista) y también quien tenga el enlace **Compartir para ver** («Ver ticket»). Se puede **cambiar** o **quitar**.
- **Álbum del viaje:** en **Datos de la cesta** de un viaje, campo para pegar el enlace de un álbum compartido (Google Fotos, iCloud…). Sale como botón **Álbum de fotos del viaje** en el viaje y en el enlace para ver. Solo admite enlaces `https://`.
- **Límites** (la base de datos gratuita es de 500 MB y se comparte con Time360): 100 fotos por viaje, 25 MB por grupo, 150 MB en total. Se necesita conexión para subir y ver las fotos.
- **Borrado automático** (tarea diaria): fotos de viajes eliminados, de gastos eliminados hace más de 7 días y de viajes cerrados hace más de 90 días.
- **Privacidad:** las fotos se guardan en el servidor **sin cifrar**, como el resto de datos del grupo. Solo se pueden pedir con el código del grupo o con el enlace «Compartir para ver» de ese viaje; la tabla no se puede leer directamente.
- No disponible en viajes privados («Solo yo») ni en el modo de ejemplo.
- Servidor (ya aplicado en GpMTracker): tabla `sl360_fotos`; funciones `sl360_foto_subir` (valida que sea una imagen JPEG/WebP en base64 y su tamaño), `sl360_foto_bajar`, `sl360_foto_borrar`, `sl360_ver_foto` y `sl360_fotos_limpiar` (interna, la llama `sl360_limpiar_inactivos`). Copia en `supabase-fotos.sql`. Probado en una transacción deshecha: texto que no es imagen, foto enorme, otro grupo, enlace de otra cesta y limpieza.

### v56 · 01/01/2027 · Enlaces de invitación cortos
- Los enlaces para invitar a un grupo o a una cesta pasan de más de 200 caracteres a unos **70**: `https://shoplist360.appsis360.com/#unir=SL3.<grupo>` (y `.<cesta>` si es para una cesta). Antes llevaban dentro el nombre del grupo y la conexión al servidor.
- El nombre del grupo (y de la cesta) se pide al abrir el enlace (función `sl360_inv_info`, con el código del grupo; no da acceso nuevo, porque quien tiene ese código ya puede leer el grupo). Si el grupo no existe, la app avisa de que la invitación no es válida. Sin conexión sale «Grupo» y el nombre llega al sincronizar.
- Al abrir un enlace de cesta, la pantalla dice «Para la cesta «…»» y, al unirse, va directa a ella.
- **Los enlaces largos ya enviados siguen funcionando.** Si el grupo usa otro servidor (Avanzado), se sigue usando el enlace largo.
- «Pegar invitación» reconoce también los enlaces cortos dentro de un mensaje.

### v55 · 01/01/2027 · Compartir un viaje para verlo sin la app
- En un viaje: **⋯ → Compartir para ver → Crear enlace**, y se envía por WhatsApp o se copia. Pensado para las personas sin app del viaje.
- Quien abre el enlace (móvil u ordenador, **sin instalar nada**) ve el viaje **al día**: total, reparto (cuánto le toca a cada uno y quién paga a quién) y los gastos por día con quién pagó. Se actualiza cada 30 segundos y al volver a la pestaña. **No puede cambiar nada.** Abajo, una invitación a conocer ShopList360.
- En ese modo la app **no lee ni guarda nada** en el móvil de quien lo abre (aunque tenga ShopList360 con sus datos).
- **Seguridad:** el enlace solo deja ver ese viaje; en el servidor se guarda solo la huella del código; no devuelve el código del grupo ni claves, ni avisos ni invitaciones. Se puede **anular** y caduca 2 meses después de cerrar el viaje. Si el viaje se elimina, deja de verse.
- Servidor (ya aplicado en GpMTracker): tabla `sl360_ver`, funciones `sl360_ver_alta`, `sl360_ver_baja` (comprueban el código del grupo) y `sl360_ver_datos` (con el código del enlace). `sl360_limpiar_inactivos` borra también estos enlaces. Copia en `supabase-ver.sql`. Probado en una transacción deshecha (otra cesta, avisos, claves y código del grupo no salen; caducidad; anular).

### v54 · 28/12/2026 · Recordatorios activados por defecto
- `cfg.temporada` vale por defecto «sí» (`tempOn()`); solo se apaga si la persona lo desmarca o dice «No, gracias». La pregunta tras la primera cesta solo sale si aún no se han permitido los avisos.

### v53 · 27/12/2026 · Recetas típicas
- 64 recetas regionales en `RECETAS` (todas las de `platos.js`). `#plato=` admite el nombre o su slug.
- Recordatorios de temporada: 11 avisos de «plato del mes» (`sl360_temporada.plato`), elegidos en la base de datos según la zona (`sl360_push_subs.zona`, la que se elige en Recetas) con `sl360_plato_hoy` y la tabla `sl360_platos` (`supabase-platos.sql`).
- jsPDF sale de `index.html` a `jspdf.js` y se carga al abrir «Enviar» (la página pasa de 783 KB a 420 KB y Google deja de ver «/Popup», «/FontBBox»… como enlaces).

### v52 · 27/12/2026 · Platos típicos
- `platos.js`: platos típicos por época y por zona (16 zonas, elegidas en Recetas y guardadas en el móvil; Canarias se detecta por la zona horaria). El saludo propone uno con un enlace discreto «Buscar la receta» (`#plato=`), que abre el recetario o deja la búsqueda preparada.
- Saludo sin botones (el de «Ver mis cestas» no hacía nada en la propia pantalla de cestas). `saludo360.js` admite `extra` (frases calculadas) y `l` (enlace discreto).

### v51 · 27/12/2026 · Recordatorios de temporada
- Interruptor «Recordatorios de temporada» en Grupos → Avisos en el móvil, apagado por defecto. Se ofrece una vez tras crear una cesta.
- Hasta 10 avisos al año (dos por ocasión: uno con margen y otro de recordatorio), a las 11:00, separados 6 días como mínimo y nunca a quien ha usado la app en los 3 últimos días. Textos y fechas en la tabla `sl360_temporada`.
- `#nueva` abre directamente «Nueva cesta».

### v50 · 27/12/2026 · Saludo del inicio
- Saludo que cambia según la hora, el día y las fechas señaladas (`saludo360.js`, frases en `saludos.js`).

### v49 · 27/12/2026 · Viajes con PayList360
- `#viaje=Nombre&f=AAAA-MM-DD` abre el formulario de una cesta de Gastos de viaje con el nombre, la fecha y un grupo ya puestos. No crea nada sin que la persona pulse «Crear cesta». Si ya existe esa cesta, la abre. El texto se limpia y se limita a 60 caracteres.
- En una cesta de viaje sin gastos, una línea con enlace a PayList360 para reunir dinero antes de salir. Desaparece con el primer gasto.

### v48 · 27/12/2026 · Pie más corto
- Se retira «Letra grande» y el pie se acorta para que quepa en móviles pequeños.

### v47 · 27/12/2026 · Letra grande
- Tamaño de letra (normal, grande o muy grande) en la ventana 🎨 y en el enlace «Letra grande» del pie.

### v46 · 26/12/2026 · Categorías de cestas
- **Cada cesta especial tiene una categoría:** Recetas, Regalos, Fiestas y celebraciones, Viajes, Casa u Otras, o una propia con **+ Nueva…** (máx. 24 letras). Se elige al crear la cesta o en **Datos de la cesta**, y se comparte con el grupo (campo `cat` en `cesta.crear` / `cesta.editar`).
- **Pantalla Cestas agrupada:** «Compra semanal» y después una sección por categoría (en ese orden, las propias por orden alfabético y «Otras» al final). Cada sección **se pliega y despliega** tocando su título; se recuerda en cada móvil.
- **Botón de filtro en la cabecera** (el embudo, junto a la campana; solo en Cestas y si hay algo que filtrar): abre un panel con **Tipo** (compra semanal y cada categoría, con su número) y **Grupo**. Con un filtro puesto, el botón lleva un punto y bajo «+ Nueva cesta» sale una línea «Viendo: Regalos · Hermanos» con **Ver todas**. Así los filtros no ocupan sitio en la pantalla.
- Las cestas creadas antes se colocan solas según su nombre u ocasión (viajes → Viajes, recetas → Recetas, Navidad o cumpleaños → Regalos, barbacoa o cena → Fiestas…). Al elegir una categoría a mano, se guarda para todos.
- Las cestas que se crean desde **Recetas** van a «Recetas»; los viajes, a «Viajes» si no eliges otra.
- Incluye la v45 de Gerard (paletas de colores). Con cinco botones en la cabecera (colores, filtro, campana, compartir y descargar), en móviles estrechos los botones se hacen un poco más pequeños para que quepan.

### v45 · 25/12/2026 · Paletas de colores
- Botón 🎨 en la cabecera para elegir paleta: Original, Mercado, Lavanda y Noche (`colores360.js`). Los colores fijos del CSS pasan a variables `--kN` para que cada paleta los controle.

### v44 · 25/12/2026 · Siri: un código por persona, también en cestas privadas
- **El atajo se configura una sola vez.** El código ya no va unido a una cesta: es tuyo en ese grupo y vale para todas sus cestas.
- En **⋯ → Añadir con Siri / reloj** eliges **a qué cesta van los productos de Siri** (por defecto, la compra semanal). Se cambia con un toque, sin tocar el atajo.
- Si esa cesta se elimina o se cierra, los productos van a la compra semanal más reciente del grupo y el código sigue valiendo. Si no hay ninguna cesta abierta, Siri lo dice.
- Preparado el botón **«Añadir el atajo a mi iPhone»**: copia tu código y abre el atajo compartido (iCloud), que lo pide al instalarse. Aparecerá cuando se ponga el enlace del atajo en `SIRI_ATAJO`. Mientras, salen los pasos para crearlo a mano.
- Los códigos de la v41 (uno por cesta) se convierten solos.
- **Siri también en las cestas privadas.** Como no salen del móvil, el código privado guarda solo la clave pública de tu móvil: lo que dictas se **cifra para tu móvil** (ECDH P-256 + AES-GCM, como las invitaciones), espera en un buzón del servidor sin que nadie pueda leerlo y, al abrir la app, se añade a la cesta privada elegida y se borra del servidor. Lo no recogido en 14 días se borra. Siri responde «Apuntado para tu lista privada: …».
- Para grupo y privadas hay códigos distintos: si quieres las dos, se añade el atajo dos veces con nombres distintos («A la compra» y «A lo mío»).
- Sigue sin estar en los viajes (cada gasto necesita importe, moneda y quién pagó).
- Servidor (ya aplicado en GpMTracker): tabla `sl360_voz_buzon` y funciones `sl360_voz_alta_priv`, `sl360_voz_recoger`, `sl360_voz_borrar`, `sl360_voz_baja_priv` (públicas, con el código) y `sl360_voz_priv_pub`, `sl360_voz_buzon_add` (solo servicio); nuevas `sl360_voz_cesta` (cambiar la cesta, comprueba el código del grupo) y `sl360_voz_cesta_ok` (interna); `sl360_voz_add` elige la cesta y ya no anula el código si se elimina la cesta. Probado en una transacción deshecha; lo privado, de punta a punta contra el servidor real (cifrado, buzón, descifrado con la clave del móvil y borrado).

### v43 · 25/12/2026 · Borrado de grupos inactivos
- Un grupo se borra del servidor tras 18 meses sin ningún cambio (tarea diaria `sl360-inactivos`, función `sl360_limpiar_inactivos`). Mientras se use, se conservan todas sus cestas.

### v42 · 25/12/2026 · Privacidad a la vista
- Enlace «Privacidad» en el pie con el compromiso de privacidad y lo que guarda la app (`privacidad360.js`).

### v41 · 25/12/2026 · Añadir con Siri (Apple Watch, iPhone, CarPlay, HomePod)
- **«Oye Siri, a la compra»** → dictas «leche, dos docenas de huevos y tomates» → se añade a la cesta para todo el grupo, con el aviso al móvil de siempre. Funciona en el Apple Watch, el iPhone, CarPlay y HomePod.
- Dentro de una cesta compartida: **⋯ → Añadir con Siri / reloj → Crear mi código**, y los pasos para crear el atajo «A la compra» en la app Atajos (una vez): Dictar texto → Obtener contenido de URL (POST, JSON con `codigo` y `texto`) → Mostrar resultado. Siri responde «Añadido a «Compra casa»: Leche, Huevos (2 docenas).»
- **El código solo sirve para añadir productos a esa cesta**: no deja ver la lista ni borrar nada. Se puede **anular** desde la misma pantalla. Deja de valer solo si se elimina la cesta o si quien lo creó sale del grupo o lo quitan.
- Separa los productos igual que el dictado de la app (comas, «y», cantidades en número o en palabras, docenas, kilos…).
- En la Actividad sale «Gerard con Siri añadió …».
- No disponible en cestas privadas (no están en el servidor), en viajes ni en el modo de ejemplo. Necesita conexión.
- Android / Wear OS: se puede hacer con una app de atajos web (POST con `codigo` y `texto`).
- **Servidor (ya aplicado en GpMTracker):** tabla `sl360_voz` (guarda solo la **huella SHA-256** del código, RLS sin acceso directo), funciones `sl360_voz_alta` y `sl360_voz_baja` (comprueban el código del grupo), `sl360_voz_add` (solo con la clave de servicio) y función `sl360-voz` (sin JWT; valida tamaño y formato y responde en texto para Siri). Límites: 20 productos por vez, 80 por código y día, 30 códigos activos por grupo y los mismos topes por grupo y totales que `sl360_push`. Sin guardar la IP. Copias en `supabase-voz.sql` y `sl360-voz-index.ts`.
- Probado contra el servidor real (en una transacción deshecha): código falso, más de 20 productos, persona quitada del grupo, anular con otro grupo, y que la clave pública no pueda leer la tabla ni añadir directamente.

### v40 · 24/12/2026 · Avisos de actualización y novedades
- Al entrar después de una actualización, la app lo dice y enseña las novedades con «Ver novedades» (archivo `novedades.json`).
- Si sale una versión nueva con la app abierta, avisa sin recargar; se actualiza al tocar «Actualizar».

### v39 · 23/12/2026 · Arreglo: tocar un aviso no abría la app
- Fallo de la v36: con la app abierta en segundo plano, al tocar un aviso se intentaba primero llevarla a la cesta y después traerla al frente; ese segundo paso podía fallar y entonces no se abría nada.
- Ahora se trae la app al frente primero y después se le dice a qué cesta ir, sin recargarla (y sincroniza al momento). Si la app no está abierta, se abre directamente en la cesta. Si algo falla, se abre igualmente: tocar un aviso siempre abre algo.

### v38 · 23/12/2026 · No contar este dispositivo
- Cinco toques seguidos en el número de versión activan o desactivan el contador de uso en ese dispositivo.

### v37 · 23/12/2026 · Aviso de «icono de la dirección antigua»
- Quien instaló la app cuando estaba en github.io tiene un icono que abre la dirección nueva con una barra arriba (con una ✕). Para el móvil, la app de **shoplist360.appsis360.com** no está instalada, así que **los avisos se abren en Chrome** y salía «Ábrelo desde la app» sin abrir la cesta.
- Ahora, si en esa pantalla del navegador hay datos tuyos y el móvil ofrece instalar la app, se explica: «Tu icono de ShopList360 es de la dirección antigua», con el botón **Instalar ShopList360**. Al instalar dice que abras el icono nuevo, quites el antiguo y revises los avisos. Las cestas y el nombre se conservan (Chrome guarda los datos de la dirección, no del icono).
- A una persona nueva (sin datos) se le sigue enseñando la pantalla normal de instalar.

### v36 · 22/12/2026 · Los avisos abren la cesta en la app
- Incluye el **contador de uso anónimo** que añadió Gerard (visitas, instalaciones y aperturas, función `uso360_sumar`). `recalcular-csp.py` ahora también cuenta los scripts con atributos, como el del contador (`<script data-app="…">`); antes se habría quedado fuera de la CSP y el navegador lo habría bloqueado.
- **Arreglo:** al tocar un aviso del móvil (por ejemplo «Marina ha hecho un cambio en «Compra casa»»), a veces se abría una pestaña vieja del navegador con la pantalla «Instala la app / compartir», en lugar de la app con la cesta.
  - Causa: si en Chrome quedaba abierta alguna pestaña de ShopList360 (por ejemplo, de una invitación de WhatsApp), el aviso la traía al frente a ella, aunque la app estuviera instalada.
  - Ahora cada ventana le dice al service worker si es la app instalada o una pestaña del navegador, y el aviso **solo usa la app instalada**: si está abierta, va a la cesta; si no, la abre directamente en esa cesta.
- Si aun así un aviso acaba en el navegador del móvil, la pantalla dice «Ábrelo desde la app» y, al abrir ShopList360 desde su icono (en las 24 horas siguientes), **va directa a la cesta del aviso**.

### v35 · 21/12/2026
- **Arreglo:** la tarjeta de cada cesta (en la lista de Cestas) mostraba también a personas que ya no están en el grupo, si habían añadido o comprado productos. Pasaba, por ejemplo, con quien entró de nuevo al cambiar a la dirección appsis360.com y después quitó su identidad antigua: salían dos veces. Ahora solo salen las personas que siguen en el grupo. Los productos y la Actividad no cambian.

### v34 · 20/12/2026
- **El micrófono para dictar pasa a la línea «+ Añadir producto»**, entre el texto y el ✓. Antes estaba en la cabecera de la cesta y, con la lista larga, había que subir para usarlo. Mientras escucha se pone oscuro y late suavemente; se vuelve a tocar (o **Terminar**) para parar.
- Se descartó fijar la cabecera de la cesta: en el móvil quitaría espacio a la lista, que ya tiene la cabecera de la app y las pestañas fijas.

### v33 · 19/12/2026 · Aviso personal al «Avisar a alguien del grupo»
- Al usar **Invitar → Avisar a alguien del grupo**, a esa persona le llega al móvil un aviso propio, **también con la app cerrada**: «📣 Aviso de Marta · Te avisa de la cesta «Cena viernes». Toca para abrirla.» Al tocarlo se abre esa cesta.
- **Solo le llega a quien marcas.** El resto del grupo ya no recibe el aviso genérico «Marta ha hecho un cambio» por ese aviso.
- Si la app está en segundo plano, el aviso que muestra la propia app tiene el mismo texto y la misma etiqueta que el del servidor, así que no sale repetido.
- En Supabase se actualizó la función `sl360_push_trabajo` (apartado 3b). Ya está aplicada; la copia está en `supabase-avisos.sql`.
- Quien recibe el aviso tiene que tener activados los avisos en el móvil (Grupos → Avisos en el móvil).

### v32 · 19/12/2026 · Arreglo de sincronización
- **Arreglado «Error al sincronizar»**: en algún móvil el registro local tenía cambios repetidos (el mismo cambio dos veces, por ejemplo al recuperar una copia de seguridad). Al enviar, una tanda de 200 cambios llevaba más de 200 filas y el servidor la rechazaba entera («demasiadas filas, máx. 200 por envío»); la app reintentaba lo mismo cada 15 s y se quedaba atascada.
  - Al abrir la app se quitan los cambios repetidos del registro local.
  - «Recuperar copia» ya no mete dos veces el mismo cambio.
  - Los envíos van en tandas de 150 como máximo y sin repetidos.
- No hay que hacer nada: al abrir la v32 con conexión, el móvil afectado envía lo pendiente solo y vuelve a «Al día».

### v31 · 18/12/2026
- **Nuevo mensaje al compartir la app** (botón de compartir de la cabecera o Grupos → Compartir la app). Explica para qué sirve: listas compartidas al momento, cestas para todo (cada una la ve solo quien elijas), gastos repartidos, añadir escribiendo o por voz, de una receta a la lista, avisos y sin cobertura. Añade «Gratis, sin anuncios y sin registrarse» y cómo instalarla (Chrome en Android, Safari en iPhone, botón «Descarga App»).
- Con formato de WhatsApp (negritas y ✅). En el ordenador se ve el mensaje antes de enviarlo, y «Copiar mensaje» copia el texto entero con el enlace.

### v30 · 18/12/2026 · Sugerencias y «Toca comprar»
- **«Comprados otras veces» baja a justo debajo de «Añadir producto»**, en dos líneas como mucho (sin deslizar a la derecha). El botón **Ver todos** va el primero y destacado.
- **«Ver todos» renovado**: buscador, orden por **Más comprados**, **Toca ya** o **A-Z**, cada producto con las veces que se ha comprado y cada cuánto, casillas para marcar varios y botón fijo abajo «Añadir N productos». La ✕ quita un producto de las sugerencias (se recupera abajo).
- **La app aprende cada cuánto compráis cada producto** en las cestas de **compra semanal** (no en las especiales ni en los viajes): con 3 compras o más, calcula el tiempo habitual entre compras (mediana de las últimas), lo compre quien lo compre del grupo.
- **Recuadro «Toca comprar»** bajo «Añadir producto»: lo que ya debería haberse comprado y no está en la lista, con «cada ~7 días · hace 9 días». Botón **+** para cada uno, **Añadir los N**, y **Ahora no** (lo esconde en tu móvil hasta el siguiente ciclo).
- **Aviso semanal al móvil, genérico**: «🛒 Ya toca hacer la compra: hay cosas que soléis comprar y aún no están en la lista». Sin nombrar productos. **Como mucho uno por semana**, a las 10:00, a partir del día en que empieza a tocar algo, y se repite semanalmente mientras siga faltando. Si ya está todo en la lista, no avisa.
  - Activado por defecto. Se quita en **Grupos → Avisos en el móvil → «Avisarme cuando toque hacer la compra»** (cada persona en su móvil).
  - Necesita los avisos con la app cerrada activados. Cada móvil programa sus propios avisos al abrir la app (se recalculan cada vez; deja programadas las 4 próximas semanas).
- Mejora interna: los avisos programados se envían al servidor de uno en uno, sin duplicados.

### v29 · 17/12/2026
- **Sugerencias al escribir, iguales en iPhone y Android**: al escribir en «Añadir producto» salen debajo hasta tres productos comprados otras veces («+ Leche 6»). Un toque y se añaden con su cantidad habitual, sin cerrar el teclado. No sugiere lo que ya está en la lista.
- Se quita la lista de autocompletado del navegador, que en iPhone aparecía como una ventana encima de la casilla.
- Funciona también con varios productos separados por comas: sugiere según lo último que escribes.

### v28 · 16/12/2026
- **Ayuda dentro de Recetas**: bloque «¿Cómo funciona?» arriba de la pestaña, con los 3 pasos (buscar, mandar la receta a la app, revisar y añadir). El paso 2 cambia según el móvil: en Android explica **Compartir → ShopList360**; en iPhone, **Compartir → Copiar** y **Pegar** en la app.
- Sale abierto hasta que se usa la primera receta; después queda plegado («Ver») para consultarlo cuando haga falta.

### v27 · 16/12/2026 · Recetas
- **Nueva pestaña Recetas**: de una receta a la lista de la compra, gratis (sin IA ni servicios de pago).
  1. **Busca en Internet**: escribes el plato y se abre Google con «receta …».
  2. **Trae la receta a la app**: en Android, desde la web de la receta, **Compartir → ShopList360** (la app aparece en la lista de compartir al instalar la v27). En iPhone u ordenador, copia el enlace y pégalo (botón **Pegar** o a mano). Vale el mensaje entero de WhatsApp.
  3. La app **lee los ingredientes** de la web, separa nombre y cantidad, **ajusta las cantidades a las personas** que elijas, desmarca lo que suele haber en casa (sal, aceite, agua…) y avisa de lo que ya está en la lista. Debajo de cada producto se ve la línea original de la receta.
  4. Eliges **cesta nueva** (con grupo y nombre, por ejemplo «Paella valenciana · 4 pers.») o una que ya exista. Cada producto lleva la nota «Para Paella valenciana».
- **Recetario sin conexión**: 38 platos habituales con cantidades para las personas que digas. Se filtra mientras escribes en el buscador.
- **Usadas hace poco**: las últimas recetas, para repetirlas con un toque (se guardan solo en el móvil).
- Dentro de una cesta: **⋯ → Añadir desde una receta**.
- Funciona con la mayoría de webs de recetas, porque publican sus ingredientes para Google en un formato estándar (schema.org «Recipe»). Algunas webs pequeñas o vídeos no lo traen: la app lo avisa.
- Servidor (ya aplicado en GpMTracker): función `sl360-receta-url`, que descarga la página y lee la ficha de receta, y cupo `sl360_web_cupo` (40 lecturas por grupo y 600 en total al día). Solo acepta webs públicas con https: bloquea direcciones IP, nombres internos y redes privadas, y revisa cada redirección; máximo 2,5 MB y 10 s por página. Copias en `sl360-receta-url-index.ts` y `supabase-recetas.sql`.
- Pestañas: Cestas · Recetas · Actividad · Grupos · Ayuda.

### v26 · 15/12/2026 · Estilo nuevo «Ticket salvia»
- **Aspecto claro, neutro y minimalista** (diseño elegido en el lienzo «ShopList360 · Estilo nuevo», opción D):
  - fondo gris verdoso claro, tarjetas blancas, texto casi negro y un único color de acento, el **verde salvia** (#2E6B55); el amarillo queda solo como punto de marca en el logo;
  - letra **Manrope** para el texto y **JetBrains Mono** (de máquina) para cantidades, precios, fechas y etiquetas en mayúsculas. Las dos van dentro de la app, así que se ven igual sin conexión.
- **La cesta es un ticket de súper**: hoja blanca con el borde de abajo recortado, separadores de guiones, casillas cuadradas en verde, la cantidad alineada a la derecha y lo comprado tachado en mayúsculas pequeñas.
- Cabecera clara con el nombre en letra de máquina, pestañas con el icono activo en una pastilla verde, ventanas blancas, avisos en gris oscuro.
- **Logo e iconos nuevos**: bolsa blanca con punto amarillo sobre verde salvia (iconos de instalación, iPhone y logo con el nombre).
- El **PDF** usa los mismos colores: cabecera salvia y separadores de guiones.
- Al actualizar, el icono del móvil puede tardar unos días en cambiar (lo decide el móvil). Si quieres verlo ya, **antes** guarda una copia (Grupos → Copias de seguridad → Guardar copia), porque las cestas privadas solo están en el móvil; después quita la app y vuelve a instalarla.

### v25 · 14/12/2026
- **Añadir como en Google Keep**: al final de «Por comprar» está la línea **+ Añadir producto**. Escribes, pulsas Intro y sigues con el siguiente sin salir del teclado.
  - Varios a la vez separados por comas («leche, pan, huevos»).
  - Ya no hay casilla de cantidad ni de nota al añadir. La cantidad se puede escribir en el texto («2 kg naranjas», «leche x3», «huevos 12») o ponerla después tocando el producto, como la nota y quién lo compra.
  - En las cestas con gastos sigue la casilla opcional de precio (€).
- **Dictar la compra a nivel de cesta**: micrófono arriba, junto a ⋯. Los productos **se van añadiendo mientras hablas**. Una barra abajo muestra lo añadido (con ✕ para quitar), avisa de lo que ya estaba y tiene el botón **Terminar**. Si el móvil corta el micrófono por una pausa, vuelve a escuchar solo; se para tras unos 45 segundos de silencio o al salir de la cesta.
- Los productos añadidos de golpe conservan su orden.
- «Lista para un plato» (proponer la compra a partir de un plato o una foto) se ha aparcado. En GpMTracker quedan instaladas, sin uso, la función `sl360-receta` y la tabla `sl360_ia_uso`; no hacen nada mientras no se configure `ANTHROPIC_API_KEY`.

### v24 · 14/12/2026
- **En el móvil, solo desde la app instalada.** Si un enlace (por ejemplo, una invitación de WhatsApp) se abre en el navegador del móvil, ya no deja usar la app ahí: explica cómo instalarla y abrirla. Así se evitan usuarios duplicados (navegador + app).
- La invitación se guarda y **aparece sola al abrir la app** (Android con Chrome). En iPhone: «Copiar invitación» y pegarla en la app (Grupos → Tengo una invitación).
- Si había datos en el navegador, ofrece «Guardar copia de mis datos» para recuperarlos en la app.
- El mensaje de invitación de WhatsApp explica que se usa desde la app.
- En el ordenador (navegador de escritorio) todo sigue igual.
- **Arreglo:** al elegir «Entre» en un gasto nuevo ya no se borra lo que habías escrito. En general, lo que estás escribiendo no se pierde cuando la app se actualiza sola (sincronización).
- **Nuevo formulario de gasto:** concepto en una línea; importe, moneda y botón amarillo **✓ Guardar** con texto; debajo, fecha, «Pagó» y «Entre». La píldora «Entre» se resalta si no es para todos.
- En la ficha del producto, el botón es **✓ Guardar** con texto (antes solo un ✓).

### v23 · 13/12/2026
- **Gastos solo de algunas personas** (cestas con reparto de gastos y viajes): en cada producto o gasto, «**Se reparte entre**» con una ficha por persona (incluidas las personas sin app). Desmarca a quien no deba pagarlo. **Si no se toca, se reparte entre todos** los que participan.
  - En los viajes, la píldora «**Entre: todos**» bajo la fila de añadir permite elegirlo antes de apuntar el gasto.
  - En la lista, esos gastos llevan una **etiqueta azul** con el número de personas (al pasar el dedo o el ratón se ve quiénes).
  - El reparto se calcula gasto a gasto: «Reparto por gasto… A cada uno le toca: …» y luego quién paga a quién. Si todos los gastos son de todos, sigue saliendo «Entre N personas: X cada una».
  - También en el texto de WhatsApp, en el PDF («Solo entre: …» en cada gasto y «Le toca: …») y en la Actividad («cambió entre quiénes se reparte …»).
- Comprobado: cena 60 € y taxi 10 € entre 4, copas 20 € solo entre Marta y Ana → a Marta y Ana les tocan 27,50 € y a Pau e Iris 17,50 €.

### v22 · 12/12/2026
- **Aviso cuando alguien nuevo se une a un grupo**:
  - Dentro de la app: mensaje «👋 Pau se ha unido a «Casa Puig» desde la cesta «Cena viernes»» y un **aviso verde** fijo arriba en Cestas y en Grupos, con «Ver» (va a la cesta o al grupo) y ✕ para quitarlo. Se guardan los últimos avisos durante 7 días.
  - En el móvil, aunque la app esté cerrada: aviso propio «👋 Nuevo en el grupo» (ya no se mezcla con «X ha hecho un cambio»).
  - Si entró con el enlace de una cesta, se indica la cesta. En la Actividad: «se unió al grupo … desde la cesta …».
  - No avisa cuando alguien que ya estaba vuelve a entrar desde otro móvil con «Soy …»; sí cuando vuelve después de salir o de que lo quitaran.
- También se avisa (en la app) cuando alguien añade a una **persona sin app** a una cesta.
- Servidor (ya aplicado en GpMTracker): `sl360_push_trabajo` envía el aviso de miembro nuevo; nueva función interna `sl360_push_grupo`.

### v21 · 12/12/2026
- **Notas visibles en la lista**: la nota de cada producto o gasto sale debajo del nombre, en gris y en una línea, sin tener que abrirlo.
- **Cabecera de la cesta en una sola franja**: botón para volver (←), nombre, y debajo el tipo, las personas y el grupo en pequeño. Los productos empiezan mucho más arriba.
- **Menú «⋯» en cada cesta**: Invitar, Enviar (PDF o WhatsApp), Recordatorio, Hacer copia, Más opciones y Eliminar cesta. Se cierra al tocar fuera o con Esc.
- **Ventana del producto**: botones con icono en una sola fila (✓ Guardar · Marcar comprado · recordatorio · papelera); en los gastos de viaje, «✓ Guardar» · recordatorio · papelera. Las ventanas se cierran con una ✕.
- **Sugerencias sin gastos de viaje**: «Comprados otras veces» y el autocompletado ya no proponen conceptos de los viajes (hotel, taxi…).

### v20 · 12/12/2026 · Revisión de seguridad
- **Enlaces trampa bloqueados**: hasta ahora, un enlace de invitación de tu grupo que apuntara a otro servidor hacía que la app se cambiara sola a ese servidor y subiera allí tus datos. Ahora la app **nunca cambia de servidor desde un enlace** (muestra un aviso) y solo acepta servidores `https://….supabase.co`.
- **Todo lo que llega de otros se valida**: cada evento del servidor se comprueba (forma, tamaño, identificadores) y se queda siempre en el grupo del que se descargó. Ya no se pueden colar eventos «privados» falsos ni identificadores como `__proto__`. Los colores solo pueden ser colores (`#rrggbb`).
- **Política de seguridad de contenidos (CSP)**: el navegador solo ejecuta los dos scripts exactos de la app (por su huella SHA-256), y solo deja conectar con Supabase y con el servicio de cambio de moneda. Aunque alguien lograra colar código, no se ejecutaría.
- **Servidor (ya aplicado en GpMTracker)**:
  - Límites en `sl360_push`: máximo 200 eventos por envío, 8 KB por evento, 600 por grupo y 3.000 en total cada 10 minutos, y la tabla se bloquea si supera 300 MB, para que nadie pueda llenar la base de datos que compartes con Time360.
  - Los avisos solo se pueden enviar a los servicios oficiales (Google, Mozilla, Apple, Microsoft), así nadie puede usar tu servidor para atacar otras webs.
  - Las funciones internas de los avisos ya no se pueden llamar con la clave pública.
  - Los recordatorios «solo a mí» van a la dirección de avisos secreta de tu móvil, no a tu identificador: nadie del grupo puede mandarte avisos falsos.
  - La función `sl360-push` solo acepta POST con el código correcto y no devuelve detalles de los errores.
- Los avisos solo pueden abrir pantallas de la propia app. Recordatorios para el calendario con caracteres especiales escapados.
- Nuevo apartado en Ayuda: «Seguridad y privacidad».
- Nuevo archivo `recalcular-csp.py` (ver «Publicar una versión nueva»).

### v19 · 11/12/2026
- **Listas compactas** (diseño aprobado en el lienzo «ShopList360 · Lista compacta»):
  - **Cada producto en una sola línea** de unos 42 px, frente a unos 70 antes: caben casi el doble sin hacer scroll.
  - En cada línea: círculo para tachar, nombre, cantidad en etiqueta amarilla, **reloj** si tiene recordatorio, icono de **nota** si la tiene, y **a quién está asignado** (inicial en color y nombre). En cestas con gastos, el **precio** a la derecha («—» si falta; «sin precio» en rojo si ya está comprado).
  - Comprados: más oscuros y tachados, con «Compró X». La sección «En el carro» se puede plegar.
  - La nota y el «añadido por…» se ven al tocar el producto.
- **Añadir en una fila**: producto, cantidad, precio (en cestas con gastos), micrófono y «+». El campo de nota aparece al empezar a escribir.
- **Menos espacio arriba**: los botones de la cesta en una fila que se desliza de lado; «Comprados otras veces» en una sola fila deslizable.
- **Viajes compactos**:
  - Resumen arriba con el total (o «Total provisional»), el número de gastos y personas, lo que falta por pasar a € y un botón «Reparto».
  - Para añadir: concepto, importe, moneda y «+» en una fila; la fecha y quién pagó, debajo en pequeño.
  - Gastos agrupados por día, con el total de cada día. Cada gasto en una línea: quién pagó, concepto, reloj o nota, el importe en € y debajo el original («96,00 £»).

### v18 · 11/12/2026
- **Avisos con la app cerrada** (Web Push): los recordatorios y los cambios de otras personas en tus listas llegan al móvil aunque la app esté cerrada, siempre que tenga conexión.
  - Se activan con **Activar avisos** (campana o Grupos → Avisos en el móvil). Si ya los tenías activados, la app se apunta sola al abrirla con internet (o pulsa «Activar avisos con la app cerrada»).
  - Recordatorios «a todo el grupo»: llegan a todos los móviles del grupo con avisos. «Solo a mí»: llegan a tus móviles (los que usan tu mismo nombre con «Soy …»).
  - Cambios: un solo aviso por grupo que se va actualizando («Ana ha hecho 3 cambios en «Compra semanal»»). No avisa de lo que haces tú; con la app delante no molesta.
  - En iPhone: solo con la app instalada en la pantalla de inicio (iOS 16.4 o posterior).
- Servidor instalado en **GpMTracker** (Supabase): tablas y funciones `sl360_push_*`, función `sl360-push` y una tarea que la lanza cada minuto. Copia de reinstalación en `supabase-avisos.sql`, `sl360-push-index.ts` y `sl360-push-webpush.ts`.

### v17 · 11/12/2026
- **Gastos de viaje**: al crear una Cesta especial se elige **Compra** o **Gastos de viaje** (y la moneda habitual del viaje). En un viaje se apuntan gastos, no productos: **concepto, importe, moneda, fecha y quién lo pagó**, sin cantidad. La lista se ordena por días.
- **Monedas y cambio a €**: si el gasto no es en euros, se pasa a € con el **tipo de cambio oficial del BCE** de la fecha del gasto (fin de semana o festivo: último día hábil anterior). Para monedas que el BCE no publica (peso argentino, dírham marroquí…) usa el cambio de su banco central. Se guarda el cambio usado, su fecha y la fuente.
  - Sin conexión el gasto se apunta igual con «Cambio pendiente» y se calcula solo al volver la conexión (o con «Calcular cambio»). El reparto final espera a que todo esté en €.
  - Tocando un gasto se ve el cambio aplicado y se puede poner el importe en € a mano (por ejemplo, lo que cobró el banco).
  - El reparto, el PDF y el texto de WhatsApp muestran el importe original y en €.
- **Recordatorios** con día y hora en cestas, productos y gastos (botón **⏰ Recordar**, ⏰ en el producto o en Más…). **Solo a mí** o **a todo el grupo**. Aparecen arriba en la cesta.
  - La app avisa (pantalla y aviso del móvil) si está abierta o en segundo plano.
  - Para que suene seguro con la app cerrada: **Calendario del móvil** (archivo de evento con alarma) o **Google Calendar**.
- Ayuda actualizada (apartados «Gastos de viaje y otras monedas» y «Recordatorios»).

### v16 · 10/12/2026
- **Personas sin app** en las cestas con gastos y reparto: en «Gastos y reparto», **+ Persona sin app** (la abuela, un amigo…). Solo cuenta en esa cesta; no recibe nada ni entra en el grupo.
  - Se le pueden **asignar productos** («Lo compra»), indicar que **lo pagó** ella y **incluirla en el reparto** («Quién participa»).
  - Al tachar un producto en una cesta con personas sin app, la app pregunta **quién lo pagó** (por defecto tú, o la persona sin app si el producto era suyo). Se puede cambiar después tocando el producto («Lo pagó»).
  - Se distingue con un círculo discontinuo y «(sin app)». Al añadirla se sugieren los nombres usados en otras cestas del mismo grupo.
  - Para quitarla: ✕ junto a su nombre (si tiene productos asignados o pagados, antes hay que cambiarlos).
  - Queda todo en la Actividad («Marta marcó Tarta como comprado · pagó Abuela Rosa»).

### v15 · 10/12/2026
- **Precio al añadir** en las cestas con gastos y reparto: junto a la nota sale la casilla «Precio €». No es obligatorio; si el producto ya tiene precio, al tacharlo no vuelve a preguntar.
- **Reparto final solo con todo con precio**: si algún producto que cuenta no tiene precio, se ve «Total provisional», el aviso «Faltan precios» y no se muestra «quién paga a quién» ni el botón «Enviar reparto».
  - Botón **Poner precios**: lista lo que falta para rellenarlo de una vez, con **«Los vacíos a 0»**.
  - Los productos comprados sin precio llevan la etiqueta roja «Sin precio».
  - Al **cerrar** una cesta con precios pendientes avisa (se puede cerrar igualmente).
  - El PDF marca el reparto como provisional y dice qué falta.
- En Actividad: «puso precio a …». Ayuda y recorrido actualizados.

### v14 · 10/12/2026
- **Añadir productos por voz**: botón de **micrófono** junto a «Añadir» dentro de cada cesta.
  - Se dice la lista seguida («leche, dos docenas de huevos y un kilo de tomates») y la app separa productos y cantidades (números, docenas, kilos, litros, latas, paquetes…).
  - Antes de añadir enseña lo que ha entendido para quitar o corregir. Usa el nombre de los productos que ya compraste otras veces.
  - Necesita internet (el reconocimiento lo hace Google en Android o Apple en iPhone). En iPhone puede no funcionar dentro de la app instalada; si no, el micrófono del teclado sigue sirviendo.
- Ayuda y recorrido inicial actualizados.

### v13 · 10/12/2026
- **Quitar a una persona de un grupo** (por ejemplo, si entró dos veces o por error): en Grupos, botón **Quitar** junto a cada miembro, siempre con confirmación.
  - Deja de aparecer como miembro, en los encargos y en el reparto de gastos.
  - Su móvil sale del grupo al sincronizar y le aparece el aviso «Ya no estás en …».
  - Lo que añadió o compró se queda; queda anotado en la Actividad.
  - Solo vuelve a aparecer si se une de nuevo con una invitación.
- Nuevo apartado en Ayuda: «Quitar a alguien de un grupo».

### v12 · 10/12/2026
- Arreglado: quien ya tenía la app instalada no podía unirse a un grupo, porque el enlace de WhatsApp se abría en el navegador y no en la app (en iPhone, siempre; en Android, cuando WhatsApp usa su navegador interno).
- **Pegar invitación dentro de la app**: Grupos → **Tengo una invitación** → **Pegar invitación** (vale el mensaje entero de WhatsApp). Sale el aviso para unirse.
- Si el enlace se abre en el navegador, la página explica «¿Ya tienes ShopList360 instalada?» con el botón **Copiar invitación** y los pasos.
- El mensaje de invitación de WhatsApp incluye esas instrucciones.
- Nuevo apartado en Ayuda: «Me han invitado y se abrió en el navegador».

### v11 · 10/12/2026
- **Recorrido inicial**: la primera vez que alguien abre la app (al empezar, al entrar con una invitación o en el ejemplo) ve 6 pantallas que explican lo básico. Se puede saltar y volver a ver desde Ayuda.
- **Pestaña Ayuda** (manual): 16 apartados con todo lo que se puede hacer, buscador y problemas frecuentes.
- **Eliminar productos dejando registro**:
  - En el producto, **Eliminar** (antes «Quitar») lo quita de la lista; queda en la Actividad y se puede deshacer. Opción «no volver a sugerirlo».
  - En «Ver todos» / «Gestionar productos de otras veces», la **✕** quita un producto de las sugerencias. Los eliminados se pueden **recuperar** desde «Eliminados de las sugerencias».
  - Todo queda anotado en la Actividad.

### v10 · 10/12/2026
- Arreglado: en Android solo salía «Añadir a pantalla de inicio» y sin logo. Causa: la carpeta `icons/` no estaba en GitHub (desde el móvil no se pueden subir carpetas) y, al faltar los iconos, el service worker fallaba entero.
- Ahora **no hay carpetas**: todos los archivos van en la raíz del repositorio, así que se pueden subir desde el móvil.
- El service worker se instala aunque falte algún archivo.
- **Descarga App → Paso 1** comprueba los archivos de GitHub y dice exactamente cuál falta.

### v9 · 10/12/2026
- La conexión al servidor viene **incluida en la app** (proyecto de Supabase **GpMTracker**). Cualquiera que la instale, con o sin invitación, puede crear grupos y compartir cestas desde el primer momento, sin configurar nada.
- Quien ya usaba la app sin servidor se conecta solo al abrir la v9 y sube lo que tenía.
- En Grupos → Sincronización, «Avanzado: usar otro servidor» permite cambiarlo, y «Volver al servidor de ShopList360» lo restaura.

### v8 · 10/12/2026
- **Grupos**: puedes estar en varios grupos a la vez. Al crear una cesta eliges quién la ve: uno de tus grupos, «Solo yo» o **«+ Nuevo grupo…»** marcando exactamente a quién invitar.
  - La privacidad es real: cada grupo tiene su propio código secreto y un móvil solo descarga los grupos en los que está. Alguien que no está en el grupo no recibe nada de sus cestas, ni oculto.
  - **Invitaciones privadas dentro de la app**: a alguien que conoces de otro grupo le llega una invitación cifrada que solo su móvil puede abrir (aviso amarillo con «Aceptar» / «Rechazar»). El resto de personas de ese otro grupo no la ven.
  - Pestaña **Grupos** (antes Familia): miembros de cada grupo, invitar por WhatsApp, añadir a alguien que conoces, renombrar y salir del grupo.
  - Filtro por grupo en la lista de cestas. Cada cesta muestra quién la ve.
  - Las cestas privadas se pueden compartir con un grupo (o con un grupo nuevo). Una cesta compartida no puede quitarse de su grupo; se puede copiar a otro.
- **Gastos y reparto** (opcional en cada cesta compartida): se activa al crearla o en Más…
  - Al tachar un producto pregunta cuánto ha costado (se puede dejar sin precio). El precio se ve en la lista.
  - Totales por **quién lo compró** o por **a quién está asignado**, total de la cesta, cuánto toca a cada uno y **quién paga cuánto a quién** para quedar en paz (con el mínimo de pagos).
  - Se elige quién participa en el reparto. Se puede **enviar por WhatsApp** y sale en el **PDF**.
- Los datos de v7 se convierten solos: tu familia pasa a ser tu primer grupo, sin perder nada.

### v7 · 10/12/2026
- Botón **Descarga App** (amarillo, con flecha hacia abajo) siempre visible en la cabecera hasta que la app está instalada. Abre los pasos: 1) comprobar que está guardada para usarla sin cobertura, 2) poner el icono en la pantalla de inicio (Android e iPhone), 3) abrirla siempre desde el icono. Antes solo salía si el navegador lo ofrecía.
- **Invitar a una cesta**: botón «Invitar» en cada cesta compartida.
  - A alguien de la familia: le aparece un aviso amarillo dentro de la app («Marta te ha invitado a la cesta…») con «Abrir la cesta», sube la campana y, si tiene los avisos activados, le llega un aviso al móvil que abre directamente la cesta.
  - A alguien que aún no está en la familia: enlace por WhatsApp que lo une a la familia y le abre esa cesta.
- Cada cesta compartida muestra sus **participantes** (quién la creó, quién está invitado y quién ha añadido o comprado algo).
- La invitación queda en la Actividad («Marta invitó a Pau a Cena de Nochebuena»).

### v6 · 10/12/2026
- Arreglado: «Enviar en PDF» decía que el generador se estaba cargando y no hacía nada. Pasaba cuando la carpeta `lib/` no estaba subida a GitHub. Ahora el generador de PDF va dentro de `index.html` y la carpeta `lib/` ya no hace falta.

### v5 · 10/12/2026
- Al añadir un producto se puede escribir una **nota corta** (hasta 80 caracteres): marca, talla, para quién… Se ve debajo del producto, en el PDF y en el texto de WhatsApp. Se puede cambiar después tocando el producto.
- Compatible con las **claves nuevas de Supabase** (`sb_publishable_…`), que sustituyen a la clave anon. La clave anon antigua sigue funcionando.
- **Cambio de servidor sin perder datos**: si un miembro que ya usa la app abre un enlace de invitación nuevo de su misma familia, la app se pasa al servidor nuevo y sube sus datos, sin borrar nada (cestas privadas incluidas).

### v4 · 10/12/2026
- Cabecera y pie fijos. El pie muestra la versión.
- Al crear una cesta se elige **Compra semanal** o **Cesta especial** y se le pone nombre (antes, con la lista vacía, solo se ofrecía «Regalos de Navidad»).
- Botón **Eliminar** visible en cada cesta, siempre con confirmación (y opción de deshacer justo después).
- **Enviar cesta en PDF** por WhatsApp u otra app: se lee sin tener la app. También se puede descargar o enviar como texto.
- **Compartir la app** desde la cabecera y desde Familia (solo la app, sin acceso a las cestas).
- **Campana de novedades** en la cabecera, con el número de cambios de otras personas desde tu última visita.
- **Avisos en el móvil** cuando alguien cambia una lista (ver límites más abajo).
- Al entrar con una invitación, si ya usas la app en otro móvil, puedes elegir **«Soy …»** para seguir con el mismo nombre.
- El PDF funciona sin conexión.

### v3 · 10/12/2026
- Logo nuevo: la bolsa amarilla con el listado, sin escudo.

### v2 · 10/12/2026
- Colores, botones y letra de StatBench360 (azul marino y amarillo).
- Nombre definitivo: ShopList360 by GpM1978.

### v1 · 10/12/2026
- Primera versión: cestas, tachar, historial, actividad, copias de cestas, recuperar productos, sincronización con Supabase, modo sin conexión e instalación.

---

## Qué hay en la carpeta

Todos los archivos van **juntos en la raíz** del repositorio, sin carpetas:

| Archivo | Para qué sirve |
|---|---|
| `index.html` | La app entera (incluye el generador de PDF). |
| `sw.js` | Hace que funcione sin cobertura y que Android permita instalarla. |
| `manifest.webmanifest` | Nombre, colores e iconos al instalarla. |
| `icon-192.png`, `icon-512.png` | Logo de la app. **Imprescindibles para que Android deje instalarla con logo.** |
| `maskable-192.png`, `maskable-512.png` | Logo adaptado a la forma de los iconos de Android. |
| `apple-touch-icon.png` | Logo en iPhone. |
| `logo-shoplist360.png` | Logo con el nombre debajo (para usarlo donde quieras; la app no lo necesita). |
| `supabase.sql` | Tabla y funciones del servidor (ya instaladas en GpMTracker). |
| `supabase-avisos.sql` | Avisos con la app cerrada: tablas, funciones y tarea cada minuto (ya instalado en GpMTracker; solo para reinstalar). |
| `sl360-push-index.ts`, `sl360-push-webpush.ts` | Código de la función de Supabase que envía los avisos (ya desplegada; solo como copia). La app no los necesita. |
| `sl360-receta-url-index.ts`, `supabase-recetas.sql` | Recetas de Internet: función de Supabase que lee los ingredientes y cupo diario (ya instalados en GpMTracker; solo como copia). |
| `supabase-voz.sql`, `sl360-voz-index.ts` | Añadir con Siri: tabla de códigos y funciones (ya instalados en GpMTracker; solo como copia). |
| `supabase-fotos.sql` | Fotos de tickets de los viajes (ya instalado en GpMTracker; solo como copia). |
| `recalcular-csp.py` | Recalcula la política de seguridad (CSP) de `index.html` tras cualquier cambio. La app no lo usa. |
| `README.md` | Este documento. |

## 1. Publicar la app en GitHub Pages

1. En github.com crea un repositorio **público** llamado `shoplist360` (si no existe ya).
2. **Add file → Upload files** y sube **todos los archivos** de la carpeta a la vez (se puede hacer desde el móvil, porque ya no hay carpetas). **Commit changes**.
3. Solo la primera vez: **Settings → Pages → Deploy from a branch → main / (root) → Save**.
4. En 1–2 minutos estará en `https://TU_USUARIO.github.io/shoplist360/`.
5. Si venías de una versión anterior, puedes borrar del repositorio las carpetas antiguas `icons/` y `lib/` (ya no se usan).

El repositorio solo contiene la app, ningún dato.

## 2. Supabase

**Situación actual (10/12/2026):** ShopList360 está en el proyecto de Supabase **GpMTracker** (`https://tvfcohlmputcscmqyllw.supabase.co`, región eu-west-2), junto a Time360. No en el de StatBench360. La dirección y la clave pública vienen incluidas en la app desde la v9.

Revisión hecha el 10/12/2026 con el conector de Supabase:
- Tabla `sl360_eventos` creada, con RLS activado y **sin acceso directo** para la clave pública (correcto: solo se entra por las funciones).
- Funciones `sl360_push` y `sl360_pull` creadas y ejecutables con la clave pública.
- Prueba real de enviar y leer (deshecha después): un grupo lee sus datos y otro grupo no ve nada.
- Los avisos del asesor de seguridad de Supabase sobre `sl360_*` («RLS sin políticas», «función SECURITY DEFINER pública») son **intencionados**: es justo el diseño (nadie lee la tabla directamente; solo las funciones, con el código del grupo).

Cuando se abra a gente de fuera o se quiera cobrar, conviene pasarlo a un proyecto propio (pasos más abajo).

### 2.0 Activarlo en un proyecto (ya hecho en GpMTracker)
1. En supabase.com abre el proyecto.
2. **SQL Editor → New query**, pega todo el contenido de `supabase.sql` y pulsa **Run**. Debe decir «Success. No rows returned». Se puede ejecutar más de una vez sin problema.
3. Comprueba que se ha creado: en **Table Editor** debe aparecer la tabla `sl360_eventos` (vacía) y en **Database → Functions**, `sl360_push` y `sl360_pull`.
4. **Project Settings → Data API**: copia la **Project URL**. **Project Settings → API Keys**: copia la **Publishable key** (`sb_publishable_…`); si el proyecto solo tiene la clave **anon** antigua (empieza por `eyJ`), sirve igual. 
5. En la app (v6 o posterior), en el móvil de quien creó la familia: **Grupos → Sincronización → Conectar**, pega la URL y la clave y pulsa **Guardar y probar**. Debe salir «Al día» en la cabecera.
6. **Grupos → Invitar por WhatsApp** (en la tarjeta del grupo). Cada persona abre el enlace, escribe su nombre y entra.

Si algo falla, el mensaje de la app indica la causa:
| Mensaje | Qué pasa | Solución |
|---|---|---|
| «No conecta: Falta instalar supabase.sql» | No se ejecutó el SQL en este proyecto | Repite el paso 2 en el proyecto correcto |
| «No conecta: Error 401» | La clave no es de este proyecto o está mal copiada | Vuelve a copiar la clave publishable o anon |
| «No conecta: Failed to fetch» (o «Load failed» en iPhone) | URL mal escrita o sin internet | Revisa que sea `https://xxxx.supabase.co`, sin nada detrás |
| «Solo este móvil» | Aún no se ha conectado | Haz el paso 5 |

## Separar ShopList360 en un proyecto propio (para más adelante)

Cuando se abra a personas de fuera o se monetice, conviene moverlo a su propio proyecto: así sus datos, sus límites y sus costes no se mezclan con los de Time360 (GpMTracker) y se puede vender o traspasar por separado. La app permite cambiar de proyecto sin perder datos.

### 2.1 Antes de empezar: el límite de proyectos gratuitos
El plan gratuito permite **2 proyectos activos** en total, contando todas las organizaciones donde seas propietario o administrador (crear otra organización no da más huecos). Los proyectos gratuitos **se pausan tras una semana sin actividad**. Si ya tienes 2 proyectos activos, elige una opción:
- **Plan Pro (recomendado si vas a monetizar):** 25 $/mes por organización. Sus proyectos no se pausan nunca. Crea una organización nueva solo para las apps comerciales y pásala a Pro.
- **Pausar** un proyecto que no uses (Project Settings → General → Pause project).

### 2.2 Crear el proyecto
1. En supabase.com/dashboard: **New organization** → nombre `GpM1978 Apps` (o usa una que ya tengas para apps comerciales) → plan Free o Pro.
2. **New project**: nombre `shoplist360`, región **Europe (Frankfurt o Paris)** para que los datos de usuarios europeos queden en la UE, y una contraseña de base de datos fuerte (guárdala en tu gestor de contraseñas; la app no la usa).
3. Espera 1–2 minutos a que se cree.

### 2.3 Crear la tabla y las funciones
1. **SQL Editor → New query**.
2. Pega el contenido de `supabase.sql` y pulsa **Run**. Debe decir «Success. No rows returned».

### 2.4 Copiar la dirección y la clave
1. **Project Settings → Data API** (o **API**): copia la **Project URL** (`https://xxxx.supabase.co`).
2. **Project Settings → API Keys**: copia la **Publishable key** (`sb_publishable_…`). No uses nunca la **Secret key** en la app.

### 2.5 Conectar la app
1. En tu móvil: **Grupos → Sincronización → Cambiar conexión** (o **Conectar** si es la primera vez).
2. Pega la URL y la clave publishable y pulsa **Guardar y probar**. Debe salir «Al día». La app sube automáticamente todo tu historial al proyecto nuevo.

### 2.6 Pasar al resto de la familia (si ya usaban el proyecto antiguo)
1. En **Grupos**, en la tarjeta de cada grupo, envía otra vez el enlace con **Invitar por WhatsApp** (ya lleva el servidor nuevo).
2. Cada persona lo abre en su móvil. La app detecta que es su misma familia, cambia de servidor y sube sus datos sin borrar nada.
3. Cuando todos muestren «Al día», comprueba en la Actividad que aparecen los cambios de todos.

### 2.7 Limpiar el proyecto antiguo
Cuando todos estén en el proyecto nuevo, en el proyecto antiguo (GpMTracker) abre **SQL Editor** y ejecuta:
```sql
drop function if exists public.sl360_push(text, jsonb);
drop function if exists public.sl360_pull(text, bigint);
drop table if exists public.sl360_eventos;
```

### 2.8 Antes de abrirla a gente de fuera
- **Cuentas de usuario:** hoy cada familia entra con un enlace secreto, sin contraseña. Para usuarios externos y para cobrar hace falta que cada persona tenga su cuenta (Supabase Auth con email o Google) y que el servidor compruebe quién es. Es el siguiente gran paso previsto.
- **Textos legales:** política de privacidad y condiciones de uso (puedes partir del borrador de StatBench360), y aviso de cookies si se añade analítica.
- **Cobro:** con cuentas de usuario se puede añadir un plan de pago (por ejemplo con Stripe) y limitar funciones del plan gratuito.

## 3. Instalar la app en el móvil

1. Abre en el móvil la dirección de GitHub Pages (`https://TU_USUARIO.github.io/shoplist360/`). En Android con **Chrome**; en iPhone con **Safari**. Si la abriste desde WhatsApp, pásala antes al navegador (⋮ → «Abrir en Chrome», o Compartir → «Abrir en Safari»).
2. Pulsa el botón amarillo con la **flecha hacia abajo** de la cabecera (Descarga App).
3. **Paso 1:** debe decir «Hecho». Si no, espera unos segundos con internet y vuelve a abrirlo.
4. **Paso 2:** Android: «Instalar app» o menú ⋮ → «Instalar aplicación». iPhone: Compartir → «Añadir a pantalla de inicio» → Añadir.
5. **Paso 3:** abre siempre ShopList360 desde el icono nuevo. El botón de descarga desaparece.

La vista previa de Claude no se puede instalar; solo la dirección de GitHub Pages.

**Si en Android solo aparece «Añadir a pantalla de inicio» (y sale sin logo):**
1. Pulsa **Descarga App** y mira el **Paso 1**: si algún archivo sale con ✗, súbelo a GitHub (a la raíz, junto a `index.html`).
2. Borra el acceso directo sin logo que se creó antes (mantén pulsado → Quitar).
3. Abre la dirección en **Chrome** (no dentro de WhatsApp), recarga la página dos veces con internet y vuelve a pulsar **Descarga App** → **Instalar app** (o menú ⋮ → **Instalar aplicación**).

## 4. Recorrido inicial y manual

- La primera vez que se abre la app sale un **recorrido** de 6 pantallas (Saltar / Anterior / Siguiente). Solo sale una vez por móvil.
- La pestaña **Ayuda** tiene el **manual** completo con buscador y el botón **Ver el recorrido inicial**.
- Si añades funciones nuevas, actualiza también los textos del manual (en `index.html`, lista `MANUAL`) y, si hace falta, del recorrido (`TOUR`).

## 4a. Añadir y dictar

- **Escribiendo** (v25, como Google Keep): al final de «Por comprar», **+ Añadir producto**. Escribe y pulsa Intro; puedes poner varios separados por comas y la cantidad en el texto («2 kg naranjas», «leche x3»).
- **Dictando**: pulsa el **micrófono** de la línea **+ Añadir producto** (junto al ✓; desde la v34). La primera vez el móvil pide permiso. Di lo que necesitas, seguido o con pausas: «leche, dos docenas de huevos, un kilo de tomates y papel de cocina». Se va añadiendo al momento; en la barra de abajo puedes quitar algo con ✕. Pulsa **Terminar** al acabar.

Separa por comas o por «y», «también», «además»… Entiende cantidades en número o en palabras, «media docena», «un par de», «medio kilo», y unidades como kilos, gramos, litros, latas, paquetes, botellas o bolsas.

Necesita internet. Si el móvil no permite dictar dentro de la app (algunos iPhone), toca «Añadir producto…» y usa el micrófono del teclado.

## 4b. Eliminar productos

- **De una lista**: toca el producto → **Eliminar**. Queda anotado en la Actividad y se puede deshacer. Si marcas «no volver a sugerirlo», tampoco saldrá en las sugerencias.
- **De las sugerencias** («Comprados otras veces»): en la cesta, «Ver todos» → **✕**. Los eliminados se ven en «Eliminados de las sugerencias» y se pueden **recuperar**.
- Las sugerencias son personales: eliminarlas no afecta a los demás.

## 4c. Grupos: quién ve cada cesta

- Cada cesta pertenece a **un grupo** (o es privada, «Solo yo»). Solo los miembros de ese grupo la ven.
- Para que una cesta la vean solo algunas personas, créala con **«+ Nuevo grupo…»** y marca a quién invitar. Ejemplo: «Regalo de Iris» en un grupo «Sorpresa Iris» con Pau, sin Iris.
- Cómo se protege: cada grupo tiene un código secreto. Las invitaciones dentro de la app viajan cifradas para el móvil de la persona invitada (cada móvil tiene su propia llave). Quien no está en un grupo no descarga sus cestas.
- Limitación: alguien con una versión anterior a la v8 no tiene llave y no puede recibir invitaciones dentro de la app; en ese caso, invítalo por WhatsApp o pídele que actualice.

## 5. Gastos y reparto

1. Al crear la cesta marca **«Apuntar precios y repartir gastos»** (o en una cesta existente: **Más… → Apuntar precios y repartir gastos**).
2. Pon el precio **al añadir** el producto (casilla «Precio €», opcional) o **al tacharlo** (si aún no lo tiene te lo pregunta; puedes elegir «Sin precio» y ponerlo después). También se puede poner o cambiar tocando el producto.
3. Abajo de la cesta, en **Gastos y reparto**:
   - **Quién lo compró**: suma lo que ha pagado cada persona (lo comprado).
   - **A quién está asignado**: suma por la persona asignada a cada producto, aunque aún no se haya comprado.
   - Muestra el total, cuánto toca a cada uno y **quién paga cuánto a quién**.
4. **Quién participa**: elige entre quiénes se divide (por defecto, todo el grupo).
   **Gastos solo de algunos**: toca el producto o gasto y, en «Se reparte entre», desmarca a quien no deba pagarlo. Si no se toca, es entre todos.
5. **Para el reparto final todo debe tener precio** (o 0). Cuentan los productos comprados (con «Quién lo compró») o todos (con «A quién está asignado»). Mientras falte alguno sale «Total provisional» y el botón **Poner precios**, donde puedes rellenarlos o pulsar **«Los vacíos a 0»**.
6. **Personas sin app**: con **+ Persona sin app** añades a alguien que no usa ShopList360 solo para esta cesta. Puedes asignarle productos, marcar que **lo pagó** (al tachar o tocando el producto comprado) e incluirla en el reparto. El reparto se lo puedes mandar tú por WhatsApp.
7. **Enviar reparto** por WhatsApp (solo cuando está completo), o envía el PDF de la cesta, que incluye el reparto (o lo marca como provisional).

## 5c. Gastos de viaje y monedas

1. **+ Nueva cesta → Cesta especial → Gastos de viaje**. Elige la moneda habitual (por ejemplo USD) y el grupo.
2. Apunta cada gasto: concepto, importe, moneda, fecha y quién lo pagó (también personas sin app).
3. Si no es en euros, la app consulta el cambio oficial del **Banco Central Europeo** de esa fecha (servicio gratuito Frankfurter, frankfurter.dev). Si la moneda no está en el BCE, usa la de su banco central.
4. Sin cobertura: queda como «Cambio pendiente» y se calcula al volver la conexión.
5. Para usar el cargo real de tu banco en lugar del cambio oficial: toca el gasto → «Equivale a (€)».
6. El reparto funciona igual que en las demás cestas, siempre en €.

## 5d. Recordatorios

- **⏰ Recordar** en la cesta (o ⏰ en un producto o gasto): día y hora, texto, y si es **solo para ti** o para **todo el grupo**.
- **Cuándo suena:** con los avisos activados llega al móvil **aunque la app esté cerrada** (v18). Si además lo quieres en tu calendario: **Calendario del móvil** (iPhone, Samsung, Outlook) o **Google Calendar** (Android).
- Los recordatorios «solo a mí» no salen de tu móvil.
- Desde la v18, con los avisos activados, los recordatorios llegan también con la app cerrada (ver punto 8).

## 5e. Recetas: de una receta a la lista de la compra

- **Pestaña Recetas → Busca en Internet**: escribe el plato y pulsa **Buscar**; se abre Google.
- Cuando tengas la receta:
  - **Android**: en la web, **Compartir → ShopList360**. La app se abre y lee la receta sola.
  - **iPhone / ordenador**: copia el enlace, vuelve a ShopList360 → Recetas → **Pegar** → **Leer ingredientes**.
- Revisa la lista: elige personas (las cantidades se ajustan), desmarca lo que no necesites y corrige nombres o cantidades. Elige **cesta nueva** o una existente y pulsa **Añadir a la lista**.
- **Recetario sin conexión** (38 platos): toca uno para ver sus ingredientes; no necesita internet.
- Límites: 40 recetas de Internet por grupo y día. En el modo de ejemplo solo funciona el recetario.
- Si una web dice «no trae la lista de ingredientes en un formato que se pueda leer», prueba la misma receta de otra web (Directo al Paladar, RecetasGratis, El Corte Inglés, Cookpad…).

## 5a. Quitar a alguien de un grupo

En **Grupos**, pulsa **Quitar** junto a su nombre y confirma. Desaparece del grupo, de los encargos y del reparto; su móvil sale del grupo al sincronizar. Lo que añadió se queda y queda anotado en la Actividad.

Limitación: si esa persona conserva el enlace de invitación, podría volver a unirse. Para impedirlo del todo, crea un grupo nuevo con las personas correctas y copia allí las cestas (Más… → Copiar a otro grupo).

## 5b. Si la invitación se abre en el navegador y no en la app

Desde la v24, **en el móvil ShopList360 solo funciona desde la app instalada**: así cada persona es una sola en el grupo (antes, unirse desde el navegador y después desde la app creaba duplicados).

Si un enlace se abre en el navegador del móvil, sale la pantalla «Te han invitado a …» con:
1. **Cómo instalar la app** (botón «Instalar ShopList360» si el móvil lo ofrece, o los pasos).
2. **Ábrela desde su icono**: en Android con Chrome, la invitación aparece sola al abrir la app (se guarda durante 3 días). En iPhone, o si no aparece: **Copiar invitación** y en la app **Grupos → Tengo una invitación → Pegar invitación**.
3. Si estás dentro del navegador de WhatsApp, cómo pasar a Chrome o Safari.
4. Si había datos de antes en ese navegador, **Guardar copia de mis datos** para recuperarlos en la app (Grupos → Copias de seguridad → Recuperar copia).

Limitación: un enlace no puede abrir directamente una app instalada desde la pantalla de inicio (en iPhone nunca; en Android depende de WhatsApp). En el ordenador el navegador se sigue pudiendo usar.

## 6. Invitar a una cesta

Dentro de una cesta compartida, pulsa **Invitar**:
- **Avisar a alguien del grupo:** le sale un aviso dentro de la app para abrir la cesta y sube su campana. Si tiene los avisos activados, le llega además un aviso al móvil, aunque tenga la app cerrada: «📣 Aviso de Marta · Te avisa de la cesta «…». Toca para abrirla.» Solo le llega a las personas que marques (desde la v33).
- **Añadir al grupo a alguien que conoces** (de otro de tus grupos): le llega una invitación privada; al aceptarla entra en el grupo y ve esta cesta y las demás cestas de ese grupo.
- **Alguien que aún no usa ShopList360:** «Invitar por WhatsApp». Al abrir el enlace entra en el grupo y va directo a la cesta.

Si quieres que la cesta la vean solo algunas personas del grupo, usa **Más… → Copiar a otro grupo** y crea un grupo nuevo con ellas.
Las cestas privadas tienen el botón **Compartir**, para elegir con qué grupo compartirlas.

## 7. Invitar a un grupo y cómo se identifica cada persona

En **Grupos**, cada grupo tiene **Invitar por WhatsApp** (enlace con el código secreto de ese grupo y la conexión a Supabase) y **Añadir a alguien que conozco** (invitación privada dentro de la app). Un mismo móvil puede estar en varios grupos; abrir el enlace de otro grupo pregunta si quieres unirte.

Cómo se distingue a cada persona:
- No hay usuario ni contraseña. Al abrir el enlace, cada persona **escribe su nombre** y su móvil recibe un identificador interno único.
- Todo lo que hace (añadir, tachar, editar, eliminar) se guarda con ese identificador y ese nombre, y así aparece en la Actividad y en cada producto («Comprado por Ana · 18:42»).
- Cada persona puede elegir su **color** en Grupos → Tú; el nombre también se puede cambiar.
- Si alguien usa la app en **dos móviles**, al entrar con la invitación en el segundo puede elegir «Soy Ana» y queda como la misma persona.

Lo que hay que saber:
- Quien tenga el enlace de invitación de un grupo puede ver y cambiar las cestas de ese grupo (no las de tus otros grupos), y podría elegir el nombre de otra persona. Compártelo solo con quien corresponda.
- Las cestas **privadas** nunca se envían a Supabase: solo existen en el móvil de quien las creó.
- Si en el futuro se quiere más control (cada persona con su contraseña, o expulsar a alguien), habría que añadir cuentas de usuario con Supabase Auth.

## 8. Avisos y campana

- **Campana** (cabecera): muestra el número de cambios hechos por otras personas desde tu última visita. Al abrirla ves la lista y el contador se pone a cero.
- **Avisos en el móvil**: se activan en la campana o en Grupos → Avisos en el móvil. El móvil pide permiso una vez.
  - Llegan cuando la app está abierta o en segundo plano (la has usado hace poco y no la has cerrado del todo). Con la app abierta y en pantalla, el aviso sale como mensaje dentro de la app.
  - Desde la v18 llegan **también con la app cerrada** (recordatorios y cambios de los demás), si el móvil tiene conexión. Un aviso por grupo que se va actualizando, no uno por producto.
  - Desde la v33, cuando alguien te **avisa de una cesta** te llega un aviso aparte («📣 Aviso de …») que abre esa cesta; al resto del grupo no le llega nada por ese aviso.
  - Cómo funciona: cada minuto Supabase (tarea `sl360-push-cada-minuto`) llama a la función `sl360-push`, que mira qué recordatorios han vencido y qué ha cambiado y envía los avisos cifrados a los móviles apuntados. Las claves de firma (VAPID) se generaron dentro de Supabase y la privada no sale de allí.
  - Comprobar que funciona: en Supabase, **Edge Functions → sl360-push → Logs** (una llamada por minuto) o **Integrations → Cron → Jobs**.
  - Para pararlo: **Integrations → Cron** y desactivar `sl360-push-cada-minuto`. La app sigue avisando con la app abierta.
  - En **iPhone** solo funcionan con la app instalada en la pantalla de inicio (iOS 16.4 o posterior).

## 9. Enviar una cesta en PDF

Dentro de la cesta: **Enviar → Enviar en PDF**. En el móvil se abre el menú de compartir: elige WhatsApp y la persona o el grupo. El PDF lleva lo pendiente (con casillas para marcar a mano), lo ya comprado con quién y cuándo, y el total si se anotaron precios.

Si el navegador no permite compartir archivos (algunos ordenadores), el PDF se descarga y se adjunta en WhatsApp con el clip.

## 10. Cómo funciona por dentro

- Cada acción se guarda como un **evento** (quién, cuándo, qué). Ese registro es a la vez el historial de la Actividad y lo que se sincroniza.
- Sin cobertura, los eventos se guardan en el móvil y la cabecera muestra «SIN CONEXIÓN · N por enviar». Al volver la conexión se envían solos y se descargan los de los demás (cada 15 s con la app abierta).
- Si dos personas cambian lo mismo a la vez, se queda el último cambio; el historial conserva los dos.
- Supabase: tabla `sl360_eventos` sin acceso directo y dos funciones, `sl360_push` (enviar) y `sl360_pull` (recibir), que solo responden con el código secreto de la familia.

## 10b. Seguridad

Qué protege la app y qué no (revisión del 12/12/2026, v20):

| Riesgo | Protección |
|---|---|
| Que alguien de fuera vea tus cestas | Cada grupo tiene un código secreto de 120 bits; el servidor solo da los datos de un grupo a quien sabe su código. Las tablas no se pueden leer directamente (RLS). Las cestas privadas no salen del móvil. |
| Que un miembro cuele código en nombres o notas (XSS) | Todo el texto se escapa al mostrarlo, los eventos se validan al recibirlos y la CSP impide ejecutar cualquier script que no sea el de la app. Probado con un «miembro malicioso» simulado. |
| Enlaces de invitación trampa | La app nunca cambia de servidor desde un enlace y solo acepta servidores de Supabase con https. |
| Llenar o tumbar el servidor | Límites de tamaño y de ritmo en `sl360_push`, y tope de 300 MB para la tabla. |
| Usar el servidor para atacar a otros (SSRF) | Avisos solo hacia Google, Mozilla, Apple y Microsoft. |
| Avisos falsos | Funciones internas sin acceso público; los recordatorios privados van a la dirección secreta del móvil. |

**Límites que siguen existiendo** (no son fallos de programación, sino del diseño sin cuentas de usuario):
- Quien tenga el enlace de un grupo puede entrar y ver y cambiar sus cestas. Compártelo solo con quien corresponda.
- Dentro de un grupo, un miembro técnico podría hacerse pasar por otro (no hay contraseñas). Para evitarlo hacen falta **cuentas de usuario** (Supabase Auth), previstas antes de abrir la app al público.
- Los datos se guardan sin cifrar en Supabase: el administrador del proyecto podría leerlos.
- GitHub Pages no permite cabeceras de seguridad propias; la CSP va dentro de `index.html`.
- La extensión `pg_net` está en el esquema `public` (aviso del asesor de Supabase); no se puede mover sin reinstalarla y no supone un riesgo para la app.

## 11. Publicar una versión nueva

1. **Si has tocado `index.html`, ejecuta `python3 recalcular-csp.py index.html`**: la CSP lleva la huella de los scripts y, si no se recalcula, la app no arranca (pantalla en blanco).
2. Comprueba que `APP_VERSION` en `index.html` y `VERSION` en `sw.js` tienen el mismo número nuevo (por ejemplo `v58`). Así todos los móviles se actualizan.
3. Añade la versión al **Historial de versiones** de este README.
4. Sube los archivos nuevos a GitHub (a la raíz).
5. Los móviles cogen la versión nueva al abrir la app con internet; la segunda apertura ya la muestra. El pie indica qué versión tiene cada móvil.

## Límites conocidos

- Cestas privadas: solo en un móvil. Haz copias en Grupos → Copias de seguridad.
- En iPhone, si la app no está instalada en la pantalla de inicio, Safari puede borrar los datos tras 7 días sin uso.
- Avisos con la app cerrada: necesitan conexión a la hora del aviso; en iPhone solo con la app instalada (iOS 16.4+). Recordatorios que vencen sin conexión se envían hasta 6 horas después; pasado ese tiempo se descartan.
- No probado todavía en móviles físicos ni con un Supabase real; sí con varios navegadores simulados y servidores de prueba (incluido el cambio de servidor).
- Acceso por enlace secreto de cada grupo, sin cuentas de usuario: suficiente para familias y amigos, no para un servicio abierto al público (ver 2.8).
- Los datos de las cestas se guardan sin cifrar en Supabase: el administrador del proyecto de Supabase podría verlos.
