// ShopList360 service worker. Sube VERSION cada vez que cambies index.html.
const VERSION='v21'; // debe coincidir con APP_VERSION de index.html
const CACHE='shoplist360-'+VERSION;
const CORE=['./','index.html','manifest.webmanifest','icon-192.png','icon-512.png','maskable-192.png','maskable-512.png','apple-touch-icon.png'];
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
self.addEventListener('notificationclick',e=>{e.notification.close();const url=urlSegura(e.notification.data&&e.notification.data.url);
  e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>{for(const c of cs){if('focus' in c){c.navigate&&c.navigate(url).catch(()=>{});return c.focus()}}return self.clients.openWindow(url)}))});

// Avisos que llegan del servidor (v18): recordatorios y cambios, aunque la app esté cerrada
self.addEventListener('push',e=>{let d={};try{d=e.data?e.data.json():{}}catch(x){d={body:e.data&&e.data.text()}}
  const hash=/^#[A-Za-z0-9_=-]{1,80}$/.test(d.url||'')?d.url:'#cestas';const title=String(d.title||'ShopList360').slice(0,60),url=location.pathname.replace(/sw\.js$/,'')+hash;d.body=String(d.body||'').slice(0,300);
  e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>{
    const vis=cs.find(c=>c.visibilityState==='visible'&&c.focused);
    // Con la app delante, los cambios ya se ven dentro: solo se avisa a la app. Los recordatorios suenan siempre.
    if(vis&&d.tipo==='cambios'){vis.postMessage({t:'push',d});return}
    return self.registration.showNotification(title,{body:d.body||'',tag:d.tag||'sl360',renotify:true,requireInteraction:d.tipo==='aviso',icon:'icon-192.png',badge:'icon-192.png',vibrate:d.tipo==='aviso'?[200,100,200]:undefined,data:{url}})}))});
self.addEventListener('pushsubscriptionchange',e=>{e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>cs.forEach(c=>c.postMessage({t:'resub'}))))});
