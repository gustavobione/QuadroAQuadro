# 15 · Kit de HUD (interface vetorial do Gustavo)

Decidido em 29/11 à noite. O Gustavo desenha estes componentes no Figma (página "HUD", componentes com variantes) e exporta cada estado em SVG para `midias_brutas/figma/hud/` (ex.: `hud_botao_primario_normal.svg`). O Claude Code **reproduz em CSS** com as mesmas medidas e cores (não embute SVG de botão); os SVGs servem de referência e de prova do material vetorial no relatório. Ideias de barra de lote, meta de qualidade e selo "CORRIGIDO!" vieram de uma referência de interface que o Gustavo mostrou (só a ideia, nenhuma arte copiada).

Regras: grade de 4 px; paleta de 18 cores (`arte/paleta_quadro_a_quadro.txt`); contorno 4 px `#141a26`; cantos 8 ou 16; sombra dura `0 8px 0`, sem desfoque nem degradê; fonte Segoe UI, texto ≥ 18 px; texto sobre laranja ou verde em `#141a26`; alvos ≥ 48 px.

| # | Componente | Onde | Estados | Tamanho (px) | Prioridade |
| --- | --- | --- | --- | --- | --- |
| 1 | Botão | Todas | primário (laranja, texto Tinta), secundário (azul), confirmar (verde, texto Tinta), cancelar (vermelho escuro `#b33a3e`); normal, hover, pressionado, desativado | h 56, w ≥ 160 | A |
| 2 | Barra superior | Todas | título, "Dia N de 2", música on/off | 1280 × 64 | A |
| 3 | Caixa de diálogo | Gerente e Quadrinho | retrato 256 × 256, nome, texto, Continuar | 860 × 240 | A |
| 4 | Cartão do kanban | Quadro | Stop Motion `#7fa7d9`, FPS `#ffd166`, Avaliação `#ff8a3d`; ícone de carimbo nas revisões; selo ✓/✗ no Feito; normal, hover | 240 × 72 | A |
| 5 | Cabeçalho de coluna | Quadro | A fazer, Fazendo, Feito + contador | 260 × 40 | A |
| 6 | Barra de lote (bolinhas) | Quadros do stop motion, perguntas da avaliação, tarefas do dia | pendente (cinza), atual (anel laranja), certo (✓ verde), errado (✗ vermelho) | 40 × 40, gap 12 | A |
| 7 | Barra de meta de qualidade | Fim de minigame e de avaliação | trilho, preenchimento, linha da meta em 70%, rótulo % | 760 × 20 | A |
| 8 | Carimbo e selo | Revisões e minigames | APROVADO, DEVOLVIDO, CORRIGIDO!, selo "100%" | 400 × 140; selo 160 × 56 | A |
| 9 | Seletor de FPS | Ajustar FPS | 6/12/24, selecionado ou não | 3 × 120 × 56 | B |
| 10 | Espaço da linha do tempo | Montar stop motion | vazio, preenchido, erro | 96 × 66 | B |
| 11 | Painel de ferramentas | Minigames (futuro "limpar lote") | bloqueada "???", disponível, ativa | 220 × 44 | B |
| 12 | Botão Perguntar ao Quadrinho | Tarefas | normal, hover | 240 × 56 | B |
| 13 | Faixa da regra do dia | Revisões | texto da regra | 600 × 48 | B |
| 14 | Etiqueta de objeto | Mesa (hover) | 1 linha | h 36 | B |
| 15 | Resumo do fim do dia | Encerrar o dia | tarefas, acertos, consultas à IA, botão | 640 × 400 | B |
| 16 | Ranking | Avaliação final | 4 linhas (posição, nome, nota, barra), linha do jogador destacada, corte "2 vagas" | 760 × 360 | B |
| 17 | Botões de resposta | Avaliação | normal, hover, certo, errado | 560 × 100 | C |
| 18 | Ícones | Cartões e botões | rolo, cronômetro, carimbo, prancheta, livro, TV, elevador | 32 e 64 | C |
| 19 | Tela de resultado | Final | título, %, botões | 780 × 440 | C |

**Implementado no Godot (`jogo_godot/scripts/main.gd`, 29/11 à noite):** 1 botão (alturas 56 nas tarefas, texto Tinta sobre laranja/verde), 2 barra superior, 3 caixa de diálogo 860 × 240 com retrato 256, 4 cartão 72 px com ✓/✗ e cartão laranja "Avaliação final" no último dia, 5 cabeçalho de coluna com contador, 6 barra de lote (`_barra_lote`: quadro de tarefas na faixa, quadros do stop motion na faixa, 10 perguntas da avaliação), 7 meta de qualidade (`_meta_qualidade`: fim do Montar stop motion, resumo do dia e ranking), 8 carimbo 400 × 140 e selo 160 × 56 (`_selo`: "100%" quando a tarefa termina certa de primeira; "CORRIGIDO!" no stop motion corrigido). Itens B e C seguem como estavam (vários já existem de forma equivalente). No HTML (plano B) o kit **não** foi aplicado.

Uso no código: a barra de lote substitui a barra de progresso do quiz e mostra os quadros já montados no Stop Motion; a meta de qualidade aparece no fim de cada minigame e no resultado; o selo "CORRIGIDO!/100%" aparece quando uma tarefa termina certa. Na v1 (atual), dá para aplicar 1, 3, 6 e 8 sem mudar o fluxo.
