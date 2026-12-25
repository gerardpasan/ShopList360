-- ShopList360 · v40 · Añadir productos con Siri (Apple Watch, iPhone, CarPlay, HomePod)
-- Un «código de Siri» es de UNA persona en UN grupo y sirve SOLO para añadir productos. No deja leer ni borrar nada.
-- Desde la v42 los productos van a la cesta elegida en la app (sl360_voz_cesta); si se elimina o se cierra, a la compra semanal más reciente del grupo.
-- En el servidor se guarda la huella (SHA-256) del código, nunca el código.
-- Ya instalado en GpMTracker. Este archivo es solo para reinstalar.

create table if not exists public.sl360_voz (
  huella text primary key,              -- sha256 hex del código
  grupo  text not null,                 -- código secreto del grupo (como en sl360_eventos.grupo)
  cesta  text not null,
  uid    text not null,                 -- quién creó el código (los productos salen a su nombre, marcados con d.via='siri')
  nombre text not null,
  activo boolean not null default true,
  creado timestamptz not null default now(),
  usado  timestamptz,
  dia    date,
  usos   integer not null default 0     -- productos añadidos ese día
);
alter table public.sl360_voz enable row level security;  -- sin políticas: nadie la lee directamente

-- Alta de un código (desde la app). Hay que conocer el código del grupo.
create or replace function public.sl360_voz_alta(g text, codigo text, cesta text, uid text, nombre text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' then raise exception 'grupo no valido'; end if;
  if codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' then raise exception 'codigo no valido'; end if;
  if cesta is null or cesta !~ '^[A-Za-z0-9_-]{1,64}$' or uid is null or uid !~ '^[A-Za-z0-9_-]{1,64}$' then raise exception 'datos no validos'; end if;
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = cesta) then
    raise exception 'cesta no encontrada'; end if;
  if (select count(*) from public.sl360_voz v where v.grupo = g and v.activo) >= 30 then raise exception 'demasiados codigos en este grupo'; end if;
  if (select count(*) from public.sl360_voz v where v.creado > now() - interval '1 hour') >= 200 then raise exception 'prueba en un rato'; end if;
  insert into public.sl360_voz(huella, grupo, cesta, uid, nombre)
  values (encode(extensions.digest(codigo, 'sha256'), 'hex'), g, cesta, uid, left(coalesce(nullif(trim(nombre),''),'Alguien'), 30))
  on conflict (huella) do nothing;
  return true;
end $$;

-- Anular un código (desde la app). Solo quien conoce el código del grupo.
create or replace function public.sl360_voz_baja(g text, codigo text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' then return false; end if;
  update public.sl360_voz set activo = false where huella = encode(extensions.digest(codigo, 'sha256'), 'hex') and grupo = g;
  return found;
end $$;

-- v42: ¿la cesta existe, no se ha eliminado y no está cerrada?
create or replace function public.sl360_voz_cesta_ok(g text, c text)
returns boolean language sql stable security definer set search_path = '' as $$
  select c is not null
    and exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = c)
    and not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.borrar' and e.datos->>'c' = c)
    and coalesce((select e.datos->>'k' from public.sl360_eventos e where e.grupo = g and e.datos->>'c' = c
                  and e.datos->>'k' in ('cesta.cerrar','cesta.reabrir') order by e.n desc limit 1), 'cesta.reabrir') <> 'cesta.cerrar'
$$;

-- v42: cambiar a qué cesta van los productos de Siri (desde la app; hay que conocer el código del grupo)
create or replace function public.sl360_voz_cesta(g text, codigo text, cesta text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$'
     or cesta is null or cesta !~ '^[A-Za-z0-9_-]{1,64}$' then return false; end if;
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = cesta) then
    raise exception 'cesta no encontrada'; end if;
  update public.sl360_voz set cesta = sl360_voz_cesta.cesta
    where huella = encode(extensions.digest(codigo, 'sha256'), 'hex') and grupo = g and activo;
  return found;
end $$;

-- Añadir productos con un código (solo la función sl360-voz, con la clave de servicio).
-- items: [{"nombre":"Leche","cant":"2"}, ...] ya separados por la función.
create or replace function public.sl360_voz_add(codigo text, items jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v public.sl360_voz; ahora bigint := (extract(epoch from clock_timestamp())*1000)::bigint;
  it jsonb; nom text; cant text; i int := 0; hechos text[] := '{}'; cnom text; ult text; eid text; dest text;
begin
  if codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' then return jsonb_build_object('error','codigo'); end if;
  select * into v from public.sl360_voz where huella = encode(extensions.digest(codigo, 'sha256'), 'hex');
  if not found or not v.activo then return jsonb_build_object('error','codigo'); end if;
  if items is null or jsonb_typeof(items) <> 'array' or jsonb_array_length(items) = 0 then return jsonb_build_object('error','vacio'); end if;
  if jsonb_array_length(items) > 20 then return jsonb_build_object('error','muchos'); end if;
  -- v42: la cesta elegida; si se eliminó o se cerró, la compra semanal más reciente del grupo
  dest := v.cesta;
  if not public.sl360_voz_cesta_ok(v.grupo, dest) then
    select e.datos->>'c' into dest from public.sl360_eventos e
      where e.grupo = v.grupo and e.datos->>'k' = 'cesta.crear' and e.datos->'d'->>'tipo' = 'abierta' and public.sl360_voz_cesta_ok(v.grupo, e.datos->>'c')
      order by e.n desc limit 1;
    if dest is null then return jsonb_build_object('error','cesta'); end if;
  end if;
  -- quien creó el código sigue en el grupo (si salió o lo quitaron, el código deja de valer)
  select e.datos->>'k' into ult from public.sl360_eventos e where e.grupo = v.grupo
    and ((e.datos->>'k' in ('miembro.unir','miembro.salir') and e.datos->>'a' = v.uid) or (e.datos->>'k' = 'miembro.quitar' and e.datos->'d'->>'quien' = v.uid))
    order by e.n desc limit 1;
  if ult in ('miembro.salir','miembro.quitar') then
    update public.sl360_voz set activo = false where huella = v.huella; return jsonb_build_object('error','fuera'); end if;
  -- límites: por código y día, por grupo y en total (los mismos que sl360_push)
  if v.dia = current_date and v.usos + jsonb_array_length(items) > 80 then return jsonb_build_object('error','cupo'); end if;
  if pg_total_relation_size('public.sl360_eventos') > 300*1024*1024 then return jsonb_build_object('error','lleno'); end if;
  if (select count(*) from public.sl360_eventos where recibido > now() - interval '10 minutes') > 3000
     or (select count(*) from public.sl360_eventos where grupo = v.grupo and recibido > now() - interval '10 minutes') > 600 then
    return jsonb_build_object('error','ritmo'); end if;
  for it in select * from jsonb_array_elements(items) loop
    if jsonb_typeof(it) <> 'object' then continue; end if;
    nom := left(trim(regexp_replace(coalesce(it->>'nombre',''), '[[:cntrl:]<>]', '', 'g')), 60);
    cant := left(trim(regexp_replace(coalesce(it->>'cant',''), '[[:cntrl:]<>]', '', 'g')), 20);
    if nom = '' then continue; end if;
    i := i + 1; eid := 'v' || encode(extensions.gen_random_bytes(9), 'hex');
    insert into public.sl360_eventos(id, grupo, datos) values (eid, v.grupo,
      jsonb_build_object('id', eid, 't', ahora + i, 'a', v.uid, 'an', left(v.nombre, 40), 'k', 'item.add', 'c', dest,
        'p', 'v' || encode(extensions.gen_random_bytes(7), 'hex'),
        'd', jsonb_build_object('nombre', nom, 'cant', cant, 'via', 'siri')));
    hechos := hechos || (nom || case when cant <> '' then ' (' || cant || ')' else '' end);
  end loop;
  update public.sl360_voz set usado = now(), usos = case when dia = current_date then usos else 0 end + i, dia = current_date where huella = v.huella;
  select left(e.datos->'d'->>'nombre', 60) into cnom from public.sl360_eventos e
    where e.grupo = v.grupo and e.datos->>'c' = dest and e.datos->>'k' in ('cesta.crear','cesta.editar') and e.datos->'d' ? 'nombre'
    order by e.n desc limit 1;
  return jsonb_build_object('ok', true, 'cesta', coalesce(cnom, 'la cesta'), 'hechos', to_jsonb(hechos));
end $$;

-- Permisos: la tabla no se lee desde fuera; añadir solo lo puede llamar la función sl360-voz (clave de servicio).
-- sl360_voz_alta, sl360_voz_baja y sl360_voz_cesta sí son públicas: comprueban el código del grupo.
revoke all on table public.sl360_voz from anon, authenticated;
revoke execute on function public.sl360_voz_add(text, jsonb) from public, anon, authenticated;
revoke execute on function public.sl360_voz_cesta_ok(text, text) from public, anon, authenticated;
grant execute on function public.sl360_voz_add(text, jsonb) to service_role;

-- ============ v42 · Siri también en cestas PRIVADAS ============
-- Las cestas privadas no están en el servidor. El código privado guarda la clave PÚBLICA del móvil;
-- la función sl360-voz cifra lo dictado para ese móvil (ECDH P-256 + AES-GCM) y lo deja en un buzón.
-- La app lo recoge al sincronizar, lo añade a la cesta privada elegida (en el móvil) y lo borra del servidor.
-- El servidor no puede leer el contenido. Lo que no se recoge en 14 días se borra.
alter table public.sl360_voz alter column grupo drop not null;
alter table public.sl360_voz alter column cesta drop not null;
alter table public.sl360_voz add column if not exists pub jsonb;
create table if not exists public.sl360_voz_buzon (
  id bigserial primary key, huella text not null, blob jsonb not null, creado timestamptz not null default now());
create index if not exists sl360_voz_buzon_huella on public.sl360_voz_buzon(huella, id);
alter table public.sl360_voz_buzon enable row level security;
-- Funciones (definición completa aplicada en la migración sl360_v42_voz_privadas):
--   sl360_voz_alta_priv(codigo, pub)      pública  · alta de un código privado con la clave pública del móvil
--   sl360_voz_priv_pub(codigo)            servicio · devuelve la clave pública (para cifrar en sl360-voz)
--   sl360_voz_buzon_add(codigo, blob, n)  servicio · guarda el bloque cifrado (máx. 8 KB, 100 pendientes, 80 productos/día); borra lo de más de 14 días
--   sl360_voz_recoger(codigo)             pública  · la app recoge sus bloques (máx. 50)
--   sl360_voz_borrar(codigo, ids)         pública  · la app borra lo recogido
--   sl360_voz_baja_priv(codigo)           pública  · anula el código y vacía su buzón
revoke all on table public.sl360_voz_buzon from anon, authenticated;
revoke all on sequence public.sl360_voz_buzon_id_seq from anon, authenticated;
revoke execute on function public.sl360_voz_priv_pub(text) from public, anon, authenticated;
revoke execute on function public.sl360_voz_buzon_add(text, jsonb, integer) from public, anon, authenticated;
grant execute on function public.sl360_voz_priv_pub(text) to service_role;
grant execute on function public.sl360_voz_buzon_add(text, jsonb, integer) to service_role;
