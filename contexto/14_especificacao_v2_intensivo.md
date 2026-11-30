# 14 · Especificação técnica da versão 2 (intensivo de 2 dias)

> **Número de dias configurável (decidido em 29/11):** implementar com uma constante `TOTAL_DIAS` e uma tabela de dias. **Entrega/apresentação: 2 dias** (tabela abaixo). **Versão final do jogo: 7 dias** (dia 1 tutorial; dias 2–3 com 3 cartões; dia 4 com 2 cartões + avaliação parcial de 5 perguntas e ranking parcial; dias 5–6 com 4 cartões; dia 7 avaliação final). Dificuldade dos 7 dias: `montar_sm` 6 → 9 → 12 quadros (dias 1–2, 3–4, 5–6). Variar fotos, erros e pedidos para não ficar repetitivo.

Decidida em 29/11 à noite pelo Gustavo; reduzida de 7 para **2 dias** na mesma noite para caber no prazo. A história e as falas estão em `13_mundo_e_roteiro.md`; este arquivo diz **como implementar**. **Implementada em 29/11/2026** em `jogo/` (a v1 está guardada em `jogo_v1/`). Critérios abaixo conferidos por `ferramentas/testar_jogo.js` (com mídias provisórias).

## Antes de começar

- **A versão 1 já cumpre o enunciado.** A versão 2 é melhoria. Se o prazo apertar (entrega 30/11), entregar a v1 com as mídias reais e implementar a v2 depois.
- Implementar em cima do HTML atual (mesma pasta `jogo/`), reaproveitando os minigames. Não reescrever do zero.
- Guardar a v1 antes: copiar `jogo/` para `jogo_v1/` (sem apagar nada).
- Depois de implementar: atualizar `ferramentas/testar_jogo.js`, os textos de `gerar_relatorio.py` e `gerar_slides.js` (fluxo, finais, número de telas) e `03_escopo_do_jogo.md`.

## O que muda em relação à v1

| v1 (atual) | v2 |
| --- | --- |
| Mesa com 5 cartões | Mesa com quadro kanban (tarefas do dia), manual, TV, elevador, calendário |
| 2 tarefas fixas, feitas uma vez | 2 dias; 3 cartões por dia (mín. 1 de cada minigame) |
| Revisões de Beto, Ana, Carla e Davi | Revisões de "Entrega #NNN", sem personagem |
| Robô compete pela vaga | Robô é a IA do estúdio que ajuda; rivais são 3 candidatos (só no ranking) |
| Gerente só citada | Gerente fala na chegada, na manhã do dia 2 (retorno) e no resultado |
| 1 quiz de 10 | Avaliação final no fim do dia 2 (10 de 30), sem parcial |
| 3 finais por % | 3 finais pela posição no ranking (1º–2º, 3º, 4º) |

## Estado

```js
estado = {
  dia: 1,                       // 1..2
  cartoes: [],                  // do dia atual: {id, tipo, params, status:'afazer'|'fazendo'|'feito', acertou:null|true|false, dicas:0}
  historico: [],                // um item por dia: {dia, total, acertos, temaMaisErrado, dicas}
  final: null,                  // idem
  rivais: [],                   // sorteados no início: [{nome:'Bia', base:85}, {nome:'Léo', base:68}, {nome:'Rafa', base:52}] com ±5
  manualVisto: false, musica: true, musicaIniciada: false
}
```

## Geração dos cartões (início de cada dia)

Tipos: `montar_sm`, `revisar_sm`, `ajustar_fps`, `revisar_fps`.

| Dia | Total | Regra |
| --- | --- | --- |
| 1 | 3 | `montar_sm` + `ajustar_fps` + 1 sorteado entre as revisões (tutorial, fácil) |
| 2 | 3 | 1 de Stop Motion + 1 de FPS + 1 sorteado (difícil); depois, a avaliação final |

"1 de Stop Motion" = `montar_sm` ou `revisar_sm`; "1 de FPS" = `ajustar_fps` ou `revisar_fps`. No dia 2, preferir os tipos que não apareceram no dia 1.

Parâmetros por dificuldade:

| Tipo | Dia 1 (1º cartão) | Dia 1 (seguintes) | Dia 2 |
| --- | --- | --- | --- |
| `montar_sm` | 6 quadros (subconjunto em ordem dos 12) | 9 quadros | 12 quadros |
| `revisar_sm` | erro: 2 quadros trocados distantes, ou correta | trocados vizinhos, ou 1 quadro faltando, ou correta | 1 quadro repetido, ou trocados vizinhos, ou correta |
| `ajustar_fps` | pedido "o cliente quer {6/12/24} fps" | idem | pedido em texto técnico: "padrão do cinema" (24), "metade do cinema" (12), "animação limitada" (6) |
| `revisar_fps` | regra 24; entrega 6 ou 24 | regra 24 ou 12; entrega 6, 12 ou 24 | diferenças pequenas (12 × 24) |

Cerca de 50% das revisões devem ser corretas (aprovar), para não virar "sempre devolver".

`ajustar_fps`: reaproveita a bola do minigame FPS; o jogador escolhe 6/12/24 e confirma; acerta se escolheu a taxa pedida. `montar_sm` e `revisar_sm` reaproveitam `stopmotionMontar` e `inspecao` da v1, trocando "Beto/Ana" por "Entrega #NNN".

## Kanban (tela da mesa)

- Quadro com 3 colunas: **A fazer**, **Fazendo**, **Feito**. Cartão = texto do tipo + parâmetro curto ("Montar stop motion · 9 quadros"), cor por minigame (Stop Motion `#7fa7d9`, FPS `#ffd166`, avaliação `#ff8a3d`), ícone de carimbo nos de revisão, texto `#141a26`.
- Clicar num cartão de "A fazer" → vai para "Fazendo" e abre a tarefa. Ao concluir → "Feito" com selo verde ou vermelho (acertou/errou é revelado na hora, como na v1).
- Voltar à mesa no meio de uma tarefa: o cartão volta para "A fazer" (sem penalidade).
- "A fazer" vazio → no dia 1, botão **Encerrar o dia** → resumo (tarefas, acertos, dicas) → fala do Quadrinho → manhã do dia 2; no dia 2, botão **Fazer a avaliação final**.
- Calendário "Dia 1 de 2" / "Dia 2 de 2" sempre visível (HUD).
- Manual, TV e elevador continuam clicáveis.

## Perguntar ao Quadrinho

Botão em toda tarefa. Mostra uma dica curta do tipo de tarefa e abre o manual na página relacionada (Stop Motion → p. 3; FPS → p. 4). Conta em `cartao.dicas`. Não muda a pontuação; o retorno da gerente comenta se usou (frase extra opcional).

## Manhã (dia 2)

Gerente com retrato (expressão conforme o resultado) e o texto de retorno do dia anterior, conforme o % de acerto:

| % do dia anterior | Expressão | Texto (de `13_mundo_e_roteiro.md`) |
| --- | --- | --- |
| 100 | satisfeita | "Revisei tudo o que você fez ontem: {n} de {n} corretas. Excelente. Continue assim." |
| 70–99 | satisfeita | "Revisei suas entregas de ontem: {x} de {n} corretas. Bom trabalho, continue assim." |
| 40–69 | séria | "{x} de {n} corretas ontem. Dá para melhorar: revise no manual a parte de {tema}." |
| < 40 | preocupada | "Só {x} de {n} corretas. Use o Quadrinho para pesquisar antes de entregar. Amanhã quero ver melhora." |

`{tema}` = "stop motion" ou "quadros por segundo", o minigame com mais erros. Depois do retorno, a frase sobre o uso da IA (ver roteiro).

## Avaliações e ranking

- **Final (fim do dia 2):** 10 perguntas sorteadas de 30 (regra da v1: pelo menos 1 de `stopmotion` e 1 de `fps`). Depois, o ranking.
- **Nota dos rivais:** `base ± random(0..5)` sorteado em cada avaliação, limitado a 0–100. Bases: Bia 85, Léo 68, Rafa 52.
- **Posição:** ordenar por nota; empate com o jogador → vence o jogador se o acerto total das tarefas da semana for ≥ 70%, senão o rival.
- Tela de ranking: tabela vetorial com posição, nome, nota; linha do jogador destacada; linha de corte entre 2º e 3º ("2 vagas").

## Finais

| Posição | Título | Ações |
| --- | --- | --- |
| 1º ou 2º | Contratado! | Créditos · Jogar de novo |
| 3º | Lista de espera | Refazer a avaliação final · Recomeçar o intensivo |
| 4º | Não foi desta vez | Refazer a avaliação final · Recomeçar o intensivo |

## Atalho de apresentação

Tecla `P` (ou botão escondido nos créditos) abre um menu com "Ir para o dia 2" e "Ir para a avaliação final", preenchendo o dia 1 com resultados médios. Ajuda a caber nos 15 minutos.

## Áudio

As 6 falas gravadas continuam com os mesmos nomes (`fala_01`…`fala_06`). Mudaram os textos da 1 e da 6 (ver `13_mundo_e_roteiro.md`, seção Falas principais). A gerente não tem voz (só texto).

## Critérios de pronto

- [x] Jogo abre em `file://`, sem internet, sem erros no console
- [x] Dia 1 mostra a apresentação da gerente e do Quadrinho e 3 cartões
- [x] Os dois dias têm pelo menos 1 cartão de Stop Motion e 1 de FPS
- [x] Retorno da manhã do dia 2 bate com os acertos do dia 1
- [x] Avaliação final no fim do dia 2 com ranking de 4
- [x] Os 3 finais alcançáveis (testar forçando notas)
- [x] Atalho de apresentação funciona
- [x] `ferramentas/testar_jogo.js` atualizado e passando
- [x] Quiz continua: banco de 30, sorteio, percentual exibido
