# Verify a migrated screen against the running web app

Disclosed reference for [`expo-web-to-native`](../SKILL.md), steps 3–4. Verification means **running both apps and comparing the same screen** - the native port beside the web original. A clean compile or a green `expo export` proves nothing - a screen can build and still render blank or mis-render. This parity check is the gate the strangle loop runs each iteration.

Adaptacion local: la web se captura con las herramientas ya aprobadas del proyecto (Browser pane o Playwright) y lo nativo con el simulador de iOS (`xcrun simctl`) o `npx @expo/agent-cli@1.0.36`. `agent-browser` (0.45.0) y `argent` (`@swmansion/argent` 0.35.0) del original son opcionales: solo si Felipe los aprueba, siempre con `npx <paquete>@<version>`, nunca con `npm i -g`, y `agent-browser install` (descarga Chrome) solo con su aprobacion explicita. Sin herramienta disponible, se verifica con capturas manuales y se dice.

- **Web side** (original: `agent-browser`): abrir la ruta, leer el arbol de accesibilidad, capturar pantalla.
- **Native side** (original: `argent`): `describe` / arbol de componentes, o `xcrun simctl io` para capturas.

## The workflow

**A. Capture the web original** with `npx agent-browser@0.45.0` (opcional) — the source of truth for parity. Run the web app (its `pnpm dev` server, or the **deployed URL** if local setup needs DB/auth env), then:

```bash
npx agent-browser@0.45.0 open "<web-url>/<route>?<params>"
npx agent-browser@0.45.0 snapshot --json      # structure to diff
npx agent-browser@0.45.0 screenshot web.png   # visual reference
```

**Tip:** capture web baselines for every screen once, up front, then diff against them instead of re-opening the web app each iteration.

**B. Capture the native screen** (iOS shown via `simctl`; Android note below):
1. Run the app: `npx @expo/agent-cli@1.0.36 dev --ios --go --detach --wait-ready`. It starts the dev server in the background, installs Expo Go when missing, and opens the app on a simulator. Its `Device` line names that simulator and its UDID; use that UDID below, because other simulators can also be booted. In Expo Go, `navigate` adds no launch flags, so the onboarding sheet, dev menu, and Tools button can still show. To keep them out of your screenshots, see `../../expo-overview/references/launch-without-dev-menu.md`. On **SDK 56+ both `@expo/ui` and DOM components run in Expo Go** — no dev build, no `react-native-webview` to install; reach for a dev build (the `expo-dev-client` skill) only for *custom* native modules. Stale-bundle trap: a CI-mode Metro + cached Expo Go can show an old build — terminate Expo Go and add `--clear` if a change doesn't appear.
2. Open the route: `npx @expo/agent-cli@1.0.36 navigate "/<route>?<params>" --ios`, or argent `launch-app` + `gesture-tap`.
3. Capture: `xcrun simctl io <udid> screenshot native.png`, or `npx @swmansion/argent@0.35.0 run describe --udid <udid>` for structure.

> **Android:** `simctl` is iOS-only. Use an Android emulator: `npx @expo/agent-cli@1.0.36 dev --android --go --detach --wait-ready` (or `--dev-client` for a dev build), then `npx @expo/agent-cli@1.0.36 navigate "/<route>" --android`. The `Device` line of `dev` names the emulator serial. Capture with `adb -s <serial> exec-out screencap -p > native.png`, and `adb -s <serial> shell screenrecord` for motion.

**C. Compare** the two for the same route — layout, content, behavior. Diff the structures (agent-browser `snapshot` against argent `describe` / `debugger-component-tree`), not just pixels. Pass only on parity: same data, and params passed into a DOM webview must produce the same result.

**Feel needs motion, not a still.** For a nativized screen with transitions, gestures, or haptics, a screenshot can't catch a janky push or wrong easing — capture a short recording (iOS `xcrun simctl io <udid> recordVideo feel.mov`; Android `adb -s <serial> shell screenrecord`; or an argent flow) and confirm it moves like a native app (see `native-patterns.md` → Feel).

## What "pass" looks like
- **DOM-shelled screen (step 3):** the web UI renders inside the native header/shell; params from the native route drive it the same as on web.
- **Nativized screen (step 4):** native primitives only, no webview; matches the web original screen.
