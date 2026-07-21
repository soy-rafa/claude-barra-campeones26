# La Barra, Edición Campeones del Mundo 🇪🇸⭐⭐

Tema de statusline para Claude Code que celebra el Mundial 2026 (1-0 a Argentina, gol de Ferran en el 106'). La barra no se viste de España: juega como España. Cada métrica real se traduce a lenguaje de partido sin perder el dato.

## Qué hace

Cada evento tiene 16 variaciones de mensaje (elegidas por el timestamp del evento) para que nunca se repita el mismo cántico dos tareas seguidas.

| Métrica real | En el tema (homenaje a hechos reales de la final) |
|---|---|
| Modelo | Alineación: Opus "Once de gala", Sonnet "Titular", Haiku "La Perla (19)" (Lamine), otros "Fichaje ⭐". Cambio de modelo: tablilla 🔁; con contexto >80%, "como Nico en el 98'" |
| % de contexto | Minuto de partido: 0-45' primera parte (césped), 46-90' segunda (gualda), prórroga en rojo y "min 106' 🔥 el minuto de Ferran" en zona crítica |
| Compactación | 💧 PAUSA DE HIDRATACIÓN, con el cántico "Cucurella se come una paella" 🥘 entre las 16 variaciones |
| Ventana 5h agotada | ⏱ "La Roja vuelve en 1h 58m" (tiempo real de reset) |
| Cuota semanal | Camino real del torneo: Grupos → Octavos (3-0 Austria) → Cuartos (1-0 Portugal) → Semis (2-0 Francia) → LA FINAL (vs Argentina). Al 100%: 🏆 "Rodri levanta la Copa" |
| Sentinel de seguridad | Unai Simón: 🧤 "Unai: imbatido N'" (minutos de sesión sin alertas); pasa de 650' y bate el récord de Zenga, como en el Mundial. Alerta → 🚨 córner en contra. OFF → 🥅 sin portero |
| Fin de tarea (hook Stop) | ⚽ ¡GOOOL DE FERRAN! con confeti, sonido y marcador acumulado del día: ESP N-0 BUG (N = tareas terminadas hoy) |
| Tests/lint (PostToolUse) | 📺 VAR: verde = gol válido; warnings = 🟨 amarilla; DOS amarillas seguidas = 🟥 expulsión (como Enzo en el 92'); tests rojos = 🟥 gol anulado, pisotón de Merino (el de Nico en el 105') |
| /clear o compactado | ⚽ SEGUNDA PARTE al arrancar |
| Rama git | main = 🏟 MetLife, otras = 🎽 entreno (solo en terminal ancho) |

## Instalación

1. La barra con capa de temas vive en `~/barra/barra.sh` y el tema en `~/barra/themes/campeones26.sh`. Sin tema activo, la salida es idéntica a la barra original.
2. En `~/.claude/settings.json`: apuntar `statusLine.command` a `~/barra/barra.sh` y añadir los hooks de `settings_hooks_snippet.json` a los arrays existentes (no reemplazan nada; son no-op con el tema apagado).

## Activar y desactivar

- **Activar**: `BARRA_THEME=campeones26` en el bloque `env` de settings.json (o `echo campeones26 > ~/.claude/barra_theme`).
- **Volver al tema por defecto**: quitar la variable (o borrar `~/.claude/barra_theme`). No hace falta tocar nada más: la barra vuelve a ser exactamente la de siempre.
- **Sonido off**: `BARRA_GOL_SOUND=off`.
- **Sonido de gol propio**: dejar un `gol.mp3` (o `.wav`/`.aiff`) en `~/barra/themes/`. Sin él, usa un sonido de sistema en macOS y silencio en Linux.

## Grabar el reel

```bash
cd ~/barra && ./demo_reel.sh 4     # 4 = segundos entre estados
```

Recorre de una pasada: arranque, minuto 30, hidratación, segunda parte, tablilla de cambio, prórroga (106'), ventana agotada y el gol con sonido. Grabar en terminal ancho (>110 columnas) para ver todos los guiños.

## Notas técnicas

- Sin llamadas de red. Ficheros de estado en `/tmp` (`barra26_event.json`, `barra26_state.json`), tolerantes a no existir.
- Truecolor (#AA151B / #F1BF00) con fallback a 256 colores; emojis con fallback de texto si el locale no es UTF-8.
- Terminal estrecho (<110 col): versión corta automática.
- Legal: solo bandera, colores y emojis genéricos. Sin escudos RFEF, marcas FIFA ni mascota.
