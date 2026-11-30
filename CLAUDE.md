# CLAUDE.md · Quadro a Quadro

@AGENTS.md

## Específico do Claude Code

- **Plataforma: Godot 4.7.2** (v2, 2 dias) em `jogo_godot/`. O HTML em `jogo/` foi abandonado em 30/11; só o `jogo/js/dados.js` (textos) continua em uso. Godot MCP: veja `.mcp.exemplo.json` e `contexto/08_ferramentas_e_setup.md`.

- Leia `contexto/00_LEIA_PRIMEIRO.md` no início de cada sessão nova antes de propor qualquer coisa.
- Regras por área ficam em `.claude/rules/` (carregadas sozinhas; algumas só quando você mexe nos arquivos daquela área).
- Skills do projeto em `.claude/skills/`:
  - `estado-do-projeto`: diz onde o projeto está e qual o próximo passo
  - `processar-midias`: liga as mídias reais no jogo e confere
  - `gerar-entrega`: capturas, relatório, slides e pasta do Drive
  - `conferir-requisitos`: auditoria contra o enunciado antes de entregar
  - `portar-para-godot`: só se o Gustavo decidir migrar
- Agentes em `.claude/agents/`: `revisor-requisitos` (audita sem editar) e `testador-jogo` (teste antigo do HTML; para o Godot use `ferramentas/testar_godot.ps1`).
- Godot MCP: modelo em `.mcp.exemplo.json`; passo a passo em `contexto/08_ferramentas_e_setup.md`.

## Pastas

| Pasta | O que é |
| --- | --- |
| `jogo_godot/` | O jogo (Godot 4.7.2) |
| `jogo/` | HTML abandonado; só `jogo/js/dados.js` (textos) continua em uso |
| `jogo/js/dados.js` | Falas, manual (7 páginas) e banco de 30 perguntas |
| `jogo_godot/scripts/main.gd` | Telas e lógica do jogo; `midi_synth.gd`: leitor de MIDI + sintetizador |
| `ferramentas/` | `processar_midias.py`, `testar_jogo.js`, `gerar_relatorio.py`, `gerar_slides.js` |
| `midias_brutas/` | Originais do Gustavo, sem edição (não apagar) |
| `midias_editadas/`, `relatorio_imagens/` | Gerados pelo script de mídias |
| `jogo_godot_rascunho/` | Godot 4 de 28/11, escopo antigo, nunca executado |
| `contexto/` | Tudo o que foi decidido na conversa do Claude (Cowork) |

Documento de planejamento no Claude: https://claude.ai/artifact/1we6rfSoV6vkdmt1HqSRJ9
