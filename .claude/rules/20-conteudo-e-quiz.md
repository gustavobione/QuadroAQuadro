---
paths:
  - "jogo/js/dados.js"
  - "contexto/05_manual_e_quiz.md"
  - "jogo_godot_rascunho/scripts/dados.gd"
---

# Conteúdo do manual e do quiz

- O conteúdo segue os slides da disciplina (*A Animação*, *Animação Digital*, *Animação Assistida por Computador*, prof. L. R. França Neto) e PAULA FILHO (2000). Não acrescente fatos de fora disso sem o Gustavo pedir; se ele mandar os slides, confira neles.
- Banco: 30 perguntas `{cat, p, certa, erradas[3]}`, `cat` ∈ `stopmotion` | `fps` | `manual`. Manter pelo menos 15 no banco e as categorias `stopmotion` e `fps` com perguntas suficientes (o sorteio garante 1 de cada).
- Cada pergunta: uma única alternativa certa, sem ambiguidade; as erradas plausíveis; nada que dependa de opinião.
- Toda pergunta precisa ser respondível pelo que está no manual ou nos minigames.
- Falas com áudio (`fala_01`…`fala_06`) precisam bater com o que o Gustavo gravou. Mudou o texto? Avise que ele precisa regravar.
- Depois de mudar `dados.js`, regenere `contexto/05_manual_e_quiz.md` e rode o teste do jogo.
