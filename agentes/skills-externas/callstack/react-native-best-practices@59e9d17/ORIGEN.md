# ORIGEN — react-native-best-practices

- Repositorio: https://github.com/callstackincubator/agent-skills
- Commit: `59e9d17446a248b21d86f078fcd0bd2d36db1ca4` (carpeta `skills/react-native-best-practices`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-react-native-best-practices.md`
- Veredicto: SOSPECHOSA
- Para quien: bots: Constructor Movil y Revisor

## Cambios respecto al original

1. Quitado `POWER.md` (formato Kiro, no lo usa Claude Code; repetia las instrucciones de la CLI externa).
2. Quitadas todas las referencias a la CLI externa de dispositivos del original (SKILL.md y 11 archivos de `references/`: js-profile-react, js-react-compiler, js-memory-leaks, js-measure-fps, native-profiling, native-memory-leaks, native-view-flattening, native-measure-tti, bundle-analyze-app, bundle-analyze-js, bundle-r8-android; en js-memory-leaks, js-react-compiler y js-profile-react se reescribio o quito el texto sin dejar marca "Adaptacion local"): `js-profile-react.md` se reescribio para perfilar con React Native DevTools (Profiler); las notas "Use ... for evidence; install it ..." pasan a una nota de adaptacion local.
3. SKILL.md, Security Notes: agregada la regla local de no instalar CLIs ni ejecutar `npx` de herramientas externas sin version fijada y aprobacion de Felipe.
4. `js-react-compiler.md`: `npx react-compiler-healthcheck@latest` pasa a `@1.0.0` y "Always run" pasa a "Proponer a Felipe correrlo"; `babel-plugin-react-compiler@latest/@beta` pasa a `@1.0.0`; `react-compiler-runtime@latest/@beta` pasa a `@1.0.0`.
5. `native-turbo-modules.md`: `npx create-react-native-library@latest` (x3) pasa a `@0.64.0`.
6. `js-profile-react.md`: `npm install @callstack/inspector` y `npx inspector start` pasan a `@0.1.1`, solo con aprobacion de Felipe.
7. `npx` externos pasan a version exacta: `source-map-explorer@2.5.3` (SKILL.md y bundle-analyze-js.md), `expo-atlas@0.5.0`, `bundle-stats@4.23.1`, `bundle-phobia-cli@0.15.0`, `sharp-cli@6.1.0`. Flashlight (CLI externa) pasa a "proponer a Felipe".
8. Quedaban `grep -r` en `native-android-16kb-alignment.md` y `bundle-barrel-exports.md`: pasan a `rg -n`.

## Versiones fijadas

- react-compiler-healthcheck 1.0.0
- create-react-native-library 0.64.0
- babel-plugin-react-compiler 1.0.0
- react-compiler-runtime 1.0.0
- @callstack/inspector 0.1.1
- source-map-explorer 2.5.3
- expo-atlas 0.5.0
- bundle-stats 4.23.1
- bundle-phobia-cli 0.15.0
- sharp-cli 6.1.0

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
