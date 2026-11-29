---
title: Profile React Performance
impact: MEDIUM
tags: profiling, devtools, re-renders, flamegraph
---

# Skill: Profile React Performance

Identify unnecessary re-renders and performance bottlenecks in React Native apps using React Native DevTools through the DevTools Profiler.

## Quick Command

Adaptacion local: el original usaba una CLI externa de dispositivos (no instalada ni auditada, quitada). Se perfila con React Native DevTools: abrirlo desde Metro (`j`) o el Dev Menu, pestana Profiler, y grabar la interaccion exacta bajo revision. Registrar tiempos de commit, conteo de renders, componentes lentos y el commit mas pesado.

## When to Use

- App feels sluggish or janky during interactions
- Need to identify which components re-render unnecessarily
- Investigating slow list scrolling or form inputs
- Before applying memoization or state management changes

## Prerequisites

- React Native DevTools connected to the running app (Metro `j` or Dev Menu)
- App running in development mode
- React DevTools version compatible with the app's React and React Native versions
- For release-build profiling, [`@callstack/inspector`](https://github.com/callstackincubator/inspector#inspector) installed and connected first

> **Note**: Record concrete commit times, render counts, and component names.

## Step-by-Step Instructions

### 1. Connect React Native DevTools

Open React Native DevTools from Metro (`j`) or the Dev Menu and confirm the app appears connected.

#### Release Builds

React Native release builds do not expose the same profiling path by default. Before profiling a release app with DevTools, wire in `@callstack/inspector` (pinned, and only with Felipe's approval since it adds a dependency):

```bash
npm install @callstack/inspector@0.1.1
npx @callstack/inspector@0.1.1 start
```

Import `@callstack/inspector` as the first module in the app entrypoint, wrap Metro config with `withInspector(config, true)`, then build and run the app in release mode. For Expo, use a release build from prebuild/dev-client flow; Expo Go is not a release-build profiling target.

### 2. Record a Profiling Session

In the Profiler tab press record, drive the exact interaction or navigation flow under review, then stop.

1. Confirm DevTools is connected.
2. Start profiling immediately before the audited interaction.
3. Drive the flow.
4. Stop profiling.
5. Inspect slow components, re-render counts, and commit timing before proposing fixes.

### 3. Analyze Results

![React DevTools Flamegraph](images/devtools-flamegraph.png)

Use the flame graph and the ranked chart to find the slowest components and the ones that re-render most; use "Why did this render?" on a specific component.

### 4. Profile JavaScript CPU

For non-React CPU issues, use platform CPU profilers instead of React DevTools render profiling.

## Interpreting Results

| Symptom | Likely Cause | Solution |
|---------|--------------|----------|
| Many yellow components | Cascading re-renders | Add memoization or use React Compiler |
| "Props changed" on callbacks | Inline functions recreated | Use `useCallback` |
| "Parent component rendered" | State too high in tree | Move state down or use atomic state |
| Long JS thread block | Heavy computation | Move to background or use `useDeferredValue` |

Only propose callback or dependency-array changes when the profiler or a reproducible bug shows they matter. Do not infer stale closures from a snippet alone.

## Common Pitfalls

- **Using one build type for every question**: Use the DevTools Profiler in development to identify render causes, commit patterns, and expensive components. Validate timing-sensitive FPS/CPU improvements in production or release-like builds.
- **Not using production builds**: Some issues only appear with minified code
- **Ignoring "Why did this render?"**: This tells you exactly what to fix
- **Using component tree depth or count as the main baseline**: These are secondary context, not the core performance signal

## Related Skills

- [js-react-compiler.md](./js-react-compiler.md) - Automatic memoization
- [js-atomic-state.md](./js-atomic-state.md) - Reduce re-renders with Jotai/Zustand
- [js-bottomsheet.md](./js-bottomsheet.md) - Profile bottom sheet callback-driven re-renders
- [js-measure-fps.md](./js-measure-fps.md) - Quantify frame rate impact
