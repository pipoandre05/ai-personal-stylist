# ORIGEN — expo-project-structure

- Repositorio: https://github.com/expo/skills
- Commit: `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (carpeta `plugins/expo/skills/expo-project-structure`)
- Fecha de la copia: 2026-11-28
- Informe de auditoria: `audit/audit-skill-expo-project-structure.md`
- Veredicto: SEGURA
- Para quien: bots: Constructor Movil y Revisor

## Cambios respecto al original

1. Quitada la seccion final "Submitting Feedback" (el comando `feedback` del agent CLI enviaba datos del proyecto a Expo).
2. Sin otros cambios. Nota: propone `src/app` y `screens/`; la propia skill prohibe aplicarlo a un proyecto existente.

## Versiones fijadas

Ninguna (la skill no ejecuta paquetes externos).

El original queda visible en el commit `chore(skills): copia original de skills de expo y callstack fijadas`; el diff de la adaptacion es el commit siguiente.

## Volver a auditar

Volver a auditar si cambia el sha fijado. No se instalan plugins ni marketplaces: solo esta carpeta.
