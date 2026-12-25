// ShopList360 · v40-v42 · Añadir productos con Siri (Apple Watch, iPhone, CarPlay, HomePod).
// v42: también cestas privadas. Lo dictado se cifra para el móvil de su dueño (ECDH P-256 + AES-GCM, como las
// invitaciones de la app) y espera en un buzón hasta que la app lo recoge y lo borra. El servidor no puede leerlo.
// El atajo de Siri envía {"codigo": "...", "texto": "leche, dos docenas de huevos y tomates"}.
// El código es de una persona en un grupo y solo sirve para añadir productos (ver supabase-voz.sql). Se responde en texto para que Siri lo lea.
// Sin guardar la IP. Límites en la base de datos (por código, por grupo y en total).
// @ts-nocheck
const SB_URL = Deno.env.get("SUPABASE_URL")!;
const KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const norm = (s) => String(s || "").trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
// --- mismo separador que el dictado de la app (index.html, parseVoz) ---
const NUMS={un:1,uno:1,una:1,dos:2,tres:3,cuatro:4,cinco:5,seis:6,siete:7,ocho:8,nueve:9,diez:10,once:11,doce:12,trece:13,catorce:14,quince:15,dieciseis:16,diecisiete:17,dieciocho:18,diecinueve:19,veinte:20,veinticinco:25,treinta:30,cuarenta:40,cincuenta:50,cien:100,doscientos:200,trescientos:300,cuatrocientos:400,quinientos:500,setecientos:700,mil:1000};
const UNI={kilo:'kg',kilos:'kg',kg:'kg',kilogramo:'kg',kilogramos:'kg',gramo:'g',gramos:'g',g:'g',litro:'l',litros:'l',l:'l',docena:'docena',docenas:'docenas',paquete:'paquete',paquetes:'paquetes',botella:'botella',botellas:'botellas',lata:'lata',latas:'latas',bolsa:'bolsa',bolsas:'bolsas',caja:'caja',cajas:'cajas',bote:'bote',botes:'botes',barra:'barra',barras:'barras',pack:'pack',packs:'packs',sobre:'sobre',sobres:'sobres',tarrina:'tarrina',tarrinas:'tarrinas',rollo:'rollo',rollos:'rollos',brik:'brik',briks:'briks',bandeja:'bandeja',bandejas:'bandejas',unidad:'',unidades:''};
const RELL=/^(y |e |tambien |ademas |luego |despues |pues |vale |venga |bueno |oye |ah |eh |entonces )+/;
const VVERB=/^((anade|anadir|apunta|apuntar|pon|poner|mete|meter|compra|comprar|necesito|necesitamos|hace falta|hacen falta|falta|faltan|hay que comprar|tenemos que comprar|quiero|queremos|y)\s+)+/;
function parseVoz(txt){
 let raw=String(txt||'').replace(/\s+/g,' ').trim();if(!raw)return[];
 raw=raw.replace(/(\d),(\d)/g,'$1§$2'); // coma decimal
 raw=raw.replace(/\b(veinte|treinta|cuarenta|cincuenta|sesenta|setenta|ochenta|noventa)\s+y\s+(uno|una|un|dos|tres|cuatro|cinco|seis|siete|ocho|nueve)\b/gi,(m,a,b)=>String({veinte:20,treinta:30,cuarenta:40,cincuenta:50,sesenta:60,setenta:70,ochenta:80,noventa:90}[norm(a)]+NUMS[norm(b)]));
 // trocear por comas, puntos y conectores
 const partes=raw.replace(/[.;]+/g,',').split(/,|\s+(?:y|e|tambi[eé]n|adem[aá]s|luego|despu[eé]s|m[aá]s)\s+/i).map(x=>x.replace(/§/g,',').trim()).filter(Boolean);
 const out=[];
 for(let p of partes){
  let n=norm(p).replace(RELL,'').replace(VVERB,'').trim();let orig=p.trim();
  if(!n)continue;
  const w=n.split(' ');let i=0,cant='';
  // cantidad
  let q=null;
  if(w[i]==='un'&&w[i+1]==='par'&&w[i+2]==='de'){q=2;i+=3}
  else if(w[i]==='media'&&w[i+1]==='docena'){q=6;i+=2;if(w[i]==='de')i++}
  else if((w[i]==='medio'||w[i]==='media')&&UNI[w[i+1]]!==undefined){cant='½ '+UNI[w[i+1]];i+=2;if(w[i]==='de')i++}
  else if(/^\d+([.,]\d+)?$/.test(w[i]||'')){q=w[i].replace('.',',');i++}
  else if(NUMS[w[i]]!==undefined){q=NUMS[w[i]];i++;if(w[i]==='y'&&NUMS[w[i+1]]){q+=NUMS[w[i+1]];i+=2}}
  if(q!==null&&!cant){const u=UNI[w[i]];
   if(u!==undefined){i++;if(w[i]==='de')i++;
    if(u==='docena'||u==='docenas')cant=+q===1?'1 docena':q+' docenas';
    else if(['kg','g','l'].includes(u))cant=q+' '+u;
    else cant=u?q+' '+(+q===1?u.replace(/s$/,''):(u.endsWith('s')?u:u+'s')):String(q)}
   else{if(w[i]==='de')i++;cant=(w[i-1]&&(w[i-1]==='un'||w[i-1]==='una'||w[i-1]==='uno'))&&+q===1?'':String(q)}}
  // nombre: mismas palabras del original (con tildes) a partir de la posición i
  const ow=orig.replace(/^[\s¿¡]+/,'').split(' ');const skip=n.split(' ').length;const offset=ow.length-skip;
  let nombre=ow.slice(Math.max(0,offset)+i).join(' ').replace(/[¿?¡!]/g,'').trim();
  if(!nombre)continue;
  nombre=nombre.charAt(0).toUpperCase()+nombre.slice(1);
  out.push({nombre,cant})}
 return out}

// --- cifrar para un móvil: igual que seal() de la app (index.html) ---
const EC = { name: "ECDH", namedCurve: "P-256" };
const b64 = (u) => btoa(String.fromCharCode(...new Uint8Array(u)));
async function seal(obj, pub) {
  const eph = await crypto.subtle.generateKey(EC, true, ["deriveKey"]);
  const e = await crypto.subtle.exportKey("jwk", eph.publicKey);
  const epk = { kty: e.kty, crv: e.crv, x: e.x, y: e.y };
  const pk = await crypto.subtle.importKey("jwk", { kty: "EC", crv: "P-256", x: pub.x, y: pub.y }, EC, false, []);
  const k = await crypto.subtle.deriveKey({ name: "ECDH", public: pk }, eph.privateKey, { name: "AES-GCM", length: 256 }, false, ["encrypt"]);
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const ct = await crypto.subtle.encrypt({ name: "AES-GCM", iv }, k, new TextEncoder().encode(JSON.stringify(obj)));
  return { epk, cajas: [{ kid: String(pub.x).slice(0, 16), iv: b64(iv), ct: b64(ct) }] };
}

const TXT = { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" };
const r = (t, status = 200) => new Response(t, { status, headers: TXT });
const ERR = {
  codigo: "Este atajo ya no vale: el código se ha anulado o no existe. En ShopList360, abre una cesta → ⋯ → Añadir con Siri, crea un código nuevo y vuelve a añadir el atajo.",
  cesta: "No hay ninguna cesta abierta donde añadir. En ShopList360, abre una cesta → ⋯ → Añadir con Siri y elige a qué cesta van los productos.",
  fuera: "Ya no estás en el grupo de esta cesta, así que el atajo ya no vale.",
  cupo: "Hoy ya se han añadido muchos productos con este atajo. Mañana vuelve a funcionar; mientras, usa la app.",
  ritmo: "Hay muchos cambios ahora mismo. Prueba en unos minutos.",
  lleno: "El servidor está lleno. Usa la app.",
  muchos: "Son demasiados productos de una vez (máximo 20). Dilo en dos veces.",
  buzon: "Tienes muchos productos de Siri sin recoger. Abre ShopList360 con conexión para que se añadan a tu lista.",
  vacio: "No he entendido ningún producto. Prueba otra vez, por ejemplo: «leche, pan y dos docenas de huevos».",
};

Deno.serve(async (req) => {
  if (req.method !== "POST") return r("Usa este enlace desde el atajo de Siri de ShopList360.", 405);
  let body;
  try {
    const t = await req.text();
    if (t.length > 4000) return r("Demasiado texto.", 413);
    body = JSON.parse(t);
  } catch { return r("Petición no válida.", 400); }
  const codigo = String(body?.codigo ?? "").trim();
  const texto = String(body?.texto ?? body?.Texto ?? "").slice(0, 600);
  if (!/^[A-Za-z0-9_-]{22,64}$/.test(codigo)) return r(ERR.codigo, 200);
  const items = parseVoz(texto).slice(0, 21).map((x) => ({ nombre: String(x.nombre).slice(0, 60), cant: String(x.cant || "").slice(0, 20) }));
  if (!items.length) return r(ERR.vacio, 200);
  if (items.length > 20) return r(ERR.muchos, 200);
  try {
    const h = { apikey: KEY, "Content-Type": "application/json" };
    if (KEY.startsWith("eyJ")) h.Authorization = "Bearer " + KEY;
    const rpc = (f, b) => fetch(`${SB_URL}/rest/v1/rpc/${f}`, { method: "POST", headers: h, body: JSON.stringify(b) });
    // ¿código de cestas privadas? → cifrar y dejar en el buzón
    const rp = await rpc("sl360_voz_priv_pub", { codigo });
    const pub = rp.ok ? await rp.json() : null;
    if (pub && pub.x && pub.y) {
      const blob = await seal({ items: items, t: Date.now() }, pub);
      const rb = await rpc("sl360_voz_buzon_add", { codigo, blob, n: items.length });
      if (!rb.ok) return r("Ahora no se puede añadir. Prueba en un rato.", 200);
      const ob = await rb.json();
      if (ob?.error) return r(ERR[ob.error] || "Ahora no se puede añadir. Prueba en un rato.", 200);
      return r(`Apuntado para tu lista privada: ${items.map((x) => x.nombre + (x.cant ? " (" + x.cant + ")" : "")).join(", ")}. Se añade al abrir ShopList360.`, 200);
    }
    const res = await fetch(`${SB_URL}/rest/v1/rpc/sl360_voz_add`, { method: "POST", headers: h, body: JSON.stringify({ codigo, items }) });
    if (!res.ok) return r("Ahora no se puede añadir. Prueba en un rato.", 200);
    const o = await res.json();
    if (o?.error) return r(ERR[o.error] || "Ahora no se puede añadir. Prueba en un rato.", 200);
    const hechos = (o.hechos || []).join(", ");
    return r(`Añadido a «${o.cesta}»: ${hechos}.`, 200);
  } catch { return r("Ahora no se puede añadir. Prueba en un rato.", 200); }
});
