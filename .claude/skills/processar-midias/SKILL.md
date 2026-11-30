---
name: processar-midias
description: Trata as mídias originais do Gustavo e liga no jogo Godot (fotos, áudio, vídeo, SVG do robô/logo, MIDI). Use quando ele disser que gravou, desenhou ou copiou mídias, ou pedir para atualizar o jogo com elas.
---

# Processar as mídias reais (Godot)

Nunca crie, mova, renomeie ou apague nada em `midias_brutas/` depois de copiado. Nunca gere mídia com IA.
Detalhes do pipeline: `contexto/07_midias_e_pipeline.md`.

## 1. Conferir a entrada

| Pasta | Esperado | Observação |
| --- | --- | --- |
| `midias_brutas/fotos/` | 72 HEIC (`01_IMG_1018.HEIC`…) | já tratadas; todas viram quadros |
| `midias_brutas/audio/` | falas `01_`…`06_` + efeitos `07_`…`10_` | **se vierem só os 4 efeitos**, ajuste `tratar_audio` em `ferramentas/processar_midias.py` (hoje os 6 primeiros arquivos são tratados como falas, com efeito robô) |
| `midias_brutas/figma/` | `logo*.svg`, `robo*.svg`; HUD em `hud/` | SVG com texto em curvas (*Outline text*) |
| qualquer lugar | 1 `.mid` | |
| `midias_brutas/prints/` | prints do processo | entram no relatório |

Copiando de outro lugar (Downloads, celular): copie **sem editar**, com número na frente do nome para fixar a ordem (`01_`, `02_`…). Mostre ao Gustavo a ordem antes de rodar, se houver dúvida.

## 2. Dependências

`python -c "import PIL, pillow_heif"` e FFmpeg (o script acha o do winget). Faltando: `pip install -r ferramentas/requirements.txt`; `winget install Gyan.FFmpeg`. **Nunca use o comando `convert`**: no Windows é o conversor de disco.

## 3. Rodar (na raiz do projeto)

1. `python ferramentas/processar_midias.py .` (trata e grava em `jogo/assets/` e `midias_editadas/`; o vídeo do cenário é mantido pelo registro do time-lapse)
2. `python ferramentas/copiar_midias_godot.py` (copia para `jogo_godot/assets/`, reduz os quadros para 640 × 360, vídeo em `.ogv`)
3. Vídeo novo longo: `python ferramentas/fazer_timelapse.py "<pasta das gravações>" --fator 150` (ver o README).

Leia a saída inteira; erro do FFmpeg: mostre a linha e corrija a causa.

## 4. Conferir

- Skill `testar-e-exportar`: o teste tem de dar PASSOU e a linha `MIDIAS:` não pode ter "provisorio" no que foi entregue.
- `relatorio_imagens/`: `antes_depois_foto.jpg`, `stopmotion_quadros.jpg`, `onda_antes.png`, `onda_depois.png`, `video_antes.jpg`, `video_depois.jpg`, `detalhes_midias.json`.
- Abra as capturas `01_titulo` (logo), `26_computador` (robô no painel do Quadrinho), `17_bastidores` (vídeo).

## 5. Relatar e registrar

Diga o que entrou e o que segue provisório; peça para o Gustavo jogar e ouvir as falas e a música (o efeito robô e o sintetizador MIDI podem pedir ajuste de gosto). Atualize a seção 0 de `contexto/17_checklists_para_completar.md` e acrescente uma linha em `contexto/10_historico_de_decisoes.md`.
