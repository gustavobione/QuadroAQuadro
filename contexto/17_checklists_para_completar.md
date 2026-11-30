# 17 · O que falta para completar o Quadro a Quadro

Escrito em 30/11/2026, dia da entrega. Situação: o jogo Godot está pronto e testado. **Atualização 30/11, madrugada:** as 72 fotos do stop motion chegaram e já estão no jogo. Combinado: áudio hoje, logo amanhã, vídeo em time-lapse (o Gustavo manda). Antes disso, não existia nenhuma mídia real (`midias_brutas/` está vazia). Tudo o que aparece hoje é provisório feito em código. As 6 mídias são o que falta para a nota.

Equipe: **Gustavo Teixeira Bione** (matrícula 01250733) e **Gabriela Pacheco** (matrícula ______). O amigo pixel artist é de fora do grupo.

---

## 1. Pode e não pode

### Pode

- Usar **referências** (fotos, Pinterest, jogos) para entender forma, pose, proporção e cor.
- **Fotografar você mesmo** (ou um objeto seu) e desenhar por cima da **sua** foto, no Figma ou no Aseprite. A foto e o desenho são seus.
- Montar o robô e o logo com **formas geométricas** no Figma (retângulos, círculos). Não precisa saber desenhar à mão.
- Usar fontes gratuitas no logo, desde que você monte o logo (e exporte com *Outline text*).
- Gravar a voz normal: o script aplica o efeito de robô.
- Fazer sons com objetos da casa (bater na mesa, caneta, palmas, "bzzz" com a boca).
- Compor a música no Signal, do zero, nota por nota.
- Usar o Claude para **código**, para tratar as suas mídias (o script) e para escrever o texto do relatório com fatos que você confirmar.
- Usar a pixel art do amigo **no jogo que continua depois da nota**. Se entrar na entrega: nome dele nos créditos ("Pixel art: …") e uma linha no relatório dizendo que é arte de apoio de terceiro e **não** é uma das 6 mídias.

### Não pode

- Gerar qualquer mídia com IA: imagem, vetor, voz, som, música ou vídeo. Isso inclui gerar imagem no Figma, Canva ou outro programa com "IA".
- Copiar ou decalcar (traçar por cima) arte, personagem, foto ou logo **de outra pessoa**. Também não vale usar "image trace" automático em imagem da internet.
- Baixar sons, músicas, fotos ou vídeos prontos (bancos gratuitos também não contam como seus).
- Usar MIDI de outra pessoa, ou importar uma música famosa e só exportar.
- Apresentar a arte do amigo, ou o vídeo gravado por ele, como se fosse sua mídia.
- Editar ou apagar os originais em `midias_brutas/`: eles são o "material não editado" da entrega.
- Pôr o Claude como autor. Nos documentos ele aparece só como "apoio na programação".

### Respostas diretas

- **"Preciso realmente desenhar?"** Precisa ser feito por você, mas não precisa ser desenho à mão livre. Robô e logo com formas geométricas no Figma bastam, e você pode usar referências ao lado da prancheta. Só não pode copiar o desenho de alguém.
- **"Posso usar referência e fazer no Figma e no Aseprite?"** Sim. Referência para olhar é permitida. Decalcar só a sua própria foto. Para a nota, o item vetorial tem de ser **SVG do Figma**. Pixel art do Aseprite é imagem matricial e não substitui o vetor.
- **"Pedi para meu amigo gravar ele fazendo."** Ótimo como registro do processo dele e para o jogo depois da nota, mas **não serve como o vídeo do trabalho**: o vídeo tem de ser gravado por você. Grave 30 a 60 s de você montando e fotografando o stop motion, ou desenhando no Figma. Isso é a melhor prova de autoria.
- **"Como a imagem do Aseprite vira a do jogo?"** O jogo não "converte" nada:
  1. O amigo exporta um PNG a 100% com fundo transparente, seguindo o guia (`12_guia_do_artista_pixel.md`, "Formato de entrega").
  2. O Claude Code liga cada PNG no jogo, com a ampliação ×4 sem suavização.
  3. O desenho provisório em código sai do lugar.

  Hoje o jogo já procura sozinho a gerente (`assets/img/gerente_normal.png` etc.). O cenário do escritório e os objetos precisam de uma pequena mudança de código quando chegarem.

---

## 2. Checklist do Gustavo (para a entrega de hoje)

Copie tudo **sem editar** para `midias_brutas/`. Comece os nomes com número (`01_`, `02_`) para garantir a ordem.

### Imagem matricial + animação: stop motion (~40 min)

- [ ] Objeto simples sobre fundo liso, celular deitado e **parado** (apoiado em livros), mesma luz o tempo todo
- [x] **72 fotos** do stop motion de dados (30/11, iPhone 11 Pro Max) → `midias_brutas/fotos/01_IMG_1018.HEIC` … `72_IMG_1089.HEIC`, tratadas e já no jogo
- [ ] Uma foto do celular montado, para o relatório → `midias_brutas/prints/`

As fotos alimentam o Projetor (animação inteira a 24, 12 ou 8 qps), o QuadroShop (montar e corrigir), o flipbook da tela inicial e o exemplo do manual. A "foto com câmera mexida" do minigame é gerada pelo jogo a partir de uma das suas fotos; não precisa fotografar à parte.

### Imagem vetorial: Figma (~1h30)

- [ ] **Logo "Quadro a Quadro"** (prancheta 860 × 270) → `midias_brutas/figma/logo.svg`: **obrigatório**
- [ ] **Quadrinho** (prancheta 280 × 380, fundo transparente) → `midias_brutas/figma/robo.svg`. Aparece no painel do Quadrinho dentro do computador e nos diálogos.
- [ ] Prints do Figma em andamento → `midias_brutas/prints/`
- [ ] Ao exportar: Export → SVG com **Outline text** ligado

### Áudio digitalizado: 6 falas + 4 efeitos (~30 min)

Lugar silencioso, celular a um palmo da boca, 1 s de silêncio antes e depois, voz normal. Leia **exatamente** estes textos, porque as falas 1 e 6 mudaram:

| Arquivo | Texto |
| --- | --- |
| `audio/01_fala_abertura` | "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." |
| `audio/02_fala_stopmotion` | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| `audio/03_fala_fps` | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| `audio/04_fala_acerto` | "Processando... aprovado! Você aprende rápido, para um humano." |
| `audio/05_fala_erro` | "Erro detectado. Tente de novo." |
| `audio/06_fala_avaliacao` | "Dia de avaliação! A gerente preparou as perguntas. Boa sorte." |
| `audio/07_carimbo` | bater a mão fechada na mesa |
| `audio/08_clique` | clique de caneta |
| `audio/09_acerto` | duas palmas, ou um "plim" |
| `audio/10_erro` | um "bzzz" com a boca |

São só esses 10 sons: o jogo não usa outros. A gerente fala só por texto.

### Música MIDI (~45 min)

**Onde fazer:** no **Signal** (https://signalmidi.app, grátis, no navegador, sem instalar). Passo a passo:

1. Abra o Signal. Cada **trilha** é um instrumento: clique no nome da trilha e escolha o instrumento na lista (piano, baixo, cordas, flauta…). Para bateria, crie uma trilha no **canal 10**.
2. Desenhe as notas no *piano roll* com o lápis: 8 a 16 compassos, 1 a 3 trilhas (por exemplo, melodia, baixo e bateria). Toque com espaço para ouvir.
3. Uma ideia fácil: 4 acordes repetidos no baixo, uma melodia curta por cima e um bumbo nos tempos 1 e 3.
4. **File → Export MIDI** → salve como `midias_brutas/trilha.mid`. Tire um print da tela com as notas para o relatório.

O que saber:
- O arquivo tem de ser **.mid**. MP3 ou WAV não vale como MIDI.
- No Signal você ouve os instrumentos de verdade. No jogo, o Godot não toca MIDI, então o nosso sintetizador transforma cada nota em som simples, conforme a família do instrumento:
  - piano, órgão, guitarra e flauta viram onda quadrada;
  - baixo, metais e sintetizadores viram triangular;
  - cordas viram dente de serra;
  - o canal 10 vira percussão de ruído.
- Escolher instrumentos diferentes no Signal muda o timbre no jogo. A música toca em loop e é cortada em 90 s.
- Alternativas: Online Sequencer (onlinesequencer.net, exporta .mid) e MuseScore 4 (programa instalado, em partitura).


- [ ] Melodia de 8 a 16 compassos, 1 ou 2 instrumentos, no Signal (signalmidi.app) → File → Export MIDI → `midias_brutas/trilha.mid`
- [ ] Print da tela com as notas → `midias_brutas/prints/`

### Vídeo (~30 min)

- [ ] Vídeo: o Gustavo tem a gravação dele fazendo o cenário (grande). Colocar as partes em `midias_brutas/video/`; o Claude junta, tira o som e acelera 50× com o FFmpeg. O bruto vai só para o Drive (não cabe no GitHub).
- [ ] (alternativa) Time-lapse **gravado por você** (combinado em 30/11): por exemplo, você montando e fotografando o stop motion ou desenhando o logo no Figma → `midias_brutas/video/`. No iPhone: Câmera → Time-lapse. O script corta em até 90 s e converte; o time-lapse original fica em `midias_brutas` como "não editado".
- O vídeo aparece no programa **Bastidores**, dentro do computador do jogo.

### Informações que faltam (para o relatório)

- [x] Turma: 6NA
- [x] Modelo do celular: iPhone 11 Pro Max (lido do EXIF das fotos; confirme)
- [ ] Matrícula da Gabriela
- [x] Professor avisado de que a Gabriela está no grupo

### Fechamento

- [ ] `python ferramentas/processar_midias.py .`
- [ ] `python ferramentas/copiar_midias_godot.py` (converte o vídeo para `.ogv`)
- [ ] `powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1` precisa dar **PASSOU** e a linha MIDIAS sem "provisorio"
- [ ] Reexportar `entrega/QuadroAQuadro.exe` (pedir ao Claude Code) e **testar o .exe em outro PC**
- [ ] Gerar relatório (.docx + .pdf) e slides (.pptx): skill `gerar-entrega`
- [ ] Organizar o Drive, tudo solto, sem compactar: `midias_brutas`, `midias_editadas`, pasta do jogo + `.exe`, relatório PDF e DOCX, slides PPTX
- [ ] Gabriela ensaiar com as notas dos slides (15 min). Pedir HDMI e caixa de som antes, se for preciso.

### Kit de HUD no Figma (opcional, não dá nota extra obrigatória)

A interface do jogo já existe em código. Desenhar no Figma serve como reforço do material vetorial e para o jogo completo. Exportar cada estado em `midias_brutas/figma/hud/`.

| Prioridade | Componentes |
| --- | --- |
| A (se sobrar 1 h) | Carimbo APROVADO 400 × 140 (o jogo já carrega `carimbo_aprovado`, se existir) · selos "100%" e "CORRIGIDO!" 160 × 56 · botão (normal, hover, pressionado, desativado) |
| B | Barra de título dos programas (laranja, com ◀) · painel do Quadrinho · barra de lote · meta de qualidade · cartão do kanban · botão do elevador (redondo) com placa do andar |
| C | Ícones dos 8 programas (QuadroShop, VelociPlayer, Calculadora de Quadros 98, CelFolha, Interpola, Pedidos.exe, Manual, Bastidores) · botões de resposta do quiz · tela de resultado |

Regras: grade de 4 px, paleta de 18 cores (`arte/paleta_quadro_a_quadro.txt`), contorno de 4 px `#141a26`, cantos de 8 ou 16, sombra dura sem desfoque, sem degradê.

---

## 3. Checklist do amigo (pixel art, depois da nota)

> **30/11:** o cenário do jogo (escritório, elevador, quadro, monitor, painel) foi **todo feito pelo Gustavo** e já está no jogo. O amigo não fez nada desta lista até agora.


Não conta como mídia. Recomendado entrar só na versão que continua depois da nota. O guia `12_guia_do_artista_pixel.md` ficou **desatualizado** em algumas partes (mesa de revisão, TV, porta do elevador e manual como objetos da mesa não existem mais). Vale esta lista:

**Prioridade 1**

- [ ] Importar a paleta `arte/paleta_quadro_a_quadro.gpl` no Aseprite
- [ ] **Cenário do escritório** (320 × 180, em camadas), seguindo a referência que o Gustavo mandou:
  - parede com o quadro branco do kanban no meio;
  - computador à direita;
  - escrivaninha embaixo, com teclado, mouse e post-its;
  - espaço livre à esquerda para a gerente e embaixo à direita para a seta "Finalizar o dia".
- [ ] Quadro kanban e computador como **objetos separados**, em 2 quadros cada (normal e destaque com contorno laranja). São os únicos clicáveis.
- [ ] **Gerente Helena**:
  - sprite em pé 48 × 72, parada com a prancheta (4 quadros, 8 fps);
  - **5 retratos** 64 × 64 (normal, satisfeita, séria, preocupada, sorrindo).

**Prioridade 2**

- [ ] Cartões do kanban em branco, nas 6 cores dos programas
- [ ] Painel do elevador: chapa metálica com 4 botões redondos sem texto (o texto é do jogo)
- [ ] Decoração do escritório: caneca com vapor (3 quadros), calendário, luminária

**Prioridade 3** (materiais dos minigames, opcionais)

- [ ] CelFolha: cenário simples (céu, chão, árvore, casa) e personagem em 4 poses de caminhada, 130 × 75
- [ ] Bola quicando com comprimir e esticar (12 quadros, 16 × 16), para o VelociPlayer

**Não fazer agora:** mãos com carimbo, mesa de revisão, TV, moldura do manual. Saíram do jogo atual.

**Como entregar:** `.aseprite` + PNG a 100%, fundo transparente, nomes `item_animacao_LxA_Nq.png`, numa pasta compartilhada com o Gustavo. O vídeo dele desenhando fica como registro do processo dele (não é o vídeo do trabalho).

---

## 4. Requisitos do enunciado × o que já está feito

| Requisito | Situação | Onde / o que falta |
| --- | --- | --- |
| Proposta enviada | ✅ Feito | `02_proposta_enviada.md` (só com o Gustavo; avisar sobre a Gabriela) |
| Software educacional sobre Animação | ✅ Feito | Jogo Godot, `entrega/QuadroAQuadro.exe` |
| Navegação não-linear | ✅ Feito | Escritório → kanban/computador em qualquer ordem, sair no meio, manual sempre aberto |
| Feito com programação | ✅ Feito | Godot 4.7 + GDScript |
| Quiz ≥ 5 de ≥ 15, sorteio novo, % no fim | ✅ Feito | 10 de 30, percentual e ranking |
| Tudo do quiz ensinado no jogo | ✅ Feito | `QUIZ_FONTES` + teste automático |
| Imagem matricial (sua) | ✅ Feito | 72 fotos do stop motion (30/11) |
| Imagem vetorial (sua) | ❌ Falta | `logo.svg` (obrigatório) + `robo.svg` |
| Áudio digitalizado (seu) | ❌ Falta | 6 falas + 4 efeitos |
| Música MIDI (sua) | ❌ Falta | `trilha.mid` (o jogo já toca .mid; testado com arquivo de teste) |
| Vídeo (seu) | ❌ Falta | 30–60 s gravados por você |
| Animação | ⚠️ Parcial | Código pronto (interpolação, quadros-chave, camadas, bola de FPS); o stop motion real depende das fotos |
| Material editado e não editado | ❌ Falta | Gerados pelo script depois das mídias |
| Antes e depois | ❌ Falta | Gerado pelo script (`relatorio_imagens/`) |
| Relatório PDF + texto | ⚠️ Gerador pronto | Gerar depois das mídias; preencher turma, celular e matrícula da Gabriela |
| Slides PowerPoint | ⚠️ Gerador pronto | Gerar depois das mídias (capturas reais) |
| Apresentação 15 min | ⚠️ Notas prontas | Gabriela ensaiar; testar o `.exe` no PC da sala; pedir HDMI e som |
| Equipe nos créditos | ✅ Feito | Jogo (Godot e HTML), capa do relatório e slides |

---

## 5. Conteúdo de animação que ficou fora

**Está no manual de teoria, mas não tem minigame nem pergunta** (fica como leitura):

- Aplicações da animação: TV, cinema, software educativo, jogos, engenharia (p. 7)
- Hierarquia de movimentos no 3D (cintura, torso, braço…) e as etapas de modelagem e elaboração em detalhe (p. 6)
- Ferramentas de autoria, câmeras digitais e distribuição digital (p. 5)
- Animação na película e com areia aparecem só como pedidos de cliente, sem prática

**Não está no jogo** (é animação, mas está fora dos slides da disciplina; só entra se o Gustavo pedir e o professor aceitar):

- Os 12 princípios da animação (comprimir e esticar, antecipação, timing, *ease in/out*…). O Interpola mostra *ease* como "curva suave", sem o nome.
- Ciclo de caminhada, *onion skin* (aparece como "fantasmas" no Interpola, sem o nome), *lip sync*
- Rig e esqueleto (*bones*) na animação 2D, *sprite sheets*
- Pré-cinema: flipbook, zootrópio, taumatrópio, persistência da visão
- Outras taxas: 25 (PAL) e 30 (NTSC) quadros por segundo
- GIF, *motion graphics*, sistemas de partículas, compressão de vídeo

Para os 7 dias do jogo completo, estes são os candidatos a novos minigames, sempre com uma pergunta nova no quiz e o mesmo cuidado de cobertura (`QUIZ_FONTES`).
