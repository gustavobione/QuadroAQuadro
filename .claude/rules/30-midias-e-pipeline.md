---
paths:
  - "ferramentas/processar_midias.py"
  - "midias_brutas/**"
  - "midias_editadas/**"
  - "relatorio_imagens/**"
---

# Mídias e script de tratamento

- `midias_brutas/` é o "material não editado" da entrega: **nunca apague, mova ou sobrescreva** nada lá. Só leitura.
- Ordem dos arquivos: se todos os nomes começam com número, vale o nome; senão, a data de modificação. Fotos: todas (até 120) viram os quadros, na ordem; hoje são 72 (`01_IMG_1018.HEIC` … `72_IMG_1089.HEIC`). O HTML (plano B) usa 12 espalhadas; o Godot usa todas, em trechos. Áudio: o efeito é reconhecido pelo nome do arquivo (carimbo, clique/caneta, plin/copo → `sfx_acerto`, bzzz → `sfx_erro`, typing → `sfx_digitando`, que toca enquanto o texto aparece); arquivos com "fala" viram `fala_01`… (efeito robô); o resto segue a ordem antiga (6 falas e 4 efeitos). Hoje são 5 efeitos, sem falas (30/11).
- Figma: arquivo com `robo`/`quadrinho` no nome vira o robô; com `logo`/`titulo`, o logo. SVG tem preferência sobre PNG.
- Rodar: `python3 ferramentas/processar_midias.py .` (Windows: `python` ou `py`). Requer Pillow, FFmpeg (o script acha o do winget) e `pillow-heif` para HEIC. Nunca chamar `convert`: no Windows é o conversor de disco, não o ImageMagick.
- Conferir depois: `jogo/js/manifesto.js` com 12 quadros (os do HTML), as falas e efeitos, vídeo e imagens; `relatorio_imagens/detalhes_midias.json` preenchido; abrir o jogo.
- Os parâmetros do tratamento estão documentados no relatório (seção 4). Se mudar um filtro aqui, mude o texto do `gerar_relatorio.py` também.
