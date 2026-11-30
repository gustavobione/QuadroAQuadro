# 16 · Plano: cenário novo, Quadrinho no PC e minigames que ensinam tudo do quiz

Status: **aprovado e implementado no Godot** (29/11). Teste `ferramentas/testar_godot.ps1` passando, inclusive no `.exe`. Diferenças do plano: dia 1 tem Montar SM, Ajustar FPS, Pedidos (técnicas) e Orçamento; dia 2 tem Corrigir SM ou FPS, CelFolha, Quadros-chave e Pedidos (computador). A cobertura fica em `QUIZ_FONTES` (lista paralela ao quiz), não num campo dentro de cada pergunta, para não mexer no banco usado pelo HTML.

Regra que guia tudo: **toda pergunta do quiz precisa ter sido ensinada no jogo** (minigame, fala do Quadrinho ou manual). O conteúdo continua só o dos slides da disciplina (regra `20-conteudo-e-quiz`); fun facts também saem de lá.

---

## 1. Cenário (tela provisória desenhada em código, base = imagem de referência da mesa)

| Elemento | Posição | Clicável? |
| --- | --- | --- |
| Botão **◀ Voltar** | sempre no canto superior esquerdo, em todas as telas | sim |
| **Gerente** | à esquerda, aparece para falar do projeto (manhã, retorno do dia, fim) | não (só fala) |
| **Quadro kanban** | no meio da parede (onde está "ÁREA LIMPA") | **sim** |
| **Computador** | à direita, sobre a escrivaninha | **sim** |
| Seta **"Finalizar o dia ▶"** | canto inferior direito, perto da escrivaninha | sim (botão) |
| Teclado, mouse, post-its, papéis | decoração | não |

Saem do escritório: TV, robô flutuando, porta do elevador desenhada, balão do Quadrinho.

**Atenção (mídia obrigatória):** a TV era onde tocava o vídeo de bastidores. Proposta: o vídeo passa a ser um **app no computador** ("Bastidores"), para continuar dentro do jogo.

## 2. Elevador (por transição, sem desenhar o elevador)

A seta faz um fade e abre o **painel de botões** (como a foto de referência): botão redondo + número à esquerda e o nome do andar escrito à direita.

| Andar | Estado |
| --- | --- |
| 3 · Música e voz | trancado (cadeado) |
| 2 · Vídeo | trancado |
| 1 · Animação (você está aqui) | aceso, sem ação |
| T · Saída: encerrar o dia | ativo só com todas as tarefas em Feito; no último dia vira "Avaliação final" |

Com tarefas pendentes, o botão T fica apagado e aparece "Termine o quadro antes de sair". ◀ Voltar volta ao escritório.

## 3. Quadrinho só dentro do computador

- Fora do PC ele **não existe** visualmente.
- Dentro do PC ele é um **painel de assistente** (janela lateral com o ícone dele, que é o `robo.svg` do Gustavo, e o texto). Assim o SVG vetorial continua aparecendo no jogo.
- O que ele faz:
  1. **Tutorial na primeira tarefa de cada tipo**: pede para clicar em **Manual**, explica o tópico e acompanha passo a passo (destaca o botão da vez: "agora clique no quadro 3", "agora teste").
  2. Nas tarefas seguintes, só uma frase curta + **"Se travar, consulte o Manual"** (sempre).
  3. Ao concluir cada tarefa: um **"Você sabia?"** (fun fact ou explicação ligada à tarefa; lista na seção 5).
- O botão Quadrinho/Manual abre o manual no tópico da tarefa, com o assistente explicando ao lado.

## 4. Apps e minigames (mesmo layout para todos, inspirado na referência Photosoup)

Layout de cada app: barra de título laranja com nome do app + "Editando: pedido X", ◀ no canto, **área de trabalho à esquerda**, **FERRAMENTAS à direita**, **LOTE** (bolinhas numeradas) embaixo das ferramentas, **META DE QUALIDADE** embaixo da imagem, selo **CORRIGIDO! / 100%** e confete ao aprovar. Os nomes, a arte e os textos são nossos; a imagem só dá a ideia de organização.

Mecânica igual em todos: **o novato faz ou corrige, testa e aprova**. Aprovar com erro conta como erro.

| # | Cartão | App (nome de brincadeira) | O que o jogador faz | Ensina |
| --- | --- | --- | --- | --- |
| 1 | Montar stop motion | QuadroShop | ordena as fotos; **uma foto tem a câmera mexida** e precisa ser descartada | ordem dos quadros, "fotografa, para, move", câmera parada |
| 2 | Corrigir stop motion | QuadroShop | move, exclui repetido, repõe o que falta | quadro fora de ordem = pulo |
| 3 | Ajustar FPS | VelociPlayer | escolhe 6/12/24 conforme o pedido | 24 = cinema; 6 trava |
| 4 | Corrigir FPS | VelociPlayer | entrega de 12 fps tocando a 24: reexporta | 12 tocado a 24 fica 2× mais rápido |
| 5 | **Orçamento de quadros** (novo) | Calculadora de Quadros 98 | o cliente pede N segundos a X fps; digita/escolhe quantas imagens fazer; corrige um orçamento errado | 1 min a 24 = 1.440; 2 s a 12 = 24; jogo do cliente a 10 fps → reprovar (mín. 15 em tempo real); frame buffer duplo |
| 6 | **Celuloide** (novo) | CelFolha | monta o quadro em camadas: cenário fixo embaixo, só o personagem nas folhas; corrige uma entrega que redesenhou o cenário em toda folha | animação convencional, celuloide, camadas de profundidade |
| 7 | **Quadros-chave** (novo) | Interpola | coloca as 2 poses-chave (posição, giro ou **cor**) e o computador gera os intermediários; escolhe "reta" ou "curva suave"; corrige uma chave errada | keyframe, interpolação/tweening, vantagem sobre quadro a quadro, 2D = transladar/girar/deformar, morphing, mudança de cor também é animação, curvas cúbicas |
| 8 | **Caixa de pedidos** (novo, estilo Papers, Please) | Pedidos.exe | lê o pedido do cliente e carimba a técnica/ferramenta certa; numa variação, coloca em ordem as etapas do 3D | pixilation, rotoscopia (Fleischer, 1917), película (McLaren), areia, limited animation, tradicional (Disney…), mocap, Luxo Jr., etapas do 3D, sistema de pintura, edição não-linear, aplicações, tempo real (jogo) |

### Distribuição nos dias (2 dias agora; fixa, para garantir cobertura)

| Dia | Cartões | Nível |
| --- | --- | --- |
| 1 (com tutorial) | Montar SM · Ajustar FPS · Caixa de pedidos · Orçamento de quadros | fácil/médio |
| 2 | Corrigir SM ou FPS (sorteio) · Celuloide · Quadros-chave · Caixa de pedidos (outros pedidos) | difícil |

São 4 cartões por dia (hoje são 3). Quando formos para 7 dias, os tipos se repetem com níveis mais altos e pedidos diferentes; a cobertura já fica garantida nos 2 primeiros.

O que não couber num minigame (ex.: "animação nem sempre é movimento", definição clássica) entra como fala do Quadrinho na hora certa e no manual, ver tabela da seção 6.

## 5. Manual novo (no PC)

Cada tópico de "Como fazer" ganha 3 blocos:
1. **Como fazer** (passos, como hoje).
2. **Exemplo** (mini-animação ou figura de demonstração feita em código, provisória).
3. **Por trás da tarefa** (a teoria daquela tarefa, ligada às 7 páginas de teoria, que continuam).

Os "Você sabia?" do Quadrinho saem desta lista (todos estão no manual atual):
- O cinema usa 24 quadros por segundo; 1 minuto de animação a 24 fps = 1.440 imagens.
- Abaixo de 15 fps a animação em tempo real deixa de parecer contínua.
- Max Fleischer patenteou a rotoscopia em 1917.
- Norman McLaren desenhava direto na película.
- Em 1974 saiu o primeiro filme que usou o computador para gerar os quadros intermediários.
- Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador.
- Limited animation foi comum nas décadas de 60 e 70.
- Animação não precisa de movimento: mudar de cor ou de luz também é animação.
- Os botões que crescem neste jogo são interpolação em tempo real.

## 6. Cobertura do quiz (30 perguntas → onde é ensinada)

| # | Pergunta (resumo) | Minigame | Também em |
| --- | --- | --- | --- |
| 1 | Definição clássica de animação | — | fala da 1ª tarefa (Quadrinho), manual p.1 |
| 2 | Como se faz stop motion | 1 Montar SM | tutorial do Quadrinho, manual p.3 |
| 3 | Quadro fora de ordem → pulo | 1, 2 | manual p.3 |
| 4 | Câmera parada no stop motion | 1 (foto com câmera mexida) | manual p.3 |
| 5 | Pixilation | 8 Pedidos | manual p.2 |
| 6 | 24 fps no cinema | 3 Ajustar FPS | "Você sabia?", manual p.4 |
| 7 | 1 min a 24 fps = 1.440 | 5 Orçamento | "Você sabia?", manual p.3 |
| 8 | 6 fps parece travado | 3 | manual p.4 |
| 9 | Mínimo de 15 fps em tempo real | 5 (jogo do cliente a 10 fps) | "Você sabia?", manual p.4 |
| 10 | 2 s a 12 fps = 24 quadros | 5 | manual p.4 |
| 11 | 12 fps tocado a 24 = 2× mais rápido | 4 Corrigir FPS | manual p.4 |
| 12 | Rotoscopia | 8 | manual p.2 |
| 13 | Max Fleischer, 1917 | 8 | "Você sabia?" |
| 14 | Norman McLaren, película | 8 | "Você sabia?" |
| 15 | Limited animation | 8 | manual p.2 |
| 16 | Celuloide: só o que muda | 6 Celuloide | manual p.3 |
| 17 | Keyframe gera intermediários | 7 Quadros-chave | manual p.5 |
| 18 | Interpolação (tweening) | 7 | manual p.5 |
| 19 | Vantagem dos keyframes | 7 (comparação com fazer todos à mão) | manual p.5 |
| 20 | Sistema de pintura | 8 | manual p.5 |
| 21 | Edição não-linear | 8 | manual p.5 |
| 22 | Frame buffer duplo | 5 (explicação ao reprovar o jogo lento) | manual p.4 |
| 23 | 2D: transladar, girar, deformar | 7 (chaves de posição e giro) | manual p.6 |
| 24 | Morphing | 7 (variação "transformar forma A em B") | manual p.6 |
| 25 | Etapas do 3D | 8 (ordenar etapas) | manual p.6 |
| 26 | Curvas cúbicas na coreografia | 7 (reta × curva suave) | manual p.6 |
| 27 | Mocap | 8 | manual p.6 |
| 28 | Luxo Jr. | 8 | "Você sabia?" |
| 29 | Mudança de cor é animação | 7 (chave de cor) | "Você sabia?", manual p.1 |
| 30 | Jogo = animação em tempo real | 5, 8 | manual p.4 e p.7 |

Para não quebrar de novo: cada pergunta ganha um campo `ensinada_em` em `dados.js`, e o teste do Godot confere que todo minigame/fala citado existe.

## 7. Onde muda no código

| Arquivo | Mudança |
| --- | --- |
| `jogo/js/dados.js` | novos `CARTOES` (5–8), `DIAS` com 4 cartões fixos, `AJUDA` com Como fazer / Exemplo / Por trás, falas de tutorial do Quadrinho por tipo, `VOCE_SABIA`, pedidos da Caixa de pedidos, `ensinada_em` no quiz. Quiz e as 7 páginas de teoria não mudam. |
| `jogo_godot/scripts/dados.gd` | regenerado |
| `jogo_godot/scripts/main.gd` | escritório novo, elevador como painel, Quadrinho como painel do PC + tutorial guiado, layout de app comum, 4 minigames novos, app Bastidores, teste novo |
| `ferramentas/testar_godot.ps1` | joga os novos minigames e confere a cobertura |
| relatório, slides, `03_escopo`, `navegacao.mmd`, `10_historico` | atualizar depois de testado |

O HTML (plano B) continua com o fluxo antigo.

## 8. Fora deste passo

- Ir para 7 dias (depois que os 8 minigames estiverem prontos).
- Arte final (pixel art do amigo, SVGs do Gustavo).
- Falas gravadas `fala_01`–`fala_06`: o plano **não muda** esses textos, então não precisa regravar.
