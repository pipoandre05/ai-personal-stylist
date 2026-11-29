# A5 · Equipo de bots para la app móvil — plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dejar al equipo de bots de OpenMausBot listo para historias `MOB-*` en `mobile/` y `packages/`, sin cambiar el comportamiento web.

**Architecture:** La frontera gana un perfil (`web` | `movil`) inferido de la rama (`equipo/mob-*` → movil). El freno suma reglas solo en contexto de bot (EAS, `expo install|prebuild|run`) y corrige el falso positivo de `2>&1`. La Torre y el hilo aprenden la línea 2 y el rol `ConstructorMovil`. Los SOUL se extienden por secciones y se regeneran. Las skills auditadas se copian fijadas a su commit.

**Tech Stack:** bash 3.2 (macOS), Python 3 (`-I`) dentro del freno, jq, git, GitHub Actions, Expo SDK 58.

**Spec:** `docs/superpowers/specs/2026-11-28-equipo-movil-a5-design.md` (aprobado por Felipe el 2026-11-28). Leer junto con `docs/movil/03-skills-y-equipo.md` y `audit/README.md`.

## Global Constraints

- Scripts compatibles con bash 3.2; el freno falla cerrado (exit 2 ante cualquier duda).
- `.claude/hooks/freno.sh` y `agentes/propuesta-settings/hooks/freno.sh` quedan **byte a byte idénticos** (`cmp`).
- Perfil web = exactamente la frontera de hoy. Ningún caso actual de `test-verificar-frontera.sh`, `test-freno.sh` ni `test-condiciones-merge.sh` cambia de resultado.
- Patrón de id de historia, igual en todos lados: ERE `^(mob-e[0-9]+-h[0-9]+|[a-z][a-z0-9]*-[0-9]+)`; en Python `^(mob-e\d+-h\d+|[a-z][a-z0-9]*-\d+)` (la alternativa `mob` primero).
- Perfil de rama: quitar `refs/heads/`, `refs/remotes/origin/` y `origin/`; `equipo/mob-*` → `movil`; cualquier otra o vacía → `web`.
- Contexto de bot en el freno: `FRENO_MODO_EQUIPO=1`, o marcador `.equipo-mausbot` en la raíz, o basename de la raíz que calce `-torre$` o `-linea-[0-9]+$`.
- Ningún cambio en `web/`. Mensajes y comentarios en español. Commits Conventional en español sin tildes en el resumen, con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Skills fuente: `expo/skills@8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` (sha7 `8f2b6c0`) y `callstackincubator/agent-skills@59e9d17446a248b21d86f078fcd0bd2d36db1ca4` (sha7 `59e9d17`).
- Skills solo de la integradora, nunca a un bot: `expo-web-to-native`, `expo-dev-client`, `expo-upgrade`.
- Modelo del Constructor Móvil: `claude-sonnet-5-5`, esfuerzo `high`. No se toca el modelo de ningún otro bot.

## Review Focus

1. Un comando de integradora con `eas`/`expo install` en un worktree `.claude/worktrees/<x>` o en `~/Developer/ai-personal-stylist` debe **pasar** (el respaldo por nombre de carpeta no puede calzar ahí). → Task 3, casos de borde.
2. `cat web/.env.local 2>&1` y `cat web/.env.local 2>/dev/null` deben seguir **bloqueados** tras el arreglo de `2>&1`. → Task 3.
3. Un Revisor cuya carpeta es la línea 1 que escribe el hilo de la línea 2 (rama `equipo/mob-*`) debe pasar, y si escribe `mobile/src/x.tsx` en la línea 2 debe evaluarse con perfil móvil (pasa), no web. → Task 3.
4. `npx eas-cli@16.0.0 build` y `bunx eas build` en contexto de bot deben bloquearse igual que `eas build`. → Task 3.
5. `condiciones-merge.sh` con rama `equipo/mob-e1-h01-login`: debe sacar el id `mob-e1-h01` y leer `docs/superpowers/hilos/mob-e1-h01.md`. → Task 2.

---

### Task 1: Frontera con perfil web y móvil

**Files:**
- Modify: `agentes/scripts/verificar-frontera.sh`
- Test: `agentes/scripts/test-verificar-frontera.sh`

**Interfaces:**
- Produces: `verificar-frontera.sh [--perfil web|movil] [--rama <nombre>] [--base <ref>] [--repo <dir>] (<rama> | <A>...<B> | --ruta <ruta>)`. Salidas y códigos sin cambio (0 dentro, 1 fuera, 2 error). Perfil: `--perfil` gana; si no, de `--rama`; si no, de `<rama>` (modo rama); si no, de `git -C <repo> symbolic-ref --short HEAD` (modo `--ruta` y rango); si no, `web`. Imprime el perfil usado en la línea final (`OK (perfil movil): …`).
- Función interna `perfil_de_rama <nombre>` → `web` | `movil`.

Listas (lista negra común primero; luego la propia del perfil; luego la blanca del perfil):
- Común prohibida (agregar a la actual): `package.json`, `package-lock.json` (exactos, raíz).
- Móvil prohibida: `web/`, `mobile/app.config.` (prefijo: cubre `.ts`/`.js`/`.json`), `mobile/eas.json`, `mobile/ios/`, `mobile/android/`, `mobile/package.json`, `packages/core/`; y cualquier `packages/*/package.json`.
- Móvil permitida: `mobile/src/`, `mobile/assets/`, `mobile/tests/`, `packages/*/src/`, `packages/*/tests/`, `docs/superpowers/`.
- Web: listas actuales sin cambios.

- [ ] **Step 1: Agregar los casos al test** (antes del bloque "ramas en un repo de mentira"):
  - `--perfil movil --ruta` = 0 para: `mobile/src/app/index.tsx`, `mobile/assets/images/x.png`, `mobile/tests/a.test.tsx`, `packages/tokens/src/color.ts`, `docs/superpowers/hilos/mob-e1-h01.md`.
  - `--perfil movil --ruta` = 1 para: `web/src/app/page.tsx`, `mobile/app.config.ts`, `mobile/eas.json`, `mobile/ios/Podfile`, `mobile/android/build.gradle`, `mobile/package.json`, `mobile/jest.config.js`, `mobile/tsconfig.json`, `packages/core/src/sse.ts`, `packages/tokens/package.json`, `package.json`, `package-lock.json`, `agentes/bots/qa/SOUL.md`, `.github/workflows/ci.yml`, `mobile/.env`.
  - Sin `--perfil` (web) todas las rutas actuales conservan su resultado y además `mobile/src/app/index.tsx` y `packages/tokens/src/x.ts` = 1.
  - Ramas en el repo de mentira: `equipo/mob-e1-h01-login` que toca `mobile/src/app/index.tsx` → 0; la misma rama con `origin/` delante (`--base origin/main origin/equipo/mob-e1-h01-login`) → 0; `equipo/mob-e1-h02-x` que toca `web/src/app/page.tsx` → 1; la actual `equipo/ui-6-mobile` → 1 (sin cambios); rango de shas `origin/main...<sha de mob-e1-h01>` con `--rama equipo/mob-e1-h01-login` → 0 y sin `--rama` → 1.
  - `--ruta` con `--repo` cuyo HEAD es `equipo/mob-e1-h01-login`: `mobile/src/x.tsx` → 0.
- [ ] **Step 2: Correr y ver fallar** — `bash agentes/scripts/test-verificar-frontera.sh` → FALLA en los casos nuevos.
- [ ] **Step 3: Implementar** perfiles en `verificar-frontera.sh` (`motivo_ruta <ruta> <perfil>`; los comodines `packages/*/…` se resuelven con `case` de bash). Actualizar el encabezado de uso.
- [ ] **Step 4: Correr y ver pasar** — mismo comando → `verificar-frontera: N pasan, 0 fallan`.
- [ ] **Step 5: Commit** — `feat(agentes): frontera con perfil web y movil por rama`.

### Task 2: Condiciones de merge para ramas móviles

**Files:**
- Modify: `agentes/scripts/condiciones-merge.sh`, `agentes/torre/scripts/vigilar-main.sh:8` (texto)
- Test: `agentes/scripts/test-condiciones-merge.sh`

**Interfaces:**
- Consumes: `verificar-frontera.sh --rama <nombre>` (Task 1).
- Produces: condición 3 ampliada: si `files` tiene rutas que empiezan con `mobile/` o `packages/`, exige un check `verify-mobile` en SUCCESS; si alguna empieza con `packages/` o `web/`, exige `verify` en SUCCESS. Id con el patrón global. La condición 6 llama `verificar-frontera.sh --repo "$REPO" --rama "$head" "$M...$H"`.

- [ ] **Step 1: Agregar al test** un segundo escenario con rama `equipo/mob-e1-h01-login` (hilo `mob-e1-h01` creado con `hilo.sh`, archivo `mobile/src/app/index.tsx`, veredictos de Revisor y QA aprobados) y una función `json_mob` análoga a `json`:
  - con checks `verify` y `verify-mobile` SUCCESS → 0;
  - sin `verify-mobile` (solo `verify` SUCCESS) → 1 y la salida contiene `verify-mobile` (**humo punto 5**);
  - `verify-mobile` FAILURE → 1;
  - un PR con `files` = `packages/tokens/src/a.ts` sin `verify` → 1.
  - El escenario web existente no cambia.
- [ ] **Step 2: Correr y ver fallar** — `bash agentes/scripts/test-condiciones-merge.sh`.
- [ ] **Step 3: Implementar** en `condiciones-merge.sh` (jq cuenta también `verify_mobile_ok`, `toca_mobile`, `toca_packages`; id con `grep -oE` del patrón global). Actualizar el comentario de las 7 condiciones. En `vigilar-main.sh` el texto "no tocó web/" pasa a "no tocó código".
- [ ] **Step 4: Correr y ver pasar** — mismo comando → `0 fallan`.
- [ ] **Step 5: Commit** — `feat(agentes): condiciones de merge exigen verify-mobile en ramas moviles`.

### Task 3: Freno de dos lados

**Files:**
- Modify: `.claude/hooks/freno.sh` y luego copiar a `agentes/propuesta-settings/hooks/freno.sh`
- Test: `agentes/propuesta-settings/hooks/test-freno.sh`

**Interfaces:**
- Consumes: `verificar-frontera.sh --repo <dir> --ruta <rel>` (Task 1, perfil inferido de la rama de `<dir>`).
- Produces (en el programa Python): `es_contexto_bot(raiz: str) -> bool`; `regla_eas(args: list) -> None`; `regla_expo(args: list) -> None`; `quitar_fd_redir(cmd: str) -> str` aplicada en `tokens()` antes de `shlex`. `EQUIPO = es_contexto_bot(RAIZ)`.

Reglas (solo con `EQUIPO`):
- `eas` y `eas-cli`: pasan solo `--version`, `-v`, `--help`, `-h`, `whoami`, `config`, y `<x>:list`/`<x>:view` o `<x> list`/`<x> view` con `<x>` ∈ {`build`, `update`, `channel`, `branch`}. Banderas (`--json`, `--non-interactive`, `-p ios`, …) no cuentan como subcomando. Todo lo demás → bloqueo con alternativa "EAS lo corre Felipe o la sesión integradora (docs/movil/02 §5)".
- `expo` (y `npx expo`, `bunx expo`): `install` bloquea salvo que tenga `--check` y no `--fix`; `prebuild` y `run:ios`/`run:android` bloquean. El resto pasa (`start`, `lint`, `export`, `config`, `doctor`, `expo-doctor`).
- `npx`/`bunx`/`pnpm dlx`/`npm exec` ya re-revisan el segmento interno: el nombre `eas-cli@16.0.0` debe normalizarse a `eas-cli` (quitar `@versión`) antes de despachar.
- `quitar_fd_redir`: quita dígitos que forman una palabra propia pegada a `<` o `>` (regex `(^|[\s;&|(])\d+(?=[<>])` → `\1`).
- `revisar_archivo`: pasa `--repo <raiz>` a `verificar-frontera.sh` (raíz de la carpeta del archivo).

- [ ] **Step 1: Agregar al test**
  - Repo humano (`$H`) **pasa**: `eas build -p ios`, `eas submit`, `eas update --channel preview`, `eas credentials`, `npx expo install expo-camera`, `npx expo prebuild`, `npm install 2>&1`, `npm test 2>&1 | tail -5`, `rm -rf web/.next 2>/dev/null`, `npm ci 2>/dev/null`.
  - Repo humano **bloquea**: `cat web/.env.local 2>&1`, `cat web/.env.local 2>/dev/null`.
  - Línea (`$L`) **bloquea**: `eas build -p ios`, `eas build`, `eas submit -p ios`, `eas update --channel preview`, `eas credentials`, `eas secret:create`, `eas env:create`, `eas login`, `eas workflow:run x`, `eas device:create`, `npx eas-cli build`, `npx eas-cli@16.0.0 build`, `bunx eas build`, `npx expo install expo-camera`, `expo install`, `npx expo install --fix`, `npx expo install --check --fix`, `npx expo prebuild`, `npx expo run:ios`, `eas loquesea`.
  - Línea **pasa**: `eas --version`, `eas whoami`, `eas build:list --json`, `eas build list`, `eas build:view abc`, `eas update:list --non-interactive`, `eas channel:list`, `npx expo install --check`, `npx expo start`, `npx expo lint`, `npm install 2>&1` (sin paquetes), `npx expo-doctor`.
  - Contexto por nombre de carpeta: clon `"$T/ai-personal-stylist-linea-2"` **sin marcador** → `eas build` bloquea; clon `"$T/ai-personal-stylist-torre"` sin marcador → bloquea; clon `"$T/charming-bell-12d8db"` y `"$T/ai-personal-stylist"` → `eas build` pasa.
  - Perfil por rama desde el freno: en `$L`, rama `equipo/mob-e1-h01-login`: `Write mobile/src/app/index.tsx` pasa; `Write web/src/app/page.tsx` bloquea; `Write mobile/app.config.ts` bloquea. En rama `equipo/ui-1-hilo` (la actual): `Write mobile/src/app/index.tsx` bloquea. Volver a `equipo/ui-1-hilo` al final.
  - Cruce de líneas: carpeta línea 2 (clon con marcador, rama `equipo/mob-e1-h01-login`); con `CLAUDE_PROJECT_DIR=$L` (línea 1, rama ui), `Write <linea2>/mobile/src/x.tsx` pasa y `Write <linea2>/web/src/app/x.tsx` bloquea.
  - Identidad: `cmp .claude/hooks/freno.sh agentes/propuesta-settings/hooks/freno.sh` (si el test corre desde `agentes/propuesta-settings/hooks/`, comparar con `$AQUI/../../../.claude/hooks/freno.sh` cuando exista).
- [ ] **Step 2: Correr y ver fallar** — `bash agentes/propuesta-settings/hooks/test-freno.sh`.
- [ ] **Step 3: Implementar** en `.claude/hooks/freno.sh`; actualizar el comentario de cabecera ("Qué bloquea": EAS y expo en modo equipo; contexto por nombre de carpeta). Copiar a `agentes/propuesta-settings/hooks/freno.sh`.
- [ ] **Step 4: Correr y ver pasar** — el test → `freno: N pasan, 0 fallan` y `cmp` sin salida.
- [ ] **Step 5: Commit** — `feat(freno): eas y expo install bloqueados para bots, arregla falso positivo de 2>&1`.

### Task 4: Línea 2, hilo y gate de diseño

**Files:**
- Modify: `agentes/scripts/hilo.sh:24` (ROLES) y su texto de uso, `agentes/torre/scripts/crear-rama.sh`, `agentes/torre/scripts/estado.sh` (id), `agentes/torre/references/reglas.md` §2, `agentes/torre/SKILL.md` (si menciona `L=1` o una sola línea), `.claude/hooks/design-gate.sh:13`
- Test: `agentes/scripts/test-condiciones-merge.sh` (casos de `hilo.sh`), `agentes/torre/scripts/` en modo `--ensayo`

**Interfaces:**
- Produces: `hilo.sh turno <id> ConstructorMovil <tipo>` válido; `ConstructorMovil` no puede dar veredicto. `crear-rama.sh <id> <slug> "<título>" [deps…] [--linea <n>] [--ensayo]` (por defecto 1): `mob-*` exige línea 2 y `ui-*` (o cualquier no-`mob`) exige línea 1, si no → `NO HECHO`. `linea_dir 2` = `$LINEAS_BASE/ai-personal-stylist-linea-2` (ya existe en `_comun.sh`).

- [ ] **Step 1: Tests**: en `test-condiciones-merge.sh`, `hilo.sh turno ui-1 ConstructorMovil nota` → 0; `hilo.sh veredicto ui-1 ConstructorMovil aprobado <sha>` → 2; `hilo.sh crear mob-e1-h01 "Entrar"` → crea el archivo. Para `crear-rama.sh`: con `TORRE_RAIZ`/`TORRE_LINEAS_BASE` apuntando a un temporal con líneas de mentira, `crear-rama.sh mob-e1-h01 login "Entrar" --ensayo` → `NO HECHO` (línea 1) y con `--linea 2 --ensayo` → muestra `equipo/mob-e1-h01-login` en la línea 2; `crear-rama.sh ui-30 x "y" --linea 2 --ensayo` → `NO HECHO`. Agregar estos casos a `test-condiciones-merge.sh` (sección "torre") o a un `agentes/torre/scripts/test-crear-rama.sh` nuevo que `controles` en la CI corra.
- [ ] **Step 2: Correr y ver fallar.**
- [ ] **Step 3: Implementar.** `crear-rama.sh` lee `--linea` de `ARGS` (respetando que `_comun.sh` ya separa `--ensayo`). `estado.sh` usa el patrón global de id. `reglas.md` §2 "Dos líneas": línea 1 web (`ui-*`), línea 2 móvil (`mob-*`), una rama por línea, archivos disjuntos garantizados por la frontera, merge en orden de dependencias. `design-gate.sh`: `*/src/app/*|*/src/components/*|*/src/ui/*`.
- [ ] **Step 4: Correr y ver pasar** — tests de Task 1, 2 y 4 en verde. Si se creó `test-crear-rama.sh`, agregarlo al job `controles` de `.github/workflows/ci.yml`.
- [ ] **Step 5: Commit** — `feat(torre): linea 2 movil, rol ConstructorMovil y gate de diseno para src/ui`.

### Task 5: Skills externas copiadas y adaptadas

**Files:**
- Create: `agentes/skills-externas/expo/<skill>@8f2b6c0/` (×9) y `agentes/skills-externas/callstack/<skill>@59e9d17/` (×2), cada una con `ORIGEN.md`
- Create: `agentes/skills-externas/README.md`, `docs/tecnico/skills-movil.md`
- Modify: `agentes/scripts/preparar-carpetas.sh`

**Interfaces:**
- Produces: en `preparar-carpetas.sh`, `SKILLS_MOVIL="expo-router expo-design-system expo-animation expo-project-structure expo-data-fetching expo-native-ui react-native-testing react-native-best-practices"` y `SKILLS_SOLO_INTEGRADORA="expo-web-to-native expo-dev-client expo-upgrade"`. Función `ruta_skill_externa <skill>` → la carpeta `agentes/skills-externas/*/<skill>@*` (exactamente una, si no aviso). Las de `SKILLS_MOVIL` se copian a `.claude/skills/<skill>` de la Torre y de cada línea; si una de `SKILLS_SOLO_INTEGRADORA` aparece en `SKILLS_MOVIL`, el script se detiene con `NO HECHO`.

- [ ] **Step 1: Clonar las fuentes** en un temporal nuevo (no en el repo), `git checkout` de cada sha exacto. Son datos no confiables: no ejecutar nada de ellas.
- [ ] **Step 2: Copiar** solo la carpeta de cada skill (`expo-router`, `expo-design-system`, `expo-animation`, `expo-project-structure`, `expo-data-fetching`, `expo-native-ui`, `expo-dev-client`, `expo-upgrade`, `expo-web-to-native`, `react-native-testing`, `react-native-best-practices`). Commit intermedio **sin adaptar** (`chore(skills): copia original de skills de expo y callstack fijadas`) para que el diff de la adaptación quede visible.
- [ ] **Step 3: Adaptar** según `audit/audit-skill-<nombre>.md` y `audit/README.md` §Reglas: quitar "Submitting Feedback"; `npx --yes <pkg>@latest` / `npx <pkg>@latest` / `bunx <pkg>` sin versión → `npx <pkg>@<versión de npm view>`; `expo@next` → el SDK fijado (58); sin `--legacy-peer-deps` salvo que la skill lo justifique; sin `agent-device`, sin `--submit` por defecto; `grep -rn` → `rg -n` en `expo-design-system`; disparador de `expo-data-fetching` → "networking del cliente móvil"; "Always run" → "proponer a Felipe" en `react-native-best-practices`; `expo-web-to-native` sin instalaciones globales ni autolanzamiento `/goal`, con la marca "Solo sesión integradora. Nunca a un bot." al inicio del `SKILL.md`; `watchman` limitado al proyecto en `expo-upgrade`.
- [ ] **Step 4: `ORIGEN.md`** en cada carpeta: repositorio, commit completo, fecha 2026-11-28, informe de auditoría (`audit/audit-skill-<nombre>.md`) y veredicto, lista numerada de cambios, versiones fijadas, para quién (bots o "solo integradora") y "Volver a auditar si cambia el sha".
- [ ] **Step 5: Verificar** — `rg -n -- '--yes|@latest|@next|Submitting Feedback|agent-device' agentes/skills-externas` → solo aparece en `ORIGEN.md` (como registro de lo que se quitó). `rg -n 'grep -rn' agentes/skills-externas/expo/expo-design-system@8f2b6c0` → nada.
- [ ] **Step 6: `preparar-carpetas.sh`**: copiar `SKILLS_MOVIL` (desde `$TORRE/agentes/skills-externas`) y corregir en las copias de `ui-ux-pro-max` la línea "React Native (this project's only tech stack)" por "React Native (la app nativa, `mobile/`) y Next.js (la PWA, `web/`)" con `sed` sobre la copia, nunca sobre la fuente. `bash agentes/scripts/preparar-carpetas.sh --ensayo --sin-npm` lista las 8 skills móviles y ninguna de las 3 de integradora.
- [ ] **Step 7: `docs/tecnico/skills-movil.md`** (tabla "Cuándo se usa cada una" de `03` §1 + quién la tiene) y `agentes/skills-externas/README.md` (protocolo de 4 pasos de `03` §1).
- [ ] **Step 8: Commit** — `feat(skills): skills de expo y callstack adaptadas y fijadas para el equipo movil`.

### Task 6: SOUL, Constructor Móvil y configuración del equipo

**Files:**
- Modify: `agentes/bots/_comun.md`, `agentes/bots/{productor,diseno,constructor,revisor,qa,devops}/SOUL.md`, `agentes/scripts/exportar-equipo.py`, `agentes/configuracion-bots.json`, `agentes/skills/estilo-equipo/SKILL.md`, `agentes/README.md`, `agentes/scripts/preparar-carpetas.sh` (`--linea <n>`)
- Create: `agentes/bots/constructor-movil/SOUL.md`
- Generated: `agentes/ai-personal-stylist.mausteam.json`

**Interfaces:**
- Consumes: frontera móvil (Task 1), reglas del freno (Task 3), `ConstructorMovil` y `--linea` (Task 4), `SKILLS_MOVIL` (Task 5).
- Produces: miembro `("constructor-movil", "Constructor Móvil Estilo", "App nativa, línea 2", "cyan", <descripción>)` en `MIEMBROS`; `exportar-equipo.py --verificar` también falla si `configuracion-bots.json` asigna a un bot alguna de `SKILLS_SOLO_INTEGRADORA`. `preparar-carpetas.sh --linea <n>` (por defecto 1).

- [ ] **Step 1: Test del chequeo nuevo**: con una copia temporal de `configuracion-bots.json` que agregue `expo-upgrade` a `qa`, `python3 -I agentes/scripts/exportar-equipo.py --verificar` → código 1 con `expo-upgrade` en la salida (usar una variable de entorno `EQUIPO_CONFIG=<ruta>` para apuntar al archivo de prueba).
- [ ] **Step 2: SOUL por secciones** según la spec §4.5 (sin borrar contenido que no contradiga; el Constructor Móvil nace como copia del Constructor y cambia Misión, Antes de escribir código, Construir —`cd mobile && npm run verify`— y Nunca). Cada SOUL ≤ 24.000 bytes.
- [ ] **Step 3: `exportar-equipo.py`**: 7 miembros, descripción del equipo ("Siete bots … web y app nativa, dos líneas"), "(idéntico en los 7 bots)" en `MARCA`/`_comun.md`, chequeo de skills prohibidas. Correr sin `--verificar` para regenerar SOUL y JSON; luego `--verificar` → `OK: 7 miembros`.
- [ ] **Step 4: `configuracion-bots.json`**: carpeta `linea_2`, bot `constructor-movil` (Sonnet 5.5, high, `full`, cwd `linea_2`, `mcp: []`), skills por bot (spec §4.6), sala con 7 miembros, nota de que Revisor/QA/Diseño atienden las dos líneas.
- [ ] **Step 5: `preparar-carpetas.sh --linea <n>`**: `LINEA="$BASE/ai-personal-stylist-linea-$N"`; misma preparación; `web/.env.local` igual que hoy (QA de la línea 2 levanta la web en 3210). `--ensayo --sin-npm --linea 2` muestra la línea 2.
- [ ] **Step 6: `estilo-equipo/SKILL.md`**: encargo con `CARPETA` de la línea que corresponda; roles con `ConstructorMovil`; humo **4b (móvil)**: web en 3210 con `AI_MODE=mock` desde la línea 2, simulador iPhone (390×844 pt), instalar el development build entregado por la integradora con `xcrun simctl install booted <app>`, Maestro para tocar y escribir, capturas con `xcrun simctl io booted screenshot`, casos nativos (teclado, segundo plano, permisos negados, sin red, matar y reabrir), `## Humo` con plataforma y SO. **`agentes/README.md`**: §4 pasa a pasos concretos con los scripts reales.
- [ ] **Step 7: Verificar** — `python3 -I agentes/scripts/exportar-equipo.py --verificar` OK; los tres tests de controles en verde.
- [ ] **Step 8: Commit** — `feat(agentes): constructor movil, soul por secciones y equipo de 7 bots`.

### Task 7: Humo del equipo y PR (lo hace la sesión integradora, no un subagente)

**Files:**
- Create: `docs/movil/humo-equipo-a5.md`
- Modify: `docs/movil/06-roadmap-riesgos.md` (A5: estado), `docs/movil/02-guia-entorno-expo.md` §6 criterio 7 (hecho)

- [ ] **Step 1: Puntos 4 y 5** — `bash agentes/propuesta-settings/hooks/test-freno.sh` y `bash agentes/scripts/test-condiciones-merge.sh` en verde; anotar los casos que cubren cada punto.
- [ ] **Step 2: Punto 1** — con el development build compilado en `~/Developer/ai-personal-stylist` (paso 2.7): `xcrun simctl install booted <Prendie.app>`, `xcrun simctl launch booted cl.aps.app.dev`, captura con `xcrun simctl io booted screenshot`. Repetir los comandos pasando el freno con `FRENO_MODO_EQUIPO=1` para mostrar que no los bloquea.
- [ ] **Step 3: Punto 2** — instalar Maestro (autorizado por Felipe 2026-11-28), un flujo `tap` + `inputText` sobre la app vacía; si la app vacía no tiene campo de texto, `inputText` sobre la barra de Safari del simulador y `tap` sobre la app.
- [ ] **Step 4: Punto 3** — web con `AI_MODE=mock` en `PORT=3210`; `xcrun simctl openurl booted http://localhost:3210` y captura. Anotar que la app aún no lee `EXPO_PUBLIC_API_URL` (A9 lo agrega).
- [ ] **Step 5: `humo-equipo-a5.md`** — tabla de los 5 puntos con comando, resultado y evidencia (rutas de capturas en `docs/movil/humo-a5/`), más la lista de 5 pasos para que Felipe repita 1–3 con el bot QA real tras `preparar-carpetas.sh --linea 2` e importar el equipo.
- [ ] **Step 6: PR** — `gh pr create` desde `feat/equipo-movil-a5`, con checklist del template; CI verde (`verify`, `verify-mobile`, `controles`).
