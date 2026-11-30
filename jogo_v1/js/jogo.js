// Quadro a Quadro - demo educativa sobre Animação para Sistemas Multimídia.
// Navegação não-linear: a partir da mesa, o jogador escolhe a ordem das tarefas,
// pode refazê-las e consultar o manual a qualquer momento.

(function () {
  "use strict";

  const D = window.DADOS;
  const M = Object.assign({ quadros: [], img: {}, audio: {}, video: null }, window.MANIFESTO || {});
  const palco = document.getElementById("palco");

  const estado = {
    feito: { stopmotion: false, fps: false },
    avaliacaoAnunciada: false,
    manualVisto: false,
    pagina: 0,
    musica: true,
    musicaIniciada: false,
    quiz: null
  };

  let tela, camadaDialogo, quadros = [], timers = [], vozAtual = null;

  // ------------------------------------------------------------ utilidades

  function el(tag, cls, pai, txt) {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (txt !== undefined) e.textContent = txt;
    if (pai) pai.appendChild(e);
    return e;
  }

  function pos(e, x, y, w, h) {
    e.style.position = "absolute";
    e.style.left = x + "px";
    e.style.top = y + "px";
    if (w !== undefined) e.style.width = w + "px";
    if (h !== undefined) e.style.height = h + "px";
    return e;
  }

  function embaralhar(lista) {
    const a = lista.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }

  function intervalo(fn, ms) { const id = setInterval(fn, ms); timers.push(id); return id; }
  function limparTimers() { timers.forEach(clearInterval); timers = []; }

  function ajustarPalco() {
    const s = Math.min(window.innerWidth / 1280, window.innerHeight / 720);
    palco.style.transform = "translate(-50%, -50%) scale(" + s + ")";
  }

  // ------------------------------------------------------------ áudio

  function audio(nome) {
    const src = M.audio[nome];
    if (!src) return null;
    const a = new Audio(src);
    a.preload = "auto";
    return a;
  }

  function pararVoz() { if (vozAtual) { vozAtual.pause(); vozAtual = null; } }

  function tocarVoz(nome) {
    pararVoz();
    if (!nome) return;
    const a = audio(nome);
    if (a) { vozAtual = a; a.play().catch(function () {}); }
  }

  function sfx(nome) {
    const a = audio(nome);
    if (a) { a.volume = 0.8; a.play().catch(function () {}); }
  }

  function iniciarMusica() {
    if (estado.musicaIniciada) return;
    estado.musicaIniciada = true;
    if (window.TRILHA_MIDI) window.MIDI.tocar(window.TRILHA_MIDI);
    window.MIDI.volume(estado.musica ? 0.45 : 0);
  }

  // ------------------------------------------------------------ mídias provisórias

  function quadrosProvisorios(qtd) {
    const lista = [];
    const c = document.createElement("canvas");
    c.width = 480; c.height = 270;
    const g = c.getContext("2d");
    for (let k = 0; k < qtd; k++) {
      g.fillStyle = "#2b3a55"; g.fillRect(0, 0, 480, 270);
      g.fillStyle = "#4a5a7a"; g.fillRect(0, 225, 480, 45);
      const x = 30 + 400 * k / (qtd - 1);
      const y = 200 - 140 * Math.sin(Math.PI * k / (qtd - 1));
      g.fillStyle = "#ff8a3d"; g.beginPath(); g.arc(x, y, 22, 0, Math.PI * 2); g.fill();
      g.fillStyle = "rgba(255,255,255,.5)"; g.font = "16px sans-serif"; g.fillText("quadro provisório", 12, 24);
      lista.push(c.toDataURL("image/png"));
    }
    return lista;
  }

  const ROBO_PROVISORIO = "data:image/svg+xml;utf8," + encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 160">' +
    '<rect x="56" y="4" width="8" height="18" fill="#aab3cc"/><circle cx="60" cy="6" r="6" fill="#ff8a3d"/>' +
    '<rect x="14" y="22" width="92" height="70" rx="14" fill="#aab3cc"/><rect x="24" y="32" width="72" height="50" rx="8" fill="#141a26"/>' +
    '<circle cx="46" cy="55" r="7" fill="#7fe3ff"/><circle cx="74" cy="55" r="7" fill="#7fe3ff"/>' +
    '<rect x="30" y="98" width="60" height="50" rx="10" fill="#8a93ad"/><text x="60" y="130" font-size="11" text-anchor="middle" fill="#1e2433">provisório</text></svg>');

  function srcRobo() { return M.img.robo || ROBO_PROVISORIO; }

  function roboImg(cls) {
    const i = el("img", "robo " + (cls || ""));
    i.src = srcRobo();
    i.alt = "Robô Quadrinho";
    return i;
  }

  // Ícones da mesa (interface desenhada em código).
  const ICONES = {
    stopmotion: '<svg viewBox="0 0 100 100"><rect x="8" y="22" width="84" height="56" rx="6" fill="#3a4566"/><g fill="#141a26"><rect x="14" y="27" width="8" height="7" rx="1"/><rect x="30" y="27" width="8" height="7" rx="1"/><rect x="46" y="27" width="8" height="7" rx="1"/><rect x="62" y="27" width="8" height="7" rx="1"/><rect x="78" y="27" width="8" height="7" rx="1"/><rect x="14" y="66" width="8" height="7" rx="1"/><rect x="30" y="66" width="8" height="7" rx="1"/><rect x="46" y="66" width="8" height="7" rx="1"/><rect x="62" y="66" width="8" height="7" rx="1"/><rect x="78" y="66" width="8" height="7" rx="1"/></g><rect x="14" y="38" width="22" height="24" fill="#ffd2b0"/><rect x="39" y="38" width="22" height="24" fill="#ffb27a"/><rect x="64" y="38" width="22" height="24" fill="#ff8a3d"/></svg>',
    fps: '<svg viewBox="0 0 100 100"><circle cx="50" cy="56" r="34" fill="#3a4566"/><circle cx="50" cy="56" r="27" fill="#141a26"/><rect x="44" y="10" width="12" height="10" rx="2" fill="#aab3cc"/><line x1="50" y1="56" x2="66" y2="40" stroke="#ff8a3d" stroke-width="6" stroke-linecap="round"/><text x="50" y="80" font-size="13" fill="#aab3cc" text-anchor="middle" font-family="sans-serif">FPS</text></svg>',
    manual: '<svg viewBox="0 0 100 100"><path d="M50 26 C38 18 22 18 12 22 V82 C22 78 38 78 50 86 C62 78 78 78 88 82 V22 C78 18 62 18 50 26Z" fill="#f3ead8"/><path d="M50 26 V86" stroke="#c9b892" stroke-width="3"/><g stroke="#c9b892" stroke-width="3"><line x1="20" y1="36" x2="42" y2="36"/><line x1="20" y1="48" x2="42" y2="48"/><line x1="58" y1="36" x2="80" y2="36"/><line x1="58" y1="48" x2="80" y2="48"/></g></svg>',
    tv: '<svg viewBox="0 0 100 100"><rect x="10" y="22" width="80" height="54" rx="8" fill="#3a4566"/><rect x="17" y="29" width="66" height="40" rx="4" fill="#141a26"/><polygon points="44,40 44,58 60,49" fill="#ff8a3d"/><rect x="38" y="78" width="24" height="6" fill="#aab3cc"/></svg>',
    elevador: '<svg viewBox="0 0 100 100"><rect x="22" y="12" width="56" height="78" rx="6" fill="#3a4566"/><rect x="28" y="22" width="20" height="62" fill="#141a26"/><rect x="52" y="22" width="20" height="62" fill="#141a26"/><polygon points="50,4 44,10 56,10" fill="#ff8a3d"/><circle cx="84" cy="44" r="5" fill="#ff8a3d"/><circle cx="84" cy="58" r="5" fill="#aab3cc"/></svg>'
  };

  // ------------------------------------------------------------ blocos de interface

  function novaTela(fundo) {
    limparTimers();
    pararVoz();
    tela.innerHTML = "";
    tela.className = "tela " + (fundo === "liso" ? "fundo-liso" : "fundo-mesa");
  }

  function botao(txt, acao, cls, pai) {
    const b = el("button", "btn " + (cls || ""), pai || tela, txt);
    b.addEventListener("click", function () { sfx("sfx_clique"); acao(b); });
    return b;
  }

  function faixa(titulo, comMusica) {
    const f = el("div", "faixa-titulo", tela);
    el("span", "", f, titulo);
    el("span", "espaco", f);
    if (comMusica) botaoMusica(f);
    return f;
  }

  function botaoMusica(pai) {
    const b = botao("", function () {
      estado.musica = !estado.musica;
      window.MIDI.volume(estado.musica ? 0.45 : 0);
      b.textContent = "Música: " + (estado.musica ? "ligada" : "desligada");
    }, "pequeno", pai);
    b.textContent = "Música: " + (estado.musica ? "ligada" : "desligada");
    return b;
  }

  // Toca uma sequência de quadros (índices de `quadros`) em loop.
  function playerQuadros(pai, seq, fps) {
    const p = el("div", "player", pai);
    const img = el("img", "", p);
    img.alt = "Animação quadro a quadro";
    if (!seq.length) return p;
    let i = 0;
    img.src = quadros[seq[0]];
    intervalo(function () { i = (i + 1) % seq.length; img.src = quadros[seq[i]]; }, 1000 / fps);
    return p;
  }

  // Bola que atravessa a tela em 1 segundo, desenhada em `fps` quadros por segundo.
  function demoFps(pai, x, y, w, h, fps) {
    const caixa = pos(el("div", "demo-fps", pai), x, y, w, h);
    const c = el("canvas", "", caixa);
    c.width = w; c.height = h;
    const g = c.getContext("2d");
    const st = { fps: fps, k: 0, id: null };
    function desenhar() {
      const q = st.k % st.fps;
      const bx = 50 + (w - 100) * q / (st.fps - 1);
      g.fillStyle = "#141a26"; g.fillRect(0, 0, w, h);
      g.fillStyle = "#2b3a55"; g.fillRect(0, h - 26, w, 26);
      g.fillStyle = "#ff8a3d"; g.beginPath(); g.arc(bx, h - 56, 30, 0, Math.PI * 2); g.fill();
      g.fillStyle = "#aab3cc"; g.font = "18px Segoe UI, sans-serif";
      g.fillText(st.fps + " fps  |  quadro " + (q + 1) + " de " + st.fps, 16, 28);
      st.k++;
    }
    function iniciar() {
      if (st.id) { clearInterval(st.id); timers = timers.filter(function (t) { return t !== st.id; }); }
      st.k = 0; desenhar();
      st.id = intervalo(desenhar, 1000 / st.fps);
    }
    iniciar();
    return { trocar: function (f) { st.fps = f; iniciar(); } };
  }

  // Balão do robô dentro de uma tela (não bloqueia o jogo).
  function balao(x, y, w) {
    const b = pos(el("div", "balao painel", tela), x, y, w);
    const r = roboImg();
    b.appendChild(r);
    const col = el("div", "", b);
    el("div", "balao-nome", col, D.ROBO);
    const t = el("div", "balao-texto", col);
    return {
      falar: function (texto, humor, aud) {
        t.textContent = texto;
        r.className = "robo";
        void r.offsetWidth;
        if (humor) r.classList.add(humor);
        tocarVoz(aud || "");
      }
    };
  }

  function dialogo(falas, aoFim) {
    let i = 0, escrever = null;
    function passo() {
      camadaDialogo.innerHTML = "";
      if (escrever) { clearInterval(escrever); escrever = null; }
      if (i >= falas.length) {
        camadaDialogo.classList.remove("ativa");
        pararVoz();
        if (aoFim) aoFim();
        return;
      }
      camadaDialogo.classList.add("ativa");
      const f = falas[i];
      const r = roboImg("dialogo-robo flutuar");
      camadaDialogo.appendChild(r);
      const caixa = el("div", "dialogo-caixa painel", camadaDialogo);
      el("div", "dialogo-nome", caixa, D.ROBO);
      const t = el("div", "dialogo-texto", caixa);
      let n = 0;
      escrever = setInterval(function () {
        n += 2; t.textContent = f.texto.slice(0, n);
        if (n >= f.texto.length) { clearInterval(escrever); escrever = null; }
      }, 30);
      const b = botao("Continuar >", function () { i++; passo(); }, "principal", caixa);
      b.focus();
      tocarVoz(f.audio);
    }
    passo();
  }

  // ------------------------------------------------------------ título e créditos

  function telaTitulo() {
    novaTela();
    const topo = el("div", "titulo-logo", tela);
    if (M.img.logo) {
      const l = el("img", "pulsar", topo); l.src = M.img.logo; l.alt = "Quadro a Quadro";
    } else {
      el("div", "logo-texto pulsar", topo, "QUADRO A QUADRO");
    }
    el("div", "titulo-sub", tela, "Semana de treinamento: uma demo sobre animação");
    const bs = el("div", "titulo-botoes", tela);
    botao("Começar", function () { iniciarMusica(); iniciarJogo(); }, "principal", bs);
    botao("Créditos", telaCreditos, "", bs);
    const flip = el("div", "flip", tela);
    playerQuadros(flip, quadros.map(function (_, k) { return k; }), 8).style.cssText = "width:100%;height:100%";
    const m = el("div", "", tela);
    pos(m, 24, 650);
    botaoMusica(m);
  }

  function iniciarJogo() {
    novaTela();
    dialogo([D.FALAS.abertura], telaMesa);
  }

  function telaCreditos() {
    novaTela("liso");
    faixa("Créditos");
    const c = el("div", "creditos", tela);
    [
      "Quadro a Quadro",
      "Demo educativa sobre Animação como recurso para Sistemas Multimídia",
      "",
      "Fotos, vídeo, sons, desenhos e música: Gustavo Teixeira Bione",
      "Feito em HTML5, CSS e JavaScript",
      "Apoio na programação: Claude (assistente de IA)",
      "",
      "Sistemas Multimídia, 2026"
    ].forEach(function (linha) { el("div", "", c, linha || " "); });
    const b = botao("Voltar", telaTitulo, "principal");
    pos(b, 530, 610, 220);
  }

  // ------------------------------------------------------------ mesa (tela central)

  function telaMesa() {
    novaTela();
    faixa("Sua mesa: escolha uma tarefa, em qualquer ordem", true);
    const itens = [
      { nome: "Tarefa: Stop Motion", icone: "stopmotion", acao: stopmotionInicio, chave: "stopmotion" },
      { nome: "Tarefa: FPS", icone: "fps", acao: fpsInicio, chave: "fps" },
      { nome: "Manual do Estagiário", icone: "manual", acao: manualInicio },
      { nome: "TV: bastidores", icone: "tv", acao: telaTv },
      { nome: "Elevador", icone: "elevador", acao: telaElevador }
    ];
    const linha = el("div", "cartoes", tela);
    itens.forEach(function (it) {
      const c = el("div", "cartao", linha);
      const ic = el("div", "icone", c);
      ic.innerHTML = ICONES[it.icone];
      el("div", "nome", c, it.nome);
      if (it.chave && estado.feito[it.chave]) el("div", "selo", c, "Concluída");
      c.tabIndex = 0;
      c.addEventListener("click", function () { sfx("sfx_clique"); it.acao(); });
    });

    const feitas = (estado.feito.stopmotion ? 1 : 0) + (estado.feito.fps ? 1 : 0);
    const b = balao(40, 420, 700);
    if (feitas === 2) {
      b.falar("Tarefas concluídas! A gerente quer falar com você.", "feliz");
      pos(botao("Fazer a avaliação", quizIniciar, "principal"), 800, 465, 400, 64);
    } else {
      b.falar("Tarefas concluídas: " + feitas + " de 2. Dá para refazer e consultar o manual quando quiser.");
      const a = pos(el("div", "aviso", tela, "A avaliação surpresa aparece depois das 2 tarefas."), 800, 455, 400);
      a.style.minHeight = "84px";
    }
    pos(botao("Menu inicial", telaTitulo), 800, 590, 400, 50);

    if (feitas === 2 && !estado.avaliacaoAnunciada) {
      estado.avaliacaoAnunciada = true;
      dialogo([D.FALAS.avaliacao], quizIniciar);
    }
  }

  // ------------------------------------------------------------ revisão com carimbo

  function carimbo(tipo, x, y) {
    const c = pos(el("div", "carimbo " + tipo, tela), x, y);
    const src = M.img["carimbo_" + tipo];
    if (src) { const i = el("img", "", c); i.src = src; c.style.border = "none"; c.style.background = "none"; }
    else c.textContent = tipo.toUpperCase();
    sfx("sfx_carimbo");
  }

  // Cada entrega: {titulo, certa, motivo, seq (quadros) ou fps}.
  function inspecao(regra, entregas, i, aoFim) {
    novaTela();
    faixa("Mesa de revisão: carimbe a entrega");
    const e = entregas[i];
    pos(el("div", "", tela, regra), 60, 80, 1160).style.cssText += ";font-size:22px;color:var(--destaque)";
    pos(el("div", "", tela, e.titulo), 60, 116, 700).style.fontSize = "22px";
    if (e.seq) pos(playerQuadros(tela, e.seq, 8), 60, 156, 640, 360);
    else demoFps(tela, 60, 156, 700, 260, e.fps);
    const b = balao(760, 156, 470);
    b.falar("Assista com atenção e carimbe. Aprovado ou devolvido?");
    const botoes = [];
    function escolher(resposta) {
      botoes.forEach(function (x) { x.disabled = true; });
      carimbo(resposta, 840, 340);
      if (resposta === e.certa) { sfx("sfx_acerto"); b.falar("Isso! " + e.motivo, "feliz"); }
      else { sfx("sfx_erro"); b.falar("Hmm, não. " + e.motivo, "confuso"); }
      const ultimo = i + 1 >= entregas.length;
      pos(botao(ultimo ? "Concluir tarefa" : "Próxima entrega >", function () {
        if (ultimo) aoFim(); else inspecao(regra, entregas, i + 1, aoFim);
      }, "principal"), 820, 600, 400, 56);
    }
    botoes.push(pos(botao("APROVADO", function () { escolher("aprovado"); }, "verde"), 60, 560, 300, 64));
    botoes.push(pos(botao("DEVOLVIDO", function () { escolher("devolvido"); }, "vermelho"), 400, 560, 300, 64));
  }

  function tarefaConcluida(chave, nome) {
    estado.feito[chave] = true;
    novaTela();
    dialogo([{ texto: "Tarefa \"" + nome + "\" concluída! Volte para a mesa e escolha a próxima.", audio: "" }], telaMesa);
  }

  // ------------------------------------------------------------ minigame: Stop Motion

  function stopmotionInicio() {
    novaTela();
    dialogo([D.FALAS.stopmotion], stopmotionMontar);
  }

  function stopmotionMontar() {
    novaTela();
    faixa("Tarefa: Stop Motion");
    const n = quadros.length;
    const ordem = quadros.map(function (_, k) { return k; });
    let mistura = embaralhar(ordem);
    while (mistura.join() === ordem.join()) mistura = embaralhar(ordem);
    const seq = [];
    el("div", "instrucao", tela, "Clique nas fotos na ordem em que o movimento acontece. Depois teste a animação.");
    const linha = el("div", "linha-tempo", tela);
    const grade = el("div", "grade", tela);
    const preview = pos(el("div", "player", tela), 830, 192, 420, 236);
    const b = balao(830, 440, 420);
    b.falar("As fotos estão embaralhadas. Monte a sequência na linha de cima.");
    const miniaturas = {};

    function desenharLinha(marcar) {
      linha.innerHTML = "";
      for (let k = 0; k < n; k++) {
        const s = el("div", "slot" + (k === marcar ? " marcado" : ""), linha);
        if (k < seq.length) { const im = el("img", "", s); im.src = quadros[seq[k]]; }
        else s.textContent = k + 1;
      }
    }

    mistura.forEach(function (idx) {
      const m = el("div", "miniatura", grade);
      const im = el("img", "", m); im.src = quadros[idx]; im.alt = "Foto do stop motion";
      miniaturas[idx] = m;
      m.addEventListener("click", function () {
        if (seq.length >= n) return;
        seq.push(idx); m.classList.add("usada"); sfx("sfx_clique"); desenharLinha();
      });
    });

    function desfazer() {
      if (!seq.length) return;
      miniaturas[seq.pop()].classList.remove("usada");
      desenharLinha();
    }

    function testar() {
      preview.innerHTML = "";
      limparTimers();
      if (seq.length < n) { b.falar("Ainda faltam " + (n - seq.length) + " quadros na linha do tempo.", "confuso"); return; }
      const p = playerQuadros(preview, seq.slice(), 8);
      p.style.cssText = "width:100%;height:100%";
      if (seq.join() === ordem.join()) {
        sfx("sfx_acerto");
        b.falar("Sequência perfeita! Agora revise as entregas da equipe.", "feliz", "fala_04");
        pos(botao("Revisar entregas >", stopmotionInspecao, "principal"), 830, 610, 420, 56);
      } else {
        let errado = 0;
        while (errado < n && seq[errado] === errado) errado++;
        sfx("sfx_erro");
        desenharLinha(errado);
        b.falar("Veja a animação: ela dá um pulo. O quadro da posição " + (errado + 1) + " está fora de ordem.", "confuso", "fala_05");
      }
    }

    desenharLinha();
    const barra = pos(el("div", "barra-botoes", tela), 30, 598);
    botao("Desfazer", desfazer, "", barra);
    botao("Limpar", function () { while (seq.length) desfazer(); }, "", barra);
    botao("Testar animação", testar, "principal", barra);
    botao("Voltar à mesa", telaMesa, "", barra);
  }

  function stopmotionInspecao() {
    const n = quadros.length;
    const certa = quadros.map(function (_, k) { return k; });
    const trocada = certa.slice();
    const a = Math.floor(n / 3), z = Math.floor(2 * n / 3);
    [trocada[a], trocada[z]] = [trocada[z], trocada[a]];
    inspecao("Regra do estúdio: os quadros precisam estar na ordem certa.", [
      { titulo: "Entrega 1 de 2: animador Beto", seq: trocada, certa: "devolvido", motivo: "Dois quadros estão trocados, por isso o movimento dá um pulo." },
      { titulo: "Entrega 2 de 2: animadora Ana", seq: certa, certa: "aprovado", motivo: "Todos os quadros estão na ordem certa: o movimento é contínuo." }
    ], 0, function () { tarefaConcluida("stopmotion", "Stop Motion"); });
  }

  // ------------------------------------------------------------ minigame: FPS

  function fpsInicio() {
    novaTela();
    dialogo([D.FALAS.fps], fpsAprender);
  }

  function fpsAprender() {
    novaTela();
    faixa("Tarefa: FPS (quadros por segundo)");
    pos(el("div", "", tela, "A bola atravessa a tela em 1 segundo. Troque o FPS: o tempo é o mesmo, mas com mais quadros por segundo o movimento fica mais suave. Jogos em tempo real precisam de pelo menos 15 fps."), 60, 76, 1160).style.fontSize = "21px";
    const demo = demoFps(tela, 60, 150, 1160, 230, 6);
    const info = pos(el("div", "info", tela), 60, 392, 1160);
    const b = balao(760, 450, 460);
    b.falar("Teste os três valores. Qual deixa a bola mais suave?");
    const testados = {};
    const prox = pos(botao("Revisar entregas >", fpsInspecao, "principal"), 760, 612, 460, 56);
    prox.style.display = "none";
    function definir(f) {
      demo.trocar(f);
      testados[f] = true;
      info.textContent = f + " fps: cada quadro fica " + (1 / f).toFixed(2).replace(".", ",") + " s na tela; em 1 segundo são " + f + " quadros.";
      if (Object.keys(testados).length >= 3) {
        prox.style.display = "";
        b.falar("Viu? 24 fps é bem mais suave que 6. Agora revise as entregas.", "feliz", "fala_04");
      }
    }
    definir(6);
    const barra = pos(el("div", "barra-botoes", tela), 60, 460);
    [6, 12, 24].forEach(function (f) { pos(botao(f + " fps", function () { definir(f); }, "", barra), 0, 0, 200, 64).style.position = "static"; });
    pos(botao("Voltar à mesa", telaMesa), 60, 612, 220, 56);
  }

  function fpsInspecao() {
    const entregas = embaralhar([
      { fps: 6, certa: "devolvido", motivo: "Está em 6 fps: o movimento fica travado e o cliente pediu 24." },
      { fps: 24, certa: "aprovado", motivo: "Está em 24 fps, como o cliente pediu: o movimento é suave." }
    ]);
    entregas[0].titulo = "Entrega 1 de 2: animadora Carla";
    entregas[1].titulo = "Entrega 2 de 2: animador Davi";
    inspecao("Regra do cliente: a animação deve estar em 24 fps.", entregas, 0, function () { tarefaConcluida("fps", "FPS"); });
  }

  // ------------------------------------------------------------ manual

  function manualInicio() {
    if (estado.manualVisto) { telaManual(); return; }
    estado.manualVisto = true;
    novaTela();
    dialogo([D.FALAS.manual], telaManual);
  }

  function telaManual() {
    novaTela();
    faixa("Manual do Estagiário");
    const ind = el("div", "indice", tela);
    D.MANUAL.forEach(function (pg, k) {
      botao(pg.titulo, function () { estado.pagina = k; telaManual(); }, k === estado.pagina ? "principal" : "", ind);
    });
    const atual = D.MANUAL[estado.pagina];
    const folha = el("div", "folha", tela);
    el("h2", "", folha, atual.titulo);
    if (atual.imagem === "quadros") {
      const il = el("div", "ilustra", folha);
      playerQuadros(il, quadros.map(function (_, k) { return k; }), 8).style.cssText = "width:100%;height:100%";
    }
    let lista = null;
    atual.texto.split("\n").forEach(function (l) {
      if (!l.trim()) { lista = null; return; }
      if (l.indexOf("- ") === 0) { if (!lista) lista = el("ul", "", folha); el("li", "", lista, l.slice(2)); }
      else { lista = null; el("p", "", folha, l); }
    });
    pos(botao("< Anterior", function () { estado.pagina = Math.max(0, estado.pagina - 1); telaManual(); }), 380, 620, 200, 50);
    pos(botao("Próxima >", function () { estado.pagina = Math.min(D.MANUAL.length - 1, estado.pagina + 1); telaManual(); }), 600, 620, 200, 50);
    pos(botao("Voltar à mesa", telaMesa), 1030, 620, 220, 50);
  }

  // ------------------------------------------------------------ TV e elevador

  function telaTv() {
    novaTela();
    faixa("TV da mesa: bastidores da produção");
    const mol = el("div", "moldura-tv", tela);
    if (M.video) {
      const v = el("video", "", mol);
      v.src = M.video; v.controls = true; v.autoplay = true;
      v.addEventListener("play", function () { window.MIDI.volume(0); });
      v.addEventListener("pause", function () { window.MIDI.volume(estado.musica ? 0.45 : 0); });
      v.addEventListener("ended", function () { window.MIDI.volume(estado.musica ? 0.45 : 0); });
    } else {
      mol.textContent = "Vídeo de bastidores em breve.";
    }
    pos(botao("Voltar à mesa", function () { window.MIDI.volume(estado.musica ? 0.45 : 0); telaMesa(); }), 870, 620, 220, 50);
  }

  function telaElevador() {
    novaTela();
    faixa("Elevador do estúdio");
    const p = el("div", "painel-elevador", tela);
    const b = balao(680, 140, 520);
    b.falar("Este elevador leva aos outros setores do estúdio.");
    [["3º andar: Música e voz", false], ["2º andar: Vídeo", false], ["1º andar: Áudio", false], ["Térreo: Animação (você está aqui)", true]].forEach(function (a) {
      botao(a[1] ? a[0] : a[0] + "  (trancado)", function () {
        if (a[1]) b.falar("Você já está no setor de Animação. Volte para a mesa e continue o treinamento.", "feliz");
        else { sfx("sfx_erro"); b.falar("Trancado! Esse setor só abre no jogo completo, e depois que você for contratado.", "confuso"); }
      }, a[1] ? "verde" : "trancado", p);
    });
    pos(botao("Voltar à mesa", telaMesa), 1030, 640, 220, 50);
  }

  // ------------------------------------------------------------ quiz

  function quizIniciar() {
    const todas = embaralhar(D.QUIZ);
    const escolha = [];
    ["stopmotion", "fps"].forEach(function (cat) {
      const q = todas.find(function (x) { return x.cat === cat && escolha.indexOf(x) < 0; });
      if (q) escolha.push(q);
    });
    todas.forEach(function (q) { if (escolha.length < 10 && escolha.indexOf(q) < 0) escolha.push(q); });
    estado.quiz = { lista: embaralhar(escolha), i: 0, acertos: 0 };
    quizPergunta();
  }

  function quizPergunta() {
    const z = estado.quiz;
    const q = z.lista[z.i];
    novaTela();
    faixa("Avaliação surpresa: pergunta " + (z.i + 1) + " de " + z.lista.length);
    el("div", "", el("div", "progresso", tela)).style.width = (100 * z.i / z.lista.length) + "%";
    el("div", "pergunta painel", tela, q.p);
    const op = el("div", "opcoes", tela);
    const fb = el("div", "feedback", tela);
    const botoes = embaralhar([q.certa].concat(q.erradas)).map(function (texto) {
      return botao(texto, function (bt) {
        botoes.forEach(function (x) { x.disabled = true; if (x.textContent === q.certa) x.classList.add("certo"); });
        if (texto === q.certa) { z.acertos++; fb.textContent = "Correto!"; fb.style.color = "var(--ok)"; sfx("sfx_acerto"); }
        else { bt.classList.add("errado"); fb.textContent = "Resposta certa: " + q.certa; fb.style.color = "#ff9a9d"; sfx("sfx_erro"); }
        const ultima = z.i + 1 >= z.lista.length;
        pos(botao(ultima ? "Ver resultado" : "Próxima pergunta >", function () {
          z.i++;
          if (z.i >= z.lista.length) quizResultado(); else quizPergunta();
        }, "principal"), 860, 590, 360, 56);
      }, "", op);
    });
  }

  function quizResultado() {
    const z = estado.quiz;
    const pct = Math.round(100 * z.acertos / z.lista.length);
    novaTela();
    faixa("Resultado da avaliação");
    let titulo, detalhe;
    if (pct >= 70) { titulo = "Contratado!"; detalhe = "A gerente gostou do que viu. Bem-vindo à equipe de animação. (Fim da demo)"; }
    else if (pct >= 50) { titulo = "Mais uma semana de treinamento"; detalhe = "Quase lá! Revise o manual e refaça as tarefas antes de tentar de novo."; }
    else { titulo = "O robô ficou com a vaga"; detalhe = "O Quadrinho foi contratado no seu lugar. Revise o manual e tente de novo."; }
    const r = pos(roboImg(pct >= 70 || pct < 50 ? "feliz" : "confuso"), 90, 130, 300, 400);
    r.addEventListener("animationend", function () { r.classList.add("flutuar"); });
    const c = el("div", "resultado painel", tela);
    el("div", "pct", c, pct + "%");
    el("div", "sub", c, z.acertos + " acertos em " + z.lista.length + " perguntas");
    el("div", "titulo", c, titulo);
    el("div", "detalhe", c, detalhe);
    sfx(pct >= 70 ? "sfx_acerto" : "sfx_erro");
    tocarVoz(pct >= 70 ? "fala_04" : "");
    pos(botao("Refazer (novo sorteio)", quizIniciar, "principal"), 80, 600, 360, 56);
    pos(botao("Voltar à mesa", telaMesa), 460, 600, 300, 56);
    pos(botao("Créditos", telaCreditos), 780, 600, 220, 56);
  }

  // ------------------------------------------------------------ início

  function iniciar() {
    tela = el("div", "tela fundo-mesa", palco);
    camadaDialogo = el("div", "camada-dialogo", palco);
    quadros = M.quadros.length >= 4 ? M.quadros.slice(0, 12) : quadrosProvisorios(12);
    ajustarPalco();
    window.addEventListener("resize", ajustarPalco);
    telaTitulo();
  }

  // Ganchos para testes automáticos.
  window.QUADRO = { estado: estado, telaMesa: telaMesa, quizIniciar: quizIniciar, quadros: function () { return quadros; } };

  iniciar();
})();
