// Quadro a Quadro - textos do jogo (falas, manual e banco do quiz).
// Conteúdo alinhado aos materiais da disciplina Sistemas Multimídia
// (A Animação; Animação Digital; Animação Assistida por Computador).

window.DADOS = {
  ROBO: "Quadrinho",

  FALAS: {
    abertura:   { audio: "fala_01", texto: "Olá! Eu sou o Quadrinho, o robô assistente do estúdio. Bem-vindo à sua semana de treinamento. Escolha uma tarefa na mesa, na ordem que quiser." },
    stopmotion: { audio: "fala_02", texto: "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." },
    fps:        { audio: "fala_03", texto: "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." },
    acerto:     { audio: "fala_04", texto: "Processando... aprovado! Você aprende rápido, para um humano." },
    erro:       { audio: "fala_05", texto: "Erro detectado. Tente de novo." },
    avaliacao:  { audio: "fala_06", texto: "Avaliação surpresa! A gerente mandou dez perguntas. Boa sorte." },
    manual:     { audio: "",        texto: "Este é o Manual do Estagiário. Consulte quando quiser, em qualquer ordem. Eu não conto para a gerente." }
  },

  MANUAL: [
    { titulo: "1. O que é animação",
      texto: "Animação é a técnica em que a ilusão de movimento é criada por uma série de imagens em quadros sucessivos, exibidas a uma certa taxa de quadros por segundo (no cinema, tipicamente 24).\n\nOutra definição: é a geração de uma série de quadros em que cada quadro traz uma alteração em relação ao anterior.\n\nAnimação nem sempre é movimento: uma metamorfose (um objeto vira outro), uma mudança de cor ou de intensidade de luz também são animações." },
    { titulo: "2. Técnicas de animação",
      texto: "- Tradicional: quadro a quadro, desenhada à mão; processo lento e trabalhoso (Disney, Max Fleischer, Hanna-Barbera).\n- Pixilation: stop motion com atores vivos, captados quadro a quadro.\n- Animação na película: desenho direto no filme (Norman McLaren).\n- Animação com areia: performance ao vivo sobre mesa de luz.\n- Limited animation: animação simplificada e pobre em recursos, comum nas décadas de 60 e 70.\n- Rotoscopia: desenhar ou animar por cima de um vídeo para reproduzir movimentos reais (Max Fleischer, patente de 1917).\n- Stop motion: faz coisas estáticas terem movimento; grava, para, movimenta, grava..." },
    { titulo: "3. Animação convencional e stop motion",
      texto: "Na animação convencional, o cenário é um desenho grande e só o que muda (os personagens) é redesenhado em folhas de celuloide transparente, colocadas por cima. Vários celuloides formam camadas de profundidade.\n\nA 24 quadros por segundo, 1 minuto de animação exige 1.440 imagens.\n\nNo stop motion, fotografa-se um objeto real, movendo-o um pouco entre uma foto e outra. A câmera fica parada para que só o objeto se mova. Se um quadro sair de ordem, o movimento dá um pulo.",
      imagem: "quadros" },
    { titulo: "4. Quadros por segundo e tempo real",
      texto: "FPS (frames per second) ou qps é quantos quadros aparecem a cada segundo. O cinema usa 24 qps.\n\nMais quadros por segundo deixam o movimento mais suave, mas exigem mais imagens: 2 segundos a 12 qps são 24 quadros. Tocar uma animação de 12 qps a 24 qps sem quadros novos a deixa duas vezes mais rápida.\n\nAnimação em tempo real (real-time) é gerada pelo computador enquanto é exibida, como nos jogos. Ela precisa de pelo menos 15 quadros por segundo: abaixo disso, a ilusão de movimento contínuo falha.\n\nO frame buffer usa dois buffers: um mostra o quadro atual enquanto o outro prepara o próximo, mantendo a taxa." },
    { titulo: "5. Animação assistida por computador",
      texto: "O computador entra como ferramenta do animador:\n\n- Sistema de pintura: finaliza os desenhos com cor, iluminação e textura.\n- Keyframe: o animador desenha só os quadros-chave e o computador gera os quadros intermediários (interpolação). Em 1974 saiu o primeiro filme que usou o computador para isso.\n- Edição não-linear: clipes guardados no computador são editados em qualquer ordem, inclusive o áudio.\n- Ferramentas de autoria: criam animações controladas e exibidas pelo computador.\n- Câmeras digitais: captam desenhos, cenários e quadros de stop motion.\n- Distribuição digital: vídeo em CD, DVD ou pela internet." },
    { titulo: "6. Animação 2D e 3D",
      texto: "2D: as cenas são feitas de objetos que são transladados, girados ou deformados um pouco a cada quadro. Morfos (morphing) transformam uma imagem em outra por interpolação.\n\n3D: simula filmagens do mundo real e permite ver os objetos por todos os ângulos. O ciclo tem quatro etapas: modelagem, elaboração, coreografia e pós-produção. Na coreografia, as trajetórias entre quadros-chave são interpoladas por curvas cúbicas, para um movimento mais suave. A hierarquia de movimentos liga as partes do corpo (cintura, torso, braço, antebraço, mão).\n\nMotion capture (mocap) captura movimentos reais com várias câmeras. Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador (CGI)." },
    { titulo: "7. Aplicações da animação",
      texto: "- Televisão: títulos, logotipos, vinhetas e comerciais.\n- Cinema: filmes animados, efeitos especiais e pós-produção.\n- Software educativo: efeitos visuais e movimento facilitam o ensino, como neste jogo.\n- Jogos: animações geradas em tempo real.\n- Engenharia: simulações que mostram experimentos difíceis de fazer na prática.\n\nNeste jogo, os botões que crescem e o robô flutuando são animações por interpolação geradas em tempo real; o stop motion foi fotografado quadro a quadro." }
  ],

  QUIZ: [
    { cat: "stopmotion", p: "Segundo a definição clássica, o que é animação?", certa: "A ilusão de movimento criada por uma série de imagens em quadros sucessivos", erradas: ["A gravação contínua de uma cena real", "Uma única imagem com muitas cores", "Um som sincronizado com uma foto fixa"] },
    { cat: "stopmotion", p: "Como se faz um stop motion?", certa: "Fotografa, para, movimenta o objeto um pouco e fotografa de novo", erradas: ["Desenhando por cima de um vídeo", "Filmando atores em tempo real", "Gerando o objeto em 3D no computador"] },
    { cat: "stopmotion", p: "Se um quadro de uma animação estiver fora de ordem, o que acontece?", certa: "O movimento dá um \"pulo\" estranho", erradas: ["A animação fica mais lenta", "O arquivo fica menor", "Nada muda"] },
    { cat: "stopmotion", p: "No stop motion, por que a câmera deve ficar parada entre as fotos?", certa: "Para que só o objeto pareça se mover, sem a cena tremer", erradas: ["Para economizar bateria", "Para deixar as fotos mais coloridas", "Para aumentar o FPS automaticamente"] },
    { cat: "stopmotion", p: "O que é pixilation?", certa: "Stop motion com atores vivos, captados quadro a quadro", erradas: ["Animação feita só com pixels", "Desenho feito direto na película", "Animação 3D com sensores no corpo"] },
    { cat: "fps", p: "Qual é a taxa de quadros típica do cinema?", certa: "24 quadros por segundo", erradas: ["6 quadros por segundo", "10 quadros por segundo", "100 quadros por segundo"] },
    { cat: "fps", p: "A 24 quadros por segundo, quantas imagens são necessárias para 1 minuto de animação?", certa: "1.440", erradas: ["24", "240", "2.400"] },
    { cat: "fps", p: "Por que uma animação a 6 fps parece travada perto de uma a 24 fps?", certa: "Tem menos quadros por segundo, então a mudança entre eles fica visível", erradas: ["As cores são piores", "O som atrasa", "A imagem é menor"] },
    { cat: "fps", p: "Segundo o material, qual é a taxa mínima para uma animação em tempo real parecer contínua?", certa: "15 quadros por segundo", erradas: ["1 quadro por segundo", "5 quadros por segundo", "100 quadros por segundo"] },
    { cat: "fps", p: "Uma animação de 2 segundos a 12 fps tem quantos quadros?", certa: "24", erradas: ["12", "6", "48"] },
    { cat: "fps", p: "Uma animação feita a 12 fps, tocada a 24 fps sem quadros novos:", certa: "Fica duas vezes mais rápida", erradas: ["Fica mais lenta", "Ganha mais quadros", "Não muda nada"] },
    { cat: "manual", p: "O que é rotoscopia?", certa: "Desenhar ou animar por cima de um vídeo para reproduzir movimentos reais", erradas: ["Girar um cilindro com desenhos", "Fotografar bonecos de massinha", "Capturar movimentos com sensores"] },
    { cat: "manual", p: "Quem foi o pioneiro da rotoscopia, com patente de 1917?", certa: "Max Fleischer", erradas: ["Norman McLaren", "Walt Disney", "Ilana Yahav"] },
    { cat: "manual", p: "Qual animador ficou conhecido por desenhar direto na película do filme?", certa: "Norman McLaren", erradas: ["Max Fleischer", "Ilana Yahav", "Peter Gabriel"] },
    { cat: "manual", p: "O que é limited animation?", certa: "Uma animação simplificada e pobre em recursos, comum nas décadas de 60 e 70", erradas: ["Uma animação limitada a 15 quadros por segundo", "Uma animação feita apenas em 3D", "Uma animação proibida na televisão"] },
    { cat: "manual", p: "Na animação convencional, o que é desenhado nas folhas de celuloide transparente?", certa: "Só o que muda, como os personagens, por cima do cenário", erradas: ["O cenário inteiro, de novo a cada quadro", "A trilha sonora do filme", "O roteiro das cenas"] },
    { cat: "manual", p: "Na animação assistida por computador, o que faz a ferramenta de keyframe?", certa: "Gera os quadros intermediários entre os quadros-chave", erradas: ["Pinta os desenhos com textura", "Grava a trilha de áudio", "Distribui o vídeo pela internet"] },
    { cat: "manual", p: "O que é interpolação (tweening)?", certa: "O computador calcula os quadros entre duas poses principais", erradas: ["Juntar duas animações num arquivo", "Deixar a animação em preto e branco", "Repetir o mesmo quadro várias vezes"] },
    { cat: "manual", p: "Qual é a principal vantagem dos keyframes em relação ao quadro a quadro?", certa: "Menos trabalho: o animador só define os quadros-chave", erradas: ["Sempre fica mais bonito", "Não precisa de computador", "Dispensa a taxa de quadros"] },
    { cat: "manual", p: "Para que serve o sistema de pintura na animação assistida por computador?", certa: "Finalizar os desenhos com cor, iluminação e textura", erradas: ["Criar os quadros intermediários", "Capturar movimentos de atores", "Editar o áudio do filme"] },
    { cat: "manual", p: "O que caracteriza a edição não-linear?", certa: "Os clipes ficam no computador e podem ser editados em qualquer ordem", erradas: ["A fita é editada do começo ao fim, em sequência", "Cada quadro é desenhado à mão", "Os quadros são impressos em papel"] },
    { cat: "manual", p: "Para que serve o frame buffer com dois buffers?", certa: "Exibir um quadro enquanto o próximo é preparado, mantendo a taxa", erradas: ["Comprimir o vídeo", "Gravar o som da animação", "Aumentar a resolução da imagem"] },
    { cat: "manual", p: "Na animação 2D por computador, os objetos da cena são:", certa: "Transladados, girados ou deformados um pouco a cada quadro", erradas: ["Modelados com volume e vistos de todos os ângulos", "Filmados ao vivo com câmeras", "Sempre fixos no lugar"] },
    { cat: "manual", p: "O que são morfos (morphing)?", certa: "A transformação gradual de uma imagem em outra por interpolação", erradas: ["A troca de FPS no meio do filme", "Um corte seco entre duas cenas", "A compressão do vídeo"] },
    { cat: "manual", p: "Quais são as etapas do ciclo da animação tridimensional?", certa: "Modelagem, elaboração, coreografia e pós-produção", erradas: ["Roteiro, gravação, mixagem e venda", "Captura, compressão, envio e download", "Desenho, scanner, impressão e corte"] },
    { cat: "manual", p: "Na coreografia 3D, como as trajetórias entre quadros-chave costumam ser interpoladas?", certa: "Por curvas cúbicas, para um movimento mais suave", erradas: ["Sempre por linhas retas", "Por sorteio aleatório", "Por tabelas de cores"] },
    { cat: "manual", p: "O que é motion capture (mocap)?", certa: "Capturar movimentos reais com várias câmeras para animar personagens", erradas: ["Desenhar por cima de um vídeo", "Fotografar bonecos de massinha", "Pintar direto na película"] },
    { cat: "manual", p: "O curta Luxo Jr. (Pixar, 1986) é um marco de qual tipo de animação?", certa: "Animação 3D por computador (CGI)", erradas: ["Rotoscopia", "Animação com areia", "Pixilation"] },
    { cat: "manual", p: "Qual destes exemplos é uma animação mesmo sem movimento?", certa: "Um personagem que muda de cor, ficando vermelho de raiva", erradas: ["Uma foto impressa", "Um texto parado na tela", "Um arquivo de áudio"] },
    { cat: "manual", p: "Qual destes é um exemplo de animação em tempo real (real-time)?", certa: "Um jogo de computador", erradas: ["Um filme de cinema já gravado", "Um flipbook de papel", "Uma foto impressa"] }
  ]
};
