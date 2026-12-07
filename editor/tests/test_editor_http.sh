#!/usr/bin/env bash
# Sobe o editor sobre uma copia temporaria do workspace e testa as rotas.
set -uo pipefail
trap '' PIPE
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/.."
OFS="${OFS:-ofs}"
port=$((20000 + RANDOM % 20000))
ws="$(mktemp -d)"
printf 'ola mundo\n' > "$ws/ola.txt"
printf '# Notas\n' > "$ws/notas.md"
mkdir -p "$ws/sub" && printf 'sub\n' > "$ws/sub/dentro.txt"
status=0
pass() { echo "PASS $1"; }
fail() { echo "FAIL $1"; status=1; }

(cd "$root" && EDITOR_ROOT="$ws" EDITOR_PORT="$port" OFS_CRYSTALLIZE=0 "$OFS" run lib/editor_server.ofs >/dev/null 2>&1) &
for _ in $(seq 1 100); do
  if (exec 3<>/dev/tcp/127.0.0.1/$port) 2>/dev/null; then break; fi
  sleep 0.2
done
get() { curl -s -i "http://127.0.0.1:$port$1"; }

resp=$(get "/")
if [[ "$resp" == *"HTTP/1.1 200"* && "$resp" == *"notas.md"* && "$resp" == *"ola.txt"* ]]; then pass "lista arquivos da raiz"; else fail "lista"; fi

resp=$(get "/view?p=notas.md")
if [[ "$resp" == *"HTTP/1.1 200"* && "$resp" == *"Notas"* ]]; then pass "visao com realce abre arquivo"; else fail "visao"; fi

resp=$(get "/view?p=..%2Fetc%2Fpasswd")
if [[ "$resp" == *"HTTP/1.1 400"* ]]; then pass "visao: traversal rejeitado (400)"; else fail "visao traversal"; fi

resp=$(get "/")
if [[ "$resp" == *"<details"* && "$resp" == *"/view?p=notas.md"* ]]; then pass "arvore com details e link de visao"; else fail "arvore"; fi

resp=$(get "/edit?p=notas.md")
if [[ "$resp" == *"HTTP/1.1 200"* && "$resp" == *"# Notas"* ]]; then pass "abre arquivo"; else fail "abre arquivo"; fi

resp=$(get "/edit?p=..%2Fetc%2Fpasswd")
if [[ "$resp" == *"HTTP/1.1 400"* ]]; then pass "traversal rejeitado (400)"; else fail "traversal"; fi

resp=$(get "/edit?p=.oculto.txt")
if [[ "$resp" == *"HTTP/1.1 400"* ]]; then pass "arquivo oculto rejeitado"; else fail "oculto"; fi

resp=$(get "/edit?p=nao-existe.txt")
if [[ "$resp" == *"HTTP/1.1 404"* ]]; then pass "arquivo inexistente -> 404"; else fail "inexistente"; fi

resp=$(curl -s -i -X POST --data 'p=ola.txt&c=linha+um%0Acom+%3Cb%3E' "http://127.0.0.1:$port/save")
if [[ "$resp" == *"HTTP/1.1 200"* && "$resp" == *"Salvo."* ]] && [ "$(cat "$ws/ola.txt")" = "$(printf 'linha um\ncom <b>')" ]; then
  pass "salva com quebra de linha e caracteres especiais"
else
  fail "salvar (conteudo: $(cat "$ws/ola.txt" | tr '\n' '|'))"
fi

resp=$(curl -s -i -X POST --data 'p=../fora.txt&c=x' "http://127.0.0.1:$port/save")
if [[ "$resp" == *"HTTP/1.1 400"* && ! -e "$ws/../fora.txt" ]]; then pass "salvar fora da raiz rejeitado"; else fail "salvar fora"; fi

resp=$(curl -s -i -X POST --data 'p=ola.txt&c=a%0D%0Ab' "http://127.0.0.1:$port/save")
if [[ "$resp" == *"HTTP/1.1 200"* ]] && [ "$(cat "$ws/ola.txt")" = "$(printf 'a\nb')" ]; then
  pass "salva CRLF do navegador como LF"
else
  fail "CRLF"
fi

# symlink dentro da raiz apontando para fora: view, edit e save recusam
out="$(mktemp -d)"
printf 'segredo\n' > "$out/segredo.txt"
ln -s "$out/segredo.txt" "$ws/link.txt"
ln -s "$out" "$ws/dir-link"
resp=$(get "/view?p=link.txt")
if [[ "$resp" == *"HTTP/1.1 400"* && "$resp" != *segredo* ]]; then pass "visao recusa symlink para fora"; else fail "visao symlink"; fi
resp=$(get "/edit?p=link.txt")
if [[ "$resp" == *"HTTP/1.1 400"* && "$resp" != *segredo* ]]; then pass "edicao recusa symlink para fora"; else fail "edicao symlink"; fi
resp=$(get "/edit?p=dir-link%2Fsegredo.txt")
if [[ "$resp" == *"HTTP/1.1 400"* && "$resp" != *segredo* ]]; then pass "edicao recusa diretorio-link para fora"; else fail "dir-link"; fi
resp=$(curl -s -i -X POST --data 'p=link.txt&c=invadido' "http://127.0.0.1:$port/save")
if [[ "$resp" == *"HTTP/1.1 400"* && "$(cat "$out/segredo.txt")" = "segredo" ]]; then pass "salvar recusa symlink para fora"; else fail "salvar symlink"; fi
rm -rf "$out"

for pid in $(ss -ltnp 2>/dev/null | grep ":$port " | grep -o 'pid=[0-9]*' | cut -d= -f2); do kill "$pid" 2>/dev/null; done
rm -rf "$ws"
exit $status
