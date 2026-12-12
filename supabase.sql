-- ShopList360: ejecuta esto una sola vez en Supabase → SQL Editor → New query → Run.
-- Guarda cada cambio de cada familia como un "evento". Nadie puede leer la tabla directamente:
-- solo a través de las dos funciones, y solo con el código secreto de su familia.

create table if not exists public.sl360_eventos (
  n        bigserial primary key,
  id       text unique not null,
  grupo    text not null,
  datos    jsonb not null,
  recibido timestamptz not null default now()
);
create index if not exists sl360_eventos_grupo_n on public.sl360_eventos (grupo, n);

alter table public.sl360_eventos enable row level security;
revoke all on public.sl360_eventos from anon, authenticated;

create or replace function public.sl360_push(g text, filas jsonb)
returns integer language plpgsql security definer set search_path = public as $$
declare k integer;
begin
  if g is null or length(g) < 20 then raise exception 'grupo no valido'; end if;
  insert into sl360_eventos (id, grupo, datos)
  select f->>'id', g, f->'datos'
  from jsonb_array_elements(filas) f
  where f->>'id' is not null
  on conflict (id) do nothing;
  get diagnostics k = row_count;
  return k;
end $$;

create or replace function public.sl360_pull(g text, desde bigint)
returns table (n bigint, datos jsonb) language sql stable security definer set search_path = public as $$
  select e.n, e.datos from sl360_eventos e
  where e.grupo = g and length(g) >= 20 and e.n > desde
  order by e.n limit 500;
$$;

revoke all on function public.sl360_push(text, jsonb) from public;
revoke all on function public.sl360_pull(text, bigint) from public;
grant execute on function public.sl360_push(text, jsonb) to anon, authenticated;
grant execute on function public.sl360_pull(text, bigint) to anon, authenticated;

-- ===== v20 (12/12/2026) · Seguridad: límites para que nadie pueda llenar la base de datos =====
create index if not exists sl360_eventos_recibido on public.sl360_eventos (recibido);
create index if not exists sl360_eventos_grupo_recibido on public.sl360_eventos (grupo, recibido);

create or replace function public.sl360_push(g text, filas jsonb) returns integer
language plpgsql security definer set search_path=public as $$
declare k integer; n_filas integer;
begin
  if g is null or length(g) < 20 or length(g) > 100 or g !~ '^[A-Za-z0-9_-]+$' then raise exception 'grupo no valido'; end if;
  if filas is null or jsonb_typeof(filas) <> 'array' then raise exception 'datos no validos'; end if;
  n_filas := jsonb_array_length(filas);
  if n_filas = 0 then return 0; end if;
  if n_filas > 200 then raise exception 'demasiadas filas (max 200 por envio)'; end if;
  if pg_total_relation_size('public.sl360_eventos') > 300*1024*1024 then raise exception 'servidor lleno'; end if;
  if (select count(*) from sl360_eventos where recibido > now() - interval '10 minutes') > 3000 then raise exception 'demasiados cambios, prueba en unos minutos'; end if;
  if (select count(*) from sl360_eventos where grupo = g and recibido > now() - interval '10 minutes') > 600 then raise exception 'demasiados cambios en este grupo, prueba en unos minutos'; end if;
  insert into sl360_eventos (id, grupo, datos)
  select f->>'id', g, f->'datos'
  from jsonb_array_elements(filas) f
  where f->>'id' ~ '^[A-Za-z0-9_-]{1,80}$'
    and jsonb_typeof(f->'datos') = 'object'
    and octet_length((f->'datos')::text) <= 8000
  on conflict (id) do nothing;
  get diagnostics k = row_count;
  return k;
end $$;

create or replace function public.sl360_pull(g text, desde bigint) returns table(n bigint, datos jsonb)
language sql stable security definer set search_path=public as $$
  select e.n, e.datos from sl360_eventos e
  where g ~ '^[A-Za-z0-9_-]{20,100}$' and e.grupo = g and e.n > coalesce(desde,0)
  order by e.n limit 500 $$;
