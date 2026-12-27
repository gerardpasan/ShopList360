-- ShopList360 · Recordatorios de temporada (opcionales, apagados por defecto)
alter table public.sl360_push_subs add column if not exists temporada boolean not null default false;
alter table public.sl360_push_subs add column if not exists usado timestamptz;

create table if not exists public.sl360_temporada(
  id text primary key check (id ~ '^[a-z0-9_-]{2,40}$'),
  dia text not null check (dia ~ '^(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$'),
  titulo text not null check (length(titulo) between 1 and 60),
  cuerpo text not null check (length(cuerpo) between 1 and 200),
  url text not null default '#cestas' check (url ~ '^#[A-Za-z0-9_=-]{1,80}$'),
  activo boolean not null default true);
create table if not exists public.sl360_temporada_env(
  endpoint text not null, id text not null, anio int not null, enviado timestamptz not null default now(),
  primary key(endpoint,id,anio));
create index if not exists sl360_temporada_env_ep on public.sl360_temporada_env(endpoint, enviado);
alter table public.sl360_temporada enable row level security;
alter table public.sl360_temporada_env enable row level security;
revoke all on public.sl360_temporada, public.sl360_temporada_env from anon, authenticated;

insert into public.sl360_temporada(id,dia,titulo,cuerpo,url) values
('navidad-1','12-04','🎄 Empieza la compra de Navidad','Haz la cesta con tiempo y ve apuntando turrones, cava y lo de cada año.','#nueva'),
('navidad-2','12-15','🎄 La compra de Navidad, sin agobios','Repasa la cesta con la familia antes de que llegue la semana grande.','#cestas'),
('nochevieja-1','12-22','🍇 Uvas, cava y roscón','Apunta lo de Nochevieja y Reyes ahora y te olvidas.','#nueva'),
('nochevieja-2','12-29','🍇 ¿Uvas para las doce?','Que no falten. Y el roscón, ¿ya está encargado?','#cestas'),
('verano-1','06-12','🍉 Llega el verano','Playa, barbacoa o escapada: prepara una cesta compartida.','#nueva'),
('verano-2','06-24','☀️ ¿Lista la compra de verano?','Cada uno trae lo suyo y nadie repite.','#cestas'),
('cole-1','08-20','🎒 Vuelta al cole','Empieza la lista de material, almuerzos y meriendas sin prisas.','#nueva'),
('cole-2','08-31','🎒 Último repaso para el cole','¿Falta algo de la lista?','#cestas'),
('santos-1','10-18','🌰 Castañas y panellets','Ve preparando la cesta de Todos los Santos.','#nueva'),
('santos-2','10-27','🎃 Todos los Santos, esta semana','¿Qué falta para la fiesta?','#cestas')
on conflict (id) do nothing;

-- La app enciende o apaga los recordatorios de este móvil y, de paso, marca que se ha usado (para no avisar a quien ya la usa)
create or replace function public.sl360_push_temp(ep text, on_ boolean)
returns boolean language sql security definer set search_path = '' as $$
  update public.sl360_push_subs s set temporada = coalesce(on_, false), usado = now()
  where s.endpoint = ep and s.activo and length(ep) <= 1000
  returning true
$$;
revoke all on function public.sl360_push_temp(text, boolean) from public;
grant execute on function public.sl360_push_temp(text, boolean) to anon, authenticated;
