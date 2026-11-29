# Equipo de bots de Estilo — guía operativa

Siete bots en OpenMausBot construyen la **interfaz** (web y app nativa, dos líneas) de ai-personal-stylist contra el asesor simulado, sin
aprobación tuya por historia. Diseño completo, evidencia y riesgos: `docs/superpowers/plans/2026-11-14-equipo-mausbot.md`.

| Bot | Carpeta | Hace |
|---|---|---|
| Productor Estilo | `…/ai-personal-stylist-torre` | elige y abre historias, arma las conversaciones, decide, te escala solo dudas funcionales |
| Diseño Estilo | `…/ai-personal-stylist-linea-1` | maqueta (validada por Opus) y revisión visual |
| Constructor Estilo | `…/ai-personal-stylist-linea-1` | construye y conversa con Revisor, QA y Diseño hasta que aprueban |
| Constructor Móvil Estilo | `…/ai-personal-stylist-linea-2` | construye la app nativa (`mobile/`, ramas `equipo/mob-*`) y conversa con Revisor, QA y Diseño |
| Revisor Estilo | `…/ai-personal-stylist-linea-1` | revisa la rama y firma VEREDICTO sobre un sha |
| QA Estilo | `…/ai-personal-stylist-linea-1` | humo a 390 px contra el asesor simulado y firma VEREDICTO |
| DevOps Estilo | `…/ai-personal-stylist-torre` | rama, PR, merge por condiciones, vigila `main`, revierte |

## 1. Cómo le hablas al equipo

Solo al **Productor Estilo** (su conversación o la sala "Estilo — taller"). Ejemplos:

- "Arranca UI-1" · "Después de UI-2 va UI-4" · "Estado" · "Para UI-3: la paleta va antes que el look".
- Cuando te llegue una `DUDA FUNCIONAL · <id>`: responde con la letra y, si quieres, una frase. El equipo siguió con lo demás mientras tanto.
- Cuando te llegue un `PEDIDO A LA INTEGRADORA`: es algo fuera de la frontera (tipo, asesor simulado, dependencia). Lo haces en tu sesión integradora y le avisas al Productor.
- Después de cada merge te llega `MERGEADO · <id>` con qué mirar en el teléfono. No tienes que aprobar nada.

## 2. Cómo ves en qué está

1. La sala "Estilo — taller": el Productor publica el inicio y el cierre de cada historia.
2. `bash agentes/torre/scripts/estado.sh` desde cualquier terminal (o "/torre estado" a DevOps): pausa, línea, PRs `equipo/*`, CI de `main`.
3. El hilo de la historia: `docs/superpowers/hilos/<id>.md` en la línea (toda la conversación entre bots, con veredictos).
4. `…/ai-personal-stylist-torre/.torre/bitacora.md`: cada acción de DevOps.
5. Consumo: `~/.openmausbot/usage/<año-mes>.jsonl` (campos `botName`, `model`, `costUsd`, `input`, `cachedInput`, `output`). Por bot en el día:
   `jq -r 'select(.botName|test("Estilo$")) | [.at[0:10], .botName, .model, .costUsd] | @tsv' ~/.openmausbot/usage/2026-11.jsonl | awk -F'\t' '{s[$1" "$2]+=$4} END {for (k in s) printf "%s  US$ %.2f\n", k, s[k]}' | sort`

## 3. Cómo lo detienes

| Qué quieres | Cómo |
|---|---|
| Que nadie empiece nada ni se mergee nada | `touch /Users/pipoandre/Documents/claude.nosync/ai-personal-stylist-torre/.torre/PAUSA` — los SOUL la respetan y `condiciones-merge.sh` no deja mergear |
| Frenar el merge de un PR puntual | etiqueta `equipo:pausa` en el PR |
| Parar un turno que está corriendo | botón de detener en la conversación del bot en la app |
| Cortar en seco a un bot | detener su turno y bajarlo a "Pregúntame primero" (Ask): desde ahí cada herramienta pide tarjeta. La app tiene una bajada de emergencia a Ask que corta el turno (`isEmergencyApprovalDowngrade`, `shared/approval-mode.js`), pero no verifiqué que se dispare al bajarlo a mano |
| Apagar lo automático | desactivar las rutinas "Avanzar el equipo" (Productor) y "Vigilar main" (DevOps) |
| Reanudar | `rm …/ai-personal-stylist-torre/.torre/PAUSA` y decirle al Productor "sigue" |

Nada corre con el Mac dormido. Si `main` queda roja y el revert automático no basta, te llega directo.

## 4. La segunda línea (app nativa, ya definida)

La línea 2 es la app nativa: ids `mob-e<n>-h<nn>`, ramas `equipo/mob-*`, bot Constructor Móvil. Pasos, en tu sesión integradora:

1. `bash agentes/scripts/preparar-carpetas.sh --linea 2`: crea `…/ai-personal-stylist-linea-2` (worktree de la Torre), marcador `.equipo-mausbot`, hooks, `web/.env.local` mínimo (solo `NEXT_PUBLIC_*` y `AI_MODE=mock`), `npm ci` y las skills de Expo y Callstack en `.claude/skills/`. Antes, `--ensayo --sin-npm --linea 2` muestra lo que haría. Las skills `expo-web-to-native`, `expo-dev-client` y `expo-upgrade` son solo tuyas: nunca llegan a un bot.
2. Importa el equipo (`ai-personal-stylist.mausteam.json`, 7 miembros) y configura **Constructor Móvil Estilo** con `agentes/configuracion-bots.json`: carpeta `…-linea-2`, Sonnet 5.5, esfuerzo high, aprobación full, sin MCP; súmalo a la sala. Revisor, QA y Diseño no se duplican: atienden las dos líneas y reciben la carpeta en cada encargo.
3. Compila el development build fuera de `~/Documents` (iCloud impide compilar iOS): en `~/Developer/ai-personal-stylist`, con `eas`/`expo run` (los bots lo tienen frenado). QA lo instala en el simulador con `xcrun simctl install booted <ruta>` (receta 4b de `estilo-equipo`).
4. Abre la historia: `/torre rama mob-e1-h01 <slug> "<título>" --linea 2` (DevOps). La línea 1 sigue libre para `ui-*` en paralelo (archivos disjuntos; merge en el orden de sus dependencias).
5. CI: un PR que toca `mobile/` o `packages/` exige `verify-mobile` en verde; `web/` o `packages/`, `verify` (`condiciones-merge.sh`).
6. Publicar en tiendas y OTA a producción son tuyos: ningún bot lo hace.

## 5. Qué hay en `agentes/`

| Ruta | Qué es |
|---|---|
| `bots/<rol>/SOUL.md`, `bots/_comun.md` | instrucciones de cada bot; el bloque común sale de `_comun.md` |
| `ai-personal-stylist.mausteam.json` | archivo de equipo para importar (formato `openmaus.team` v2) |
| `configuracion-bots.json` | lo que el archivo de equipo no transporta: modelo, esfuerzo, carpeta, aprobación, sala, rutinas |
| `scripts/exportar-equipo.py` | regenera SOUL y JSON (`--verificar` para comprobar) |
| `scripts/verificar-frontera.sh` (+ test) | frontera de archivos del equipo |
| `scripts/condiciones-merge.sh` (+ test) | las 7 condiciones objetivas de merge |
| `scripts/hilo.sh` | el hilo de conversación por historia, append-only, con tope de vueltas |
| `scripts/preparar-carpetas.sh` | crea el clon de la Torre y la línea (`--linea <n>`, tiene `--ensayo`) |
| `torre/` | skill `/torre` de DevOps, propuesta lista para copiar (la copia `preparar-carpetas.sh`) |
| `skills/estilo-equipo/` | protocolo común: encargos, hilo, veredictos, humo (4a web, 4b móvil), maqueta, escalamiento |
| `propuesta-settings/` | `settings.json` y `hooks/freno.sh` (+ test) para `.claude/`; `ci-frontera.yml` para la CI |

Pruebas: `bash agentes/scripts/test-verificar-frontera.sh` · `bash agentes/scripts/test-condiciones-merge.sh` ·
`bash agentes/propuesta-settings/hooks/test-freno.sh` · `python3 -I agentes/scripts/exportar-equipo.py --verificar`.
