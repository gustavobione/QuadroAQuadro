# 08 · Ferramentas e setup

## Ferramentas escolhidas (uma por tarefa, todas gratuitas)

| Tarefa | Ferramenta | Observação |
| --- | --- | --- |
| Jogo | **HTML5 + CSS + JavaScript** (versão entregável) | Godot 4 só se migrar (ver abaixo) |
| Desenho vetorial (robô, logo) | **Figma** | Exportar SVG. Há conector do Figma no Claude |
| Pixel art (opcional) | Aseprite | Conta como imagem **matricial**, não vetorial |
| Fotos e vídeo | Câmera do celular | Celular apoiado em livros (sem tripé) |
| Áudio | Gravador do celular | O tratamento é feito pelo script (FFmpeg); Audacity não é necessário |
| Música MIDI | **Signal** (signalmidi.app, no navegador) | Piano roll; exportar .mid |
| Tratamento das mídias | Python 3 + Pillow + FFmpeg | `ferramentas/processar_midias.py` |
| Relatório e slides | Google Docs e Google Slides (ou os geradores .docx/.pptx) | Entrega final em PDF + documento de texto + PowerPoint |
| Entrega | Google Drive | Tudo solto, sem compactar |
| Apoio | Claude | Só "apoio na programação" nos documentos |

Descartados ao longo da conversa: Unity e Pygame (Unity difícil de editar fora do editor; Pygame não toca vídeo), Stop Motion Studio, Photopea, GIMP, Canva, Inkscape, MuseScore, CapCut, Audacity, OBS e Shotcut (substituídos pelo script ou por uma ferramenta só por tarefa), Microsoft Word/PowerPoint (o Gustavo não tem; usa Google).

## Pastas no PC

`C:\Users\gusta\Projetos\Faculdade\QuadroAQuadro\` é a raiz do projeto. Abrir o Claude Code sempre nela.

## Claude Code no Windows

1. Instalar pelo PowerShell (comando da página oficial, https://code.claude.com/docs/en/setup; hoje é `irm https://claude.ai/install.ps1 | iex`). Não precisa de administrador. O Git for Windows é opcional, mas recomendado (dá o Git Bash para os comandos de terminal).
2. `cd C:\Users\gusta\Projetos\Faculdade\QuadroAQuadro` e rodar `claude`. Fazer login com a conta do Claude.
3. O Claude Code lê sozinho o `CLAUDE.md` da raiz (que importa o `AGENTS.md`), as regras em `.claude/rules/`, as skills em `.claude/skills/` e os agentes em `.claude/agents/`.
4. Primeira mensagem sugerida: *"Leia contexto/00_LEIA_PRIMEIRO.md e me diga o estado do projeto e o próximo passo."*

Para o Python e o FFmpeg no Windows: instalar o Python 3 (python.org, marcar "Add to PATH"), `pip install -r ferramentas/requirements.txt`, e o FFmpeg (`winget install Gyan.FFmpeg`). Para os slides e o teste automático: Node.js 18+ e `npm install` dentro de `ferramentas/`, depois `npx playwright install chromium`.

## Godot 4 + Godot MCP (só se migrar)

- Godot: versão estável 4.x **padrão** (não a .NET), do site oficial godotengine.org. É um .exe solto; guardar em, por exemplo, `C:\Godot\`.
- **Godot MCP gratuito (recomendado)**: https://github.com/Coding-Solo/godot-mcp (licença MIT). Precisa de Node.js 18+. Pacote `@coding-solo/godot-mcp`.
- Godot MCP Pro (Asset Library, asset 4961): pago (US$ 15); o servidor vem só com a compra. Não usar.

Adicionar ao Claude Code (escopo do projeto, grava no `.mcp.json`):

```
claude mcp add --scope project godot -e GODOT_PATH="C:\Godot\Godot_v4.x-stable_win64.exe" -- npx -y @coding-solo/godot-mcp
```

Se no Windows o servidor não conectar (erro de `npx` não encontrado ou "connection closed"), trocar o final por `-- cmd /c npx -y @coding-solo/godot-mcp`. Conferir com `claude mcp list` e, dentro do Claude Code, com `/mcp`.

Há um modelo pronto em `.mcp.exemplo.json` na raiz: copiar para `.mcp.json` e corrigir o caminho do Godot.

Ferramentas que o servidor expõe (segundo o README): `launch_editor`, `run_project`, `get_debug_output`, `stop_project`, `get_godot_version`, `list_projects`, `get_project_info`, `create_scene`, `add_node`, `load_sprite`, `save_scene`, `get_uid`, `update_project_uids`, `export_mesh_library`. O ciclo de teste é: `run_project` → `get_debug_output` → `stop_project`.

Limites do Godot para este projeto: vídeo só em **.ogv** (Ogg Theora); **não toca MIDI** (usar `scripts/midi_synth.gd` do rascunho, nunca testado); SVG vira imagem na importação; para a amiga apresentar é preciso **exportar um .exe** (instalar os export templates pelo editor: Editor → Manage Export Templates).

## Claude Desktop (opcional, se quiser o MCP lá também)

Arquivo `%APPDATA%\Claude\claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "godot": {
      "command": "npx",
      "args": ["-y", "@coding-solo/godot-mcp"],
      "env": { "GODOT_PATH": "C:\\Godot\\Godot_v4.x-stable_win64.exe" }
    }
  }
}
```

## Alinhar o Claude Code com a conversa do Claude

- O Claude Code não lê conversas do app. O que leva o contexto é esta pasta `contexto/` + `AGENTS.md` + `CLAUDE.md` + `.claude/`.
- No Projeto do Claude (app), enviar os mesmos arquivos de `contexto/` como conhecimento do projeto, para as duas pontas lerem a mesma coisa.
- Sempre que uma decisão mudar, atualizar o arquivo de contexto correspondente e o `10_historico_de_decisoes.md`.
