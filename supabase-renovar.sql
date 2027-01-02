-- ShopList360: al quitar a alguien, el grupo cambia de clave y la antigua deja de servir.
-- De los grupos renovados solo se guarda la huella de la clave antigua.
create table public.sl360_renovados (huella text primary key, creado timestamptz not null default now());
alter table public.sl360_renovados enable row level security;
revoke all on public.sl360_renovados from public, anon, authenticated;

create function public.sl360_es_renovado(g text) returns boolean
language sql stable security definer set search_path to '' as $$
  select exists (select 1 from public.sl360_renovados r where r.huella = encode(sha256(convert_to(g, 'UTF8')), 'hex'))
$$;
revoke all on function public.sl360_es_renovado(text) from public, anon, authenticated;

-- aviso: evento «grupo.renovado» con la clave nueva cifrada para el móvil de cada miembro que se queda.
create function public.sl360_renovar(g text, nuevo text, aviso jsonb) returns boolean
language plpgsql security definer set search_path to '' as $$
declare q text[]; 
begin
  if g is null or g !~ '^[A-Za-z0-9_-]{20,100}$' or nuevo is null or nuevo !~ '^[A-Za-z0-9_-]{24,64}$' or nuevo = g then raise exception 'grupo no valido'; end if;
  if aviso is null or jsonb_typeof(aviso) <> 'object' or octet_length(aviso::text) > 18000
     or aviso->>'k' is distinct from 'grupo.renovado' or coalesce(aviso->>'id', '') !~ '^[A-Za-z0-9_-]{1,80}$'
     or jsonb_typeof(aviso->'d'->'quitados') is distinct from 'array' or jsonb_array_length(aviso->'d'->'quitados') > 20
     or jsonb_typeof(aviso->'d'->'cajas') is distinct from 'array'
     or position(nuevo in aviso::text) > 0 then raise exception 'datos no validos'; end if;
  if not public.lim360_tope('sl:renovar:' || public.lim360_conexion(), 20, 86400) then raise exception 'demasiados cambios hoy, prueba manana'; end if;
  perform pg_advisory_xact_lock(hashtextextended(g, 360));
  if public.sl360_es_renovado(g) then raise exception 'grupo renovado'; end if;
  if public.sl360_es_renovado(nuevo) or exists (select 1 from public.sl360_eventos e where e.grupo = nuevo) then raise exception 'grupo no valido'; end if;
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g) then raise exception 'grupo no encontrado'; end if;
  q := array(select jsonb_array_elements_text(aviso->'d'->'quitados'));
  if exists (select 1 from unnest(q) x where not exists (select 1 from public.sl360_eventos e
      where e.grupo = g and e.datos->>'k' = 'miembro.quitar' and e.datos->'d'->>'quien' = x)) then raise exception 'miembro no quitado'; end if;
  update public.sl360_eventos e set grupo = nuevo where e.grupo = g;
  update public.sl360_fotos f set grupo = nuevo where f.grupo = g;
  update public.sl360_voz v set grupo = nuevo, activo = v.activo and not (v.uid = any(q)) where v.grupo = g;
  update public.sl360_ver v set grupo = nuevo, activo = false where v.grupo = g;
  update public.sl360_ia_uso u set g = nuevo where u.g = sl360_renovar.g;
  update public.sl360_web_uso u set g = nuevo where u.g = sl360_renovar.g;
  update public.sl360_push_subs s set grupos = case when s.uid = any(q) then array_remove(s.grupos, sl360_renovar.g) else array_replace(s.grupos, sl360_renovar.g, nuevo) end
   where sl360_renovar.g = any(s.grupos);
  insert into public.sl360_renovados (huella) values (encode(sha256(convert_to(g, 'UTF8')), 'hex'));
  insert into public.sl360_eventos (id, grupo, datos) values (aviso->>'id', g, aviso);
  return true;
end $$;
revoke all on function public.sl360_renovar(text, text, jsonb) from public;
grant execute on function public.sl360_renovar(text, text, jsonb) to anon, authenticated;

create or replace function public.sl360_push(g text, filas jsonb) returns integer
language plpgsql security definer set search_path to 'public' as $function$
declare k integer; n_filas integer; c text; tam bigint;
begin
  if g is null or length(g) < 20 or length(g) > 100 or g !~ '^[A-Za-z0-9_-]+$' then raise exception 'grupo no valido'; end if;
  if filas is null or jsonb_typeof(filas) <> 'array' then raise exception 'datos no validos'; end if;
  n_filas := jsonb_array_length(filas);
  if n_filas = 0 then return 0; end if;
  if n_filas > 200 then raise exception 'demasiadas filas (max 200 por envio)'; end if;
  perform pg_advisory_xact_lock_shared(hashtextextended(g, 360));   -- espera si el grupo está cambiando de clave
  if public.sl360_es_renovado(g) then raise exception 'grupo renovado'; end if;
  tam := pg_total_relation_size('public.sl360_eventos');
  if tam > 300*1024*1024 then raise exception 'servidor lleno'; end if;
  c := public.lim360_conexion();
  if not exists (select 1 from sl360_eventos where grupo = g) then
    -- los grupos nuevos dejan siempre sitio libre a los que ya existen
    if tam > 200*1024*1024 then raise exception 'servidor lleno'; end if;
    if not public.lim360_tope('sl:grupo:' || c, 40, 86400) then raise exception 'demasiados grupos nuevos hoy, prueba manana'; end if;
  end if;
  if not public.lim360_tope('sl:filas:' || c, 1500, 600, n_filas)
     or not public.lim360_tope('sl:bytes:' || c, 10000000, 86400, octet_length(filas::text)) then
    raise exception 'demasiados cambios desde esta conexion, prueba mas tarde';
  end if;
  if (select count(*) from sl360_eventos where recibido > now() - interval '10 minutes') > 30000 then raise exception 'demasiados cambios, prueba en unos minutos'; end if;
  if (select count(*) from sl360_eventos where grupo = g and recibido > now() - interval '10 minutes') > 600 then raise exception 'demasiados cambios en este grupo, prueba en unos minutos'; end if;
  insert into sl360_eventos (id, grupo, datos)
  select f->>'id', g, f->'datos'
  from jsonb_array_elements(filas) f
  where f->>'id' ~ '^[A-Za-z0-9_-]{1,80}$'
    and jsonb_typeof(f->'datos') = 'object'
    and f->'datos'->>'k' is distinct from 'grupo.renovado'
    and octet_length((f->'datos')::text) <= 8000
  on conflict (id) do nothing;
  get diagnostics k = row_count;
  return k;
end $function$;

-- Los avisos ignoran los grupos que ya han cambiado de clave.
create or replace function public.sl360_push_alta(sub jsonb, uid text, grupos text[]) returns boolean
language plpgsql security definer set search_path to 'public' as $function$
declare ep text := sub->>'endpoint'; host text; gs text[];
begin
  if ep is null or length(ep) > 1000 or ep !~ '^https://[A-Za-z0-9.-]+/' then raise exception 'suscripcion no valida'; end if;
  host := lower(substring(ep from '^https://([A-Za-z0-9.-]+)/'));
  if not (host = 'fcm.googleapis.com' or host = 'updates.push.services.mozilla.com' or host like '%.push.services.mozilla.com'
          or host = 'web.push.apple.com' or host like '%.push.apple.com' or host like '%.notify.windows.com') then
    raise exception 'servicio de avisos no permitido';
  end if;
  if (sub->'keys'->>'p256dh') !~ '^[A-Za-z0-9_-]{80,100}$' or (sub->'keys'->>'auth') !~ '^[A-Za-z0-9_-]{16,30}$' then raise exception 'claves no validas'; end if;
  select coalesce(array_agg(x),'{}') into gs from unnest(coalesce(grupos,'{}')) x where x ~ '^[A-Za-z0-9_-]{20,100}$' and not public.sl360_es_renovado(x);
  if coalesce(array_length(gs,1),0) > 50 then raise exception 'demasiados grupos'; end if;
  insert into sl360_push_subs(endpoint,p256dh,auth,uid,grupos,visto,activo)
  values(ep, sub->'keys'->>'p256dh', sub->'keys'->>'auth', left(uid,64), gs, now(), true)
  on conflict (endpoint) do update set p256dh=excluded.p256dh, auth=excluded.auth, uid=excluded.uid, grupos=excluded.grupos, visto=now(), activo=true;
  return true;
end $function$;

-- Fotos de tickets: 30 MB al día por conexión; el tope general sube para que uno solo no lo agote.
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
  perform pg_advisory_xact_lock_shared(hashtextextended(g, 360));   -- espera si el grupo está cambiando de clave
  if not exists (select 1 from public.sl360_eventos e where e.grupo = g and e.datos->>'k' = 'cesta.crear' and e.datos->>'c' = cesta) then
    raise exception 'cesta no encontrada'; end if;
  if (select count(*) from public.sl360_fotos f where f.grupo = g and f.cesta = cesta) >= 100 then raise exception 'maximo 100 fotos por viaje'; end if;
  if (select coalesce(sum(f.tam),0) from public.sl360_fotos f where f.grupo = g) + t > 25*1024*1024 then raise exception 'el grupo ha llegado al limite de fotos'; end if;
  if pg_total_relation_size('public.sl360_fotos') > 150*1024*1024 then raise exception 'servidor lleno de fotos'; end if;
  if not public.lim360_tope('sl:foto:' || public.lim360_conexion(), 30000000, 86400, t) then raise exception 'limite de fotos de hoy desde esta conexion'; end if;
  if (select count(*) from public.sl360_fotos f where f.creado > now() - interval '10 minutes') > 2000 then raise exception 'prueba en unos minutos'; end if;
  insert into public.sl360_fotos as f (id, grupo, cesta, item, img, tam) values (id, g, cesta, item, img, t)
  on conflict on constraint sl360_fotos_pkey do nothing;
  return true;
end $$;
