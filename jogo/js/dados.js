// Quadro a Quadro - textos do jogo (falas, manual e banco do quiz).
// Conteúdo alinhado aos materiais da disciplina Sistemas Multimídia
// (A Animação; Animação Digital; Animação Assistida por Computador).

window.DADOS = {
  ROBO: "Quadrinho",

  FALAS: {
    abertura:   { audio: "fala_abertura", texto: "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." },
    stopmotion: { audio: "fala_stopmotion", texto: "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." },
    fps:        { audio: "fala_fps", texto: "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." },
    acerto:     { audio: "fala_aprovado", texto: "Processando... aprovado! Você aprende rápido, para um humano." },
    erro:       { audio: "fala_erro", texto: "Erro detectado. Tente de novo." },
    avaliacao:  { audio: "fala_avaliacao", texto: "Dia de avaliação! O gerente preparou as perguntas. Boa sorte." },
    manual:     { audio: "fala_manual", texto: "Este é o Manual do Estagiário. Consulte quando quiser, em qualquer ordem. Eu não conto para o gerente." },
    // v2 (intensivo de 2 dias): falas do Quadrinho só em texto
    dica:       { audio: "",        texto: "Pesquisei para você: a resposta está na página {n} do manual. Abri ela aí." },
    fimDia:     { audio: "",        texto: "Quadro limpo! Dia {d} concluído. Até amanhã." },
    contratado: { audio: "fala_contratado", texto: "Contratado! O gerente gostou do que viu. Bem-vindo à equipe de animação!" },
    consolo:    { audio: "",        texto: "Da próxima vez, pergunte mais para mim." },
    // Godot: o Quadrinho só existe dentro do computador
    definicao:  { audio: "",        texto: "Antes de tudo, a definição clássica: animação é a ilusão de movimento criada por uma série de imagens em quadros sucessivos, exibidas a uma certa taxa de quadros por segundo." },
    sempreManual: { audio: "",      texto: "Se travar, consulte o Manual: tem o passo a passo, um exemplo e a teoria." }
  },

  // ---------------------------------------------------------------- v2: intensivo
  // História e falas: contexto/13_mundo_e_roteiro.md · regras: contexto/14_especificacao_v2_intensivo.md

  GERENTE: "Henrique Reynaud",

  FALAS_GERENTE: {
    chegada: "Bem-vindo ao intensivo do Lanterna Mágica. São 2 dias, 4 candidatos e 2 vagas. Hoje e amanhã você recebe tarefas no quadro, e eu reviso tudo à noite. No fim de amanhã tem a avaliação final.",
    ia: "No seu computador mora o Quadrinho, a IA do estúdio. Pode usar para pesquisar e para te ajudar nas tarefas. Só não esqueça que quem assina a entrega é você.",
    manha100: "Revisei tudo o que você fez ontem: {n} de {n} corretas. Excelente. Continue assim.",
    manha70: "Revisei suas entregas de ontem: {x} de {n} corretas. Bom trabalho, continue assim.",
    manha40: "{x} de {n} corretas ontem. Dá para melhorar: revise no manual a parte de {tema}.",
    manha0: "Só {x} de {n} corretas. Use o Quadrinho para pesquisar antes de entregar. Amanhã quero ver melhora.",
    usouIA: "Vi que você usou a IA para pesquisar. É para isso que ela serve.",
    naoUsouIA: "O Quadrinho está aí para ajudar; use quando precisar.",
    contratado: "Você está entre os dois melhores. Bem-vindo ao Lanterna Mágica.",
    espera: "Ficou muito perto. Se abrir outra vaga, eu te chamo.",
    naoFoi: "Revise o manual e tente o próximo intensivo."
  },

  // Os outros candidatos: só aparecem no ranking (nota = base ± 5, sorteada a cada avaliação).
  RIVAIS: [
    { nome: "Bia", base: 85 },
    { nome: "Léo", base: 68 },
    { nome: "Rafa", base: 52 }
  ],
  VAGAS: 2,

  // Tabela de dias. "sm" = um cartão de Stop Motion; "fps" = um de FPS (o jogo prefere tipos que ainda não apareceram).
  // nivel: dificuldade de cada cartão, na ordem em que aparecem no quadro.
  DIAS: [
    { fixos: ["montar_sm", "ajustar_fps"], extras: 1, extrasDe: ["revisar_sm", "revisar_fps"], nivel: ["facil", "medio", "medio"] },
    { fixos: ["sm", "fps"], extras: 1, extrasDe: ["montar_sm", "revisar_sm", "ajustar_fps", "revisar_fps"], nivel: ["dificil", "dificil", "dificil"], avaliacaoFinal: true }
  ],

  // Dias da versão Godot (contexto/16_plano_minigames_e_ensino.md): cartões fixos, para que todo o conteúdo
  // do quiz seja ensinado. "revisao" = sorteia Corrigir stop motion ou Corrigir FPS.
  DIAS_GODOT: [
    { cartoes: ["montar_sm", "ajustar_fps", "pedidos_tecnicas", "orcamento"], nivel: ["facil", "medio", "medio", "medio"] },
    { cartoes: ["revisao", "celuloide", "keyframe", "pedidos_computador"], nivel: ["dificil", "dificil", "dificil", "dificil"], avaliacaoFinal: true }
  ],

  // app/tema: usados só no Godot (nome do programa no computador e tema citado pelo gerente).
  CARTOES: {
    montar_sm:   { nome: "Montar stop motion", minigame: "sm",  revisao: false, app: "QuadroShop", tema: "stop motion" },
    revisar_sm:  { nome: "Revisar stop motion", minigame: "sm",  revisao: true, app: "QuadroShop", tema: "stop motion" },
    ajustar_fps: { nome: "Ajustar FPS",        minigame: "fps", revisao: false, app: "VelociPlayer", tema: "quadros por segundo" },
    revisar_fps: { nome: "Revisar FPS",        minigame: "fps", revisao: true, app: "VelociPlayer", tema: "quadros por segundo" },
    orcamento:   { nome: "Orçamento de quadros", minigame: "calc", revisao: true, app: "Calculadora de Quadros 98", tema: "quadros por segundo e tempo real" },
    celuloide:   { nome: "Animação em camadas", minigame: "cel", revisao: true, app: "CelFolha", tema: "animação convencional" },
    keyframe:    { nome: "Quadros-chave",       minigame: "key", revisao: true, app: "Interpola", tema: "quadros-chave e interpolação" },
    pedidos_tecnicas:   { nome: "Pedidos: técnicas",   minigame: "ped", revisao: false, app: "Pedidos.exe", tema: "técnicas de animação" },
    pedidos_computador: { nome: "Pedidos: computador", minigame: "ped", revisao: false, app: "Pedidos.exe", tema: "animação por computador" }
  },

  // Dica do Quadrinho por minigame e página do manual que ele abre (1 = primeira página).
  DICAS: {
    sm:  { pagina: 3, texto: "No stop motion, cada foto é um quadro e o objeto anda só um pouco de uma foto para a outra. Quadro fora de ordem, faltando ou repetido faz o movimento pular ou travar." },
    fps: { pagina: 4, texto: "O cinema usa 24 quadros por segundo; 12 é a metade. Em 24 fps a bola desliza, em 12 anda em passinhos e em 6 dá pulos." }
  },

  // Manual do computador (Godot): "como fazer" cada tarefa, com exemplo e a teoria por trás.
  // exemplo: demonstração desenhada pelo jogo; teoria: página do manual de teoria (1 = primeira).
  // passos: passo a passo de um exemplo resolvido (modal na 1ª vez da tarefa e seção do Manual);
  // carta: pedido de exemplo mostrado no modal quando não há demonstração desenhada.
  AJUDA: [
    { titulo: "O quadro kanban", exemplo: "", teoria: 0,
      texto: "O quadro na parede tem as tarefas do dia em três colunas: A fazer, Fazendo e Feito.\n\n- Clique no quadro e depois num cartão para levar a tarefa ao computador.\n- Pode sair no meio: o cartão fica em Fazendo, com o que você já fez guardado, e dá para começar outro.\n- Quando todos estiverem em Feito, use a seta Finalizar o dia, no canto de baixo à direita do escritório. No último dia ela leva à avaliação final.",
      porTras: "" },
    { titulo: "QuadroShop: montar stop motion", exemplo: "quadros", teoria: 3,
      passos: [
        "Exemplo: chegaram 6 fotos dos dados andando na mesa, embaralhadas, e mais uma de cabeça para baixo.",
        "Ache a foto do começo do movimento e clique nela: ela entra na casa 1. Depois clique na seguinte, e assim por diante.",
        "Errou a casa 3? Clique nela para tirar a foto, ou arraste a foto certa até lá: as outras se ajustam.",
        "A foto de cabeça para baixo fica de fora: no stop motion a câmera e a cena ficam iguais em todas as fotos.",
        "Com as 6 casas cheias, clique em Testar animação. Se os dados andam sem pular, está certo."
      ],
      texto: "As fotos do stop motion aparecem embaralhadas.\n\n- Clique nas fotos na ordem do movimento; elas vão para a linha do tempo.\n- Algumas fotos saíram estragadas (câmera mexida, cores invertidas, espelhada ou de cabeça para baixo): não use essas.\n- Clique numa casa vazia para escolher onde entra a próxima foto; clique numa foto da linha para tirar; arraste para trocar de lugar.\n- Desfazer tira a última; Limpar tira todas.\n- Testar animação toca a sequência a 8 quadros por segundo.\n- Vale a primeira vez que você testa a linha completa. Se errar, o QuadroShop marca o quadro fora de ordem e dá para corrigir.",
      porTras: "No stop motion, fotografa-se um objeto real: grava, para, movimenta um pouco, grava de novo. A câmera fica parada para que só o objeto pareça se mover. Cada foto é um quadro; se um quadro sair de ordem, o movimento dá um pulo." },
    { titulo: "QuadroShop: corrigir uma entrega", exemplo: "quadros", teoria: 1,
      passos: [
        "Exemplo: a entrega tem 9 quadros e, no meio, os dados voltam para trás e depois seguem.",
        "Passe o mouse nos quadros da linha do tempo: a lupa mostra o quadro grande com o anterior em transparência (papel vegetal). Onde os dois ficam longe um do outro, está o erro.",
        "Quadros 4 e 5 trocados? Clique no 4 e em Mover ▶.",
        "Quadro repetido: selecione e clique em Excluir quadro. Quadro faltando: selecione o anterior e clique no que falta, na Biblioteca.",
        "Teste de novo. Com o movimento contínuo, APROVAR."
      ],
      texto: "A equipe mandou uma animação pronta. Assista e veja se o movimento pula, volta ou trava.\n\n- Passe o mouse num quadro da linha do tempo: a lupa mostra ele ampliado, com o quadro anterior em transparência.\n- Clique num quadro da linha do tempo para selecionar.\n- ◀ Mover e Mover ▶ trocam o quadro de lugar (para desfazer uma troca).\n- Excluir tira um quadro repetido.\n- Na biblioteca ficam os quadros que não estão na linha: clique num para inserir depois do selecionado (para repor um quadro que falta).\n- Teste e, quando estiver certo, aprove. Aprovar uma entrega com erro conta como erro.",
      porTras: "Animação é a geração de uma série de quadros em que cada quadro traz uma alteração em relação ao anterior. Quadro trocado faz o objeto ir e voltar; quadro faltando faz ele saltar; quadro repetido faz ele travar." },
    { titulo: "VelociPlayer: ajustar FPS", exemplo: "fps", teoria: 4,
      passos: [
        "Exemplo: o cliente quer a animação em 12 fps.",
        "Clique em 12 fps: a bola atravessa a tela em 1 segundo, em 12 quadros. Em 6 ela dá pulos; em 24 desliza.",
        "Às vezes o pedido não diz o número: ele mostra a bola de referência do cliente. Troque a taxa até a sua bola andar igual à dela.",
        "Escolhida a taxa, clique em Confirmar resposta."
      ],
      texto: "O cliente pede uma taxa de quadros por segundo.\n\n- Escolha 6, 12 ou 24 fps e veja a bola atravessar a tela em 1 segundo.\n- Se o pedido mostrar uma bola de referência, compare: escolha a taxa em que a sua bola anda igual à do cliente.\n- Pedidos técnicos: padrão do cinema = 24 fps; metade do cinema = 12 fps; animação limitada = 6 fps.\n- Confirme a entrega quando a taxa for a pedida.",
      porTras: "FPS (frames per second) ou qps é quantos quadros aparecem a cada segundo. O cinema usa 24. Com menos quadros por segundo, a mudança entre um quadro e outro fica visível e a animação parece travada." },
    { titulo: "VelociPlayer: corrigir FPS", exemplo: "fps", teoria: 4,
      passos: [
        "Exemplo: a regra do cliente pede 24 fps e a bola da entrega anda aos pulos.",
        "Aos pulos é 6 fps; em passinhos, 12; deslizando, 24. Então a entrega está errada.",
        "Clique em Reexportar em 24 fps: a bola passa a deslizar.",
        "Agora sim, APROVAR. Se a entrega já estivesse certa, era só aprovar."
      ],
      texto: "A entrega toca sem mostrar a taxa. Compare com a regra do cliente.\n\n- Em 24 fps a bola desliza; em 12 anda em passinhos; em 6 dá pulos.\n- Se a taxa estiver errada, reexporte na taxa da regra.\n- Depois aprove. Aprovar com a taxa errada conta como erro.",
      porTras: "Taxa errada muda o ritmo: uma animação feita a 12 qps, tocada a 24 qps sem quadros novos, fica duas vezes mais rápida." },
    { titulo: "Calculadora de Quadros 98: orçamento", exemplo: "calc", teoria: 4,
      passos: [
        "Exemplo: animação de 3 segundos a 12 quadros por segundo. Quantas imagens precisamos fazer?",
        "Use a fórmula: imagens = segundos × quadros por segundo. Então 3 × 12 = 36 imagens.",
        "A equipe deixou 15 marcado? Está errado: ela somou 3 + 12. Clique em 36.",
        "Clique em Confirmar resposta. Para achar a duração, divida: 48 quadros ÷ 24 qps = 2 segundos."
      ],
      texto: "Cada pedido do lote pede uma conta.\n\n- Imagens = segundos × quadros por segundo.\n- Duração = quadros ÷ quadros por segundo.\n- Jogo (tempo real): aprove só com 15 quadros por segundo ou mais.\n- A equipe já deixou um valor marcado: confira e, se estiver errado, escolha o certo antes de confirmar.",
      porTras: "A 24 quadros por segundo, 1 minuto de animação exige 1.440 imagens (60 × 24). Animação em tempo real, como nos jogos, é gerada pelo computador enquanto é exibida e precisa de pelo menos 15 quadros por segundo; abaixo disso a ilusão de movimento contínuo falha. O frame buffer usa dois buffers: um mostra o quadro atual enquanto o outro prepara o próximo, mantendo a taxa." },
    { titulo: "CelFolha: animação em camadas", exemplo: "cel", teoria: 3,
      passos: [
        "Exemplo: a equipe desenhou o cenário de novo em todas as folhas.",
        "Clique em Testar e olhe a tira Quadro a quadro: a casa e a árvore tremem e mudam de cor, porque cada folha tem um cenário redesenhado à mão.",
        "Deixe o Cenário Desenhado só na Base e Vazio nas Folhas 1 a 4. O Personagem fica Desenhado nas 4 folhas e Vazio na Base.",
        "Teste de novo: o cenário fica parado e só o personagem anda. Então, APROVAR: as casas certas ficam verdes e as erradas vermelhas."
      ],
      texto: "Cada linha é uma camada: a Base (papel) fica embaixo e as Folhas de celuloide (transparentes) ficam por cima, uma por quadro.\n\n- Clique em cada casa para deixar Cenário e Personagem Desenhado ou Vazio.\n- O certo: cenário desenhado uma vez só, na Base; personagem em cada folha, sem cenário.\n- No teste e na tira Quadro a quadro: personagem desenhado na Base fica parado como um clone; cenário redesenhado em cada folha treme e muda de cor; folha sem personagem faz ele piscar.\n- Aprove quando estiver certo. Depois, as casas erradas ficam vermelhas.",
      porTras: "Na animação convencional, o cenário é um desenho grande e só o que muda (os personagens) é redesenhado em folhas de celuloide transparente, colocadas por cima. Vários celuloides formam camadas de profundidade." },
    { titulo: "Interpola: quadros-chave", exemplo: "key", teoria: 5,
      passos: [
        "Exemplo: a bola sai da esquerda e vai até a direita dando meia volta, acelerando no começo e freando no fim.",
        "Chave 1 (início): Esquerda, sem girar. Chave final (fim): Direita, meia volta. Cada botão tem um desenho da pose.",
        "Acelera e freia = Curva suave. Ritmo constante = Reta.",
        "Clique em Gerar intermediários: o computador faz os quadros do meio e a animação toca uma vez, parando no fim. Testar toca de novo.",
        "Se a bola fez o que o pedido diz, APROVAR."
      ],
      texto: "O pedido diz como o objeto começa e termina.\n\n- Escolha a pose da Chave 1 (início) e da chave final (fim). A equipe já deixou as chaves marcadas: confira cada uma.\n- Escolha o caminho: Reta (velocidade constante) ou Curva suave (acelera e freia).\n- Gerar intermediários: o computador cria os quadros entre as duas chaves. Sem eles, não há animação para testar.\n- A animação toca uma vez e para no quadro final; Testar toca de novo. Trocar uma opção para a animação.\n- Aprove quando estiver certo.",
      porTras: "Keyframe: o animador desenha só os quadros-chave e o computador gera os quadros intermediários (interpolação, ou tweening). É menos trabalho que desenhar quadro a quadro. Na animação 2D, os objetos são transladados, girados ou deformados um pouco a cada quadro; morfos (morphing) transformam uma imagem em outra por interpolação. Na coreografia 3D, as trajetórias entre quadros-chave são interpoladas por curvas cúbicas, para um movimento mais suave. E mudar de cor também é animação." },
    { titulo: "Pedidos.exe: técnicas de animação", exemplo: "", teoria: 2,
      carta: "Pedido de exemplo: \"Queremos que nossos amigos, de verdade, apareçam flutuando pelo parque, foto por foto.\"",
      passos: [
        "Exemplo: leia o pedido. Pessoas de verdade, foto por foto.",
        "Stop motion com atores vivos, captados quadro a quadro, é pixilation. Clique no carimbo Pixilation.",
        "Clique em Confirmar resposta. A faixa embaixo diz se você acertou, e o Quadrinho explica por quê."
      ],
      texto: "Chegam pedidos de clientes, um por vez.\n\n- Leia o pedido.\n- Carimbe a técnica que resolve o pedido.\n- O Quadrinho explica cada resposta.",
      porTras: "Pixilation: stop motion com atores vivos. Rotoscopia: desenhar ou animar por cima de um vídeo (Max Fleischer, patente de 1917). Animação na película: desenho direto no filme (Norman McLaren). Animação com areia: performance ao vivo sobre mesa de luz. Limited animation: simplificada e pobre em recursos, comum nas décadas de 60 e 70." },
    { titulo: "Pedidos.exe: animação por computador", exemplo: "", teoria: 6,
      carta: "Pedido de exemplo: \"Os desenhos do nosso curta estão só em linha. Falta a cor, a iluminação e a textura.\"",
      passos: [
        "Exemplo: leia o pedido. Os desenhos estão prontos, falta finalizar com cor, iluminação e textura.",
        "Quem finaliza com cor, iluminação e textura é o sistema de pintura. Clique nesse carimbo e em Confirmar resposta.",
        "Pedido de etapas: clique nas etapas na ordem; o número aparece no botão e clicar de novo tira. Se errar, os botões mostram a posição certa de cada etapa."
      ],
      texto: "Chegam pedidos de clientes, um por vez.\n\n- Leia o pedido.\n- Carimbe a ferramenta ou técnica que resolve o pedido.\n- Em pedidos de etapas, clique nas etapas na ordem certa.",
      porTras: "Sistema de pintura: finaliza os desenhos com cor, iluminação e textura. Edição não-linear: clipes guardados no computador, editados em qualquer ordem. Motion capture: captura movimentos reais com várias câmeras. O 3D tem quatro etapas: modelagem, elaboração, coreografia e pós-produção. Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador." },
    { titulo: "Carimbo e selos", exemplo: "", teoria: 0,
      texto: "- APROVADO: a entrega sai do computador para o cliente.\n- Selo 100%: a tarefa ficou certa de primeira (ou a entrega já estava certa).\n- Selo CORRIGIDO!: você consertou a entrega antes de aprovar.\n- A barra de meta mostra a qualidade; a meta do estúdio é 70%.",
      porTras: "" }
  ],
  AJUDA_POR_CARTAO: { montar_sm: 1, revisar_sm: 2, ajustar_fps: 3, revisar_fps: 4, orcamento: 5, celuloide: 6, keyframe: 7, pedidos_tecnicas: 8, pedidos_computador: 9 },

  // Tutorial do Quadrinho na primeira vez de cada tarefa (o passo 0, "abra o Manual", é do jogo).
  // alvo: nome do elemento da tela ou começo do texto do botão que ele destaca.
  TUTORIAL: {
    montar_sm: [
      { texto: "Estas são as fotos embaralhadas. Cada foto é um quadro. Clique nelas na ordem do movimento.", alvo: "Pilha" },
      { texto: "Elas entram aqui, na linha do tempo. Clique numa casa para escolher onde entra a próxima; clique numa foto da linha para tirar; arraste para trocar de lugar.", alvo: "Linha" },
      { texto: "Algumas fotos saíram estragadas: câmera mexida, cores invertidas, espelhada ou de cabeça para baixo. Não use essas! No stop motion a câmera e a cena ficam iguais.", alvo: "Pilha" },
      { texto: "Com a linha cheia, clique em Testar animação para ver tocando a 8 quadros por segundo.", alvo: "Testar animação" }
    ],
    revisar_sm: [
      { texto: "Esta é a entrega da equipe, tocando sem parar. Olhe se o movimento pula, volta ou trava.", alvo: "Player" },
      { texto: "Passe o mouse num quadro da linha do tempo: a lupa mostra ele grande, com o anterior em transparência. Clique para selecionar.", alvo: "Linha" },
      { texto: "◀ Mover e Mover ▶ trocam o quadro de lugar. Excluir tira um quadro repetido.", alvo: "◀ Mover" },
      { texto: "Falta um quadro? Ele está na Biblioteca: clique nele para inserir depois do selecionado.", alvo: "Biblioteca" },
      { texto: "Teste e, quando estiver certo, APROVAR.", alvo: "APROVAR" }
    ],
    ajustar_fps: [
      { texto: "Leia o pedido do cliente: ele diz a taxa de quadros por segundo, ou mostra uma bola de referência para você copiar.", alvo: "Pedido" },
      { texto: "A bola atravessa a tela em 1 segundo. Troque a taxa e compare: em 6 ela pula, em 12 anda em passinhos, em 24 desliza.", alvo: "6 fps" },
      { texto: "Escolhida a taxa do pedido, clique em Confirmar entrega.", alvo: "Confirmar entrega" }
    ],
    revisar_fps: [
      { texto: "A regra do cliente está aqui em cima.", alvo: "Pedido" },
      { texto: "A entrega toca sem dizer a taxa. Compare o jeito de a bola andar.", alvo: "Demo" },
      { texto: "Se estiver errada, reexporte na taxa da regra.", alvo: "Reexportar em 24 fps" },
      { texto: "Depois, APROVAR.", alvo: "APROVAR" }
    ],
    orcamento: [
      { texto: "Cada pedido pede uma conta. A fórmula está aqui: imagens = segundos × quadros por segundo.", alvo: "Formula" },
      { texto: "A equipe já deixou um valor marcado. Confira: se estiver errado, escolha o certo.", alvo: "Opcoes" },
      { texto: "Depois, Confirmar resposta. Cada bolinha embaixo é um pedido do lote.", alvo: "Confirmar" }
    ],
    celuloide: [
      { texto: "Aqui você vê o quadro montado: a Base embaixo e uma folha de celuloide transparente por cima.", alvo: "Cena" },
      { texto: "Cada linha é uma camada. Clique nas casas para deixar Cenário e Personagem Desenhado ou Vazio.", alvo: "Camadas" },
      { texto: "Aqui você conta os desenhos feitos à mão e vê os 4 quadros parados, lado a lado. Cenário tremendo ou personagem parado é erro.", alvo: "Contagem" },
      { texto: "Teste e aprove quando estiver certo.", alvo: "APROVAR" }
    ],
    keyframe: [
      { texto: "O pedido diz como o objeto começa e termina.", alvo: "Pedido" },
      { texto: "Confira a pose da chave de início e da chave final. A equipe já marcou as duas, mas pode ter errado uma.", alvo: "Chaves" },
      { texto: "Escolha o caminho: Reta, com velocidade constante, ou Curva suave, que acelera e freia.", alvo: "Curva suave" },
      { texto: "Clique em Gerar intermediários: o computador faz os quadros do meio e a animação toca uma vez.", alvo: "Gerar intermediários" },
      { texto: "Teste quantas vezes quiser e aprove. Cada bolinha embaixo é um pedido do lote.", alvo: "APROVAR" }
    ],
    pedidos_tecnicas: [
      { texto: "Leia o pedido do cliente.", alvo: "Carta" },
      { texto: "Carimbe a técnica que resolve o pedido e confirme. Eu explico cada resposta aqui.", alvo: "Carimbos" }
    ],
    pedidos_computador: [
      { texto: "Leia o pedido do cliente.", alvo: "Carta" },
      { texto: "Carimbe a ferramenta ou técnica certa e confirme. No pedido de etapas, clique nelas na ordem.", alvo: "Carimbos" }
    ]
  },

  // "Você sabia?" do Quadrinho ao concluir cada tipo de tarefa (tudo do manual de teoria).
  VOCE_SABIA: {
    montar_sm: "Pixilation é stop motion feito com atores vivos, captados quadro a quadro.",
    revisar_sm: "Animação nem sempre é movimento: um personagem que muda de cor, ficando vermelho de raiva, também é animação.",
    ajustar_fps: "O cinema usa 24 quadros por segundo. Então 1 minuto de animação são 1.440 imagens!",
    revisar_fps: "Tocar uma animação de 12 qps a 24 qps sem quadros novos a deixa duas vezes mais rápida.",
    orcamento: "Jogos são animação em tempo real: cada quadro é gerado enquanto é exibido. Os botões que crescem neste jogo também são.",
    celuloide: "A animação tradicional, desenhada à mão quadro a quadro, é lenta e trabalhosa. Foi assim nos estúdios de Disney, Max Fleischer e Hanna-Barbera.",
    keyframe: "Em 1974 saiu o primeiro filme que usou o computador para gerar os quadros intermediários.",
    pedidos_tecnicas: "Max Fleischer patenteou a rotoscopia em 1917, e Norman McLaren desenhava direto na película do filme.",
    pedidos_computador: "Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador (CGI)."
  },

  // Pedidos de clientes do Pedidos.exe. opcoes inclui a certa; tipo "ordem" pede as etapas em sequência.
  PEDIDOS: {
    tecnicas: [
      { cliente: "Banda Os Quadrados", texto: "Queremos um clipe em que nós mesmos, de verdade, apareçamos deslizando pela rua sem andar, foto por foto.", certa: "Pixilation", opcoes: ["Pixilation", "Rotoscopia", "Animação com areia", "Limited animation"], explica: "Pixilation é stop motion com atores vivos, captados quadro a quadro." },
      { cliente: "Escola de Dança Passo Certo", texto: "Filmamos uma bailarina. Queremos um desenho animado que copie exatamente os movimentos dela.", certa: "Rotoscopia", opcoes: ["Rotoscopia", "Pixilation", "Animação na película", "Stop motion"], explica: "Rotoscopia é desenhar ou animar por cima de um vídeo para reproduzir movimentos reais. O pioneiro foi Max Fleischer, com patente de 1917." },
      { cliente: "Cineclube Fita Velha", texto: "Temos rolos de filme sem nada gravado. Queremos riscar e pintar a animação direto neles.", certa: "Animação na película", opcoes: ["Animação na película", "Rotoscopia", "Animação com areia", "Animação 3D por computador"], explica: "Na animação na película, o desenho é feito direto no filme. Norman McLaren ficou conhecido por isso." },
      { cliente: "Festival Luz e Grão", texto: "Queremos uma apresentação ao vivo: uma artista criando e mudando imagens com areia sobre uma mesa de luz.", certa: "Animação com areia", opcoes: ["Animação com areia", "Pixilation", "Limited animation", "Stop motion"], explica: "A animação com areia é uma performance ao vivo sobre mesa de luz." },
      { cliente: "TV Retrô", texto: "Queremos uma vinheta no estilo dos desenhos de TV das décadas de 60 e 70: simples, com poucos movimentos e poucos recursos.", certa: "Limited animation", opcoes: ["Limited animation", "Animação 3D por computador", "Rotoscopia", "Animação na película"], explica: "Limited animation é a animação simplificada e pobre em recursos, comum nas décadas de 60 e 70." }
    ],
    computador: [
      { cliente: "Estúdio Pincel Digital", texto: "Os desenhos estão prontos, só em linha. Falta finalizar com cor, iluminação e textura.", certa: "Sistema de pintura", opcoes: ["Sistema de pintura", "Keyframe", "Edição não-linear", "Motion capture"], explica: "O sistema de pintura finaliza os desenhos com cor, iluminação e textura." },
      { cliente: "Produtora Corta e Cola", texto: "Temos vários clipes já no computador e queremos montar o vídeo em qualquer ordem, mexendo no áudio também.", certa: "Edição não-linear", opcoes: ["Edição não-linear", "Sistema de pintura", "Rotoscopia", "Limited animation"], explica: "Na edição não-linear, os clipes ficam no computador e podem ser editados em qualquer ordem, inclusive o áudio." },
      { cliente: "Games Pulo Alto", texto: "Queremos que o herói do jogo corra igual a um atleta de verdade, gravado por várias câmeras.", certa: "Motion capture", opcoes: ["Motion capture", "Pixilation", "Animação na película", "Sistema de pintura"], explica: "Motion capture (mocap) captura movimentos reais com várias câmeras para animar personagens." },
      { cliente: "Agência Luminária", texto: "Queremos um curta com uma luminária que dê para ver de todos os ângulos, como em Luxo Jr. (Pixar, 1986).", certa: "Animação 3D por computador", opcoes: ["Animação 3D por computador", "Animação com areia", "Limited animation", "Rotoscopia"], explica: "A animação 3D simula filmagens do mundo real e permite ver os objetos por todos os ângulos. Luxo Jr. é um marco da animação 3D por computador (CGI)." },
      { cliente: "Estúdio Cubo", tipo: "ordem", texto: "Coloque as etapas do nosso filme 3D na ordem certa.", etapas: ["Modelagem", "Elaboração", "Coreografia", "Pós-produção"], explica: "O ciclo da animação 3D tem quatro etapas: modelagem, elaboração, coreografia e pós-produção." }
    ]
  },

  // Onde cada pergunta do QUIZ (mesma ordem) é ensinada no Godot: tipo de cartão ou "fala:<chave de FALAS>".
  // O teste do Godot confere que todo tipo citado aparece em DIAS_GODOT.
  QUIZ_FONTES: [
    "fala:definicao", "montar_sm", "montar_sm", "montar_sm", "pedidos_tecnicas",
    "ajustar_fps", "orcamento", "ajustar_fps", "orcamento", "orcamento",
    "orcamento", "pedidos_tecnicas", "pedidos_tecnicas", "pedidos_tecnicas", "pedidos_tecnicas",
    "celuloide", "keyframe", "keyframe", "keyframe", "pedidos_computador",
    "pedidos_computador", "orcamento", "keyframe", "keyframe", "pedidos_computador",
    "keyframe", "pedidos_computador", "pedidos_computador", "keyframe", "orcamento"
  ],

  // Pedidos em texto técnico (dia 2) para o cartão Ajustar FPS.
  PEDIDOS_TECNICOS: { 24: "no padrão do cinema", 12: "na metade da taxa do cinema", 6: "como animação limitada, com 6 quadros por segundo no máximo" },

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
    { cat: "stopmotion", p: "Segundo a definição clássica, o que é animação?", certa: "A ilusão de movimento criada por uma série de imagens em quadros sucessivos", erradas: ["A gravação contínua de uma cena real", "Uma única imagem com muitas cores", "Um som sincronizado com uma foto fixa"], explica: "Animação é a ilusão de movimento criada por imagens em quadros sucessivos, exibidas a uma taxa de quadros por segundo (no cinema, 24)." },
    { cat: "stopmotion", p: "Como se faz um stop motion?", certa: "Fotografa, para, movimenta o objeto um pouco e fotografa de novo", erradas: ["Desenhando por cima de um vídeo", "Filmando atores em tempo real", "Gerando o objeto em 3D no computador"], explica: "No stop motion se grava, para, movimenta o objeto um pouco e grava de novo: cada foto é um quadro." },
    { cat: "stopmotion", p: "Se um quadro de uma animação estiver fora de ordem, o que acontece?", certa: "O movimento dá um \"pulo\" estranho", erradas: ["A animação fica mais lenta", "O arquivo fica menor", "Nada muda"], explica: "Cada quadro traz uma pequena mudança em relação ao anterior; fora de ordem, o objeto salta para outro lugar." },
    { cat: "stopmotion", p: "No stop motion, por que a câmera deve ficar parada entre as fotos?", certa: "Para que só o objeto pareça se mover, sem a cena tremer", erradas: ["Para economizar bateria", "Para deixar as fotos mais coloridas", "Para aumentar o FPS automaticamente"], explica: "Com a câmera parada, só o objeto muda de uma foto para outra; se a câmera mexe, a cena toda treme." },
    { cat: "stopmotion", p: "O que é pixilation?", certa: "Stop motion com atores vivos, captados quadro a quadro", erradas: ["Animação feita só com pixels", "Desenho feito direto na película", "Animação 3D com sensores no corpo"], explica: "Pixilation é o stop motion feito com atores vivos, captados quadro a quadro." },
    { cat: "fps", p: "Qual é a taxa de quadros típica do cinema?", certa: "24 quadros por segundo", erradas: ["6 quadros por segundo", "10 quadros por segundo", "100 quadros por segundo"], explica: "O cinema usa tipicamente 24 quadros por segundo." },
    { cat: "fps", p: "A 24 quadros por segundo, quantas imagens são necessárias para 1 minuto de animação?", certa: "1.440", erradas: ["24", "240", "2.400"], explica: "60 segundos × 24 quadros por segundo = 1.440 imagens." },
    { cat: "fps", p: "Por que uma animação a 6 fps parece travada perto de uma a 24 fps?", certa: "Tem menos quadros por segundo, então a mudança entre eles fica visível", erradas: ["As cores são piores", "O som atrasa", "A imagem é menor"], explica: "Com menos quadros por segundo, a mudança de um quadro para o outro fica visível e o movimento parece travado." },
    { cat: "fps", p: "Segundo o material, qual é a taxa mínima para uma animação em tempo real parecer contínua?", certa: "15 quadros por segundo", erradas: ["1 quadro por segundo", "5 quadros por segundo", "100 quadros por segundo"], explica: "Animação em tempo real precisa de pelo menos 15 quadros por segundo; abaixo disso, a ilusão de movimento contínuo falha." },
    { cat: "fps", p: "Uma animação de 2 segundos a 12 fps tem quantos quadros?", certa: "24", erradas: ["12", "6", "48"], explica: "2 segundos × 12 quadros por segundo = 24 quadros." },
    { cat: "fps", p: "Uma animação feita a 12 fps, tocada a 24 fps sem quadros novos:", certa: "Fica duas vezes mais rápida", erradas: ["Fica mais lenta", "Ganha mais quadros", "Não muda nada"], explica: "Os mesmos quadros passam em metade do tempo: 24 quadros a 24 qps duram 1 segundo, e não 2." },
    { cat: "manual", p: "O que é rotoscopia?", certa: "Desenhar ou animar por cima de um vídeo para reproduzir movimentos reais", erradas: ["Girar um cilindro com desenhos", "Fotografar bonecos de massinha", "Capturar movimentos com sensores"], explica: "Na rotoscopia se desenha ou anima por cima de um vídeo, para reproduzir movimentos reais." },
    { cat: "manual", p: "Quem foi o pioneiro da rotoscopia, com patente de 1917?", certa: "Max Fleischer", erradas: ["Norman McLaren", "Walt Disney", "Ilana Yahav"], explica: "Max Fleischer foi o pioneiro da rotoscopia, com patente de 1917." },
    { cat: "manual", p: "Qual animador ficou conhecido por desenhar direto na película do filme?", certa: "Norman McLaren", erradas: ["Max Fleischer", "Ilana Yahav", "Peter Gabriel"], explica: "Norman McLaren ficou conhecido pela animação na película: o desenho é feito direto no filme." },
    { cat: "manual", p: "O que é limited animation?", certa: "Uma animação simplificada e pobre em recursos, comum nas décadas de 60 e 70", erradas: ["Uma animação limitada a 15 quadros por segundo", "Uma animação feita apenas em 3D", "Uma animação proibida na televisão"], explica: "Limited animation é a animação simplificada e pobre em recursos, comum nas décadas de 60 e 70." },
    { cat: "manual", p: "Na animação convencional, o que é desenhado nas folhas de celuloide transparente?", certa: "Só o que muda, como os personagens, por cima do cenário", erradas: ["O cenário inteiro, de novo a cada quadro", "A trilha sonora do filme", "O roteiro das cenas"], explica: "O cenário é desenhado uma vez; só o que muda, como os personagens, é redesenhado nas folhas de celuloide transparente." },
    { cat: "manual", p: "Na animação assistida por computador, o que faz a ferramenta de keyframe?", certa: "Gera os quadros intermediários entre os quadros-chave", erradas: ["Pinta os desenhos com textura", "Grava a trilha de áudio", "Distribui o vídeo pela internet"], explica: "No keyframe, o animador desenha só os quadros-chave e o computador gera os quadros intermediários." },
    { cat: "manual", p: "O que é interpolação (tweening)?", certa: "O computador calcula os quadros entre duas poses principais", erradas: ["Juntar duas animações num arquivo", "Deixar a animação em preto e branco", "Repetir o mesmo quadro várias vezes"], explica: "Interpolação (tweening) é o computador calcular os quadros entre duas poses principais, os quadros-chave." },
    { cat: "manual", p: "Qual é a principal vantagem dos keyframes em relação ao quadro a quadro?", certa: "Menos trabalho: o animador só define os quadros-chave", erradas: ["Sempre fica mais bonito", "Não precisa de computador", "Dispensa a taxa de quadros"], explica: "O animador define só as poses principais e o computador faz o resto: é menos trabalho que desenhar quadro a quadro." },
    { cat: "manual", p: "Para que serve o sistema de pintura na animação assistida por computador?", certa: "Finalizar os desenhos com cor, iluminação e textura", erradas: ["Criar os quadros intermediários", "Capturar movimentos de atores", "Editar o áudio do filme"], explica: "O sistema de pintura finaliza os desenhos com cor, iluminação e textura." },
    { cat: "manual", p: "O que caracteriza a edição não-linear?", certa: "Os clipes ficam no computador e podem ser editados em qualquer ordem", erradas: ["A fita é editada do começo ao fim, em sequência", "Cada quadro é desenhado à mão", "Os quadros são impressos em papel"], explica: "Na edição não-linear, os clipes ficam no computador e podem ser editados em qualquer ordem, inclusive o áudio." },
    { cat: "manual", p: "Para que serve o frame buffer com dois buffers?", certa: "Exibir um quadro enquanto o próximo é preparado, mantendo a taxa", erradas: ["Comprimir o vídeo", "Gravar o som da animação", "Aumentar a resolução da imagem"], explica: "Com dois buffers, um mostra o quadro atual enquanto o outro prepara o próximo, mantendo a taxa de quadros." },
    { cat: "manual", p: "Na animação 2D por computador, os objetos da cena são:", certa: "Transladados, girados ou deformados um pouco a cada quadro", erradas: ["Modelados com volume e vistos de todos os ângulos", "Filmados ao vivo com câmeras", "Sempre fixos no lugar"], explica: "Na animação 2D, as cenas são objetos transladados, girados ou deformados um pouco a cada quadro." },
    { cat: "manual", p: "O que são morfos (morphing)?", certa: "A transformação gradual de uma imagem em outra por interpolação", erradas: ["A troca de FPS no meio do filme", "Um corte seco entre duas cenas", "A compressão do vídeo"], explica: "Morfos (morphing) transformam uma imagem em outra por interpolação, como o círculo azul que vira quadrado vermelho." },
    { cat: "manual", p: "Quais são as etapas do ciclo da animação tridimensional?", certa: "Modelagem, elaboração, coreografia e pós-produção", erradas: ["Roteiro, gravação, mixagem e venda", "Captura, compressão, envio e download", "Desenho, scanner, impressão e corte"], explica: "O ciclo da animação 3D tem quatro etapas: modelagem, elaboração, coreografia e pós-produção." },
    { cat: "manual", p: "Na coreografia 3D, como as trajetórias entre quadros-chave costumam ser interpoladas?", certa: "Por curvas cúbicas, para um movimento mais suave", erradas: ["Sempre por linhas retas", "Por sorteio aleatório", "Por tabelas de cores"], explica: "Na coreografia 3D, as trajetórias entre quadros-chave são interpoladas por curvas cúbicas, para um movimento mais suave." },
    { cat: "manual", p: "O que é motion capture (mocap)?", certa: "Capturar movimentos reais com várias câmeras para animar personagens", erradas: ["Desenhar por cima de um vídeo", "Fotografar bonecos de massinha", "Pintar direto na película"], explica: "Motion capture (mocap) captura movimentos reais com várias câmeras para animar personagens." },
    { cat: "manual", p: "O curta Luxo Jr. (Pixar, 1986) é um marco de qual tipo de animação?", certa: "Animação 3D por computador (CGI)", erradas: ["Rotoscopia", "Animação com areia", "Pixilation"], explica: "Luxo Jr. (Pixar, 1986) é um marco da animação 3D por computador (CGI)." },
    { cat: "manual", p: "Qual destes exemplos é uma animação mesmo sem movimento?", certa: "Um personagem que muda de cor, ficando vermelho de raiva", erradas: ["Uma foto impressa", "Um texto parado na tela", "Um arquivo de áudio"], explica: "Animação nem sempre é movimento: mudança de cor, de luz ou uma metamorfose também são animações." },
    { cat: "manual", p: "Qual destes é um exemplo de animação em tempo real (real-time)?", certa: "Um jogo de computador", erradas: ["Um filme de cinema já gravado", "Um flipbook de papel", "Uma foto impressa"], explica: "Animação em tempo real é gerada pelo computador enquanto é exibida, como nos jogos." }
  ]
};
