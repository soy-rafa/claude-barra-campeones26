#!/bin/bash
# ══════════════════════════════════════════════════════════════════════════
# Tema "campeones26": España Campeona del Mundo 2026 🇪🇸⭐⭐
# Homenaje a la final del 19 de julio de 2026: España 1-0 Argentina,
# gol de Ferran Torres en el 106' asistido por Nico Williams (MetLife).
# ══════════════════════════════════════════════════════════════════════════
# Se carga desde barra.sh (capa de temas) y define barra_theme_render().
# Usa SOLO variables ya calculadas por el core: model, effort, folder, cwd,
# ctx_pct, tok_fmt, dur_str, secs, rl_5h, rst_5h, rl_7d, rst_7d, SNTL,
# sntl_flagged, sntl_ai, anim_s, pulse_frame, live_dot, c5h, c7d,
# fmt_n, fmt_reset.
# No hace llamadas de red. Lectura de ficheros tolerante a que no existan.
# Compatible con bash 3.2 (macOS): sin namerefs ni features modernas.
#
# Legal: solo bandera, colores, emojis genéricos y nombres como referencia
# factual. Sin escudos, marcas FIFA, mascota ni imágenes de jugadores.

# ── Ficheros de estado (los escriben los hooks / la propia barra) ──────────
C26_EV_FILE="/tmp/barra26_event.json"     # evento activo: gol, hidratacion...
C26_ST_FILE="/tmp/barra26_state.json"     # memoria entre renders (cambio de modelo)
C26_SCORE_FILE="/tmp/barra26_score.json"  # marcador del día + racha de amarillas

# ── Paleta: bandera (rojo #AA151B, gualda #F1BF00) + césped ────────────────
# Truecolor si el terminal lo anuncia; si no, fallback a 256 colores.
if [ "${COLORTERM:-}" = "truecolor" ] || [ "${COLORTERM:-}" = "24bit" ]; then
    C26_TRUECOLOR=1
    C26_ROJO="\033[38;2;170;21;27m";    C26_GUALDA="\033[38;2;241;191;0m"
    C26_VERDE="\033[38;2;46;125;50m"
    C26_BROJO="\033[1;38;2;220;40;45m"; C26_BGUALDA="\033[1;38;2;255;210;40m"
    C26_BVERDE="\033[1;38;2;80;200;120m"
    C26_FONDO_ROJO="\033[48;2;170;21;27m"
else
    C26_TRUECOLOR=0
    C26_ROJO="\033[38;5;124m";    C26_GUALDA="\033[38;5;178m"
    C26_VERDE="\033[38;5;28m"
    C26_BROJO="\033[1;38;5;196m"; C26_BGUALDA="\033[1;38;5;220m"
    C26_BVERDE="\033[1;38;5;46m"
    C26_FONDO_ROJO="\033[48;5;124m"
fi
C26_R="\033[0m"

# ── Emojis con fallback de texto si el locale no es UTF-8 ──────────────────
case "${LC_ALL:-}${LC_CTYPE:-}${LANG:-}" in
    *[Uu][Tt][Ff]*8*) C26_EMOJI=1 ;;
    *)                C26_EMOJI=0 ;;
esac
if [ "$C26_EMOJI" = 1 ]; then
    E_ESP="🇪🇸"; E_STARS="⭐⭐"; E_BALL="⚽"; E_CUP="🏆"; E_GLOVE="🧤"
    E_DROP="💧"; E_YEL="🟨"; E_RED="🟥"; E_TV="📺"; E_SWAP="🔁"; E_FIRE="🔥"
    E_ALERT="🚨"; E_FOLDER="📁"; E_SHIRT="🎽"; E_TICKET="🎟"; E_STADIUM="🏟"
    E_CLOCK="⏱"; E_NUM="🔢"; E_GOALPOST="🥅"; E_PAELLA="🥘"
else
    E_ESP="[ESP]"; E_STARS="**"; E_BALL="(o)"; E_CUP="[COPA]"; E_GLOVE="[GK]"
    E_DROP="[AGUA]"; E_YEL="[AMAR]"; E_RED="[ROJA]"; E_TV="[VAR]"; E_SWAP="<->"
    E_FIRE="!"; E_ALERT="[!]"; E_FOLDER=""; E_SHIRT=""; E_TICKET=""
    E_STADIUM="[EST]"; E_CLOCK="t"; E_NUM="#"; E_GOALPOST="[GOL]"; E_PAELLA="[PAELLA]"
fi

# ══════════════════════════════════════════════════════════════════════════
# Variaciones por evento (16 cada uno; expulsión 8 por ser rareza).
# Tokens que se sustituyen al pintar: {SCORE} {MIN} {PCT} {N} {LINEUP} {MODEL}
# La variación se elige con el timestamp DEL EVENTO (ts % 16): estable
# durante los segundos que dura en pantalla, distinta entre eventos.
# Hechos reales detrás: gol de Ferran 106' asistido por Nico; grada "Ohhh,
# Ferran"; Unai Simón 650' imbatido (récord de Zenga, 517'); Rodri capitán
# levantó la Copa y Ramos la llevó al podio; Lamine 19 años primer
# adolescente con Eurocopa+Mundial; Enzo Fernández doble amarilla (37'/92');
# gol anulado a Nico en el 105' por pisotón de Merino a Otamendi (árbitro
# Vincic); cántico "Cucu, Cucurella se come una paella"; celebración en
# Cibeles con "Superestrella" (Aitana) y Borja Iglesias de DJ; MetLife
# 82.500; audiencia 1.800M; camino: Austria 3-0, Portugal 1-0, Francia 2-0.
# ══════════════════════════════════════════════════════════════════════════

C26_GOL=(
    "¡GOOOL DE FERRAN! (asiste Nico) {SCORE}"
    "¡Ohhh, Ferran, Ferran! {SCORE}"
    "¡Centro de Nico, remate de Ferran! {SCORE}"
    "¡GOL en el 106', como en la final! {SCORE}"
    "¡La segunda estrella brilla! {SCORE}"
    "¡Iniesta 2010, Ferran 2026! {SCORE}"
    "¡MetLife en pie, 82.500 gargantas! {SCORE}"
    "¡Ni el mejor portero lo para! {SCORE}"
    "¡Rodri calienta el brazo para levantar la Copa! {SCORE}"
    "¡De la Fuente aprieta el puño! {SCORE}"
    "¡1.800 millones lo están viendo! {SCORE}"
    "¡A Cibeles, que esto se celebra! {SCORE}"
    "¡Paella para todos, invita Cucu! {SCORE}"
    "¡Que suene Superestrella! {SCORE}"
    "¡Lamine sonríe desde la banda! {SCORE}"
    "¡Campeones del mundo, otra vez! {SCORE}"
)

C26_HIDRATACION=(
    "PAUSA DE HIDRATACIÓN (min {MIN}') · Cucurella se come una paella {P}"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · agua fresca para la campeona"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · Cucu, Cucurella {P}"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · calor de julio en MetLife"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · un traguito y seguimos"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · se abre la nevera del staff"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · Lamine aprovecha y se ata las botas"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · Unai ni se despeina: 650' imbatido"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · el utillero reparte botellas"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · charla exprés: valientes"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · isotónica para Rodri, paella para Cucu {P}"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · se riega el césped y volvemos"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · minutito de sombra y a jugar"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · hasta el VAR bebe agua"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · Borja pincha una mientras tanto"
    "PAUSA DE HIDRATACIÓN (min {MIN}') · bocata de calamares en la grada"
)

C26_SEGUNDA=(
    "SEGUNDA PARTE: salta al campo la campeona · min {MIN}' ({PCT}%)"
    "SEGUNDA PARTE: mismos once, misma fe · min {MIN}'"
    "SEGUNDA PARTE: vuelve el fútbol a MetLife · min {MIN}'"
    "SEGUNDA PARTE: no se toca nada, funciona · min {MIN}'"
    "SEGUNDA PARTE: la Roja sale enchufada · min {MIN}'"
    "SEGUNDA PARTE: el balón vuelve a rodar · min {MIN}'"
    "SEGUNDA PARTE: 45 minutos para la gloria · min {MIN}'"
    "SEGUNDA PARTE: ahora se ataca hacia Cibeles · min {MIN}'"
    "SEGUNDA PARTE: la grada canta el Cucu · min {MIN}'"
    "SEGUNDA PARTE: Unai sigue a cero · min {MIN}'"
    "SEGUNDA PARTE: sin prisa y sin pausa · min {MIN}'"
    "SEGUNDA PARTE: toque y paciencia, el plan de siempre · min {MIN}'"
    "SEGUNDA PARTE: Lamine pide la banda derecha · min {MIN}'"
    "SEGUNDA PARTE: pizarra nueva y a por ellos · min {MIN}'"
    "SEGUNDA PARTE: el campo se inclina a favor · min {MIN}'"
    "SEGUNDA PARTE: la campeona no especula · min {MIN}'"
)

C26_KICKOFF=(
    "¡Empieza el partido en MetLife! · {LINEUP}: {MODEL}"
    "¡Arranca la final! · {LINEUP}: {MODEL}"
    "Himno cantado, a jugar · {LINEUP}: {MODEL}"
    "82.500 almas en MetLife · {LINEUP}: {MODEL}"
    "Vincic pita el inicio · {LINEUP}: {MODEL}"
    "Salta la Roja con la segunda estrella · {LINEUP}: {MODEL}"
    "Césped perfecto, tarde de gloria · {LINEUP}: {MODEL}"
    "Unai toca los palos: ritual · {LINEUP}: {MODEL}"
    "Rodri lleva el brazalete · {LINEUP}: {MODEL}"
    "Lamine: 19 años y cero miedo · {LINEUP}: {MODEL}"
    "Sorteo ganado: sacamos nosotros · {LINEUP}: {MODEL}"
    "1.800 millones conectados · {LINEUP}: {MODEL}"
    "Chicle y calma en el banquillo · {LINEUP}: {MODEL}"
    "Hoy se juega como España · {LINEUP}: {MODEL}"
    "Balón al centro, rueda la historia · {LINEUP}: {MODEL}"
    "La afición ya canta · {LINEUP}: {MODEL}"
)

C26_VAR_OK=(
    "VAR: ¡gol válido! (tests en verde)"
    "VAR: revisado y limpio, sigue el juego"
    "VAR: Vincic señala el centro, vale"
    "VAR: sin fuera de juego, todo verde"
    "VAR: manos limpias, gol legal"
    "VAR: el pisotón no existió, vale"
    "VAR: línea trazada, todo en verde"
    "VAR: la sala VOR confirma el gol"
    "VAR: ni Otamendi protesta"
    "VAR: revisión exprés, legal"
    "VAR: el linier baja el banderín"
    "VAR: gol olímpicamente válido"
    "VAR: hasta el VAR aplaude"
    "VAR: revisado ✔ sigue la fiesta"
    "VAR: sin manos, sin offside, sin drama"
    "VAR: válido, que ruede el balón"
)

C26_VAR_WARN=(
    "VAR: tarjeta amarilla ({N} avisos)"
    "VAR: amarilla por protestar ({N} avisos)"
    "VAR: Vincic saca la cartulina ({N} avisos)"
    "VAR: entrada dura, amarilla ({N} avisos)"
    "VAR: ojo, quedas señalado ({N} avisos)"
    "VAR: falta táctica ({N} avisos)"
    "VAR: amarilla como la de Enzo en el 37' ({N} avisos)"
    "VAR: el capitán pide calma ({N} avisos)"
    "VAR: al libro de Vincic ({N} avisos)"
    "VAR: no era penalti, pero casi ({N} avisos)"
    "VAR: cuidadín, que viene la segunda ({N} avisos)"
    "VAR: amarilla y gracias ({N} avisos)"
    "VAR: el cuarto árbitro toma nota ({N} avisos)"
    "VAR: sin protestar, que te conozco ({N} avisos)"
    "VAR: avisado quedas ({N} avisos)"
    "VAR: la grada pide roja, es amarilla ({N} avisos)"
)

C26_VAR_FAIL=(
    "VAR: gol anulado, pisotón de Merino (tests en rojo)"
    "VAR: lo borra el VAR, como a Nico en el 105'"
    "VAR: Otamendi lo sintió, anulado"
    "VAR: Vincic al monitor, no vale"
    "VAR: tests en rojo, jugada anulada"
    "VAR: fuera de juego del build"
    "VAR: la sala VOR dice que no"
    "VAR: se repite la jugada, a arreglar"
    "VAR: mano previa, no sube al marcador"
    "VAR: anulado, protesta quien quiera"
    "VAR: el linier levantó el banderín"
    "VAR: ni a Nico se lo dieron, a seguir"
    "VAR: falta en ataque, no vale"
    "VAR: gol fantasma, no pasa el VAR"
    "VAR: revisión larga y mala cara"
    "VAR: no vale, toca insistir"
)

C26_EXPULSION=(
    "segunda amarilla: expulsión (como Enzo en el 92')"
    "¡a la calle! doble amarilla"
    "Vincic no perdona la segunda"
    "con diez el rival: seguimos"
    "expulsado: túnel de vestuarios"
    "doble amarilla, ducha antes de tiempo"
    "el banquillo protesta, no hay vuelta"
    "con uno menos juega mejor la campeona"
)

# Elige variación estable: ts del evento módulo nº de mensajes.
# bash 3.2: sin namerefs, se pasan los mensajes como argumentos.
c26_pick() {
    local ts=$1; shift
    local n=$#
    [ "$n" -eq 0 ] && { echo ""; return; }
    local idx=$(( (ts % n) + 1 ))
    eval "echo \"\${$idx}\""
}

# ── Ancho del terminal: versión corta automática si es estrecho ────────────
c26_cols() {
    local c
    c=$(tput cols 2>/dev/null) || c="${COLUMNS:-200}"
    case "$c" in ''|*[!0-9]*) c=200 ;; esac
    echo "$c"
}

# ── Minuto de partido a partir del % de contexto ───────────────────────────
# 0-50%  → primera parte (min 0-45), césped
# 50-80% → segunda parte (min 46-90), gualda
# 80-90% → prórroga (min 91-105), rojo
# >=90%  → zona crítica: "min 106'" (el minuto del gol de Ferran)
c26_minuto() {
    local p=$1
    if   [ "$p" -le 50 ]; then c26_min=$(( p * 45 / 50 )); c26_fase_min=1
    elif [ "$p" -le 80 ]; then c26_min=$(( 45 + (p - 50) * 45 / 30 )); c26_fase_min=2
    elif [ "$p" -lt 90 ]; then c26_min=$(( 90 + (p - 80) * 3 / 2 )); c26_fase_min=3
    else                       c26_min=106; c26_fase_min=4
    fi
}

# ── Barra de progreso con degradado césped → gualda → rojo ─────────────────
c26_barra() {
    local width=10 filled i pos r g b
    filled=$(( (ctx_pct * width + 50) / 100 ))
    [ "$filled" -gt "$width" ] && filled=$width
    c26_bar=""
    # Sin truecolor: tres zonas planas en 256 colores (césped/gualda/rojo)
    if [ "$C26_TRUECOLOR" = 0 ]; then
        for ((i=0; i<width; i++)); do
            pos=$(( (2*i + 1) * 5 ))
            local z
            if   [ "$pos" -le 40 ]; then z="\033[38;5;28m"
            elif [ "$pos" -le 70 ]; then z="\033[38;5;178m"
            else                          z="\033[38;5;124m"
            fi
            if [ "$i" -lt "$filled" ]; then c26_bar+="${z}█"
            else                            c26_bar+="\033[38;5;240m█"
            fi
        done
        c26_bar+="$C26_R"
        return
    fi
    for ((i=0; i<width; i++)); do
        pos=$(( (2*i + 1) * 5 ))
        # Degradado: césped (46,125,50) → gualda (241,191,0) → rojo (170,21,27)
        if [ "$pos" -le 50 ]; then
            r=$(( 46 + (241-46) * pos / 50 ))
            g=$(( 125 + (191-125) * pos / 50 ))
            b=$(( 50 - 50 * pos / 50 ))
        else
            r=$(( 241 - (241-170) * (pos-50) / 50 ))
            g=$(( 191 - (191-21) * (pos-50) / 50 ))
            b=$(( 27 * (pos-50) / 50 ))
        fi
        if [ "$i" -lt "$filled" ]; then
            if [ "$i" -eq "$anim_frame" ]; then
                c26_bar+="\033[1m\033[38;2;$(( (r+255)/2 ));$(( (g+255)/2 ));$(( (b+200)/2 ))m█\033[22m"
            else
                c26_bar+="\033[38;2;${r};${g};${b}m█"
            fi
        else
            c26_bar+="\033[38;2;60;60;60m█"
        fi
    done
    c26_bar+="$C26_R"
}

# ── Alineación según modelo ────────────────────────────────────────────────
c26_alineacion() {
    case "$model" in
        Opus*)   c26_lineup="Once de gala" ;;
        Sonnet*) c26_lineup="Titular" ;;
        Haiku*)  c26_lineup="La Perla (19)" ;;   # Lamine: Eurocopa+Mundial con 19
        *)       c26_lineup="Fichaje ⭐" ;;      # Fable y futuros
    esac
    [ "$C26_EMOJI" = 0 ] && c26_lineup="${c26_lineup/⭐/*}"
}

# ── Tablilla de cambio: detecta cambio de modelo entre renders ─────────────
# Guarda el modelo del render anterior en C26_ST_FILE; si cambia, muestra
# la tablilla "Sale X, entra Y" durante 6 segundos. En prórroga (ctx>80%),
# guiño a Nico Williams, que entró en el 98' y cambió la final.
c26_tablilla() {
    c26_swap=""
    local prev prev_from prev_ts now age
    now=$anim_s
    if [ -f "$C26_ST_FILE" ]; then
        prev=$(jq -r '.model // ""' "$C26_ST_FILE" 2>/dev/null)
        prev_from=$(jq -r '.swap_from // ""' "$C26_ST_FILE" 2>/dev/null)
        prev_ts=$(jq -r '.swap_ts // 0' "$C26_ST_FILE" 2>/dev/null)
        case "$prev_ts" in ''|*[!0-9]*) prev_ts=0 ;; esac
    else
        prev=""; prev_from=""; prev_ts=0
    fi
    if [ -n "$prev" ] && [ "$prev" != "$model" ]; then
        prev_from="$prev"; prev_ts=$now
    fi
    printf '{"model":"%s","swap_from":"%s","swap_ts":%s}\n' \
        "$model" "$prev_from" "$prev_ts" >"${C26_ST_FILE}.tmp" 2>/dev/null \
        && mv "${C26_ST_FILE}.tmp" "$C26_ST_FILE" 2>/dev/null
    age=$(( now - prev_ts ))
    if [ -n "$prev_from" ] && [ "$prev_from" != "$model" ] && [ "$age" -ge 0 ] && [ "$age" -lt 6 ]; then
        local guino=""
        [ "$ctx_pct" -gt 80 ] && guino=", a desbordar la banda (como Nico en el 98')"
        c26_swap="${C26_BGUALDA}${E_SWAP} Sale ${prev_from}, entra ${model}${guino}${C26_R}"
    fi
}

# ── Marcador del día: goles = tareas terminadas hoy (lo escribe el hook) ───
c26_marcador() {
    c26_goles=1
    local d g hoy
    hoy=$(date +%F)
    if [ -f "$C26_SCORE_FILE" ]; then
        d=$(jq -r '.d // ""' "$C26_SCORE_FILE" 2>/dev/null)
        g=$(jq -r '.g // 1' "$C26_SCORE_FILE" 2>/dev/null)
        case "$g" in ''|*[!0-9]*) g=1 ;; esac
        [ "$d" = "$hoy" ] && c26_goles=$g
    fi
    [ "$c26_goles" -lt 1 ] && c26_goles=1
}

# ── Evento activo (lo escriben los hooks) ──────────────────────────────────
# Formato: {"event":"gol","ts":123,...}. Tolerante a fichero ausente/corrupto.
c26_evento() {
    c26_ev=""; c26_ev_ts=0; c26_ev_verdict=""; c26_ev_n=0
    [ -f "$C26_EV_FILE" ] || return 0
    local ev ts age
    ev=$(jq -r '.event // ""' "$C26_EV_FILE" 2>/dev/null) || return 0
    ts=$(jq -r '.ts // 0' "$C26_EV_FILE" 2>/dev/null)
    case "$ts" in ''|*[!0-9]*) ts=0 ;; esac
    age=$(( anim_s - ts ))
    local dur=6
    case "$ev" in
        gol|hidratacion) dur=8 ;;
        *)               dur=6 ;;
    esac
    if [ "$age" -ge 0 ] && [ "$age" -lt "$dur" ]; then
        c26_ev="$ev"
        c26_ev_ts=$ts
        c26_ev_verdict=$(jq -r '.verdict // ""' "$C26_EV_FILE" 2>/dev/null)
        c26_ev_n=$(jq -r '.n // 0' "$C26_EV_FILE" 2>/dev/null)
        case "$c26_ev_n" in ''|*[!0-9]*) c26_ev_n=0 ;; esac
    fi
}

# ── Confeti (determinista sobre el reloj: sin random, grabable) ────────────
c26_confeti() {
    local i c out=""
    for ((i=0; i<6; i++)); do
        case $(( (anim_s + i) % 3 )) in
            0) c="${C26_BROJO}✦" ;;
            1) c="${C26_BGUALDA}✦" ;;
            2) c="${C26_BVERDE}●" ;;
        esac
        out+="$c"
    done
    [ "$C26_EMOJI" = 0 ] && out="${C26_BGUALDA}*****"
    echo "${out}${C26_R}"
}

# Sustituye los tokens dinámicos de un mensaje elegido
c26_tokens() {
    local m="$1"
    # Plural correcto: "1 aviso" / "N avisos"
    local avisos="${c26_ev_n} avisos"
    [ "${c26_ev_n}" -eq 1 ] && avisos="1 aviso"
    m="${m//\{N\} avisos/${avisos}}"
    m="${m//\{SCORE\}/ESP ${c26_goles}-0 BUG ${E_CUP}}"
    m="${m//\{MIN\}/${c26_min}}"
    m="${m//\{PCT\}/${ctx_pct}}"
    m="${m//\{N\}/${c26_ev_n}}"
    m="${m//\{LINEUP\}/${c26_lineup}}"
    m="${m//\{MODEL\}/${model}}"
    m="${m//\{P\}/${E_PAELLA}}"
    echo "$m"
}

# ── Render principal ───────────────────────────────────────────────────────
barra_theme_render() {
    local cols wide=1
    cols=$(c26_cols)
    [ "$cols" -lt 110 ] && wide=0

    c26_minuto "$ctx_pct"
    c26_barra
    c26_alineacion
    c26_tablilla
    c26_marcador
    c26_evento

    local cab="${E_ESP} ${C26_BGUALDA}${E_STARS}${C26_R}"

    # Color y texto del minuto según fase
    local cmin
    case "$c26_fase_min" in
        1) cmin="$C26_BVERDE" ;;
        2) cmin="$C26_BGUALDA" ;;
        *) cmin="$C26_BROJO" ;;
    esac
    local min_str
    if [ "$c26_fase_min" -eq 4 ]; then
        if [ "$wide" = 1 ]; then
            min_str="${cmin}min 106' ${E_FIRE} el minuto de Ferran${C26_R}"
        else
            min_str="${cmin}106'${E_FIRE}${C26_R}"
        fi
    elif [ "$c26_fase_min" -eq 3 ]; then
        min_str="${cmin}prórroga ${c26_min}'${C26_R}"
    else
        min_str="${cmin}min ${c26_min}'${C26_R}"
    fi

    # ── Eventos a pantalla completa (unos segundos y vuelve la normal) ─────
    local msg
    case "$c26_ev" in
        gol)
            local conf; conf=$(c26_confeti)
            msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_GOL[@]}")")
            echo -e "${conf} ${C26_FONDO_ROJO}${C26_BGUALDA} ${E_BALL} ${msg} ${C26_R} ${conf} ${cab}"
            return ;;
        hidratacion)
            msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_HIDRATACION[@]}")")
            echo -e "${cab} ${C26_BVERDE}${E_DROP} ${msg}${C26_R}"
            return ;;
        segunda-parte)
            msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_SEGUNDA[@]}")")
            echo -e "${cab} ${C26_BGUALDA}${E_BALL} ${msg}${C26_R}"
            return ;;
        kickoff)
            msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_KICKOFF[@]}")")
            echo -e "${cab} ${C26_BVERDE}${E_BALL} ${msg}${C26_R}"
            return ;;
        var)
            case "$c26_ev_verdict" in
                ok)   msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_VAR_OK[@]}")")
                      echo -e "${cab} ${E_TV} ${C26_BVERDE}${E_BALL} ${msg}${C26_R}" ;;
                warn) msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_VAR_WARN[@]}")")
                      echo -e "${cab} ${E_TV} ${C26_BGUALDA}${E_YEL} ${msg}${C26_R}" ;;
                fail) msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_VAR_FAIL[@]}")")
                      echo -e "${cab} ${E_TV} ${C26_BROJO}${E_RED} ${msg}${C26_R}" ;;
                roja) msg=$(c26_tokens "$(c26_pick "$c26_ev_ts" "${C26_EXPULSION[@]}")")
                      echo -e "${cab} ${E_TV} ${C26_BROJO}${E_RED} VAR: ${msg}${C26_R}" ;;
                *)    echo -e "${cab} ${E_TV} VAR revisando la jugada…" ;;
            esac
            return ;;
    esac

    # ── El portero (sentinel) = Unai Simón ─────────────────────────────────
    # Imbatibilidad = minutos de sesión sin alertas; 650' fue el récord real
    # de Unai en el Mundial (batió los 517' de Zenga en Italia 90).
    local portero imb
    imb=$(( ${secs:-0} / 60 ))
    case "$SNTL" in
        *ON*)
            if [ "${sntl_flagged:-0}" -gt 0 ]; then
                portero="${C26_BGUALDA}${E_ALERT} Córner en contra (⚑${sntl_flagged})${C26_R}"
            elif [ "$imb" -gt 650 ]; then
                portero="${C26_BVERDE}${E_GLOVE} Unai ${imb}': ¡récord de Zenga batido!${C26_R}"
            elif [ "$wide" = 1 ]; then
                portero="${C26_BVERDE}${E_GLOVE} Unai: imbatido ${imb}'${C26_R}"
            else
                portero="${C26_BVERDE}${E_GLOVE} ${imb}'${C26_R}"
            fi ;;
        *)  portero="${C26_BROJO}${E_GOALPOST} ¡Sin portero! SNTL:OFF${C26_R}" ;;
    esac

    # ── Ventana 5h ─────────────────────────────────────────────────────────
    local seg5h
    if [ "$rl_5h" -ge 100 ]; then
        seg5h="${C26_BROJO}${E_CLOCK} La Roja vuelve en ${rst_5h}${C26_R}"
    else
        seg5h="${E_CLOCK} 5h: ${c5h}${rl_5h}%${C26_R} (reset ${rst_5h})"
    fi

    # ── Cuota semanal = fase del torneo (con el rival real en modo ancho) ──
    local fase seg7d
    if   [ "$rl_7d" -ge 100 ]; then
        seg7d="${C26_BGUALDA}${E_CUP} Rodri levanta la Copa. Próximo torneo en ${rst_7d}${C26_R}"
    else
        if   [ "$rl_7d" -lt 25 ]; then fase="Grupos";   [ "$wide" = 1 ] && fase="Grupos (1ª de grupo)"
        elif [ "$rl_7d" -lt 45 ]; then fase="Octavos";  [ "$wide" = 1 ] && fase="Octavos (3-0 Austria)"
        elif [ "$rl_7d" -lt 65 ]; then fase="Cuartos";  [ "$wide" = 1 ] && fase="Cuartos (1-0 Portugal)"
        elif [ "$rl_7d" -lt 85 ]; then fase="Semis";    [ "$wide" = 1 ] && fase="Semis (2-0 Francia)"
        else                           fase="LA FINAL"; [ "$wide" = 1 ] && fase="LA FINAL (vs Argentina)"
        fi
        seg7d="${E_TICKET} ${fase}: ${c7d}${rl_7d}%${C26_R} (reset ${rst_7d})"
    fi

    # ── Estadio (rama git): solo en modo ancho, sin red ────────────────────
    local venue=""
    if [ "$wide" = 1 ] && [ -n "$cwd" ]; then
        local branch
        branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
        if [ "$branch" = "main" ] || [ "$branch" = "master" ]; then
            venue=" │ ${E_STADIUM} MetLife"
        elif [ -n "$branch" ]; then
            venue=" │ ${E_SHIRT} entreno: ${branch}"
        fi
    fi

    # ── Tablilla de cambio (se antepone unos segundos) ─────────────────────
    local pre=""
    [ -n "$c26_swap" ] && pre="${c26_swap} │ "

    # ── Línea final ────────────────────────────────────────────────────────
    if [ "$wide" = 1 ]; then
        echo -e "${cab} ${live_dot} ${E_FOLDER} ${folder} │ ${pre}${E_SHIRT} ${c26_lineup}: ${model} (${effort}) │ ${c26_bar} ${min_str} (${ctx_pct}%) │ ${E_NUM} ${tok_fmt} │ ${seg5h} │ ${seg7d} │ ${portero}${venue}"
    else
        echo -e "${cab} ${folder} │ ${pre}${model%% *} │ ${c26_bar} ${min_str}(${ctx_pct}%) │ ${seg5h} │ ${seg7d} │ ${portero}"
    fi
}
