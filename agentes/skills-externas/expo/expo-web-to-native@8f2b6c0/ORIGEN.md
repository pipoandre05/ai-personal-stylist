# ORIGEN — expo-web-to-native

- Repositorio: https://github.com/expo/skills
- Commit: `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (carpeta `plugins/expo/skills/expo-web-to-native`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-expo-web-to-native.md`
- Veredicto: SOSPECHOSA
- Para quien: SOLO sesion integradora. Nunca a un bot.

## Cambios respecto al original

1. Quitada la seccion final "Submitting Feedback" (el comando `feedback` del agent CLI enviaba datos del proyecto a Expo).
2. `npx --yes @expo/agent-cli@latest` pasa a `npx @expo/agent-cli@1.0.36` (sin `--yes`, version de `npm view` el 2026-11-29).
3. Marca "Solo sesion integradora. Nunca a un bot." al inicio del `SKILL.md`.
4. Quitado el autolanzamiento del loop `/goal` (SKILL.md y `references/run-as-goal.md`): un loop desatendido solo con aprobacion explicita de Felipe. Corregida la ruta de `run-as-goal.md` a la ruta local.
5. `references/verify-on-device.md`: quitada la seccion de instalacion (`npm i -g agent-browser`, `npm i -g @swmansion/argent`, `agent-browser install` que descarga Chrome); `agent-browser` 0.45.0 y `@swmansion/argent` 0.35.0 quedan como opcionales, solo con `npx <paquete>@<version>` y aprobacion de Felipe. Quitado "no caer a capturas manuales": se usan las herramientas ya aprobadas (Browser pane, Playwright, simulador).
6. `verify-on-device.md`: `agent-browser ...` y `argent run ...` pasan a `npx agent-browser@0.45.0 ...` y `npx @swmansion/argent@0.35.0 run ...`.

## Versiones fijadas

- @expo/agent-cli 1.0.36
- agent-browser 0.45.0 (opcional)
- @swmansion/argent 0.35.0 (opcional)

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
