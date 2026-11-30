> **Atenção:** lista da v1. Para a pixel art atual (v2, personagens enxutos), use `12_guia_do_artista_pixel.md`.

# 06 · Lista de produção

Tudo o que o jogo usa. A coluna **Hoje** separa o mínimo para entregar do que fica para o jogo completo. No HTML, o que diz "código" já está pronto. Feito na conversa de 29/11, quando o Gustavo pediu a lista completa (HUDs, personagens, poses, expressões, cenários, itens e materiais por minigame).

## Mínimo obrigatório para a entrega (o que o Gustavo produz)

| # | Mídia | Quantidade e especificação | Ferramenta | Vai para |
| --- | --- | --- | --- | --- |
| 1 | Fotos do stop motion (matricial) | **12 fotos** de um objeto se movendo aos poucos; celular parado (apoiado em livros), mesma luz, deitado (paisagem 16:9) | Câmera do celular | `midias_brutas/fotos/` |
| 2 | Robô Quadrinho (vetorial) | 1 desenho de formas simples, rosto numa tela; fundo transparente; exportar **SVG** com "robo" no nome | Figma | `midias_brutas/figma/robo.svg` |
| 3 | Logo "Quadro a Quadro" (vetorial) | 1 logo; exportar **SVG** com "logo" no nome | Figma | `midias_brutas/figma/logo.svg` |
| 4 | Falas do robô (áudio) | **6 falas**, na ordem do roteiro (arquivo 04) | Gravador do celular | `midias_brutas/audio/` (01 a 06) |
| 5 | Efeitos (áudio) | **4 efeitos**: carimbo, clique, acerto, erro, nessa ordem | Gravador do celular | `midias_brutas/audio/` (07 a 10) |
| 6 | Música (MIDI) | 1 melodia curta (8 a 16 compassos, 1 ou 2 instrumentos), exportada em **.mid** | Signal (editor MIDI no navegador) | `midias_brutas/trilha.mid` |
| 7 | Vídeo de bastidores | **30 a 60 s** mostrando a montagem e as fotos do stop motion (pode incluir desenho no Figma) | Câmera do celular | `midias_brutas/video/` |
| 8 | Prints do processo (para o relatório) | Figma com o desenho, Signal com as notas, celular gravando etc. | Print Screen | `midias_brutas/prints/` |

Animação: sai do stop motion (fotos) + animações do código. Não precisa produzir nada além.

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

- 30 perguntas: prontas (arquivo 05; fonte: `jogo/js/dados.js`)
- Sons de acerto e erro: **gravar hoje**

**Minigames do jogo completo (em ideação)**

- Keyframes: posicionar 3 poses e ver a interpolação
- Rotoscopia: desenhar por cima de um quadro de vídeo
- Morphing: transformar uma forma em outra

## Sons, música e vídeo (roteiro de gravação)

| Arquivo | Conteúdo |
| --- | --- |
| Fala 1 | "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." |
| Fala 2 | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| Fala 3 | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| Fala 4 | "Processando... aprovado! Você aprende rápido, para um humano." |
| Fala 5 | "Erro detectado. Tente de novo." |
| Fala 6 | "Dia de avaliação! A gerente preparou as perguntas. Boa sorte." |
| Efeitos | Carimbo (bater na mesa), clique (caneta), acerto (palmas), erro ("bzzz") |
| Música | Melodia curta no Signal, exportada em .mid |
| Vídeo | 30 a 60 s de você montando e fotografando o stop motion |
