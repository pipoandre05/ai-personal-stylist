# Skills del equipo movil

Mapa de las skills de Expo y Callstack que reciben los bots. Origen, commit, cambios y versiones fijadas de cada una:
`agentes/skills-externas/<origen>/<skill>@<sha7>/ORIGEN.md`. Protocolo para sumar o actualizar:
`agentes/skills-externas/README.md`. Auditoria: `audit/README.md`. Diseno y decision: `docs/movil/03-skills-y-equipo.md` §1.

Las copian a `.claude/skills/` de la Torre y de cada linea `agentes/scripts/preparar-carpetas.sh` (variable
`SKILLS_MOVIL`). Los bots no ven skills globales ni plugins.

## Que skill tiene cada bot

| Bot | Skills de Expo y Callstack |
|---|---|
| Constructor Movil | `expo-router`, `expo-data-fetching`, `expo-project-structure`, `expo-native-ui`, `expo-design-system`, `expo-animation`, `react-native-best-practices`, `react-native-testing` |
| Revisor | `expo-router`, `expo-project-structure`, `react-native-best-practices` |
| Diseno | `expo-native-ui`, `expo-design-system` |
| QA | `react-native-testing` |

La tabla es **orientativa**: `preparar-carpetas.sh` copia las 8 skills de bot a la Torre y a cada linea, asi que todos los bots pueden verlas. Lo que se hace cumplir es que las 3 skills de la sesion integradora nunca se copian. Productor y DevOps (Torre) no las usan; la carpeta de la Torre recibe las 8 porque las lineas se arman desde ella.

## Cuando se usa cada una

| Momento | Skills |
|---|---|
| Disenar una pantalla nativa | `ui-ux-pro-max --stack react-native` + `expo-native-ui` + `frontend-design` |
| Construir | `expo-router` / `expo-data-fetching` / `expo-project-structure` + `react-native-best-practices` + `test-driven-development` |
| Revisar | `react-native-best-practices` + `agent-security` + la lista de verificacion movil |
| Probar | `react-native-testing` + `testing-strategy` (movil) + humo 4b |
| Upgrade de SDK | `expo-upgrade`, solo la sesion integradora |

Criterios que se cruzan: `expo-animation` manda en la tecnica y `emil-design-eng` en el criterio; `expo-design-system`
respeta el `DESIGN.MD` (nunca un segundo sistema); para llamadas a Claude y contenido no confiable mandan `claude-api` y
`agent-security`, no `expo-data-fetching`.

## Solo la sesion integradora (nunca a un bot)

| Skill | Para que | Por que no va a un bot |
|---|---|---|
| `expo-web-to-native` | Guia de migracion de la PWA a nativo | Pedia instalaciones globales y relanzarse sola con `/goal`; el loop desatendido solo con aprobacion de Felipe |
| `expo-dev-client` | Development build y TestFlight | Usa `eas build`, `--submit` y `eas credentials`; los bots tienen EAS bloqueado |
| `expo-upgrade` | Subir de SDK | Toca el arbol completo de dependencias; se corre en cada upgrade con el SDK objetivo aprobado |

`preparar-carpetas.sh` se detiene con `NO HECHO` si una de estas tres aparece en `SKILLS_MOVIL`.

## Cuidados comunes de las copias

- Versiones exactas (`npx @expo/agent-cli@1.0.36`, `npx eas-cli@27.11.0`, SDK `expo@58.1.0`), sin `--yes`.
- Sin "Submitting Feedback". `eas build|submit|update|credentials` y `npx expo install` siguen bloqueados para los bots
  por el freno: las skills los mencionan, un bot los propone a Felipe.
- La copia de `ui-ux-pro-max` que reciben las carpetas del equipo se corrige con `sed` (RN deja de ser "this project's
  only tech stack"); la fuente no se toca.
