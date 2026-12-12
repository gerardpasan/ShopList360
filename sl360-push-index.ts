// ShopList360 · envío de avisos Web Push (recordatorios y cambios en las listas).
// La llama pg_cron cada minuto con la cabecera x-sl360 (código guardado en sl360_push_cfg).
// Las claves VAPID se generan aquí la primera vez y se guardan en sl360_push_cfg: la privada nunca sale del servidor.
import { b64u, peticion } from "./webpush.ts";

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const SUBJECT = SB_URL; // contacto VAPID (URL https válida)

async function rpc(fn: string, body: unknown) {
  const h: Record<string, string> = { apikey: KEY, "Content-Type": "application/json" };
  if (KEY.startsWith("eyJ")) h.Authorization = "Bearer " + KEY;
  const r = await fetch(`${SB_URL}/rest/v1/rpc/${fn}`, { method: "POST", headers: h, body: JSON.stringify(body) });
  const t = await r.text();
  if (!r.ok) throw new Error(`${fn}: ${r.status} ${t}`);
  return t ? JSON.parse(t) : null;
}

async function claves(token: string) {
  let v = await rpc("sl360_push_clave", { token });
  if (!v) {
    const kp = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]);
    const jwk = await crypto.subtle.exportKey("jwk", kp.privateKey);
    const raw = new Uint8Array(await crypto.subtle.exportKey("raw", kp.publicKey));
    v = await rpc("sl360_push_clave_set", { token, v: { pub: b64u(raw), jwk } });
  }
  return v as { pub: string; jwk: JsonWebKey };
}

// Solo se envía a los servicios oficiales de avisos (segunda barrera; la base de datos ya lo comprueba al dar de alta)
const permitido = (u: string) => { try { const x = new URL(u); const h = x.hostname.toLowerCase();
  return x.protocol === "https:" && (h === "fcm.googleapis.com" || h === "updates.push.services.mozilla.com" || h.endsWith(".push.services.mozilla.com")
    || h === "web.push.apple.com" || h.endsWith(".push.apple.com") || h.endsWith(".notify.windows.com")); } catch { return false; } };

type Job = { endpoint: string; p256dh: string; auth: string; title: string; body: string; url: string; tag: string; tipo: string };

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("", { status: 405 });
  const token = req.headers.get("x-sl360") || "";
  if (!/^[0-9a-f]{64}$/.test(token)) return new Response(JSON.stringify({ error: "no autorizado" }), { status: 401, headers: { "Content-Type": "application/json" } });
  try {
    const v = await claves(token);
    const jobs: Job[] = (await rpc("sl360_push_trabajo", { token })) || [];
    const muertas: string[] = [];
    let ok = 0, fallos = 0;
    await Promise.all(jobs.map(async (j) => {
      try {
        if (!permitido(j.endpoint)) { muertas.push(j.endpoint); return; }
        const aviso = j.tipo === "aviso";
        const { url, init } = await peticion(j, { title: j.title, body: j.body, url: j.url, tag: j.tag, tipo: j.tipo }, v, SUBJECT, aviso ? 6 * 3600 : 3600, aviso ? "high" : "normal");
        const r = await fetch(url, init);
        if (r.status === 404 || r.status === 410) muertas.push(j.endpoint);
        if (r.ok) ok++; else { fallos++; console.log("push", r.status, (await r.text()).slice(0, 200)); }
      } catch (e) { fallos++; console.log("push error", String(e)); }
    }));
    if (muertas.length) await rpc("sl360_push_caducadas", { token, endpoints: muertas });
    return new Response(JSON.stringify({ enviados: ok, fallos, caducadas: muertas.length }), { headers: { "Content-Type": "application/json" } });
  } catch (e) {
    const msg = String(e), no = msg.includes("no autorizado");
    if (!no) console.log("sl360-push error", msg);
    return new Response(JSON.stringify({ error: no ? "no autorizado" : "error interno" }), { status: no ? 401 : 500, headers: { "Content-Type": "application/json" } });
  }
});
