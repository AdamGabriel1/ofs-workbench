#!/usr/bin/env bash
set -u
here="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HOME/.local/bin/ofs.env" ]; then set -a; . "$HOME/.local/bin/ofs.env"; set +a; fi
status=0
out="$(ofs run "$here/test_game2d.ofs" 2>&1)"; echo "$out"
if echo "$out" | grep -q "casos, 0 falhas"; then echo "PASS test_game2d"; else echo "FAIL test_game2d"; status=1; fi
out="$(ofs run "$here/test_pong.ofs" 2>&1)"; echo "$out"
if echo "$out" | grep -q "casos, 0 falhas"; then echo "PASS test_pong"; else echo "FAIL test_pong"; status=1; fi
out="$(bash "$here/test_pong_sh.sh" 2>&1)"; echo "$out"
if echo "$out" | grep -qE "^(PASS|SKIP) "; then :; else status=1; fi
out="$(bash "$here/test_pong_sinais.sh" 2>&1)"; echo "$out"
if echo "$out" | grep -qE "^(PASS|SKIP) "; then :; else status=1; fi
exit $status
