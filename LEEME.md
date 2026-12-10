# ShopList360: puesta en marcha

Misma receta que StatBench360: GitHub Pages para la app y un proyecto gratuito de Supabase para compartir entre la familia.

## Qué hay en la carpeta

- `index.html`: la app entera.
- `sw.js`: hace que funcione sin cobertura.
- `manifest.webmanifest` e `icons/`: el icono y el nombre al instalarla en el móvil.
- `supabase.sql`: la tabla y las dos funciones para sincronizar.

## 1. Publicar la app (5 minutos)

1. En github.com, crea un repositorio **público** llamado `shoplist360`.
2. **Add file → Upload files**: sube el **contenido** de la carpeta (`index.html` y `sw.js` en la raíz) y la carpeta `icons/`. **Commit changes**.
3. **Settings → Pages → Deploy from a branch → main / (root) → Save**.
4. En 1–2 minutos estará en `https://TU_USUARIO.github.io/shoplist360/`.

El repositorio solo contiene la app. Las cestas viven en cada móvil y, si conectas Supabase, en tu proyecto de Supabase.

## 2. Conectar la sincronización (una sola vez)

Puedes reutilizar el proyecto de Supabase de StatBench360: las tablas no se mezclan (todo empieza por `sl360_`).

1. En supabase.com abre tu proyecto (o crea uno gratuito).
2. **SQL Editor → New query**, pega el contenido de `supabase.sql` y pulsa **Run**.
3. En **Project Settings → API** copia la **Project URL** y la clave **anon public**.
4. En la app: **Familia → Sincronización → Conectar**, pega las dos y pulsa **Guardar y probar**. Debe aparecer «Al día».

## 3. Invitar a la familia

**Familia → Invitar → Enviar por WhatsApp**. Al abrir el enlace, cada persona escribe su nombre y entra directamente. No hay contraseñas.

Quien tenga el enlace puede ver y cambiar las cestas compartidas, así que envíalo solo a la familia. Las cestas privadas nunca salen del móvil de quien las crea.

## Cómo funciona por dentro

Cada acción (añadir, tachar, editar, cerrar…) se guarda como un movimiento con quién y cuándo. Ese registro es a la vez el historial que ves en «Actividad» y lo que se sincroniza:

- Sin cobertura, los movimientos se guardan en el móvil y la cabecera muestra «SIN CONEXIÓN · N por enviar».
- Al volver la conexión se envían solos y se descargan los de los demás (cada 15 s con la app abierta).
- Si dos personas tocan lo mismo a la vez, gana el último cambio; no se pierde nada del historial.

## Actualizar la app

Sustituye `index.html` en GitHub y sube el número de `VERSION` en `sw.js` (de `'v1'` a `'v2'`). Los móviles se actualizan al abrir la app con internet; la segunda apertura ya muestra la versión nueva.

## Límites de esta versión

- Las cestas privadas solo están en un móvil: si lo pierdes sin haber guardado copia (Familia → Copias de seguridad), se pierden.
- En iPhone, si no se instala en la pantalla de inicio, Safari puede borrar los datos tras 7 días sin uso.
- El acceso es por enlace, no por usuario y contraseña. Para una familia suele bastar; para algo más abierto habría que añadir cuentas.
