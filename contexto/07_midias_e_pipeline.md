# 07 · Mídias: como captar e como o script trata

O Gustavo **só capta** (fotos, áudio, vídeo, desenhos, música) e copia os originais para `midias_brutas/`. O tratamento (o "editado" do enunciado) e as comparações de antes e depois são feitos pelo script `ferramentas/processar_midias.py`, que também liga as mídias no jogo.

## Estrutura esperada

```
QuadroAQuadro/
  midias_brutas/            ← originais SEM edição (vão para o Drive como "não editado")
    fotos/                  72 fotos do stop motion (HEIC do iPhone, nomes 01_ a 72_)
    audio/                  6 falas + 4 efeitos (10 arquivos)
    video/                  1 vídeo de bastidores
    figma/                  robo.svg e logo.svg (PNG aceito, SVG preferido)
    prints/                 prints do processo (entram no relatório, seção 8)
    trilha.mid              a música (pode ficar em qualquer subpasta)
  midias_editadas/          ← gerado pelo script ("editado")
  relatorio_imagens/        ← gerado pelo script (antes e depois + detalhes_midias.json)
  jogo/assets/…             ← gerado pelo script (o que o jogo usa)
  jogo/js/manifesto.js      ← gerado pelo script
  jogo/js/trilha_midi.js    ← gerado pelo script (MIDI em base64)
```

## Ordem dos arquivos (importante)

O script decide qual foto é o quadro 1 e qual áudio é a fala 1 pela ordem:

- Se **todos** os nomes da pasta começam com número (`01_…`, `02_…`), vale a **ordem do nome**. É o jeito recomendado.
- Senão, vale a **data de modificação** (ordem em que foram gravados). Cuidado: baixar do WhatsApp ou do Drive pode mudar essa data.

Nomes sugeridos:

| Pasta | Nomes |
| --- | --- |
| fotos | `01.jpg` … `12.jpg` (na ordem do movimento) |
| audio | `01_fala_abertura.m4a`, `02_fala_stopmotion`, `03_fala_fps`, `04_fala_acerto`, `05_fala_erro`, `06_fala_avaliacao`, `07_carimbo`, `08_clique`, `09_acerto`, `10_erro` |
| video | qualquer nome (só o primeiro é usado) |
| figma | nome com `robo` / `quadrinho` e com `logo` / `titulo` |

Formatos aceitos: fotos JPG, PNG, WEBP, HEIC; áudio M4A, MP3, WAV, OGG, OPUS, AAC, AMR, 3GP, FLAC, WEBM; vídeo MP4, MOV, MKV, AVI, 3GP, WEBM.

## Dicas de captação

- **Stop motion**: celular parado (pilha de livros), luz constante, celular deitado, mover o objeto um pouco entre as fotos. 12 fotos = 1,5 s a 8 fps. Objeto simples (boneco, bola de papel, borracha) sobre fundo liso.
- **Falas**: lugar silencioso, celular a um palmo da boca, 1 s de silêncio antes e depois. Não precisa fazer voz de robô: o script aplica o efeito.
- **Efeitos**: carimbo = bater a mão na mesa; clique = caneta; acerto = palmas; erro = "bzzz".
- **Vídeo**: 30 a 60 s de você montando o cenário e fotografando o stop motion; pode ser vertical (o script ajusta).
- **Figma**: robô com formas geométricas (retângulos, círculos), rosto numa tela; fundo transparente; Export → SVG. Logo com o nome do jogo. Guardar print do Figma aberto.
- **Signal** (signalmidi.app): piano roll; melodia de 8 a 16 compassos; File → Save (o .mid; Export só faz WAV/MP3). Guardar print da tela com as notas.

## O que o script faz

Rodar na raiz do projeto: `python3 ferramentas/processar_midias.py .` (precisa de Python 3 + Pillow e do FFmpeg; HEIC precisa do ImageMagick).

| Mídia | Tratamento | Saída |
| --- | --- | --- |
| Fotos (todas, até 120; hoje 72) | HEIC lido pelo `pillow-heif`.  Recorte central 16:9 (`ImageOps.fit` 960 × 540, Lanczos), autocontraste com 1% de corte, máscara de nitidez (UnsharpMask), JPEG qualidade 85 | `jogo/assets/stopmotion/quadro_01.jpg…`, `midias_editadas/fotos/` |
| Falas (6 primeiros áudios) | `highpass=f=80,afftdn=nf=-25` (ruído) → efeito robô `afftfilt=real='hypot(re,im)*sin(0)':imag='hypot(re,im)*cos(0)':win_size=512:overlap=0.75` → `loudnorm=I=-16:TP=-1.5:LRA=11`; MP3 128 kbps mono 44,1 kHz | `fala_01.mp3` … `fala_06.mp3` |
| Efeitos (4 seguintes) | Mesmo tratamento sem o efeito robô | `sfx_carimbo`, `sfx_clique`, `sfx_acerto`, `sfx_erro` (.mp3) |
| Vídeo (primeiro) | H.264 CRF 26, AAC 128 kbps, até 1280 × 720, 30 fps, até 90 s, `faststart` | `jogo/assets/video/bastidores.mp4` |
| Figma | Copia o SVG (ou PNG) do robô e do logo | `jogo/assets/img/robo.svg`, `logo.svg` |
| MIDI (último .mid encontrado) | Copia e embute em base64 em `trilha_midi.js` (o navegador bloqueia ler arquivo local) | `jogo/assets/music/trilha.mid` |
| Relatório | `antes_depois_foto.jpg`, `stopmotion_quadros.jpg`, `onda_antes.png`, `onda_depois.png` (showwavespic da fala 1), `video_antes.jpg`, `video_depois.jpg`, `detalhes_midias.json` (resolução, duração e tamanho de cada arquivo) | `relatorio_imagens/` |

Depois de rodar: abrir `jogo/index.html`, jogar inteiro e conferir cada mídia. Se faltar alguma, o jogo continua com a provisória daquela mídia.

## Godot (se migrar)

O Godot não toca MP4 nem MIDI. Converter o vídeo: `ffmpeg -i bastidores.mp4 -c:v libtheora -q:v 7 -c:a libvorbis -q:a 5 bastidores.ogv`. A música usa o sintetizador `scripts/midi_synth.gd` do rascunho. SVG é convertido em imagem na importação: entregar os `.svg` originais e explicar isso no relatório.

## Stop motion real (30/11)

- 72 fotos HEIC do iPhone 11 Pro Max (EXIF), tiradas de 00:59 a 01:10 de 30/11: dados entrando em cena, montando uma pirâmide, desmontando e o dado amarelo saindo. Os 2 últimos quadros foram repetidos pelo Gustavo para fechar 72 (3 s a 24 qps).
- O script gera também `midias_editadas/stopmotion_completo_24fps.mp4` (3 s) e `_12fps.mp4` (6 s), para a entrega e a apresentação.
- `copiar_midias_godot.py` reduz os quadros para 640 × 360 no Godot (72 texturas em 960 × 540 pesariam na memória).
- Godot: Montar e Corrigir usam **trechos** (`_trecho`: n quadros a partir de um ponto sorteado, 6 fotos a cada 4 quadros, 9 a cada 3, 12 a cada 2, sem os últimos quadros quase vazios). O programa **Projetor** do computador toca a animação inteira a 24, 12 ou 8 qps, com a conta quadros ÷ qps = segundos.
- HTML (plano B): usa 12 quadros espalhados entre o 3 e o 62 (`quadros_html`).

## Vídeo do cenário (30/11)

- Mídia de vídeo = gravação da tela do Gustavo desenhando o cenário em pixel art: 3 partes (`Downloads/VideosPixelArtCenario/`), 3 h 38 min, 1920 × 1080 a 60 qps, 9,9 GB. Os brutos não vão para o GitHub (`midias_brutas/video/` no `.gitignore`); vão para o Drive.
- `python ferramentas/fazer_timelapse.py "<pasta das partes>" --fator 150`:
  1. junta sem som e sem recodificar (`cenario_pixel_art_completo_sem_som.mp4`, ao lado da pasta);
  2. faz o time-lapse lendo só os quadros-chave (`-skip_frame nokey`, um a cada 2 s), `setpts=PTS/150`, 30 qps, 1280 × 720 → 87,5 s;
  3. gera `relatorio_imagens/video_antes.jpg` e `video_depois.jpg` e o registro `midias_editadas/video/cenario_timelapse.json`.
- O `processar_midias.py` reconhece esse registro e não mexe no vídeo; depois, `copiar_midias_godot.py` converte para `bastidores.ogv`.
