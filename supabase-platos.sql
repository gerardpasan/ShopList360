-- ShopList360 · Plato típico del mes en los recordatorios de temporada (según la zona que cada persona elige en Recetas)
alter table public.sl360_push_subs add column if not exists zona text not null default '';
alter table public.sl360_temporada add column if not exists plato boolean not null default false;

create table if not exists public.sl360_platos(
  slug text not null check (slug ~ '^[a-z0-9-]{2,60}$'), nombre text not null check (length(nombre) between 2 and 60),
  desde text not null check (desde ~ '^\d\d-\d\d$'), hasta text not null check (hasta ~ '^\d\d-\d\d$'),
  zona text not null default '' check (zona ~ '^[a-z]{0,3}$'), emoji text not null default '🍽️',
  primary key (slug, desde, zona));
alter table public.sl360_platos enable row level security;
revoke all on public.sl360_platos from anon, authenticated;
insert into public.sl360_platos(slug,nombre,desde,hasta,zona,emoji) values
('roscon-de-reyes','Roscón de Reyes','01-01','01-06','','👑'),
('cocido-madrileno','Cocido madrileño','11-15','02-28','','🍲'),
('lentejas','Lentejas','10-15','03-15','','🥣'),
('crema-de-verduras','Crema de verduras','10-15','03-31','','🥕'),
('torrijas','Torrijas','03-10','04-25','','🍞'),
('potaje-de-vigilia','Potaje de vigilia','03-01','04-20','','🥘'),
('pisto','Pisto','05-01','09-30','','🍅'),
('ensalada-mixta','Ensalada mixta','05-01','09-15','','🥗'),
('gazpacho','Gazpacho','06-01','09-15','','🍅'),
('ensaladilla-rusa','Ensaladilla rusa','06-01','09-15','','🥗'),
('paella-valenciana','Paella valenciana','06-01','09-30','','🥘'),
('tortilla-de-patatas','Tortilla de patatas','01-01','12-31','','🍳'),
('crema-de-calabaza','Crema de calabaza','10-01','12-15','','🎃'),
('risotto-de-setas','Risotto de setas','10-01','11-30','','🍄'),
('castanas-asadas','Castañas asadas','10-15','11-30','','🌰'),
('cordero-asado','Cordero asado','12-15','12-31','','🍖'),
('polvorones-caseros','Polvorones caseros','12-01','12-24','','🍪'),
('arroz-con-leche','Arroz con leche','01-01','12-31','','🍮'),
('salmorejo','Salmorejo','05-01','09-30','and','🍅'),
('pescaito-frito','Pescaíto frito','06-01','09-15','and','🐟'),
('pestinos','Pestiños','12-01','12-31','and','🍯'),
('pestinos','Pestiños','03-10','04-20','and','🍯'),
('berza','Berza','11-01','02-28','and','🍲'),
('ternasco-asado','Ternasco asado','12-01','12-31','ara','🍖'),
('migas-aragonesas','Migas aragonesas','11-01','03-15','ara','🍳'),
('crespillos','Crespillos','03-01','04-20','ara','🌿'),
('fabada-asturiana','Fabada asturiana','11-01','03-15','ast','🫘'),
('cachopo','Cachopo','01-01','12-31','ast','🥩'),
('frixuelos','Frixuelos','02-01','03-10','ast','🥞'),
('cocido-montanes','Cocido montañés','11-01','03-15','ast','🍲'),
('sopes-mallorquines','Sopes mallorquines','10-15','03-15','bal','🥣'),
('frit-mallorqui','Frit mallorquí','11-01','01-31','bal','🍳'),
('bunyols-de-vent','Bunyols de vent','10-20','11-01','bal','🍩'),
('panades','Panades','03-10','04-25','bal','🥟'),
('tumbet','Tumbet','06-01','09-30','bal','🍆'),
('coca-de-trempo','Coca de trempó','06-01','09-15','bal','🥧'),
('ensaimada','Ensaïmada','12-15','01-06','bal','🥐'),
('papas-arrugadas-con-mojo','Papas arrugadas con mojo','01-01','12-31','can','🥔'),
('puchero-canario','Puchero canario','11-01','03-15','can','🍲'),
('sancocho-canario','Sancocho canario','03-10','04-20','can','🐟'),
('truchas-de-batata','Truchas de batata','12-01','12-31','can','🥟'),
('lechazo-asado','Lechazo asado','12-01','12-31','cyl','🍖'),
('sopa-castellana','Sopa castellana','11-01','03-15','cyl','🥣'),
('hornazo','Hornazo','04-01','04-30','cyl','🥧'),
('gachas-manchegas','Gachas manchegas','11-01','02-28','clm','🥣'),
('pisto-manchego','Pisto manchego','06-01','09-30','clm','🍅'),
('migas-de-pastor','Migas de pastor','11-01','03-15','clm','🍳'),
('escudella-i-carn-d-olla','Escudella i carn d''olla','12-01','02-28','cat','🍲'),
('calcots-con-salsa-romesco','Calçots con salsa romesco','01-10','03-31','cat','🧅'),
('crema-catalana','Crema catalana','03-10','03-19','cat','🍮'),
('coca-de-sant-joan','Coca de Sant Joan','06-15','06-24','cat','🥧'),
('panellets','Panellets','10-20','11-01','cat','🌰'),
('pa-amb-tomaquet','Pa amb tomàquet','05-01','09-30','cat','🍅'),
('canelones-de-sant-esteve','Canelones de Sant Esteve','12-20','12-26','cat','🍝'),
('bunuelos-de-calabaza','Buñuelos de calabaza','03-01','03-19','val','🍩'),
('arroz-al-horno','Arroz al horno','10-15','03-31','val','🥘'),
('horchata-con-fartons','Horchata con fartons','06-01','09-15','val','🥛'),
('mona-de-pascua','Mona de Pascua','03-20','04-25','val','🥚'),
('arroz-a-banda','Arroz a banda','05-01','09-30','val','🥘'),
('migas-extremenas','Migas extremeñas','11-01','03-15','ext','🍳'),
('caldereta-de-cordero','Caldereta de cordero','11-01','03-15','ext','🍲'),
('gazpacho-extremeno','Gazpacho extremeño','06-01','09-15','ext','🍅'),
('pulpo-a-la-gallega','Pulpo a la gallega','01-01','12-31','gal','🐙'),
('caldo-gallego','Caldo gallego','10-15','03-31','gal','🥣'),
('lacon-con-grelos','Lacón con grelos','01-15','03-05','gal','🍖'),
('filloas','Filloas','02-01','03-05','gal','🥞'),
('empanada-gallega','Empanada gallega','06-01','09-15','gal','🥧'),
('bocadillo-de-calamares','Bocadillo de calamares','01-01','12-31','mad','🥖'),
('rosquillas-de-san-isidro','Rosquillas de San Isidro','05-05','05-15','mad','🍩'),
('callos-a-la-madrilena','Callos a la madrileña','11-01','02-28','mad','🍲'),
('zarangollo','Zarangollo','05-01','09-30','mur','🍳'),
('pastel-de-carne-murciano','Pastel de carne murciano','01-01','12-31','mur','🥧'),
('paparajotes','Paparajotes','03-15','06-15','mur','🍋'),
('menestra-de-verduras','Menestra de verduras','03-15','06-15','nav','🥦'),
('patatas-a-la-riojana','Patatas a la riojana','10-15','03-15','nav','🥔'),
('pimientos-del-piquillo-rellenos','Pimientos del piquillo rellenos','09-01','11-30','nav','🌶️'),
('marmitako','Marmitako','06-01','09-30','vas','🐟'),
('bacalao-al-pil-pil','Bacalao al pil-pil','03-01','04-20','vas','🐟'),
('talo-con-chistorra','Talo con chistorra','12-15','12-21','vas','🌭'),
('porrusalda','Porrusalda','10-15','03-15','vas','🥣')
on conflict do nothing;

insert into public.sl360_temporada(id,dia,titulo,cuerpo,url,plato) values
('plato-01','01-15','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-02','02-12','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-03','03-12','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-04','04-14','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-05','05-12','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-06','06-04','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-07','07-10','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-08','08-08','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-09','09-12','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-10','10-08','Plato del mes','Plato típico de temporada','#recetas',true),
('plato-11','11-12','Plato del mes','Plato típico de temporada','#recetas',true)
on conflict (id) do nothing;

-- La app manda también la zona elegida en Recetas (solo la zona, nunca la ubicación)
drop function if exists public.sl360_push_temp(text, boolean);
create or replace function public.sl360_push_temp(ep text, on_ boolean, zona_ text default '')
returns boolean language sql security definer set search_path = '' as $$
  update public.sl360_push_subs s set temporada = coalesce(on_, false), usado = now(),
    zona = case when coalesce(zona_,'') ~ '^[a-z]{0,3}$' then coalesce(zona_,'') else '' end
  where s.endpoint = ep and s.activo and length(ep) <= 1000
  returning true
$$;
revoke all on function public.sl360_push_temp(text, boolean, text) from public;
grant execute on function public.sl360_push_temp(text, boolean, text) to anon, authenticated;

-- Plato de hoy para una zona: primero los de la zona, y cada año uno distinto
create or replace function public.sl360_plato_hoy(z text)
returns table(slug text, nombre text, emoji text, de_zona boolean)
language sql stable security definer set search_path = '' as $$
  with h as (select to_char(now() at time zone 'Europe/Madrid','MM-DD') md, extract(year from now())::text y)
  select p.slug, p.nombre, p.emoji, p.zona <> '' from public.sl360_platos p, h
  where (p.zona = '' or p.zona = coalesce(z,''))
    and case when p.desde <= p.hasta then h.md between p.desde and p.hasta else h.md >= p.desde or h.md <= p.hasta end
  order by (p.zona = '') , md5(p.slug || h.y) limit 1
$$;
revoke all on function public.sl360_plato_hoy(text) from public, anon, authenticated;

do $do$
declare f text := pg_get_functiondef('public.sl360_push_trabajo(text)'::regprocedure);
  viejo text := $v$      select out || coalesce(jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
        'title',r.titulo,'body',r.cuerpo,'url',r.url,'tag','sl360-temp','tipo','temporada')),'[]'::jsonb)
      into out from el join sl360_push_subs s on s.endpoint = el.endpoint;$v$;
  nuevo text := $n$      select out || coalesce(jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
        'title', case when r.plato and d.nombre is not null then left(d.emoji || ' Lo típico estos días: ' || d.nombre, 60) else r.titulo end,
        'body', case when r.plato and d.nombre is not null then 'Te preparamos la lista de la compra con sus ingredientes. Toca para ver la receta.' else r.cuerpo end,
        'url', case when r.plato and d.nombre is not null then '#plato=' || d.slug else r.url end,
        'tag','sl360-temp','tipo','temporada')),'[]'::jsonb)
      into out from el join sl360_push_subs s on s.endpoint = el.endpoint
      left join lateral (select * from sl360_plato_hoy(s.zona)) d on r.plato;$n$;
begin
  if position('sl360_plato_hoy' in f) > 0 then return; end if;
  if (length(f) - length(replace(f, viejo, ''))) / length(viejo) <> 1 then raise exception 'no encuentro el envío de temporada'; end if;
  f := replace(f, viejo, nuevo);
  f := replace(f, 'for r in select t.id, t.titulo, t.cuerpo, t.url from sl360_temporada t', 'for r in select t.id, t.titulo, t.cuerpo, t.url, t.plato from sl360_temporada t');
  execute f;
end $do$;
