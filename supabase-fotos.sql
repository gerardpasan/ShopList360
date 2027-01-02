-- ShopList360 · v57 · Foto del ticket en los gastos de viaje
-- Ya instalado en GpMTracker. Este archivo es solo para reinstalar.
-- La app reduce la foto (≤ ~280 KB) y la manda como data:image/jpeg;base64,...
-- Se guarda SIN cifrar; solo se puede pedir con el código del grupo o con el enlace «Compartir para ver» de ese viaje.
-- Límites: 100 fotos por viaje, 25 MB por grupo, 150 MB en total, 300 subidas cada 10 min.
-- Borrado: viajes eliminados, gastos eliminados hace > 7 días, viajes cerrados hace > 90 días (sl360_fotos_limpiar, diaria).

create table if not exists public.sl360_fotos (
  id text primary key, grupo text not null, cesta text not null, item text not null,
  img text not null, tam integer not null, creado timestamptz not null default now()
);
create index if not exists sl360_fotos_gc on public.sl360_fotos(grupo, cesta);
alter table public.sl360_fotos enable row level security;
revoke all on table public.sl360_fotos from anon, authenticated;

create or replace function public.sl360_foto_subir(g text, cesta text, item text, id text, img text)
returns boolean language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare t integer;
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' then raise exception 'grupo no valido'; end if;
  if cesta !~ '^[A-Za-z0-9_-]{1,64}$' or item !~ '^[A-Za-z0-9_-]{1,64}$' or id !~ '^[A-Za-z0-9_-]{10,40}$' then raise exception 'datos no validos'; end if;
  if img is null or img !~ '^data:image/(jpeg|webp);base64,[A-Za-z0-9+/]+=*$' then raise exception 'imagen no valida'; end if;
  t := length(img);
  if t > 360000 then raise exception 'foto demasiado grande'; end if;
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = cesta) then
    raise exception 'cesta no encontrada'; end if;
  if (select count(*) from public.sl360_fotos f where f.grupo = g and f.cesta = cesta) >= 100 then raise exception 'maximo 100 fotos por viaje'; end if;
  if (select coalesce(sum(f.tam),0) from public.sl360_fotos f where f.grupo = g) + t > 25*1024*1024 then raise exception 'el grupo ha llegado al limite de fotos'; end if;
  if pg_total_relation_size('public.sl360_fotos') > 150*1024*1024 then raise exception 'servidor lleno de fotos'; end if;
  if (select count(*) from public.sl360_fotos f where f.creado > now() - interval '10 minutes') > 300 then raise exception 'prueba en unos minutos'; end if;
  insert into public.sl360_fotos as f (id, grupo, cesta, item, img, tam) values (id, g, cesta, item, img, t)
  on conflict on constraint sl360_fotos_pkey do nothing;
  return true;
end $$;

create or replace function public.sl360_foto_bajar(g text, id text)
returns text language plpgsql stable security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or id is null or id !~ '^[A-Za-z0-9_-]{10,40}$' then return null; end if;
  return (select f.img from public.sl360_fotos f where f.id = sl360_foto_bajar.id and f.grupo = g);
end $$;

create or replace function public.sl360_foto_borrar(g text, id text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or id is null or id !~ '^[A-Za-z0-9_-]{10,40}$' then return false; end if;
  delete from public.sl360_fotos f where f.id = sl360_foto_borrar.id and f.grupo = g;
  return found;
end $$;

create or replace function public.sl360_ver_foto(codigo text, id text)
returns text language plpgsql stable security definer set search_path = '' as $$
declare v public.sl360_ver;
begin
  if codigo is null or codigo !~ '^[A-Za-z0-9_-]{22,64}$' or id is null or id !~ '^[A-Za-z0-9_-]{10,40}$' then return null; end if;
  select * into v from public.sl360_ver w where w.huella = encode(extensions.digest(codigo, 'sha256'), 'hex') and w.activo;
  if not found then return null; end if;
  return (select f.img from public.sl360_fotos f where f.id = sl360_ver_foto.id and f.grupo = v.grupo and f.cesta = v.cesta);
end $$;

create or replace function public.sl360_fotos_limpiar()
returns integer language plpgsql security definer set search_path = '' as $$
declare k integer;
begin
  delete from public.sl360_fotos f where
    exists (select 1 from public.sl360_eventos e where e.grupo = f.grupo and e.datos->>'c' = f.cesta and e.datos->>'k' = 'cesta.borrar')
    or coalesce((select e.datos->>'k' = 'item.del' and e.recibido < now() - interval '7 days'
                 from public.sl360_eventos e where e.grupo = f.grupo and e.datos->>'p' = f.item and e.datos->>'k' in ('item.del','item.restore')
                 order by e.n desc limit 1), false)
    or coalesce((select e.datos->>'k' = 'cesta.cerrar' and e.recibido < now() - interval '90 days'
                 from public.sl360_eventos e where e.grupo = f.grupo and e.datos->>'c' = f.cesta and e.datos->>'k' in ('cesta.cerrar','cesta.reabrir')
                 order by e.n desc limit 1), false)
    or not exists (select 1 from public.sl360_eventos e where e.grupo = f.grupo);
  get diagnostics k = row_count;
  return k;
end $$;
revoke execute on function public.sl360_fotos_limpiar() from public, anon, authenticated;
-- sl360_limpiar_inactivos() llama a sl360_fotos_limpiar() y borra también las fotos de los grupos inactivos.
