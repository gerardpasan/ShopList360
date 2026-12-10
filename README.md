# ShopList360 by GpM1978

La lista de la compra compartida de la familia. Hermana de StatBench360 y Time360.

- **Compra semanal**: la lista de siempre. Se añaden productos, se tachan al comprarlos y lo comprado se puede retirar de la lista sin perderlo.
- **Cesta especial**: para algo concreto (regalos de Navidad, una fiesta, un viaje). Cada producto puede tener asignado quién lo compra; se cierra al acabar y queda guardada.
- Cestas **compartidas** con la familia o **privadas** (no salen de tu móvil).
- Cada acción queda registrada: quién añadió, quién compró, cuándo y a qué precio.
- Funciona **sin cobertura** y se instala en el móvil como una app.

**Versión actual: v4 (10/12/2026).** Aparece en el pie de la app.

---

## Historial de versiones

### v4 · 10/12/2026
- Cabecera y pie fijos. El pie muestra la versión.
- Al crear una cesta se elige **Compra semanal** o **Cesta especial** y se le pone nombre (antes, con la lista vacía, solo se ofrecía «Regalos de Navidad»).
- Botón **Eliminar** visible en cada cesta, siempre con confirmación (y opción de deshacer justo después).
- **Enviar cesta en PDF** por WhatsApp u otra app: se lee sin tener la app. También se puede descargar o enviar como texto.
- **Compartir la app** desde la cabecera y desde Familia (solo la app, sin acceso a las cestas).
- **Campana de novedades** en la cabecera, con el número de cambios de otras personas desde tu última visita.
- **Avisos en el móvil** cuando alguien cambia una lista (ver límites más abajo).
- Al entrar con una invitación, si ya usas la app en otro móvil, puedes elegir **«Soy …»** para seguir con el mismo nombre.
- El PDF funciona sin conexión (la librería va incluida en `lib/`).

### v3 · 10/12/2026
- Logo nuevo: la bolsa amarilla con el listado, sin escudo.

### v2 · 10/12/2026
- Colores, botones y letra de StatBench360 (azul marino y amarillo).
- Nombre definitivo: ShopList360 by GpM1978.

### v1 · 10/12/2026
- Primera versión: cestas, tachar, historial, actividad, copias de cestas, recuperar productos, sincronización con Supabase, modo sin conexión e instalación.

---

## Qué hay en la carpeta

| Archivo | Para qué sirve |
|---|---|
| `index.html` | La app entera. |
| `sw.js` | Guarda la app en el móvil para que funcione sin cobertura y gestiona los avisos. |
| `manifest.webmanifest` | Nombre, colores e icono al instalarla. |
| `icons/` | Icono de la app y logo (`logo-nombre.png` es el logo con el nombre debajo). |
| `lib/jspdf.umd.min.js` | Librería para crear los PDF. |
| `supabase.sql` | Tabla y funciones para compartir entre la familia. |
| `README.md` | Este documento. |

## 1. Publicar la app en GitHub Pages

1. En github.com crea un repositorio **público** llamado `shoplist360`.
2. **Add file → Upload files**: sube el **contenido** de la carpeta (`index.html` y `sw.js` en la raíz) y las carpetas `icons/` y `lib/`. **Commit changes**.
3. **Settings → Pages → Deploy from a branch → main / (root) → Save**.
4. En 1–2 minutos estará en `https://TU_USUARIO.github.io/shoplist360/`.

El repositorio solo contiene la app, ningún dato.

## 2. Supabase: ¿el mismo proyecto que StatBench360 o uno nuevo?

**Puedes usar el mismo proyecto.** Todo lo de ShopList360 empieza por `sl360_` y no toca las tablas de StatBench360 ni de Time360.

Por qué es buena idea compartirlo:
- El plan gratuito de Supabase permite **2 proyectos activos**; si haces uno por app te quedas sin hueco enseguida.
- Los proyectos gratuitos **se pausan tras una semana sin actividad**. Con varias apps en el mismo proyecto es más difícil que se quede parado.

Cuándo conviene separarlo:
- Si algún día vendes o abres la app a gente de fuera de tu entorno, para que sus datos no estén junto a los de StatBench.
- Si el proyecto se acerca al límite de 500 MB de base de datos del plan gratuito (una familia gasta muy poco: kilobytes al mes).

Pasos (una sola vez):
1. Abre tu proyecto en supabase.com.
2. **SQL Editor → New query**, pega el contenido de `supabase.sql` y pulsa **Run**.
3. En **Project Settings → API** copia la **Project URL** y la clave **anon public**.
4. En la app: **Familia → Sincronización → Conectar**, pega las dos y pulsa **Guardar y probar**. Debe salir «Al día».

## 3. Invitar a la familia y cómo se identifica cada persona

**Familia → Invitar a la familia → Enviar por WhatsApp.** El enlace lleva dentro el código secreto de tu familia y la conexión a Supabase.

Cómo se distingue a cada persona:
- No hay usuario ni contraseña. Al abrir el enlace, cada persona **escribe su nombre** y su móvil recibe un identificador interno único.
- Todo lo que hace (añadir, tachar, editar, eliminar) se guarda con ese identificador y ese nombre, y así aparece en la Actividad y en cada producto («Comprado por Ana · 18:42»).
- Cada persona puede elegir su **color** en Familia; el nombre también se puede cambiar.
- Si alguien usa la app en **dos móviles**, al entrar con la invitación en el segundo puede elegir «Soy Ana» y queda como la misma persona.

Lo que hay que saber:
- Quien tenga el enlace de invitación puede ver y cambiar las cestas compartidas, y podría elegir el nombre de otra persona. Compártelo solo con la familia.
- Las cestas **privadas** nunca se envían a Supabase: solo existen en el móvil de quien las creó.
- Si en el futuro se quiere más control (cada persona con su contraseña, o expulsar a alguien), habría que añadir cuentas de usuario con Supabase Auth.

## 4. Avisos y campana

- **Campana** (cabecera): muestra el número de cambios hechos por otras personas desde tu última visita. Al abrirla ves la lista y el contador se pone a cero.
- **Avisos en el móvil**: se activan en la campana o en Familia → Avisos en el móvil. El móvil pide permiso una vez.
  - Llegan cuando la app está abierta o en segundo plano (la has usado hace poco y no la has cerrado del todo). Con la app abierta y en pantalla, el aviso sale como mensaje dentro de la app.
  - Con la app **cerrada del todo** no llegan todavía: eso necesita un servidor de avisos (Web Push con una Edge Function de Supabase). Es el siguiente paso previsto.
  - En **iPhone** solo funcionan con la app instalada en la pantalla de inicio (iOS 16.4 o posterior).

## 5. Enviar una cesta en PDF

Dentro de la cesta: **Enviar → Enviar en PDF**. En el móvil se abre el menú de compartir: elige WhatsApp y la persona o el grupo. El PDF lleva lo pendiente (con casillas para marcar a mano), lo ya comprado con quién y cuándo, y el total si se anotaron precios.

Si el navegador no permite compartir archivos (algunos ordenadores), el PDF se descarga y se adjunta en WhatsApp con el clip.

## 6. Cómo funciona por dentro

- Cada acción se guarda como un **evento** (quién, cuándo, qué). Ese registro es a la vez el historial de la Actividad y lo que se sincroniza.
- Sin cobertura, los eventos se guardan en el móvil y la cabecera muestra «SIN CONEXIÓN · N por enviar». Al volver la conexión se envían solos y se descargan los de los demás (cada 15 s con la app abierta).
- Si dos personas cambian lo mismo a la vez, se queda el último cambio; el historial conserva los dos.
- Supabase: tabla `sl360_eventos` sin acceso directo y dos funciones, `sl360_push` (enviar) y `sl360_pull` (recibir), que solo responden con el código secreto de la familia.

## 7. Publicar una versión nueva

1. Sube el `index.html` nuevo (y lo que haya cambiado) a GitHub.
2. Comprueba que `APP_VERSION` en `index.html` y `VERSION` en `sw.js` tienen el mismo número nuevo (por ejemplo `v5`). Así todos los móviles se actualizan.
3. Añade la versión al **Historial de versiones** de este README.
4. Los móviles cogen la versión nueva al abrir la app con internet; la segunda apertura ya la muestra. El pie indica qué versión tiene cada móvil.

## Límites conocidos

- Cestas privadas: solo en un móvil. Haz copias en Familia → Copias de seguridad.
- En iPhone, si la app no está instalada en la pantalla de inicio, Safari puede borrar los datos tras 7 días sin uso.
- Avisos con la app cerrada: pendiente (ver punto 4).
- No probado todavía en móviles físicos ni con un Supabase real; sí con dos navegadores simulados y un servidor de prueba.
