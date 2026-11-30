> Exportado em 29/11/2026 da aba "Checklist e direção de arte" do documento de planejamento (https://claude.ai/artifact/1we6rfSoV6vkdmt1HqSRJ9). Se o documento online mudar, ele manda.

# Checklist e direção de arte

Nov 29, 2026

## Atenção: a pixel art do seu amigo e a nota

A pixel art do seu amigo **não conta** como nenhuma das 6 mídias: o enunciado exige material original feito por você. As 6 mídias saem só de você (fotos, Figma, voz, MIDI, vídeo e o stop motion), e isso já fecha o requisito.

- **Recomendado:** entregar o protótipo do dia 30/11 só com as suas mídias e colocar a arte dele na versão do jogo que continua depois da nota. Ele dificilmente termina até amanhã, então na prática já é assim.
- **Se entrar algo dele no que for entregue:** nome dele nos créditos ("Pixel art: …") e uma linha no relatório dizendo que é arte de apoio de terceiro e não faz parte das mídias avaliadas. Apresentar como sua pode custar a nota.

O guia para ele está em [Guia de arte – Quadro a Quadro (pixel art)](https://claude.ai/artifact/PvpoGjPSr5HukzgquAdiez). Compartilhe só aquele documento com ele.

A história do jogo (objetivo, mundo, personagens, os 2 dias do intensivo, cartões de tarefa, ranking e finais) está na aba [Mundo e roteiro](https://claude.ai/artifact/PvpoGjPSr5HukzgquAdiez#d85c8a84-6ac1) do mesmo guia, para vocês dois lerem a mesma coisa.

## Checklist das mídias que você faz

São 7 entregas e cerca de 4 horas no total; com elas as 6 mídias estão cobertas. Copie tudo sem editar para `midias_brutas/` e rode o script, que trata e liga no jogo. Nomes com número na frente (`01_`, `02_`) garantem a ordem.

**Fotos (imagem matricial + animação): \~40 min**

- [ ] Objeto simples sobre fundo liso, celular deitado e parado (apoiado em livros), mesma luz
- [ ] 12 fotos, movendo o objeto um pouco entre cada uma → `midias_brutas/fotos/01.jpg` a `12.jpg`
- [ ] Foto do celular montado, para o relatório → `midias_brutas/prints/`

**Desenho vetorial no Figma: \~1h30** (detalhes na próxima seção)

- [ ] Logo "Quadro a Quadro" → `midias_brutas/figma/logo.svg` (obrigatório)
- [ ] Quadrinho, retrato para o diálogo → `midias_brutas/figma/robo.svg`
- [ ] Prints do Figma com o desenho em andamento → `midias_brutas/prints/`

**Voz e efeitos (áudio digitalizado): \~30 min**

- [ ] 6 falas na ordem do roteiro, lugar silencioso, sem fazer voz de robô (o script aplica o efeito) → `audio/01_` a `06_`
- [ ] 4 efeitos: carimbo (bater na mesa), clique (caneta), acerto (palmas), erro ("bzzz") → `audio/07_` a `10_`

**Música MIDI: \~45 min**

- [ ] Melodia curta (8 a 16 compassos, 1 ou 2 instrumentos) no Signal (signalmidi.app) → exportar `trilha.mid` em `midias_brutas/`
- [ ] Print da tela com as notas → `midias_brutas/prints/`

**Vídeo: \~30 min**

- [ ] 30 a 60 s de você montando e fotografando o stop motion (pode incluir o Figma na tela) → `midias_brutas/video/`

**Fechamento**

- [ ] Rodar `python ferramentas/processar_midias.py .` (ou pedir ao Claude Code: skill `processar-midias`)
- [ ] Jogar o jogo inteiro e ouvir todas as falas
- [ ] Informar turma e modelo do celular

## O que desenhar no Figma (vetor)

Para amanhã bastam **2 desenhos: o logo e o Quadrinho**. A interface (botões, caixas, barras) já existe em código; redesenhar no Figma fica para o jogo completo.

| Item | Prancheta no Figma | Quando | Como fazer |
| --- | --- | --- | --- |
| Logo "Quadro a Quadro" | 860 × 270 | **Amanhã (obrigatório)** | Letras grossas em Laranja com sombra dura Laranja escuro 8 px para baixo; um quadro de filme (retângulo com furinhos) como moldura. Letras montadas com quadrados funcionam como ponte com a pixel art |
| Quadrinho (retrato do diálogo) | 280 × 380, fundo transparente | **Amanhã (recomendado)** | Formas simples: tela 4:3 com cantos de 16, corpo menor, antena com bola Laranja, braços finos. Rosto feito de quadrados de 8 × 8 px em Brilho de tela sobre a tela Tinta. Contorno de 4 px Tinta |
| 5 ícones da mesa: rolo, cronômetro, livro, TV, elevador | 130 × 130 cada | Se sobrar tempo | Mesma linguagem do Quadrinho; o Claude Code troca os ícones de código por eles |
| Carimbos APROVADO e DEVOLVIDO | 400 × 140 cada | Se sobrar tempo | Borda dupla, texto contornado, Verde e Vermelho da paleta |
| Kit de interface: botão (normal, passando o mouse, pressionado, desativado), caixa de diálogo com etiqueta do nome, balão, etiqueta de objeto, selo "Concluída", barra de progresso, botões de resposta (normal, certo, errado), moldura do resultado, ícone de música | Componentes no frame 1280 × 720 | Jogo completo | Regras da seção Direção de arte |

**Regras no Figma:** grade de 4 px (Layout grid 4 e 8) · cores só da paleta (crie como Color styles a partir de `arte/paleta_quadro_a_quadro.txt`) · contornos de 4 px na cor Tinta · cantos de 8 ou 16 · sombra dura (deslocamento 0 × 8, sem desfoque) · sem degradê · luz do alto à esquerda.

**Exportar:** selecione a prancheta → Export → SVG, com *Outline text* ligado (senão a fonte some em outro PC). Nomes `logo.svg` e `robo.svg`, em `midias_brutas/figma/`.

## Referências para os personagens

Busque 3 a 5 imagens por linha e junte numa prancheta no Figma ao lado do seu desenho. Use para forma, pose e proporção, nunca para copiar um personagem existente. O mesmo modelo serve para você (vetor) e para o seu amigo (pixel).

| Personagem | Características para buscar | Poses | Expressões | Buscas prontas |
| --- | --- | --- | --- | --- |
| Quadrinho (robô) | Robô pequeno com cabeça de TV ou monitor (tela 4:3), rosto desenhado na tela, uma antena, flutua sem pernas, braços finos de cabo | Parado flutuando, apontando, comemorando de braços para cima, cabeça inclinada (confuso) | Normal, feliz, confuso, falando, erro (olhos em X), processando | [cabeça de TV](https://www.pinterest.com/search/pins/?q=robot%20tv%20head%20character%20design) · [rosto em tela](https://www.pinterest.com/search/pins/?q=screen%20face%20robot%20expressions) · [robô vetorial flat](https://www.pinterest.com/search/pins/?q=flat%20vector%20robot%20character) |
| Gerente | Mulher de \~40 anos, alta, blazer, óculos retangulares, cabelo curto grisalho, crachá, prancheta (é nela que revisa as entregas) | Parada com a prancheta, entrando em cena, apontando para o quadro, anotando | Normal, satisfeita, séria, preocupada, sorrindo | [braços cruzados](https://www.pinterest.com/search/pins/?q=woman%20arms%20crossed%20pose%20reference) · [gerente cartoon](https://www.pinterest.com/search/pins/?q=female%20manager%20character%20design%20cartoon) |
| Estagiário (mãos) | Mãos em primeira pessoa, manga de moletom, carimbo de madeira | Segurando o carimbo, carimbando (levanta, desce, impacto), apontando | — | [mão com carimbo](https://www.pinterest.com/search/pins/?q=hand%20holding%20rubber%20stamp%20reference) · [mão em 1ª pessoa](https://www.pinterest.com/search/pins/?q=first%20person%20hand%20pose%20reference) |

O que observar em cada referência: a silhueta (dá para reconhecer o personagem só pela sombra?), a proporção cabeça/corpo e como olhos e boca mudam entre as expressões.

## Direção de arte: pixel no mundo, vetor na interface

**Decisão:** o mundo (personagens, cenários, objetos) é pixel art em 320 × 180 ampliada ×4; a interface (texto, botões, caixas, ícones, logo) é vetor chapado. Os dois se costuram por uma paleta única de 18 cores, uma grade de 4 px e o Quadrinho, que tem corpo de desenho e rosto de pixels. É o modelo de jogos como *Coffee Talk* e *Unpacking*: cenário em pixel, interface limpa por cima.

| Opção | Texto legível no projetor | Coerência | Requisito vetorial | Veredito |
| --- | --- | --- | --- | --- |
| Tudo em pixel | Ruim: fonte pixel ampliada cansa e borra em parágrafos (manual, quiz) | Alta | Precisa de outro item vetorial | Não |
| Tudo em vetor | Boa | Alta | Ok | Perde a arte do seu amigo |
| **Pixel no mundo, vetor na interface** | **Boa** | **Alta, com as regras abaixo** | **Ok (logo, Quadrinho, interface)** | **Escolhida** |

**Como os dois estilos se encaixam**

- **Mesma grade:** 1 pixel do mundo = 4 px de tela; toda medida da interface é múltiplo de 4.
- **Mesmo contorno:** 1 px Tinta no pixel ampliado dá exatamente 4 px na tela, a mesma espessura do contorno vetorial.
- **Mesma sombra:** sombra dura de 8 px na interface = 2 px do mundo; nenhum dos dois usa desfoque ou degradê.
- **Mesma luz:** do alto à esquerda nos dois.
- **Mesmo ritmo:** sprites a 8 ou 12 fps; animações da interface entre 120 e 300 ms.
- **Pontes de forma:** rosto do Quadrinho e letras do logo feitos de quadrados.
- **Papel de cada um:** pixel = lugar, vetor = controle. O laranja aparece só no que pede clique.

**Métricas usadas (medidas no código atual do jogo)**

| Métrica | Referência | Como está no jogo | Ação |
| --- | --- | --- | --- |
| Tamanho do texto | [XAG 101](https://devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/101): corpo ≥ 26 px em 1080p para TV (≈ 18 px em 720p); o projetor da sala vale como TV | Diálogo 23 px, quiz 20–28, manual 18,5, balão 18 | Nada abaixo de 18 px; subir o manual para 20 |
| Contraste do texto | [XAG 102](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102): ≥ 4,5:1 (texto normal), 3:1 (texto grande) | Texto/fundo 14,1:1 · manual 12,0:1 · texto fraco/cartão 5,7:1 | Ok |
| Contraste dos botões coloridos | Mesma regra | Branco sobre laranja 3,2:1 · laranja do hover 2,1:1 · resposta certa (branco sobre verde) 2,2:1 · resposta errada 3,6:1 | Texto Tinta `#141a26` sobre laranja (7,4:1) e verde (7,3:1); vermelho escurecido `#b33a3e` com texto branco (5,3:1) |
| Alvo de clique (Lei de Fitts) | Mínimo 44–48 px (Apple HIG, Material Design) | Botões ≥ 50 px, cartões 200 × 250 | Ok; objetos pixel de 40 × 40 viram 160 × 160 |
| Escolhas por tela (Lei de Hick) | Poucas opções, sem rolagem | Mesa com 5, quiz com 4 alternativas | Ok |
| Cor (60-30-10) | 60% base, 30% neutros, 10% acento | Fundo azul, mesa e papel neutros, laranja nos botões | Manter o laranja só para interação |
| Figura × fundo | Teste da silhueta: personagem legível com a imagem a 25% | Ainda sem arte final | Conferir em cada sprite |
| Escala inteira | 320 × 180 × 4 = 1280 × 720 exato | Palco já é 1280 × 720 | Sprites com `image-rendering: pixelated` |
| Retorno de ação | Heurística 1 de Nielsen: o sistema mostra o que aconteceu | Carimbo, som e cor em cada resposta | Ok |

**Ajustes no jogo atual** (pedir ao Claude Code, cerca de 15 min): texto escuro nos botões laranja e verdes · bordas de 3 para 4 px · cantos de 12 para 8 ou 16 · manual em 20 px. A mesa do CSS já começa em 74% da altura, o mesmo y = 133 do cenário em pixel.

## Checklist para tirar 10

O que dá nota é cumprir **todos** os itens do enunciado e provar que as mídias são suas; arte bonita ou jogo grande não compensam um item faltando. Os itens já feitos estão marcados.

**Obrigatório: o protótipo**

- [x] Proposta enviada (nome, matrícula, temas por preferência, resumo, ferramentas)
- [x] Software educacional sobre Animação como recurso para Sistemas Multimídia
- [x] Navegação não-linear (mesa de trabalho em qualquer ordem)
- [x] Feito com linguagem de programação (HTML, CSS e JavaScript)
- [x] Quiz: 10 perguntas sorteadas de 30, sorteio novo a cada partida, percentual no fim
- [ ] Imagem matricial feita por você: as 12 fotos
- [ ] Imagem vetorial feita por você: o logo (e o Quadrinho)
- [ ] Áudio digitalizado feito por você: 6 falas e 4 efeitos
- [ ] Música MIDI feita por você
- [ ] Vídeo feito por você
- [ ] Animação: o stop motion com as suas fotos (as animações de código já existem)

**Obrigatório: a entrega no Drive, sem compactar**

- [ ] Mídias originais sem edição (`midias_brutas`)
- [ ] Mídias editadas (`midias_editadas`)
- [ ] Pasta do jogo
- [ ] Relatório em PDF **e** em documento de texto, com: proposta revisada, problemas encontrados, técnicas, equipamentos de captura, softwares, código-fonte, antes e depois
- [ ] Slides em PowerPoint

**Obrigatório: a apresentação**

- [ ] Até 15 minutos, com o protótipo funcionando ao vivo e os slides
- [ ] Mostrar como cada uma das 6 mídias foi produzida
- [ ] Pedir antes caixa de som e cabo HDMI, se precisar
- [ ] Quem apresenta ensaiou com as notas dos slides

**Confirmar agora:** você disse que a sua amiga que apresenta está no grupo, mas a proposta foi enviada só com o seu nome. Se ela for integrante, o nome e a matrícula dela entram na capa do relatório e nos slides; vale avisar o professor. Se não for, confirme com ele que outra pessoa pode apresentar.

**Diferencial (pesa a favor)**

- Antes e depois bem visível: foto original × tratada, formas de onda, quadro do vídeo (o script já gera)
- Prints do processo de cada mídia (Figma, Signal, celular gravando)
- Vídeo de bastidores mostrando você produzindo: é a melhor prova de autoria
- Relatório que explica a troca de Godot para HTML como decisão técnica (já está no gerador)
- Conteúdo do manual e do quiz igual ao dos slides do professor (já está)
- Jogo sem erros, abrindo sem internet em qualquer PC
- Cuidados de acessibilidade (contraste e tamanho de texto) citados no relatório

**Não precisa para a nota**

- Godot (a proposta revisada justifica o HTML)
- Pixel art e a versão de 2 dias com quadro kanban (é a evolução do jogo; a demo atual já cumpre o enunciado)
- Mais minigames (keyframes, rotoscopia, morphing)
- Kit de interface no Figma
- Salvar progresso, menu de opções, versão para celular
- Música com vários instrumentos ou vídeo com efeitos de edição
