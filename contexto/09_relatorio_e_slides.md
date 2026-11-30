# 09 · Relatório técnico e slides

Os dois são gerados por script a partir do projeto, das capturas de tela e das imagens de antes e depois. Testados em 29/11 com mídias sintéticas: relatório de 21 páginas e 13 slides válidos.

## Como gerar (na raiz do projeto)

No Windows, troque `python3` por `python` (ou `py`) se for o caso.

```
# 0) uma vez só
pip install -r ferramentas/requirements.txt
cd ferramentas && npm install && npx playwright install chromium && cd ..

# 1) tratar as mídias
python3 ferramentas/processar_midias.py .

# 2) dados que faltam: copiar e preencher
#    ferramentas/cfg_exemplo.json → ferramentas/cfg.json  (turma, modelo do celular, data)

# 3) jogar o jogo inteiro automaticamente e tirar as capturas (01_titulo … 19_creditos)
node ferramentas/testar_jogo.js jogo capturas

# 4) relatório (.docx) e slides (.pptx)
python3 ferramentas/gerar_relatorio.py . capturas entrega/Relatorio_Quadro_a_Quadro.docx ferramentas/cfg.json
node ferramentas/gerar_slides.js . capturas entrega/Slides_Quadro_a_Quadro.pptx ferramentas/cfg.json

# 5) PDF: abrir o .docx no Google Docs (ou LibreOffice) e baixar como PDF
#    com LibreOffice: soffice --headless --convert-to pdf --outdir entrega entrega/Relatorio_Quadro_a_Quadro.docx
```

O `testar_jogo.js` falha se houver erro no console do navegador: é o teste de que o jogo funciona. O mapa de navegação (`ferramentas/navegacao.png`) vem de `navegacao.mmd` (Mermaid): `npx @mermaid-js/mermaid-cli -i navegacao.mmd -o navegacao.png`.

## Estrutura do relatório (`gerar_relatorio.py`)

| Seção | Conteúdo |
| --- | --- |
| Capa | Protótipo de Sistema Multimídia · QUADRO A QUADRO · aluno, matrícula, turma, data |
| 1. Versão revisada da proposta | Tema, resumo e tabela de mudanças (Godot → HTML, MIDI próprio, minigames, personagens, ferramentas) |
| 2. Descrição do protótipo | Como abrir, mapa de navegação, telas e funcionalidades, 8 capturas |
| 3. As seis mídias | Tabela: onde aparece, como foi produzida, formato final |
| 4. Técnicas utilizadas | Parâmetros reais de imagem, vetor, áudio, MIDI, vídeo e animação |
| 5. Equipamentos de captura | Celular (modelo do `cfg.json`), apoio de livros, computador |
| 6. Software e ferramentas | HTML/CSS/JS, Web Audio e Canvas, Figma, Signal, Python + Pillow, FFmpeg, navegador, Google Docs/Slides, Claude (apoio na programação) |
| 7. Problemas e soluções | Prazo do Godot, MIDI no navegador, `file://`, autoplay, vídeo pesado, ruído, cobertura do quiz |
| 8. Antes e depois | Foto original × tratada, 12 quadros, formas de onda, quadro do vídeo, prints de `midias_brutas/prints/`, tabela de arquivos com resolução, duração e tamanho (de `detalhes_midias.json`) |
| 9. Código-fonte | Tabela dos arquivos e o que cada um faz |
| Referências | Materiais da disciplina (FRANÇA NETO) e PAULA FILHO (2000) |
| Anexo A | Trechos do código: quiz, stop motion, `midi.js`, `processar_midias.py` |
| Anexo B | As 30 perguntas com a resposta certa |

Se as mídias reais forem diferentes do previsto (ex.: robô em PNG, sem vídeo, outra ferramenta de música), **corrigir os textos do gerador antes de gerar**. O relatório não pode afirmar nada que não aconteceu.

## Roteiro dos 13 slides (`gerar_slides.js`), com as notas para a amiga

Tema: fundo azul-escuro `#1E2433`, destaque laranja `#FF8A3D`, verde `#2FBF71`, vermelho `#E5484D` (as mesmas cores do jogo). 16:9.

| # | Slide | Nota para quem apresenta |
| --- | --- | --- |
| 1 | Capa | Quadro a Quadro é um jogo educativo, feito em HTML, que ensina animação para sistemas multimídia. Trabalho individual do Gustavo. Em 15 min: a ideia, como funciona, como cada mídia foi feita e a demonstração. |
| 2 | A ideia | O jogador é um estagiário; o robô Quadrinho apresenta as tarefas; ao final, a gerente manda uma avaliação surpresa que decide se ele é contratado. |
| 3 | O que mudou da proposta | A proposta previa Godot; pelo prazo, foi feito em HTML5, que abre sem instalar e toca vídeo, áudio e vetor. Como o navegador não toca MIDI, foi programado um leitor com sintetizador. Quiz manteve 10 de 30. |
| 4 | Navegação | Tudo parte da mesa: minigames, manual, TV e elevador em qualquer ordem e refazíveis; a avaliação aparece depois das duas tarefas. Navegação não-linear, como no material do EAD. |
| 5 | Minigames | Stop Motion: fotos embaralhadas, montar a linha do tempo, o robô aponta o quadro errado; revisão com carimbo como em Papers, Please. FPS: a bola cruza a tela em 1 s a 6, 12 ou 24 fps. |
| 6 | Manual e quiz (7 / 30 / 10 / 3) | 7 páginas com o conteúdo dos slides da disciplina; 10 perguntas de 30, com pelo menos uma de cada minigame; ≥ 70% contratado, 50–69% mais uma semana, < 50% o robô fica com a vaga. |
| 7 | As seis mídias | Todas originais, do Gustavo: fotos, desenhos, voz e efeitos, MIDI, vídeo; animação no stop motion e nas interpolações. |
| 8 | Imagens: antes e depois | Script em Python recorta 16:9, reduz para 960 × 540, corrige contraste, aplica nitidez. Robô e logo no Figma, em SVG. |
| 9 | Áudio e MIDI | Gravados no celular; tratamento tira o ruído, aplica a voz robótica e padroniza o volume (formas de onda). Música no Signal; o jogo lê o .mid e sintetiza em tempo real. |
| 10 | Vídeo e animação | Vídeo convertido para H.264. Três técnicas: stop motion, interpolação entre quadros-chave na interface e animação por quadros em código (FPS). |
| 11 | Ferramentas e equipamentos | HTML/CSS/JS, Figma, Signal, Python + FFmpeg; celular com pilha de livros. |
| 12 | Problemas e soluções | Godot → HTML; MIDI → sintetizador; `file://` → trilha embutida; autoplay → música no Começar. |
| 13 | Vamos jogar (demo) | ~5 min: abrir o `index.html`, fazer o Stop Motion e carimbar, mostrar o FPS, abrir manual e TV, responder algumas perguntas até o resultado. Se algo falhar, mostrar as capturas dos slides. |

Tempo sugerido: slides 1–12 em ~9 min, demo em ~5 min, 1 min de folga.

## Entrega no Drive (sem compactar)

```
Quadro a Quadro – Gustavo Bione/
  jogo/                         (pasta inteira; abre com index.html)
  midias_brutas/                (não editado)
  midias_editadas/              (editado)
  Relatorio_Quadro_a_Quadro.pdf
  Relatorio_Quadro_a_Quadro.docx   (ou Google Docs)
  Slides_Quadro_a_Quadro.pptx
  codigo_fonte/ferramentas/     (scripts usados)
```
