#!/usr/bin/env bash
# Roda o Pong restaurando o terminal ao sair, inclusive por SIGTERM/SIGINT/SIGHUP.
# Uso: examples/pong.sh   (PONG_TIMEOUT=segundos para encerrar sozinho; opcional)
# Rode sempre por aqui: `ofs run` direto deixa o terminal em modo cru se for morto.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
state="$(stty -g </dev/tty 2>/dev/null)" || state=""
restore() { [ -n "$state" ] && stty "$state" </dev/tty 2>/dev/null; }
trap restore EXIT

cmd=(ofs run examples/pong.ofs)
# --foreground: o filho continua no grupo do terminal, senao o stty dele leva SIGTTOU.
if [ -n "${PONG_TIMEOUT:-}" ]; then cmd=(timeout --foreground "$PONG_TIMEOUT" "${cmd[@]}"); fi

cd "$here/.." || exit 1
"${cmd[@]}" &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null' INT TERM HUP
wait "$pid"; rc=$?
# espera o filho de fato terminar antes de restaurar (wait pode voltar cedo por causa do trap)
while kill -0 "$pid" 2>/dev/null; do wait "$pid"; rc=$?; done
exit "$rc"
