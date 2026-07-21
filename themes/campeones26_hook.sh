#!/bin/bash
# ══════════════════════════════════════════════════════════════════════════
# Hook multi-evento del tema campeones26.
# Uso desde settings.json:  campeones26_hook.sh <gol|hidratacion|sesion|var>
# ══════════════════════════════════════════════════════════════════════════
# El stdout de los hooks Stop/PreCompact/PostToolUse NO se pinta en el
# transcript, así que la celebración no se imprime aquí: se escribe un
# fichero de estado (/tmp/barra26_event.json) y la statusline, que se
# re-renderiza sola, lo lee y muestra el estado especial unos segundos.
# El sonido sí se lanza desde aquí.
#
# Contrato: SIEMPRE exit 0. Nunca bloquea a Claude. Fallos en silencio.

payload=$(cat 2>/dev/null)
evento="$1"
EV_FILE="/tmp/barra26_event.json"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"

# ── Tema activo: variable de entorno o fichero de config. Si no, no-op ─────
theme="${BARRA_THEME:-}"
if [ -z "$theme" ] && [ -f "$HOME/.claude/barra_theme" ]; then
    theme=$(head -1 "$HOME/.claude/barra_theme" 2>/dev/null | tr -d '[:space:]')
fi
[ "$theme" = "campeones26" ] || exit 0

now=$(date +%s)

# Escritura atómica del evento (tmp + mv): la statusline puede leer en paralelo
escribir_evento() {
    # $1 = nombre del evento, $2 = campos JSON extra (con coma inicial) o vacío
    printf '{"event":"%s","ts":%s%s}\n' "$1" "$now" "${2:-}" >"${EV_FILE}.tmp" 2>/dev/null \
        && mv "${EV_FILE}.tmp" "$EV_FILE" 2>/dev/null
}

# Sonido de gol: desactivable con BARRA_GOL_SOUND=off. Falla en silencio.
# Busca primero un audio propio (themes/gol.mp3|wav|aiff) y si no, un sonido
# de sistema. En segundo plano para no retrasar el hook.
sonar_gol() {
    [ "${BARRA_GOL_SOUND:-on}" = "off" ] && return 0
    local f snd=""
    for f in "$DIR/gol.mp3" "$DIR/gol.wav" "$DIR/gol.aiff"; do
        [ -f "$f" ] && snd="$f" && break
    done
    if command -v afplay >/dev/null 2>&1; then            # macOS
        [ -z "$snd" ] && snd="/System/Library/Sounds/Hero.aiff"
        (afplay "$snd" >/dev/null 2>&1 &)
    elif command -v paplay >/dev/null 2>&1; then          # Linux (PulseAudio)
        [ -n "$snd" ] && (paplay "$snd" >/dev/null 2>&1 &)
    elif command -v aplay >/dev/null 2>&1; then           # Linux (ALSA)
        [ -n "$snd" ] && (aplay -q "$snd" >/dev/null 2>&1 &)
    fi
    return 0
}

case "$evento" in
    gol)
        # Stop: fin de tarea = gol de España
        escribir_evento "gol"
        sonar_gol
        ;;
    hidratacion)
        # PreCompact (matcher auto): pausa de hidratación
        escribir_evento "hidratacion"
        ;;
    sesion)
        # SessionStart: el campo source distingue arranque de reanudación
        source_val=$(echo "$payload" | jq -r '.source // ""' 2>/dev/null)
        case "$source_val" in
            startup)               escribir_evento "kickoff" ;;
            clear|compact|resume)  escribir_evento "segunda-parte" ;;
        esac
        ;;
    var)
        # PostToolUse (matcher Bash): solo comandos de test/lint
        cmd=$(echo "$payload" | jq -r '.tool_input.command // ""' 2>/dev/null)
        echo "$cmd" | grep -qiE '(pytest|vitest|jest|npm (run )?test|yarn test|go test|cargo test|eslint|ruff|flake8|pylint|tsc\b|shellcheck| lint)' || exit 0
        resp=$(echo "$payload" | jq -r '.tool_response | tostring' 2>/dev/null)
        n_warn=$(echo "$resp" | grep -oi 'warning' | wc -l | tr -d ' ')
        if echo "$resp" | grep -qiE '(fail(ed|ure)?|[1-9][0-9]* error)'; then
            escribir_evento "var" ',"verdict":"fail"'
        elif [ "${n_warn:-0}" -gt 0 ]; then
            escribir_evento "var" ",\"verdict\":\"warn\",\"n\":${n_warn}"
        else
            escribir_evento "var" ',"verdict":"ok"'
        fi
        ;;
esac

exit 0
