#!/usr/bin/env bash
# verificar-frontera.sh — ¿el cambio del equipo de bots respeta su frontera?
#
# Uso:
#   verificar-frontera.sh <rama>                 compara origin/main...<rama>
#   verificar-frontera.sh <A>...<B> | <A>..<B>   rango explícito (git diff)
#   verificar-frontera.sh --ruta <ruta>          una sola ruta (la usa el freno)
#   opciones: --base <ref> (default origin/main) · --repo <dir> (default: cwd)
#             --perfil web|movil · --rama <nombre> (rama a la que pertenece el cambio)
#
# Perfil (qué frontera aplica). Prioridad: --perfil · --rama · la <rama> del modo
# rama · la rama B de un rango A...B (si B es un nombre, no un sha) · la rama actual
# del repo (git symbolic-ref; HEAD suelto o sin repo cuenta como web) · web.
# `equipo/mob-*` (con o sin refs/heads/, refs/remotes/origin/ u origin/) → movil;
# cualquier otra → web. El perfil web es la frontera de siempre, sin cambios.
#
# Salida: una línea por ruta fuera de la frontera y el veredicto.
# Código: 0 = respeta la frontera · 1 = toca rutas prohibidas · 2 = error de uso
#         o de git (falla CERRADO: si no puede calcular el diff, no aprueba).
#
# La frontera (DP-21, plan 2026-11-14-equipo-mausbot §8). Lista blanca: lo que no
# está permitido explícitamente, está prohibido. La lista negra va primero y
# gana siempre (p. ej. web/src/app/api/** queda fuera aunque esté bajo app/**).
# Lo usan: el freno (Edit/Write en carpetas del equipo), condiciones-merge.sh
# (DevOps antes de mergear) y, si la integradora lo agrega, la CI.
# Compatible con bash 3.2 (macOS).
set -uo pipefail

PROHIBIDAS='
web/src/lib/agent/
web/src/lib/ai/
web/src/lib/domain/types.ts
web/src/lib/client/api.ts
web/src/app/api/
web/supabase/
web/evals/
docs/producto/
.claude/
.githooks/
.github/
agentes/
CLAUDE.md
DESIGN.MD
package.json
package-lock.json
'
PERMITIDAS='
web/src/app/
web/src/components/
web/public/
web/tests/ui/
docs/superpowers/
'
# Perfil móvil: la lista negra común va primero; luego esta; luego la blanca.
PROHIBIDAS_MOVIL='
web/
mobile/app.config.
mobile/eas.json
mobile/ios/
mobile/android/
mobile/package.json
packages/core/
'
PERMITIDAS_MOVIL='
mobile/src/
mobile/assets/
mobile/tests/
docs/superpowers/
'

# perfil_de_rama <nombre> → web | movil
perfil_de_rama() {
  local n="${1:-}"
  n="${n#refs/heads/}"; n="${n#refs/remotes/origin/}"; n="${n#origin/}"
  case "$n" in
    equipo/mob-*) echo movil ;;
    *) echo web ;;
  esac
}

# motivo_ruta <ruta> [perfil] → imprime el motivo si está FUERA de la frontera; nada si está dentro.
motivo_ruta() {
  local r="$1" perfil="${2:-web}" p base pk pn pr
  r="${r#./}"
  case "$r" in
    /*|*..*) echo "ruta absoluta o con '..': no se puede evaluar"; return ;;
  esac
  base="${r##*/}"
  case "$base" in
    .env.local.example|.env.example) ;;
    .env|.env.*) echo "archivo de secretos (.env*)"; return ;;
  esac
  for p in $PROHIBIDAS; do
    case "$p" in
      */) case "$r" in "$p"*) echo "prohibida para el equipo ($p**)"; return ;; esac ;;
      *)  [ "$r" = "$p" ] && { echo "prohibida para el equipo ($p)"; return; } ;;
    esac
  done
  if [ "$perfil" = "movil" ]; then
    for p in $PROHIBIDAS_MOVIL; do
      case "$p" in
        */) case "$r" in "$p"*) echo "prohibida para el perfil móvil ($p**)"; return ;; esac ;;
        *)  case "$r" in "$p"*) echo "prohibida para el perfil móvil ($p*)"; return ;; esac ;;
      esac
    done
    # packages/<nombre>/package.json prohibido; packages/<nombre>/{src,tests}/** permitido
    # (primer segmento = nombre de paquete; segundo = src o tests, exactos)
    case "$r" in
      packages/*)
        pk="${r#packages/}"
        pn="${pk%%/*}"; pr="${pk#*/}"
        case "$pn" in ""|.|..|core) ;; *)
          [ "$pr" != "$pk" ] && case "$pr" in
            package.json) echo "prohibida para el perfil móvil (packages/*/package.json)"; return ;;
            src/*|tests/*) return ;;
          esac ;;
        esac ;;
    esac
    for p in $PERMITIDAS_MOVIL; do
      case "$r" in "$p"*) return ;; esac
    done
  else
    for p in $PERMITIDAS; do
      case "$r" in "$p"*) return ;; esac
    done
  fi
  echo "fuera de la frontera (no está en la lista blanca)"
}

BASE="origin/main"; REPO="."; RUTA=""; OBJ=""; PERFIL=""; RAMA=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base|--repo|--ruta|--perfil|--rama)
      [ $# -lt 2 ] && { echo "ERROR: falta valor para $1" >&2; exit 2; } ;;
  esac
  case "$1" in
    --base) BASE="${2:-}"; shift 2 ;;
    --repo) REPO="${2:-}"; shift 2 ;;
    --ruta) RUTA="${2:-}"; shift 2 ;;
    --perfil) PERFIL="${2:-}"; shift 2 ;;
    --rama) RAMA="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    *) OBJ="$1"; shift ;;
  esac
done

case "$PERFIL" in
  ""|web|movil) ;;
  *) echo "ERROR: --perfil debe ser web o movil (recibí '$PERFIL')" >&2; exit 2 ;;
esac

rama_actual() { git -C "$REPO" symbolic-ref --quiet --short HEAD 2>/dev/null || true; }

# Perfil: --perfil > --rama > rama del modo rama / B del rango > rama actual > web.
if [ -z "$PERFIL" ]; then
  if [ -n "$RAMA" ]; then
    PERFIL=$(perfil_de_rama "$RAMA")
  elif [ -n "$RUTA" ] || [ -z "$OBJ" ]; then
    PERFIL=$(perfil_de_rama "$(rama_actual)")
  else
    case "$OBJ" in
      *..*)
        B="${OBJ##*..}"
        case "$B" in
          ""|HEAD|*[!0-9a-f]*) ;;       # no es solo hex: se trata como nombre
          *) [ "${#B}" -ge 7 ] && B="" ;;   # parece sha: no sirve para inferir
        esac
        case "${OBJ##*..}" in ""|HEAD) B="" ;; esac
        if [ -n "$B" ]; then PERFIL=$(perfil_de_rama "$B"); else PERFIL=$(perfil_de_rama "$(rama_actual)"); fi ;;
      *) PERFIL=$(perfil_de_rama "$OBJ") ;;
    esac
  fi
fi

if [ -n "$RUTA" ]; then
  m=$(motivo_ruta "$RUTA" "$PERFIL")
  if [ -n "$m" ]; then echo "FUERA: $RUTA — $m"; exit 1; fi
  echo "DENTRO (perfil $PERFIL): $RUTA"; exit 0
fi

[ -z "$OBJ" ] && { echo "ERROR: falta la rama o el rango (uso: verificar-frontera.sh <rama>|<A>...<B>)" >&2; exit 2; }
case "$OBJ" in
  *..*) RANGO="$OBJ" ;;
  *)    RANGO="$BASE...$OBJ" ;;
esac

if ! archivos=$(git -C "$REPO" diff --name-only --no-renames "$RANGO" -- 2>/dev/null); then
  echo "ERROR: git no pudo calcular el diff de '$RANGO' en $REPO (¿fetch hecho? ¿existe la rama?). No apruebo." >&2
  exit 2
fi
if [ -z "$archivos" ]; then
  echo "OK (perfil $PERFIL): '$RANGO' no cambia archivos."
  exit 0
fi

fuera=0; total=0
while IFS= read -r f; do
  [ -z "$f" ] && continue
  total=$((total + 1))
  m=$(motivo_ruta "$f" "$PERFIL")
  if [ -n "$m" ]; then echo "FUERA: $f — $m"; fuera=$((fuera + 1)); fi
done <<EOF
$archivos
EOF

if [ "$fuera" -gt 0 ]; then
  echo "NO RESPETA LA FRONTERA: $fuera de $total archivos fuera. Si la historia lo necesita, el Productor lo pide a la sesión integradora (Felipe)."
  exit 1
fi
echo "OK (perfil $PERFIL): los $total archivos de '$RANGO' están dentro de la frontera."
exit 0
