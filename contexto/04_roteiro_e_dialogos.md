> **v2 (29/11):** o jogo agora é o intensivo de 2 dias. As falas 1 e 6 abaixo já estão no texto novo; o fluxo, os finais e as falas da gerente valem conforme `13_mundo_e_roteiro.md` e `03_escopo_do_jogo.md` (o que aqui fala de Beto/Ana/Carla/Davi, "mais uma semana" ou "o robô fica com a vaga" é da v1).

> **Atenção:** falas da **v1** (implementada). As falas da **v2** estão em `13_mundo_e_roteiro.md`, seção Falas principais; as falas gravadas 1 e 6 mudam de texto na v2.

# 04 · Roteiro e diálogos

Todas as falas e reações do jogo, tela por tela, conferidas com `jogo/js/jogo.js` e `jogo/js/dados.js` em 29/11. **Em caso de diferença, o código manda.** "Voz: fala N" indica que a fala tem áudio gravado (`fala_0N.mp3`); as outras são só texto.

## Os 6 áudios de fala (gravar nesta ordem)

| Arquivo | Texto para gravar | Quando toca |
| --- | --- | --- |
| fala_01 | "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." | Abertura |
| fala_02 | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." | Entrada do Stop Motion |
| fala_03 | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." | Entrada do FPS |
| fala_04 | "Processando... aprovado! Você aprende rápido, para um humano." | Acertos (sequência certa, testou os 3 FPS, resultado ≥ 70%) |
| fala_05 | "Erro detectado. Tente de novo." | Sequência errada no Stop Motion |
| fala_06 | "Dia de avaliação! A gerente preparou as perguntas. Boa sorte." | Abertura da avaliação |

Depois das falas, gravar os 4 efeitos: **carimbo** (bater na mesa), **clique** (caneta), **acerto** (palmas), **erro** ("bzzz" com a boca). O script aplica o efeito robótico só nas 6 falas.

Observação: o texto que aparece na tela é o do `dados.js`. Se a gravação sair diferente, ajuste o texto no `dados.js` para bater com o áudio (ou regrave).

## Roteiro completo, tela por tela

Todas as falas e reações do jogo, por tela. "Voz" indica que a fala tem áudio gravado.

| Tela | Situação | Quem | Texto |
| --- | --- | --- | --- |
| Abertura | Ao clicar em Começar | Quadrinho (voz: fala 1) | "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." |
| Mesa | Nenhuma ou uma tarefa feita | Quadrinho | "Tarefas concluídas: N de 2. Dá para refazer e consultar o manual quando quiser." |
| Mesa | As duas tarefas feitas | Quadrinho | "Tarefas concluídas! A gerente quer falar com você." |
| Mesa | Primeira vez com as duas feitas | Quadrinho (voz: fala 6) | "Dia de avaliação! A gerente preparou as perguntas. Boa sorte." (abre o quiz) |
| Stop Motion | Entrada | Quadrinho (voz: fala 2) | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| Stop Motion | Início da montagem | Quadrinho | "As fotos estão embaralhadas. Monte a sequência na linha de cima." |
| Stop Motion | Testou com quadros faltando | Quadrinho (confuso) | "Ainda faltam N quadros na linha do tempo." |
| Stop Motion | Sequência errada | Quadrinho (confuso, voz: fala 5) | "Veja a animação: ela dá um pulo. O quadro da posição N está fora de ordem." |
| Stop Motion | Sequência certa | Quadrinho (feliz, voz: fala 4) | "Sequência perfeita! Agora revise as entregas da equipe." |
| Revisão | Início de cada entrega | Quadrinho | "Assista com atenção e carimbe. Aprovado ou devolvido?" |
| Revisão Stop Motion | Entrega do Beto (2 quadros trocados) | Quadrinho | Acertou: "Isso! Dois quadros estão trocados, por isso o movimento dá um pulo." · Errou: "Hmm, não. Dois quadros estão trocados..." |
| Revisão Stop Motion | Entrega da Ana (correta) | Quadrinho | Acertou: "Isso! Todos os quadros estão na ordem certa: o movimento é contínuo." · Errou: "Hmm, não. Todos os quadros estão na ordem certa..." |
| FPS | Entrada | Quadrinho (voz: fala 3) | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| FPS | Início | Quadrinho | "Teste os três valores. Qual deixa a bola mais suave?" |
| FPS | A cada valor escolhido | Texto | "N fps: cada quadro fica X s na tela; em 1 segundo são N quadros." |
| FPS | Testou os três valores | Quadrinho (feliz, voz: fala 4) | "Viu? 24 fps é bem mais suave que 6. Agora revise as entregas." |
| Revisão FPS | Entrega a 6 fps | Quadrinho | Acertou (devolvido): "Isso! Está em 6 fps: o movimento fica travado e o cliente pediu 24." · Errou: "Hmm, não. Está em 6 fps..." |
| Revisão FPS | Entrega a 24 fps | Quadrinho | Acertou (aprovado): "Isso! Está em 24 fps, como o cliente pediu: o movimento é suave." · Errou: "Hmm, não. Está em 24 fps..." |
| Fim de tarefa | Depois das duas entregas | Quadrinho | "Tarefa 'Stop Motion' (ou 'FPS') concluída! Volte para a mesa e escolha a próxima." |
| Manual | Primeira vez | Quadrinho | "Este é o Manual do Estagiário. Consulte quando quiser, em qualquer ordem. Eu não conto para a gerente." |
| Elevador | Entrada | Quadrinho | "Este elevador leva aos outros setores do estúdio." |
| Elevador | Térreo | Quadrinho (feliz) | "Você já está no setor de Animação. Volte para a mesa e continue o treinamento." |
| Elevador | Andar trancado | Quadrinho (confuso) | "Trancado! Esse setor só abre no jogo completo, e depois que você for contratado." |
| Avaliação | Resposta certa | Texto | "Correto!" |
| Avaliação | Resposta errada | Texto | "Resposta certa: (alternativa correta)" |
| Resultado | 70% ou mais | Texto (voz: fala 4) | "Contratado! A gerente gostou do que viu. Bem-vindo à equipe de animação. (Fim da demo)" |
| Resultado | De 50% a 69% | Texto | "Mais uma semana de treinamento. Quase lá! Revise o manual e refaça as tarefas antes de tentar de novo." |
| Resultado | Abaixo de 50% | Texto | "O robô ficou com a vaga. O Quadrinho foi contratado no seu lugar. Revise o manual e tente de novo." |

**Caminhos possíveis:** as duas tarefas em qualquer ordem; manual, TV e elevador a qualquer momento; em cada revisão, acertar ou errar o carimbo (o jogo explica e segue); 3 finais pelo percentual; e o botão Refazer, que sorteia outras 10 perguntas.

## Humor e tom

- O Quadrinho é educado, levemente sarcástico ("para um humano"), fala curto e didático.
- Reações visuais: **feliz** = pula; **confuso** = treme; **normal** = flutua.
- Os textos do manual e do quiz são sérios e fiéis aos slides da disciplina; o humor fica nas falas do robô e nos finais.
