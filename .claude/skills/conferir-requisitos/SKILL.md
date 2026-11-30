---
name: conferir-requisitos
description: Audita o projeto Quadro a Quadro (Godot) contra o enunciado do professor, item por item, com evidência de arquivo. Use antes de entregar, antes de gerar o relatório, ou quando o Gustavo perguntar se está tudo certo para tirar 10.
---

# Conferir requisitos

Para cada item, **abra o arquivo e cite a evidência** (caminho e o que encontrou). Não marque "ok" por suposição.

| # | Requisito | Como verificar |
| --- | --- | --- |
| 1 | Tema Animação | Manual, tarefas e quiz em `jogo/js/dados.js` |
| 2 | Navegação não-linear | `_tela_escritorio`, `_tela_kanban`, `_tela_computador` em `jogo_godot/scripts/main.gd`: tarefas em qualquer ordem, sair no meio, manual sempre aberto |
| 3 | Programação (não PowerPoint) | Godot 4.7 + GDScript |
| 4 | Imagem matricial original | `midias_brutas/fotos/` (72 HEIC do iPhone, EXIF) e `arte/cenario/` (pixel art do Gustavo) |
| 5 | Imagem vetorial original | `midias_brutas/figma/logo*.svg` e `robo*.svg` e `jogo_godot/assets/img/*.svg` (não o desenho provisório em código) |
| 6 | Áudio digitalizado original | `midias_brutas/audio/` e `jogo_godot/assets/audio/` (sons gravados por ele) |
| 7 | Música MIDI original | `.mid` em `midias_brutas/` e `jogo_godot/assets/music/trilha.mid` |
| 8 | Vídeo original | Gravações do cenário (Drive) + `midias_editadas/video/cenario_timelapse_150x.mp4` + `jogo_godot/assets/video/bastidores.ogv` |
| 9 | Animação | Stop motion com as fotos reais, Interpola (quadros-chave), CelFolha, FPS, tweens |
| 10 | Quiz ≥ 5 de ≥ 15, sorteio, % | `Dados.QUIZ` (30), `_quiz_iniciar` sorteia 10, `_tela_ranking` mostra % |
| 11 | Editado e não editado | `midias_brutas/` e `midias_editadas/` preenchidas |
| 12 | Relatório PDF + texto | `entrega/*.pdf` e `entrega/*.docx` |
| 13 | Seções do relatório | Proposta revisada, problemas, técnicas, equipamentos, software, código-fonte, antes e depois |
| 14 | Slides PowerPoint | `entrega/*.pptx` com 13 slides e notas |
| 15 | Roda em qualquer PC | `entrega/QuadroAQuadro.exe` testado (`--teste` dentro do .exe); sem internet |
| 16 | Nada de IA nas mídias | Créditos e relatório coerentes; Claude só "apoio na programação"; fontes de terceiros citadas (SIL OFL) |
| 17 | Coerência relatório × jogo | Plataforma Godot, ferramentas, contagens (72 fotos, 30/10 perguntas, 8 tipos de tarefa, 2 dias) iguais no jogo, relatório e slides; equipe com nome completo e matrícula |

Saída: tabela `# | Requisito | ✅/⚠️/❌ | Evidência | O que fazer`, depois a lista do que falta em ordem de prioridade. Na dúvida, ⚠️.
