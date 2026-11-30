---
name: processar-midias
description: Trata as mídias originais do Gustavo e liga no jogo (fotos, falas, efeitos, vídeo, robô/logo SVG, MIDI). Use quando ele disser que copiou ou gravou mídias, ou pedir para atualizar o jogo com as mídias reais.
---

# Processar as mídias reais

Nunca crie nem altere nada em `midias_brutas/`. Nunca gere mídia com IA.

## 1. Conferir a entrada

Liste `midias_brutas/` e compare com o esperado (`contexto/07_midias_e_pipeline.md`):

| Pasta | Esperado |
| --- | --- |
| `fotos/` | 12 fotos (as 12 primeiras na ordem viram os quadros) |
| `audio/` | 10 arquivos: 6 falas na ordem do roteiro + carimbo, clique, acerto, erro |
| `video/` | 1 vídeo |
| `figma/` | `robo*.svg` e `logo*.svg` (PNG aceito) |
| qualquer lugar | 1 `.mid` |

Confira a **ordem**: se todos os nomes começam com número vale o nome; senão, a data de modificação. Mostre ao Gustavo a ordem que será usada (ex.: "fala_01 = arquivo X") e peça confirmação se houver qualquer dúvida. Falta algo? Avise o que falta e siga com o resto (o jogo usa o provisório onde faltar).

## 2. Dependências

`python --version` (ou `python3`/`py`), `python -c "import PIL"`, `ffmpeg -version`. Faltando: `pip install -r ferramentas/requirements.txt`; FFmpeg no Windows: `winget install Gyan.FFmpeg` (abrir um terminal novo depois). HEIC: ImageMagick.

## 3. Rodar

Na raiz do projeto: `python ferramentas/processar_midias.py .`

Leia toda a saída. Qualquer erro do FFmpeg: mostre a linha e corrija a causa (arquivo corrompido, formato, PATH), não esconda.

## 4. Conferir a saída

- `jogo/js/manifesto.js`: 12 quadros, `fala_01`…`fala_06`, 4 `sfx_*`, `video`, `img.robo`, `img.logo`.
- `jogo/js/trilha_midi.js`: diferente de `null`.
- `relatorio_imagens/`: `antes_depois_foto.jpg`, `stopmotion_quadros.jpg`, `onda_antes.png`, `onda_depois.png`, `video_antes.jpg`, `video_depois.jpg`, `detalhes_midias.json`.
- Rodar `node ferramentas/testar_jogo.js jogo capturas`: tem que terminar em `OK`.
- Abrir 3 capturas (`01_titulo`, `05_stopmotion_certo`, `17_tv`) e olhar se as mídias reais aparecem.

## 5. Relatar

Diga ao Gustavo o que entrou, o que ficou provisório e peça para ele abrir `jogo/index.html` e ouvir as falas (o efeito robótico pode precisar de ajuste de gosto). Atualize o estado em `contexto/00_LEIA_PRIMEIRO.md`.
