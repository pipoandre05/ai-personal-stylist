# ORIGEN — expo-native-ui

- Repositorio: https://github.com/expo/skills
- Commit: `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (carpeta `plugins/expo/skills/expo-native-ui`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-expo-native-ui.md`
- Veredicto: SOSPECHOSA
- Para quien: bots: Diseno y Constructor Movil

## Cambios respecto al original

1. Quitada la seccion final "Submitting Feedback" (el comando `feedback` del agent CLI enviaba datos del proyecto a Expo).
2. `npx --yes @expo/agent-cli@latest` pasa a `npx @expo/agent-cli@1.0.36` (sin `--yes`, version de `npm view` el 2026-11-29).
3. `npx --yes eas-cli@latest` pasa a `npx eas-cli@27.11.0` (sin `--yes`).
4. `references/webgpu-three.md`: versiones con `^` pasan a exactas (`react-native-wgpu@0.4.1`, `three@0.172.0`, `@react-three/fiber@9.4.0`, `wgpu-matrix@3.0.2`, `@types/three@0.172.0`, las minimas del original) y se quita `--legacy-peer-deps` (el original lo justificaba por Expo canary, que no se usa; ante ERESOLVE se propone a Felipe).
5. Agregada la nota: todo `eas build` requiere aprobacion explicita de Felipe (y el freno lo bloquea a los bots).
6. Gate para bots en `SKILL.md` (antes de "ONLY when using") y en `references/webgpu-three.md` ("Building"): un bot nunca corre `@expo/agent-cli dev --dev-client`, `prebuild`, `run:*`, `--eas` ni `eas build`; los propone a Felipe o a la sesion integradora. Con Expo Go solo `status`, `start` y `dev:stop`.
7. `webgpu-three.md`, "Locked Versions": los rangos `^` pasan a exactos, igual que el `npm install`.

## Versiones fijadas

- @expo/agent-cli 1.0.36
- eas-cli 27.11.0
- react-native-wgpu 0.4.1
- three 0.172.0
- @react-three/fiber 9.4.0
- wgpu-matrix 3.0.2
- @types/three 0.172.0

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
