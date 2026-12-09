#!/usr/bin/env bash
# Self-check do examples/pong.sh com sinais e com um filho que ignora SIGTERM.
# Num pty (script): envia INT, TERM e HUP ao pong.sh e confere que o terminal volta ao original.
# Depois roda com um `ofs` falso que ignora SIGTERM: o pong.sh tem de esperar o filho e restaurar.
# Pula (exit 0) se `script` nao existir.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
pong="$here/../examples/pong.sh"
if ! command -v script >/dev/null 2>&1; then echo "SKIP test_pong_sinais (sem script)"; exit 0; fi
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

run_case() { # $1 = sinal, $2 = PATH para o ofs (vazio = real)
  local sig="$1" path_extra="$2" inner="$work/inner_$1.sh"
  cat > "$inner" <<EOS
#!/usr/bin/env bash
before="\$(stty -g)"
(trap - INT; PATH="$path_extra:\$PATH" exec bash "$pong" >/dev/null 2>&1) &
bp=\$!
sleep 2
kill -$sig "\$bp" 2>/dev/null
wait "\$bp"
after="\$(stty -g)"
[ "\$before" = "\$after" ] && echo "restaurado_$sig=sim" || echo "restaurado_$sig=nao"
EOS
  timeout 60 script -qec "bash $inner" /dev/null </dev/null | tr -d '\r' | grep "restaurado_"
}

stub="$work/stub"; mkdir -p "$stub"
cat > "$stub/ofs" <<'EOS'
#!/usr/bin/env bash
trap '' TERM
sleep 3
exit 0
EOS
chmod +x "$stub/ofs"

fail=0
out=""
for sig in INT TERM HUP; do
  out+="$(run_case "$sig" "")"$'\n'
done
out+="$(run_case TERM "$stub")"$'\n'
echo "$out" | sed '/^$/d'
echo "$out" | grep -q "restaurado_INT=sim" || fail=1
echo "$out" | grep -q "restaurado_TERM=sim" || fail=1
echo "$out" | grep -q "restaurado_HUP=sim" || fail=1
if [ "$fail" -eq 0 ]; then echo "PASS test_pong_sinais"; exit 0; fi
echo "FAIL test_pong_sinais"; exit 1
