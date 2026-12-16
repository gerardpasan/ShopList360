// ShopList360 · Recetas (v27): lee los ingredientes de una receta publicada en Internet.
// La app manda el enlace; esta función descarga la página y busca la ficha de receta que las webs
// publican para los buscadores (schema.org «Recipe», en JSON-LD o microdatos). Gratis: no usa IA ni APIs de pago.
// Seguridad: solo https público (sin IPs, sin redes internas, se revisa cada redirección y la IP de destino),
// 2,5 MB y 10 s como máximo, solo grupos que existen en ShopList360 y cupo diario por grupo y total.

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "apikey, authorization, content-type, x-client-info",
  "Access-Control-Max-Age": "86400",
};
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { ...CORS, "Content-Type": "application/json; charset=utf-8" } });

async function cupo(g: string): Promise<string> {
  const h: Record<string, string> = { apikey: KEY, "Content-Type": "application/json" };
  if (KEY.startsWith("eyJ")) h.Authorization = "Bearer " + KEY;
  const r = await fetch(`${SB_URL}/rest/v1/rpc/sl360_web_cupo`, { method: "POST", headers: h, body: JSON.stringify({ p_g: g }) });
  if (!r.ok) throw new Error("cupo " + r.status);
  return await r.json();
}

// ---------- direcciones permitidas
const ipPrivada = (ip: string) => {
  const v = ip.toLowerCase();
  if (v.includes(":")) return v === "::1" || v === "::" || /^(fc|fd|fe8|fe9|fea|feb)/.test(v) || v.startsWith("::ffff:") || v.startsWith("64:ff9b");
  const p = v.split(".").map(Number);
  if (p.length !== 4 || p.some((n) => isNaN(n))) return true;
  return p[0] === 0 || p[0] === 10 || p[0] === 127 || (p[0] === 100 && p[1] >= 64 && p[1] <= 127) || (p[0] === 169 && p[1] === 254) ||
    (p[0] === 172 && p[1] >= 16 && p[1] <= 31) || (p[0] === 192 && p[1] === 168) || (p[0] === 192 && p[1] === 0) ||
    (p[0] === 198 && (p[1] === 18 || p[1] === 19)) || p[0] >= 224;
};
async function urlSegura(raw: string): Promise<URL | null> {
  let u: URL;
  try { u = new URL(raw); } catch { return null; }
  if (u.protocol !== "https:" || u.username || u.password || (u.port && u.port !== "443")) return null;
  const h = u.hostname.toLowerCase().replace(/\.$/, "");
  if (!h.includes(".") || /^[\d.]+$/.test(h) || h.includes(":") || h.startsWith("[") || /(^|\.)(localhost|local|internal|intranet|lan|home|corp|supabase\.co|supabase\.in)$/.test(h)) return null;
  // La IP real de destino no puede ser de una red interna (evita usar esta función contra el propio servidor)
  const ips: string[] = []; let fallos = 0;
  for (const tipo of ["A", "AAAA"] as const) { try { ips.push(...await Deno.resolveDns(h, tipo)); } catch { fallos++; } }
  if (ips.some(ipPrivada)) return null;
  if (!ips.length && fallos < 2) return null;
  return u;
}
async function descargar(raw: string): Promise<{ html: string; url: string } | string> {
  let actual = raw;
  for (let i = 0; i < 4; i++) {
    const u = await urlSegura(actual);
    if (!u) return "url";
    const r = await fetch(u, {
      redirect: "manual",
      signal: AbortSignal.timeout(10_000),
      headers: { "User-Agent": "Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131 Mobile Safari/537.36 ShopList360", "Accept": "text/html,application/xhtml+xml", "Accept-Language": "es-ES,es;q=0.9,en;q=0.6" },
    });
    if (r.status >= 300 && r.status < 400) { const l = r.headers.get("location"); await r.body?.cancel(); if (!l) return "web"; actual = new URL(l, u).href; continue; }
    if (!r.ok) { await r.body?.cancel(); return "web"; }
    if (!/html|xml/i.test(r.headers.get("content-type") || "text/html")) { await r.body?.cancel(); return "no_html"; }
    const rd = r.body!.getReader(); const partes: Uint8Array[] = []; let n = 0;
    while (true) { const { done, value } = await rd.read(); if (done) break; n += value.length; if (n > 2_500_000) { await rd.cancel(); break; } partes.push(value); }
    const buf = new Uint8Array(Math.min(n, 2_500_000)); let o = 0; for (const p of partes) { buf.set(p.subarray(0, buf.length - o), o); o += p.length; if (o >= buf.length) break; }
    return { html: new TextDecoder("utf-8", { fatal: false }).decode(buf), url: u.href };
  }
  return "web";
}

// ---------- lectura de la ficha de receta
const ENT: Record<string, string> = { amp: "&", lt: "<", gt: ">", quot: '"', apos: "'", nbsp: " ", frac12: "½", frac14: "¼", frac34: "¾", deg: "°", ntilde: "ñ", aacute: "á", eacute: "é", iacute: "í", oacute: "ó", uacute: "ú", uuml: "ü" };
const limpia = (s: unknown, n: number) => String(s ?? "")
  .replace(/<[^>]*>/g, " ")
  .replace(/&(#x?[0-9a-f]+|[a-z]+);/gi, (m, e) => e[0] === "#" ? String.fromCodePoint(parseInt(e[1] === "x" || e[1] === "X" ? e.slice(2) : e.slice(1), e[1] === "x" || e[1] === "X" ? 16 : 10) || 32) : (ENT[e.toLowerCase()] ?? m))
  .replace(/[\u0000-\u001f<>]/g, " ").replace(/\s+/g, " ").trim().slice(0, n);
function buscaReceta(x: unknown, prof = 0): Record<string, unknown> | null {
  if (!x || typeof x !== "object" || prof > 6) return null;
  if (Array.isArray(x)) { for (const y of x) { const r = buscaReceta(y, prof + 1); if (r) return r; } return null; }
  const o = x as Record<string, unknown>;
  const t = o["@type"]; const tipos = Array.isArray(t) ? t : [t];
  if (tipos.some((v) => String(v).toLowerCase().endsWith("recipe")) && o.recipeIngredient || o.ingredients && tipos.some((v) => String(v).toLowerCase().endsWith("recipe"))) return o;
  for (const k of ["@graph", "mainEntity", "mainEntityOfPage", "itemListElement", "item"]) { const r = buscaReceta(o[k], prof + 1); if (r) return r; }
  return null;
}
function raciones(y: unknown): number | null {
  const v = Array.isArray(y) ? y.join(" ") : String(y ?? "");
  const m = v.match(/\d{1,2}/); const n = m ? +m[0] : 0;
  return n > 0 && n <= 40 ? n : null;
}
function leeFicha(html: string) {
  const bloques = [...html.matchAll(/<script[^>]+type\s*=\s*["']?application\/ld\+json["']?[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]);
  for (const b of bloques) {
    let d: unknown; try { d = JSON.parse(b.trim().replace(/^<!--|-->$/g, "")); } catch { try { d = JSON.parse(b.replace(/[\u0000-\u001f]+/g, " ")); } catch { continue; } }
    const r = buscaReceta(d);
    if (r) {
      const ing = (Array.isArray(r.recipeIngredient) ? r.recipeIngredient : Array.isArray(r.ingredients) ? r.ingredients : [r.recipeIngredient || r.ingredients]).map((s) => limpia(s, 600)).filter(Boolean);
      if (ing.length) return { nombre: limpia(r.name, 80), raciones: raciones(r.recipeYield), ingredientes: ing.slice(0, 60) };
    }
  }
  // microdatos (webs antiguas)
  const md = [...html.matchAll(/<([a-z0-9]+)[^>]*itemprop\s*=\s*["'](?:recipeIngredient|ingredients)["'][^>]*?(?:content\s*=\s*["']([^"']*)["'][^>]*)?>([\s\S]*?)<\/\1>/gi)].map((m) => limpia(m[2] || m[3], 600)).filter(Boolean);
  if (md.length) {
    const t = html.match(/itemprop\s*=\s*["']name["'][^>]*>([\s\S]*?)</i) || html.match(/<title[^>]*>([\s\S]*?)<\/title>/i);
    return { nombre: limpia(t?.[1], 80), raciones: null, ingredientes: md.slice(0, 60) };
  }
  return null;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
  if (req.method !== "POST") return json({ error: "metodo" }, 405);
  let b: Record<string, unknown>;
  try { const t = await req.text(); if (t.length > 4000) return json({ error: "peticion" }, 413); b = JSON.parse(t); } catch { return json({ error: "peticion" }, 400); }
  const g = String(b.g || ""), url = String(b.url || "").trim().slice(0, 2000);
  if (!/^[A-Za-z0-9_-]{20,64}$/.test(g)) return json({ error: "grupo" }, 403);
  if (!(await urlSegura(url))) return json({ error: "url" }, 400);
  try { const c = await cupo(g); if (c === "grupo") return json({ error: "grupo" }, 403); if (c !== "ok") return json({ error: "cupo" }, 429); }
  catch { return json({ error: "servidor" }, 500); }
  try {
    const d = await descargar(url);
    if (typeof d === "string") return json({ error: d }, 422);
    const f = leeFicha(d.html);
    if (!f) return json({ error: "sin_receta", host: new URL(d.url).hostname }, 422);
    if (!f.nombre) f.nombre = limpia(d.html.match(/<title[^>]*>([\s\S]*?)<\/title>/i)?.[1], 80) || "Receta";
    return json({ ...f, host: new URL(d.url).hostname.replace(/^www\./, ""), url: d.url });
  } catch (e) { console.error("receta-url", String(e).slice(0, 200)); return json({ error: "web" }, 502); }
});
