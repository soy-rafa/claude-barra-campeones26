# La Barra de los Campeones 🇪🇸⭐⭐

Statusline (barra de estado) para [Claude Code](https://claude.com/claude-code) que celebra el Mundial 2026: España 1-0 Argentina, gol de Ferran en el 106'. La barra no se viste de España: juega como España. Cada métrica real se traduce a lenguaje de partido **sin perder ni un dato**, y además te trae los titulares del fútbol de verdad, cada día, sin gastar un token de IA.

## Qué hace

| Métrica real | En el tema (homenaje a hechos reales de la final) |
|---|---|
| Modelo activo | Alineación: Opus "Once de gala", Sonnet "Titular", Haiku "La Perla (19)" (Lamine), otros "Fichaje ⭐". Cambio de modelo: tablilla 🔁; con contexto >80%, "como Nico en el 98'" |
| % de contexto | Minuto de partido: 0-45' primera parte (césped), 46-90' segunda (gualda), prórroga en rojo y "min 106' 🔥 el minuto de Ferran" en zona crítica |
| Tokens | ⚽ toques (tiki-taka) |
| Duración de sesión | ⏱ posesión |
| Ventana de uso 5h | "Ventana 5h: X% usado (reset en Nh)". Agotada: "La Roja vuelve en 1h 58m" |
| Cuota semanal | "Semana: X% usado (reset en Nd)" + fase del torneo como guiño de progreso: Grupos → Octavos → Cuartos → Semis → LA FINAL. Al 100%: 🏆 "Rodri levanta la Copa" |
| Seguridad ([mcp-sentinel](https://github.com/soy-rafa/claude-mcp-sentinel)) | Unai Simón: "Seguridad OK (Unai imbatido N')"; pasa de 650' y bate el récord de Zenga. Avisos → 🚨 córners en contra |
| Fin de tarea (hook Stop) | ⚽ ¡¡GOOOOOL!! animado con confeti, sonido y marcador del día: ESP N-0 BUG |
| Tests/lint (PostToolUse) | 📺 VAR: verde = gol válido; warnings = 🟨; dos amarillas seguidas = 🟥 expulsión (como Enzo en el 92'); tests rojos = gol anulado (el de Nico en el 105') |
| Mascota | Clawd con la camiseta de la Roja al principio de la barra |

### Noticias reales de fútbol (cero IA, cero tokens)

- Cada 25 s la barra alterna: 15 s con un titular real de prensa y 10 s con tus datos.
- Los titulares salen del RSS público de Google News, descargados **una vez al día** en segundo plano (un simple `curl`, sin APIs de pago, sin modelos, titulares literales).
- Clicables (Cmd+clic) en iTerm2, WezTerm, Kitty o Ghostty. Terminal.app de Apple no soporta hipervínculos.
- Configurable por país/idioma/consulta en `~/.claude/barra_news.conf` (se crea solo con ejemplos: Inglaterra, Argentina, Francia...). Al editarlo, la barra refresca sola.

### Contador del Mundial 2030

📅 Días que faltan para el próximo Mundial en España (13 de junio de 2030, primer día de partidos en las sedes principales). Fecha configurable en el mismo conf.

### Responsive

Lee el ancho real del terminal: una línea en pantallas muy anchas, dos líneas en medianas, dos compactas en estrechas. Nunca se corta, nunca pierde datos.

## Instalación (3 pasos)

1. Clona en `~/barra`:
   ```bash
   git clone https://github.com/soy-rafa/claude-barra-campeones26.git ~/barra
   ```
2. En `~/.claude/settings.json`, apunta la statusline a la barra (el `refreshInterval` hace que las animaciones se muevan también en reposo):
   ```json
   "statusLine": {
     "type": "command",
     "command": "~/barra/barra.sh",
     "refreshInterval": 1
   }
   ```
   y añade los hooks de `settings_hooks_snippet.json` a tus arrays de hooks (no reemplazan nada; son no-op con el tema apagado).
3. Activa el tema:
   ```bash
   echo campeones26 > ~/.claude/barra_theme
   ```

Requisitos: macOS o Linux, `bash` 3.2+, `jq`, `python3` (de serie en macOS). Reinicia la sesión de Claude Code y a jugar.

## Apagar y encender

- **Volver a la barra normal**: `rm ~/.claude/barra_theme` (la salida vuelve a ser una statusline clásica, sin tema).
- **Sonido de gol off**: `BARRA_GOL_SOUND=off`. Sonido propio: deja un `gol.mp3` en `~/barra/themes/`.
- **Noticias off**: `BARRA_NO_NEWS=1`. Ver una noticia ya: `touch /tmp/barra26_news_demo` (60 s de demo).

## Grabar tu propio reel

```bash
cd ~/barra && ./demo_reel.sh 4     # recorre todos los estados, 4 s por estado
```

## Notas técnicas

- El render no hace llamadas de red nunca; la descarga de noticias corre aparte, en segundo plano, con lock y escritura atómica.
- Titulares y datos externos se sanean antes de pintarse (sin inyección de secuencias en tu terminal).
- Truecolor con fallback a 256 colores; emojis con fallback de texto si el locale no es UTF-8.
- Estado por sesión en `/tmp`, tolerante a ficheros ausentes o corruptos.
- Legal: solo bandera, colores y emojis genéricos. Sin escudos RFEF, marcas FIFA ni imágenes de jugadores.

## Licencia

MIT. Hecha con ⚽ por [@soy-rafa](https://github.com/soy-rafa).
