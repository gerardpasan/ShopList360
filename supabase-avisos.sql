-- ShopList360 · Avisos al móvil con la app cerrada (v18, reforzado en v20)
-- YA INSTALADO en el proyecto GpMTracker el 11/12/2026. Este archivo sirve para reinstalarlo en otro proyecto.
-- Requiere antes supabase.sql. Después hay que desplegar la Edge Function "sl360-push" (archivos
-- sl360-push-index.ts como index.ts y sl360-push-webpush.ts como webpush.ts, con "Verify JWT" desactivado)
-- y cambiar TU-PROYECTO en la tarea programada del final.

create table if not exists public.sl360_push_subs(
  endpoint text primary key, p256dh text not null, auth text not null, uid text,
  grupos text[] not null default '{}', creado timestamptz not null default now(), visto timestamptz not null default now(),
  activo boolean not null default true);
create table if not exists public.sl360_push_prog(
  id text primary key, uid text not null, t timestamptz not null,
  titulo text, cuerpo text, url text, enviado timestamptz, borrado boolean not null default false);
create table if not exists public.sl360_push_enviados(id text primary key, en timestamptz not null default now());
create table if not exists public.sl360_push_cfg(k text primary key, v jsonb not null);
alter table public.sl360_push_subs enable row level security;
alter table public.sl360_push_prog enable row level security;
alter table public.sl360_push_enviados enable row level security;
alter table public.sl360_push_cfg enable row level security;
insert into public.sl360_push_cfg(k,v) values
  ('cursor', jsonb_build_object('n', coalesce((select max(n) from public.sl360_eventos),0))),
  ('cron', jsonb_build_object('t', replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','')))
on conflict (k) do nothing;

-- Para la app
create or replace function public.sl360_push_vapid() returns text
language sql security definer set search_path=public stable as
$$ select v->>'pub' from sl360_push_cfg where k='vapid' $$;

create or replace function public.sl360_push_alta(sub jsonb, uid text, grupos text[]) returns boolean
language plpgsql security definer set search_path=public as $$
declare ep text := sub->>'endpoint'; gs text[];
begin
  if ep is null or ep !~ '^https://' or length(ep)>1000 then raise exception 'suscripcion no valida'; end if;
  if (sub->'keys'->>'p256dh') is null or (sub->'keys'->>'auth') is null then raise exception 'faltan claves'; end if;
  select coalesce(array_agg(x),'{}') into gs from unnest(coalesce(grupos,'{}')) x where length(x)>=20;
  if coalesce(array_length(gs,1),0)>50 then raise exception 'demasiados grupos'; end if;
  insert into sl360_push_subs(endpoint,p256dh,auth,uid,grupos,visto,activo)
  values(ep, sub->'keys'->>'p256dh', sub->'keys'->>'auth', left(uid,64), gs, now(), true)
  on conflict (endpoint) do update set p256dh=excluded.p256dh, auth=excluded.auth, uid=excluded.uid, grupos=excluded.grupos, visto=now(), activo=true;
  return true;
end $$;

create or replace function public.sl360_push_baja(endpoint text) returns boolean
language sql security definer set search_path=public as
$$ update sl360_push_subs s set activo=false where s.endpoint=sl360_push_baja.endpoint returning true $$;

create or replace function public.sl360_push_prog_set(id text, uid text, t bigint, titulo text, cuerpo text, url text) returns boolean
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
  if $1 is null or $2 is null or length($2)<4 then raise exception 'datos no validos'; end if;
  insert into sl360_push_prog(id,uid,t,titulo,cuerpo,url)
  values(left($1,64), left($2,64), to_timestamp($3/1000.0), left($4,120), left($5,300), left($6,300))
  on conflict (id) do update set t=excluded.t, titulo=excluded.titulo, cuerpo=excluded.cuerpo, url=excluded.url, enviado=null, borrado=false
  where sl360_push_prog.uid=excluded.uid;
  return true;
end $$;

create or replace function public.sl360_push_prog_del(id text, uid text) returns boolean
language sql security definer set search_path=public as
$$ update sl360_push_prog p set borrado=true where p.id=sl360_push_prog_del.id and p.uid=sl360_push_prog_del.uid returning true $$;

-- Para la Edge Function (exigen el código de sl360_push_cfg 'cron')
create or replace function public.sl360_push_ok(token text) returns boolean
language sql stable security definer set search_path=public as
$$ select token is not null and token = (select v->>'t' from sl360_push_cfg where k='cron') $$;

create or replace function public.sl360_push_clave(token text) returns jsonb
language plpgsql security definer set search_path=public as $$
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;
  return (select v from sl360_push_cfg where k='vapid');
end $$;

create or replace function public.sl360_push_clave_set(token text, v jsonb) returns jsonb
language plpgsql security definer set search_path=public as $$
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;
  insert into sl360_push_cfg(k,v) values('vapid',v) on conflict (k) do nothing;
  return (select x.v from sl360_push_cfg x where x.k='vapid');
end $$;

create or replace function public.sl360_push_caducadas(token text, endpoints text[]) returns integer
language plpgsql security definer set search_path=public as $$
declare k integer;
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;
  update sl360_push_subs set activo=false where endpoint = any(endpoints); get diagnostics k = row_count; return k;
end $$;

create or replace function public.sl360_push_cesta(g text, c text) returns text
language sql stable security definer set search_path=public as $$
  select e.datos->'d'->>'nombre' from sl360_eventos e
  where e.grupo=g and e.datos->>'c'=c and e.datos->>'k' in ('cesta.crear','cesta.editar') and e.datos->'d' ? 'nombre'
  order by (e.datos->>'t')::bigint desc limit 1 $$;

create or replace function public.sl360_push_trabajo(token text) returns jsonb
language plpgsql security definer set search_path=public as $$
declare
  ahora bigint := (extract(epoch from now())*1000)::bigint;
  cur bigint; maxn bigint; out jsonb := '[]'::jsonb; r record;
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;
  -- 1) Recordatorios de grupo vencidos (no quitados, no enviados)
  for r in
    select e.grupo g, e.datos->'d'->>'id' aid, e.datos->>'c' c, e.datos->'d'->>'txt' txt
    from sl360_eventos e
    where e.datos->>'k'='aviso.crear'
      and (e.datos->'d'->>'t')::bigint <= ahora and (e.datos->'d'->>'t')::bigint > ahora - 6*3600*1000
      and not exists (select 1 from sl360_push_enviados x where x.id = e.datos->'d'->>'id')
      and not exists (select 1 from sl360_eventos b where b.grupo=e.grupo and b.datos->>'k'='aviso.borrar' and b.datos->'d'->>'id' = e.datos->'d'->>'id')
  loop
    insert into sl360_push_enviados(id) values (r.aid) on conflict do nothing;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', coalesce(r.txt,'Recordatorio') || coalesce(' · '||sl360_push_cesta(r.g,r.c),''),
      'url','#cesta-'||r.c,'tag','sl360-av-'||r.aid,'tipo','aviso'))
      from sl360_push_subs s where s.activo and r.g = any(s.grupos)),'[]'::jsonb);
  end loop;
  -- 2) Recordatorios «solo a mí»
  for r in select * from sl360_push_prog p where not p.borrado and p.enviado is null and p.t <= now() and p.t > now() - interval '6 hours' loop
    update sl360_push_prog set enviado=now() where id=r.id;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', coalesce(r.cuerpo,'Recordatorio'),'url',coalesce(r.url,''),'tag','sl360-av-'||r.id,'tipo','aviso'))
      from sl360_push_subs s where s.activo and s.uid = r.uid),'[]'::jsonb);
  end loop;
  -- 3) Cambios de otras personas desde la última vez (uno por móvil y grupo)
  select (v->>'n')::bigint into cur from sl360_push_cfg where k='cursor';
  select coalesce(max(n),cur) into maxn from sl360_eventos;
  if maxn > cur then
    out := out || coalesce((
      with ev as (
        select e.grupo g, e.datos->>'a' a, e.datos->>'an' an, e.datos->>'c' c
        from sl360_eventos e
        where e.n > cur and e.n <= maxn
          and coalesce(e.datos->>'k','') not in ('miembro.clave','aviso.crear','aviso.borrar','producto.ocultar','producto.mostrar')
      ), porsub as (
        select s.endpoint, s.p256dh, s.auth, ev.g,
               count(*) n, array_agg(distinct ev.an) quien, count(distinct ev.c) ncestas, max(ev.c) unac
        from sl360_push_subs s join ev on ev.g = any(s.grupos) and ev.a is distinct from s.uid
        where s.activo
        group by s.endpoint, s.p256dh, s.auth, ev.g
      )
      select jsonb_agg(jsonb_build_object('endpoint',endpoint,'p256dh',p256dh,'auth',auth,
        'title','ShopList360',
        'body', array_to_string(quien[1:3], ', ') || case when array_length(quien,1)>3 then ' y más' else '' end
                || case when array_length(quien,1)=1 then ' ha hecho ' else ' han hecho ' end
                || case when n=1 then 'un cambio' else n||' cambios' end
                || case when ncestas=1 and unac is not null and sl360_push_cesta(g,unac) is not null then ' en «'||sl360_push_cesta(g,unac)||'»' else '' end,
        'url', case when ncestas=1 and unac is not null then '#cesta-'||unac else '#cestas' end,
        'tag','sl360-cambios','tipo','cambios'))
      from porsub),'[]'::jsonb);
    update sl360_push_cfg set v=jsonb_build_object('n',maxn) where k='cursor';
  end if;
  return out;
end $$;

grant execute on function public.sl360_push_vapid(), public.sl360_push_alta(jsonb,text,text[]), public.sl360_push_baja(text),
  public.sl360_push_prog_set(text,text,bigint,text,text,text), public.sl360_push_prog_del(text,text) to anon, authenticated;
grant execute on function public.sl360_push_clave(text), public.sl360_push_clave_set(text,jsonb), public.sl360_push_caducadas(text,text[]),
  public.sl360_push_trabajo(text) to service_role;

-- Tarea cada minuto (cambia TU-PROYECTO por la referencia del proyecto)
create extension if not exists pg_net;
create extension if not exists pg_cron;
select cron.schedule('sl360-push-cada-minuto', '* * * * *', $$
  select net.http_post(
    url := 'https://TU-PROYECTO.supabase.co/functions/v1/sl360-push',
    headers := jsonb_build_object('Content-Type','application/json','x-sl360',(select v->>'t' from public.sl360_push_cfg where k='cron')),
    body := '{}'::jsonb,
    timeout_milliseconds := 25000) $$);

-- ===== v20 (12/12/2026) · Seguridad =====
-- Funciones internas: sin acceso para la clave pública (solo la Edge Function, con service_role)
revoke execute on function public.sl360_push_clave(text), public.sl360_push_clave_set(text,jsonb), public.sl360_push_caducadas(text,text[]), public.sl360_push_trabajo(text), public.sl360_push_ok(text), public.sl360_push_cesta(text,text) from public, anon, authenticated;
alter table public.sl360_push_prog add column if not exists endpoint text;

-- Alta: solo servicios oficiales de avisos (evita usar el servidor para atacar otras webs)
create or replace function public.sl360_push_alta(sub jsonb, uid text, grupos text[]) returns boolean
language plpgsql security definer set search_path=public as $$
declare ep text := sub->>'endpoint'; host text; gs text[];
begin
  if ep is null or length(ep) > 1000 or ep !~ '^https://[A-Za-z0-9.-]+/' then raise exception 'suscripcion no valida'; end if;
  host := lower(substring(ep from '^https://([A-Za-z0-9.-]+)/'));
  if not (host = 'fcm.googleapis.com' or host = 'updates.push.services.mozilla.com' or host like '%.push.services.mozilla.com'
          or host = 'web.push.apple.com' or host like '%.push.apple.com' or host like '%.notify.windows.com') then
    raise exception 'servicio de avisos no permitido';
  end if;
  if (sub->'keys'->>'p256dh') !~ '^[A-Za-z0-9_-]{80,100}$' or (sub->'keys'->>'auth') !~ '^[A-Za-z0-9_-]{16,30}$' then raise exception 'claves no validas'; end if;
  select coalesce(array_agg(x),'{}') into gs from unnest(coalesce(grupos,'{}')) x where x ~ '^[A-Za-z0-9_-]{20,100}$';
  if coalesce(array_length(gs,1),0) > 50 then raise exception 'demasiados grupos'; end if;
  insert into sl360_push_subs(endpoint,p256dh,auth,uid,grupos,visto,activo)
  values(ep, sub->'keys'->>'p256dh', sub->'keys'->>'auth', left(uid,64), gs, now(), true)
  on conflict (endpoint) do update set p256dh=excluded.p256dh, auth=excluded.auth, uid=excluded.uid, grupos=excluded.grupos, visto=now(), activo=true;
  return true;
end $$;

-- Recordatorios «solo a mí»: por la dirección de avisos del propio móvil (secreta), ya no por persona
create or replace function public.sl360_push_prog_set(id text, uid text, t bigint, titulo text, cuerpo text, url text) returns boolean
language sql security definer set search_path=public as $$ select false $$;
create or replace function public.sl360_push_prog_del(id text, uid text) returns boolean
language sql security definer set search_path=public as $$ select false $$;
create or replace function public.sl360_push_prog_ep(id text, ep text, t bigint, cuerpo text, url text) returns boolean
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
  if $1 !~ '^[A-Za-z0-9_-]{4,64}$' then raise exception 'id no valido'; end if;
  if not exists (select 1 from sl360_push_subs s where s.endpoint = $2 and s.activo) then raise exception 'movil sin avisos'; end if;
  if $3 < (extract(epoch from now())*1000)::bigint - 3600000 or $3 > (extract(epoch from now())*1000)::bigint + 400::bigint*86400000 then raise exception 'fecha no valida'; end if;
  if (select count(*) from sl360_push_prog p where p.endpoint = $2 and not p.borrado and p.enviado is null) >= 200 then raise exception 'demasiados recordatorios'; end if;
  insert into sl360_push_prog(id,uid,endpoint,t,titulo,cuerpo,url)
  values($1, '-', $2, to_timestamp($3/1000.0), '⏰', left($4,200), case when $5 ~ '^#[A-Za-z0-9_-]{1,80}$' then $5 else '#cestas' end)
  on conflict (id) do update set t=excluded.t, cuerpo=excluded.cuerpo, url=excluded.url, enviado=null, borrado=false
  where sl360_push_prog.endpoint = excluded.endpoint;
  return true;
end $$;
create or replace function public.sl360_push_prog_ep_del(id text, ep text) returns boolean
language sql security definer set search_path=public as
$$ update sl360_push_prog p set borrado=true where p.id=$1 and p.endpoint=$2 returning true $$;
grant execute on function public.sl360_push_prog_ep(text,text,bigint,text,text), public.sl360_push_prog_ep_del(text,text) to anon, authenticated;
update public.sl360_push_prog set borrado = true where endpoint is null;
-- Preparación de avisos v20: recordatorios privados por endpoint, textos recortados, enlaces solo internos
create or replace function public.sl360_push_trabajo(token text) returns jsonb
language plpgsql security definer set search_path=public as $$
declare
  ahora bigint := (extract(epoch from now())*1000)::bigint;
  cur bigint; maxn bigint; out jsonb := '[]'::jsonb; r record;
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;
  for r in
    select e.grupo g, e.datos->'d'->>'id' aid,
           case when e.datos->>'c' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->>'c' end c,
           left(e.datos->'d'->>'txt',120) txt
    from sl360_eventos e
    where e.datos->>'k'='aviso.crear'
      and e.datos->'d'->>'id' ~ '^[A-Za-z0-9_-]{1,64}$'
      and e.datos->'d'->>'t' ~ '^[0-9]{10,15}$'
      and (e.datos->'d'->>'t')::bigint <= ahora and (e.datos->'d'->>'t')::bigint > ahora - 6*3600*1000
      and not exists (select 1 from sl360_push_enviados x where x.id = e.datos->'d'->>'id')
      and not exists (select 1 from sl360_eventos b where b.grupo=e.grupo and b.datos->>'k'='aviso.borrar' and b.datos->'d'->>'id' = e.datos->'d'->>'id')
  loop
    insert into sl360_push_enviados(id) values (r.aid) on conflict do nothing;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', left(coalesce(r.txt,'Recordatorio') || coalesce(' · '||sl360_push_cesta(r.g,r.c),''),200),
      'url',coalesce('#cesta-'||r.c,'#cestas'),'tag','sl360-av-'||r.aid,'tipo','aviso'))
      from sl360_push_subs s where s.activo and r.g = any(s.grupos)),'[]'::jsonb);
  end loop;
  for r in select * from sl360_push_prog p where not p.borrado and p.enviado is null and p.endpoint is not null and p.t <= now() and p.t > now() - interval '6 hours' loop
    update sl360_push_prog set enviado=now() where id=r.id;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', left(coalesce(r.cuerpo,'Recordatorio'),200),'url',coalesce(r.url,'#cestas'),'tag','sl360-av-'||r.id,'tipo','aviso'))
      from sl360_push_subs s where s.activo and s.endpoint = r.endpoint),'[]'::jsonb);
  end loop;
  select (v->>'n')::bigint into cur from sl360_push_cfg where k='cursor';
  select coalesce(max(n),cur) into maxn from sl360_eventos;
  if maxn > cur then
    out := out || coalesce((
      with ev as (
        select e.grupo g, e.datos->>'a' a, left(e.datos->>'an',40) an,
               case when e.datos->>'c' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->>'c' end c
        from sl360_eventos e
        where e.n > cur and e.n <= maxn
          and coalesce(e.datos->>'k','') not in ('miembro.clave','aviso.crear','aviso.borrar','producto.ocultar','producto.mostrar')
      ), porsub as (
        select s.endpoint, s.p256dh, s.auth, ev.g,
               count(*) n, array_agg(distinct coalesce(ev.an,'Alguien')) quien, count(distinct ev.c) ncestas, max(ev.c) unac
        from sl360_push_subs s join ev on ev.g = any(s.grupos) and ev.a is distinct from s.uid
        where s.activo
        group by s.endpoint, s.p256dh, s.auth, ev.g
      )
      select jsonb_agg(jsonb_build_object('endpoint',endpoint,'p256dh',p256dh,'auth',auth,
        'title','ShopList360',
        'body', left(array_to_string(quien[1:3], ', ') || case when array_length(quien,1)>3 then ' y más' else '' end
                || case when array_length(quien,1)=1 then ' ha hecho ' else ' han hecho ' end
                || case when n=1 then 'un cambio' else n||' cambios' end
                || case when ncestas=1 and unac is not null and sl360_push_cesta(g,unac) is not null then ' en «'||left(sl360_push_cesta(g,unac),60)||'»' else '' end, 200),
        'url', case when ncestas=1 and unac is not null then '#cesta-'||unac else '#cestas' end,
        'tag','sl360-cambios','tipo','cambios'))
      from porsub),'[]'::jsonb);
    update sl360_push_cfg set v=jsonb_build_object('n',maxn) where k='cursor';
  end if;
  return out;
end $$;

-- ===== v22 (12/12/2026) · Aviso «👋 Nuevo en el grupo» =====
create or replace function public.sl360_push_grupo(g text) returns text
language sql stable security definer set search_path=public as $$
  select left(e.datos->'d'->>'nombre',60) from sl360_eventos e
  where e.grupo=g and e.datos->>'k'='grupo.nombre' and e.datos->'d' ? 'nombre'
  order by e.n desc limit 1 $$;
revoke execute on function public.sl360_push_grupo(text) from public, anon, authenticated;
-- sl360_push_trabajo v22: igual que la v20, añadiendo antes del bloque de «cambios» este bucle,
-- y sacando 'miembro.unir' de los cambios agregados:
--   for r in select e.n, e.grupo g, left(coalesce(e.datos->>'an','Alguien'),40) an, e.datos->>'a' a,
--          case when e.datos->'d'->>'via' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->'d'->>'via' end via
--     from sl360_eventos e where e.n > cur and e.n <= maxn and e.datos->>'k'='miembro.unir'
--       and not exists (miembro.unir anterior de la misma persona en el grupo, posterior a su última salida o expulsión)
--   loop  -> aviso 'tipo':'nuevo', título '👋 Nuevo en el grupo',
--            cuerpo '<nombre> se ha unido a «<grupo>» [desde la cesta «<cesta>»]', url '#cesta-<via>' o '#familia'
--   end loop;
-- (La definición completa instalada se puede ver en Supabase: Database → Functions → sl360_push_trabajo.)


-- ============ v33 (19/12/2026): avisos personales («Avisar a alguien del grupo») ============
-- Apartado 3b: el aviso de una cesta (cesta.invitar) llega solo a las personas avisadas, como «📣 Aviso de X».
-- Y ya no cuenta como «cambio» general para el resto del grupo. Esta definición sustituye a las anteriores.
CREATE OR REPLACE FUNCTION public.sl360_push_trabajo(token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  ahora bigint := (extract(epoch from now())*1000)::bigint;
  cur bigint; maxn bigint; out jsonb := '[]'::jsonb; r record;
begin
  if not sl360_push_ok(token) then raise exception 'no autorizado'; end if;

  -- 1) Recordatorios de grupo vencidos
  for r in
    select e.grupo g, e.datos->'d'->>'id' aid,
           case when e.datos->>'c' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->>'c' end c,
           left(e.datos->'d'->>'txt',120) txt
    from sl360_eventos e
    where e.datos->>'k'='aviso.crear'
      and e.datos->'d'->>'id' ~ '^[A-Za-z0-9_-]{1,64}$'
      and e.datos->'d'->>'t' ~ '^[0-9]{10,15}$'
      and (e.datos->'d'->>'t')::bigint <= ahora and (e.datos->'d'->>'t')::bigint > ahora - 6*3600*1000
      and not exists (select 1 from sl360_push_enviados x where x.id = e.datos->'d'->>'id')
      and not exists (select 1 from sl360_eventos b where b.grupo=e.grupo and b.datos->>'k'='aviso.borrar' and b.datos->'d'->>'id' = e.datos->'d'->>'id')
  loop
    insert into sl360_push_enviados(id) values (r.aid) on conflict do nothing;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', left(coalesce(r.txt,'Recordatorio') || coalesce(' · '||sl360_push_cesta(r.g,r.c),''),200),
      'url',coalesce('#cesta-'||r.c,'#cestas'),'tag','sl360-av-'||r.aid,'tipo','aviso'))
      from sl360_push_subs s where s.activo and r.g = any(s.grupos)),'[]'::jsonb);
  end loop;

  -- 2) Recordatorios «solo a mí» (por endpoint)
  for r in select * from sl360_push_prog p where not p.borrado and p.enviado is null and p.endpoint is not null and p.t <= now() and p.t > now() - interval '6 hours' loop
    update sl360_push_prog set enviado=now() where id=r.id;
    out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
      'title','⏰ ShopList360','body', left(coalesce(r.cuerpo,'Recordatorio'),200),'url',coalesce(r.url,'#cestas'),'tag','sl360-av-'||r.id,'tipo','aviso'))
      from sl360_push_subs s where s.activo and s.endpoint = r.endpoint),'[]'::jsonb);
  end loop;

  select (v->>'n')::bigint into cur from sl360_push_cfg where k='cursor';
  select coalesce(max(n),cur) into maxn from sl360_eventos;
  if maxn > cur then
    -- 3) Alguien NUEVO se ha unido a un grupo (no cuenta volver a entrar desde otro móvil con «Soy …»)
    for r in
      select e.n, e.grupo g, left(coalesce(e.datos->>'an','Alguien'),40) an, e.datos->>'a' a,
             case when e.datos->'d'->>'via' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->'d'->>'via' end via
      from sl360_eventos e
      where e.n > cur and e.n <= maxn and e.datos->>'k'='miembro.unir'
        and not exists (
          select 1 from sl360_eventos x
          where x.grupo=e.grupo and x.n<e.n and x.datos->>'k'='miembro.unir' and x.datos->>'a'=e.datos->>'a'
            and x.n > coalesce((select max(y.n) from sl360_eventos y where y.grupo=e.grupo and y.n<e.n
                and ((y.datos->>'k'='miembro.salir' and y.datos->>'a'=e.datos->>'a') or (y.datos->>'k'='miembro.quitar' and y.datos->'d'->>'quien'=e.datos->>'a'))),0))
    loop
      out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
        'title','👋 Nuevo en el grupo',
        'body', left(r.an || ' se ha unido a «' || coalesce(sl360_push_grupo(r.g),'tu grupo') || '»'
                || coalesce(' desde la cesta «' || left(sl360_push_cesta(r.g,r.via),60) || '»',''),200),
        'url', coalesce('#cesta-'||r.via,'#familia'),'tag','sl360-nuevo-'||r.n,'tipo','nuevo'))
        from sl360_push_subs s where s.activo and r.g = any(s.grupos) and s.uid is distinct from r.a),'[]'::jsonb);
    end loop;

    -- 3b) Avisos a personas concretas («Invitar → Avisar a alguien del grupo»): solo a quien se ha avisado
    for r in
      select e.n, e.grupo g, left(coalesce(e.datos->>'an','Alguien'),40) an, e.datos->>'a' a, e.datos->>'id' eid,
             case when e.datos->>'c' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->>'c' end c,
             e.datos->'d'->'para' para
      from sl360_eventos e
      where e.n > cur and e.n <= maxn and e.datos->>'k'='cesta.invitar' and jsonb_typeof(e.datos->'d'->'para')='array'
    loop
      out := out || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
        'title','📣 Aviso de ' || r.an,
        'body', left('Te avisa de la cesta «' || coalesce(left(sl360_push_cesta(r.g,r.c),60),'compartida') || '». Toca para abrirla.',200),
        'url', coalesce('#cesta-'||r.c,'#cestas'),
        'tag','sl360-inv-'||coalesce(substring(r.eid from '^[A-Za-z0-9_-]{1,64}$'),r.n::text),'tipo','invita'))
        from sl360_push_subs s
        where s.activo and r.g = any(s.grupos) and s.uid is distinct from r.a
          and s.uid in (select jsonb_array_elements_text(r.para))),'[]'::jsonb);
    end loop;

    -- 4) Resto de cambios de otras personas (uno por móvil y grupo)
    out := out || coalesce((
      with ev as (
        select e.grupo g, e.datos->>'a' a, left(e.datos->>'an',40) an,
               case when e.datos->>'c' ~ '^[A-Za-z0-9_-]{1,64}$' then e.datos->>'c' end c
        from sl360_eventos e
        where e.n > cur and e.n <= maxn
          and coalesce(e.datos->>'k','') not in ('miembro.clave','miembro.unir','aviso.crear','aviso.borrar','producto.ocultar','producto.mostrar','cesta.invitar')
      ), porsub as (
        select s.endpoint, s.p256dh, s.auth, ev.g,
               count(*) n, array_agg(distinct coalesce(ev.an,'Alguien')) quien, count(distinct ev.c) ncestas, max(ev.c) unac
        from sl360_push_subs s join ev on ev.g = any(s.grupos) and ev.a is distinct from s.uid
        where s.activo
        group by s.endpoint, s.p256dh, s.auth, ev.g
      )
      select jsonb_agg(jsonb_build_object('endpoint',endpoint,'p256dh',p256dh,'auth',auth,
        'title','ShopList360',
        'body', left(array_to_string(quien[1:3], ', ') || case when array_length(quien,1)>3 then ' y más' else '' end
                || case when array_length(quien,1)=1 then ' ha hecho ' else ' han hecho ' end
                || case when n=1 then 'un cambio' else n||' cambios' end
                || case when ncestas=1 and unac is not null and sl360_push_cesta(g,unac) is not null then ' en «'||left(sl360_push_cesta(g,unac),60)||'»' else '' end, 200),
        'url', case when ncestas=1 and unac is not null then '#cesta-'||unac else '#cestas' end,
        'tag','sl360-cambios','tipo','cambios'))
      from porsub),'[]'::jsonb);
    update sl360_push_cfg set v=jsonb_build_object('n',maxn) where k='cursor';
  end if;
  return out;
end $function$
;
