# ShopList360 by GpM1978

La lista de la compra compartida de la familia. Hermana de StatBench360 y Time360.

- **Compra semanal**: la lista de siempre. Se añaden productos, se tachan al comprarlos y lo comprado se puede retirar de la lista sin perderlo.
- **Cesta especial**: para algo concreto (regalos de Navidad, una fiesta, un viaje). Cada producto puede tener asignado quién lo compra; se cierra al acabar y queda guardada.
- Cestas **compartidas** con la familia o **privadas** (no salen de tu móvil).
- Cada acción queda registrada: quién añadió, quién compró, cuándo y a qué precio.
- Funciona **sin cobertura** y se instala en el móvil como una app.

**Versión actual: v6 (10/12/2026).** Aparece en el pie de la app.

---

## Historial de versiones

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

| Archivo | Para qué sirve |
|---|---|
| `index.html` | La app entera. |
| `sw.js` | Guarda la app en el móvil para que funcione sin cobertura y gestiona los avisos. |
| `manifest.webmanifest` | Nombre, colores e icono al instalarla. |
| `icons/` | Icono de la app y logo (`logo-nombre.png` es el logo con el nombre debajo). |
| `supabase.sql` | Tabla y funciones para compartir entre la familia. |
| `README.md` | Este documento. |

## 1. Publicar la app en GitHub Pages

1. En github.com crea un repositorio **público** llamado `shoplist360`.
2. **Add file → Upload files**: sube el **contenido** de la carpeta (`index.html` y `sw.js` en la raíz) y la carpeta `icons/`. **Commit changes**.
3. **Settings → Pages → Deploy from a branch → main / (root) → Save**.
4. En 1–2 minutos estará en `https://TU_USUARIO.github.io/shoplist360/`.

El repositorio solo contiene la app, ningún dato.

## 2. Supabase: proyecto propio para ShopList360

ShopList360 usa **su propio proyecto de Supabase**, separado de StatBench360 y Time360, porque se va a abrir a personas de fuera y quizá a monetizar: así sus datos, sus límites y sus costes no se mezclan con los de las otras apps, y se puede vender o traspasar por separado.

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
1. En tu móvil: **Familia → Sincronización → Cambiar conexión** (o **Conectar** si es la primera vez).
2. Pega la URL y la clave publishable y pulsa **Guardar y probar**. Debe salir «Al día». La app sube automáticamente todo tu historial al proyecto nuevo.

### 2.6 Pasar al resto de la familia (si ya usaban el proyecto antiguo)
1. En **Familia → Invitar a la familia**, envía otra vez el enlace por WhatsApp (ya lleva el servidor nuevo).
2. Cada persona lo abre en su móvil. La app detecta que es su misma familia, cambia de servidor y sube sus datos sin borrar nada.
3. Cuando todos muestren «Al día», comprueba en la Actividad que aparecen los cambios de todos.

### 2.7 Limpiar el proyecto antiguo
Cuando todos estén en el proyecto nuevo, en el proyecto de StatBench360 abre **SQL Editor** y ejecuta:
```sql
drop function if exists public.sl360_push(text, jsonb);
drop function if exists public.sl360_pull(text, bigint);
drop table if exists public.sl360_eventos;
```

### 2.8 Antes de abrirla a gente de fuera
- **Cuentas de usuario:** hoy cada familia entra con un enlace secreto, sin contraseña. Para usuarios externos y para cobrar hace falta que cada persona tenga su cuenta (Supabase Auth con email o Google) y que el servidor compruebe quién es. Es el siguiente gran paso previsto.
- **Textos legales:** política de privacidad y condiciones de uso (puedes partir del borrador de StatBench360), y aviso de cookies si se añade analítica.
- **Cobro:** con cuentas de usuario se puede añadir un plan de pago (por ejemplo con Stripe) y limitar funciones del plan gratuito.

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
2. Comprueba que `APP_VERSION` en `index.html` y `VERSION` en `sw.js` tienen el mismo número nuevo (por ejemplo `v7`). Así todos los móviles se actualizan.
3. Añade la versión al **Historial de versiones** de este README.
4. Los móviles cogen la versión nueva al abrir la app con internet; la segunda apertura ya la muestra. El pie indica qué versión tiene cada móvil.

## Límites conocidos

- Cestas privadas: solo en un móvil. Haz copias en Familia → Copias de seguridad.
- En iPhone, si la app no está instalada en la pantalla de inicio, Safari puede borrar los datos tras 7 días sin uso.
- Avisos con la app cerrada: pendiente (ver punto 4).
- No probado todavía en móviles físicos ni con un Supabase real; sí con varios navegadores simulados y servidores de prueba (incluido el cambio de servidor).
- Acceso por enlace secreto, sin cuentas de usuario: suficiente para familias, no para un servicio abierto al público (ver 2.8).
