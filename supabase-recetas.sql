-- ShopList360 v27 · Recetas de Internet (ya instalado en GpMTracker; solo para reinstalar).
-- Cupo de lecturas de recetas: 40 por grupo y 600 en total cada 24 horas.
-- Solo la función sl360-receta-url (con la clave de servicio) puede usarlo; la clave pública no.

create table if not exists public.sl360_web_uso (
  n bigserial primary key,
  g text not null,
  t timestamptz not null default now()
);
create index if not exists sl360_web_uso_g_t on public.sl360_web_uso (g, t);
create index if not exists sl360_web_uso_t on public.sl360_web_uso (t);
alter table public.sl360_web_uso enable row level security;
revoke all on public.sl360_web_uso from anon, authenticated;

create or replace function public.sl360_web_cupo(p_g text)
returns text language plpgsql security definer set search_path = public as $$
begin
  if p_g is null or p_g !~ '^[A-Za-z0-9_-]{20,64}$' then return 'grupo'; end if;
  if not exists (select 1 from sl360_eventos where grupo = p_g limit 1) then return 'grupo'; end if;
  if (select count(*) from sl360_web_uso where g = p_g and t > now() - interval '24 hours') >= 40 then return 'cupo_grupo'; end if;
  if (select count(*) from sl360_web_uso where t > now() - interval '24 hours') >= 600 then return 'cupo_total'; end if;
  insert into sl360_web_uso (g) values (p_g);
  return 'ok';
end $$;

revoke all on function public.sl360_web_cupo(text) from public, anon, authenticated;
grant execute on function public.sl360_web_cupo(text) to service_role;
