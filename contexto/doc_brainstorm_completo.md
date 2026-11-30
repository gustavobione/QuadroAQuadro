> Exportação do documento "Brainstorm do Protótipo Multimídia – Unidade 2" (Claude Docs) em 29/11/2026.
> **Atenção:** é o histórico do planejamento. As seções sobre Godot, MuseScore, Audacity, CapCut, OBS, "A bola", brinquedos ópticos e o plano de 2 dias estão **desatualizadas**. O escopo atual está em `03_escopo_do_jogo.md` e as decisões em `10_historico_de_decisoes.md`.

# Brainstorm do Protótipo Multimídia – Unidade 2

Nov 7, 2026 · @Gustavo Bione

## Escopo: o que é fixo e o que é livre

O escopo é fechado no **"o quê"** (software educacional sobre um dos 4 temas, 6 mídias originais, quiz, relatório) e aberto no **"como"**: formato, plataforma, estilo visual e história são escolha sua.

| Fixo (vale nota, não pode faltar) | Livre (você decide) |
| --- | --- |
| Software educacional que ensina o tema definido pelo professor | Formato: material interativo, jogo, simulador, museu virtual, história interativa |
| Navegação não-linear: o usuário escolhe a ordem | Plataforma: HTML/JS, Godot ou Unity |
| As 6 mídias, todas produzidas por você | Estilo visual, personagens, narrativa, nome do projeto |
| Quiz: 5+ perguntas sorteadas de um banco de 15+, com percentual no final | Tipo de pergunta: múltipla escolha, V ou F, com imagem, vídeo ou som |
| Relatório técnico em PDF + PowerPoint + arquivos brutos e editados | Extras: pontuação, medalhas, mascote, glossário, modo escuro |
| Apresentação de até 15 min com o protótipo funcionando | Quantidade de módulos e profundidade do conteúdo |

**Até onde dá para explorar:** qualquer formato serve, desde que o centro continue sendo *ensinar o tema*. Um jogo é aceito porque também é software educacional, mas se o conteúdo ficar raso ou faltar alguma das 6 mídias, o visual não compensa.

**Trabalho individual:** o enunciado fala em grupo de *no máximo* 5, então fazer sozinho cabe. Vale confirmar com o professor, e lembrar que mídias, código, relatório e apresentação ficam todos com você, o que pesa na escolha do formato.

## Checklist do enunciado

Cada item abaixo vem direto do enunciado; se todos estiverem marcados no dia da entrega, nada que vale nota ficou de fora.

**Proposta (item 1)**

- [ ] Grupo de no máximo 5 alunos (individual cabe; confirmar com o professor)
- [ ] Nome completo e matrícula
- [ ] Temas numerados de 1 a 4 por preferência
- [ ] Resumo: o que será feito, recursos e funcionalidades
- [ ] Softwares e ferramentas de desenvolvimento

**Protótipo (itens 2 a 4)**

- [ ] Software educacional sobre o tema definido pelo professor
- [ ] Interação não-linear (usuário escolhe a ordem, como no material DOL/EAD)
- [ ] Autoria com linguagem de programação (HTML/CSS/JS), não só PowerPoint
- [ ] As 6 mídias presentes: imagem matricial, imagem vetorial, áudio digitalizado, música MIDI, vídeo, animação
- [ ] Todo o material é original, produzido por você
- [ ] Quiz com no mínimo 5 perguntas sorteadas de um banco de no mínimo 15
- [ ] Sorteio diferente a cada execução
- [ ] Percentual de acerto exibido no final

**Entrega (item 5 e OBS)**

- [ ] Material editado E não editado (arquivos brutos) no Drive
- [ ] Relatório técnico em PDF: proposta revisada, problemas encontrados, técnicas, equipamentos de captura, softwares, código-fonte, antes e depois
- [ ] Relatório (documento de texto) e slides (PowerPoint) também soltos, sem compactar

**Apresentação (itens 6 e 7)**

- [ ] Você apresenta tudo sozinho: ensaiar para caber nos 15 minutos
- [ ] Mostrar como cada mídia foi produzida
- [ ] Protótipo funcionando ao vivo + PowerPoint resumindo o relatório
- [ ] No máximo 15 minutos
- [ ] Pedir antes qualquer recurso especial (caixa de som, cabo HDMI)
- [ ] Prazo: até a aula antes da prova

## Que tipo de projeto fazer

Jogo, app ou material interativo: todos servem, desde que ensinem o tema. Para um projeto solo, o mais seguro é **material interativo com um laboratório e toques de jogo**; o jogo completo é o mais arriscado.

| Formato | Como funciona | Encaixe no enunciado | Esforço solo | Risco principal |
| --- | --- | --- | --- | --- |
| Material didático interativo (estilo DOL/EAD) | Menu com módulos em qualquer ordem, cada um com texto, imagem, narração e vídeo; quiz no final | Total: é o exemplo citado no enunciado | Baixo | Parecer um slide se não tiver interação |
| Museu ou exposição virtual | Salas temáticas (história, técnicas, formatos); clicar numa obra abre a mídia e a explicação | Alto: não-linear por natureza | Baixo a médio | Virar só galeria, sem explicação |
| Simulador ou laboratório | O usuário mexe em controles (FPS, bitrate, taxa de amostragem) e vê ou ouve o resultado na hora | Alto: ensina fazendo | Médio | Programar os efeitos leva tempo |
| História interativa | Um personagem conta o conteúdo; escolhas levam a capítulos diferentes | Bom, se as escolhas não formarem uma linha reta | Médio | Roteiro grande demais |
| Escape room ou caça ao tesouro | Salas com desafios sobre o tema; resolver todas libera o quiz | Médio | Médio a alto | Portas que abrem em sequência deixam a navegação linear |
| Jogo educativo (exploração ou aventura) | Personagem anda por um mapa; cada área ensina um conceito; o quiz é o desafio final | Bom, se o conteúdo for ensinado de fato | Alto | O jogo vira o foco e o conteúdo fica raso |

**Recomendação para projeto solo:** combinar material interativo + laboratório, com toques de museu ou de jogo (mapa clicável, pontos, mascote). Dá cara de jogo sem o custo de um jogo.

## Plataforma: HTML, Godot ou Unity

Para fazer sozinho, **HTML + CSS + JavaScript** é o caminho mais curto, porque o navegador já toca vídeo, áudio e SVG sem nada extra. Godot ou Unity valem a pena se você já domina o motor e quer muito o formato de jogo.

| Critério | HTML + CSS + JS | Godot 4 | Unity |
| --- | --- | --- | --- |
| Vídeo | MP4 nativo (tag `video`) | Só Ogg Theora (.ogv) nativo; precisa converter o MP4 ([docs](https://docs.godotengine.org/en/4.5/tutorials/animation/playing_videos.html)) | MP4 (H.264) no componente VideoPlayer |
| Música MIDI | Biblioteca html-midi-player ou Tone.js | Sem MIDI nativo; addon gratuito [Godot MIDI Player](https://godotengine.org/asset-library/asset/1667) (GDScript, usa SoundFont) ou o [FluidSynth Godot](https://noisy-gate.itch.io/fluidsynthgodot) (alpha, em C#) | Sem MIDI nativo; plugin [Maestro MPTK Free](https://assetstore.unity.com/packages/tools/audio/maestro-midi-player-tool-kit-free-107994/reviews) |
| Imagem vetorial | SVG nativo, continua vetor na tela | SVG é convertido em imagem ao importar | Precisa do pacote Vector Graphics |
| Animação | CSS @keyframes, SVG, Canvas | AnimationPlayer, sprites, tweens | Animator, Timeline, sprites |
| Quiz com sorteio | Simples (lista + embaralhar) | Simples (GDScript) | Simples (C#) |
| Entrega e apresentação | Abre o index.html em qualquer PC | Exportar .exe ou versão web e testar no PC da sala | Build mais pesado; testar no PC da sala |
| Curva de aprendizado | Menor | Média | Maior |

Se escolher Godot ou Unity, resolva MIDI e vídeo antes de qualquer outra coisa: são os dois pontos que podem travar o projeto.

## Banco de ideias por tema

Como o professor define o tema, vale ter uma ideia para cada um; a de Animação é a sua 1ª opção. Abaixo vêm 3 ideias por tema, cada uma num formato diferente (material interativo, simulador ou museu, jogo). Em todas, as 6 mídias continuam obrigatórias; a coluna *Mídia em destaque* mostra onde cada ideia se apoia mais.

### 1º Animação como recurso para sistemas multimídia

**O que ensinar:** por que imagens em sequência parecem movimento e o que é FPS · técnicas (quadro a quadro, stop motion, keyframes e interpolação, 2D x 3D) · princípios (easing, comprimir e esticar, antecipação) · formatos (GIF, sprite sheet, CSS e SVG) · usos em interfaces, jogos e educação.

| Ideia | Formato | Como funciona | Mídia em destaque | Esforço solo |
| --- | --- | --- | --- | --- |
| AnimaLab | Material interativo + laboratório | 5 módulos em qualquer ordem. No laboratório, o usuário muda o FPS de um flipbook (6, 12, 24) e o easing de uma bola quicando e vê a diferença na hora | Seu stop motion tocado quadro a quadro; bola e mascote em SVG animado | Baixo a médio |
| Museu da Animação | Museu virtual | Salas: brinquedos ópticos (taumatrópio, zootrópio, flipbook), animação tradicional, stop motion, animação digital. Clicar numa obra abre foto, explicação narrada e vídeo | Um flipbook ou taumatrópio feito à mão por você, fotografado e animado; vídeo mostrando como fez | Baixo a médio |
| Estúdio de Animação | Jogo educativo | O jogador é estagiário de um estúdio. Cada sala tem uma tarefa (ajustar o FPS para a cena ficar fluida, posicionar keyframes, escolher o easing certo). Salas em qualquer ordem; todas concluídas liberam o quiz final | Cenários vetoriais e personagem em sprite sheet desenhados por você | Alto |

### 2º Vídeo digital para sistemas multimídia

**O que ensinar:** vídeo como sequência de quadros e FPS · resolução e proporção de tela (720p, 1080p, 4K; 16:9 x 9:16) · compressão, codecs (H.264, H.265) e contêineres (MP4, WebM, MKV) · bitrate e tamanho do arquivo · captura e edição (cortes, transições, legendas, chroma key) · streaming.

| Ideia | Formato | Como funciona | Mídia em destaque | Esforço solo |
| --- | --- | --- | --- | --- |
| CineByte | Material interativo + laboratório | Módulos em qualquer ordem. No laboratório, o mesmo vídeo aparece em 3 resoluções e 3 bitrates lado a lado, com o tamanho em MB, e um seletor de FPS (15, 30, 60) | Seu vídeo exportado em várias versões: o antes e depois já é o conteúdo | Baixo a médio |
| Bastidores do Vídeo | Simulador de antes e depois | O usuário liga e desliga etapas da edição (corte, transição, correção de cor, legenda, chroma key) e vê a versão correspondente, com a explicação de cada técnica | Gravação sua com fundo verde (um pano serve) antes e depois do chroma key | Médio |
| Detetive do Pixel | História interativa / jogo | Um detetive analisa gravações para resolver um caso. Cada pista exige um conceito (ampliar não cria detalhe, compressão gera blocos, FPS baixo perde movimento). Escolhas levam a cenas diferentes; o quiz é o interrogatório final | Vídeos curtos gravados por você em qualidades diferentes; personagens vetoriais | Médio a alto |

### 3º Áudio digital para sistemas multimídia

**O que ensinar:** som analógico x digital · amostragem (taxa, teorema de Nyquist) e quantização (bits) · taxa de bits e tamanho do arquivo · formatos com e sem perdas (WAV, FLAC, MP3, AAC, OGG) · mono x estéreo · captura (microfone, ruído) e edição (corte, normalização, redução de ruído, efeitos).

| Ideia | Formato | Como funciona | Mídia em destaque | Esforço solo |
| --- | --- | --- | --- | --- |
| Onda Sonora | Material interativo + laboratório | Módulos em qualquer ordem. No laboratório, a mesma gravação toca em 8, 22 e 44,1 kHz e em 8 e 16 bits, com a forma de onda desenhada na tela e o tamanho do arquivo | Suas gravações; forma de onda animada em Canvas | Médio |
| Estúdio de Podcast | Simulador de antes e depois | O usuário trata uma gravação crua sua etapa por etapa (cortar, remover ruído, normalizar, comprimir para MP3) e ouve o antes e depois de cada passo, com a explicação | O próprio tratamento no Audacity vira o conteúdo | Baixo a médio |
| Caça aos Sons | Jogo de exploração | Mapa ilustrado do campus ou da cidade; clicar nos locais toca sons gravados por você. Desafios: descobrir qual versão foi comprimida, qual tem amostragem menor, qual é estéreo | Mapa vetorial desenhado por você + sons de ambiente gravados | Médio |

### 4º Música e voz sintetizadas para sistemas multimídia

**O que ensinar:** som gravado x sintetizado · MIDI (notas, canais, instrumentos, e por que o arquivo é tão pequeno: guarda instruções, não áudio) · síntese: osciladores (senoidal, quadrada, dente de serra), envelope ADSR, filtros · sintetizadores x samplers · voz sintetizada (texto para fala): como funciona e onde é usada (acessibilidade, assistentes virtuais).

| Ideia | Formato | Como funciona | Mídia em destaque | Esforço solo |
| --- | --- | --- | --- | --- |
| SintetizaLab | Material interativo + laboratório | Módulos em qualquer ordem. No laboratório, um teclado virtual (Web Audio API) em que o usuário troca a forma de onda e o ADSR e ouve a diferença, e uma caixa de texto que fala com voz sintetizada (Web Speech API), com ajuste de velocidade e tom | Sua música MIDI tocando com instrumentos diferentes | Médio |
| Gravado x Sintetizado | Museu de comparações | Pares lado a lado: sua voz gravada x a mesma frase em voz sintetizada; um instrumento real gravado (violão, palmas) x o mesmo trecho em MIDI; cada par com o tamanho dos arquivos e a explicação | As comparações já são o antes e depois do relatório | Baixo |
| Rádio Robô | Jogo / história interativa | O usuário produz uma rádio: monta a vinheta escolhendo instrumentos MIDI e uma locutora robô lê as notícias. Cada bloco da programação ensina um conceito, em qualquer ordem | Vinheta MIDI composta por você + voz sintetizada | Médio a alto |

**Extras que ajudam a tirar nota alta** (escolha 2 ou 3, só depois do obrigatório pronto):

- Mascote vetorial animado que guia o usuário pelos módulos
- Glossário clicável: termos destacados abrem uma explicação rápida
- Barra de progresso mostrando quais módulos já foram visitados
- Legendas no vídeo e botão para ligar/desligar música e narração (acessibilidade)
- Tela de bastidores mostrando o antes e depois das mídias, que também serve para a apresentação

## As 6 mídias (exemplo com o AnimaLab)

No exemplo do AnimaLab (Animação em HTML), cada mídia tem um lugar fixo no protótipo e um arquivo bruto guardado para o "antes e depois" do relatório. Em Godot ou Unity mudam as ferramentas de autoria, não as mídias.

| Mídia | Onde aparece | Como produzir | Ferramenta | Formato final | Antes → depois (relatório) |
| --- | --- | --- | --- | --- | --- |
| Imagem matricial | Fotos dos módulos, quadros do stop motion, fundo da tela inicial | Fotos tiradas no celular por você | GIMP ou Photopea | JPG (fotos), PNG (recortes) | Foto original → recortada, cor corrigida, redimensionada e comprimida |
| Imagem vetorial | Mascote, ícones, botões do menu, diagramas explicativos | Desenhado do zero por você | Inkscape | SVG | Esboço no papel → vetor final |
| Áudio digitalizado | Narração de cada módulo e efeitos de clique, acerto e erro | Voz gravada com celular ou microfone, em lugar silencioso | Audacity | MP3 ou OGG | Gravação com ruído → redução de ruído, corte, normalização |
| Música MIDI | Trilha de fundo do menu e do quiz | Melodia composta por você | MuseScore 4 ou LMMS | .mid tocado no navegador | Partitura/rascunho → arquivo .mid final |
| Vídeo | Vídeo de bastidores mostrando como o stop motion foi feito | Gravado no celular por você | Shotcut ou DaVinci Resolve | MP4 (H.264) | Clipes brutos → vídeo cortado, com legenda e trilha |
| Animação | Stop motion tocado quadro a quadro, flipbook com FPS ajustável, bola quicando, mascote animado | Fotos sequenciais + animações programadas | JavaScript (Canvas), CSS @keyframes, SVG | PNGs em sequência + código | Quadros soltos → animação rodando no app |

**Dois cuidados técnicos que evitam perder ponto:**

- **MIDI no navegador:** o navegador não toca arquivo .mid sozinho. Use a biblioteca *html-midi-player* (ou Tone.js + @tonejs/midi), que toca o .mid de verdade. Não converta para MP3, senão deixa de ser MIDI.
- **Vídeo x animação:** se o stop motion for exportado como MP4, ele vira vídeo. Para contar como animação, toque os quadros (PNGs) via código e deixe o MP4 de bastidores como a mídia de vídeo.

Guarde todos os arquivos brutos (fotos, gravações, clipes) numa pasta separada desde o primeiro dia: o enunciado exige o material não editado.

## Limites e recomendações

A regra para não fugir do escopo: **primeiro tudo o que é obrigatório funcionando, depois os extras**. Sozinho, um protótipo enxuto e completo vale mais que um grande pela metade.

**O que evitar (pode custar nota)**

- Usar imagem, música, som ou vídeo da internet: tudo precisa ser produzido por você. Bibliotecas de código podem, desde que citadas no relatório.
- Gerar as mídias com IA: o enunciado pede material feito por você, e o "antes e depois" do relatório perde o sentido.
- Usar personagens, cenários ou sons prontos da Unity Asset Store ou da Godot Asset Library.
- Liberar o conteúdo só em sequência obrigatória: isso deixa a navegação linear.
- Deixar o jogo ou o visual tomar o lugar do conteúdo do tema.
- Apagar arquivos brutos: eles também são entregáveis.

**Tamanho sugerido para um projeto solo**

| Parte | Mínimo seguro | Se sobrar tempo |
| --- | --- | --- |
| Módulos de conteúdo | 4 | 5 a 6 |
| Laboratório interativo | 1 demonstração | 2 a 3 |
| Quiz | Banco de 15, sorteia 5 (o mínimo exigido) | Banco de 20, sorteia 10, com perguntas de imagem e som |
| Vídeo | 1 vídeo de 1 a 2 min | Com legendas |
| Música MIDI | 1 trilha de cerca de 1 min em loop | Uma trilha no menu e outra no quiz |
| Narração | 1 áudio curto por módulo | Efeitos sonoros de acerto e erro |
| Animação | 1 animação quadro a quadro + animações de interface | Mascote animado |

**Ordem de prioridade**

1. Esqueleto navegável (menu + telas) e quiz funcionando: garante cedo a parte estrutural.
2. As 6 mídias, uma de cada, mesmo simples.
3. Conteúdo do tema em cada módulo.
4. Relatório e slides, escritos enquanto produz (tire prints do antes e depois na hora).
5. Extras.

**Na apresentação:** teste no PC da sala antes, leve o projeto em pendrive e no Drive, e tenha um vídeo do protótipo rodando como plano B.

## Espaço do brainstorm

Anote e compare ideias aqui. As três primeiras linhas são sugestões minhas: edite, apague ou acrescente linhas à vontade, e dê uma nota de 0 a 5 para cada uma.

| Ideia | Formato | Tema | Plataforma | Prós | Contras | Nota (0 a 5) |
| --- | --- | --- | --- | --- | --- | --- |
| AnimaLab: módulos + laboratório de animação | Material interativo + simulador | Animação | HTML | Menor risco; todas as mídias nativas | Menos cara de jogo |  |
| Museu da Animação: salas da história às técnicas | Museu virtual | Animação | HTML | Não-linear natural; fácil de expandir | Pode virar só galeria |  |
| Estúdio de Animação: explorar salas e cumprir tarefas | Jogo educativo | Animação | Godot ou HTML | Mais divertido de apresentar | Mais tempo; MIDI e vídeo dão trabalho no Godot |  |
| (sua ideia) |  |  |  |  |  |  |

**Perguntas que ajudam a decidir:**

- Quantas horas por semana você tem até a aula antes da prova?
- Você já domina Godot ou Unity a ponto de resolver vídeo e MIDI sem travar?
- O que você quer que o professor veja na apresentação: algo divertido de jogar ou algo muito bem explicado?

## Ideia em foco: Quadro a Quadro

Dá para fazer no Godot mesmo aprendendo agora, se o jogo for **point-and-click** (clicar nos objetos da mesa, sem andar nem física) e cada tarefa tiver **um** minigame curto.

**História:** primeira semana de um estagiário num estúdio de jogos. Você é visto em primeira pessoa, como em Papers, Please. A gerente deixa as tarefas de treinamento na sua mesa e some numa reunião; quem ajuda é o robô assistente do estúdio, meio quebrado e sarcástico, que explica os conceitos. Terminadas as tarefas, a gerente volta com uma avaliação surpresa: o quiz decide se você está qualificado para começar a trabalhar.

**Onde fica a não-linearidade:** a abertura é linear e curta; as tarefas do treinamento podem ser feitas em qualquer ordem e refeitas; o Manual do Estagiário fica aberto a qualquer momento. Todo o conteúdo que cai no quiz está nessa parte livre, e é isso que o enunciado cobra.

| Na mesa de trabalho | O que ensina | Como funciona | Mídias |
| --- | --- | --- | --- |
| Ficha: Stop Motion | Quadros e sequência | Arrastar as fotos do stop motion para a ordem certa e ver a cena rodar | Fotos (matricial), animação quadro a quadro |
| Ficha: FPS | Taxa de quadros | Ajustar o FPS (6, 12, 24) até a cena ficar fluida | Animação, narração |
| Ficha: A bola | Keyframes, easing, comprimir e esticar | Posicionar as poses-chave e escolher os ajustes que deixam o quique natural | Vetorial, animação |
| Manual do Estagiário | Todo o conteúdo do tema | Livro aberto a qualquer momento; cada ficha concluída libera uma curiosidade extra | Vetorial, imagens |
| TV da mesa | Como o jogo foi produzido | Vídeo de bastidores | Vídeo |
| Painel do elevador | Visão do jogo completo | Andares de Áudio, Vídeo e Música trancados: "só depois de ser contratado" | Vetorial |
| Avaliação surpresa | Revisão de tudo | Quiz: 10 perguntas sorteadas de 30, com percentual e opção de refazer com novo sorteio | Áudio (acerto e erro), música MIDI |

Em cada ficha, você responde carimbando APROVADO ou DEVOLVIDO nas entregas de teste, como em Papers, Please. Os minigames são fáceis de propósito: é um treinamento, e o foco é entender o conceito.

Finais pelo percentual: 70% ou mais, contratado (fim da demo) · de 50% a 69%, mais uma semana de treinamento · abaixo de 50%, o robô fica com a vaga.

**Módulos bloqueados:** valem a pena se forem poucos (2 ou 3), baratos (um botão com cadeado) e se nada do quiz depender deles. Na apresentação, viram o roadmap do jogo completo e ainda mostram que a ideia serve para os outros temas da disciplina.

**Arte necessária (enxuta)**

- 2 personagens: a gerente, com 3 expressões, e o robô assistente, com o rosto numa tela (fácil de desenhar e de animar). O protagonista aparece só em primeira pessoa: mãos e a mesa.
- 3 cenários: tela inicial, mesa de trabalho (o hub) e a sala da gerente (avaliação).
- A voz do robô pode ser a sua, gravada e com efeito robótico no Audacity: rende um bom antes e depois para o relatório.

**Arte de amigo ou de IA:** o enunciado exige material original "feito por vocês". Imagens geradas por IA ou desenhadas por alguém de fora do grupo não contam como suas, podem custar nota e não têm o "antes e depois" que o relatório pede. Use IA e o seu amigo para referências, paleta de cores e feedback; os desenhos finais precisam ser seus. Se o amigo for da turma, ele pode entrar no grupo.

**Plano técnico no Godot 4**

- Uma cena por sala + mapa + reunião, trocadas por botões.
- Diálogos: uma caixa de texto simples feita por você, ou um addon de diálogo da Asset Library.
- MIDI: addon Godot MIDI Player + um arquivo SoundFont (.sf2), que é o banco de instrumentos. A música composta continua sendo sua.
- Vídeo: converter o MP4 para .ogv (Ogg Theora), o único formato nativo.
- Vetorial: desenhar em SVG no Inkscape. O Godot converte em imagem ao importar, então entregue os .svg e explique isso no relatório.
- Animações: AnimationPlayer e Tween, que já são o próprio conteúdo das salas de keyframes e princípios.

**Plano de segurança:** nos primeiros 2 ou 3 dias, faça um teste técnico no Godot: tocar o .mid, tocar o .ogv, trocar de cena e sortear perguntas. Se algo travar, o mesmo jogo pode ser feito em HTML com os mesmos desenhos e sons, sem perder o que já produziu.

&#91;embedded content: estrutura da demo · treinamento livre, avaliação surpresa e 3 finais\]

A mesa de trabalho é o centro: as fichas, o manual e a TV abrem em qualquer ordem e podem ser refeitas; o elevador mostra os andares do jogo completo, ainda trancados.

### Nova direção: estúdio de jogos no ritmo de Papers, Please

O cenário passa a ser um **estúdio de jogos**, e o jogo ganha o ritmo de *Papers, Please*: cada expediente traz entregas para inspecionar, regras novas do chefe e contas para pagar no fim do dia.

Na demo, os expedientes, o salário e as contas ficam como visão do jogo completo. O que entra já é o carimbo de aprovado ou devolvido, usado para responder em cada ficha do treinamento.

**Loop de um expediente:**

1. O chefe afixa as regras do dia (ex.: "o cliente quer 24 fps", "todo impacto precisa de comprimir e esticar").
2. Entregas dos animadores chegam à sua mesa. Você assiste, compara com as regras e com o manual, e aprova ou devolve apontando o erro: quadro fora de ordem, FPS errado, keyframe faltando, movimento sem easing.
3. Entre as entregas, um minigame rápido do dia a dia ligado ao conteúdo (ex.: o café derramou nos desenhos e você precisa reordenar os quadros).
4. Fim do expediente: salário menos café, aluguel e outros gastos, com eventos engraçados.
5. A reunião com o cliente é o quiz final.

**Cuidado com a navegação não-linear:** em Papers, Please os dias vêm em sequência, o que deixaria o jogo linear. Para cumprir o enunciado, deixe os expedientes (ou setores) escolhíveis num mapa ou calendário, e o *Manual do Estagiário* (o conteúdo explicativo) aberto a qualquer momento, com tópicos em qualquer ordem.

**Bônus:** um estúdio de jogos tem setores de animação, vídeo (trailers e cutscenes), áudio (efeitos sonoros) e música (trilha MIDI e vozes). Se o professor atribuir outro tema, o jogo continua o mesmo e só muda o setor em que você trabalha.

**Referências para pesquisar:** veja a seção *Jogos de referência*, logo abaixo, e acrescente as que encontrar pelo estilo de arte.

## Escopo fechado da demo

A demo ensina **três ideias de animação**, uma por ficha, com um manual de 7 páginas e um quiz de 30 perguntas. Tudo o que não está nesta seção fica para o "jogo completo". O escopo vale tanto para Godot quanto para HTML.

| Ficha | O jogador sai sabendo | Minigame | Entrega para carimbar |
| --- | --- | --- | --- |
| Stop Motion | Animação é uma sequência de quadros; stop motion fotografa objetos movidos aos poucos; a ordem dos quadros importa | Ordenar 8 quadros do seu stop motion | Uma entrega com um quadro fora de ordem: devolver |
| FPS | FPS são quadros por segundo; 24 fps é o padrão do cinema; poucos FPS deixam a cena travada | Escolher 6, 12 ou 24 fps até a cena ficar fluida | O cliente pediu 24 fps e recebeu 6: devolver |
| A bola | Keyframes marcam as poses; a interpolação cria o meio; easing e comprimir e esticar dão vida ao movimento | Em ideação: posicionar 3 poses-chave e ligar easing e squash (pode ser trocado por outro minigame) | Bola dura, sem easing e sem squash: devolver |

**Manual do Estagiário (7 páginas, aberto o tempo todo):**

1. O que é animação e a ilusão de movimento
2. Brinquedos ópticos: flipbook, taumatrópio e zootrópio
3. Quadro a quadro e stop motion
4. FPS e quantos quadros cada segundo pede
5. Keyframes e interpolação
6. Princípios: easing, comprimir e esticar, antecipação
7. Animação em sistemas multimídia: GIF, sprite sheet, interfaces e jogos

**Quiz:** o banco (meta de 30 perguntas, 18 já prontas) está na aba Banco do quiz. O jogo sorteia 10 por partida, com pelo menos 1 de cada ficha, mostra o percentual no fim e permite refazer com novo sorteio.

**Fora da demo (jogo completo):** expedientes com salário e contas · andares de Áudio, Vídeo e Música · andar pelo estúdio · personagens com animação de andar · mais personagens · salvar progresso · dificuldade progressiva. Ideia nova que surgir durante o projeto entra nesta lista, não no prazo.

## Jogos de referência

A base mais próxima do que você quer é **Lil' Guardsman**: a inspeção de Papers, Please com visual cartunesco e humor. Os outros completam com minigames, manual, quiz e a rotina de trabalho.

| Jogo | O que aproveitar | Visual e tom | Como usar no seu jogo |
| --- | --- | --- | --- |
| Papers, Please (Lucas Pope, 2013) | Inspeção com regras novas a cada dia; contas no fim do expediente | Pixel art sombrio | Mesa onde chegam as entregas de animação para aprovar ou devolver |
| [Lil' Guardsman](https://www.techradar.com/gaming/consoles-pc/lil-guardsman-is-coming-to-pc-and-consoles-this-month-inspired-by-papers-please-and-night-in-the-woods) (Hilltop Studios, 2024) | Inspeção com ferramentas (raio X, voltar no tempo) e mais de 100 personagens; inspirado em Papers, Please e Night in the Woods | 2D cartunesco, cômico, com vozes | Ferramentas do estagiário: lupa de quadros, contador de FPS, régua de keyframes |
| [Death and Taxes](<https://en.wikipedia.org/wiki/Death_and_Taxes_(video_game)>) (Placeholder Gameworks, 2020) | Emprego de escritório: o Ceifador decide destinos seguindo (ou não) as ordens do chefe; o dinheiro personaliza a mesa | Humor ácido de escritório | Chefe que passa ordens; salário compra itens para a mesa do estagiário |
| [That's Not My Neighbor](https://nachogames.itch.io/thats-not-my-neighbor) (Nacho Sama) | Porteiro compara visitantes com documentos para achar impostores | 2D, terror cômico | "Ache a animação impostora": comparar a entrega com a ficha do cliente |
| [Strange Horticulture](https://en.wikipedia.org/wiki/Strange_Horticulture) (Bad Viking, 2022) | Livro incompleto consultado para identificar plantas; cada acerto libera páginas | Clima aconchegante, interface tátil | Manual do Estagiário que ganha páginas a cada acerto, lido em qualquer ordem |
| Ace Attorney (Capcom) | Apontar a contradição numa prova; diálogos com retratos expressivos | Anime cômico | Clicar no quadro errado e gritar "Objeção!" para o animador |
| [Later Alligator](https://en.wikipedia.org/wiki/Later_Alligator) (Pillow Fight e SmallBü Animation, 2019) | Point-and-click em que minigames liberam informação; finais conforme as insígnias | Cartoon animado à mão, mais de 80 mil quadros | Mapa do estúdio clicável + minigames + finais por pontuação |
| WarioWare (Nintendo) | Microgames de poucos segundos com uma ordem de uma palavra | Cartoon exagerado | Minigames relâmpago: "Ordene!", "Ajuste!", "Estique!" |
| [No Time to Relax](https://www.mobygames.com/game/142755/no-time-to-relax/) e [Walk of Life](https://store.steampowered.com/app/1910150/Walk_of_Life/) (Porcelain Fortress) | Simulador de vida competitivo: carreira, saúde, educação, subir na empresa | Cartunesco, comédia do cotidiano | Barras de energia, café e reputação; carreira de estagiário a animador |
| [Thank Goodness You're Here!](https://en.wikipedia.org/wiki/Thank_Goodness_You%27re_Here!) (Coal Supper, 2024) | Tarefas absurdas para os moradores, com um botão para quase tudo | 2D desenhado à mão, humor britânico | Pedidos absurdos dos colegas de estúdio, com controles simples |
| Trivia Murder Party (Jackbox Games) | Quiz apresentado como game show cômico | Cartoon | Reunião com o cliente em formato de game show |
| Game Dev Tycoon (Greenheart Games, 2012) | Rotina e crescimento de um estúdio de jogos | Simples e limpo | Setores do estúdio e progressão entre expedientes |

**Combinação sugerida:** mapa clicável (Later Alligator) + mesa de inspeção com regras do dia (Papers, Please e Lil' Guardsman) + manual que cresce (Strange Horticulture) + minigames relâmpago (WarioWare) + barras de estagiário (No Time to Relax) + quiz como game show (Trivia Murder Party).

**Visual que dá para fazer sozinho:** traço grosso, cores chapadas e uma paleta de 4 a 6 cores; personagens de cabeça grande, com expressão só nos olhos e na boca; cenários de formas simples, no nível de Night in the Woods e Lil' Guardsman. Later Alligator e Cuphead são lindos, mas têm milhares de quadros desenhados à mão: inspire-se no design, não no volume.

## Ferramentas e como trabalhar com o Claude

A recomendação é **Godot 4 + esta conversa no Claude com a pasta do projeto conectada**. Os arquivos do Godot são texto (scripts .gd e cenas .tscn), então eu consigo criar e editar o jogo direto na sua pasta, e você só aperta F5 no Godot para testar.

| Parte | Ferramenta (gratuita) | Como eu ajudo |
| --- | --- | --- |
| Motor do jogo | Godot 4, versão padrão (não a .NET) | Escrevo e reviso scripts e cenas na pasta conectada e explico cada parte para você aprender |
| Rodar e depurar (opcional) | [Godot MCP](https://github.com/Coding-Solo/godot-mcp) no Claude Desktop | Abro o projeto, rodo o jogo e leio os erros sem você copiar e colar |
| Desenhos e fotos | Figma (tem conector aqui) | Preparo arquivos-base com tamanhos e paleta, organizo e exporto os assets; desenhos e fotos são seus |
| Áudio | Audacity | Passo a passo de redução de ruído, normalização e efeito robótico |
| Música MIDI | MuseScore 4 | Confiro se o .mid toca certo no jogo; a composição é sua |
| Vídeo | CapCut + FFmpeg | Converto o vídeo final para .ogv, o formato que o Godot aceita |
| Gravação dos bastidores | OBS Studio | Configuração inicial de tela, webcam e microfone |
| Relatório e slides | Google Docs, Slides e Drive (conectados) | Monto o relatório e os slides direto na sua conta Google |

**Por que não Unity ou Pygame:** as cenas do Unity são difíceis de editar fora do editor, e o controle direto do Unity pelo Claude funciona no Claude Code rodando no seu PC, não aqui. O Pygame você já conhece, mas não toca vídeo nativamente e montar menus e diálogos dá bem mais trabalho.

**Para começar:**

1. Instalar o Godot 4 (versão estável mais recente, no site oficial).
2. Criar a pasta do projeto, por exemplo `Projetos\EstudioGame`, e conectá-la nesta conversa.
3. Opcional: instalar o Node.js e adicionar o Godot MCP nas configurações de desenvolvedor do Claude Desktop.
4. Fazer juntos o teste técnico: tocar o .mid, tocar o .ogv, trocar de cena e sortear perguntas.

## Plano de 2 dias (28 a 30/11)

A entrega é na segunda, 30/11. A divisão é: **o Claude escreve todo o código do jogo; você produz as mídias, o relatório e os slides**. O projeto fica em `Projetos\Faculdade\QuadroAQuadro\jogo` e já roda com imagens provisórias; cada mídia pronta entra na pasta com o nome da tabela abaixo e aparece no jogo sozinha.

**Sábado, 28/11 (cerca de 7 h)**

- [ ] Instalar o Godot 4 (versão padrão, não a .NET) e o OBS Studio; deixar o OBS gravando a tela durante todo o trabalho
- [ ] Abrir o projeto no Godot e apertar F5 para ver o jogo rodando com imagens provisórias
- [ ] Stop motion: 12 fotos com o celular parado, mexendo um objeto um pouco entre cada foto; filmar 1 ou 2 clipes do processo (1h30)
- [ ] Figma: robô (3 expressões), gerente (2), fundo da mesa, logo, 2 carimbos e 5 ícones; tratar as 12 fotos (recorte 16:9 e ajuste de cor) e exportar (3h)
- [ ] Áudio: gravar as 10 falas e os 4 efeitos; no Audacity, reduzir ruído, normalizar e aplicar o efeito robótico nas falas do robô; tirar prints do antes e depois (1h30)

**Domingo, 29/11 (cerca de 7h30)**

- [ ] MuseScore: melodia de 8 a 16 compassos com no máximo 2 instrumentos; exportar `trilha.mid` (1h)
- [ ] CapCut: vídeo de bastidores de 1 a 1,5 min com os clipes do OBS e do celular; exportar MP4 (o Claude converte para .ogv) (1h)
- [ ] Jogar tudo do início ao fim, revisar as 30 perguntas e mandar os erros para o Claude (1h)
- [ ] Relatório no Google Docs e slides no Google Slides: o Claude monta os rascunhos na sua conta; você coloca os prints e revisa (2h30)
- [ ] Ensaiar a apresentação de 15 min e organizar o Drive: jogo, mídias brutas, mídias editadas, relatório (PDF e Docs) e slides soltos, sem compactar (1h)

**Se o tempo apertar, corte nesta ordem:** gerente com 1 expressão só · 8 fotos em vez de 12 · ícones simples (só um símbolo e o nome) · 6 falas em vez de 10.

### Arquivos que o jogo espera

| Arquivo (dentro de `jogo/assets`) | O que é | Tamanho |
| --- | --- | --- |
| `img/fundo_mesa.png` | A mesa de trabalho vista de frente (fundo do jogo) | 1280 × 720 |
| `img/logo.png` | Título "Quadro a Quadro" | cerca de 900 × 300, fundo transparente |
| `img/gerente_normal.png`, `img/gerente_feliz.png` | A gerente | cerca de 420 × 560, fundo transparente |
| `img/robo_normal.png`, `img/robo_feliz.png`, `img/robo_confuso.png` | O robô Quadrinho, com o rosto numa tela | cerca de 420 × 560, fundo transparente |
| `img/carimbo_aprovado.png`, `img/carimbo_devolvido.png` | Os carimbos | cerca de 360 × 160, fundo transparente |
| `img/icone_stopmotion.png`, `icone_fps.png`, `icone_manual.png`, `icone_tv.png`, `icone_elevador.png` | Os objetos clicáveis da mesa | 220 × 220, fundo transparente |
| `stopmotion/quadro_01.jpg` a `quadro_12.jpg` | Fotos do stop motion já tratadas | 960 × 540 |
| `audio/fala_01.wav` a `fala_10.wav` | Falas do roteiro abaixo (pode ser .ogg) | — |
| `audio/sfx_carimbo.wav`, `sfx_clique.wav`, `sfx_acerto.wav`, `sfx_erro.wav` | Efeitos sonoros gravados por você | — |
| `music/trilha.mid` | Trilha composta no MuseScore | — |
| `video/bastidores.mp4` | Vídeo de bastidores (o Claude converte) | — |

Os originais não editados vão em `QuadroAQuadro\midias_brutas`, e as versões tratadas também em `QuadroAQuadro\midias_editadas`, para o antes e depois do relatório.

### Roteiro das falas

| Arquivo | Quem fala | Fala |
| --- | --- | --- |
| `fala_01` | Gerente | "Bem-vindo ao estúdio! Esta semana é de treinamento: as tarefas estão na sua mesa. No fim, tem uma avaliação. Surpresa!" |
| `fala_02` | Robô | "Olá, estagiário. Eu sou o Quadrinho, assistente do estúdio. Clique em uma tarefa para começar. A ordem é com você." |
| `fala_03` | Robô | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| `fala_04` | Robô | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Ajuste até ficar fluida." |
| `fala_05` | Robô | "Processando... aprovado! Você aprende rápido, para um humano." |
| `fala_06` | Robô | "Erro detectado. Tente de novo. Eu também errei na minha primeira semana. Mentira, eu sou perfeito." |
| `fala_07` | Robô | "O manual fica aqui. Pode consultar quando quiser, eu não conto para a gerente." |
| `fala_08` | Gerente | "Voltei! Hora da avaliação surpresa: dez perguntas. Boa sorte!" |
| `fala_09` | Gerente | "Parabéns, você está contratado!" |
| `fala_10` | Robô | "Parece que a vaga é minha." |

A voz da gerente também é a sua; se quiser, mude o tom no Audacity (Efeito → Alterar tom), o que rende mais um antes e depois.

## Viabilidade: artes, horas e registros

Dá para fazer, mas é apertado: a versão enxuta do jogo leva por volta de **60 a 93 horas** no total, cerca de 20 a 25 h por semana até 29/11. Com menos de 15 h por semana, o mais seguro é fazer o mesmo jogo em HTML: some o tempo de aprender Godot, e eu consigo rodar e testar o jogo sozinho.

**Versão enxuta (corta tempo sem perder nota):**

- 3 minigames em vez de 4: ordenar quadros, ajustar o FPS e consertar a bola (keyframes e princípios juntos).
- As entregas com erro saem do mesmo stop motion e da mesma bola: o código embaralha quadros ou muda o FPS, sem desenhar nada novo.
- A Sala de Projeção vira a TV em cima da mesa, sem cenário próprio.
- Personagens só em retrato na caixa de diálogo, sem animação de andar.

**Lista de artes e mídias**

| Item | Quantidade | Como produzir |
| --- | --- | --- |
| Personagens (você só em primeira pessoa) | 2: a gerente com 3 expressões e o robô com o rosto numa tela | Inkscape |
| Cenários | 3: tela inicial, mesa de trabalho, sala da gerente | Inkscape |
| Interface | Caixa de diálogo, botões, carimbos de aprovado e devolvido, página do manual, painel do elevador, cerca de 10 ícones | Inkscape |
| Objetos dos minigames | Bola, régua de keyframes, contador de FPS | Inkscape |
| Fotos do stop motion | 12 a 24 quadros + fotos de bastidores | Celular com tripé, tratadas no Figma |
| Áudio | 6 a 10 falas narradas + 5 a 8 efeitos (carimbo, clique, acerto, erro) | Gravados no celular, tratados no Audacity |
| Música MIDI | 1 ou 2 loops de cerca de 1 min (mapa e reunião) | MuseScore ou LMMS |
| Vídeo | 1 vídeo de bastidores de 1 a 2 min | Celular e OBS Studio + CapCut |

São cerca de 15 desenhos simples; o resto é foto, gravação e código.

**Horas estimadas (aprendendo Godot do zero)**

| Etapa | Horas |
| --- | --- |
| Aprender Godot e teste técnico | 9 a 15 |
| Roteiro, diálogos e banco do quiz | 4 a 6 |
| Desenhos vetoriais | 9 a 14 |
| Fotos, áudio, MIDI e vídeo | 12 a 17 |
| Programação comigo | 15 a 25 |
| Testes, relatório, slides e ensaio | 11 a 16 |
| **Total** | **60 a 93** |

**Registros para o relatório**

- Desde o primeiro dia, duas pastas: `brutos` (nunca editar) e `editados` (mesmo nome + `_editado`).
- Print de cada etapa: esboço, contorno e cor no Inkscape; forma de onda antes e depois no Audacity; partitura no MuseScore; linha do tempo no Shotcut; cenas no Godot.
- Grave com o celular enquanto produz (montando o stop motion, desenhando, gravando a voz): esse material vira o próprio vídeo de bastidores.
- Anote os equipamentos: modelo do celular, microfone, tripé, computador.
- Preencha o diário abaixo a cada sessão: ele vira a parte de "problemas encontrados" do relatório.

| Data | O que fiz | Ferramenta | Problema e solução |
| --- | --- | --- | --- |
|  |  |  |  |

**IA: o que pode e o que não pode**

| Pode usar (revisando e declarando no relatório) | Não pode (precisa ser feito por você) |
| --- | --- |
| Código do jogo, desde que você entenda e saiba explicar | Desenhos, cenários e personagens |
| Rascunho das perguntas do quiz e dos textos explicativos, conferidos por você | Fotos e quadros do stop motion |
| Revisão de texto do relatório e dos diálogos | Narração e efeitos sonoros |
| Referências, paleta de cores e moodboard | Composição da música MIDI |
| Planejamento, tutoriais e correção de erros | Vídeo e animações |

Confirme com o professor a regra sobre IA e diga no relatório onde usou: ser transparente evita problema na avaliação.

## Próximos passos

1. Decidido: Quadro a Quadro, demo de treinamento sobre animação num estúdio de jogos, em Godot 4 (plano B: HTML com o mesmo escopo).
2. Confirmar com o professor que o trabalho pode ser individual e qual tema ficou com você.
3. Preencher a proposta .docx com a ideia escolhida: nome e matrícula (Gustavo Teixeira Bione, 01250733), ordem dos temas (1º Animação, 2º Vídeo digital, 3º Áudio digital, 4º Música e voz sintetizadas), resumo e ferramentas.
4. Detalhar o projeto: mapa de navegação, banco de perguntas do quiz, cronograma, roteiro do relatório e da apresentação.

**Prazo:** prova em Dec 7, 2026; a entrega e a apresentação vão até a aula anterior, talvez já a partir de Dec 1, 2026 (confirmar com o professor).
