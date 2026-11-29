#!/usr/bin/env bash
# test-verificar-frontera.sh — pruebas de verificar-frontera.sh en un repo de mentira.
# Uso: bash agentes/scripts/test-verificar-frontera.sh   (no toca el repo real)
set -uo pipefail
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
F="$AQUI/verificar-frontera.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/frontera.XXXXXX")
trap 'rm -rf "$T"' EXIT
pasa=0; falla=0
# con_limite <cmd…>: corta a los 5 s (sin `timeout`, que no viene en macOS) → salida 124
con_limite() {
  "$@" & local p=$!
  ( sleep 5; kill "$p" 2>/dev/null ) & local k=$!
  wait "$p" 2>/dev/null; local c=$?
  kill "$k" 2>/dev/null; wait "$k" 2>/dev/null
  [ "$c" -ge 128 ] && return 124
  return "$c"
}
# repo neutro (rama main) para que el perfil de las pruebas --ruta no dependa del checkout
git init -q -b main "$T/neutro"

ok()   { pasa=$((pasa+1)); }
mal()  { falla=$((falla+1)); echo "FALLA: $*"; }
espera() { # espera <codigo-esperado> <descripcion> <comando…>
  local want="$1" desc="$2"; shift 2
  "$@" >/dev/null 2>&1; local got=$?
  [ "$got" = "$want" ] && ok || mal "$desc (esperaba $want, salió $got)"
}

# --- rutas sueltas (modo --ruta, el que usa el freno) ---
for r in web/src/app/asesor/page.tsx web/src/components/chat/hilo.tsx web/public/icono.svg \
         web/tests/ui/hilo.test.tsx docs/superpowers/hilos/ui-1.md docs/superpowers/mockups/x.html; do
  espera 0 "permitida $r" bash "$F" --repo "$T/neutro" --ruta "$r"
done
for r in web/src/lib/agent/run.ts web/src/lib/ai/claude.ts web/src/lib/domain/types.ts \
         web/src/lib/client/api.ts web/src/app/api/chat/route.ts web/supabase/migrations/001.sql \
         web/evals/casos.json docs/producto/DTR.md .claude/settings.json .githooks/pre-push \
         .github/workflows/ci.yml agentes/bots/qa/SOUL.md CLAUDE.md DESIGN.MD \
         web/package.json web/src/lib/format.ts web/src/proxy.ts web/tests/sse.test.ts \
         web/.env.local web/.env.local.example .env ../fuera.txt /etc/passwd README.md \
         packages/core/src/sse.ts mobile/src/app/index.tsx packages/tokens/src/x.ts \
         package.json package-lock.json; do
  espera 1 "prohibida $r" bash "$F" --repo "$T/neutro" --ruta "$r"
done

# --- perfil móvil ---
for r in mobile/src/app/index.tsx mobile/assets/images/x.png mobile/tests/a.test.tsx \
         packages/tokens/src/color.ts packages/tokens/tests/a.ts docs/superpowers/hilos/mob-e1-h01.md; do
  espera 0 "móvil permitida $r" bash "$F" --repo "$T/neutro" --perfil movil --ruta "$r"
done
for r in web/src/app/page.tsx mobile/app.config.ts mobile/app.config.js mobile/app.config.json \
         mobile/eas.json mobile/ios/Podfile mobile/android/build.gradle mobile/package.json \
         mobile/jest.config.js mobile/tsconfig.json packages/core/src/sse.ts \
         packages/tokens/package.json package.json package-lock.json agentes/bots/qa/SOUL.md \
         .github/workflows/ci.yml mobile/.env README.md ../x.ts \
         packages/tokens/scripts/src/x.js packages/tokens/node_modules/x/src/i.js \
         packages/tokens/a/tests/x packages/src/x.ts; do
  espera 1 "móvil prohibida $r" bash "$F" --repo "$T/neutro" --perfil movil --ruta "$r"
done
espera 2 "perfil inválido es error de uso" bash "$F" --repo "$T/neutro" --perfil otro --ruta mobile/src/a.ts
espera 0 "--rama mob manda sobre el cwd"   bash "$F" --repo "$T/neutro" --rama equipo/mob-e1-h01-x --ruta mobile/src/a.ts
espera 1 "--perfil web gana a --rama mob"  bash "$F" --repo "$T/neutro" --perfil web --rama equipo/mob-e1-h01-x --ruta mobile/src/a.ts

espera 2 "--perfil sin valor falla cerrado" con_limite bash "$F" --perfil
espera 2 "--rama sin valor falla cerrado"   con_limite bash "$F" --rama
espera 2 "--ruta sin valor falla cerrado"   con_limite bash "$F" --ruta
espera 0 "--rama refs/heads/ mob"           bash "$F" --repo "$T/neutro" --rama refs/heads/equipo/mob-e1-h01-x --ruta mobile/src/a.ts
espera 0 "--rama refs/remotes/origin/ mob"  bash "$F" --repo "$T/neutro" --rama refs/remotes/origin/equipo/mob-e1-h01-x --ruta mobile/src/a.ts

# --- ramas en un repo de mentira ---
cd "$T" || exit 2
git init -q -b main origen.git --bare
git clone -q origen.git repo 2>/dev/null
cd repo || exit 2
git config user.email t@t; git config user.name t
mkdir -p web/src/app web/src/lib/agent docs/superpowers
echo a > web/src/app/page.tsx; echo a > web/src/lib/agent/a.ts; echo a > README.md
git add -A; git commit -qm base; git push -q origin main

git switch -qc equipo/ui-1-ok
mkdir -p web/src/components/chat docs/superpowers/hilos
echo b > web/src/components/chat/hilo.tsx; echo h > docs/superpowers/hilos/ui-1.md
git add -A; git commit -qm ok; git push -q origin equipo/ui-1-ok

git switch -qc equipo/ui-2-mal main
echo b > web/src/lib/agent/a.ts
git add -A; git commit -qm mal; git push -q origin equipo/ui-2-mal

git switch -qc equipo/ui-3-renombre main
git mv web/src/lib/agent/a.ts web/src/app/a.ts
git commit -qm renombre; git push -q origin equipo/ui-3-renombre

git switch -qc equipo/ui-4-borra main
git rm -q README.md; git commit -qm borra; git push -q origin equipo/ui-4-borra

git switch -qc equipo/ui-5-core main
mkdir -p packages/core/src; echo b > packages/core/src/sse.ts
git add -A; git commit -qm core; git push -q origin equipo/ui-5-core

git switch -qc equipo/ui-6-mobile main
mkdir -p mobile/src/app; echo b > mobile/src/app/index.tsx
git add -A; git commit -qm mobile; git push -q origin equipo/ui-6-mobile

git switch -qc equipo/mob-e1-h01-login main
mkdir -p mobile/src/app; echo b > mobile/src/app/index.tsx
git add -A; git commit -qm mob-ok; git push -q origin equipo/mob-e1-h01-login
SHA_MOB=$(git rev-parse HEAD)

git switch -qc equipo/mob-e1-h02-x main
echo b > web/src/app/page.tsx
git add -A; git commit -qm mob-mal; git push -q origin equipo/mob-e1-h02-x
git switch -q main
git fetch -q origin

espera 0 "rama mob dentro (perfil móvil)"        bash "$F" --repo "$T/repo" equipo/mob-e1-h01-login
espera 0 "rama mob con origin/ delante"          bash "$F" --repo "$T/repo" --base origin/main origin/equipo/mob-e1-h01-login
espera 1 "rama mob que toca web/"                bash "$F" --repo "$T/repo" equipo/mob-e1-h02-x
espera 1 "ui-6-mobile sigue fuera (perfil web)"  bash "$F" --repo "$T/repo" equipo/ui-6-mobile
espera 0 "rango de shas con --rama mob"          bash "$F" --repo "$T/repo" --rama equipo/mob-e1-h01-login "origin/main...$SHA_MOB"
espera 1 "rango de shas sin --rama es web"       bash "$F" --repo "$T/repo" "origin/main...$SHA_MOB"
espera 0 "rango A...B con B nombre mob"          bash "$F" --repo "$T/repo" origin/main...origin/equipo/mob-e1-h01-login
git switch -q equipo/mob-e1-h01-login
espera 0 "--ruta con HEAD en rama mob"           bash "$F" --repo "$T/repo" --ruta mobile/src/x.tsx
espera 1 "--ruta web/ con HEAD en rama mob"      bash "$F" --repo "$T/repo" --ruta web/src/app/page.tsx
espera 0 "rango de shas sin --rama usa la rama actual (mob)" bash "$F" --repo "$T/repo" "origin/main...$SHA_MOB"
espera 1 "--rama web gana a la rama mob del objeto" bash "$F" --repo "$T/repo" --rama equipo/ui-9-x equipo/mob-e1-h01-login
git switch -q main
espera 1 "--ruta mobile/ con HEAD en main (web)" bash "$F" --repo "$T/repo" --ruta mobile/src/x.tsx

espera 0 "rama dentro de la frontera"            bash "$F" --repo "$T/repo" equipo/ui-1-ok
espera 1 "rama que toca lib/agent"               bash "$F" --repo "$T/repo" equipo/ui-2-mal
espera 1 "renombre desde lib/agent cuenta"       bash "$F" --repo "$T/repo" equipo/ui-3-renombre
espera 1 "borrar un archivo fuera también cuenta" bash "$F" --repo "$T/repo" equipo/ui-4-borra
espera 1 "rama que toca packages/core"           bash "$F" --repo "$T/repo" equipo/ui-5-core
espera 1 "rama que toca mobile/"                 bash "$F" --repo "$T/repo" equipo/ui-6-mobile
espera 0 "rango explícito dentro"                bash "$F" --repo "$T/repo" origin/main...origin/equipo/ui-1-ok
espera 2 "rama inexistente falla cerrado"        bash "$F" --repo "$T/repo" equipo/no-existe
espera 2 "sin argumentos es error de uso"        bash "$F" --repo "$T/repo"
espera 0 "rango sin cambios"                     bash "$F" --repo "$T/repo" main...main

# main avanzó después de crear la rama: lo de main no cuenta contra la rama (diff A...B)
git switch -q main; echo c > web/src/lib/agent/b.ts; git add -A; git commit -qm main-avanza; git push -q origin main
git fetch -q origin
espera 0 "cambios de main no se le cargan a la rama" bash "$F" --repo "$T/repo" equipo/ui-1-ok

echo "verificar-frontera: $pasa pasan, $falla fallan"
[ "$falla" -eq 0 ]
