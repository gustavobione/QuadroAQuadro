> **Godot (29/11, noite):** as 7 páginas de teoria e as 30 perguntas abaixo **não mudaram**. Foram acrescentados em `dados.js`: tópicos "Como fazer" com exemplo e "Por trás da tarefa" (`AJUDA`), tutorial do Quadrinho (`TUTORIAL`), "Você sabia?" (`VOCE_SABIA`), pedidos de clientes (`PEDIDOS`) e onde cada pergunta é ensinada (`QUIZ_FONTES`, tabela na seção 6 de `16_plano_minigames_e_ensino.md`). Tudo tirado do próprio manual de teoria.

> **v2 (29/11):** o jogo agora é o intensivo de 2 dias. As falas 1 e 6 abaixo já estão no texto novo; o fluxo, os finais e as falas da gerente valem conforme `13_mundo_e_roteiro.md` e `03_escopo_do_jogo.md` (o que aqui fala de Beto/Ana/Carla/Davi, "mais uma semana" ou "o robô fica com a vaga" é da v1).

# 05 · Manual do Estagiário e banco do quiz

> Gerado a partir de `jogo/js/dados.js` em 29/11/2026. **A fonte de verdade é sempre o `dados.js`**: se mudar lá, regenere este arquivo. A aba "Banco do quiz" do documento do Claude é uma versão antiga; não use.

Conteúdo alinhado aos slides da disciplina: *A Animação*, *Animação Digital* e *Animação Assistida por Computador* (prof. L. R. França Neto), e ao livro PAULA FILHO, W. P. *Multimídia: Conceitos e Aplicações*, LTC, 2000.

## Regras do quiz (implementadas em `jogo.js`, função `quizIniciar`)

- Banco: **30 perguntas** de múltipla escolha, 4 alternativas cada (1 certa + 3 erradas), embaralhadas a cada exibição.
- Por partida: **10 perguntas sorteadas**, com pelo menos 1 da categoria `stopmotion` e 1 da `fps`.
- Retorno imediato (verde/vermelho + resposta certa) e sons `sfx_acerto` / `sfx_erro`.
- Fim: percentual de acerto e 3 finais: **≥ 70%** "Contratado!" · **50–69%** "Mais uma semana de treinamento" · **< 50%** "O robô ficou com a vaga". Botão Refazer = novo sorteio.
- O enunciado exige no mínimo 5 de 15; temos 10 de 30.

Distribuição: Stop Motion 5 · FPS 6 · Manual 19.

## Falas do robô (`DADOS.FALAS`)

| Chave | Áudio | Texto |
| --- | --- | --- |
| `abertura` | fala_01 | Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro. |
| `stopmotion` | fala_02 | Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa. |
| `fps` | fala_03 | FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença. |
| `acerto` | fala_04 | Processando... aprovado! Você aprende rápido, para um humano. |
| `erro` | fala_05 | Erro detectado. Tente de novo. |
| `avaliacao` | fala_06 | Dia de avaliação! A gerente preparou as perguntas. Boa sorte. |
| `manual` | sem áudio | Este é o Manual do Estagiário. Consulte quando quiser, em qualquer ordem. Eu não conto para a gerente. |

## Manual do Estagiário (7 páginas, `DADOS.MANUAL`)

### 1. O que é animação

Animação é a técnica em que a ilusão de movimento é criada por uma série de imagens em quadros sucessivos, exibidas a uma certa taxa de quadros por segundo (no cinema, tipicamente 24).

Outra definição: é a geração de uma série de quadros em que cada quadro traz uma alteração em relação ao anterior.

Animação nem sempre é movimento: uma metamorfose (um objeto vira outro), uma mudança de cor ou de intensidade de luz também são animações.

### 2. Técnicas de animação

- Tradicional: quadro a quadro, desenhada à mão; processo lento e trabalhoso (Disney, Max Fleischer, Hanna-Barbera).
- Pixilation: stop motion com atores vivos, captados quadro a quadro.
- Animação na película: desenho direto no filme (Norman McLaren).
- Animação com areia: performance ao vivo sobre mesa de luz.
- Limited animation: animação simplificada e pobre em recursos, comum nas décadas de 60 e 70.
- Rotoscopia: desenhar ou animar por cima de um vídeo para reproduzir movimentos reais (Max Fleischer, patente de 1917).
- Stop motion: faz coisas estáticas terem movimento; grava, para, movimenta, grava...

### 3. Animação convencional e stop motion

Na animação convencional, o cenário é um desenho grande e só o que muda (os personagens) é redesenhado em folhas de celuloide transparente, colocadas por cima. Vários celuloides formam camadas de profundidade.

A 24 quadros por segundo, 1 minuto de animação exige 1.440 imagens.

No stop motion, fotografa-se um objeto real, movendo-o um pouco entre uma foto e outra. A câmera fica parada para que só o objeto se mova. Se um quadro sair de ordem, o movimento dá um pulo.

*Ilustração da página: quadros (quadros do stop motion)*

### 4. Quadros por segundo e tempo real

FPS (frames per second) ou qps é quantos quadros aparecem a cada segundo. O cinema usa 24 qps.

Mais quadros por segundo deixam o movimento mais suave, mas exigem mais imagens: 2 segundos a 12 qps são 24 quadros. Tocar uma animação de 12 qps a 24 qps sem quadros novos a deixa duas vezes mais rápida.

Animação em tempo real (real-time) é gerada pelo computador enquanto é exibida, como nos jogos. Ela precisa de pelo menos 15 quadros por segundo: abaixo disso, a ilusão de movimento contínuo falha.

O frame buffer usa dois buffers: um mostra o quadro atual enquanto o outro prepara o próximo, mantendo a taxa.

### 5. Animação assistida por computador

O computador entra como ferramenta do animador:

- Sistema de pintura: finaliza os desenhos com cor, iluminação e textura.
- Keyframe: o animador desenha só os quadros-chave e o computador gera os quadros intermediários (interpolação). Em 1974 saiu o primeiro filme que usou o computador para isso.
- Edição não-linear: clipes guardados no computador são editados em qualquer ordem, inclusive o áudio.
- Ferramentas de autoria: criam animações controladas e exibidas pelo computador.
- Câmeras digitais: captam desenhos, cenários e quadros de stop motion.
- Distribuição digital: vídeo em CD, DVD ou pela internet.

### 6. Animação 2D e 3D

2D: as cenas são feitas de objetos que são transladados, girados ou deformados um pouco a cada quadro. Morfos (morphing) transformam uma imagem em outra por interpolação.

3D: simula filmagens do mundo real e permite ver os objetos por todos os ângulos. O ciclo tem quatro etapas: modelagem, elaboração, coreografia e pós-produção. Na coreografia, as trajetórias entre quadros-chave são interpoladas por curvas cúbicas, para um movimento mais suave. A hierarquia de movimentos liga as partes do corpo (cintura, torso, braço, antebraço, mão).

Motion capture (mocap) captura movimentos reais com várias câmeras. Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador (CGI).

### 7. Aplicações da animação

- Televisão: títulos, logotipos, vinhetas e comerciais.
- Cinema: filmes animados, efeitos especiais e pós-produção.
- Software educativo: efeitos visuais e movimento facilitam o ensino, como neste jogo.
- Jogos: animações geradas em tempo real.
- Engenharia: simulações que mostram experimentos difíceis de fazer na prática.

Neste jogo, os botões que crescem e o robô flutuando são animações por interpolação geradas em tempo real; o stop motion foi fotografado quadro a quadro.

## Banco de 30 perguntas (`DADOS.QUIZ`)

A alternativa **em negrito** é a certa.

1. [Stop Motion] Segundo a definição clássica, o que é animação?
   - **A ilusão de movimento criada por uma série de imagens em quadros sucessivos**
   - A gravação contínua de uma cena real
   - Uma única imagem com muitas cores
   - Um som sincronizado com uma foto fixa
   - *Por quê (aparece depois da resposta):* Animação é a ilusão de movimento criada por imagens em quadros sucessivos, exibidas a uma taxa de quadros por segundo (no cinema, 24).
2. [Stop Motion] Como se faz um stop motion?
   - **Fotografa, para, movimenta o objeto um pouco e fotografa de novo**
   - Desenhando por cima de um vídeo
   - Filmando atores em tempo real
   - Gerando o objeto em 3D no computador
   - *Por quê (aparece depois da resposta):* No stop motion se grava, para, movimenta o objeto um pouco e grava de novo: cada foto é um quadro.
3. [Stop Motion] Se um quadro de uma animação estiver fora de ordem, o que acontece?
   - **O movimento dá um "pulo" estranho**
   - A animação fica mais lenta
   - O arquivo fica menor
   - Nada muda
   - *Por quê (aparece depois da resposta):* Cada quadro traz uma pequena mudança em relação ao anterior; fora de ordem, o objeto salta para outro lugar.
4. [Stop Motion] No stop motion, por que a câmera deve ficar parada entre as fotos?
   - **Para que só o objeto pareça se mover, sem a cena tremer**
   - Para economizar bateria
   - Para deixar as fotos mais coloridas
   - Para aumentar o FPS automaticamente
   - *Por quê (aparece depois da resposta):* Com a câmera parada, só o objeto muda de uma foto para outra; se a câmera mexe, a cena toda treme.
5. [Stop Motion] O que é pixilation?
   - **Stop motion com atores vivos, captados quadro a quadro**
   - Animação feita só com pixels
   - Desenho feito direto na película
   - Animação 3D com sensores no corpo
   - *Por quê (aparece depois da resposta):* Pixilation é o stop motion feito com atores vivos, captados quadro a quadro.
6. [FPS] Qual é a taxa de quadros típica do cinema?
   - **24 quadros por segundo**
   - 6 quadros por segundo
   - 10 quadros por segundo
   - 100 quadros por segundo
   - *Por quê (aparece depois da resposta):* O cinema usa tipicamente 24 quadros por segundo.
7. [FPS] A 24 quadros por segundo, quantas imagens são necessárias para 1 minuto de animação?
   - **1.440**
   - 24
   - 240
   - 2.400
   - *Por quê (aparece depois da resposta):* 60 segundos × 24 quadros por segundo = 1.440 imagens.
8. [FPS] Por que uma animação a 6 fps parece travada perto de uma a 24 fps?
   - **Tem menos quadros por segundo, então a mudança entre eles fica visível**
   - As cores são piores
   - O som atrasa
   - A imagem é menor
   - *Por quê (aparece depois da resposta):* Com menos quadros por segundo, a mudança de um quadro para o outro fica visível e o movimento parece travado.
9. [FPS] Segundo o material, qual é a taxa mínima para uma animação em tempo real parecer contínua?
   - **15 quadros por segundo**
   - 1 quadro por segundo
   - 5 quadros por segundo
   - 100 quadros por segundo
   - *Por quê (aparece depois da resposta):* Animação em tempo real precisa de pelo menos 15 quadros por segundo; abaixo disso, a ilusão de movimento contínuo falha.
10. [FPS] Uma animação de 2 segundos a 12 fps tem quantos quadros?
   - **24**
   - 12
   - 6
   - 48
   - *Por quê (aparece depois da resposta):* 2 segundos × 12 quadros por segundo = 24 quadros.
11. [FPS] Uma animação feita a 12 fps, tocada a 24 fps sem quadros novos:
   - **Fica duas vezes mais rápida**
   - Fica mais lenta
   - Ganha mais quadros
   - Não muda nada
   - *Por quê (aparece depois da resposta):* Os mesmos quadros passam em metade do tempo: 24 quadros a 24 qps duram 1 segundo, e não 2.
12. [Manual] O que é rotoscopia?
   - **Desenhar ou animar por cima de um vídeo para reproduzir movimentos reais**
   - Girar um cilindro com desenhos
   - Fotografar bonecos de massinha
   - Capturar movimentos com sensores
   - *Por quê (aparece depois da resposta):* Na rotoscopia se desenha ou anima por cima de um vídeo, para reproduzir movimentos reais.
13. [Manual] Quem foi o pioneiro da rotoscopia, com patente de 1917?
   - **Max Fleischer**
   - Norman McLaren
   - Walt Disney
   - Ilana Yahav
   - *Por quê (aparece depois da resposta):* Max Fleischer foi o pioneiro da rotoscopia, com patente de 1917.
14. [Manual] Qual animador ficou conhecido por desenhar direto na película do filme?
   - **Norman McLaren**
   - Max Fleischer
   - Ilana Yahav
   - Peter Gabriel
   - *Por quê (aparece depois da resposta):* Norman McLaren ficou conhecido pela animação na película: o desenho é feito direto no filme.
15. [Manual] O que é limited animation?
   - **Uma animação simplificada e pobre em recursos, comum nas décadas de 60 e 70**
   - Uma animação limitada a 15 quadros por segundo
   - Uma animação feita apenas em 3D
   - Uma animação proibida na televisão
   - *Por quê (aparece depois da resposta):* Limited animation é a animação simplificada e pobre em recursos, comum nas décadas de 60 e 70.
16. [Manual] Na animação convencional, o que é desenhado nas folhas de celuloide transparente?
   - **Só o que muda, como os personagens, por cima do cenário**
   - O cenário inteiro, de novo a cada quadro
   - A trilha sonora do filme
   - O roteiro das cenas
   - *Por quê (aparece depois da resposta):* O cenário é desenhado uma vez; só o que muda, como os personagens, é redesenhado nas folhas de celuloide transparente.
17. [Manual] Na animação assistida por computador, o que faz a ferramenta de keyframe?
   - **Gera os quadros intermediários entre os quadros-chave**
   - Pinta os desenhos com textura
   - Grava a trilha de áudio
   - Distribui o vídeo pela internet
   - *Por quê (aparece depois da resposta):* No keyframe, o animador desenha só os quadros-chave e o computador gera os quadros intermediários.
18. [Manual] O que é interpolação (tweening)?
   - **O computador calcula os quadros entre duas poses principais**
   - Juntar duas animações num arquivo
   - Deixar a animação em preto e branco
   - Repetir o mesmo quadro várias vezes
   - *Por quê (aparece depois da resposta):* Interpolação (tweening) é o computador calcular os quadros entre duas poses principais, os quadros-chave.
19. [Manual] Qual é a principal vantagem dos keyframes em relação ao quadro a quadro?
   - **Menos trabalho: o animador só define os quadros-chave**
   - Sempre fica mais bonito
   - Não precisa de computador
   - Dispensa a taxa de quadros
   - *Por quê (aparece depois da resposta):* O animador define só as poses principais e o computador faz o resto: é menos trabalho que desenhar quadro a quadro.
20. [Manual] Para que serve o sistema de pintura na animação assistida por computador?
   - **Finalizar os desenhos com cor, iluminação e textura**
   - Criar os quadros intermediários
   - Capturar movimentos de atores
   - Editar o áudio do filme
   - *Por quê (aparece depois da resposta):* O sistema de pintura finaliza os desenhos com cor, iluminação e textura.
21. [Manual] O que caracteriza a edição não-linear?
   - **Os clipes ficam no computador e podem ser editados em qualquer ordem**
   - A fita é editada do começo ao fim, em sequência
   - Cada quadro é desenhado à mão
   - Os quadros são impressos em papel
   - *Por quê (aparece depois da resposta):* Na edição não-linear, os clipes ficam no computador e podem ser editados em qualquer ordem, inclusive o áudio.
22. [Manual] Para que serve o frame buffer com dois buffers?
   - **Exibir um quadro enquanto o próximo é preparado, mantendo a taxa**
   - Comprimir o vídeo
   - Gravar o som da animação
   - Aumentar a resolução da imagem
   - *Por quê (aparece depois da resposta):* Com dois buffers, um mostra o quadro atual enquanto o outro prepara o próximo, mantendo a taxa de quadros.
23. [Manual] Na animação 2D por computador, os objetos da cena são:
   - **Transladados, girados ou deformados um pouco a cada quadro**
   - Modelados com volume e vistos de todos os ângulos
   - Filmados ao vivo com câmeras
   - Sempre fixos no lugar
   - *Por quê (aparece depois da resposta):* Na animação 2D, as cenas são objetos transladados, girados ou deformados um pouco a cada quadro.
24. [Manual] O que são morfos (morphing)?
   - **A transformação gradual de uma imagem em outra por interpolação**
   - A troca de FPS no meio do filme
   - Um corte seco entre duas cenas
   - A compressão do vídeo
   - *Por quê (aparece depois da resposta):* Morfos (morphing) transformam uma imagem em outra por interpolação, como o círculo azul que vira quadrado vermelho.
25. [Manual] Quais são as etapas do ciclo da animação tridimensional?
   - **Modelagem, elaboração, coreografia e pós-produção**
   - Roteiro, gravação, mixagem e venda
   - Captura, compressão, envio e download
   - Desenho, scanner, impressão e corte
   - *Por quê (aparece depois da resposta):* O ciclo da animação 3D tem quatro etapas: modelagem, elaboração, coreografia e pós-produção.
26. [Manual] Na coreografia 3D, como as trajetórias entre quadros-chave costumam ser interpoladas?
   - **Por curvas cúbicas, para um movimento mais suave**
   - Sempre por linhas retas
   - Por sorteio aleatório
   - Por tabelas de cores
   - *Por quê (aparece depois da resposta):* Na coreografia 3D, as trajetórias entre quadros-chave são interpoladas por curvas cúbicas, para um movimento mais suave.
27. [Manual] O que é motion capture (mocap)?
   - **Capturar movimentos reais com várias câmeras para animar personagens**
   - Desenhar por cima de um vídeo
   - Fotografar bonecos de massinha
   - Pintar direto na película
   - *Por quê (aparece depois da resposta):* Motion capture (mocap) captura movimentos reais com várias câmeras para animar personagens.
28. [Manual] O curta Luxo Jr. (Pixar, 1986) é um marco de qual tipo de animação?
   - **Animação 3D por computador (CGI)**
   - Rotoscopia
   - Animação com areia
   - Pixilation
   - *Por quê (aparece depois da resposta):* Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador (CGI).
29. [Manual] Qual destes exemplos é uma animação mesmo sem movimento?
   - **Um personagem que muda de cor, ficando vermelho de raiva**
   - Uma foto impressa
   - Um texto parado na tela
   - Um arquivo de áudio
   - *Por quê (aparece depois da resposta):* Animação nem sempre é movimento: mudança de cor, de luz ou uma metamorfose também são animações.
30. [Manual] Qual destes é um exemplo de animação em tempo real (real-time)?
   - **Um jogo de computador**
   - Um filme de cinema já gravado
   - Um flipbook de papel
   - Uma foto impressa
   - *Por quê (aparece depois da resposta):* Animação em tempo real é gerada pelo computador enquanto é exibida, como nos jogos.
