# ORIGEN — react-native-testing

- Repositorio: https://github.com/callstackincubator/agent-skills
- Commit: `59e9d17446a248b21d86f078fcd0bd2d36db1ca4` (carpeta `plugins/vendored/.agents/skills/react-native-testing`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-react-native-testing.md`
- Veredicto: SEGURA
- Para quien: bots: Constructor Movil y QA

## Cambios respecto al original

1. Sin cambios de contenido, salvo una linea de origen y sha al inicio del `SKILL.md` (lo pide el informe de auditoria).
2. Solo se copio esta carpeta: NO se instalo el plugin `testing-react-native-apps` (arrastra `agent-device` y `dogfood` sin auditar) ni el marketplace. Es una copia vendorizada de callstack/react-native-testing-library; no existe copia canonica en `skills/` del repo.

## Versiones fijadas

Ninguna (la skill no ejecuta paquetes externos).

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
