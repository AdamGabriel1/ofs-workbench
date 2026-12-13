# Fase 3 do plano (IDEIAS-OFS.md)

Tres projetos em OFS, todos com testes:

| Pasta | O que e | Como testar |
|---|---|---|
| `tools/benchcmp.ofs` + `lib/benchstats.ofs` | Compara comandos por tempo de parede e imprime tabela Markdown | `bash tests/run.sh` (na raiz) |
| `editor/` | Editor de arquivos de texto no navegador, sobre `ofsweb` | `bash editor/tests/run.sh` |
| `game2d/` | Motor 2D minimo (colisao AABB, gravidade, render PPM) | `bash game2d/tests/run.sh` |

Todos os runners carregam `~/.local/bin/ofs.env` (OFSCC, OFS_RUNTIME, OFS_STDLIB) quando o arquivo existe.

## Benchmark

```
ofs run tools/benchcmp.ofs < manifesto.txt > resultado.md
```

Manifesto:

```
runs 5
aquecimento 1
rapido | ./meu_programa_v1
lento  | ./meu_programa_v0
```

Cada linha `rotulo | comando` roda via `/bin/sh -c`. A tabela mostra mediana, minimo, media e
a razao em relacao ao mais rapido. Comando com codigo de saida diferente de 0 aparece como "falhou".

## Editor

```
cd editor && EDITOR_ROOT=workspace EDITOR_PORT=8090 ofs run lib/editor_server.ofs
```

Requer o repositorio `ofsweb` clonado ao lado deste (`../ofsweb` a partir da raiz deste repositorio):
`editor/lib/editor_server.ofs` faz `attach {F:../../../ofsweb/lib/ofsweb.ofs}`, resolvido em tempo de compilacao;
sem esse layout o `ofs run` falha ao carregar o `attach`.

Rotas: `GET /` lista arquivos, `GET /edit?p=`, `POST /save`. Caminhos so aceitam
`[A-Za-z0-9_.-/]`, sem `..`, sem segmentos ocultos e so extensoes de texto. Links simbolicos que saem da
raiz sao recusados (o caminho real e checado). Escuta em 127.0.0.1.

## Motor 2D

`game2d/lib/game2d.ofs`. O mundo e um `Array<Array<stone>>` com colunas
(x, y, largura, altura, vx, vy, dinamico, no chao, cor, vivo). Exemplo que grava `quadro.ppm`:
`ofs run examples/bola.ofs`.

## Limitacoes e licoes registradas

- **Monolith passado por valor dentro de laco vaza pilha.** Testado: ~25 mil chamadas
  com um `monolith` como argumento causam falha de segmentacao. Por isso o motor usa
  `Array<Array<stone>>`. Arrays como argumento nao apresentaram o problema em 1 milhao de chamadas.
- `forge` dentro de laco: o motor 2D declara as variaveis fora dos laços por cautela.
- O motor nao tem janela; a saida e PPM. Sem tunelamento: velocidade menor que a menor caixa.
- Os testes do motor geram 4800 verificacoes com semente fixa, e o editor usa so o servidor local.
- Dinamica x dinamica nao colide: so dinamica x estatica (chao, paredes) e resolvido. Duas caixas dinamicas se atravessam.
