---
name: conferir-requisitos
description: Audita o projeto Quadro a Quadro contra o enunciado do professor, item por item, com evidência de arquivo. Use antes de entregar, antes de gerar o relatório, ou quando o Gustavo perguntar se está tudo certo para tirar 10.
---

# Conferir requisitos

Para cada item, **abra o arquivo e cite a evidência** (caminho e o que encontrou). Não marque "ok" por suposição.

| # | Requisito | Como verificar |
| --- | --- | --- |
| 1 | Tema Animação | Títulos e manual em `jogo/js/dados.js` |
| 2 | Navegação não-linear | `telaMesa` em `jogo/js/jogo.js`: 5 cartões em qualquer ordem, voltam à mesa |
| 3 | Programação (não PowerPoint) | `jogo/index.html` + JS |
| 4 | Imagem matricial original | `midias_brutas/fotos/` com fotos do celular (EXIF/tamanho grande) e `jogo/assets/stopmotion/` |
| 5 | Imagem vetorial original | `midias_brutas/figma/*.svg` e `jogo/assets/img/*.svg` (não o robô provisório do código) |
| 6 | Áudio digitalizado original | `midias_brutas/audio/` (10) e `jogo/assets/audio/*.mp3` |
| 7 | Música MIDI original | `.mid` em `midias_brutas/` e `jogo/js/trilha_midi.js` ≠ `null` |
| 8 | Vídeo original | `midias_brutas/video/` e `jogo/assets/video/bastidores.mp4` |
| 9 | Animação | Stop motion com as fotos reais + animações CSS/Canvas |
| 10 | Quiz ≥ 5 de ≥ 15, sorteio, % | `DADOS.QUIZ.length` ≥ 15; `quizIniciar` sorteia 10; `quizResultado` mostra % |
| 11 | Editado e não editado | `midias_brutas/` e `midias_editadas/` preenchidas |
| 12 | Relatório PDF + texto | `entrega/*.pdf` e `entrega/*.docx` |
| 13 | Seções do relatório | Proposta revisada, problemas, técnicas, equipamentos, software, código-fonte, antes e depois |
| 14 | Slides PowerPoint | `entrega/*.pptx` com 13 slides e notas |
| 15 | Abre sem internet | Teste `node ferramentas/testar_jogo.js jogo capturas` = OK; grep por `fetch(`, `import `, `http` em `jogo/` |
| 16 | Nada de IA nas mídias | Créditos e relatório coerentes; nenhum asset gerado; Claude só "apoio na programação" |
| 17 | Coerência relatório × jogo | Plataforma, ferramentas, contagens (7 páginas, 30/10 perguntas, 12 fotos) iguais no jogo, relatório e slides |

Saída: tabela `# | Requisito | ✅/⚠️/❌ | Evidência | O que fazer`, seguida da lista do que falta em ordem de prioridade. Seja rigoroso: na dúvida, ⚠️.
