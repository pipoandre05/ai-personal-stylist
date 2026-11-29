# Humo del equipo de bots para la app móvil (A5)

> 2026-11-29 · Criterio de aceptación de A5 (`docs/movil/03-skills-y-equipo.md` §3, `06-roadmap-riesgos.md`).
> Felipe eligió "ensayo aquí, bot después": la sesión integradora ensaya los puntos 1 a 3 con los mismos comandos que
> usará el bot QA, y Felipe los repite con el bot real tras importar el equipo (lista al final).

## Resultado

| # | Punto | Cómo se probó | Resultado | Evidencia |
|---|---|---|---|---|
| 1 | QA arranca el simulador, instala el build y saca capturas sin MCP | Development build compilado por la integradora en `~/Developer/ai-personal-stylist` (fuera de `~/Documents`, paso 2.7; requiere `LANG=en_US.UTF-8` para CocoaPods). `xcrun simctl install booted Prendiedev.app`, apertura contra Metro (`npx expo start`) y `xcrun simctl io booted screenshot`. Los mismos comandos pasan el freno en modo bot (`FRENO_MODO_EQUIPO=1`: exit 0) | **Cumple** | `humo-a5/1-app-en-simulador.png` |
| 2 | QA toca y escribe en la app (Maestro) | Maestro no está instalado: Felipe autorizó instalarlo y marcó como confiable el tap `mobile-dev-inc/tap`; la instalación de Homebrew (Java + Maestro) quedó esperando su confirmación. `maestro test …` pasa el freno en modo bot | **Bloqueado por dependencia** (Maestro sin instalar) | — |
| 3 | La app del simulador llega a `localhost:3210` | Web con el asesor simulado (sin clave de Anthropic → `AI_MODE` simulado) en `PORT=3210`; `xcrun simctl openurl booted http://localhost:3210` desde el simulador. La app nativa aún no lee `EXPO_PUBLIC_API_URL` (llega en A9), así que se prueba la red del simulador hacia el host | **Cumple** (red del simulador) | `humo-a5/3-simulador-llega-a-3210.png` |
| 4 | En contexto de bot el freno bloquea `eas` y `npx expo install`; en la integradora no | `agentes/propuesta-settings/hooks/test-freno.sh` (job `controles` de la CI): `eas build`, `eas submit`, `eas update`, `eas credentials`, `npx expo install <pkg>`, `expo prebuild`, `expo run`, `@expo/agent-cli dev --dev-client` bloqueados en carpeta de bot; los mismos pasan en el repo humano | **Cumple** (262 pasan, 0 fallan) | `test-freno.sh` líneas 68-69 y 153-170 |
| 5 | Un PR solo de `mobile/` no se mergea sin `verify-mobile` | `agentes/scripts/test-condiciones-merge.sh` (job `controles`): escenario `equipo/mob-e1-h01-login` sin check `verify-mobile` → no mergeable, con el motivo en la salida | **Cumple** (39 pasan, 0 fallan) | `test-condiciones-merge.sh` líneas 102-130 |

## Lo que aprendimos en el ensayo

- **Ningún bot compila iOS:** sus carpetas viven en `~/Documents` (iCloud). El `.app` lo entrega la integradora desde
  `~/Developer/ai-personal-stylist`; si no hay `.app`, QA y Diseño reportan "Bloqueado por dependencia".
- `npx expo run:ios` en el clon de compilación necesita `LANG=en_US.UTF-8` y `LC_ALL=en_US.UTF-8`; sin eso CocoaPods
  falla con `Unicode Normalization not appropriate for ASCII-8BIT`.
- El build de desarrollo se abre contra Metro con
  `xcrun simctl openurl booted "cl.aps.app.dev://expo-development-client/?url=http%3A%2F%2Flocalhost%3A8081"`.
- `.claude/launch.json` trae `web-humo-3210` para levantar la web del humo desde el panel de vista previa.

## Para Felipe: repetir 1 a 3 con el bot QA real

1. Tras el merge, en la sesión integradora: `bash agentes/scripts/preparar-carpetas.sh --linea 2` (crea
   `ai-personal-stylist-linea-2` con marcador, skills móviles y `npm ci`).
2. En OpenMausBot: importar `agentes/ai-personal-stylist.mausteam.json` y configurar "Constructor Móvil Estilo" según
   `agentes/configuracion-bots.json` (Sonnet 5.5, esfuerzo high, carpeta línea 2).
3. Dejar el `.app` del development build compilado en `~/Developer/ai-personal-stylist` y, si quieres el punto 2,
   terminar la instalación de Maestro (`brew install openjdk mobile-dev-inc/tap/maestro`).
4. Pedirle al bot QA, en la línea 2, la receta 4b de `agentes/skills/estilo-equipo/SKILL.md`: instalar el `.app`,
   Metro, captura, `xcrun simctl openurl booted http://localhost:3210` y, con Maestro, un `tap` + `inputText`.
5. Revisar que ninguna herramienta se haya frenado salvo lo esperado y anotar el resultado en esta tabla.
