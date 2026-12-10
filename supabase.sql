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
