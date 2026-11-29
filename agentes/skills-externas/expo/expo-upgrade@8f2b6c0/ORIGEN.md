# ORIGEN — expo-upgrade

- Repositorio: https://github.com/expo/skills
- Commit: `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (carpeta `plugins/expo/skills/expo-upgrade`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-expo-upgrade.md`
- Veredicto: SOSPECHOSA
- Para quien: SOLO sesion integradora, en cada upgrade de SDK

## Cambios respecto al original

1. Quitada la seccion final "Submitting Feedback" (el comando `feedback` del agent CLI enviaba datos del proyecto a Expo).
2. `npx --yes @expo/agent-cli@latest` pasa a `npx @expo/agent-cli@1.0.36` (sin `--yes`, version de `npm view` el 2026-11-29).
3. `expo@next` y `expo@latest` pasan a `expo@58.1.0` (SDK fijado del equipo: 58); no se instalan betas; la seccion de betas se reescribe.
4. `watchman watch-del-all` (global) pasa a `watchman watch-del "$PWD"` (solo este proyecto).
5. `prebuild --clean` ahora indica requerir aprobacion explicita de Felipe antes.
6. Antes de editar `AGENTS.md`/`CLAUDE.md` se muestra el diff a Felipe.
7. `references/new-architecture.md`: quitado `bunx xcobra ...` (paquete sin version, sin revisar); queda como "proponer a Felipe".
8. `references/react-navigation-to-expo-router.md`: `npx expo-codemod` pasa a `npx expo-codemod@58.0.2`.

## Versiones fijadas

- @expo/agent-cli 1.0.36
- expo 58.1.0
- expo-codemod 58.0.2

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
