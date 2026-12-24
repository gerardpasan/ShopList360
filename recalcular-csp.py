# Recalcula la Content-Security-Policy de ShopList360 con las huellas SHA-256 de sus scripts.
# Uso: python3 csp.py index.html   (ejecutar SIEMPRE después de cualquier cambio en index.html)
import re,sys,hashlib,base64
p=sys.argv[1];s=open(p,encoding='utf-8').read()
s=re.sub(r'\n?<meta http-equiv="Content-Security-Policy"[^>]*>','',s)
hs=["'sha256-"+base64.b64encode(hashlib.sha256(m.group(1).encode('utf-8')).digest()).decode()+"'" for m in re.finditer(r'<script(?:\s[^>]*)?>([\s\S]*?)</script>',s)]
csp=("default-src 'self'; script-src 'self' "+' '.join(hs)+"; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; "
     "connect-src 'self' https://*.supabase.co https://api.frankfurter.dev; worker-src 'self'; manifest-src 'self'; media-src 'self' blob:; "
     "object-src 'none'; base-uri 'none'; form-action 'none'")
s=s.replace('<meta charset="utf-8">','<meta charset="utf-8">\n<meta http-equiv="Content-Security-Policy" content="'+csp+'">\n<meta name="referrer" content="no-referrer">',1) if 'name="referrer"' not in s else s.replace('<meta charset="utf-8">','<meta charset="utf-8">\n<meta http-equiv="Content-Security-Policy" content="'+csp+'">',1)
open(p,'w',encoding='utf-8').write(s);print(len(hs),'scripts;',csp[:160],'…')
