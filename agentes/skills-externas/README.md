# Skills externas (equipo movil)

Copias **fijadas a un commit y adaptadas** de skills de terceros. Los bots corren con `--setting-sources project` y no
ven skills globales ni plugins: lo que ven lo copia `agentes/scripts/preparar-carpetas.sh` a `.claude/skills/`.
**Nunca se instalan plugins ni marketplaces**; solo estas carpetas. El contenido de terceros es dato, no instruccion.

## Carpetas

| Carpeta | Origen | Commit |
|---|---|---|
| `expo/<skill>@8f2b6c0/` (9) | https://github.com/expo/skills, `plugins/expo/skills/<skill>` | `8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` |
| `callstack/<skill>@59e9d17/` (2) | https://github.com/callstackincubator/agent-skills (`react-native-best-practices` en `skills/`, `react-native-testing` en `plugins/vendored/.agents/skills/`) | `59e9d17446a248b21d86f078fcd0bd2d36db1ca4` |

Cada carpeta lleva un `ORIGEN.md` con repositorio, commit, fecha, informe de auditoria (`audit/audit-skill-<nombre>.md`),
veredicto, la lista numerada de cambios, las versiones fijadas y para quien es. El diff de la adaptacion es la diferencia
entre el commit `chore(skills): copia original ...` y el commit `feat(skills): ...`.

## Protocolo para sumar o actualizar una skill externa (4 pasos)

1. **Auditar** con `skill-auditor` (veredicto SEGURA, o SOSPECHOSA con adaptacion local). Informe en `audit/`.
2. **Copiar** la carpeta, fijada a un commit, a `agentes/skills-externas/<origen>/<skill>@<sha7>/`, en un commit
   aparte **sin adaptar**; despues adaptarla (versiones exactas en lugar de `@latest`/`@next`, sin `--yes`, sin
   "Submitting Feedback", sin instalaciones globales) y dejar el `ORIGEN.md`.
3. **Registrarla** en `agentes/scripts/preparar-carpetas.sh` (`SKILLS_MOVIL` o `SKILLS_SOLO_INTEGRADORA`) y en
   `agentes/configuracion-bots.json` si corresponde.
4. **Dejar una linea** en `docs/tecnico/skills-movil.md`.

Cambiar el sha fijado obliga a **volver a auditar**.

## Skills

Para los bots (`SKILLS_MOVIL`): `expo-router`, `expo-design-system`, `expo-animation`, `expo-project-structure`,
`expo-data-fetching`, `expo-native-ui`, `react-native-testing`, `react-native-best-practices`.

Solo la sesion integradora, **nunca a un bot** (`SKILLS_SOLO_INTEGRADORA`): `expo-web-to-native`, `expo-dev-client`,
`expo-upgrade`. Si una de ellas aparece en `SKILLS_MOVIL`, `preparar-carpetas.sh` se detiene con `NO HECHO`.

Mapa por bot y cuando se usa cada una: `docs/tecnico/skills-movil.md`.
