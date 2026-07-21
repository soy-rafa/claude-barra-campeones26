#!/bin/bash
# ══════════════════════════════════════════════════════════════════════════
# Tema "campeones26": España Campeona del Mundo 2026 🇪🇸⭐⭐
# ══════════════════════════════════════════════════════════════════════════
# Se carga desde barra.sh (capa de temas) y define barra_theme_render().
# Usa SOLO variables ya calculadas por el core: model, effort, folder, cwd,
# ctx_pct, tok_fmt, dur_str, rl_5h, rst_5h, rl_7d, rst_7d, SNTL,
# sntl_flagged, sntl_ai, anim_s, pulse_frame, fmt_n, fmt_reset.
# No hace llamadas de red. Lectura de ficheros tolerante a que no existan.
#
# Legal: solo bandera, colores y emojis genéricos. Sin escudos ni marcas.

# ── Ficheros de estado (los escriben los hooks / la propia barra) ──────────
C26_EV_FILE="/tmp/barra26_event.json"     # eventos: gol, hidratacion, segunda-parte...
C26_ST_FILE="/tmp/barra26_state.json"     # memoria entre renders (cambio de modelo)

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
    E_CLOCK="⏱"; E_NUM="🔢"; E_GOALPOST="🥅"
else
    E_ESP="[ESP]"; E_STARS="**"; E_BALL="(o)"; E_CUP="[COPA]"; E_GLOVE="[GK]"
    E_DROP="[AGUA]"; E_YEL="[AMAR]"; E_RED="[ROJA]"; E_TV="[VAR]"; E_SWAP="<->"
    E_FIRE="!"; E_ALERT="[!]"; E_FOLDER=""; E_SHIRT=""; E_TICKET=""
    E_STADIUM="[EST]"; E_CLOCK="t"; E_NUM="#"; E_GOALPOST="[GOL]"
fi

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
        Haiku*)  c26_lineup="Rotación" ;;
        *)       c26_lineup="Fichaje ⭐" ;;   # Fable y futuros: el fichaje estrella
    esac
    [ "$C26_EMOJI" = 0 ] && c26_lineup="${c26_lineup/⭐/*}"
}

# ── Tablilla de cambio: detecta cambio de modelo entre renders ─────────────
# Guarda el modelo del render anterior en C26_ST_FILE; si cambia, muestra
# la tablilla "Sale X, entra Y" durante 6 segundos.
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
        # Cambio detectado ahora mismo: registrar y arrancar la tablilla
        prev_from="$prev"; prev_ts=$now
    fi
    printf '{"model":"%s","swap_from":"%s","swap_ts":%s}\n' \
        "$model" "$prev_from" "$prev_ts" >"${C26_ST_FILE}.tmp" 2>/dev/null \
        && mv "${C26_ST_FILE}.tmp" "$C26_ST_FILE" 2>/dev/null
    age=$(( now - prev_ts ))
    if [ -n "$prev_from" ] && [ "$prev_from" != "$model" ] && [ "$age" -ge 0 ] && [ "$age" -lt 6 ]; then
        c26_swap="${C26_BGUALDA}${E_SWAP} Sale ${prev_from}, entra ${model}${C26_R}"
    fi
}

# ── Evento activo (lo escriben los hooks) ──────────────────────────────────
# Formato: {"event":"gol","ts":123,...}. Tolerante a fichero ausente/corrupto.
c26_evento() {
    c26_ev=""; c26_ev_age=0; c26_ev_verdict=""; c26_ev_n=0
    [ -f "$C26_EV_FILE" ] || return 0
    local ev ts
    ev=$(jq -r '.event // ""' "$C26_EV_FILE" 2>/dev/null) || return 0
    ts=$(jq -r '.ts // 0' "$C26_EV_FILE" 2>/dev/null)
    case "$ts" in ''|*[!0-9]*) ts=0 ;; esac
    c26_ev_age=$(( anim_s - ts ))
    local dur=6
    case "$ev" in
        gol|hidratacion) dur=8 ;;
        *)               dur=6 ;;
    esac
    if [ "$c26_ev_age" -ge 0 ] && [ "$c26_ev_age" -lt "$dur" ]; then
        c26_ev="$ev"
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

# ── Render principal ───────────────────────────────────────────────────────
barra_theme_render() {
    local cols wide=1
    cols=$(c26_cols)
    [ "$cols" -lt 110 ] && wide=0

    c26_minuto "$ctx_pct"
    c26_barra
    c26_alineacion
    c26_tablilla
    c26_evento

    local cab="${E_ESP} ${C26_BGUALDA}${E_STARS}${C26_R}"

    # Color del minuto según fase
    local cmin
    case "$c26_fase_min" in
        1) cmin="$C26_BVERDE" ;;
        2) cmin="$C26_BGUALDA" ;;
        *) cmin="$C26_BROJO" ;;
    esac
    local min_str
    if [ "$c26_fase_min" -eq 4 ]; then
        min_str="${cmin}min 106' ${E_FIRE}${C26_R}"
    elif [ "$c26_fase_min" -eq 3 ]; then
        min_str="${cmin}prórroga ${c26_min}'${C26_R}"
    else
        min_str="${cmin}min ${c26_min}'${C26_R}"
    fi

    # ── Eventos a pantalla completa (unos segundos y vuelve la normal) ─────
    case "$c26_ev" in
        gol)
            local conf; conf=$(c26_confeti)
            echo -e "${conf} ${C26_FONDO_ROJO}${C26_BGUALDA} ${E_BALL} ¡GOOOL! ESP 1-0 BUG ${E_CUP} ${C26_R} ${conf} ${cab}"
            return ;;
        hidratacion)
            echo -e "${cab} ${C26_BVERDE}${E_DROP} PAUSA DE HIDRATACIÓN (${min_str}${C26_BVERDE})${C26_R} · el partido se reanuda enseguida"
            return ;;
        segunda-parte)
            echo -e "${cab} ${C26_BGUALDA}${E_BALL} SEGUNDA PARTE${C26_R}: salta al campo la campeona · ${min_str} (${ctx_pct}%)"
            return ;;
        kickoff)
            echo -e "${cab} ${C26_BVERDE}${E_BALL} ¡Empieza el partido!${C26_R} ${E_SHIRT} ${c26_lineup}: ${model} · ${min_str}"
            return ;;
        var)
            case "$c26_ev_verdict" in
                ok)   echo -e "${cab} ${E_TV} VAR: ${C26_BVERDE}${E_BALL} ¡gol válido! (tests en verde)${C26_R}" ;;
                warn) echo -e "${cab} ${E_TV} VAR: ${C26_BGUALDA}${E_YEL} tarjeta amarilla (${c26_ev_n} avisos)${C26_R}" ;;
                fail) echo -e "${cab} ${E_TV} VAR: ${C26_BROJO}${E_RED} gol anulado (tests en rojo)${C26_R}" ;;
                *)    echo -e "${cab} ${E_TV} VAR revisando la jugada…" ;;
            esac
            return ;;
    esac

    # ── El portero (sentinel) ──────────────────────────────────────────────
    local portero
    case "$SNTL" in
        *ON*)
            if [ "${sntl_flagged:-0}" -gt 0 ]; then
                portero="${C26_BGUALDA}${E_ALERT} Córner en contra (⚑${sntl_flagged})${C26_R}"
            else
                portero="${C26_BVERDE}${E_GLOVE} Portería a cero${C26_R}"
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

    # ── Cuota semanal = fase del torneo ────────────────────────────────────
    local fase seg7d
    if   [ "$rl_7d" -ge 100 ]; then
        seg7d="${C26_BGUALDA}${E_CUP} Final jugada. Próximo torneo en ${rst_7d}${C26_R}"
    else
        if   [ "$rl_7d" -lt 25 ]; then fase="Grupos"
        elif [ "$rl_7d" -lt 45 ]; then fase="Octavos"
        elif [ "$rl_7d" -lt 65 ]; then fase="Cuartos"
        elif [ "$rl_7d" -lt 85 ]; then fase="Semis"
        else                           fase="LA FINAL"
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
