#!/bin/bash
# ══════════════════════════════════════════════════════════════════════════
# news_fetch.sh: titulares REALES de fútbol para el tema campeones26 de la
# barra. RSS público de Google News (solo GET, sin claves).
# ══════════════════════════════════════════════════════════════════════════
# Configurable en ~/.claude/barra_news.conf (query, idioma, país); sin conf,
# fútbol en general en español (España). Lo dispara la propia barra en
# segundo plano como mucho una vez cada 24 h, o al momento si cambia el conf
# (la huella de config viaja en la línea 2 del STAMP).
# Contrato: SIEMPRE exit 0, nunca bloquea nada; si la red falla se conserva
# el JSON anterior. Cero IA: titulares literales (solo recorte de longitud).

OUT="$HOME/.claude/barra_news.json"
STAMP="$HOME/.claude/barra_news.stamp"
CONF="$HOME/.claude/barra_news.conf"
LOCK="/tmp/barra26_news.lock"

# ── Config: se crea con los defaults la primera vez, para editarla fácil ───
if [ ! -f "$CONF" ]; then
    cat >"$CONF" <<'EOF'
# Noticias de la barra (tema campeones26). Formato clave=valor.
# Tras editar, la barra refresca las noticias sola en el siguiente render.
#
# query = qué buscar | hl = idioma del feed | gl = país del feed
# Ejemplos:
#   Inglaterra:   query=football       hl=en-GB   gl=GB
#   Argentina:    query=fútbol         hl=es-419  gl=AR
#   Francia:      query=football       hl=fr      gl=FR
#   Solo la Roja: query="selección española" fútbol
query=fútbol
hl=es
gl=ES
# Fecha del contador "días para el Mundial" de la barra.
# Mundial 2030 (España-Portugal-Marruecos): el 13 de junio de 2030 empiezan
# los partidos en las sedes principales. Cámbiala si FIFA la mueve.
mundial=2030-06-13
EOF
fi

conf_get() {  # $1=clave, $2=default; recorta espacios alrededor del valor
    local v
    v=$(grep -m1 "^$1=" "$CONF" 2>/dev/null | cut -d= -f2- \
        | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
    if [ -n "$v" ]; then echo "$v"; else echo "$2"; fi
}
Q=$(conf_get query "fútbol")
HL=$(conf_get hl "es")
GL=$(conf_get gl "ES")
# Huella con los valores TAL CUAL del conf: debe coincidir con la que calcula
# el tema (c26_noticias), si no entrarían en bucle de refetch.
FP="${Q}|${HL}|${GL}"

# Saneo SOLO para la URL: una errata (espacios, &, #) cae al default en vez
# de producir una URL que curl rechaza y dejar el feed congelado en silencio.
case "$HL" in ''|*[!A-Za-z0-9-]*) HL="es" ;; esac
case "$GL" in ''|*[!A-Za-z0-9-]*) GL="ES" ;; esac

QENC=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$Q" 2>/dev/null)
[ -z "$QENC" ] && QENC="f%C3%BAtbol"
URL="https://news.google.com/rss/search?q=${QENC}&hl=${HL}&gl=${GL}&ceid=${GL}:${HL}"

# Lock con mkdir (atómico). Si lleva >10 min se considera colgado y se roba.
# El fichero "owner" dentro del lock evita que el trap de un proceso robado
# borre el lock del nuevo dueño (el trap solo limpia si el owner es su PID).
if ! mkdir "$LOCK" 2>/dev/null; then
    lock_age=$(( $(date +%s) - $(stat -f %m "$LOCK" 2>/dev/null || echo 0) ))
    [ "$lock_age" -lt 600 ] && exit 0
    rm -f "$LOCK/owner" 2>/dev/null
    rmdir "$LOCK" 2>/dev/null
    mkdir "$LOCK" 2>/dev/null || exit 0
fi
echo $$ >"$LOCK/owner" 2>/dev/null
trap '[ -n "$tmpxml" ] && rm -f "$tmpxml"; if [ "$(cat "$LOCK/owner" 2>/dev/null)" = "$$" ]; then rm -f "$LOCK/owner"; rmdir "$LOCK" 2>/dev/null; fi' EXIT
tmpxml=$(mktemp /tmp/barra26_news_xml.XXXXXX) || exit 0

# Marca del intento ANTES de la red (epoch + huella de config): aunque falle,
# no se reintenta hasta dentro de 24 h o hasta que cambie el conf.
printf '%s\n%s\n' "$(date +%s)" "$FP" >"$STAMP" 2>/dev/null

curl -sLm 15 "$URL" -o "$tmpxml" 2>/dev/null || exit 0
[ -s "$tmpxml" ] || exit 0

python3 - "$tmpxml" "$OUT" <<'PY'
import sys, json, os, re, time, html, tempfile
import xml.etree.ElementTree as ET
from email.utils import parsedate_to_datetime

xml_path, out = sys.argv[1], sys.argv[2]
try:
    root = ET.parse(xml_path).getroot()
except ET.ParseError:
    sys.exit(0)

now = time.time()
items, seen = [], set()
for it in root.iter('item'):
    t = html.unescape((it.findtext('title') or '').strip())
    # Dato externo que acaba en el terminal: fuera caracteres de control
    # (ESC incluido) para que ningún titular inyecte secuencias ANSI/OSC.
    t = ''.join(ch for ch in t if ord(ch) >= 32 and ord(ch) != 127)
    d = it.findtext('pubDate') or ''
    if not t or t.lower() in seen:
        continue
    try:
        ts = parsedate_to_datetime(d).timestamp()
    except Exception:
        continue
    if now - ts > 48 * 3600:      # solo frescas: últimas 48 h
        continue
    # Filtro de calidad: fuera titulares-cebo mutilados (p.ej. "Renueva -
    # Real Sociedad"). Se mide el texto SIN el sufijo de fuente " - Medio".
    if len(t.rsplit(' - ', 1)[0]) < 35:
        continue
    seen.add(t.lower())
    if len(t) > 140:
        t = t[:139] + '…'
    # Enlace a la fuente, saneado a caracteres de URL (dato externo que
    # acabará dentro de una secuencia OSC 8 en el terminal)
    u = (it.findtext('link') or '').strip()
    u = re.sub(r'[^A-Za-z0-9:/?#&=.%_~+-]', '', u)[:500]
    if not u.startswith('http'):
        u = ''
    items.append({'t': t, 'ts': int(ts), 'u': u})

items.sort(key=lambda x: -x['ts'])
items = items[:10]
if not items:
    sys.exit(0)                   # sin frescas: se conserva el JSON anterior

fd, tmp = tempfile.mkstemp(dir=os.path.dirname(out))
with os.fdopen(fd, 'w') as f:
    json.dump({'ts': int(now), 'items': items}, f, ensure_ascii=False)
os.replace(tmp, out)
PY
exit 0
