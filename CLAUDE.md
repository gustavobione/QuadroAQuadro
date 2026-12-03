# CLAUDE.md · Quadro a Quadro

@AGENTS.md

## Específico do Claude Code

- **Plataforma: Godot 4.7.2** (v2, 2 dias) em `jogo_godot/`. O HTML em `jogo/` foi abandonado em 30/11; só o `jogo/js/dados.js` (textos) continua em uso. Godot MCP: veja `.mcp.exemplo.json` e `contexto/08_ferramentas_e_setup.md`.

- Leia `contexto/00_LEIA_PRIMEIRO.md` no início de cada sessão nova antes de propor qualquer coisa.
- Regras por área ficam em `.claude/rules/` (carregadas sozinhas; algumas só quando você mexe nos arquivos daquela área).
- Skills do projeto em `.claude/skills/`:
  - `estado-do-projeto`: onde o projeto está e o próximo passo (lê `contexto/17_checklists_para_completar.md`, seção 0)
  - `processar-midias`: liga no jogo as mídias que o Gustavo gravou ou desenhou (áudio, MIDI, SVG, fotos, vídeo)
  - `ligar-arte`: coloca a arte dele (pixel art em camadas, logo/robô SVG, gerente, HUD do Figma) no lugar do provisório
  - `novo-minigame`: crescer o jogo (novas tarefas, até 7 dias, conteúdo coberto no quiz)
  - `testar-e-exportar`: teste automático, capturas e `.exe` (cuidado com o jogo aberto)
  - `gerar-entrega`: relatório, slides e pasta do Drive
  - `conferir-requisitos`: auditoria contra o enunciado antes de entregar
- Agentes em `.claude/agents/` (só leem e relatam): `testador-godot` (roda o teste e olha as capturas), `revisor-visual` (polimento: texto cortado, legibilidade, HUD), `revisor-requisitos` (nota 10: enunciado e coerência).
- Godot MCP: modelo em `.mcp.exemplo.json`; passo a passo em `contexto/08_ferramentas_e_setup.md`.

## Pastas

| Pasta | O que é |
| --- | --- |
| `jogo_godot/` | O jogo (Godot 4.7.2) |
| `jogo/` | HTML abandonado (fora do GitHub desde 03/12); só `jogo/js/dados.js` (textos) continua em uso e no GitHub |
| `jogo/js/dados.js` | Falas, manual (7 páginas) e banco de 30 perguntas |
| `jogo_godot/scripts/main.gd` | Telas e lógica do jogo; `midi_synth.gd`: leitor de MIDI + sintetizador |
| `ferramentas/` | `processar_midias.py`, `testar_jogo.js`, `gerar_relatorio.py`, `gerar_slides.js` |
| `midias_brutas/` | Originais do Gustavo, sem edição (não apagar) |
| `midias_editadas/`, `relatorio_imagens/` | Gerados pelo script de mídias |
| `jogo_godot_rascunho/`, `jogo_v1/` | Versões antigas, só no PC (fora do GitHub); não usar |
| `midias_brutas/`, `midias_editadas/`, `entrega/`, `relatorio_imagens/` | No PC e no Drive, fora do GitHub (decisão de 03/12) |
| `contexto/` | Tudo o que foi decidido na conversa do Claude (Cowork) |

Documento de planejamento no Claude: https://claude.ai/artifact/1we6rfSoV6vkdmt1HqSRJ9
