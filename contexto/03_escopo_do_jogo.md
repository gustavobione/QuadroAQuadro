# 03 · Escopo fechado do jogo

Descreve o que **está implementado** em `jogo_godot/` (Godot 4.7, versão da entrega) e em `jogo/` (HTML5, plano B), com o mesmo comportamento nas duas: a **versão 2**, intensivo de 2 dias, implementada em 29/11/2026. A v1 (mesa com 5 cartões, 2 tarefas fixas, quiz com 3 finais por percentual) está guardada em `jogo_v1/` como plano B. História e falas: `13_mundo_e_roteiro.md`; regras técnicas: `14_especificacao_v2_intensivo.md`. Ideia nova vai para "Fora da demo", não para o prazo.

## Godot (versão da entrega): escritório, computador e correção (29/11 à noite)

Pedido do Gustavo: o novato **faz e conserta**, não só aprova. No Godot (`jogo_godot/`) o fluxo ficou assim (o HTML em `jogo/` continua com o fluxo anterior, só como plano B):

- **Atualização 29/11 (tarde da noite), ver `16_plano_minigames_e_ensino.md`.** O que vale hoje:
- **Cenário em pixel art (30/11):** arte em `arte/cenario/` (originais 640 × 360) e `jogo_godot/assets/cenario/`, ampliada 2× sem suavizar. Escritório = `escritorio_fundo` + 3 objetos clicáveis (`obj_elevador`, `obj_quadro`, `obj_pc`): o clique só vale em cima do desenho (`ObjetoPixel`), e ao passar o mouse aparece um contorno branco (`*_contorno.png`, gerado da transparência) e a etiqueta. O **elevador, à esquerda, substitui a seta "Finalizar o dia"**: abre o painel `tela_elevador` (os círculos são os botões, o nome do andar fica na faixa). O quadro de perto usa `tela_quadro` (colunas A fazer, Em andamento, Concluído). O computador aparece dentro da moldura `tela_pc`, com o programa reduzido para 83,5%. Diálogos da gerente usam `escritorio_completo`. Calendário, progresso e "Menu inicial" ficam na parede, em cima à direita; o recado da gerente, sobre a mesa.
- (Versão anterior, provisória:) **Escritório** (`_tela_escritorio`, provisório com base na imagem de referência do Gustavo): quadro kanban no meio da parede, computador à direita, gerente à esquerda com balão, seta **"Finalizar o dia ▶"** (último dia: "Avaliação final ▶") embaixo à direita, "◀ Menu inicial" em cima à esquerda. Só o kanban e o computador são clicáveis. Sem TV e sem porta de elevador.
- **Quadro kanban** (`_tela_kanban`): 4 cartões por dia, fixos em `DIAS_GODOT` (dia 1: Montar SM, Ajustar FPS, Pedidos técnicas, Orçamento; dia 2: Corrigir SM ou FPS, CelFolha, Quadros-chave, Pedidos computador). **Sair no meio** deixa o cartão em Fazendo com o progresso guardado.
- **Computador** (`_tela_computador`, "Lanterna OS"): QuadroShop, VelociPlayer, Calculadora de Quadros 98, CelFolha, Interpola, Pedidos.exe, Manual e Bastidores (vídeo). Todo programa: barra laranja com "◀ Área de trabalho" no canto, área de trabalho à esquerda, ferramentas à direita, painel do **Quadrinho** embaixo à direita.
- **Quadrinho só existe no computador**: apresenta-se na 1ª vez no PC (fala 1 + definição de animação); na 1ª vez de cada tarefa pede para abrir o Manual e acompanha passo a passo (`TUTORIAL`, destaca o botão da vez); depois sempre lembra do Manual; ao concluir conta um "Você sabia?" (`VOCE_SABIA`).
- **Manual** (`_tela_manual`): 11 tópicos "Como fazer" (passo a passo + exemplo animado + "Por trás da tarefa" + botão para a página de teoria) e 7 páginas de teoria.
- **Tarefas**: corrigir e depois aprovar (selo 100% ou CORRIGIDO!); orçamento, quadros-chave e pedidos têm lote de itens (certo com ≥ 70%). Depois de responder, uma faixa "✓ Você acertou! / ✗ Você errou. A certa (em verde): …" e etiquetas "✓ sua resposta / ✗ sua resposta / ✓ certa" nas opções (03/12).
- **Montar SM (03/12)**: linha do tempo com casas livres (clique numa casa para escolher onde entra a foto, clique numa foto da linha para tirar, arrastar para trocar de lugar, empurrando as outras). Fotos estragadas para deixar de fora: câmera mexida, cores invertidas, espelhada ou de cabeça para baixo (fácil: 1 óbvia; normal: 1 mais sutil; difícil: 2).
- **CelFolha (03/12)**: cada casa é Desenhado/Vazio; os erros aparecem na animação (cenário redesenhado treme e muda de tom; personagem na Base fica parado como um clone; falta de personagem pisca) e numa tira "Quadro a quadro" com os 4 quadros parados. Ao aprovar, as casas certas ficam verdes e as erradas vermelhas. Contagem com a dica do certo só no fácil.
- **Interpola (03/12)**: Testar só liga depois de "Gerar intermediários"; sem eles a cena mostra só as 2 chaves, sem mensagem de erro. A animação toca uma vez e para no quadro final ("Fim. Clique em Testar para ver de novo"); o morph tem 17 quadros (15 intermediários), a rotação 9.
- **Primeira vez de cada tarefa (03/12)**: abre um modal "Primeira vez: <tarefa>" com um exemplo resolvido passo a passo (Anterior / Próximo / Começar a tarefa), com a demonstração desenhada ou um pedido de exemplo. Ao fechar, o Quadrinho destaca cada parte da tela (`TUTORIAL`). Os passos ficam em `AJUDA[..].passos` e aparecem no Manual, na seção "PASSO A PASSO DE UM EXEMPLO".
- **Mais clareza (03/12)**: Corrigir SM tem lupa ao passar o mouse (quadro ampliado com o anterior em transparência, como papel vegetal). Ajustar FPS no normal mostra a bola de referência do cliente (taxa escondida) acima da sua. Calculadora mostra a conta na faixa do resultado. Interpola tem um desenho da pose em cada botão. Quiz mostra "Por quê:" depois de cada resposta (`QUIZ[..].explica`). No pedido de etapas, cada botão mostra a posição certa depois de responder.
- **Dificuldade (03/12)**: botão "Dificuldade: Normal/Difícil/Fácil" na tela inicial (vale para o próximo Novo jogo, fica no save) desloca o nível de cada cartão em um. Por nível: CelFolha 1/2/3 erros; Interpola 1 pedido / 2 / 2 com até 2 campos errados; orçamento 3/4/5 contas; Pedidos 3/4/5 clientes.
- **Save automático** (30/11): um save só (`user://save.dat`, no Windows em `%APPDATA%\Godot\app_userdata\Quadro a Quadro\`), gravado ao entrar no escritório, abrir um cartão, concluir uma tarefa, trocar de dia, entrar na avaliação, ver o resultado e ao fechar a janela (progresso dentro da tarefa incluído). Tela inicial: **Continuar** (só com save) e **Novo jogo**; com save, o Novo jogo abre um aviso "Recomeçar do zero?" (Apagar e recomeçar / Cancelar). O teste usa `save_teste.dat`.
- **Botão Parar** ao lado de Testar em todos os testes que ficam em loop (QuadroShop montar e corrigir, CelFolha, Projetor) e no Interpola. No Interpola e no CelFolha, mudar uma chave, o caminho ou uma camada para a animação e volta ao quadro 1.
- **Elevador** (`_tela_elevador`): painel de botões redondos, número à esquerda e nome à direita; 3 Música e voz e 2 Vídeo trancados, 1 Animação (aqui), T Saída (encerra o dia, só com tudo em Feito).
- Exportado em `entrega/QuadroAQuadro.exe` (preset `jogo_godot/export_presets.cfg`, PCK embutido, `*.mid` incluído).

## História e personagens

- O jogador é um **candidato** no intensivo de 2 dias do **Estúdio Lanterna Mágica**: 4 candidatos, 2 vagas no setor de animação. Visto em primeira pessoa (estilo *Papers, Please*).
- **Helena Reynaud**, a gerente: fala só por texto, com retrato (provisório em código até haver desenho). Aparece na chegada, na manhã do dia 2 (retorno) e no resultado.
- **Quadrinho**, a IA do estúdio (robô de testes de linha): guia, dá dicas e abre o manual. Tem as 6 falas gravadas.
- **Bia, Léo e Rafa**: os outros candidatos, só no ranking. As entregas revisadas vêm "da equipe", como "Entrega #NNN".

## Fluxo (navegação não-linear)

```mermaid
flowchart LR
  T["Tela inicial"] --> A["Chegada<br/>(gerente)"]
  T --> CR["Créditos"]
  A --> E(("Escritório<br/>Dia 1 ou 2"))
  E <--> K["Quadro kanban<br/>A fazer · Fazendo · Feito"]
  K -->|"escolhe um cartão"| PC["Computador (Quadrinho)<br/>QuadroShop · VelociPlayer · Calculadora<br/>CelFolha · Interpola · Pedidos.exe"]
  E <--> PC
  PC -->|"sair no meio:<br/>fica em Fazendo"| E
  PC <--> MA["Manual<br/>como fazer, exemplo, teoria"]
  PC <--> V["Bastidores<br/>(vídeo)"]
  E -->|"dia 1: seta Finalizar o dia"| EL["Painel do elevador<br/>3 · 2 trancados · 1 · T"]
  EL -->|"Térreo, quadro vazio"| FD["Fim do dia<br/>(resumo)"]
  FD --> MH["Manhã do dia 2<br/>(retorno da gerente)"]
  MH --> E
  E -->|"dia 2: seta Avaliação final"| Q["Avaliação final<br/>10 perguntas de 30"]
  Q --> R{"Ranking<br/>4 candidatos"}
  R -->|"1º ou 2º"| C["Contratado"]
  R -->|"3º"| W["Lista de espera"]
  R -->|"4º"| N["Não foi desta vez"]
  style E fill:#ffe1cc,stroke:#ff8a3d,stroke-width:3px
```

(O mesmo diagrama está em `ferramentas/navegacao.mmd`, renderizado em `ferramentas/navegacao.png`.)

## Regras do intensivo

- `TOTAL_DIAS` = tamanho da tabela `DIAS` em `dados.js` (hoje 2). Dia 1: `montar_sm` + `ajustar_fps` + 1 revisão sorteada. Dia 2: 1 de Stop Motion + 1 de FPS + 1 sorteado, preferindo tipos que não apareceram no dia 1; depois, a avaliação final.
- Dificuldade (`nivel` por cartão na tabela): `montar_sm` 6 quadros (fácil), 9 (médio), 12 (difícil). `revisar_sm`: 50% correta; erros fácil = 2 quadros distantes trocados, médio = vizinhos trocados ou 1 faltando, difícil = 1 repetido ou vizinhos trocados. `ajustar_fps`: pedido 6/12/24; no dia 2 em texto técnico. `revisar_fps`: fácil regra 24 × entrega 6/24; médio regra 24 ou 12 × entrega 6/12/24; difícil 12 × 24; a taxa da entrega não aparece na tela (o jogador julga pela bola).
- Cada cartão vale 1 acerto ou 1 erro, revelado na hora. No `montar_sm`, conta a **primeira** vez que a linha completa é testada; depois dá para corrigir e ver o certo.
- Voltar à mesa no meio de uma tarefa devolve o cartão para "A fazer" sem penalidade.
- **Perguntar ao Quadrinho** (em toda tarefa): conta em `cartao.dicas`, abre o manual na p. 3 (Stop Motion) ou p. 4 (FPS) com a dica ao lado e o botão "Voltar à tarefa". Não muda a pontuação.
- Manhã do dia 2: fala da gerente pelo % do dia 1 (100 / 70–99 / 40–69 / < 40) com `{tema}` = minigame com mais erros, e a frase sobre uso da IA.
- Ranking: rivais = base (85, 68, 52) ± 5 sorteado a cada avaliação. Empate com o jogador: vence o jogador se acertou ≥ 70% das tarefas do intensivo.
- Finais: 1º–2º Contratado! (Créditos · Jogar de novo); 3º Lista de espera; 4º Não foi desta vez (Refazer a avaliação final · Recomeçar o intensivo).
- **Tecla P** (ou botão "Modo apresentação" nos créditos): menu com "Ir para o dia 2" e "Ir para a avaliação final"; os dias pulados ficam com 2 de 3 certas e 1 consulta à IA.

## Telas, uma por uma

| Tela (função em `jogo.js`) | O que tem | Regras |
| --- | --- | --- |
| Título (`telaTitulo`) | Logo (SVG do Figma, ou texto provisório), subtítulo, Começar, Créditos, flipbook do stop motion a 8 fps, música | A música MIDI só começa ao clicar em Começar |
| Chegada (`iniciarJogo`) | Diálogo: gerente (chegada), gerente (regra da IA), Quadrinho `fala_01` | "Continuar >" leva ao quadro |
| Mesa (`telaMesa`) | Kanban A fazer / Fazendo / Feito; cartões coloridos por minigame (SM `#7fa7d9`, FPS `#ffd166`), ícone de carimbo nas revisões, selo Certo/Errado; Manual, TV e Elevador à direita; calendário "Dia N de 2" na faixa | Clique em "A fazer" → "Fazendo" e abre a tarefa. Quadro vazio: "Encerrar o dia" (dia 1) ou "Fazer a avaliação final" (dia 2) |
| Montar stop motion (`tarefaMontar`) | Linha do tempo com N espaços; fotos embaralhadas; Desfazer, Limpar, Testar animação, Perguntar ao Quadrinho, Voltar à mesa | Ordem errada: marca o primeiro quadro fora de ordem (`fala_05`). Certa: `fala_04`. Depois do 1º teste completo aparece "Concluir tarefa" |
| Revisar (`tarefaRevisar`) | Regra do dia, "Entrega #NNN", stop motion a 8 fps ou bola do FPS; APROVADO / DEVOLVIDO | Carimbo animado, explicação do motivo, "Concluir tarefa" |
| Ajustar FPS (`tarefaAjustarFps`) | Pedido do cliente, bola a 6/12/24 fps, "Confirmar entrega" | Acerta se escolheu a taxa pedida |
| Fim do dia (`telaFimDia`) | Resumo: tarefas, acertos, consultas à IA, lista ✓/✗; fala "Quadro limpo! Dia 1 concluído." | "Ir para o dia 2 >" |
| Manhã (`telaManha`) | Diálogo da gerente com retrato (satisfeita / séria / preocupada) | Volta ao quadro com os cartões do dia 2 |
| Manual (`telaManual`) | Índice de 7 páginas, folha, Anterior/Próxima; dica do Quadrinho quando aberto pela ajuda | Primeira visita pela mesa: fala do robô |
| TV (`telaTv`) e Elevador (`telaElevador`) | Iguais à v1 | O vídeo zera a música enquanto toca |
| Avaliação final (`avaliacaoFinal`, `quizIniciar`, `quizPergunta`) | `fala_06`, barra de progresso, 4 alternativas embaralhadas, retorno imediato | 10 de 30, pelo menos 1 de `stopmotion` e 1 de `fps` |
| Ranking (`telaRanking`) | Percentual, acertos, % das tarefas; tabela de 4 com a linha do jogador destacada e o corte "2 vagas" | "Ver resultado >" |
| Final (`telaFinal`) | Posição, nota, título, fala da gerente com retrato, reação do Quadrinho | Botões conforme a posição |
| Créditos (`telaCreditos`) | Créditos; botão discreto "Modo apresentação (P)" | — |

## Animações (a mídia "animação")

- Stop motion quadro a quadro a 8 fps (fotos reais).
- Interpolação por CSS: robô flutuando, pulando e tremendo; carimbo entrando com impacto; botões e cartões crescendo; cartão "Fazendo" pulsando; percentual crescendo.
- Animação por quadros gerada em código (Canvas) na bola do FPS.

## Estrutura técnica do HTML

- Palco fixo de 1280 × 720 escalado por CSS `transform`; telas montadas no DOM por funções.
- `js/dados.js` é a **única fonte do conteúdo** (falas, manual, quiz, gerente, rivais, tabela de dias, dicas). `js/manifesto.js` e `js/trilha_midi.js` são **gerados** pelo `processar_midias.py`.
- Sem `fetch`, sem módulos ES e sem CDN: tudo funciona em `file://` e sem internet.
- Sem mídia real, o jogo usa quadros em Canvas, robô SVG provisório e retrato provisório da gerente, todos feitos em código e marcados "provisório" (não contam como mídia). Se o manifesto tiver `gerente_satisfeita`, `gerente_seria`, `gerente_preocupada` ou `gerente`, o jogo usa.
- Gancho de teste: `window.QUADRO = { estado, telaMesa, quizIniciar, quadros(), cartaoAtivo(), forcarResultado(pct) }`.

## Fora da demo (jogo completo, não fazer agora)

Versão de 7 dias (tabela em `14_especificacao_v2_intensivo.md`) · rotina de funcionário com salário e contas · setores de Áudio, Vídeo e Música · andar pelo estúdio · voz do gerente (opcional) · fala `gerente_quer_falar`. (Já entraram no Godot: keyframes, rotoscopia e morphing no Interpola e no Pedidos.exe, gerente em pixel art da Gabriela e save automático.)

## Mapa para o Godot (se migrar)

| HTML | Godot 4 |
| --- | --- |
| Cada função `telaX()` | Uma cena `.tscn` (ou um nó de UI construído em código, como no rascunho) |
| `dados.js` | `scripts/dados.gd` (autoload) com os mesmos textos |
| `estado` | Autoload `Estado.gd` |
| CSS keyframes | `Tween` / `AnimationPlayer` |
| Canvas da bola | `_draw()` com `Timer` na taxa escolhida |
| `<video>` MP4 | `VideoStreamPlayer` com **.ogv** (converter com FFmpeg) |
| `midi.js` | `scripts/midi_synth.gd` (já existe no rascunho) com `AudioStreamGenerator` |
| Abrir `index.html` | Exportar `.exe` para Windows (precisa dos export templates) |
