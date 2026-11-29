# A5 · Equipo de bots para la app móvil — diseño

> 2026-11-28 · Etapa A5 del roadmap móvil (`docs/movil/06-roadmap-riesgos.md`). Propuesta base:
> `docs/movil/03-skills-y-equipo.md` (§2 equipo, §3 plomería y humo). Reglas de las skills: `audit/README.md`.
> Estado: **borrador para aprobación de Felipe**.

## 1. Intención

El equipo de bots de OpenMausBot hoy es web de punta a punta (frontera `web/**`, `cd web && npm run verify`, humo en
navegador). La app nativa (Expo SDK 58, `mobile/` y `packages/core`) ya existe en `main` (PR #34 y #35). A5 deja al
equipo listo para trabajar historias `MOB-*` **sin reemplazar ningún bot ni el conocimiento de sus SOUL**: se agregan
secciones, un bot nuevo (Constructor Móvil, línea 2) y la plomería que lo hace seguro.

**Por qué ahora:** A9 (primera feature móvil, MOB-E1-H01) depende de A5. Sin A5, una historia móvil o se rechaza
(frontera) o se mergea sin `verify-mobile` si alguien abre la frontera en el orden equivocado (riesgo de `06`).

## 2. Objetivos, no-objetivos y anti-objetivos

**Objetivos**
1. CI móvil confirmada antes de abrir la frontera (orden obligatorio de `03` §3).
2. Freno de dos lados: en contexto de bot bloquea EAS y `npx expo install`; en la sesión integradora los deja pasar.
   Corregir el falso positivo de `2>&1` / `2>/dev/null`.
3. Frontera por rama: `mobile/**` y `packages/**` se abren solo para ramas `equipo/mob-*`.
4. Constructor Móvil en la línea 2; `hilo.sh` lo acepta como `ConstructorMovil`; ramas `equipo/mob-e1-h01-<slug>`.
5. SOUL actualizados por secciones y regenerados con `exportar-equipo.py` (7 miembros).
6. Skills auditadas copiadas y adaptadas en `agentes/skills-externas/`.
7. Humo del equipo: puntos 4 y 5 automáticos; puntos 1 a 3 ensayados por esta sesión con los comandos de QA y el freno
   en modo bot, más una lista para que Felipe los repita con el bot QA real.

**No-objetivos**
- Crear la línea 2 en disco, importar el bot en OpenMausBot o cambiar modelos/carpetas de los bots: eso lo hace Felipe
  con `preparar-carpetas.sh --linea 2` y la app (queda documentado).
- Tocar `ui-27` o la línea 1 (está sin rama y sin cambios; `origin/equipo/ui-27-pulido-ui` solo tiene hilo y maqueta).
- El paso 7b (build de preview tras el merge) y A10/A11: van después.
- Leer `~/.openmausbot`.

**Anti-objetivos (sería un fracaso aunque funcione)**
- Que cambie la frontera web o el comportamiento del freno para la línea 1 (rompería `ui-27` y el equipo actual).
- Que la sesión integradora o Felipe queden sin poder correr `eas` o `npx expo install`.
- Que una skill copiada corra paquetes `@latest`, `--yes`, plugins o feedback a Expo.
- Que `expo-web-to-native` llegue a una carpeta de bot.

## 3. Enfoques considerados (elegido: por rama)

| Enfoque | Qué cambia | Por qué sí / no |
|---|---|---|
| **Perfil de frontera por rama** (`equipo/mob-*` → móvil, resto → web) | `verificar-frontera.sh` recibe o infiere el perfil | **Elegido.** Freno, `condiciones-merge.sh` y la CI ya conocen la rama; un solo criterio en los tres controles |
| Perfil por carpeta (marcador en la línea 2) | El freno lee el perfil del marcador | Descartado: Revisor, QA y Diseño cruzan de línea; la CI y DevOps no ven carpetas |
| Una sola lista con `mobile/**` abierta | Lista blanca ampliada | Descartado: abre `mobile/` al Constructor web, contra "solo para el bot que corresponda" |

Felipe eligió "ensayo aquí, bot después" para el humo (2026-11-28).

## 4. Diseño

### 4.1 CI (punto 1 del alcance)
- `verify-mobile` ya existe (`.github/workflows/ci.yml`) y está verde en `main` (`fe5b527`). Los `paths` de PR y de
  push a `main` ya incluyen `mobile/**` y `packages/**`.
- `condiciones-merge.sh`, condición 3: si el PR toca `mobile/` o `packages/`, exige un check `verify-mobile` en
  SUCCESS (hoy solo exige `verify` si toca `web/`). Si toca `packages/`, exige también `verify` (la web depende de core).
- Test nuevo en `test-condiciones-merge.sh`: PR solo de `mobile/` sin `verify-mobile` → no mergeable (humo punto 5).
- `vigilar-main.sh`: el texto "no tocó web/" pasa a "no tocó código" (cosmético).

### 4.2 Freno (`.claude/hooks/freno.sh` y su copia idéntica en `agentes/propuesta-settings/hooks/`)

**Contexto de bot** = el `EQUIPO` que ya existe (`FRENO_MODO_EQUIPO=1` o marcador `.equipo-mausbot` en la raíz) **o**
una raíz cuyo nombre termina en `-torre` o `-linea-<n>` (respaldo si falta el marcador). Fuera de eso = sesión humana o
integradora: no cambia nada.

Reglas nuevas, **solo en contexto de bot**:
- `eas` / `eas-cli` (también vía `npx`, `bunx`, `pnpm dlx`, `npm exec`): lista blanca de lectura. Pasan `--version`,
  `--help`, `whoami`, `build:list`, `build:view`, `update:list`, `update:view`, `channel:list`, `channel:view`,
  `branch:list`, `branch:view`, `config`. Todo lo demás se bloquea (incluye `build`, `submit`, `update`,
  `credentials`, `secret:*`, `env:*`, `login`, `init`, `workflow:*`). Se aceptan la forma con dos puntos y con
  espacio (`build:list` y `build list`); banderas como `--json` o `--non-interactive` no cambian el veredicto; un
  subcomando desconocido se bloquea (falla cerrado).
- El respaldo por nombre de carpeta usa los nombres reales de `preparar-carpetas.sh`
  (`ai-personal-stylist-torre`, `ai-personal-stylist-linea-<n>`); los worktrees de `.claude/worktrees/` y el checkout
  de Felipe no calzan.
- `expo install` (también `npx expo install`): se bloquea, salvo `--check` sin `--fix` (solo verifica, lo usa la CI).
  Mensaje: las dependencias nativas entran por PR de la sesión integradora (`02` §5).
- `expo prebuild` y `expo run:*` (generan `ios/` y `android/` y compilan dentro de `~/Documents`): se bloquean.

**Falso positivo `2>&1`:** antes de tokenizar, el número de descriptor pegado a un operador de redirección
(`2>`, `2>>`, `2>&1`, `1<`) deja de leerse como argumento. Hoy `npm install 2>&1` se bloquea con "instalar 2" y
`rm -rf web/.next 2>/dev/null` con "rm recursivo sobre '2'" (reproducido 2026-11-28).

**Frontera desde el freno:** al revisar Edit/Write en una carpeta del equipo, el freno llama a `verificar-frontera.sh`
con `--repo <carpeta del archivo>`, para que el perfil salga de la rama de esa carpeta (Revisor en la línea 1 que
escribe el hilo en la línea 2).

**`test-freno.sh`** prueba los dos lados para cada regla nueva: en el repo humano `eas build`, `npx expo install x`,
`expo prebuild` pasan; en la carpeta de línea se bloquean y `eas build:list`, `npx expo install --check` pasan. Más los
casos de `2>&1` y `2>/dev/null` (pasan) sin perder los bloqueos actuales (`cat web/.env.local 2>&1` sigue bloqueado).

### 4.3 Frontera (`agentes/scripts/verificar-frontera.sh` + test)

Dos perfiles. La lista negra común va primero y gana siempre.

| | Web (rama no `mob-`) | Móvil (rama `equipo/mob-*`) |
|---|---|---|
| Permitidas | **Sin cambios**: `web/src/app/`, `web/src/components/`, `web/public/`, `web/tests/ui/`, `docs/superpowers/` | `mobile/src/`, `mobile/assets/`, `mobile/tests/`, `packages/*/src/` y `packages/*/tests/` (salvo core), `docs/superpowers/` |
| Prohibidas además de la lista común | `mobile/`, `packages/` (por no estar en su lista) | `web/` entero; `mobile/app.config.*`, `mobile/eas.json`, `mobile/ios/`, `mobile/android/`, `mobile/package.json`; `packages/core/`; `packages/*/package.json` |

- La lista común suma `package.json` y `package-lock.json` de la raíz (ya estaban fuera por no estar en la lista
  blanca; quedan explícitos).
- **`packages/core/` cerrado para todos** (es el contrato: lo cambia la integradora). Un futuro `packages/tokens/src`
  queda abierto solo al perfil móvil. Propuesta hecha en la conversación del 2026-11-28; Felipe puede corregirla al
  aprobar este diseño.
- Cómo se elige el perfil: `--perfil web|movil` explícito; si no viene, se infiere de la rama (`<rama>` en modo rama,
  `--rama <nombre>` cuando se pasa un rango de shas, o la rama actual de `--repo` en modo `--ruta`). Sin rama
  reconocible → web (el perfil más cerrado para `mobile/`). Al inferir se quitan `origin/` y `refs/heads/` del nombre.
- Es lista blanca estricta: la configuración de `mobile/` en la raíz (`jest.config.js`, `eslint.config.js`,
  `tsconfig.json`, `.gitignore`) queda cerrada a los bots por no estar en la lista. Un archivo de setup de jest va en
  `mobile/tests/` (abierto); cambiar la configuración es pedido a la integradora (decisión del constructor del diseño).
- Un cambio que el bot móvil necesite en `packages/core` sigue el camino de hoy: `NECESITO FUERA DE FRONTERA` al
  Productor, que lo pide a la integradora.
- Las ramas que no son `equipo/*` (como la de este PR) no pasan por el job `frontera`: es lo esperado.
- `condiciones-merge.sh` pasa `--rama "$head"`; la CI (`job frontera`) ya pasa `origin/<head_ref>`, que basta para
  inferir.
- Tests: todas las rutas actuales siguen igual en perfil web; rutas móviles permitidas y prohibidas en perfil móvil;
  una rama `equipo/mob-e1-h01-x` que toca `mobile/src` pasa y una `equipo/ui-9-x` que la toca falla; `mob-` que toca
  `web/src/app` falla.

### 4.4 Ids, ramas y el Constructor Móvil

- Ids de historia: `ui-<n>` (como hoy) o `mob-e<n>-h<nn>` (minúsculas). Un solo patrón compartido por
  `condiciones-merge.sh`, el freno (`declaradas`), `estado.sh` y `crear-rama.sh`:
  `mob-e[0-9]+-h[0-9]+|[a-z][a-z0-9]*-[0-9]+`. Hoy `mob-e1-h01` no calza con el patrón y DevOps no sacaría el id.
- `hilo.sh`: `ROLES` suma `ConstructorMovil`; el tipo de turno y los topes son los mismos. Los veredictos siguen siendo
  solo de Revisor y QA.
- `agentes/torre/scripts/crear-rama.sh`: recibe `--linea <n>` (por defecto 1). Una historia `mob-*` va a la línea 2; `crear-rama`
  rechaza `mob-*` en la línea 1 y `ui-*` en la 2. `estado.sh` y `liberar-linea.sh` ya reciben la línea.
- `agentes/torre/references/reglas.md` §2: dos líneas, una rama por línea, `web` y `mob` nunca tocan los mismos
  archivos (la frontera lo garantiza).
- `preparar-carpetas.sh`: `--linea <n>` (por defecto 1); crea `ai-personal-stylist-linea-<n>` con el mismo marcador,
  hooks y `npm ci` en la raíz del monorepo. Para la línea 2, nada de `web/.env.local`; si hace falta `mobile/.env`, solo
  `EXPO_PUBLIC_API_URL=http://localhost:3210`.
- `.claude/hooks/design-gate.sh`: suma `*/src/ui/*`.

### 4.5 SOUL (por secciones, sin reemplazar)

Cambios según la tabla de `03` §2, resumidos:
- **`_comun.md`**: "idéntico en los 7 bots"; Producto = PWA y app nativa; qué construye = UI-x y `MOB-*`, siempre con
  `AI_MODE=mock`; Frontera = las dos listas; Reglas = `eas` y `npx expo install` prohibidos; Cómo conversamos = suma al
  Constructor Móvil.
- **Productor**: elige línea por prefijo (`ui` → 1, `mob` → 2); dependencias nativas = pedido a la integradora; web y
  móvil en paralelo en líneas distintas; `MERGEADO` lleva el enlace al build cuando exista.
- **Diseño**: stack `react-native`; estados nativos (área segura, teclado, Dynamic Type, gesto atrás, permisos
  negados); revisión con capturas del simulador; validador Opus obligatorio otra vez. Skills `expo-native-ui` y
  `expo-design-system`.
- **Constructor (web)**: `## Nunca` suma `mobile/**` y `packages/**`.
- **Constructor Móvil (nuevo, `constructor-movil`)**: clon del Constructor con Misión (línea 2, ramas
  `equipo/mob-*`), Antes de escribir código (Expo Router, contrato en `packages/core`, skills), Construir
  (`cd mobile && npm run verify`) y Nunca (`app.config.*`, `eas.json`, `ios/`, `android/`, `package.json`, `eas`,
  `expo install`, `expo prebuild`). Firma sus turnos como `ConstructorMovil`.
- **Revisor**: variante móvil de los pasos 2 a 6 (nada secreto en `EXPO_PUBLIC_*`, sesión cifrada, fotos sin EXIF,
  lógica fuera de los `.tsx`, accesibilidad RN con toque ≥ 44 pt, listas virtualizadas).
- **QA**: receta 4a (web) o 4b (móvil); casos nativos (teclado, segundo plano, permisos negados, sin red, matar y
  reabrir); `## Humo` declara plataforma y SO.
- **DevOps**: condición `verify-mobile`; vigila la CI móvil; `eas` solo de lectura.
- `exportar-equipo.py`: 7 miembros, descripción del equipo actualizada; `--verificar` en verde.
- `configuracion-bots.json`: entrada `constructor-movil` (Sonnet 5.5, esfuerzo high, cwd `linea_2`), carpeta
  `linea_2`, skills por bot y sala con 7 miembros. **El modelo es el mismo que ya fija `03`; no se cambia ningún otro.**
- `estilo-equipo/SKILL.md`: las dos líneas, el rol `ConstructorMovil` y la receta de humo **4b**.
- `agentes/README.md`: la sección "segunda línea" pasa de plan a pasos concretos.

### 4.6 Skills externas

- Fuentes y commits ya fijados por la auditoría: `expo/skills@8f2b6c0c65533e695243aa401eaa1cb6f1fe86c2` y
  `callstackincubator/agent-skills@59e9d17446a248b21d86f078fcd0bd2d36db1ca4`.
- Se clonan en un temporal, se copia solo la carpeta de cada skill a
  `agentes/skills-externas/<expo|callstack>/<skill>@<sha7>/`, y se adapta según el informe de cada una en `audit/`:
  sin "Submitting Feedback"; `npx --yes <pkg>@latest` → `npx <pkg>@<versión exacta>` (versión de `npm view`, anotada);
  sin plugins, sin `agent-device`; `grep -rn` → `rg` en `expo-design-system`; disparador de `expo-data-fetching` acotado
  al cliente móvil; "always run" → "proponer a Felipe" en `react-native-best-practices`.
- Cada copia lleva `ORIGEN.md`: repositorio, commit, fecha, auditoría, lista de cambios y "volver a auditar si cambia el
  sha".
- Las 10 skills para bots: `expo-router`, `expo-design-system`, `expo-animation`, `expo-project-structure`,
  `expo-data-fetching`, `expo-native-ui`, `expo-dev-client`, `expo-upgrade`, `react-native-testing` y
  `react-native-best-practices`. `expo-dev-client` y `expo-upgrade` se copian pero **no se registran para bots**: son de
  la sesión integradora, como dice la auditoría. Mismo trato para `expo-web-to-native`, que además lleva en su
  `ORIGEN.md` la marca "nunca a un bot".
- `preparar-carpetas.sh` copia las skills de bot a `.claude/skills/` de la Torre y de todas las líneas (Revisor, QA y
  Diseño cruzan de línea). Un test (`test-preparar-carpetas.sh` en `--ensayo`, o un chequeo en `exportar-equipo.py
  --verificar`) falla si `expo-web-to-native`, `expo-dev-client` o `expo-upgrade` aparecen en la lista de bots.
- `preparar-carpetas.sh` corrige en la copia local de `ui-ux-pro-max` la línea que dice que React Native es el único
  stack del proyecto.
- `docs/tecnico/skills-movil.md`: mapa de qué skill usa cada bot y cuándo (tabla de `03` §1).

### 4.7 Humo del equipo (documento `docs/movil/humo-equipo-a5.md`)

| # | Punto | Cómo se cierra en este PR |
|---|---|---|
| 1 | QA arranca el simulador, instala el build y saca capturas sin MCP | Ensayo: `xcrun simctl` con el development build (compilado por la integradora fuera de `~/Documents`, paso 2.7), con `FRENO_MODO_EQUIPO=1` para comprobar que el freno no lo frena |
| 2 | QA toca y escribe en la app (Maestro) | Ensayo con Maestro **si Felipe aprueba instalarlo** (herramienta global). Si no, queda "bloqueado: decidir Maestro o MCP de simulador" |
| 3 | La app del simulador llega a `localhost:3210` | Ensayo: web con `AI_MODE=mock` en 3210 y la app con `EXPO_PUBLIC_API_URL` apuntando ahí |
| 4 | Freno: bloquea en bot, deja pasar en integradora | Automático: `test-freno.sh` (CI `controles`) |
| 5 | PR solo de `mobile/` no se mergea sin `verify-mobile` | Automático: `test-condiciones-merge.sh` (CI `controles`) |

El documento deja una lista de 5 pasos para que Felipe repita 1 a 3 con el bot QA real tras importar el equipo.

- Hoy no existe el clon de compilación (`~/Developer/ai-personal-stylist`, paso 2.7) ni Maestro. El ensayo de 1 y 3
  necesita ese clon y un `npx expo run:ios` ahí; el de 2, Maestro.
- **A5 está listo** cuando el PR tiene la CI verde, 4 y 5 pasan automáticamente y 1 a 3 quedan ensayados o, si falta
  una herramienta que Felipe no autorizó, marcados como bloqueados con la causa. La pasada del bot QA real es la
  segunda parte, después del merge, y la hace Felipe con la lista.

## 5. Restricciones

- Bash 3.2 (macOS) en los scripts; Python con `-I` en el freno; el freno falla cerrado.
- `.claude/hooks/freno.sh` y `agentes/propuesta-settings/hooks/freno.sh` quedan idénticos.
- Ningún cambio en `web/`. Ninguna migración. Commits Conventional en español sin tildes en el resumen.
- PR desde `feat/equipo-movil-a5`, CI verde (`verify`, `verify-mobile`, `controles`).

## 6. Lo que queda al constructor

- Nombres exactos de funciones y mensajes de error del freno (en español, con alternativa, como los actuales).
- Si el chequeo de "skills prohibidas para bots" vive en un test nuevo o en `exportar-equipo.py --verificar`.
- La versión exacta de cada paquete en las skills (la de `npm view` el día de la copia).
- El orden de commits dentro del PR (sugerido: frontera y CI → freno → torre e hilo → SOUL → skills → humo).
