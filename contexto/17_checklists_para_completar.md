# 17 · O que falta para completar o Quadro a Quadro

Escrito em 30/11/2026, dia da entrega. Situação: o jogo Godot está pronto e testado. **Atualização 30/11, madrugada:** as 72 fotos do stop motion chegaram e já estão no jogo. Combinado: áudio hoje, logo amanhã, vídeo em time-lapse (o Gustavo manda). Antes disso, não existia nenhuma mídia real (`midias_brutas/` está vazia). Tudo o que aparece hoje é provisório feito em código. As 6 mídias são o que falta para a nota.

Equipe: **Gustavo Teixeira Bione** (matrícula 01250733) e **Gabriela Caetano Correa** (matrícula 01701267); ela saiu em 30/11 e voltou em 02/12. O amigo pixel artist é de fora do grupo.

---

## 0. Estado em 03/12, madrugada (leia isto primeiro; apresentação em 03/12)

- [x] O professor já sabe que a Gabriela está no grupo.
- [x] 21 das 28 falas da Gabriela tocam (resultados de stop motion e FPS ligados). Teste: `falas=21 de 21`. Não usadas: `sequencia_perfeita` e `24fps_mais_suave` (mandam "revisar as entregas", fora do fluxo), `quadro_fora_de_ordem` (diz "N"), `assista_e_carimbe` (não há DEVOLVIDO), `gerente_quer_falar` ("a gerente"), `tarefas_concluidas` e `certo_6fps_travado`.
- [x] Tela inicial com o escritório completo escurecido 30%; post-its do quadro rolam (param antes do fim da divisória); barra de meta sempre no mesmo lugar (coluna da direita); "Concluir tarefa" aparece no lugar do botão de confirmar; fonte mínima 16 no computador; barra de rolagem grossa no Manual.
- [x] Teste de erros (`--teste-erros`, 94 cenários) e `.exe` reexportado (03/12, 04:39), os dois testes passam dentro do `.exe`. Relatório, slides e `.exe` gerados em `entrega/` e na pasta da área de trabalho. Teste: `logo=texto musica=sem trilha`.
- [x] **Música MIDI**: o Gustavo confirmou (03/12) que a Gabriela compôs a música do AnimaLab. `midias_brutas/musica/musica_animalab.mid` → `jogo_godot/assets/music/trilha.mid` (2 trilhas, 120 BPM, 8 s em loop). Relatório e slides dizem "composta pela Gabriela"; o programa em que ela compôs está como `______`.
- [x] **Logo SVG** pronto (03/12, noite): `midias_brutas/figma/logo.svg` (desenhado pelo Gustavo à caneta no Figma) e `logo_exportado.png`; no jogo em `jogo_godot/assets/img/logo.svg`, nos slides (capa e slide 8) e no relatório. As 6 mídias estão completas. Base pronta no Figma (03/12): https://www.figma.com/design/EZybaUGJ58jYF54T6ECBYI (prancheta `logo` 860 × 270 vazia, 18 estilos de cor, prévia na tela inicial e guia). O desenho é do Gustavo.
- A MIDI da Gabriela: ela escolheu as notas e a IA só transcreveu para código (resposta dela, 03/12). Fica no jogo; se der tempo, o Gustavo faz uma nova no Signal.
- [ ] Relatório com 4 lacunas `______` (`gerar_relatorio.py`): programa em que a Gabriela desenhou e com que gravou as falas.
- [ ] **Voz do gerente** (Gustavo grava): roteiro e nomes em `21_falas_do_gerente.md`; o jogo e o script já aceitam `gerente_*.m4a`.
- [ ] Drive (conferido 03/12): as 71 fotos originais estão lá (a 72ª local, `72_IMG_1089.HEIC`, é cópia idêntica da `IMG_1088`, repetida para fechar 3 s a 24 qps; não precisa subir). Faltam a pasta `Voz/Gerente` (vazia), o logo SVG e os prints do processo; o arquivo `.aseprite` do cenário e dos personagens ajuda como bruto; ainda não há `midias_editadas`, relatório (PDF e DOCX) nem slides lá.

## 0a. Estado em 02/12

- [x] Gabriela voltou: 28 falas do Quadrinho (14 tocam no jogo) e pixel art do Quadrinho (4 expressões) e do gerente, que agora é homem (Henrique Reynaud). Teste: `robo=real gerente=real efeitos=5 de 5 falas=14 de 14`.
- [x] Desenhos provisórios feitos em código (robô e gerente em SVG, ícone de carimbo) apagados.
- [x] **Logo vetorial (SVG do Figma)**: entregue em 03/12.
- [x] **Música MIDI** (feito em 03/12, ver seção 0): o `.mid` do AnimaLab da Gabriela toca no jogo (testado), mas só entra se ela confirmar que compôs; senão, fazer no BandLab (`19_guia_trilha_bandlab.md`).
- [ ] Gabriela regravar 4 falas que dizem "a gerente": `fala_contratado`, `fala_avaliacao`, `fala_manual` e `fala_gerente_quer_falar` (esta última não é usada).
- [ ] Relatório: com que programa a Gabriela desenhou e com que microfone/programa gravou as falas (hoje `______`).

## 0b. Estado em 30/11, madrugada (histórico)

### Feito

- [x] Jogo Godot completo e testado (`ferramentas/testar_godot.ps1` = PASSOU, também dentro do `.exe`):
  - escritório em pixel art com elevador, quadro e computador clicáveis;
  - 8 tipos de tarefa, mais Projetor, Bastidores e Manual com exemplos;
  - tutorial do Quadrinho e "Você sabia?";
  - quiz de 10 entre 30, com todas as perguntas ensinadas no jogo;
  - ranking e 3 finais, save automático, botão Parar, fontes, tecla P.
- [x] Imagem matricial: 72 fotos do stop motion e o cenário em pixel art (feito pelo Gustavo).
- [x] Animação: stop motion de 72 quadros, quadros-chave/interpolação, camadas, FPS.
- [x] Vídeo: gravação da tela desenhando o cenário, time-lapse 150× de 87 s.
- [x] Equipe nos créditos, turma 6NA, celular (iPhone 11 Pro Max), professor avisado.
- [x] GitHub privado + README de instalação.

### Falta: mídias obrigatórias

- [ ] **Guia: `20_guia_personagens_e_logo.md`** (paleta `arte/paleta_personagens.gpl`).
- [ ] **Imagem vetorial (sem isto falta 1 das 6 mídias):** `logo.svg` (Figma, 860 × 270) e `robo.svg` (Quadrinho, 280 × 380) → `midias_brutas/figma/`.
- [x] **Áudio digitalizado (30/11):** 5 efeitos gravados pelo Gustavo em `midias_brutas/audio/` (`01_Carimbo`, `02_Clique Caneta`, `03_Plin Copo`, `04_Bzzz`, `05_Typing`, WAV 44,1 kHz mono). Sem falas: a digitação toca enquanto o texto aparece. Tratados e no jogo (teste: `efeitos=5 de 5`). Falta dizer **com que aparelho/programa gravou** (relatório: `______`).
- [ ] **Música MIDI:** no BandLab, seguindo `19_guia_trilha_bandlab.md` (16 compassos, 100 BPM, Dó maior, sem loops nem SongStarter). Um .mid por trilha + MP3 da mixagem → `midias_brutas/musica/`; o Claude junta os .mid.
- [ ] Prints do processo → `midias_brutas/prints/` (Figma, Signal, Aseprite, foto do celular montado para o stop motion).

### Falta: informações

- [x] Gabriela voltou ao grupo (02/12): créditos, relatório e slides com os dois.
- [ ] Programa usado para gravar a tela, e confirmar se o cenário foi feito no Aseprite (relatório).

### Falta: arte (o jogo funciona sem, mas aparece "provisório")

- [ ] Gerente Helena em pixel art (Aseprite), 96 × 128, 5 expressões: `gerente_normal`, `_satisfeita`, `_seria`, `_preocupada`, `_sorrindo` → `midias_brutas/pixel/gerente/`. Hoje é um desenho provisório em código.
- [ ] Quadrinho: vem do `robo.svg` acima.
- [ ] (opcional) Arte da tela inicial atrás do logo.

### Falta: HUD no Figma (vetor; reforça a mídia vetorial e substitui o desenho em código)

Exportar em SVG para `midias_brutas/figma/hud/`; depois o Claude troca o que está em código.

| Prioridade | Componente | Onde aparece |
| --- | --- | --- |
| A | Logo "Quadro a Quadro" | Tela inicial (obrigatório) |
| A | Carimbo APROVADO (400 × 140) | Todas as revisões |
| A | Selos "100%" e "CORRIGIDO!" (160 × 56) | Fim das tarefas |
| A | Botão: normal, hover, pressionado e desativado (h 56) | Todas as telas |
| A | Barra de título dos programas (laranja, com ◀ e ícone) | Computador |
| A | Painel do Quadrinho (ícone, texto, botão Manual) | Computador |
| B | Ícones dos 9 programas: QuadroShop, VelociPlayer, Calculadora de Quadros 98, CelFolha, Interpola, Pedidos.exe, Manual, Bastidores, Projetor (80 × 80) | Área de trabalho |
| B | Barra de lote (bolinhas: pendente, atual, certo, errado) e barra de meta de 70% | Tarefas, quiz, fim do dia |
| B | Cartão de tarefa (post-it) com as 6 cores dos programas | Quadro de perto |
| B | Etiqueta de objeto, recado da gerente e caixa de diálogo | Escritório e diálogos |
| C | Botões de resposta do quiz (normal, certo, errado), ranking, tela de resultado, aviso "Recomeçar do zero?" | Avaliação e menus |

### Falta: entrega (dia 30/11)

1. Com as mídias em `midias_brutas/`: `python ferramentas/processar_midias.py .` → `python ferramentas/copiar_midias_godot.py` → `testar_godot.ps1` (PASSOU, linha MIDIAS sem "provisorio").
2. Exportar o `.exe` e **testar em outro PC**.
3. Gerar o relatório (.docx e .pdf) e os slides (.pptx): skill `gerar-entrega`. Revisar os `______`.
4. Drive, tudo solto, sem compactar:
   - `midias_brutas` (72 HEIC, áudios, figma, MIDI, prints) e as 3 gravações do cenário;
   - `midias_editadas`, incluindo os vídeos do stop motion e o time-lapse;
   - pasta do jogo e o `.exe`;
   - relatório PDF + DOCX e slides PPTX.
5. Ensaiar com as notas dos slides (15 min); pedir HDMI e caixa de som; conferir a leitura dos textos do computador no projetor (o programa aparece em 83,5% dentro da moldura).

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
4. **File → Save** (salva o .mid; o Export só faz WAV/MP3) → salve como `midias_brutas/trilha.mid`. Tire um print da tela com as notas para o relatório.

O que saber:
- O arquivo tem de ser **.mid**. MP3 ou WAV não vale como MIDI.
- No Signal você ouve os instrumentos de verdade. No jogo, o Godot não toca MIDI, então o nosso sintetizador transforma cada nota em som simples, conforme a família do instrumento:
  - piano, órgão, guitarra e flauta viram onda quadrada;
  - baixo, metais e sintetizadores viram triangular;
  - cordas viram dente de serra;
  - o canal 10 vira percussão de ruído.
- Escolher instrumentos diferentes no Signal muda o timbre no jogo. A música toca em loop e é cortada em 90 s.
- Alternativas: Online Sequencer (onlinesequencer.net, exporta .mid) e MuseScore 4 (programa instalado, em partitura).


- [ ] Melodia de 8 a 16 compassos, 1 ou 2 instrumentos, no Signal (signalmidi.app) → File → Save (o .mid; Export só faz WAV/MP3) → `midias_brutas/trilha.mid`
- [ ] Print da tela com as notas → `midias_brutas/prints/`

### Vídeo (~30 min)

- [x] Vídeo completo do cenário juntado (30/11): 3 gravações (20:51, 22:20 e 01:10), 1920 × 1080 a 60 fps, **3 h 38 min, 9,9 GB, sem som** → `C:\Users\gusta\Downloads\VideosPixelArtCenario\cenario_pixel_art_completo_sem_som.mp4` (vai só para o Drive). Juntado com FFmpeg sem recodificar (`-f concat -c copy -an`).
- [x] Time-lapse **150×** (escolha do Gustavo): 87,5 s, 1280 × 720 a 30 qps, sem som, 6,7 MB → `midias_editadas/video/cenario_timelapse_150x.mp4`; no jogo, programa Bastidores (`bastidores.ogv`). Feito por `ferramentas/fazer_timelapse.py`, que também gera o antes/depois do relatório.
- [ ] Dizer com que programa gravou a tela (relatório: `______`) e confirmar se desenhou no Aseprite.
- [ ] (antigo) Vídeo: o Gustavo tem a gravação dele fazendo o cenário (grande). Colocar as partes em `midias_brutas/video/`; o Claude junta, tira o som e acelera 50× com o FFmpeg. O bruto vai só para o Drive (não cabe no GitHub).
- [ ] (alternativa) Time-lapse **gravado por você** (combinado em 30/11): por exemplo, você montando e fotografando o stop motion ou desenhando o logo no Figma → `midias_brutas/video/`. No iPhone: Câmera → Time-lapse. O script corta em até 90 s e converte; o time-lapse original fica em `midias_brutas` como "não editado".
- O vídeo aparece no programa **Bastidores**, dentro do computador do jogo.

### Informações que faltam (para o relatório)

- [x] Turma: 6NA
- [x] Modelo do celular: iPhone 11 Pro Max (lido do EXIF das fotos; confirme)

### Fechamento

- [ ] `python ferramentas/processar_midias.py .`
- [ ] `python ferramentas/copiar_midias_godot.py` (converte o vídeo para `.ogv`)
- [ ] `powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1` precisa dar **PASSOU** e a linha MIDIAS sem "provisorio"
- [ ] Reexportar `entrega/QuadroAQuadro.exe` (pedir ao Claude Code) e **testar o .exe em outro PC**
- [ ] Gerar relatório (.docx + .pdf) e slides (.pptx): skill `gerar-entrega`
- [ ] Organizar o Drive, tudo solto, sem compactar: `midias_brutas`, `midias_editadas`, pasta do jogo + `.exe`, relatório PDF e DOCX, slides PPTX
- [ ] Ensaiar com as notas dos slides (15 min). Pedir HDMI e caixa de som antes, se for preciso.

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
| Proposta enviada | ✅ Feito | `02_proposta_enviada.md` (só com o Gustavo; avisar o professor de que a Gabriela está no grupo) |
| Software educacional sobre Animação | ✅ Feito | Jogo Godot, `entrega/QuadroAQuadro.exe` |
| Navegação não-linear | ✅ Feito | Escritório → kanban/computador em qualquer ordem, sair no meio, manual sempre aberto |
| Feito com programação | ✅ Feito | Godot 4.7 + GDScript |
| Quiz ≥ 5 de ≥ 15, sorteio novo, % no fim | ✅ Feito | 10 de 30, percentual e ranking |
| Tudo do quiz ensinado no jogo | ✅ Feito | `QUIZ_FONTES` + teste automático |
| Imagem matricial (sua) | ✅ Feito | 72 fotos do stop motion (30/11) |
| Imagem vetorial (sua) | ❌ Falta | `logo.svg` (obrigatório) + `robo.svg` |
| Áudio digitalizado (seu) | ✅ Feito | 5 efeitos (carimbo, caneta, copo, bzzz, digitação), 30/11 |
| Música MIDI (sua) | ❌ Falta | `trilha.mid` (o jogo já toca .mid; testado com arquivo de teste) |
| Vídeo (seu) | ✅ Feito | Gravação da tela desenhando o cenário (3 h 38 min), time-lapse 150× de 87 s |
| Animação | ⚠️ Parcial | Código pronto (interpolação, quadros-chave, camadas, bola de FPS); o stop motion real depende das fotos |
| Material editado e não editado | ❌ Falta | Gerados pelo script depois das mídias |
| Antes e depois | ❌ Falta | Gerado pelo script (`relatorio_imagens/`) |
| Relatório PDF + texto | ⚠️ Gerador pronto | Gerar depois das mídias; turma e celular já em cfg.json |
| Slides PowerPoint | ⚠️ Gerador pronto | Gerar depois das mídias (capturas reais) |
| Apresentação 15 min | ⚠️ Notas prontas | Gustavo ensaiar; testar o `.exe` no PC da sala; pedir HDMI e som |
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
