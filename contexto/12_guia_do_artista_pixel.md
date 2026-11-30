> Exportado em 29/11/2026 da aba "Guia de arte" do [Guia de arte – Quadro a Quadro](https://claude.ai/artifact/PvpoGjPSr5HukzgquAdiez), compartilhado com o amigo pixel artist (fora do grupo; a arte dele não conta como mídia do trabalho).

# Guia de arte – Quadro a Quadro (pixel art)

Nov 29, 2026 · @Gustavo Bione

## O jogo em 1 minuto

Você desenha o **mundo** do jogo em pixel art (personagens, cenários e objetos); o Gustavo desenha a **interface** em vetor no Figma (botões, caixas de diálogo, ícones, logo). As duas camadas usam a mesma paleta e a mesma grade, então se completam em vez de brigar.

**Quadro a Quadro** é um jogo educativo point-and-click sobre animação, no ritmo de *Papers, Please* e *Walk of Life*. O jogador é um candidato num intensivo de 2 dias para 2 vagas no setor de animação de um estúdio de jogos, visto em primeira pessoa. Todo dia a gerente prende tarefas num **quadro kanban** na parede; o jogador escolhe a ordem, faz os minigames (Stop Motion e FPS) e carimba entregas como APROVADO ou DEVOLVIDO, com a ajuda do **Quadrinho, a IA do estúdio**. Na manhã do dia 2 a gerente dá o retorno do dia anterior; no fim do dia 2 há a avaliação final com ranking, e os 2 melhores são contratados. A história completa está na aba *Mundo e roteiro*.

| Camada | O que é | Estilo | Quem faz |
| --- | --- | --- | --- |
| Mundo | Personagens no cenário, cenários, objetos da mesa, mãos do estagiário | Pixel art 320 × 180, escala ×4 | Você (Aseprite) |
| Interface | Botões, caixa de diálogo, balão, cartões, barra do quiz, ícones, logo, retrato do Quadrinho no diálogo | Vetor chapado, alinhado à grade de 4 px | Gustavo (Figma) |
| Fotos e vídeo | Quadros do stop motion, vídeo de bastidores | Fotografia | Gustavo (celular) |

**Regra para o jogador entender a tela:** o que é pixel é o lugar; o que é vetor é o controle. Um objeto do cenário que pode ser clicado ganha um contorno laranja e uma etiqueta vetorial ao passar o mouse.

**O Quadrinho é a ponte entre os dois estilos.** O rosto dele é uma tela, e o que aparece na tela é sempre desenhado em pixels, mesmo na versão vetorial do Gustavo. O modelo do personagem (cores, proporções, rosto) vem do desenho vetorial do Gustavo; a sua versão em pixel segue esse modelo.

Créditos no jogo: seu nome na linha "Pixel art".

## Regras de estilo

Tudo é desenhado numa tela de **320 × 180 px**, ampliada **4 vezes sem suavização** para 1280 × 720. Um pixel seu vira um quadrado de 4 × 4 na tela, e a interface do Gustavo usa medidas múltiplas de 4 para casar com isso.

- **Paleta fechada de 18 cores** (tabela abaixo; arquivo `paleta_quadro_a_quadro.gpl` para importar no Aseprite em *Palette → Load*). Nenhuma cor fora dela.
- **Contorno:** 1 px na cor Tinta `#141a26` em personagens e objetos clicáveis. Cenário sem contorno: assim figura e fundo se separam.
- **Luz:** vem do alto à esquerda (luminária da mesa), quente. Sombras puxam para o azul, nunca para o preto puro.
- **Sombreamento:** 2 a 3 tons por material. Sem degradê. Pontilhado (dithering) só em áreas grandes de cenário, nunca em personagens.
- **Bordas limpas:** sem antialiasing contra o fundo transparente (a borda do sprite fica dura). Antialiasing interno manual pode.
- **Contraste figura × fundo:** o cenário fica nos tons escuros e médios (cores 2 a 5, 10 e 11); personagens e objetos clicáveis usam o contorno e os tons claros (6 a 9, 12 e 13). Teste: aperte os olhos (ou reduza a imagem a 25%) e veja se o personagem ainda se destaca.
- **Laranja é sinal de interação.** `#ff8a3d` só em até 10% da tela: antena do Quadrinho, objeto em destaque, algo que pede clique. Regra 60-30-10: 60% azuis escuros, 30% neutros (madeira, papel, pele), 10% acentos.
- **Verde e vermelho têm significado** (aprovado/acerto, devolvido/erro). Não usar como decoração.

![Paleta](../arte/paleta_quadro_a_quadro.png)

| # | Cor | Nome | Uso |
| --- | --- | --- | --- |
| 1 | `#141a26` | Tinta | Contorno, sombra mais escura, tela apagada do Quadrinho |
| 2 | `#1e2433` | Noite | Parede na sombra, fundo |
| 3 | `#2d3650` | Ardósia | Parede, móveis escuros |
| 4 | `#3a4566` | Azul médio | Corpo do Quadrinho, parede iluminada |
| 5 | `#56648c` | Azul claro | Luz em superfícies azuis |
| 6 | `#7fa7d9` | Brilho de tela | Rosto do Quadrinho, telas, reflexos |
| 7 | `#aab3cc` | Névoa | Metal, luz fria, detalhes |
| 8 | `#f4f4f4` | Branco | Brilho máximo |
| 9 | `#f3ead8` | Papel | Folhas, post-its, páginas |
| 10 | `#5c3a24` | Madeira escura | Sombra da mesa, pele escura (sombra) |
| 11 | `#8e6140` | Madeira | Mesa, pele escura |
| 12 | `#c48a5a` | Caramelo | Luz na madeira, pele média, sombra da pele clara |
| 13 | `#f0c8a0` | Pele clara | Pele clara, luz quente |
| 14 | `#ffd166` | Luminária | Brilho quente, luz da luminária |
| 15 | `#ff8a3d` | Laranja | Interação e atenção, antena do Quadrinho |
| 16 | `#d96a22` | Laranja escuro | Sombra do laranja |
| 17 | `#2fbf71` | Verde | Aprovado, acerto |
| 18 | `#e5484d` | Vermelho | Devolvido, erro |

**Velocidade das animações:** o jogo ensina quadros por segundo, então as animações usam taxas "de livro": **8 fps** (125 ms por quadro) para movimentos calmos e **12 fps** (83 ms) para movimentos rápidos. Defina a duração de cada quadro no Aseprite.

| Animação | Quadros | Taxa |
| --- | --- | --- |
| Parado (idle) | 4 | 8 fps |
| Falando | 2 a 3 | 8 fps |
| Comemorando, pulando | 6 | 12 fps |
| Confuso, tremendo | 4 | 12 fps |
| Carimbar (mão) | 4 | 12 fps |
| Detalhes do cenário (vapor do café, piscar de tela) | 3 a 4 | 8 fps |

## Personagens

Só três personagens desenhados: o **Quadrinho** e a **gerente** (prioridade máxima: são os únicos que falam com o jogador) e as **mãos do candidato**. Não há colegas de trabalho na tela; os outros candidatos aparecem só no ranking. Cabeças grandes e expressão concentrada nos olhos e na boca: é o que lê bem em pouco pixel. Os links de referência são buscas prontas no Pinterest; use só como inspiração, sem copiar personagem existente.

### Quadrinho, o robô assistente

- **Quadro:** 48 × 48 px; o robô ocupa cerca de 32 × 40.
- **Modelo:** seguir o desenho vetorial do Gustavo (ele manda o arquivo). Características combinadas: cabeça = tela 4:3 com moldura Azul médio e cantos arredondados, ocupando \~55% da altura; tela Tinta com o rosto em Brilho de tela; uma antena com bolinha Laranja; corpo menor que a cabeça com um painel e 2 botões (Luminária e Laranja); braços finos de cabo sanfonado com pinça; sem pernas, flutua sobre uma sombra oval.
- **Animações:** parado flutuando (4 quadros, 8 fps) · falando (3, 8 fps: boca troca e a antena pisca) · apontando (3) · comemorando (6, 12 fps: pulo com braços para cima) · confuso (4, 12 fps: treme e aparece "?" na tela) · erro (3: chiado na tela).
- **Rostos da tela** (sprites separados de 16 × 12, para o código trocar): normal · feliz · confuso · falando A e B · erro (olhos em X) · processando (3 pontinhos).
- **Referências:** [robô com cabeça de TV](https://www.pinterest.com/search/pins/?q=robot%20tv%20head%20character%20design) · [robô flutuante em pixel art](https://www.pinterest.com/search/pins/?q=cute%20floating%20robot%20pixel%20art) · [rostos em tela](https://www.pinterest.com/search/pins/?q=screen%20face%20robot%20expressions) · [sprite sheet de idle](https://www.pinterest.com/search/pins/?q=robot%20idle%20animation%20sprite%20sheet)

### Mãos do estagiário (primeira pessoa)

- **Quadro:** 64 × 64 px, entrando pela borda de baixo da tela.
- **Características:** manga de moletom Azul médio, pele Caramelo, carimbo de madeira com cabo.
- **Animações:** segurando o carimbo parado (1 a 2 quadros) · carimbar (4 quadros, 12 fps: levanta, desce, impacto com respingo de tinta, volta) · apontar (2).
- **Referências:** [mão segurando carimbo](https://www.pinterest.com/search/pins/?q=hand%20holding%20rubber%20stamp%20pixel%20art) · [carimbo em Papers, Please](https://www.pinterest.com/search/pins/?q=papers%20please%20stamp) · [mão em primeira pessoa](https://www.pinterest.com/search/pins/?q=first%20person%20hand%20pixel%20art)

### A gerente, Helena Reynaud (prioridade 1)

- **Onde aparece:** toda manhã ao lado da mesa, com o retorno do dia anterior; nos dias de avaliação; no resultado final.
- **Quadros:** sprite em pé de 48 × 72 px (\~64 px de altura), entrando pela direita da mesa; **retrato de 64 × 64 px** para a caixa de diálogo.
- **Características:** diretora de animação, \~40 anos, alta, postura firme; cabelo curto grisalho; óculos retangulares; blazer Ardósia sobre camisa Papel; crachá com cordão Laranja; prancheta na mão (é nela que revisa as entregas).
- **Animações do sprite:** parada com a prancheta, respirando (4 quadros, 8 fps) · entrando em cena andando (6, 12 fps) · apontando para o quadro kanban (3) · anotando na prancheta (3).
- **Expressões do retrato:** normal · satisfeita (retorno bom) · séria (retorno médio) · preocupada (retorno ruim) · sorrindo (contratado).
- **Referências:** [gerente de braços cruzados](https://www.pinterest.com/search/pins/?q=woman%20manager%20character%20design%20arms%20crossed) · [personagem de escritório 64 px](https://www.pinterest.com/search/pins/?q=pixel%20art%20office%20worker%2064px) · [mulher com prancheta](https://www.pinterest.com/search/pins/?q=woman%20holding%20clipboard%20pose%20reference) · [retrato pixel 64 px](https://www.pinterest.com/search/pins/?q=pixel%20art%20portrait%2064x64%20expressions)

### Outros candidatos (opcional)

Bia, Léo e Rafa aparecem só na tela de ranking. Se sobrar tempo: avatares de 24 × 24 px (rosto simples, frente) para cada um e uma silhueta para o jogador. Sem eles, o ranking funciona só com os nomes.

## Cenários

Todos os cenários têm **320 × 180 px**, em camadas separadas no Aseprite (parede, mesa, objetos, luz), e deixam livres as áreas onde a interface entra. Coordenadas em pixels do cenário, a partir do canto superior esquerdo.

**Referência de cena:** os jogos da *Rusty Lake*, como a série *Cube Escape*: um cômodo só, cada objeto clicável bem destacado e com um close desenhado ao ser aberto, e pequenos detalhes escondidos que recompensam quem olha com atenção. Aproveite a composição e a clareza dos objetos; mantenha a nossa paleta e o tom leve (sem o clima sombrio deles).

| Cenário | O que tem | Áreas livres para a interface | Prioridade |
| --- | --- | --- | --- |
| Mesa de trabalho (tela central) | Primeira pessoa: parede Ardósia com quadro kanban grande no centro (3 colunas: A fazer, Fazendo, Feito), calendário do intensivo, janela pequena com a cidade à noite, luminária à esquerda (de onde vem a luz), monitor; mesa de madeira a partir de y = 133. Os 4 objetos clicáveis são sprites separados; de manhã a gerente entra pela direita (próxima seção) | Faixa de cima, y 0–16 (título); quando o robô fala, faixa de baixo, y 113–180 | 1 |
| Mesa de revisão | Close na mesa: monitor grande com a área de exibição **transparente** de 160 × 90 em x 15, y 39 (a entrega toca ali); pasta da entrega aberta; almofada de carimbo; post-it com a regra do dia | Canto superior direito 48 × 48 em x 256, y 20 (número da entrega e regra do dia); faixa de baixo, y 140–180 (botões APROVADO e DEVOLVIDO) | 2 |
| Tela inicial | Mesa de luz à noite com folhas de animação e um rolo de filme; clima calmo, pouco detalhe no centro | Logo: x 52–268, y 12–80 · botões: x 125–195, y 100–160 · flipbook: x 238–313, y 130–172 | 3 |
| TV | TV de tubo como moldura grande, com a tela **transparente** em 16:9 de x 47 a 272, y 21 a 151 (o vídeo toca por trás) | A própria tela | 3 |
| Manual | Livro aberto como moldura, de x 95 a 312, y 21 a 151, com páginas cor Papel lisas (o texto é colocado pelo código) | Todo o miolo das páginas | 3 |
| Elevador | Painel metálico de botões, de x 30 a 160, y 25 a 155, com 4 botões grandes sem texto (o texto é do código) | O rótulo de cada botão | 4 |
| Sala da gerente | Mesa da gerente, quadro com cronograma, porta (jogo completo) | Faixa de baixo para o diálogo | 4 |

**Por que tantas áreas livres:** texto e botões ficam na camada vetorial para serem nítidos e legíveis num projetor (texto pequeno em pixel ampliado fica borrado ou ilegível). O cenário atrás dessas áreas deve ser calmo: poucos detalhes e pouco contraste.

*(Diagrama no documento online: mesa de trabalho em 320 × 180 — faixa de título y 0–16; parede y 16–133 com calendário (dia 1 e 2) x 8–44/y 26–58, quadro kanban x 56–196/y 22–94 (clicável), Quadrinho x 8–50/y 72–120, gerente só de manhã x 212–260/y 46–118, elevador x 274–314/y 74–130; mesa y 133–180 com decoração (rolo, cronômetro) x 52–108, manual x 116–156, TV x 164–212.)*

O quadro kanban domina a parede e os outros clicáveis ficam na mesa e na parede direita, longe da faixa de título; quando o robô fala, a caixa de diálogo cobre a parte de baixo e escurece o resto, então nada importante precisa ficar visível nesse momento.

## Objetos e itens

São **4 objetos clicáveis**: o quadro kanban (onde ficam as tarefas do dia), o manual, a TV e a porta do elevador. Cada um tem **dois quadros: normal e destaque** (contorno de 1 px Laranja por fora do contorno Tinta), mínimo de 40 × 40 px (160 × 160 na tela) e pelo menos 8 px de espaço entre eles. Rolo de filme e cronômetro viram decoração. Objetos de decoração não têm contorno, para não parecerem clicáveis.

| Objeto | Tamanho (px) | Onde | Leva para | Animação | Prioridade |
| --- | --- | --- | --- | --- | --- |
| Quadro kanban: moldura com 3 colunas vazias (A fazer, Fazendo, Feito) | 140 × 72 | Parede, centro | Tarefas do dia | Brilho rápido quando chega cartão novo (2 quadros) | 1 |
| Cartões do kanban, em branco: Stop Motion (Brilho de tela), FPS (Luminária), Avaliação (Laranja), e um pequeno carimbo para marcar os de revisão | 32 × 20 cada | No quadro | Abre a tarefa | Normal e destaque | 1 |
| Manual do Estagiário (livro fechado, capa Ardósia com etiqueta Papel) | 40 × 40 | Mesa | Manual | — | 1 |
| TV de tubo pequena | 48 × 40 | Mesa, direita | TV (vídeo) | Chiado na tela (3 quadros, 8 fps) | 1 |
| Porta do elevador com botão | 40 × 56 | Parede direita | Elevador | Luz do botão piscando (2 quadros) | 1 |
| Calendário do intensivo (2 dias, o passado riscado) | 28 × 32 | Parede, esquerda | — (mostra o dia) | Folha virando ao trocar de dia (3 quadros) | 1 |
| Rolo de filme e cronômetro | 32 × 32 e 24 × 24 | Mesa (decoração) | — | — | 2 |
| Caneca de café | 16 × 16 | Mesa (decoração) | — | Vapor (3 quadros, 8 fps) | 2 |
| Porta-lápis, luminária, papéis | 16 × 24, 32 × 48, 16 × 16 | Mesa (decoração) | — | — | 2 |
| Carimbo e almofada de tinta | 24 × 24 | Mesa de revisão | — | — | 2 |
| Pasta da entrega aberta | 64 × 40 | Mesa de revisão | — | — | 2 |
| Post-it da regra do dia (em branco) | 32 × 32 | Mesa de revisão | — | — | 2 |

O texto dos cartões, os carimbos APROVADO e DEVOLVIDO, o selo "Feito", o dia no calendário e as etiquetas que aparecem ao passar o mouse são da interface (Gustavo, vetor), colocados pelo código por cima da sua arte.

## Materiais dos minigames

Os minigames da demo já funcionam no código; a pixel art troca os desenhos provisórios e abre espaço para os próximos. As fotos do Stop Motion são do Gustavo e **não** devem ser redesenhadas.

| Tarefa ou momento | O que desenhar | Detalhes | Prioridade |
| --- | --- | --- | --- |
| Cartões Montar e Revisar stop motion | Nada obrigatório | As fotos e as entregas com erro saem das fotos do Gustavo, montadas pelo código | — |
| Cartão Ajustar FPS | Bola com comprimir e esticar | Bola de 16 × 16 quicando: 12 quadros por ciclo, achatada no chão e esticada na queda. O jogo toca a 6, 12 e 24 fps para comparar | 3 |
| Cartão Revisar FPS | Quadrinho andando (flutuando para o lado) | 12 quadros de 48 × 48 em ciclo; a 6 fps o jogo pula quadros, mostrando a diferença | 3 |
| Manhã (retorno) | Gerente entrando, parada com a prancheta e os 5 retratos | Ver Personagens | 1 |
| Avaliação final (dia 2) | Gerente anotando na prancheta | A tela de perguntas e o ranking são interface (vetor) | 2 |
| Fim do dia | Calendário virando a folha | Ver Objetos | 1 |
| Ranking | Avatares dos candidatos | Opcional (ver Personagens) | 4 |
| Em ideação (não fazer agora) | Cartões de keyframes, rotoscopia, morphing | Definidos depois da entrega da faculdade | — |

## Formato de entrega

Entregue o arquivo `.aseprite` de cada item e o PNG exportado em **tamanho original (100%)**, fundo transparente, numa pasta do Google Drive compartilhada com o Gustavo. A ampliação ×4 é feita pelo jogo.

- **Animações:** uma faixa horizontal por personagem, todos os quadros do mesmo tamanho, sem espaço entre eles. No Aseprite: *File → Export Sprite Sheet* → Layout *Horizontal Strip*, Output com *PNG* e *JSON Data* (formato Array), Meta *Tags*, Borders zerados.
- **Tags do Aseprite:** uma tag por animação (`parado`, `falando`, `feliz`, `confuso`, `erro`, `apontando`), com a duração de cada quadro já definida (125 ms ou 83 ms).
- **Pivô:** personagens apoiados no centro da base do quadro (para o Quadrinho, o centro da sombra). Mantenha o pivô no mesmo lugar em todos os quadros, senão o sprite "pula".
- **Objetos clicáveis:** 2 quadros na faixa (normal, destaque).
- **Cenários:** um PNG por camada (`_parede`, `_mesa`, `_luz`) e um PNG com tudo junto para conferir.
- **Nomes:** `item_animacao_LxA_Nq.png`, tudo minúsculo, sem acento. Exemplos: `quadrinho_parado_48x48_4q.png`, `mao_carimbar_64x64_4q.png`, `obj_cronometro_40x40_2q.png`, `cen_mesa_trabalho_parede.png`, `retrato_gerente_64x64_5q.png`.

```
arte_pixel/
  personagens/   quadrinho, maos, gerente, candidatos (opcional)
  objetos/       rolo, cronometro, manual, tv, elevador, decoracao
  cenarios/      mesa_trabalho, mesa_revisao, tela_inicial, tv, manual, elevador
  minigames/     bola_fps, quadrinho_andando, quadrinho_acenando
  fontes/        os arquivos .aseprite de tudo
```

## Ordem de prioridade e checklist

Comece pelo Quadrinho, pela gerente e pela mesa de trabalho: com eles o jogo já muda de cara. Antes de animar, mande um quadro parado de cada personagem para o Gustavo aprovar o estilo.

**Prioridade 1: o que mais aparece**

- [ ] Importar a paleta `paleta_quadro_a_quadro.gpl` no Aseprite
- [ ] Quadrinho: quadro parado para aprovação (seguindo o vetor do Gustavo)
- [ ] Quadrinho: parado (4), falando (3), comemorando (6), confuso (4) e os 7 rostos da tela
- [ ] Gerente: quadro parado para aprovação, depois parada com a prancheta (4) e entrando (6)
- [ ] Gerente: 5 retratos de 64 × 64 (normal, satisfeita, séria, preocupada, sorrindo)
- [ ] Cenário da mesa de trabalho em camadas, com o quadro kanban
- [ ] Quadro kanban, cartões em branco (3 cores) e calendário
- [ ] Manual, TV e porta do elevador, normal e destaque

**Prioridade 2: revisão das entregas**

- [ ] Mãos: segurando o carimbo, carimbar (4), apontar (2)
- [ ] Cenário da mesa de revisão (tela do monitor transparente)
- [ ] Decoração: rolo de filme, cronômetro, caneca com vapor, porta-lápis, luminária, papéis, carimbo e almofada, pasta, post-it
- [ ] Quadrinho: apontando (3) e erro (3)
- [ ] Gerente: apontando para o quadro (3) e anotando na prancheta (3)

**Prioridade 3: telas de apoio e FPS**

- [ ] Tela inicial (centro livre para o logo)
- [ ] Molduras da TV, do manual e do painel do elevador
- [ ] Bola quicando (12) e Quadrinho andando (12)

**Prioridade 4: opcional e jogo completo**

- [ ] Avatares 24 × 24 de Bia, Léo e Rafa e a silhueta do jogador (ranking)
- [ ] Sala da gerente e o interior dos outros andares (jogo completo)

**Antes de entregar cada item, confira:** só cores da paleta · contorno Tinta de 1 px nos personagens e clicáveis · luz vindo do alto à esquerda · pivô fixo · duração dos quadros definida · nome do arquivo no padrão · PNG a 100% com fundo transparente.
