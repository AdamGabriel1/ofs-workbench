#!/usr/bin/env bash
# Roda tools/benchcmp.ofs sobre um manifesto curto e confere a estrutura da tabela.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/.."
out="$(mktemp)"
trap 'rm -f "$out"' EXIT
printf '%s\n' 'runs 3' 'aquecimento 1' '# comentario' 'rapido | true' 'lento | sleep 0.2' 'quebrado | false' 'sem barra' > "$out.in"
ofs run "$root/tools/benchcmp.ofs" < "$out.in" > "$out" 2>&1
rm -f "$out.in"
fail=0
check() { if grep -q -- "$1" "$out"; then echo "PASS $2"; else echo "FAIL $2"; cat "$out"; fail=1; fi; }
check '^| teste | mediana (ms)' "cabecalho da tabela"
check '^| rapido | ' "linha do teste rapido"
check '^| lento | ' "linha do teste lento"
check '| quebrado | falhou |' "comando que falha aparece como falhou"
check '| rapido |.* 1,00x |' "mais rapido tem razao 1,00x"
check 'linha ignorada (falta' "linha sem '|' e reportada"
check 'Execucoes medidas por teste: 3 (aquecimento: 1)' "resumo de execucoes"
exit $fail
