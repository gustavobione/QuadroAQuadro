> Exportado em 29/11/2026 (versão 2: intensivo de **2 dias**) da aba "Mundo e roteiro" do [Guia de arte](https://claude.ai/artifact/PvpoGjPSr5HukzgquAdiez#d85c8a84-6ac1). É o cânone da história. A entrega usa 2 dias; a versão final terá 7 dias com a mesma rotina (ver `14_especificacao_v2_intensivo.md`). **A versão 2 está implementada em `jogo/` desde 29/11/2026** (a v1 ficou em `jogo_v1/`); a especificação técnica está em `14_especificacao_v2_intensivo.md`.

# Mundo e roteiro

## Objetivo do jogo

**Passar no intensivo de 2 dias do Estúdio Lanterna Mágica e terminar entre os 2 melhores dos 4 candidatos**, porque o estúdio tem só 2 vagas. Nos dois dias o jogador cumpre as tarefas do quadro kanban; na manhã do dia 2 recebe o retorno da gerente e, no fim dele, faz a avaliação final que gera o ranking.

| Para quem | Objetivo |
| --- | --- |
| O personagem (candidato) | Ficar em 1º ou 2º no ranking da avaliação final e entrar no estúdio como funcionário |
| O jogador | Escolher e fazer as tarefas de cada dia, acertar as revisões e ir bem na avaliação final |
| A aula (o que ele aprende) | Animação é uma sequência de quadros; stop motion; FPS e fluidez; técnicas tradicionais e por computador; animação 2D, 3D e em sistemas multimídia |

**Inspirações:** *Papers, Please* (inspecionar entregas seguindo as regras do dia, retorno do chefe, pressão do prazo), *Walk of Life* (rotina dividida em dias, calendário, evolução e comparação com os concorrentes) e os jogos da *Rusty Lake*, como a série *Cube Escape* (um único cômodo explorado clicando nos objetos, close em cada detalhe e segredos escondidos no cenário). Da Rusty Lake vem a estrutura de cômodo e objetos; o tom continua leve.

A demo termina quando o candidato é contratado. A rotina de funcionário é o jogo completo (última seção).

## O mundo

O jogo se passa hoje, no **Estúdio Lanterna Mágica**, um estúdio de jogos pequeno instalado num cinema de rua antigo, no centro da cidade. O nome vem da lanterna mágica, aparelho que projetava imagens séculos antes do cinema.

Durante o intensivo, cada candidato trabalha na sua própria mesa, separada das outras por divisórias, no salão do térreo. O jogador só vê a própria mesa: o quadro kanban na parede, o manual, a TV, o calendário e a porta do elevador.

| Andar | Setor | Como é | Na demo |
| --- | --- | --- | --- |
| Térreo | Animação | A antiga sala de projeção virou o salão das mesas; a tela de cinema ainda está na parede do fundo | Aberto: é onde fica o intensivo |
| 1º | Áudio | Cabines com espuma, microfones e uma sala de foley | Trancado |
| 2º | Vídeo | Ilha de edição com vários monitores e um estúdio com fundo verde | Trancado |
| 3º | Música e voz | Teclados, um piano velho do cinema e o neon "CINE LANTERNA" na janela | Trancado |

Cada andar é um dos temas da disciplina, o que deixa o jogo pronto para crescer.

**Hora e luz:** os dias do intensivo passam do fim da tarde para a noite; o prédio tem poucas janelas e a luz vem das luminárias e das telas (paleta de azuis escuros com luz quente).

**Tom:** comédia leve de escritório, sem violência. O humor vem do Quadrinho e da gerente exigente, mas justa.

**Detalhes para o cenário:** pôsteres dos jogos do estúdio; um relógio de parede escrito "24 qps"; caneca "1 café = 24 quadros"; calendário do intensivo com os dias riscados.

## Personagens

Na demo o jogador só conversa com **duas personagens: a gerente e o Quadrinho**. Os outros candidatos existem, mas aparecem apenas no ranking da avaliação final.

| Personagem | Quem é | O que quer | Como aparece |
| --- | --- | --- | --- |
| Você (o candidato) | Estudante de multimídia no intensivo; sem nome nem rosto, visto em primeira pessoa | Ficar entre os 2 melhores e ser contratado | Mãos segurando o carimbo; é quem decide aprovar ou devolver |
| A gerente, Helena Reynaud | Diretora de animação, 20 anos de carreira, começou desenhando no papel; exigente, mas justa. Monta o quadro de tarefas, revisa tudo à noite e aplica a avaliação final. O sobrenome homenageia Émile Reynaud, pioneiro das projeções animadas | Contratar os 2 melhores | Na chegada (dia 1), na manhã do dia 2 com o retorno do dia anterior, na avaliação e no resultado |
| Quadrinho | A IA que o estúdio dá a cada candidato para pesquisar e ajudar nas tarefas. É um antigo robô de "testes de linha" (por isso o rosto é uma tela), prestativo e sarcástico | Que você aprenda de verdade (e, em segredo, um dia animar) | Ao lado da mesa o tempo todo: explica as tarefas, dá dicas e abre a página certa do manual |
| Os outros candidatos: Bia, Léo e Rafa | Também fazem o intensivo, em outras mesas | As mesmas 2 vagas | Só nome e nota no ranking, sem interagir |

As entregas que o jogador revisa vêm "da equipe", identificadas por número ("Entrega #014"), sem mostrar quem fez.

## Antes do jogo

O estúdio fechou o maior contrato da sua história e precisa de 2 pessoas novas na animação. Em vez de uma entrevista, a gerente faz um intensivo de 2 dias com 4 candidatos.

1. **Anos atrás:** dois amigos compram o Cine Lanterna, fechado há décadas, e o transformam num estúdio de jogos, um setor por andar.
2. **O Quadrinho:** nasce como robô de testes de linha. Com os anos vira a IA do estúdio; hoje cada funcionário, e cada candidato, trabalha com uma cópia dele.
3. **Este ano:** o estúdio fecha o contrato do jogo *Galáxia de Papel* com um cliente exigente ("tudo a 24 quadros por segundo") e abre 2 vagas no setor de animação.
4. **O intensivo:** 4 candidatos, 2 dias. Tarefas no quadro nos dois dias e avaliação final no fim do 2º dia. Os 2 primeiros do ranking são contratados.
5. **A regra da IA:** a gerente avisa logo no primeiro dia: "Pode usar a IA para pesquisar e para te ajudar nas tarefas. Só não esqueça que quem assina a entrega é você."
6. **Dia 1:** o candidato chega à mesa dele. A gerente se apresenta, liga o Quadrinho e prende as primeiras tarefas no quadro. O jogo começa.

## Os 2 dias do intensivo

O intensivo tem 2 dias, o mínimo para caber tudo: tarefas no quadro, retorno da gerente na manhã seguinte e a avaliação final com ranking. O jogador escolhe a ordem das tarefas, e o manual, a TV e o Quadrinho ficam disponíveis o tempo todo (a navegação não-linear que o trabalho exige).

```
Dia 1: Chegada (apresentações) → Quadro kanban (3 cartões) ⇄ Fazer a tarefa → [A fazer vazio] → Encerrar o dia (resumo)
       noite: a gerente revisa
Dia 2: Manhã (retorno da gerente) → Quadro kanban (3 cartões) ⇄ Fazer a tarefa (mais difíceis) → [A fazer vazio] → Avaliação (10 de 30) → Ranking (top 2 contratado)
Manual, TV e Quadrinho disponíveis o tempo todo
```

| Dia | O que acontece | Cartões no quadro |
| --- | --- | --- |
| 1 | A gerente explica o intensivo e liga o Quadrinho; tarefas mais fáceis, como tutorial; encerrar o dia mostra o resumo (tarefas, acertos, consultas à IA) | 3 (um de cada minigame + 1 sorteado) |
| 2 | Retorno da gerente sobre o dia 1; tarefas mais difíceis; com o quadro vazio, a avaliação final (10 perguntas de 30) e o ranking | 3 (um de cada minigame + 1 sorteado) |

Uma partida dura cerca de 10 a 12 minutos. Para a apresentação, um atalho para pular direto ao dia 2 ou à avaliação ajuda a caber nos 15 minutos.

## Os cartões de tarefa

São 4 tipos de cartão, dois por minigame: **fazer** (praticar o conceito) e **revisar** (carimbar uma entrega da equipe seguindo a regra do dia, como em *Papers, Please*). O pretexto é sempre o *Galáxia de Papel*: o cliente pede, a equipe entrega, o candidato confere.

| Cartão | O que pede | Como fica mais difícil | O que ensina |
| --- | --- | --- | --- |
| Montar stop motion | Ordenar as fotos do stop motion na linha do tempo e testar a 8 fps | Dia 1: 6 e depois 9 quadros · dia 2: 12 | Animação é uma sequência de quadros; como se faz stop motion |
| Revisar stop motion | Aprovar ou devolver uma entrega pela regra "quadros na ordem certa" | Primeiro 2 quadros trocados bem visíveis; depois quadro faltando, quadro repetido ou entrega correta | Quadro fora de ordem dá um "pulo" no movimento |
| Ajustar FPS | O cliente pede uma taxa (6, 12 ou 24 fps); o jogador escolhe a certa vendo a bola atravessar a tela | A taxa pedida muda a cada cartão; no dia 2, o pedido vem em texto técnico ("padrão de cinema") | FPS, 24 qps no cinema, 15 ou mais em tempo real |
| Revisar FPS | Aprovar ou devolver uma entrega pela taxa pedida pelo cliente | Diferenças cada vez menores (6 × 24, depois 12 × 24) | Poucos quadros deixam o movimento travado |

**Regras do quadro:** todo dia tem pelo menos um cartão de Stop Motion e um de FPS; os extras são sorteados. Cada cartão vale 1 acerto ou 1 erro no retorno da gerente.

**Perguntar ao Quadrinho:** em qualquer cartão o jogador pode pedir ajuda. O Quadrinho dá uma dica curta e abre a página do manual sobre o assunto. Usar a IA não tira pontos; a gerente apenas comenta no retorno ("usou bem a IA" ou "confira antes de entregar").

**Ideias para o jogo completo:** cartões de keyframes, rotoscopia e morphing entram nas semanas seguintes, um por andar.

## Como termina

No fim do 2º dia, os 4 candidatos fazem a avaliação final e a gerente mostra o **ranking com a nota de cada um**. Quem fica em 1º ou 2º é contratado.

- **Nota:** percentual de acerto nas 10 perguntas da avaliação final. Empate: vence quem acertou mais tarefas na semana.
- **Os rivais:** Bia, Léo e Rafa têm notas próprias, sorteadas a cada partida perto de 85%, 68% e 52% (mais ou menos 5 pontos). Na prática, 70% ou mais costuma garantir o 2º lugar.
- **Sem ranking parcial:** no dia 1 o jogador só vê o próprio acerto no resumo; a posição aparece no fim.

| Posição final | Final | O que acontece |
| --- | --- | --- |
| 1º ou 2º | **Contratado!** | A gerente: "Você está entre os dois melhores. Bem-vindo ao Lanterna Mágica." O candidato vira funcionário, ganha crachá e o elevador passa a levar aos outros andares (jogo completo). Fim da demo |
| 3º | **Lista de espera** | "Ficou muito perto. Se abrir outra vaga, eu te chamo." |
| 4º | **Não foi desta vez** | "Revise o manual e tente o próximo intensivo." |

Nos dois finais sem contratação há dois botões: **refazer a avaliação final** (perguntas sorteadas de novo) ou **recomeçar o intensivo** do dia 1. O Quadrinho reage em todos: comemora no contratado e consola nos outros ("da próxima vez, pergunte mais para mim").

## Falas principais

A gerente fala por texto, com o retrato dela na caixa de diálogo. O Quadrinho tem 6 falas gravadas ("voz") e o resto em texto. Entre chaves, o que o jogo preenche sozinho.

| Momento | Quem | Fala |
| --- | --- | --- |
| Dia 1, chegada | Gerente | "Bem-vindo ao intensivo do Lanterna Mágica. São 2 dias, 4 candidatos e 2 vagas. Hoje e amanhã você recebe tarefas no quadro, e eu reviso tudo à noite. No fim de amanhã tem a avaliação final." |
| Dia 1, a IA | Gerente | "Este é o Quadrinho, a IA do estúdio. Pode usar para pesquisar e para te ajudar nas tarefas. Só não esqueça que quem assina a entrega é você." |
| Dia 1 | Quadrinho (voz 1) | "Olá! Eu sou o Quadrinho, a IA do estúdio. Eu pesquiso e te ajudo, mas quem decide é você. Escolha uma tarefa no quadro." |
| Cartão de Stop Motion | Quadrinho (voz 2) | "Animação é uma sequência de quadros. No stop motion, cada foto é um quadro. Coloque as fotos na ordem certa." |
| Cartão de FPS | Quadrinho (voz 3) | "FPS são quadros por segundo. Com poucos quadros, a cena trava. Teste e veja a diferença." |
| Acerto | Quadrinho (voz 4) | "Processando... aprovado! Você aprende rápido, para um humano." |
| Erro | Quadrinho (voz 5) | "Erro detectado. Tente de novo." |
| Dica pedida | Quadrinho | "Pesquisei para você: a resposta está na página {n} do manual. Abri ela aí." |
| Manhã, 100% | Gerente | "Revisei tudo o que você fez ontem: {n} de {n} corretas. Excelente. Continue assim." |
| Manhã, 70% a 99% | Gerente | "Revisei suas entregas de ontem: {x} de {n} corretas. Bom trabalho, continue assim." |
| Manhã, 40% a 69% | Gerente | "{x} de {n} corretas ontem. Dá para melhorar: revise no manual a parte de {tema}." |
| Manhã, abaixo de 40% | Gerente | "Só {x} de {n} corretas. Use o Quadrinho para pesquisar antes de entregar. Amanhã quero ver melhora." |
| Fim do dia | Quadrinho | "Quadro limpo! Dia 1 concluído. Até amanhã." |
| Dia 2, avaliação | Quadrinho (voz 6) | "Dia de avaliação! A gerente preparou as perguntas. Boa sorte." |
| Manhã do dia 2, uso da IA | Gerente | "{Se pediu dicas: Vi que você usou a IA para pesquisar. É para isso que ela serve. Senão: O Quadrinho está aí para ajudar; use quando precisar.}" |
| Resultado | Gerente | Falas da seção Como termina |

Das 6 falas gravadas, mudaram só a 1 (o Quadrinho agora é a IA do estúdio) e a 6 (anuncia a avaliação final).

## Depois da demo: a rotina de funcionário

Ideia para continuar o jogo depois da faculdade; nada disto precisa existir agora. Contratado, o novo funcionário entra na produção do *Galáxia de Papel* e passa **uma semana em cada andar**, cada um ensinando um tema de multimídia.

| Semana | Andar | Cartões novos no quadro |
| --- | --- | --- |
| 1 | Térreo, Animação | Keyframes, rotoscopia, morphing |
| 2 | 1º, Áudio | Limpar ruído, sincronizar som e imagem, gravar foley |
| 3 | 2º, Vídeo | Cortes, resolução, compressão, fundo verde |
| 4 | 3º, Música e voz | Compor em MIDI, voz sintetizada, mixagem |

**A rotina** mantém o quadro kanban e o retorno da gerente e acrescenta o lado *Walk of Life*: salário no fim da semana, contas (aluguel, café, ônibus), barras de energia e reputação, e colegas novos com quem conversar. Na sexta, reunião com o cliente (o quiz da semana).

**Arco do Quadrinho:** ele confessa que sempre quis animar; o jogador pode ensiná-lo ou ignorá-lo, o que muda o final.

**Final do jogo completo:** o lançamento do *Galáxia de Papel*. Pela reputação: promoção a animador · lançamento atrasado e mais um ano de trabalho · ou o final secreto, em que o Quadrinho assina a animação de abertura junto com o jogador.
