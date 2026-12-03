---
paths:
  - "jogo_godot/**"
  - "jogo_godot_rascunho/**"
  - "**/*.gd"
  - "**/*.tscn"
  - "**/project.godot"
---

# Godot 4 (plataforma da entrega, `jogo_godot/`)

- **Godot 4.x, GDScript 2.0, renderer Compatibility.** Não use sintaxe do Godot 3: nada de `yield` (use `await`), `onready var` (use `@onready`), `export var` (use `@export`), `KinematicBody2D`, `connect("sinal", self, "metodo")` (use `sinal.connect(metodo)`), `instance()` (use `instantiate()`), `rand_range` (use `randf_range`).
- O escopo é o do HTML (`contexto/03_escopo_do_jogo.md`): portar comportamento e textos de `jogo/js/jogo.js` e `jogo/js/dados.js`, sem inventar telas novas.
- O rascunho `jogo_godot_rascunho/` é de 28/11, usa o **escopo antigo** (gerente desenhada, falas `fala_01`–`fala_10`) e **nunca foi executado**. Trate-o como ponto de partida, não como algo que funciona.
- Vídeo só **.ogv** (`VideoStreamPlayer` + `VideoStreamTheora`). Converter: `ffmpeg -i bastidores.mp4 -c:v libtheora -q:v 7 -c:a libvorbis -q:a 5 bastidores.ogv`.
- MIDI: o Godot não toca. `jogo_godot/scripts/midi_synth.gd` sintetiza para um `AudioStreamWAV` numa thread; testado em 29/11 com um .mid sintético (toca).
- `jogo_godot/scripts/dados.gd` é **gerado** de `jogo/js/dados.js` por `node ferramentas/gerar_dados_godot.js`: não editar à mão.
- Godot 4.7: num `Label` com quebra de linha, ligar `autowrap_mode` **antes** de definir texto e tamanho (senão ele cresce para a largura do texto).
- SVG é rasterizado na importação: entregar os `.svg` originais e dizer isso no relatório.
- Teste obrigatório executando o Godot: `ferramentas/testar_godot.ps1` (roda `jogo_godot` com `-- --teste`, que joga tudo, e `-- --teste-erros`, que erra, sai e volta em todas as tarefas; os dois imprimem `OK`/`FALHAS`) ou o Godot MCP (`run_project` → `get_debug_output` → `stop_project`). Sem erros no output antes de dizer que funciona. Sem execução, diga "não testado".
- Para apresentar: exportar `.exe` Windows (precisa dos export templates instalados). Teste o `.exe`, não só o editor.
- Não apague `jogo/` (HTML): é o plano B entregável.
