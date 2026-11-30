---
name: novo-minigame
description: Faz o jogo crescer: novo tipo de tarefa (minigame), novos dias (até 7), novos pedidos ou perguntas, sempre com o conteúdo ensinado no jogo antes de cair no quiz. Use quando o Gustavo pedir mais minigames, mais dias, mais conteúdo ou mais variedade.
---

# Novo minigame, novo dia ou novo conteúdo

Plano base e cobertura: `contexto/16_plano_minigames_e_ensino.md` (seção 6 = cada pergunta do quiz → onde é ensinada). Conteúdo só dos slides da disciplina (regra `20-conteudo-e-quiz`); ideias fora deles: liste em `contexto/17_checklists_para_completar.md` seção 5 e pergunte antes.

## 1. Combinar antes de codar

Mostre ao Gustavo, em poucas linhas: o que o jogador faz, o que ensina, qual pergunta do quiz passa a ser coberta, em que dia entra. Só implemente depois do "ok".

## 2. Dados (`jogo/js/dados.js`, depois `node ferramentas/gerar_dados_godot.js`)

- `CARTOES.<tipo>`: nome, minigame (cor em `_cor_mg`), revisao, app, tema.
- `DIAS_GODOT`: os cartões de cada dia (fixos, para garantir a cobertura) e o nível. Mais dias = mais itens no array (`TOTAL_DIAS` vem dele). O último dia tem `avaliacaoFinal: true`.
- `AJUDA` (como fazer + exemplo + porTras + página de teoria) e `AJUDA_POR_CARTAO`.
- `TUTORIAL.<tipo>` (passos com `alvo` = nome do nó ou começo do texto do botão) e `VOCE_SABIA.<tipo>`.
- Pergunta nova no `QUIZ` → mesma posição em `QUIZ_FONTES`. Pedidos de clientes: `PEDIDOS`.
- O HTML (`jogo/`) está abandonado: não precisa funcionar com as chaves novas.

## 3. Tela (`jogo_godot/scripts/main.gd`)

Siga o padrão dos minigames existentes (`_tarefa_orcamento`, `_tarefa_pedidos`, `_tarefa_celuloide`, `_tarefa_keyframe`):

- `_nova_tela(...)` + `_faixa_app(app, titulo, "◀ Área de trabalho", _tela_computador)`; trabalho à esquerda (x 24–848), ferramentas à direita (`TX`, `TW`), `_painel_quadrinho(c)` embaixo à direita.
- Progresso em `c["progresso"]` (sair no meio guarda tudo; o save grava o cartão).
- **Nada é registrado sem um botão de confirmar** ("Confirmar resposta" ou "APROVAR"). Testar/Parar só tocam. Depois do confirmar: `_registrar(c, ok)`, `_fim_tutorial`, `_meta_qualidade`, `_selo`, `_concluir_botao(c, ...)`.
- `_iniciar_tutorial(c, b, texto_padrao)` no fim da montagem da tela.
- Registre o tipo em `_criar_cartao`, `_abrir_tarefa`, `_texto_cartao` e, se tiver programa próprio, no ícone da área de trabalho (`_tela_computador`).

## 4. Teste e registro

- `_fazer_cartao` no teste precisa saber jogar o tipo novo (acertando e errando); `_conferir_cobertura` checa `QUIZ_FONTES`.
- Skill `testar-e-exportar`.
- Atualize `contexto/16_plano_minigames_e_ensino.md` (tabelas de minigames e de cobertura), `contexto/03_escopo_do_jogo.md` e o histórico.
