# 21 · Falas do gerente (voz do Gustavo)

O jogo já procura estes arquivos (03/12). Sem o arquivo, a fala aparece só em texto, com o som de digitação. Com o arquivo, a voz toca no lugar da digitação.

## Como gravar e ligar

1. Grave cada fala como um arquivo separado (M4A, WAV ou MP3), com **exatamente** o nome da tabela.
2. Ponha os arquivos em `midias_brutas/audio/voz_gerente/` (o script acha em qualquer subpasta de `midias_brutas/audio/`).
3. Rode o script de mídias e o teste (ou peça ao Claude "processar mídias"). Tratamento: passa-alta 80 Hz, redução de ruído e volume em −16 LUFS, **sem** o efeito de robô (esse é só do Quadrinho).
4. Leia o texto como está escrito: a legenda na tela é este texto.

Fonte dos textos: `jogo/js/dados.js` (`FALAS_GERENTE`). Mudou o texto lá? Grave de novo.

## Prioridade 1: falas fixas (7 arquivos)

| Arquivo | Quando toca | Texto |
| --- | --- | --- |
| `gerente_chegada` | Início do jogo | Bem-vindo ao intensivo do Lanterna Mágica. São 2 dias, 4 candidatos e 2 vagas. Hoje e amanhã você recebe tarefas no quadro, e eu reviso tudo à noite. No fim de amanhã tem a avaliação final. |
| `gerente_ia` | Início do jogo | No seu computador mora o Quadrinho, a IA do estúdio. Pode usar para pesquisar e para te ajudar nas tarefas. Só não esqueça que quem assina a entrega é você. |
| `gerente_usou_ia` | Manhã do dia 2, se usou a dica | Vi que você usou a IA para pesquisar. É para isso que ela serve. |
| `gerente_nao_usou_ia` | Manhã do dia 2, sem dica | O Quadrinho está aí para ajudar; use quando precisar. |
| `gerente_contratado` | Final: 1º ou 2º lugar | Você está entre os dois melhores. Bem-vindo ao Lanterna Mágica. |
| `gerente_espera` | Final: 3º lugar | Ficou muito perto. Se abrir outra vaga, eu te chamo. |
| `gerente_nao_foi` | Final: 4º lugar | Revise o manual e tente o próximo intensivo. |

## Prioridade 2: retorno da manhã do dia 2 (depende de quantas das 4 tarefas do dia 1 deram certo)

| Arquivo | Resultado | Texto |
| --- | --- | --- |
| `gerente_manha_4` | 4 de 4 | Revisei tudo o que você fez ontem: 4 de 4 corretas. Excelente. Continue assim. |
| `gerente_manha_3` | 3 de 4 | Revisei suas entregas de ontem: 3 de 4 corretas. Bom trabalho, continue assim. |
| `gerente_manha_1` | 1 de 4 | Só 1 de 4 corretas. Use o Quadrinho para pesquisar antes de entregar. Amanhã quero ver melhora. |
| `gerente_manha_0` | 0 de 4 | Só 0 de 4 corretas. Use o Quadrinho para pesquisar antes de entregar. Amanhã quero ver melhora. |

## Prioridade 3: 2 de 4 (o texto cita o tema que você mais errou)

| Arquivo | Texto |
| --- | --- |
| `gerente_manha_2_stopmotion` | 2 de 4 corretas ontem. Dá para melhorar: revise no manual a parte de stop motion. |
| `gerente_manha_2_fps` | 2 de 4 corretas ontem. Dá para melhorar: revise no manual a parte de quadros por segundo. |
| `gerente_manha_2_tempo_real` | 2 de 4 corretas ontem. Dá para melhorar: revise no manual a parte de quadros por segundo e tempo real. |
| `gerente_manha_2_tecnicas` | 2 de 4 corretas ontem. Dá para melhorar: revise no manual a parte de técnicas de animação. |

O recado em papel sobre a mesa do escritório não tem voz (é um bilhete escrito).

Na apresentação, se você jogar bem (3 ou 4 de 4 no dia 1 e contratado no fim), só tocam as falas da prioridade 1 mais `gerente_manha_3` ou `gerente_manha_4`: com 9 arquivos a demo fica completa.
