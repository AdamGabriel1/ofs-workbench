#!/usr/bin/env bash
set -u
here="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HOME/.local/bin/ofs.env" ]; then set -a; . "$HOME/.local/bin/ofs.env"; set +a; fi
fail=0
out="$(ofs run "$here/test_editor_core.ofs" 2>&1)"; echo "$out"
if echo "$out" | grep -q "casos, 0 falhas"; then echo "PASS test_editor_core"; else echo "FAIL test_editor_core"; fail=1; fi
bash "$here/test_editor_http.sh" || fail=1
exit $fail
