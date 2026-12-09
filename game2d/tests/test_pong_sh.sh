#!/usr/bin/env bash
# Self-check do examples/pong.sh: num pty (script), o terminal deve estar cru durante o jogo
# e igual ao original depois de um timeout. Pula (exit 0) se `script` nao existir.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
pong="$here/../examples/pong.sh"
if ! command -v script >/dev/null 2>&1; then echo "SKIP test_pong_sh (sem script)"; exit 0; fi
inner="$(mktemp)"
trap 'rm -f "$inner"' EXIT
cat > "$inner" <<EOF
#!/usr/bin/env bash
before="\$(stty -g)"
PONG_TIMEOUT=6 bash "$pong" >/dev/null 2>&1 &
bp=\$!
sleep 4
during="\$(stty -g)"
wait "\$bp"
after="\$(stty -g)"
[ "\$before" != "\$during" ] && echo "cru_durante=sim" || echo "cru_durante=nao"
[ "\$before" = "\$after" ] && echo "restaurado=sim" || echo "restaurado=nao"
EOF
out="$(timeout 120 script -qec "bash $inner" /dev/null </dev/null | tr -d '\r')"
echo "$out"
if echo "$out" | grep -q "cru_durante=sim" && echo "$out" | grep -q "restaurado=sim"; then
    echo "PASS test_pong_sh"; exit 0
fi
echo "FAIL test_pong_sh"; exit 1
