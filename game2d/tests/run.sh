#!/usr/bin/env bash
set -u
here="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HOME/.local/bin/ofs.env" ]; then set -a; . "$HOME/.local/bin/ofs.env"; set +a; fi
out="$(ofs run "$here/test_game2d.ofs" 2>&1)"; echo "$out"
if echo "$out" | grep -q "casos, 0 falhas"; then echo "PASS test_game2d"; exit 0; else echo "FAIL test_game2d"; exit 1; fi
