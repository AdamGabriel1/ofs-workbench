#!/usr/bin/env bash
# Suite da fase 3 (ferramenta de benchmark).
set -u
here="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HOME/.local/bin/ofs.env" ]; then set -a; . "$HOME/.local/bin/ofs.env"; set +a; fi
fail=0
out="$(ofs run "$here/test_benchstats.ofs" 2>&1)"
echo "$out"
if echo "$out" | grep -q "casos, 0 falhas"; then echo "PASS test_benchstats"; else echo "FAIL test_benchstats"; fail=1; fi
bash "$here/test_benchcmp.sh" || fail=1
exit $fail
