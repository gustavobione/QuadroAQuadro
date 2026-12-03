# 00 · Leia primeiro: Quadro a Quadro

Índice e estado do projeto em **29/11/2026**. Esta pasta junta tudo o que foi decidido na conversa do Claude (Cowork) entre 07/11 e 29/11, para continuar no Claude Code sem perder nada.

## Em uma frase

Jogo educativo **"Quadro a Quadro"** sobre *Animação como recurso para Sistemas Multimídia*: o jogador é um estagiário no setor de animação de um estúdio de jogos, o robô **Quadrinho** guia, no Godot há 8 tipos de tarefa no computador (stop motion, FPS, orçamento de quadros, celuloide, quadros-chave, pedidos de clientes) que ensinam tudo o que cai no quiz, manual com como fazer + teoria, vídeo de bastidores no computador, painel do elevador com setores trancados e uma avaliação surpresa (10 perguntas de 30) com percentual e 3 finais.

## Quem, quando, o quê

| Item | Valor |
| --- | --- |
| Aluno | Gustavo Teixeira Bione, matrícula 01250733, trabalho individual |
| Disciplina | Sistemas Multimídia, Unidade 2 (precisa tirar 10) |
| Entrega no Drive | **segunda, 30/11/2026** |
| Prova | 07/12/2026 |
| Apresentação | 15 min, feita pelo próprio Gustavo (precisa abrir em qualquer PC) |
| Turma | **falta confirmar** (NA ou NB) |
| Grupo | Gustavo Teixeira Bione (01250733) e Gabriela Caetano Correa (01701267). Ela saiu em 30/11 e voltou em 02/12 (falas gravadas do Quadrinho, pixel art do Quadrinho e do gerente) |
| Modelo do celular | **falta confirmar** (vai no relatório, item equipamentos) |

## Arquivos desta pasta

| Arquivo | Conteúdo |
| --- | --- |
| `00_LEIA_PRIMEIRO.md` | Este índice, estado e próximos passos |
| `01_enunciado_e_requisitos.md` | Requisitos do enunciado e onde cada um é cumprido |
| `02_proposta_enviada.md` | Texto da proposta enviada ao professor e o que mudou depois |
| `03_escopo_do_jogo.md` | Escopo fechado: telas, fluxo, regras, finais, o que está fora |
| `04_roteiro_e_dialogos.md` | Todas as falas e reações, tela por tela, e os caminhos possíveis |
| `05_manual_e_quiz.md` | As 7 páginas do manual e as 30 perguntas (gerado do `dados.js`) |
| `06_lista_de_producao.md` | Personagens, poses, expressões, cenários, HUD, itens e materiais por minigame |
| `07_midias_e_pipeline.md` | Como captar cada mídia, nomes e ordem dos arquivos, o que o script faz |
| `08_ferramentas_e_setup.md` | Ferramentas escolhidas, Claude Code, Godot e Godot MCP |
| `09_relatorio_e_slides.md` | Estrutura do relatório, roteiro dos 13 slides e como gerar |
| `10_historico_de_decisoes.md` | Linha do tempo das decisões e o porquê de cada uma |
| `11_checklist_e_direcao_de_arte.md` | Checklist das mídias do Gustavo, o que fazer no Figma, referências dos personagens, direção de arte com métricas de UX e checklist para tirar 10 |
| `12_guia_do_artista_pixel.md` | Especificação completa para o amigo pixel artist (estilo, paleta, personagens, cenários, objetos, formato de entrega) |
| `13_mundo_e_roteiro.md` | Worldbuilding e roteiro **v2**: intensivo de 2 dias, quadro kanban, retorno da gerente, avaliação final, ranking (top 2 de 4 é contratado), falas principais |
| `15_kit_de_hud.md` | Os 19 componentes de interface que o Gustavo desenha no Figma (tamanhos, estados, prioridade) e como o código usa |
| `14_especificacao_v2_intensivo.md` | Como implementar a v2 no HTML: estado, geração de cartões, dificuldade, retorno, ranking, finais, atalho de apresentação, critérios de pronto |
| `19_guia_trilha_bandlab.md` | Como compor a trilha MIDI no BandLab: vibe, referências, receita de 16 compassos, exportar .mid por trilha |
| `20_guia_personagens_e_logo.md` | Logo (vetor), Quadrinho (vetor) e gerente (pixel): paleta tirada do cenário, tamanhos, referências e ideias |
| `doc_brainstorm_completo.md` | Exportação do documento "Brainstorm do Protótipo" (planejamento antigo + atual; partes sobre Godot e MuseScore estão desatualizadas) |
| `doc_producao_e_roteiro.md` | Exportação da aba "Produção e roteiro" do mesmo documento |

Documento original no Claude: https://claude.ai/artifact/1we6rfSoV6vkdmt1HqSRJ9

## Estado atual

- [x] Proposta enviada ao professor (Godot no texto; a plataforma foi mantida)
- [x] **Jogo HTML completo** em `jogo/`, com imagens provisórias, testado ponta a ponta sem erros de console
- [x] **v2 (intensivo de 2 dias) implementada em 29/11** em `jogo/` e testada (`testar_jogo.js`: OK, sem erros); v1 guardada em `jogo_v1/`
- [x] Textos do relatório, dos slides e o mapa de navegação (`ferramentas/navegacao.png`) atualizados para a v2
- [x] Script `ferramentas/processar_midias.py` testado com mídias sintéticas
- [x] Geradores do relatório (`gerar_relatorio.py`) e dos slides (`gerar_slides.js`) prontos e testados
- [x] **Jogo Godot (v2) em `jogo_godot/`, 29/11 à noite:** porte completo do HTML v2 (kanban, 2 dias, retorno da gerente, avaliação 10 de 30, ranking, 3 finais, tecla P). Testado executando o Godot 4.7.2 de verdade (`ferramentas/testar_godot.ps1`): `FALHAS: []`, sem erros. Caminho das mídias (fotos, SVG, áudio, MIDI) testado com arquivos sintéticos numa cópia temporária; **vídeo .ogv não testado**
- [x] Relatório e slides reescritos para Godot como plataforma
- [ ] **Gustavo captar as mídias** (12 fotos, 10 áudios, 1 vídeo, robô + logo no Figma, 1 .mid) e copiar para `midias_brutas/`. Gravar as falas 1 e 6 **com o texto novo** (ver `06_lista_de_producao.md`)
- [x] Dependências instaladas em 29/11: FFmpeg, Pillow, python-docx, pptxgenjs, LibreOffice, export templates do Godot 4.7.2
- [x] Projeto no GitHub (privado): https://github.com/gustavobione/QuadroAQuadro; instalação em `README.md`
- [ ] **O que falta (mídias, informações, entrega): `17_checklists_para_completar.md`**
- [x] 30/11: fotos do stop motion, vídeo (time-lapse) e **áudio (5 efeitos, sem falas; digitação durante o texto)** no jogo. Faltam o SVG (logo + robô) e a trilha MIDI
- [x] **Godot: minigames novos, Quadrinho só no PC, cobertura do quiz** (`16_plano_minigames_e_ensino.md`)
- [x] **Godot: escritório + computador + corrigir entregas** (ver `03_escopo_do_jogo.md`, seção Godot); teste `ferramentas/testar_godot.ps1` passando
- [ ] Rodar o script de mídias, depois `ferramentas/copiar_midias_godot.py`, e conferir o jogo com as mídias reais
- [x] `entrega/QuadroAQuadro.exe` exportado e testado (o teste completo roda dentro do .exe; com mídias sintéticas, quadros, SVG, áudio e MIDI vão embutidos)
- [ ] Reexportar o .exe depois das mídias reais (Godot → Projeto → Exportar, ou `--export-release "Windows Desktop"`)
- [ ] Tirar as capturas (`ferramentas/testar_godot.ps1`) e gerar relatório (.docx + .pdf) e slides (.pptx)
- [ ] Organizar o Drive (sem compactar) e ensaiar com o roteiro dos slides

## Versão do jogo

- **Godot v2 (`jogo_godot/`, versão oficial):** intensivo de **2 dias** com quadro kanban, retorno da gerente na manhã do dia 2, Quadrinho como IA de apoio, avaliação final e ranking com 3 rivais (top 2 contratado). Tecla P = modo apresentação. Ver `03_escopo_do_jogo.md`. Conteúdo vem do `jogo/js/dados.js` via `node ferramentas/gerar_dados_godot.js` (não editar `dados.gd` à mão).
- **HTML (`jogo/`): abandonado em 30/11.** O jogo final é só Godot. `jogo/js/dados.js` continua sendo a fonte dos textos.
- **HTML v1 (`jogo_v1/`):** mesa com 5 cartões, 2 tarefas, quiz de 10/30, 3 finais por percentual. Reserva antiga.

## Plataforma: Godot (decidido em 29/11 à noite)

- O jogo foi feito em **Godot 4.7.2** (`jogo_godot/`), v2 (2 dias), e roda ponta a ponta sem erros. A versão HTML v2 (`jogo/`) é o **plano B**.
- Prazo-limite combinado: se até a manhã da entrega o Godot não estiver rodando ponta a ponta (dia 1, dia 2, avaliação, ranking) e exportado em `.exe`, entregar o HTML.

### Histórico da decisão (antes)

- **Recomendação: entregar o HTML**, que já está pronto e testado. Falta só trocar as mídias provisórias pelas reais.
- O Gustavo prefere Godot (é o que está na proposta). Migrar significa portar `jogo/js/jogo.js` e `dados.js` para `jogo_godot_rascunho/` (rascunho de 28/11, escopo antigo, nunca executado), testar com o Godot MCP e exportar um `.exe`.
- Regra prática: só migrar se as mídias já estiverem prontas e sobrar tempo. Se o Godot travar, o HTML é o plano B e já está entregável.

## Próximos passos (em ordem)

1. Captar as mídias seguindo `07_midias_e_pipeline.md` (2 a 3 h). Instalar FFmpeg (`winget install Gyan.FFmpeg`) e as bibliotecas Python (`pip install -r ferramentas/requirements.txt`).
2. `python ferramentas/processar_midias.py .` e depois `python ferramentas/copiar_midias_godot.py` na raiz do projeto.
3. Rodar `ferramentas/testar_godot.ps1` e jogar no Godot (F5); tecla P pula para o dia 2 ou a avaliação.
4. Instalar os export templates (Godot → Editor → Gerenciar modelos de exportação → Baixar) e exportar o .exe (Projeto → Exportar → Windows Desktop). Testar o .exe.
5. Informar turma e modelo do celular em `ferramentas/cfg.json`.
6. Gerar capturas, relatório e slides (`09_relatorio_e_slides.md`).
7. Converter o relatório para PDF; subir tudo no Drive solto; ensaiar com as notas dos slides.

## Arte

- Direção de arte definida: mundo em pixel art (320 × 180 ×4), interface em vetor, paleta de 18 cores em `arte/`, grade de 4 px.
- Um amigo do Gustavo (artista de fora do grupo) vai fazer a pixel art no Aseprite para o jogo continuar depois da nota. Guia dele: https://claude.ai/artifact/PvpoGjPSr5HukzgquAdiez
- Para a entrega de 30/11 o Gustavo faz no Figma só o logo (obrigatório) e o Quadrinho (recomendado).
- Ajustes de contraste aplicados no Godot: texto escuro em botões laranja/verdes, bordas 4 px, cantos 8/16, manual em 20 px (no HTML continuam pendentes).
- Kit de HUD (`15_kit_de_hud.md`): itens de prioridade A **implementados no Godot** em 29/11 (barra de lote, meta de qualidade 70%, selos 100%/CORRIGIDO!, carimbo 400 × 140, cartão de avaliação, cabeçalho de coluna, diálogo 860 × 240). Quando chegarem os SVGs do Figma em `midias_brutas/figma/hud/`, conferir medidas e cores.

## Regras que não podem ser quebradas

1. **Nenhuma mídia gerada por IA.** Fotos, sons, música, vídeo e desenhos são do Gustavo. A IA só programa e faz ajustes técnicos.
2. Robô ou logo têm que continuar **vetoriais** (SVG do Figma). Pixel art do Aseprite conta como imagem **matricial**.
3. No relatório e nos slides, o Claude aparece só como **"apoio na programação"**.
4. Escrever "por mim", nunca "pelo aluno".
5. Uma ferramenta por tarefa; Google (Docs, Slides, Drive) em vez de Microsoft.
6. Não colocar e-mails pessoais em documentos.
