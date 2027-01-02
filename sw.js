// ShopList360 service worker. Sube VERSION cada vez que cambies index.html.
const VERSION='v57'; // debe coincidir con APP_VERSION de index.html
const CACHE='shoplist360-'+VERSION;
const CORE=['./','index.html','aviso360.js','saludo360.js','saludo360.css','platos.js','saludos.js','jspdf.js?v=53','privacidad360.js','colores360.js','novedades.json','manifest.webmanifest','icon-192.png','icon-512.png','maskable-192.png','maskable-512.png','apple-touch-icon.png'];
// Guarda cada archivo por separado: si falta alguno en el servidor, el resto se guarda igual y la app se puede instalar
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>Promise.all(CORE.map(u=>c.add(u).catch(()=>null)))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith('shoplist360-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET')return;
  const u=new URL(r.url);
  // Fuentes de Google: se guardan la primera vez y luego se sirven sin conexión
  if(u.hostname==='fonts.googleapis.com'||u.hostname==='fonts.gstatic.com'){
    e.respondWith(caches.open(CACHE).then(async c=>{const hit=await c.match(r);const net=fetch(r).then(res=>{if(res.ok||res.type==='opaque')c.put(r,res.clone());return res}).catch(()=>hit);return hit||net}));return}
  if(u.origin!==location.origin)return; // Supabase y otros: siempre a la red
  if(r.mode==='navigate'){
    e.respondWith(fetch(r).then(res=>{caches.open(CACHE).then(c=>c.put('index.html',res.clone()));return res}).catch(()=>caches.match('index.html')));return}
  e.respondWith(caches.match(r).then(hit=>hit||fetch(r).then(res=>{if(res.ok){const cp=res.clone();caches.open(CACHE).then(c=>c.put(r,cp))}return res})));
});

// Al tocar un aviso: abre la app (o la trae al frente si ya está abierta)
// Solo se abren direcciones de la propia app (nunca una web externa que venga en un aviso)
const urlSegura=u=>{try{const x=new URL(u||'./',self.location.href);return x.origin===self.location.origin?x.href:'./'}catch(err){return './'}};
// v36: cada ventana de la app dice si es la app instalada o una pestaña del navegador.
// Al tocar un aviso se usa la app instalada; nunca se trae al frente una pestaña vieja del navegador
// (en el móvil esa pestaña solo enseña «Instala la app»).
const MODO='sl360-modo',modoKey=id=>'/__modo/'+encodeURIComponent(id);
self.addEventListener('message',e=>{const d=e.data||{};if(d.t!=='modo'||!e.source||!e.source.id)return;
  e.waitUntil(caches.open(MODO).then(async c=>{await c.put(modoKey(e.source.id),new Response(d.sa?'1':'0'));
    // limpia las ventanas que ya no existen
    const vivas=new Set((await self.clients.matchAll({type:'window',includeUncontrolled:true})).map(x=>modoKey(x.id)));
    for(const k of await c.keys()){const p=new URL(k.url).pathname;if(!vivas.has(p))await c.delete(k)}}))});
async function modoDe(id){try{const c=await caches.open(MODO);const r=await c.match(modoKey(id));return r?await r.text():''}catch(err){return ''}}
self.addEventListener('notificationclick',e=>{e.notification.close();const url=urlSegura(e.notification.data&&e.notification.data.url);
  e.waitUntil((async()=>{const cs=await self.clients.matchAll({type:'window',includeUncontrolled:true});
    let app=null;for(const c of cs){if(await modoDe(c.id)==='1'){app=c;break}}
    // v38: primero se trae la app al frente y después se le dice a qué cesta ir (sin recargarla).
    // Si algo falla, se abre la app de nuevo: tocar el aviso siempre abre algo.
    if(app){try{const w=await app.focus();const h=new URL(url).hash;
        if(w){w.postMessage({t:'ir',h});return w}}catch(err){}}
    // Sin la app abierta: se abre de nuevo (Android la abre en la app instalada). Las pestañas del navegador se dejan como están.
    try{const w=await self.clients.openWindow(url);if(w)return w}catch(err){}
    for(const c of cs){try{return await c.focus()}catch(err){}}})())});

// Avisos que llegan del servidor (v18): recordatorios y cambios, aunque la app esté cerrada
self.addEventListener('push',e=>{let d={};try{d=e.data?e.data.json():{}}catch(x){d={body:e.data&&e.data.text()}}
  const hash=/^#[A-Za-z0-9_=-]{1,80}$/.test(d.url||'')?d.url:'#cestas';const title=String(d.title||'ShopList360').slice(0,60),url=location.pathname.replace(/sw\.js$/,'')+hash;d.body=String(d.body||'').slice(0,300);
  e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>{
    const vis=cs.find(c=>c.visibilityState==='visible'&&c.focused);
    // Con la app delante, los cambios ya se ven dentro: solo se avisa a la app. Los recordatorios suenan siempre.
    if(vis&&d.tipo!=='aviso'){vis.postMessage({t:'push',d});return}
    return self.registration.showNotification(title,{body:d.body||'',tag:d.tag||'sl360',renotify:true,requireInteraction:d.tipo==='aviso',icon:'icon-192.png',badge:'icon-192.png',vibrate:d.tipo==='aviso'?[200,100,200]:undefined,data:{url}})}))});
self.addEventListener('pushsubscriptionchange',e=>{e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>cs.forEach(c=>c.postMessage({t:'resub'}))))});
