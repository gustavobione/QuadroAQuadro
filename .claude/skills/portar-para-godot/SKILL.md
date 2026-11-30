---
name: portar-para-godot
description: Constrói o Quadro a Quadro em Godot 4 implementando a v2 (intensivo de 2 dias, quadro kanban, retorno da gerente, avaliação final e ranking), com teste pelo Godot MCP. Use quando o Gustavo pedir para trabalhar no Godot.
disable-model-invocation: true
---

# Quadro a Quadro em Godot 4 (v2, 2 dias)

Fontes: `contexto/13_mundo_e_roteiro.md` (história e falas), `contexto/14_especificacao_v2_intensivo.md` (regras), `contexto/15_kit_de_hud.md` (interface), `jogo/js/dados.js` (manual e 30 perguntas: copiar fielmente), `jogo/js/jogo.js` (minigames da v1 como referência de comportamento). O HTML em `jogo/` é o plano B: não apague nem quebre.

## 0. Pré-requisitos (verificar, não supor)

- Godot 4.x padrão instalado; caminho do .exe conhecido (perguntar ao Gustavo).
- Godot MCP conectado (`/mcp` mostra `godot`; `get_godot_version` responde). Se não, seguir `contexto/08_ferramentas_e_setup.md` e `.mcp.exemplo.json`.
- Export templates instalados (Editor → Manage Export Templates) para gerar o `.exe` no fim.

## 1. Projeto

- `jogo_godot/` novo: Godot 4, renderer **Compatibility**, janela 1280 × 720, stretch `canvas_items`, aspect `keep`. Filtro de textura padrão **Nearest** (pixel art).
- Autoloads: `Dados.gd` (falas, manual, 30 perguntas, rivais, tabela de dias com `TOTAL_DIAS = 2`), `Estado.gd` (estado da spec 14), `Audio.gd` (vozes, efeitos, música).
- Tema (`Theme`) com as cores e medidas do kit de HUD (botões, painéis, fonte, tamanhos ≥ 18 px).
- Pode reaproveitar trechos de `jogo_godot_rascunho/` (UI em código, `midi_synth.gd`), mas o rascunho é do escopo antigo e nunca rodou.

## 2. Ordem (testar ao fim de cada passo: `run_project` → `get_debug_output` → `stop_project`)

1. Título → chegada (diálogo da gerente e do Quadrinho, texto em máquina de escrever) → mesa com o quadro kanban.
2. **Avaliação final + ranking + 3 finais** (garante a nota cedo: 10 de 30, ≥ 1 de stopmotion e ≥ 1 de fps, percentual).
3. Cartões e minigames: Montar stop motion, Revisar stop motion (carimbo), Ajustar FPS (bola com `_draw` + `Timer`), Revisar FPS.
4. Dia 1 → encerrar o dia (resumo) → manhã do dia 2 (retorno da gerente) → dia 2 → avaliação.
5. Manual (7 páginas), TV (`VideoStreamPlayer`, vídeo `.ogv`), elevador (andares trancados), Perguntar ao Quadrinho.
6. Atalho de apresentação (tecla P: ir para o dia 2 / avaliação).
7. Mídias reais: fotos, SVG do robô e do logo, falas e efeitos (`.ogg` ou `.wav`), vídeo convertido para `.ogv`, música.

## 3. Pontos de atenção

- **Vídeo:** só `.ogv`. `ffmpeg -i bastidores.mp4 -c:v libtheora -q:v 7 -c:a libvorbis -q:a 5 bastidores.ogv`.
- **MIDI:** o Godot não toca `.mid` sozinho. Ordem de tentativa: (1) addon de MIDI da Asset Library compatível com Godot 4 (conferir na Asset Library qual existe e funciona); (2) `midi_synth.gd` do rascunho (sintetizador próprio, não testado); (3) só em último caso, tocar um `.ogg` renderizado do `.mid` do Gustavo e explicar no relatório. Nunca compor a música.
- **SVG:** o Godot rasteriza na importação; manter os `.svg` originais na entrega.
- Sintaxe Godot 4 (ver `.claude/rules/50-godot.md`).

## 4. Prazo-limite e plano B

Se o Godot não estiver rodando ponta a ponta e exportado em `.exe` até a manhã da entrega, avisar o Gustavo e entregar o HTML (`jogo/`, v1) com as mídias reais. Não ficar consertando Godot no lugar de entregar.

## 5. Final

- Exportar `QuadroAQuadro.exe` (Windows Desktop), testar o `.exe` fora do editor.
- Atualizar `ferramentas/gerar_relatorio.py` e `gerar_slides.js`: plataforma Godot (bate com a proposta, a linha "Godot → HTML" sai), MIDI conforme a solução usada, problemas reais encontrados, telas novas. Atualizar `ferramentas/testar_jogo.js` ou trocar por roteiro de teste com o Godot MCP.
- Registrar em `contexto/10_historico_de_decisoes.md` e no `00_LEIA_PRIMEIRO.md`.
