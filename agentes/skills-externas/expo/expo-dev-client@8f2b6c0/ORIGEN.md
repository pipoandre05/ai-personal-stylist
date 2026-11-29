# ORIGEN — expo-dev-client

- Repositorio: https://github.com/expo/skills
- Commit: `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (carpeta `plugins/expo/skills/expo-dev-client`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-expo-dev-client.md`
- Veredicto: SOSPECHOSA
- Para quien: SOLO sesion integradora (nunca a un bot: los bots tienen EAS bloqueado)

## Cambios respecto al original

1. Quitada la seccion final "Submitting Feedback" (el comando `feedback` del agent CLI enviaba datos del proyecto a Expo).
2. `npx --yes @expo/agent-cli@latest` pasa a `npx @expo/agent-cli@1.0.36` (sin `--yes`, version de `npm view` el 2026-11-28).
3. `npx --yes eas-cli@latest` pasa a `npx eas-cli@27.11.0` (sin `--yes`).
4. El comando de TestFlight ya no lleva `--submit` por defecto; se agrega la advertencia de que enviar a App Store Connect requiere aprobacion explicita de Felipe.
5. `eas credentials` solo con aprobacion de Felipe (nota agregada).

## Versiones fijadas

- @expo/agent-cli 1.0.36
- eas-cli 27.11.0

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
