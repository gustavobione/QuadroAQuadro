# 01 · Enunciado e requisitos

Resumo do enunciado do trabalho "Protótipo de Sistema Multimídia" (Unidade 2). O PDF original do professor e o modelo da proposta foram enviados separadamente pelo Gustavo; em caso de dúvida, **o PDF manda**.

## O que o enunciado pede

1. **Proposta**: grupo de no máximo 5 alunos (o Gustavo faz sozinho), nome completo e matrícula, temas numerados de 1 a 4 por preferência, resumo (o que será feito, recursos, funcionalidades) e softwares/ferramentas. **Já enviada.**
2. **Software educacional** sobre o tema que o professor definir. Temas: Animação; Vídeo digital; Áudio digital; Música e voz sintetizadas para sistemas multimídia. Ordem do Gustavo: **1º Animação**, 2º Vídeo, 3º Áudio, 4º Música.
3. **Interação não-linear**: o usuário escolhe a ordem do conteúdo, como no Material Didático Interativo das disciplinas DOL/EAD. Feito com linguagem de programação ou ferramenta de autoria (não só PowerPoint).
4. **As 6 mídias, todas originais, produzidas pelo aluno**: imagem matricial, imagem vetorial, áudio digitalizado, música MIDI, vídeo, animação.
5. **Quiz**: no mínimo 5 perguntas sorteadas de um banco de no mínimo 15, sorteio diferente a cada execução, **percentual de acerto no final**.
6. **Entrega no Drive**: material **editado e não editado** (brutos), **relatório técnico em PDF e também em documento de texto**, e **slides em PowerPoint**, tudo solto (sem compactar).
7. **Relatório técnico** com: versão revisada da proposta, problemas encontrados, técnicas utilizadas, equipamentos de captura, softwares, código-fonte e o material antes e depois do tratamento.
8. **Apresentação**: até 15 minutos, mostrando como cada mídia foi produzida, o protótipo funcionando ao vivo e um PowerPoint que resume o relatório. Recursos especiais (caixa de som, HDMI) precisam ser pedidos antes. Prazo: até a aula anterior à prova.

## Onde cada requisito é cumprido

| Requisito | Onde está | Situação |
| --- | --- | --- |
| Tema Animação | Todo o jogo; manual alinhado aos slides da disciplina | Pronto |
| Não-linear | Mesa de trabalho (hub): Stop Motion, FPS, Manual, TV e Elevador em qualquer ordem, refazíveis; manual sempre aberto | Pronto |
| Autoria com programação | HTML5 + CSS + JavaScript (`jogo/`) | Pronto |
| Imagem matricial | 12 fotos do stop motion (minigame, flipbook da tela inicial, página 3 do manual) | Falta captar |
| Imagem vetorial | Robô Quadrinho e logo em SVG (Figma) | Falta desenhar (hoje há um robô SVG provisório feito em código) |
| Áudio digitalizado | 6 falas do robô (com efeito robótico) + 4 efeitos | Falta gravar |
| Música MIDI | `trilha.mid` lida e sintetizada pelo jogo (`midi.js`) | Falta compor |
| Vídeo | TV da mesa: bastidores da produção | Falta gravar |
| Animação | Stop motion quadro a quadro; animações CSS (robô, carimbos, botões); bola do FPS em Canvas | Código pronto; stop motion depende das fotos |
| Quiz 5 de 15 com % | 10 sorteadas de 30, com pelo menos 1 de Stop Motion e 1 de FPS; % e 3 finais | Pronto |
| Brutos e editados | `midias_brutas/` e `midias_editadas/` (o script gera as editadas) | Depende das mídias |
| Antes e depois | `relatorio_imagens/` (gerado pelo script): foto, 12 quadros, formas de onda, quadro do vídeo | Depende das mídias |
| Relatório PDF + texto | `ferramentas/gerar_relatorio.py` → .docx → PDF | Gerador pronto |
| Slides PowerPoint | `ferramentas/gerar_slides.js` → .pptx (13 slides com notas) | Gerador pronto |
| Apresentação 15 min | Notas dos slides + roteiro da demo no slide 13 | Pronto para a amiga ensaiar |

## Checklist do dia da entrega

- [ ] As 6 mídias reais no jogo; nenhuma provisória aparecendo
- [ ] Jogo abre com dois cliques no `index.html`, no Chrome e no Edge, sem internet
- [ ] Quiz sorteia perguntas diferentes a cada partida e mostra o percentual
- [ ] `midias_brutas/` com os originais do celular, sem edição
- [ ] `midias_editadas/` com as versões tratadas
- [ ] Relatório em **.pdf** e em **.docx** (ou Google Docs) com as 9 seções + referências + anexos
- [ ] Slides em **.pptx**
- [ ] Drive organizado, nada compactado
- [ ] Turma e modelo do celular preenchidos no relatório
