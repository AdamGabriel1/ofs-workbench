# game2d

Motor 2D minimo em OFS para terminal. Simula caixas AABB com gravidade e colisao, desenha
em grade de texto ou em PPM, le teclas via stty. Nao abre janela.

Exemplo de jogo: `examples/pong.ofs` (Pong contra IA). Outro exemplo: `examples/bola.ofs`.

## API publica

Mundo: `Array<Array<stone>>` com colunas paralelas indexadas pelo id da entidade. Criar com
`g2d.new_world()`, adicionar caixas com `g2d.add_box`.

- `new_world()`: mundo vazio.
- `add_box(w, x, y, larg, alt, dinamico, cor)`: adiciona uma caixa e devolve o id.
- `set_pos(w, id, x, y)`: teleporta a entidade.
- `set_velocity(w, id, vx, vy)`: define a velocidade.
- `move(w, id, vx)`: velocidade horizontal (entrada do jogador).
- `jump(w, id, forca)`: pulo, so se estiver no chao; devolve true se pulou.
- `x(w, id)`, `y(w, id)`, `vx(w, id)`, `vy(w, id)`: leitura de posicao e velocidade.
- `live(w, id)`, `on_ground(w, id)`: estado da entidade.
- `remove(w, id)`: remove a entidade (nao colide, nao se move, nao aparece; o id nao e reusado).
- `count(w)`: numero de entidades (inclui removidas).
- `overlap(w, a, b)`: sobreposicao estrita de duas caixas.
- `step(w, gravidade)`: um passo fisico (gravidade, depois X e Y com colisao).
- `penetrations(w)`: quantas dinamicas estao sobrepostas a estaticas (0 depois de `step`).
- `render_ppm(w, larg, alt)`: imagem PPM (P3, ASCII) como texto.
- `grade_texto(w, larg, alt, simbolos)`: grade de caracteres; `simbolos[id]` e o caractere da entidade.
- `game2d_entrada_inicio()`: ativa o modo cru; devolve false se nao houver stty.
- `game2d_entrada_fim()`: restaura o terminal (idempotente).
- `game2d_tecla()`: proxima tecla (codigo do byte) ou 0; nao bloqueia.
- `game2d_quadro(ms)`: espera `ms` milissegundos.
- `game2d_desenha_terminal(w, larg, alt, simbolos)`: limpa a tela (ANSI) e desenha a grade.

## Testes

```
bash game2d/tests/run.sh
```

Roda `test_game2d.ofs`, `test_pong.ofs` e `test_pong_sh.sh`. Cada um deve imprimir `PASS`.
`test_pong_sh.sh` usa `script` para criar um pty; sem `script` ele e pulado (`SKIP`).

## Rodar o Pong

```
game2d/examples/pong.sh
PONG_TIMEOUT=30 game2d/examples/pong.sh    # encerra sozinho apos 30 s
```

Use sempre `pong.sh`, nao `ofs run examples/pong.ofs` direto. `pong.sh` salva o estado do
terminal (`stty -g`) e o restaura ao sair, inclusive com SIGTERM, SIGINT ou SIGHUP. Se o
processo for morto sem isso, o terminal fica em modo cru (sem eco) e precisa de `stty sane`.

Testado em pty (Linux) com SIGINT, SIGTERM e SIGHUP, e com um filho que ignora SIGTERM
(`tests/test_pong_sinais.sh`). Nao testado em macOS.

O `PONG_TIMEOUT` usa `timeout --foreground`. Sem `--foreground`, o filho do `timeout` fica
em outro grupo de processos e o `stty` dele recebe SIGTTOU ao tocar o terminal.

## Controles

- `W` sobe, `S` desce a raquete do jogador (esquerda).
- `Q` ou Ctrl+C sai. O placar final e impresso.

## Limitacoes

- Sem janela: apenas terminal.
- Somente POSIX: a entrada usa `stty` via `/dev/tty`. Testado so em Linux; macOS nao foi testado.
- Colisao dinamica x dinamica nao existe: duas caixas dinamicas se atravessam. Colisao so
  entre dinamica e estatica.
- Sem tunelamento: velocidade nao pode passar do tamanho da menor caixa por passo.
- PPM so serve para saida estatica (um quadro). Nao ha animacao em PPM.
- Sem `pong.sh`, SIGTERM deixa o terminal em modo cru (ver acima). O programa OFS nao tem
  `finally`/`trap`, entao so a restauracao no shell cobre isso.
- Um monolith passado por valor dentro de laco vaza pilha (ver comentario no topo de
  `lib/game2d.ofs`).

## Aviso `ofs check`: stratum fault, claim rift

`ofs check` imprime, por modulo, a linha `stratum fault (padrao), claim rift`. Isso e um
relatorio, nao um erro: `check` termina com rc 0 e `Verificando ok`.

- `stratum fault (padrao)` e o estrato default. Todos os modulos o mostram, inclusive os da
  stdlib (`strbuf`, `process`, `chrono`).
- `claim rift` vem do `claim rift` em `lib/game2d.ofs`, necessario para a chamada `read(2)`
  (`_g2d_read`). Ele nao e removido, porque sem ele a chamada FFI nao compila.

Este aviso e conhecido e nao e suprimido.
