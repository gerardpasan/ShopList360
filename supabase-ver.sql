-- ShopList360 · v47 · Compartir un viaje para VERLO sin la app (solo lectura)
-- Ya instalado en GpMTracker. Este archivo es solo para reinstalar.
-- El enlace lleva un código aleatorio; en el servidor se guarda solo su huella (SHA-256).
-- Solo devuelve los eventos de ESA cesta (sin avisos ni invitaciones) y nombre y color de las personas del grupo.
-- Nunca el código del grupo ni claves. Caduca 60 días después de cerrar la cesta. Se puede anular.

create table if not exists public.sl360_ver (
  huella text primary key, grupo text not null, cesta text not null,
  activo boolean not null default true, creado timestamptz not null default now(), visto timestamptz
);
alter table public.sl360_ver enable row level security;
revoke all on table public.sl360_ver from anon, authenticated;

create or replace function public.sl360_ver_alta(g text, codigo text, cesta text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' then raise exception 'grupo no valido'; end if;
  if codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' or cesta is null or cesta !~ '^[A-Za-z0-9_-]{1,64}$' then raise exception 'datos no validos'; end if;
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = cesta) then
    raise exception 'cesta no encontrada'; end if;
  if (select count(*) from public.sl360_ver v where v.grupo = g and v.activo) >= 30 then raise exception 'demasiados enlaces en este grupo'; end if;
  if (select count(*) from public.sl360_ver v where v.creado > now() - interval '1 hour') >= 200 then raise exception 'prueba en un rato'; end if;
  insert into public.sl360_ver(huella, grupo, cesta) values (encode(extensions.digest(codigo, 'sha256'), 'hex'), g, cesta)
  on conflict (huella) do nothing;
  return true;
end $$;

create or replace function public.sl360_ver_baja(g text, codigo text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' then return false; end if;
  update public.sl360_ver set activo = false where huella = encode(extensions.digest(codigo, 'sha256'), 'hex') and grupo = g;
  return found;
end $$;

create or replace function public.sl360_ver_datos(codigo text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v public.sl360_ver; cerr timestamptz; ult text; filas jsonb;
begin
  if codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' then return jsonb_build_object('error','codigo'); end if;
  select * into v from public.sl360_ver where huella = encode(extensions.digest(codigo, 'sha256'), 'hex');
  if not found or not v.activo then return jsonb_build_object('error','codigo'); end if;
  if exists (select 1 from public.sl360_eventos e where e.grupo = v.grupo and e.datos->>'k' = 'cesta.borrar' and e.datos->>'c' = v.cesta) then
    return jsonb_build_object('error','borrada'); end if;
  select e.datos->>'k', e.recibido into ult, cerr from public.sl360_eventos e
    where e.grupo = v.grupo and e.datos->>'c' = v.cesta and e.datos->>'k' in ('cesta.cerrar','cesta.reabrir') order by e.n desc limit 1;
  if ult = 'cesta.cerrar' and cerr < now() - interval '60 days' then return jsonb_build_object('error','caducado'); end if;
  select coalesce(jsonb_agg(x.d order by x.n), '[]'::jsonb) into filas from (
    select e.n, e.datos d from public.sl360_eventos e
      where e.grupo = v.grupo and e.datos->>'c' = v.cesta
        and (e.datos->>'k' like 'cesta.%' or e.datos->>'k' like 'item.%') and e.datos->>'k' not in ('cesta.invitar')
    union all
    select e.n, jsonb_build_object('id', e.datos->>'id', 't', e.datos->'t', 'a', e.datos->>'a', 'an', e.datos->>'an', 'k', e.datos->>'k',
             'd', jsonb_strip_nulls(jsonb_build_object('color', e.datos->'d'->>'color', 'quien', e.datos->'d'->>'quien'))) d
      from public.sl360_eventos e
      where e.grupo = v.grupo and e.datos->>'k' in ('miembro.unir','miembro.editar','miembro.salir','miembro.quitar')
    order by 1 limit 4000) x;
  update public.sl360_ver set visto = now() where huella = v.huella and (visto is null or visto < now() - interval '1 minute');
  return jsonb_build_object('ok', true, 'cesta', v.cesta, 'filas', filas);
end $$;
-- Además, sl360_limpiar_inactivos() borra también los enlaces (sl360_ver) de los grupos inactivos.

-- ============ v56 · Enlaces de invitación cortos ============
-- El enlace lleva solo el código del grupo (y la cesta); el nombre se pide aquí.
create or replace function public.sl360_inv_info(g text, c text default null)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare gn text; cn text;
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' then return null; end if;
  select left(e.datos->'d'->>'nombre', 60) into gn from public.sl360_eventos e
    where e.grupo = g and e.datos->>'k' = 'grupo.nombre' order by e.n desc limit 1;
  if gn is null then return null; end if;
  if c is not null and c ~ '^[A-Za-z0-9_-]{1,64}$' then
    select left(e.datos->'d'->>'nombre', 60) into cn from public.sl360_eventos e
      where e.grupo = g and e.datos->>'c' = c and e.datos->>'k' in ('cesta.crear','cesta.editar') and e.datos->'d' ? 'nombre'
      order by e.n desc limit 1;
  end if;
  return jsonb_strip_nulls(jsonb_build_object('grupo', gn, 'cesta', cn));
end $$;
