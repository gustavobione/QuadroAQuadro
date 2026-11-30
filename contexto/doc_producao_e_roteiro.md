> Exportação da aba "Produção e roteiro" (Claude Docs) em 29/11/2026. O conteúdo já está organizado em `04_roteiro_e_dialogos.md` e `06_lista_de_producao.md`.

# Produção e roteiro – Quadro a Quadro

Tudo o que o jogo usa, fechado. A coluna **Hoje** separa o mínimo para entregar amanhã do que fica para o jogo completo. No jogo HTML, o que diz "código" já está pronto. Pixel art feita no Aseprite conta como **imagem matricial**; o robô ou o logo precisam continuar em **vetor** (Figma, SVG) para cumprir o item "imagem vetorial".

## Personagens

| Personagem | Papel | Poses | Expressões | Animações | Hoje |
| --- | --- | --- | --- | --- | --- |
| Quadrinho (robô assistente) | Guia: explica, reage e comemora | Parado; apontando; comemorando | Normal, feliz, confuso, falando (tudo no rosto-tela) | Flutuar; piscar; pular de alegria; tremer no erro | **Sim**: 1 desenho no Figma (SVG). Flutuar, pular e tremer já são feitos pelo código |
| Gerente | Manda as tarefas e a avaliação | Em pé, braços cruzados; apontando | Normal, séria, feliz | Entrar em cena | Não: só citada nas falas |
| Estagiário (jogador) | Visto em primeira pessoa | Mão segurando o carimbo | — | Carimbar (3 quadros) | Não |
| Animadores Beto, Ana, Carla e Davi | Autores das entregas revisadas | Retrato 3/4 | Normal; envergonhado (entrega devolvida) | — | Não: só os nomes |

## Cenários

| Cenário | Onde aparece | Hoje |
| --- | --- | --- |
| Tela inicial | Título, com o logo | **Logo no Figma (SVG)**; fundo feito pelo código |
| Mesa de trabalho | Tela central (hub) | Código; opcional: mesa em pixel art 1280 × 720 |
| Mesa de revisão | Revisão com carimbo | Usa a mesa de trabalho |
| Painel do elevador | Elevador | Código |
| Sala da gerente | Avaliação | Não |
| Andares de Áudio, Vídeo e Música | Jogo completo | Não |

## Interface (HUD)

| Elemento | Estados | Hoje |
| --- | --- | --- |
| Faixa de título | — | Código |
| Botão padrão e botão principal (laranja) | Normal, passando o mouse, pressionado, desativado | Código |
| Cartões da mesa (5) | Normal, passando o mouse, com selo "Concluída" | Código |
| Ícones dos cartões: rolo de filme, cronômetro, manual, TV, elevador | — | Código; opcional: 5 ícones em pixel art 64 × 64 |
| Caixa de diálogo com retrato e nome | Texto aparecendo letra a letra | Código |
| Balão do robô | Normal, feliz, confuso | Código |
| Botão Música ligada/desligada | Ligada, desligada | Código |
| Barra de progresso do quiz | 0 a 10 | Código |
| Botões de resposta do quiz | Normal, certo (verde), errado (vermelho) | Código |
| Carimbos APROVADO e DEVOLVIDO | Entrada com impacto | Código; opcional: carimbos em pixel art |
| Manual: índice e folha | Página atual destacada | Código |
| Moldura da TV | Com vídeo; sem vídeo | Código |
| Tela de resultado | Contratado, mais uma semana, robô fica com a vaga | Código |

## Itens

| Item | Onde | Hoje |
| --- | --- | --- |
| Carimbo e almofada de tinta | Revisão | Código |
| Bola laranja | Minigame FPS | Código |
| Manual (livro) | Mesa e manual | Código |
| TV | Mesa | Código |
| Xícara de café, porta-lápis, papéis | Decoração da mesa | Não |

## Materiais de cada minigame

**Stop Motion**

- 12 fotos do seu objeto se movendo: **obrigatório hoje** (imagem matricial e animação)
- Linha do tempo com 12 espaços e grade de miniaturas: código
- Entrega errada (2 quadros trocados) e entrega certa: geradas pelo código a partir das suas fotos
- Opcional: uma animação em pixel art de 8 quadros (o Quadrinho acenando) como segunda rodada

**FPS**

- Bola, chão, botões de 6, 12 e 24 fps e as duas entregas: código
- Opcional: sprite sheet do Quadrinho andando, com 12 quadros, para comparar as taxas

**Avaliação surpresa**

- 30 perguntas: prontas (aba Banco do quiz)
- Sons de acerto e erro: **gravar hoje**

**Minigames do jogo completo (em ideação)**

- Keyframes: posicionar 3 poses e ver a interpolação
- Rotoscopia: desenhar por cima de um quadro de vídeo
- Morphing: transformar uma forma em outra

## Sons, música e vídeo (gravar hoje)

| Arquivo | Conteúdo |
| --- | --- |
| Fala 1 | "Olá! Eu sou o Quadrinho, o robô assistente do estúdio. Bem-vindo à sua semana de treinamento. Escolha uma tarefa na mesa, na ordem que quiser." |
| Fala 2 | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| Fala 3 | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| Fala 4 | "Processando... aprovado! Você aprende rápido, para um humano." |
| Fala 5 | "Erro detectado. Tente de novo." |
| Fala 6 | "Avaliação surpresa! A gerente mandou dez perguntas. Boa sorte." |
| Efeitos | Carimbo (bater na mesa), clique (caneta), acerto (palmas), erro ("bzzz") |
| Música | Melodia curta no Signal, exportada em .mid |
| Vídeo | 30 a 60 s de você montando e fotografando o stop motion |

## Roteiro completo dos diálogos

Todas as falas e reações do jogo, por tela. "Voz" indica que a fala tem áudio gravado.

| Tela | Situação | Quem | Texto |
| --- | --- | --- | --- |
| Abertura | Ao clicar em Começar | Quadrinho (voz: fala 1) | "Olá! Eu sou o Quadrinho, o robô assistente do estúdio. Bem-vindo à sua semana de treinamento. Escolha uma tarefa na mesa, na ordem que quiser." |
| Mesa | Nenhuma ou uma tarefa feita | Quadrinho | "Tarefas concluídas: N de 2. Dá para refazer e consultar o manual quando quiser." |
| Mesa | As duas tarefas feitas | Quadrinho | "Tarefas concluídas! A gerente quer falar com você." |
| Mesa | Primeira vez com as duas feitas | Quadrinho (voz: fala 6) | "Avaliação surpresa! A gerente mandou dez perguntas. Boa sorte." (abre o quiz) |
| Stop Motion | Entrada | Quadrinho (voz: fala 2) | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| Stop Motion | Início da montagem | Quadrinho | "As fotos estão embaralhadas. Monte a sequência na linha de cima." |
| Stop Motion | Testou com quadros faltando | Quadrinho (confuso) | "Ainda faltam N quadros na linha do tempo." |
| Stop Motion | Sequência errada | Quadrinho (confuso, voz: fala 5) | "Veja a animação: ela dá um pulo. O quadro da posição N está fora de ordem." |
| Stop Motion | Sequência certa | Quadrinho (feliz, voz: fala 4) | "Sequência perfeita! Agora revise as entregas da equipe." |
| Revisão | Início de cada entrega | Quadrinho | "Assista com atenção e carimbe. Aprovado ou devolvido?" |
| Revisão Stop Motion | Entrega do Beto (2 quadros trocados) | Quadrinho | Acertou: "Isso! Dois quadros estão trocados, por isso o movimento dá um pulo." · Errou: "Hmm, não. Dois quadros estão trocados..." |
| Revisão Stop Motion | Entrega da Ana (correta) | Quadrinho | Acertou: "Isso! Todos os quadros estão na ordem certa: o movimento é contínuo." · Errou: "Hmm, não. Todos os quadros estão na ordem certa..." |
| FPS | Entrada | Quadrinho (voz: fala 3) | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| FPS | Início | Quadrinho | "Teste os três valores. Qual deixa a bola mais suave?" |
| FPS | A cada valor escolhido | Texto | "N fps: cada quadro fica X s na tela; em 1 segundo são N quadros." |
| FPS | Testou os três valores | Quadrinho (feliz, voz: fala 4) | "Viu? 24 fps é bem mais suave que 6. Agora revise as entregas." |
| Revisão FPS | Entrega a 6 fps | Quadrinho | Acertou (devolvido): "Isso! Está em 6 fps: o movimento fica travado e o cliente pediu 24." · Errou: "Hmm, não. Está em 6 fps..." |
| Revisão FPS | Entrega a 24 fps | Quadrinho | Acertou (aprovado): "Isso! Está em 24 fps, como o cliente pediu: o movimento é suave." · Errou: "Hmm, não. Está em 24 fps..." |
| Fim de tarefa | Depois das duas entregas | Quadrinho | "Tarefa 'Stop Motion' (ou 'FPS') concluída! Volte para a mesa e escolha a próxima." |
| Manual | Primeira vez | Quadrinho | "Este é o Manual do Estagiário. Consulte quando quiser, em qualquer ordem. Eu não conto para a gerente." |
| Elevador | Entrada | Quadrinho | "Este elevador leva aos outros setores do estúdio." |
| Elevador | Térreo | Quadrinho (feliz) | "Você já está no setor de Animação. Volte para a mesa e continue o treinamento." |
| Elevador | Andar trancado | Quadrinho (confuso) | "Trancado! Esse setor só abre no jogo completo, e depois que você for contratado." |
| Avaliação | Resposta certa | Texto | "Correto!" |
| Avaliação | Resposta errada | Texto | "Resposta certa: (alternativa correta)" |
| Resultado | 70% ou mais | Texto (voz: fala 4) | "Contratado! A gerente gostou do que viu. Bem-vindo à equipe de animação. (Fim da demo)" |
| Resultado | De 50% a 69% | Texto | "Mais uma semana de treinamento. Quase lá! Revise o manual e refaça as tarefas antes de tentar de novo." |
| Resultado | Abaixo de 50% | Texto | "O robô ficou com a vaga. O Quadrinho foi contratado no seu lugar. Revise o manual e tente de novo." |

**Caminhos possíveis:** as duas tarefas em qualquer ordem; manual, TV e elevador a qualquer momento; em cada revisão, acertar ou errar o carimbo (o jogo explica e segue); 3 finais pelo percentual; e o botão Refazer, que sorteia outras 10 perguntas.
