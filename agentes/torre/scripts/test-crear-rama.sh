#!/usr/bin/env bash
# test-crear-rama.sh — línea ↔ prefijo de crear-rama.sh, en ensayo, con líneas de mentira.
# Uso: bash agentes/torre/scripts/test-crear-rama.sh   (no toca GitHub ni el repo real)
set -uo pipefail
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CR="$AQUI/crear-rama.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/crear-rama.XXXXXX")
trap 'rm -rf "$T"' EXIT
pasa=0; falla=0
ok()  { pasa=$((pasa+1)); }
mal() { falla=$((falla+1)); echo "FALLA: $*"; }

cd "$T" || exit 2
git init -q -b main --bare origen.git
git clone -q origen.git ai-personal-stylist-torre 2>/dev/null
( cd ai-personal-stylist-torre && git config user.email t@t && git config user.name t \
  && echo a > a && git add -A && git commit -qm base && git push -q origin main ) || exit 2
for n in 1 2; do
  git -C ai-personal-stylist-torre worktree add -q --detach "$T/ai-personal-stylist-linea-$n" origin/main 2>/dev/null || exit 2
done
export TORRE_RAIZ="$T/ai-personal-stylist-torre" TORRE_LINEAS_BASE="$T"

corre() { out=$(bash "$CR" "$@" 2>&1); rc=$?; }

corre mob-e1-h01 login "Entrar" --ensayo
{ [ "$rc" = 3 ] && echo "$out" | grep -q 'NO HECHO'; } && ok || mal "mob-* en línea 1 debe ser NO HECHO (rc=$rc: $out)"

corre mob-e1-h01 login "Entrar" --linea 2 --ensayo
{ [ "$rc" = 0 ] && echo "$out" | grep -q 'equipo/mob-e1-h01-login' && echo "$out" | grep -q 'linea-2'; } && ok || mal "mob-* con --linea 2 debe mostrar la rama en la línea 2 (rc=$rc: $out)"

corre ui-30 x "y" --linea 2 --ensayo
{ [ "$rc" = 3 ] && echo "$out" | grep -q 'NO HECHO'; } && ok || mal "ui-* en línea 2 debe ser NO HECHO (rc=$rc: $out)"

corre ui-30 x "y" --ensayo
{ [ "$rc" = 0 ] && echo "$out" | grep -q 'equipo/ui-30-x'; } && ok || mal "ui-* en línea 1 por defecto debe pasar (rc=$rc: $out)"

corre mob-e1-h02 reg "Registro" mob-e1-h01 --linea 2 --ensayo
{ [ "$rc" = 0 ] && echo "$out" | grep -q 'hilo.sh crear mob-e1-h02 "Registro" mob-e1-h01' && ! echo "$out" | grep -q -- '--linea'; } && ok || mal "--linea no es una dependencia (rc=$rc: $out)"

TORRE_LINEAS_BASE="$T/inexistente" corre mob-e1-h01 login "Entrar" --ensayo
{ [ "$rc" = 3 ] && echo "$out" | grep -q 'es móvil'; } && ok || mal "la línea↔prefijo se valida antes de mirar carpetas (rc=$rc: $out)"

corre mob-e1-h02 reg "Registro" --ensayo --linea 2
{ [ "$rc" = 3 ] && echo "$out" | grep -q 'dependencia inválida'; } && ok || mal "una dependencia que empieza con '-' debe ser NO HECHO, no una corrida real (rc=$rc: $out)"

# abrir-pr.sh: el id de una rama mob-e<n>-h<nn> se saca bien y encuentra su hilo
mkdir -p "$T/bin"; printf '#!/usr/bin/env bash\nexit 0\n' > "$T/bin/gh"; chmod +x "$T/bin/gh"
L2="$T/ai-personal-stylist-linea-2"
git -C "$L2" switch -q -c equipo/mob-e1-h01-login 2>/dev/null
mkdir -p "$L2/docs/superpowers/hilos"; printf '# Hilo mob-e1-h01 — Entrar\n' > "$L2/docs/superpowers/hilos/mob-e1-h01.md"
out=$(PATH="$T/bin:$PATH" bash "$AQUI/abrir-pr.sh" 2 --ensayo 2>&1); rc=$?
echo "$out" | grep -q 'no existe el hilo' && mal "abrir-pr.sh no halló el hilo de mob-e1-h01 (rc=$rc: $out)" || ok

echo "crear-rama: $pasa pasan, $falla fallan"
[ "$falla" -eq 0 ]
