---
name: testar-e-exportar
description: Roda o teste automático do jogo Godot, confere as capturas e exporta/testa o QuadroAQuadro.exe. Use depois de qualquer mudança no jogo, antes de dizer "funciona" e antes de enviar ao GitHub ou montar a entrega.
---

# Testar e exportar

Godot: `C:\Users\gusta\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe` (em outro PC, pergunte o caminho).

## 1. Teste do jogo

1. Se mudou `jogo/js/dados.js`: `node ferramentas/gerar_dados_godot.js`.
2. Arquivos novos em `jogo_godot/assets/`: `Godot --headless --path jogo_godot --import`.
3. Teste com janela e capturas: `powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1 -Capturas capturas_godot` (ou `Godot --path jogo_godot --resolution 1280x720 -- --teste --capturas=<pasta>`).
4. Precisa terminar em `PASSOU`: o teste 1 (`OK: jogo Godot testado de ponta a ponta`) e o teste 2 de erros (`OK: teste de erros passou`), `FALHAS: []` e sem `SCRIPT ERROR`/`GDScript backtrace`. Só o de erros: `-SoErros`. O que o jogo responde a cada erro fica em `<capturas>\erros\feedback_erros.txt`: leia e confira se cada fala explica o erro certo. Erro de parse: `Godot --headless --path jogo_godot --quit` mostra a linha.
5. Abra com Read as capturas das telas que mudaram (lista em `_rodar_teste`, `main.gd`). Procure: texto cortado ou sobreposto, botão escondido, elemento fora da moldura do monitor, "provisório" onde já devia ter mídia real.
6. Mudou comportamento? Acrescente uma verificação no teste (`_rodar_teste` / `_fazer_cartao`; erros e ir e voltar: `errar`/`ir_e_voltar` em `teste_erros.gd`): botões são achados por texto (`_achar_botao`), por meta (`_achar_meta`: `cartao_id`, `quadro_idx`, `slot_idx`, `bib_idx`, `opcao`, `carimbo`, `etapa`, `cel`, `pose`, `curva`) ou por nome (`ObjKanban`, `ObjElevador`, `ObjComputador`, `AndarT`, `BotaoManual`…). O teste usa `user://save_teste.dat`, nunca o save do Gustavo.

## 2. Exportar o .exe

`Godot --headless --path jogo_godot --export-release "Windows Desktop" "<raiz>\entrega\QuadroAQuadro.exe"`

- Se a data do `.exe` não mudar, o jogo está aberto: `Get-Process QuadroAQuadro`. **Não feche o jogo do Gustavo**; exporte como `QuadroAQuadro_novo.exe`, teste e troque o nome quando ele fechar. Apague `entrega/*.tmp` que sobrar.
- Teste dentro do `.exe`: `entrega\QuadroAQuadro.exe --headless -- --teste` → `OK` e `FALHAS: []`.
- O `.exe` não vai para o GitHub (> 100 MB).

## 3. Relatar

Diga o que foi testado (teste completo, capturas olhadas, `.exe`) e o que não foi (ex.: som e vídeo não são ouvidos pelo teste; legibilidade no projetor).
