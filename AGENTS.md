# AGENTS.md · Quadro a Quadro

Instruções para qualquer agente de IA que trabalhe nesta pasta (Claude Code, Codex, Cursor etc.). Responda sempre em **português do Brasil**.

## O projeto em 5 linhas

- Trabalho da Unidade 2 de **Sistemas Multimídia** de **Gustavo Teixeira Bione** (matrícula 01250733). Ele precisa de nota 10. Equipe: **Gustavo Teixeira Bione (01250733) e Gabriela Caetano Correa (01701267)**, turma **6NA** (a Gabriela saiu em 30/11 e voltou em 02/12: fez as falas gravadas do Quadrinho e a pixel art do Quadrinho e do gerente).
- Entregável: software educacional **"Quadro a Quadro"** sobre *Animação como recurso para Sistemas Multimídia*, com navegação não-linear, as 6 mídias originais, quiz (10 de 30) com percentual, relatório técnico (PDF + texto) e slides (PowerPoint).
- Entrega no Drive em **30/11/2026**. O Gustavo apresenta (15 min), em qualquer PC.
- **Plataforma: Godot 4.7.2** (decidido pelo Gustavo em 29/11 à noite; é o que está na proposta). A **v2 (intensivo de 2 dias)** está em `jogo_godot/`, portada do HTML e testada (`ferramentas/testar_godot.ps1`). **O HTML em `jogo/` foi abandonado em 30/11** (decisão do Gustavo: finalizar só em Godot). Não manter nem testar o HTML; a pasta `jogo/` fica porque `jogo/js/dados.js` continua sendo a fonte dos textos e o `processar_midias.py` grava em `jogo/assets/`. O conteúdo continua em `jogo/js/dados.js`; `jogo_godot/scripts/dados.gd` é gerado por `node ferramentas/gerar_dados_godot.js`.
- Contexto completo em **`contexto/`**: comece por `contexto/00_LEIA_PRIMEIRO.md`. Repositório privado: https://github.com/gustavobione/QuadroAQuadro (instalação no `README.md`).

## Fontes de verdade (consulte antes de afirmar qualquer coisa)

| Assunto | Arquivo |
| --- | --- |
| Estado, próximos passos, regras | `contexto/00_LEIA_PRIMEIRO.md` |
| O que o professor exige | `contexto/01_enunciado_e_requisitos.md` (e o PDF do enunciado, se estiver na pasta) |
| O que foi prometido na proposta | `contexto/02_proposta_enviada.md` |
| Comportamento do jogo | `jogo_godot/scripts/main.gd` (código) > `contexto/03_escopo_do_jogo.md` |
| Falas, manual, quiz | `jogo/js/dados.js` (código) > `contexto/04_*.md` e `05_*.md` |
| Mídias e tratamento | `ferramentas/processar_midias.py` > `contexto/07_midias_e_pipeline.md` |
| Por que algo foi decidido | `contexto/10_historico_de_decisoes.md` |
| Mídias do Gustavo, Figma, direção de arte, checklist da nota | `contexto/11_checklist_e_direcao_de_arte.md` |
| Pixel art do amigo (especificação) | `contexto/12_guia_do_artista_pixel.md` e `arte/` (paleta) |
| História, mundo, personagens, finais (v2) | `contexto/13_mundo_e_roteiro.md` |
| Como implementar a v2 (2 dias, kanban, ranking) | `contexto/14_especificacao_v2_intensivo.md` |
| Componentes de interface (HUD) | `contexto/15_kit_de_hud.md` (SVGs do Gustavo em `midias_brutas/figma/hud/`) |

Quando o código e um arquivo de contexto discordarem, **o código manda**; avise o Gustavo e atualize o contexto.

## Regras invioláveis

1. **Nunca gerar mídia com IA** (imagem, desenho, SVG decorativo, foto, som, voz, música, vídeo) para entrar no jogo, no relatório ou nos slides como se fosse do Gustavo. O enunciado exige material original dele. Código, placeholders de teste claramente provisórios e gráficos de interface simples já existentes são permitidos.
2. Robô ou logo **vetoriais** (SVG do Figma, feitos por ele). Pixel art do Aseprite conta como **matricial**.
3. Em documentos, o Claude/IA aparece só como **"apoio na programação"**. Escrever "por mim", nunca "pelo aluno".
4. **Não inventar fatos** no relatório ou nos slides: como cada mídia foi feita, equipamento, ferramenta, problema. Se não souber, deixe `______` e pergunte.
5. **Não aumentar o escopo.** Ideia nova vai para "Fora da demo" em `contexto/03_escopo_do_jogo.md`. Não mexer em `dados.js` (conteúdo) sem pedido explícito; o conteúdo segue os slides da disciplina.
6. O quiz precisa continuar com: banco ≥ 15 (hoje 30), sorteio ≥ 5 (hoje 10) diferente a cada partida, percentual no fim.
7. Godot: para a apresentação precisa de um `.exe` exportado e testado em outro PC (export templates instalados). O `.exe` não vai para o GitHub (passa de 100 MB): exportar de novo em cada PC.
8. Não editar à mão `jogo/js/manifesto.js` e `jogo/js/trilha_midi.js` (gerados pelo script).
9. Nunca apagar nem sobrescrever nada em `midias_brutas/` (é o "material não editado" da entrega). Desde 03/12 ela, `midias_editadas/`, `relatorio_imagens/` e `entrega/` ficam só no PC e no Drive, fora do GitHub.
10. Não colocar e-mails pessoais nem dados privados em arquivos.
11. **Pixel art do amigo do Gustavo** (artista de fora do grupo, Aseprite) é só para o jogo continuar depois da nota. Não conta como mídia; se entrar no que for entregue, vai nos créditos e no relatório como arte de apoio de terceiro.
12. Direção de arte: mundo em pixel art 320 × 180 ×4, interface em vetor, paleta única de 18 cores e grade de 4 px (ver `.claude/rules/60-direcao-de-arte.md`).

## Antes de dizer "funciona"

- Script de mídias: rodar e conferir que `jogo/js/manifesto.js` listou as mídias esperadas.
- Godot: `powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1` precisa terminar com `PASSOU` e sem `SCRIPT ERROR`. Ele roda dois testes no Godot de verdade: `--teste` (joga os 2 dias, confere os 3 finais e a tecla P) e `--teste-erros` (`jogo_godot/scripts/teste_erros.gd`: erra de propósito em cada tarefa e nível, clica antes da hora, sai e volta, salva e carrega, cliques aleatórios; grava o que o jogo respondeu em `<capturas>/erros/feedback_erros.txt`). Alternativa: Godot MCP (`run_project` → `get_debug_output` → `stop_project`). Sem execução, diga "não testado".
- Sintaxe não é teste. Se não conseguiu executar, diga exatamente o que não foi verificado.

## Estilo de trabalho com o Gustavo

- Ele tem pouco tempo: respostas curtas, passo a passo numerado, um comando por vez quando for no terminal dele (Windows).
- Ele está aprendendo Godot do zero; explique o mínimo necessário.
- Antes de uma mudança grande (migrar para Godot, mexer no conteúdo, trocar ferramenta), confirme com ele.
- Ao mudar uma decisão, atualize o arquivo de `contexto/` correspondente e acrescente uma linha em `contexto/10_historico_de_decisoes.md`.
