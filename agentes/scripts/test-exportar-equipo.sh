#!/usr/bin/env bash
# test-exportar-equipo.sh — pruebas negativas de exportar-equipo.py con copias temporales (no toca los archivos reales).
set -uo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"; AGENTES="$(dirname "$AQUI")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
P=0; F=0
ok()  { P=$((P+1)); }
mal() { F=$((F+1)); echo "FALLA: $*"; }

# (a) configuración que asigna expo-upgrade a qa → código 1 y menciona expo-upgrade
python3 -I - "$AGENTES/configuracion-bots.json" "$T/cfg.json" <<'PY'
import json, sys
c = json.load(open(sys.argv[1], encoding="utf-8")); c["skills"]["qa"].append("expo-upgrade")
json.dump(c, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False)
PY
out=$(EQUIPO_CONFIG="$T/cfg.json" python3 -I "$AQUI/exportar-equipo.py" --verificar 2>&1); rc=$?
[ "$rc" -eq 1 ] && ok || mal "(a) esperaba código 1, dio $rc"
echo "$out" | grep -q "expo-upgrade" && ok || mal "(a) la salida no menciona expo-upgrade"

# (b) un SOUL con texto después del bloque común → código 1, en verificar y en escritura, sin tocar nada
cp -R "$AGENTES/bots" "$T/bots"
printf '\n## Sección ajena\nTexto que la sincronización borraría.\n' >> "$T/bots/productor/SOUL.md"
antes=$(cksum < "$T/bots/productor/SOUL.md")
for modo in "--verificar" ""; do
  out=$(EQUIPO_BOTS="$T/bots" python3 -I "$AQUI/exportar-equipo.py" $modo 2>&1); rc=$?
  [ "$rc" -eq 1 ] && ok || mal "(b) '$modo' esperaba código 1, dio $rc"
  echo "$out" | grep -q "texto después del bloque común" && ok || mal "(b) '$modo' no reporta el texto ajeno"
done
[ "$(cksum < "$T/bots/productor/SOUL.md")" = "$antes" ] && ok || mal "(b) el modo escritura modificó el SOUL"

# (c) el estado real del repo pasa
python3 -I "$AQUI/exportar-equipo.py" --verificar >/dev/null 2>&1 && ok || mal "(c) --verificar real no pasa"

echo "exportar-equipo: $P pasan, $F fallan"; [ "$F" -eq 0 ]
