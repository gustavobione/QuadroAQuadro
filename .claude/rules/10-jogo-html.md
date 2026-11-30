---
paths:
  - "jogo/**"
---

> **Abandonado em 30/11:** o jogo final é só Godot. Não mantenha nem teste o HTML. Exceção: `jogo/js/dados.js` continua sendo a fonte dos textos (gera o `dados.gd`).

# Jogo HTML (`jogo/`)

- Tem que abrir com dois cliques em `jogo/index.html`, em `file://`, **sem internet e sem servidor**, no Chrome e no Edge.
  - Proibido: `fetch`/`XMLHttpRequest` de arquivos locais, `import`/módulos ES, CDN, npm, bundler, TypeScript.
  - Scripts são clássicos, carregados em ordem no `index.html`: `manifesto.js`, `trilha_midi.js`, `dados.js`, `midi.js`, `jogo.js`.
- `jogo/js/manifesto.js` e `jogo/js/trilha_midi.js` são **gerados** por `ferramentas/processar_midias.py`. Não edite à mão; rode o script.
- `jogo/js/dados.js` é a única fonte de falas, manual e quiz. Não mude o conteúdo sem pedido explícito (ver regra de conteúdo).
- Palco fixo 1280 × 720 escalado por CSS. Cores em variáveis no `css/estilo.css` (`--fundo #1e2433`, `--destaque #ff8a3d`, `--ok #2fbf71`, `--erro #e5484d`).
- Áudio só depois de um clique (política de autoplay): a música começa no botão Começar.
- Mantenha o gancho de teste `window.QUADRO` e os textos dos botões usados pelo `ferramentas/testar_jogo.js` ("Começar", "Continuar >", "Testar animação", "Limpar", "APROVADO", "DEVOLVIDO", "Voltar à mesa", "Menu inicial", "Créditos"). Se mudar algum, atualize o teste.
- Depois de qualquer mudança: `node ferramentas/testar_jogo.js jogo capturas` deve terminar com `OK` e `ERROS: []`.
