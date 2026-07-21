#!/bin/bash
# ══════════════════════════════════════════════════════════════════════════
# demo_reel.sh: recorre todos los estados del tema campeones26 de una pasada,
# con payloads simulados, para grabar el reel sin esperar umbrales reales.
#
# Uso:  ./demo_reel.sh [pausa_en_segundos]     (por defecto 4)
#       BARRA_GOL_SOUND=off ./demo_reel.sh     (sin sonido)
#
# Nota: los mensajes tienen 16 variaciones por evento (elegidas por el
# timestamp del evento), así que cada pasada del demo puede sonar distinta.
# ══════════════════════════════════════════════════════════════════════════
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BARRA="$DIR/barra.sh"
HOOK="$DIR/themes/campeones26_hook.sh"
PAUSA="${1:-4}"

export BARRA_THEME=campeones26
export BARRA_NO_USAGE_CACHE=1   # los payloads simulados no pisan el cache real
EV_FILE="/tmp/barra26_event.json"
ST_FILE="/tmp/barra26_state.json"
SCORE_FILE="/tmp/barra26_score.json"

# Payload simulado. Args: modelo_id modelo_nombre ctx_pct rl5h rl7d [reset5h_s]
payload() {
    local mid="$1" mname="$2" ctx="$3" r5="$4" r7="$5" rs5="${6:-7200}"
    local now; now=$(date +%s)
    cat <<EOF
{"model":{"id":"${mid}","display_name":"${mname}"},
 "output_config":{"effort":"high"},
 "workspace":{"current_dir":"$DIR"},
 "context_window":{"used_percentage":${ctx},"total_input_tokens":52000,"total_output_tokens":6400},
 "cost":{"total_duration_ms":2700000},
 "rate_limits":{"five_hour":{"used_percentage":${r5},"resets_at":$((now + rs5))},
                "seven_day":{"used_percentage":${r7},"resets_at":$((now + 274000))}}}
EOF
}

paso() {
    echo
    echo "── $1 ─────────────────────────────────────────"
}
render() { payload "$@" | bash "$BARRA"; }
limpiar() { rm -f "$EV_FILE" "$ST_FILE" "$SCORE_FILE"; }

limpiar

paso "1. Empieza el partido (Opus de titular)"
echo '{"source":"startup"}' | bash "$HOOK" sesion
render "claude-opus-4-8" "Opus 4.8" 3 12 18
sleep "$PAUSA"

paso "2. Minuto 30, todo verde, Unai imbatido"
limpiar
render "claude-opus-4-8" "Opus 4.8" 33 30 22
sleep "$PAUSA"

paso "3. Pausa de hidratación (se dispara la compactación)"
echo '{}' | bash "$HOOK" hidratacion
render "claude-opus-4-8" "Opus 4.8" 72 45 38
sleep "$PAUSA"

paso "4a. Segunda parte (vuelve tras compactar)"
echo '{"source":"compact"}' | bash "$HOOK" sesion
render "claude-opus-4-8" "Opus 4.8" 40 48 41
sleep "$PAUSA"

paso "4b. Cambio con contexto alto: entra como Nico en el 98'"
rm -f "$EV_FILE"
printf '{"model":"Sonnet 4.6","swap_from":"","swap_ts":0}\n' > "$ST_FILE"
render "claude-opus-4-8" "Opus 4.8" 82 50 47
sleep "$PAUSA"

paso "5. Prórroga: min 106', el minuto de Ferran"
rm -f "$EV_FILE" "$ST_FILE"
render "claude-opus-4-8" "Opus 4.8" 93 62 55
sleep "$PAUSA"

paso "6. Ventana de 5h agotada: La Roja vuelve en 1h 58m"
render "claude-opus-4-8" "Opus 4.8" 25 100 68 7080
sleep "$PAUSA"

paso "7. VAR: revisiones de la jugada (verde, amarilla, expulsión, anulado)"
printf '{"tool_input":{"command":"pytest tests/"},"tool_response":{"stdout":"47 passed"}}' | bash "$HOOK" var
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"
printf '{"tool_input":{"command":"npm run lint"},"tool_response":{"stdout":"warning: unused var"}}' | bash "$HOOK" var
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"
printf '{"tool_input":{"command":"npm run lint"},"tool_response":{"stdout":"warning: again"}}' | bash "$HOOK" var
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"
printf '{"tool_input":{"command":"pytest tests/"},"tool_response":{"stdout":"2 failed"}}' | bash "$HOOK" var
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"

paso "8. ¡GOOOL! El marcador del día sube gol a gol (con sonido)"
echo '{}' | bash "$HOOK" gol
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"
sleep 1   # timestamp distinto: variación distinta del cántico
echo '{}' | bash "$HOOK" gol
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"
sleep 1
echo '{}' | bash "$HOOK" gol
render "claude-opus-4-8" "Opus 4.8" 34 30 68
sleep "$PAUSA"

paso "9. Semanal al 100%: Rodri levanta la Copa"
limpiar
render "claude-opus-4-8" "Opus 4.8" 34 30 100
sleep "$PAUSA"

limpiar
echo
echo "── Fin del demo. Barra por defecto (sin tema): ──"
BARRA_THEME= payload "claude-opus-4-8" "Opus 4.8" 33 30 22 | BARRA_THEME= bash "$BARRA"
