# 02 · Proposta enviada ao professor

Arquivo: `SM_Trabalho_Proposta_Prototipo_v2_Gustavo_Bione.docx` (versão final, enviada em novembro/2026). Abaixo o texto preenchido, na íntegra.

---

**Integrante:** Gustavo Teixeira Bione – 01250733

**Temas (ordem de preferência):** 1 Animação como recurso para sistemas multimídia · 2 Vídeo digital · 3 Áudio digital · 4 Música e voz sintetizadas

**Resumo do protótipo**

Nome do jogo: Quadro a Quadro.

O protótipo será um software educacional em formato de jogo 2D do tipo point-and-click, voltado ao ensino de Animação como recurso para Sistemas Multimídia (1ª opção de tema) e ambientado no setor de animação de um estúdio de jogos. O jogador assume o papel de um estagiário em sua primeira semana: a gerente deixa tarefas de treinamento na sua mesa e um robô assistente explica os conceitos de forma leve e bem-humorada. Ao concluir as tarefas, a gerente aplica uma avaliação surpresa para decidir se o estagiário está apto a ser contratado.

Interação não-linear: a partir da mesa de trabalho (tela central), o usuário escolhe livremente a ordem dos minigames, pode refazê-los quantas vezes quiser e consulta o Manual do Estagiário a qualquer momento.

Recursos e funcionalidades:

- Minigame "Stop Motion": ordenar os quadros de uma animação em stop motion (sequência de quadros e ilusão de movimento).
- Minigame "FPS": ajustar a taxa de quadros (6, 12 e 24 fps) até a cena ficar fluida.
- Outros minigames ainda em ideação, para abranger os demais conteúdos da área de Animação, como keyframes e interpolação, princípios da animação (easing, comprimir e esticar, antecipação) e formatos de animação usados em sistemas multimídia.
- Em cada minigame, o jogador avalia entregas de teste carimbando "aprovado" ou "devolvido" e aponta o erro de animação.
- Manual do Estagiário com 7 páginas de conteúdo: ilusão de movimento, brinquedos ópticos, quadro a quadro e stop motion, FPS, keyframes e interpolação, princípios da animação e animação em sistemas multimídia.
- TV da mesa com o vídeo de bastidores da produção do protótipo.
- Painel do elevador com módulos futuros bloqueados (áudio, vídeo e música), indicando a expansão do jogo completo.
- Quiz interativo: avaliação surpresa com 10 perguntas sorteadas a cada execução, a partir de um banco de 30, com alternativas embaralhadas, imagens e efeitos sonoros. Ao final, o sistema exibe o percentual de acerto e um final diferente conforme o desempenho, com a opção de refazer com novo sorteio.

Mídias utilizadas (todas produzidas por mim):

- Imagens matriciais: fotografias dos quadros do stop motion e dos bastidores, tratadas digitalmente.
- Imagens vetoriais: personagens (gerente e robô), cenários, ícones e interface.
- Áudio digitalizado: narração e falas gravadas por mim (com efeito robótico na voz do robô) e efeitos sonoros gravados, com tratamento de ruído.
- Música (MIDI): trilha sonora composta por mim e executada no jogo a partir do arquivo MIDI.
- Vídeo: vídeo de bastidores mostrando a produção das mídias.
- Animação: stop motion quadro a quadro, animações por keyframes e interpolação no motor do jogo e animações da interface.

Todo o material bruto (não editado) e editado será preservado para a entrega e para o relatório técnico. Caso seja atribuído outro tema, a mesma estrutura será mantida, mudando o setor do estúdio (vídeo, áudio ou música) e o conteúdo dos minigames e do quiz.

**Software e ferramentas**

- Godot Engine 4 (GDScript): desenvolvimento do jogo; addon Godot MIDI Player para executar o arquivo MIDI.
- Figma: imagens vetoriais (personagens, cenários e interface) e tratamento das imagens matriciais.
- Audacity: gravação e edição do áudio.
- MuseScore 4: composição da música em MIDI.
- CapCut: edição do vídeo.
- FFmpeg: conversão do vídeo final para Ogg Theora (.ogv), formato aceito pelo Godot.
- OBS Studio: gravação da tela e da webcam do PC durante a produção, para o vídeo de bastidores.
- Equipamentos de captura: câmera do celular com tripé (fotos do stop motion), webcam e microfone do PC.
- Google Docs, Google Slides e Google Drive: relatório técnico, apresentação e entrega.
- Claude (assistente de IA): apoio à programação e a dúvidas sobre o Godot.

---

## O que mudou depois (vai na seção 1 do relatório, "Versão revisada da proposta")

| Item | Proposta enviada | Versão atual (HTML) | Motivo |
| --- | --- | --- | --- |
| Plataforma | Godot 4 (GDScript) | HTML5, CSS e JavaScript | Prazo curto; abre em qualquer PC sem instalar; o navegador toca vídeo, áudio e SVG |
| Música MIDI | Addon Godot MIDI Player | Leitor de MIDI e sintetizador próprios (Web Audio API) | O navegador não toca MIDI |
| Minigames | Stop Motion, FPS e outros em ideação | Stop Motion e FPS, cada um com revisão por carimbo | Escopo enxuto; o resto do conteúdo está no manual |
| Personagens | Gerente e robô | Só o robô Quadrinho; a gerente é citada | Menos desenhos |
| Manual | Ilusão de movimento, brinquedos ópticos, keyframes, princípios… | 7 páginas alinhadas aos slides da disciplina (definição, técnicas, convencional e stop motion, FPS e tempo real, assistida por computador, 2D e 3D, aplicações) | O quiz e o manual seguem o que o professor ensinou |
| Ferramentas | Figma, Audacity, MuseScore, CapCut, FFmpeg, OBS | Figma, Signal (editor MIDI no navegador), Python + Pillow e FFmpeg | Tratamento automatizado por script, com antes e depois registrado |
| Quiz | 10 de 30 | 10 de 30 com % e 3 finais | Mantido |

Se o Gustavo voltar para o Godot, a linha "Plataforma" some e a linha "Música MIDI" vira "sintetizador próprio em GDScript" (o addon não pôde ser baixado). Atualizar o `gerar_relatorio.py` e o `gerar_slides.js` nesse caso.
