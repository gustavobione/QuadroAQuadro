---
name: implementar-v2-intensivo
description: Implementa no jogo HTML a versão 2 do Quadro a Quadro (intensivo de 2 dias com quadro kanban, retorno da gerente, avaliação final e ranking). Só use quando o Gustavo pedir explicitamente.
disable-model-invocation: true
---

# Implementar a v2 (intensivo de 2 dias)

Especificação: `contexto/14_especificacao_v2_intensivo.md`. História e falas: `contexto/13_mundo_e_roteiro.md`. Siga as duas ao pé da letra; não invente telas, personagens ou regras.

1. Confirme com o Gustavo o prazo: se a entrega for em menos de 1 dia e as mídias reais ainda não estiverem no jogo, recomende entregar a v1 primeiro.
2. Copie `jogo/` para `jogo_v1/` (cópia de segurança; nunca apague).
3. Em `jogo/js/dados.js`, acrescente sem mudar o que existe: falas da gerente, falas novas do Quadrinho, textos dos cartões, rivais e tabela de dias. Atualize os textos de `fala_01` e `fala_06` conforme o roteiro v2 e avise que precisam ser regravados.
4. Em `jogo/js/jogo.js`, nesta ordem, testando ao fim de cada passo com `node ferramentas/testar_jogo.js jogo capturas`:
   1. estado novo e calendário (dia 1 e 2) + chegada e manhã com a gerente;
   2. quadro kanban com cartões gerados por dia (reaproveitar os minigames da v1 como tarefas);
   3. encerrar o dia + resumo + retorno da manhã seguinte;
   4. avaliação final (fim do dia 2) com ranking;
   5. finais por posição e atalho de apresentação (tecla P).
5. Remova da interface o que saiu na v2: final "o robô ficou com a vaga" e os nomes Beto/Ana/Carla/Davi.
6. Atualize `ferramentas/testar_jogo.js` para o fluxo novo (usar o atalho para chegar ao dia 2) e garanta `OK` e `ERROS: []`.
7. Atualize `contexto/03_escopo_do_jogo.md` (passa a descrever a v2), `ferramentas/gerar_relatorio.py` e `ferramentas/gerar_slides.js` (fluxo, finais, telas) e registre em `contexto/10_historico_de_decisoes.md`.
8. Rode o agente `revisor-requisitos` e relate ao Gustavo o que foi testado e o que não foi.
