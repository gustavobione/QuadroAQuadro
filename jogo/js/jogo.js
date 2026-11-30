// Quadro a Quadro - demo educativa sobre Animação para Sistemas Multimídia.
// Versão 2: intensivo de 2 dias no Estúdio Lanterna Mágica.
// Navegação não-linear: no quadro kanban o jogador escolhe a ordem das tarefas
// e pode consultar o manual, a TV, o elevador e o Quadrinho a qualquer momento.

(function () {
  "use strict";

  const D = window.DADOS;
  const M = Object.assign({ quadros: [], img: {}, audio: {}, video: null }, window.MANIFESTO || {});
  const palco = document.getElementById("palco");
  const TOTAL_DIAS = D.DIAS.length;

  const estado = {
    iniciado: false,
    dia: 1,
    cartoes: [],        // do dia atual: {id, tipo, nivel, params, status, acertou, dicas}
    historico: [],      // um item por dia encerrado: {dia, total, acertos, temaMaisErrado, dicas}
    tiposVistos: [],    // tipos de cartão que já apareceram no intensivo
    final: null,        // {pct, acertos, total, ranking, posicao}
    introVista: { sm: false, fps: false },
    proximaEntrega: 10 + Math.floor(Math.random() * 30),
    manualVisto: false,
    pagina: 0,
    retornoManual: null,
    musica: true,
    musicaIniciada: false,
    quiz: null
  };

  let tela, camadaDialogo, camadaMenu, quadros = [], timers = [], vozAtual = null, proximoId = 1;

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

  function sortear(lista) { return lista[Math.floor(Math.random() * lista.length)]; }
  function inteiro(min, max) { return min + Math.floor(Math.random() * (max - min + 1)); }
  function preencher(txt, v) { return txt.replace(/\{(\w+)\}/g, function (_, k) { return v[k] !== undefined ? v[k] : ""; }); }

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

  // Retrato provisório da gerente (some quando houver gerente_<expressão> ou gerente no manifesto).
  const BOCAS = {
    satisfeita: '<path d="M44 104 Q60 118 76 104" stroke="#141a26" stroke-width="4" fill="none" stroke-linecap="round"/>',
    seria: '<line x1="46" y1="108" x2="74" y2="108" stroke="#141a26" stroke-width="4" stroke-linecap="round"/>',
    preocupada: '<path d="M44 112 Q60 100 76 112" stroke="#141a26" stroke-width="4" fill="none" stroke-linecap="round"/><line x1="38" y1="70" x2="52" y2="76" stroke="#141a26" stroke-width="3"/><line x1="82" y1="70" x2="68" y2="76" stroke="#141a26" stroke-width="3"/>'
  };
  function gerenteProvisoria(expr) {
    return "data:image/svg+xml;utf8," + encodeURIComponent(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 160">' +
      '<rect x="20" y="118" width="80" height="42" rx="14" fill="#5b6b8f"/>' +
      '<circle cx="60" cy="82" r="38" fill="#e8c4a8"/><path d="M22 80 Q24 36 60 38 Q96 36 98 80 Q90 54 60 52 Q30 54 22 80Z" fill="#3a2a22"/>' +
      '<circle cx="46" cy="84" r="4" fill="#141a26"/><circle cx="74" cy="84" r="4" fill="#141a26"/>' + (BOCAS[expr] || BOCAS.seria) +
      '<text x="60" y="152" font-size="11" text-anchor="middle" fill="#f4f4f4">provisório</text></svg>');
  }

  function srcRobo() { return M.img.robo || ROBO_PROVISORIO; }
  function srcGerente(expr) { return M.img["gerente_" + expr] || M.img.gerente || gerenteProvisoria(expr); }

  function roboImg(cls) {
    const i = el("img", "robo " + (cls || ""));
    i.src = srcRobo();
    i.alt = "Robô Quadrinho";
    return i;
  }

  function gerenteImg(expr, cls) {
    const i = el("img", "gerente " + (cls || ""));
    i.src = srcGerente(expr || "seria");
    i.alt = "Gerente " + D.GERENTE;
    return i;
  }

  // Ícones dos objetos da mesa (interface desenhada em código).
  const ICONES = {
    manual: '<svg viewBox="0 0 100 100"><path d="M50 26 C38 18 22 18 12 22 V82 C22 78 38 78 50 86 C62 78 78 78 88 82 V22 C78 18 62 18 50 26Z" fill="#f3ead8"/><path d="M50 26 V86" stroke="#c9b892" stroke-width="3"/><g stroke="#c9b892" stroke-width="3"><line x1="20" y1="36" x2="42" y2="36"/><line x1="20" y1="48" x2="42" y2="48"/><line x1="58" y1="36" x2="80" y2="36"/><line x1="58" y1="48" x2="80" y2="48"/></g></svg>',
    tv: '<svg viewBox="0 0 100 100"><rect x="10" y="22" width="80" height="54" rx="8" fill="#3a4566"/><rect x="17" y="29" width="66" height="40" rx="4" fill="#141a26"/><polygon points="44,40 44,58 60,49" fill="#ff8a3d"/><rect x="38" y="78" width="24" height="6" fill="#aab3cc"/></svg>',
    elevador: '<svg viewBox="0 0 100 100"><rect x="22" y="12" width="56" height="78" rx="6" fill="#3a4566"/><rect x="28" y="22" width="20" height="62" fill="#141a26"/><rect x="52" y="22" width="20" height="62" fill="#141a26"/><polygon points="50,4 44,10 56,10" fill="#ff8a3d"/><circle cx="84" cy="44" r="5" fill="#ff8a3d"/><circle cx="84" cy="58" r="5" fill="#aab3cc"/></svg>',
    carimbo: '<svg viewBox="0 0 40 40"><rect x="15" y="4" width="10" height="16" rx="3" fill="#141a26"/><rect x="7" y="20" width="26" height="8" rx="2" fill="#141a26"/><rect x="5" y="31" width="30" height="5" rx="1" fill="#141a26"/></svg>'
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

  // Faixa de título com o calendário do intensivo (HUD) sempre visível durante o jogo.
  function faixa(titulo, comMusica) {
    const f = el("div", "faixa-titulo", tela);
    el("span", "", f, titulo);
    el("span", "espaco", f);
    if (estado.iniciado) el("span", "calendario", f, "Dia " + estado.dia + " de " + TOTAL_DIAS);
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
  function demoFps(pai, x, y, w, h, fps, rotulo) {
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
      g.fillText(rotulo !== undefined ? rotulo : st.fps + " fps  |  quadro " + (q + 1) + " de " + st.fps, 16, 28);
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

  // Falas em sequência. Cada fala: {texto, audio} do Quadrinho ou {quem: "gerente", expr, texto}.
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
      const gerente = f.quem === "gerente";
      camadaDialogo.appendChild(gerente ? gerenteImg(f.expr, "dialogo-robo") : roboImg("dialogo-robo flutuar"));
      const caixa = el("div", "dialogo-caixa painel", camadaDialogo);
      el("div", "dialogo-nome", caixa, gerente ? D.GERENTE + " · gerente" : D.ROBO);
      const t = el("div", "dialogo-texto", caixa);
      let n = 0;
      escrever = setInterval(function () {
        n += 2; t.textContent = f.texto.slice(0, n);
        if (n >= f.texto.length) { clearInterval(escrever); escrever = null; }
      }, 30);
      const b = botao("Continuar >", function () { i++; passo(); }, "principal", caixa);
      b.focus();
      tocarVoz(gerente ? "" : f.audio);
    }
    passo();
  }

  function falaGerente(texto, expr) { return { quem: "gerente", expr: expr || "seria", texto: texto }; }

  // ------------------------------------------------------------ título e créditos

  function telaTitulo() {
    novaTela();
    const topo = el("div", "titulo-logo", tela);
    if (M.img.logo) {
      const l = el("img", "pulsar", topo); l.src = M.img.logo; l.alt = "Quadro a Quadro";
    } else {
      el("div", "logo-texto pulsar", topo, "QUADRO A QUADRO");
    }
    el("div", "titulo-sub", tela, "Intensivo de " + TOTAL_DIAS + " dias: uma demo sobre animação");
    const bs = el("div", "titulo-botoes", tela);
    botao("Começar", function () { iniciarMusica(); iniciarJogo(); }, "principal", bs);
    botao("Créditos", telaCreditos, "", bs);
    const flip = el("div", "flip", tela);
    playerQuadros(flip, quadros.map(function (_, k) { return k; }), 8).style.cssText = "width:100%;height:100%";
    const m = el("div", "", tela);
    pos(m, 24, 650);
    botaoMusica(m);
  }

  function telaCreditos() {
    novaTela("liso");
    const fc = faixa("Créditos");
    const cal = fc.querySelector(".calendario");
    if (cal) cal.remove();
    const c = el("div", "creditos", tela);
    [
      "Quadro a Quadro",
      "Demo educativa sobre Animação como recurso para Sistemas Multimídia",
      "",
      "Equipe: Gustavo Teixeira Bione (01250733) e Gabriela Caetano Correa (01701267)",
      "Fotos, vídeo, sons, desenhos e música: Gustavo Teixeira Bione",
      "Feito em HTML5, CSS e JavaScript",
      "Apoio na programação: Claude (assistente de IA)",
      "",
      "Sistemas Multimídia, 2026"
    ].forEach(function (linha) { el("div", "", c, linha || " "); });
    const b = botao("Voltar", telaTitulo, "principal");
    pos(b, 530, 610, 220);
    // Botão discreto do modo apresentação (o mesmo da tecla P).
    pos(botao("Modo apresentação (P)", abrirMenuApresentacao, "pequeno discreto"), 1010, 660, 250);
  }

  // ------------------------------------------------------------ intensivo: dias e cartões

  function reiniciarIntensivo() {
    estado.iniciado = true;
    estado.dia = 1;
    estado.historico = [];
    estado.tiposVistos = [];
    estado.final = null;
    estado.quiz = null;
    estado.retornoManual = null;
    estado.cartoes = gerarCartoes(1);
  }

  function iniciarJogo() {
    reiniciarIntensivo();
    novaTela();
    dialogo([
      falaGerente(D.FALAS_GERENTE.chegada, "seria"),
      falaGerente(D.FALAS_GERENTE.ia, "satisfeita"),
      D.FALAS.abertura
    ], function () { telaMesa(); });
  }

  function numeroEntrega() {
    estado.proximaEntrega += inteiro(1, 7);
    return "#" + String(estado.proximaEntrega).padStart(3, "0");
  }

  // Índices em ordem de um subconjunto de n quadros, espalhados pelos 12.
  function subconjunto(n) {
    const total = quadros.length;
    n = Math.min(n, total);
    const lista = [];
    for (let k = 0; k < n; k++) lista.push(Math.round(k * (total - 1) / (n - 1)));
    return lista;
  }

  function paramsMontar(nivel) {
    return { indices: subconjunto({ facil: 6, medio: 9, dificil: 12 }[nivel] || 12) };
  }

  function paramsRevisarSm(nivel) {
    const n = quadros.length;
    const certa = quadros.map(function (_, k) { return k; });
    const p = { entrega: numeroEntrega() };
    if (Math.random() < 0.5) {
      return Object.assign(p, { seq: certa, certa: "aprovado", motivo: "Todos os quadros estão na ordem certa: o movimento é contínuo." });
    }
    const erros = { facil: ["distantes"], medio: ["vizinhos", "faltando"], dificil: ["repetido", "vizinhos"] }[nivel];
    const erro = sortear(erros);
    const seq = certa.slice();
    const k = inteiro(2, n - 3);
    let motivo;
    if (erro === "distantes") {
      const a = Math.floor(n / 3), z = Math.floor(2 * n / 3);
      [seq[a], seq[z]] = [seq[z], seq[a]];
      motivo = "Dois quadros estão trocados, por isso o movimento dá um pulo.";
    } else if (erro === "vizinhos") {
      [seq[k], seq[k + 1]] = [seq[k + 1], seq[k]];
      motivo = "Dois quadros vizinhos estão trocados: o objeto vai e volta por um instante.";
    } else if (erro === "faltando") {
      seq.splice(k, 1);
      motivo = "Falta um quadro: o objeto dá um salto no meio do movimento.";
    } else {
      seq.splice(k, 0, seq[k]);
      motivo = "Um quadro está repetido: o movimento trava por um instante.";
    }
    return Object.assign(p, { seq: seq, certa: "devolvido", erro: erro, motivo: motivo });
  }

  function paramsAjustarFps(nivel) {
    const pedido = sortear([6, 12, 24]);
    return { pedido: pedido, tecnico: nivel === "dificil" };
  }

  function paramsRevisarFps(nivel) {
    const op = {
      facil: { regras: [24], entregas: [6, 24] },
      medio: { regras: [24, 12], entregas: [6, 12, 24] },
      dificil: { regras: [24, 12], entregas: [12, 24] }
    }[nivel];
    const regra = sortear(op.regras);
    const correta = Math.random() < 0.5;
    const fps = correta ? regra : sortear(op.entregas.filter(function (f) { return f !== regra; }));
    return {
      entrega: numeroEntrega(), regra: regra, fps: fps,
      certa: correta ? "aprovado" : "devolvido",
      motivo: correta
        ? "Está em " + fps + " fps, como o cliente pediu."
        : "Está em " + fps + " fps, mas o cliente pediu " + regra + " fps." + (fps < regra ? " Com menos quadros, o movimento fica travado." : " Taxa diferente do pedido muda o ritmo e o tamanho do arquivo.")
    };
  }

  function criarCartao(tipo, nivel) {
    const gerar = { montar_sm: paramsMontar, revisar_sm: paramsRevisarSm, ajustar_fps: paramsAjustarFps, revisar_fps: paramsRevisarFps }[tipo];
    return { id: proximoId++, tipo: tipo, nivel: nivel, params: gerar(nivel), status: "afazer", acertou: null, dicas: 0 };
  }

  // Gera os cartões do dia pela tabela D.DIAS.
  function gerarCartoes(dia) {
    const cfg = D.DIAS[dia - 1];
    const vistos = estado.tiposVistos;
    const tipos = [];
    function preferirNovos(lista) {
      const livres = lista.filter(function (t) { return tipos.indexOf(t) < 0; });
      const base = livres.length ? livres : lista;
      const novos = base.filter(function (t) { return vistos.indexOf(t) < 0; });
      return sortear(novos.length ? novos : base);
    }
    cfg.fixos.forEach(function (f) {
      if (f === "sm") tipos.push(preferirNovos(["montar_sm", "revisar_sm"]));
      else if (f === "fps") tipos.push(preferirNovos(["ajustar_fps", "revisar_fps"]));
      else tipos.push(f);
    });
    for (let k = 0; k < cfg.extras; k++) tipos.push(preferirNovos(cfg.extrasDe));
    tipos.forEach(function (t) { if (vistos.indexOf(t) < 0) vistos.push(t); });
    return tipos.map(function (t, k) { return criarCartao(t, cfg.nivel[k] || cfg.nivel[cfg.nivel.length - 1]); });
  }

  function textoCartao(c) {
    const p = c.params;
    switch (c.tipo) {
      case "montar_sm": return p.indices.length + " quadros";
      case "revisar_sm": return "Entrega " + p.entrega;
      case "ajustar_fps": return p.tecnico ? "pedido técnico" : "pedido: " + p.pedido + " fps";
      case "revisar_fps": return "regra: " + p.regra + " fps";
    }
    return "";
  }

  function resumoDia(cartoes) {
    const feitos = cartoes.filter(function (c) { return c.status === "feito"; });
    const erros = { sm: 0, fps: 0 };
    feitos.forEach(function (c) { if (!c.acertou) erros[D.CARTOES[c.tipo].minigame]++; });
    return {
      dia: estado.dia,
      total: cartoes.length,
      acertos: feitos.filter(function (c) { return c.acertou; }).length,
      temaMaisErrado: erros.fps > erros.sm ? "quadros por segundo" : "stop motion",
      dicas: cartoes.reduce(function (s, c) { return s + c.dicas; }, 0)
    };
  }

  // ------------------------------------------------------------ quadro kanban (tela da mesa)

  function cartaoAtivo() { return estado.cartoes.find(function (c) { return c.status === "fazendo"; }) || null; }

  function telaMesa(abrindo) {
    // Estar no quadro = não estar numa tarefa: o cartão em andamento volta para "A fazer".
    estado.cartoes.forEach(function (c) { if (c.status === "fazendo" && c.id !== abrindo) c.status = "afazer"; });
    estado.retornoManual = null;
    novaTela();
    faixa("Quadro de tarefas: escolha em qualquer ordem", true);

    const quadro = el("div", "kanban", tela);
    [["afazer", "A fazer"], ["fazendo", "Fazendo"], ["feito", "Feito"]].forEach(function (col) {
      const lista = estado.cartoes.filter(function (c) { return c.status === col[0]; });
      const coluna = el("div", "coluna", quadro);
      el("h3", "", coluna, col[1] + " (" + lista.length + ")");
      lista.forEach(function (c) {
        const info = D.CARTOES[c.tipo];
        const t = el("div", "tarefa " + info.minigame + " " + c.status, coluna);
        el("div", "", t, info.nome);
        el("div", "sub", t, textoCartao(c));
        if (info.revisao) el("div", "ico-carimbo", t).innerHTML = ICONES.carimbo;
        if (c.status === "feito") el("div", "marca " + (c.acertou ? "ok" : "erro"), t, c.acertou ? "Certo" : "Errado");
        if (c.status === "afazer" && !abrindo) {
          t.tabIndex = 0;
          t.addEventListener("click", function () { sfx("sfx_clique"); abrirCartao(c); });
        }
      });
    });

    const objetos = el("div", "objetos", tela);
    [
      { nome: "Manual do Estagiário", icone: "manual", acao: manualInicio },
      { nome: "TV: bastidores", icone: "tv", acao: telaTv },
      { nome: "Elevador", icone: "elevador", acao: telaElevador }
    ].forEach(function (it) {
      const o = el("div", "objeto", objetos);
      el("div", "icone", o).innerHTML = ICONES[it.icone];
      el("div", "nome", o, it.nome);
      o.tabIndex = 0;
      o.addEventListener("click", function () { if (!abrindo) { sfx("sfx_clique"); it.acao(); } });
    });

    const pendentes = estado.cartoes.filter(function (c) { return c.status !== "feito"; }).length;
    const ultimoDia = !!D.DIAS[estado.dia - 1].avaliacaoFinal;
    const b = balao(30, 492, 800);
    if (abrindo) {
      b.falar("Abrindo a tarefa...");
    } else if (pendentes === 0) {
      b.falar(ultimoDia ? "Quadro limpo! Agora é a avaliação final da gerente." : "Quadro limpo! Pode encerrar o dia.", "feliz");
      pos(botao(ultimoDia ? "Fazer a avaliação final" : "Encerrar o dia", ultimoDia ? avaliacaoFinal : telaFimDia, "principal"), 860, 500, 390, 64);
    } else {
      b.falar("Tarefas do dia: " + (estado.cartoes.length - pendentes) + " de " + estado.cartoes.length + " feitas. Clique num cartão de \"A fazer\". Manual, TV e eu estamos sempre aqui.");
      const a = pos(el("div", "aviso", tela, ultimoDia ? "Com o quadro vazio, começa a avaliação final." : "Com o quadro vazio, você encerra o dia."), 860, 492, 390);
      a.style.minHeight = "84px";
    }
    pos(botao("Menu inicial", telaTitulo), 860, 610, 390, 50);
  }

  function abrirCartao(c) {
    c.status = "fazendo";
    telaMesa(c.id);
    setTimeout(function () { if (c.status === "fazendo" && tela.querySelector(".kanban")) abrirTarefa(c); }, 650);
  }

  function abrirTarefa(c) {
    const mg = D.CARTOES[c.tipo].minigame;
    const abrir = { montar_sm: tarefaMontar, revisar_sm: tarefaRevisar, ajustar_fps: tarefaAjustarFps, revisar_fps: tarefaRevisar }[c.tipo];
    if (!estado.introVista[mg]) {
      estado.introVista[mg] = true;
      novaTela();
      dialogo([mg === "sm" ? D.FALAS.stopmotion : D.FALAS.fps], function () { abrir(c); });
    } else {
      abrir(c);
    }
  }

  // Marca o resultado do cartão na hora (como na v1, acerto ou erro é revelado logo).
  function registrar(c, acertou) {
    c.status = "feito";
    c.acertou = acertou;
  }

  // Botões comuns das tarefas: perguntar ao Quadrinho e voltar ao quadro.
  function botoesTarefa(c, x, y) {
    const barra = pos(el("div", "barra-botoes", tela), x, y);
    botao("Perguntar ao Quadrinho", function () { perguntarQuadrinho(c); }, "", barra);
    botao("Voltar à mesa", function () { telaMesa(); }, "", barra);
    return barra;
  }

  function perguntarQuadrinho(c) {
    const mg = D.CARTOES[c.tipo].minigame;
    const dica = D.DICAS[mg];
    c.dicas++;
    estado.pagina = dica.pagina - 1;
    estado.retornoManual = {
      cartao: c,
      texto: preencher(D.FALAS.dica.texto, { n: dica.pagina }) + " " + dica.texto
    };
    telaManual();
  }

  function concluirBotao(x, y, w) {
    return pos(botao("Concluir tarefa", function () { telaMesa(); }, "principal"), x, y, w, 56);
  }

  // ------------------------------------------------------------ revisão com carimbo

  function carimbo(tipo, x, y) {
    const c = pos(el("div", "carimbo " + tipo, tela), x, y);
    const src = M.img["carimbo_" + tipo];
    if (src) { const i = el("img", "", c); i.src = src; c.style.border = "none"; c.style.background = "none"; }
    else c.textContent = tipo.toUpperCase();
    sfx("sfx_carimbo");
  }

  // Revisar stop motion ou FPS: uma entrega, aprovar ou devolver pela regra do dia.
  function tarefaRevisar(c) {
    const p = c.params;
    const sm = c.tipo === "revisar_sm";
    novaTela();
    faixa("Mesa de revisão: carimbe a entrega");
    const regra = sm ? "Regra do estúdio: os quadros precisam estar na ordem certa, sem faltar nem repetir."
      : "Regra do cliente: a animação deve estar em " + p.regra + " fps.";
    pos(el("div", "regra", tela, regra), 60, 80, 1160);
    pos(el("div", "", tela, "Entrega " + p.entrega + " (equipe de animação)"), 60, 116, 700).style.fontSize = "22px";
    if (sm) pos(playerQuadros(tela, p.seq, 8), 60, 156, 640, 360);
    else demoFps(tela, 60, 156, 700, 260, p.fps, "Entrega " + p.entrega + "  |  taxa não informada");
    const b = balao(760, 156, 470);
    b.falar(sm ? "Assista com atenção: algum quadro pula, falta ou repete?" : "Veja a bola: ela desliza ou anda aos pulos? Bate com a regra?");
    const botoes = [];
    let barra;
    function escolher(resposta) {
      botoes.forEach(function (x) { x.disabled = true; });
      carimbo(resposta, 840, 340);
      const ok = resposta === p.certa;
      registrar(c, ok);
      if (ok) { sfx("sfx_acerto"); b.falar(D.FALAS.acerto.texto + " " + p.motivo, "feliz", D.FALAS.acerto.audio); }
      else { sfx("sfx_erro"); b.falar(D.FALAS.erro.texto.replace(" Tente de novo.", "") + " " + p.motivo, "confuso", D.FALAS.erro.audio); }
      barra.remove();
      concluirBotao(820, 600, 400);
    }
    botoes.push(pos(botao("APROVADO", function () { escolher("aprovado"); }, "verde"), 60, 540, 300, 64));
    botoes.push(pos(botao("DEVOLVIDO", function () { escolher("devolvido"); }, "vermelho"), 400, 540, 300, 64));
    barra = botoesTarefa(c, 60, 630);
  }

  // ------------------------------------------------------------ minigame: Montar stop motion

  function tarefaMontar(c) {
    novaTela();
    faixa("Montar stop motion · " + c.params.indices.length + " quadros");
    const ordem = c.params.indices.slice();
    const n = ordem.length;
    let mistura = embaralhar(ordem);
    while (mistura.join() === ordem.join()) mistura = embaralhar(ordem);
    const seq = [];
    el("div", "instrucao", tela, "Clique nas fotos na ordem em que o movimento acontece. Depois teste a animação a 8 fps.");
    const linha = el("div", "linha-tempo", tela);
    const grade = el("div", "grade", tela);
    const preview = pos(el("div", "player", tela), 830, 192, 420, 236);
    const b = balao(830, 440, 420);
    b.falar("As fotos estão embaralhadas. Monte a sequência na linha de cima.");
    const miniaturas = {};
    let concluir = null;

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
      const primeira = c.status !== "feito";
      if (seq.join() === ordem.join()) {
        if (primeira) registrar(c, true);
        sfx("sfx_acerto");
        b.falar(c.acertou ? D.FALAS.acerto.texto + " Sequência perfeita." : "Agora sim, sequência certa. Mas a primeira tentativa já foi registrada como erro.", "feliz", c.acertou ? D.FALAS.acerto.audio : "");
      } else {
        if (primeira) registrar(c, false);
        let errado = 0;
        while (errado < n && seq[errado] === ordem[errado]) errado++;
        sfx("sfx_erro");
        desenharLinha(errado);
        b.falar(D.FALAS.erro.texto.replace(" Tente de novo.", "") + " A animação dá um pulo: o quadro da posição " + (errado + 1) + " está fora de ordem. O erro foi registrado, mas dá para corrigir e ver o certo.", "confuso", D.FALAS.erro.audio);
      }
      if (!concluir) concluir = concluirBotao(830, 610, 420);
    }

    desenharLinha();
    const barra = pos(el("div", "barra-botoes", tela), 30, 598);
    botao("Desfazer", desfazer, "", barra);
    botao("Limpar", function () { while (seq.length) desfazer(); }, "", barra);
    botao("Testar animação", testar, "principal", barra);
    botoesTarefa(c, 30, 660);
  }

  // ------------------------------------------------------------ minigame: Ajustar FPS

  function tarefaAjustarFps(c) {
    const p = c.params;
    novaTela();
    faixa("Ajustar FPS (quadros por segundo)");
    const pedido = p.tecnico
      ? "Pedido do cliente: \"Quero esta animação " + D.PEDIDOS_TECNICOS[p.pedido] + ".\""
      : "Pedido do cliente: \"Quero esta animação em " + p.pedido + " fps.\"";
    pos(el("div", "regra", tela, pedido), 60, 80, 1160);
    pos(el("div", "", tela, "A bola atravessa a tela em 1 segundo. Escolha a taxa e confirme a entrega."), 60, 116, 1160).style.fontSize = "20px";
    const demo = demoFps(tela, 60, 150, 1160, 230, 6);
    const info = pos(el("div", "info", tela, "Escolha 6, 12 ou 24 fps."), 60, 392, 680);
    const b = balao(760, 440, 460);
    b.falar("Teste as taxas e escolha a que o cliente pediu.");
    let escolhida = null;
    const barra = pos(el("div", "barra-botoes", tela), 60, 450);
    const botoesFps = [6, 12, 24].map(function (f) {
      const bt = botao(f + " fps", function () {
        escolhida = f;
        demo.trocar(f);
        botoesFps.forEach(function (x) { x.classList.toggle("selecionado", x === bt); });
        info.textContent = f + " fps: cada quadro fica " + (1 / f).toFixed(2).replace(".", ",") + " s na tela; em 1 segundo são " + f + " quadros.";
        confirmar.disabled = false;
      }, "", barra);
      bt.style.width = "150px";
      return bt;
    });
    const confirmar = pos(botao("Confirmar entrega", function () {
      botoesFps.forEach(function (x) { x.disabled = true; });
      confirmar.disabled = true;
      const ok = escolhida === p.pedido;
      registrar(c, ok);
      if (ok) { sfx("sfx_acerto"); b.falar(D.FALAS.acerto.texto + " O cliente pediu " + p.pedido + " fps.", "feliz", D.FALAS.acerto.audio); }
      else { sfx("sfx_erro"); b.falar(D.FALAS.erro.texto.replace(" Tente de novo.", "") + " Você entregou " + escolhida + " fps, mas o pedido era " + p.pedido + " fps.", "confuso", D.FALAS.erro.audio); }
      barraT.remove();
      concluirBotao(760, 610, 460);
    }, "principal"), 60, 534, 480, 60);
    confirmar.disabled = true;
    const barraT = botoesTarefa(c, 60, 620);
  }

  // ------------------------------------------------------------ fim do dia e manhã seguinte

  function telaFimDia() {
    const r = resumoDia(estado.cartoes);
    novaTela("liso");
    faixa("Fim do dia " + estado.dia);
    const p = pos(el("div", "resumo painel", tela), 60, 90, 700, 380);
    el("h2", "", p, "Resumo do dia " + estado.dia);
    el("div", "linha", p, "Tarefas feitas: " + r.total);
    el("div", "linha", p, "Acertos: " + r.acertos + " de " + r.total + " (" + Math.round(100 * r.acertos / r.total) + "%)");
    el("div", "linha", p, "Consultas à IA (Quadrinho): " + r.dicas);
    const ul = el("ul", "", p);
    estado.cartoes.forEach(function (c) {
      el("li", c.acertou ? "ok" : "erro", ul, (c.acertou ? "✓ " : "✗ ") + D.CARTOES[c.tipo].nome + " · " + textoCartao(c));
    });
    const b = balao(800, 90, 430);
    b.falar(preencher(D.FALAS.fimDia.texto, { d: estado.dia }), "feliz");
    el("div", "aviso", tela, "À noite, a gerente revisa tudo o que você entregou.").style.cssText = "left:60px;top:500px;width:700px";
    pos(botao("Ir para o dia " + (estado.dia + 1) + " >", function () { proximoDia(); }, "principal"), 800, 600, 430, 60);
  }

  function proximoDia() {
    estado.historico.push(resumoDia(estado.cartoes));
    estado.dia++;
    estado.cartoes = gerarCartoes(estado.dia);
    telaManha();
  }

  // Retorno da gerente sobre o dia anterior.
  function falasManha() {
    const h = estado.historico[estado.historico.length - 1];
    const pct = h.total ? 100 * h.acertos / h.total : 0;
    const G = D.FALAS_GERENTE;
    let txt, expr;
    if (pct >= 100) { txt = G.manha100; expr = "satisfeita"; }
    else if (pct >= 70) { txt = G.manha70; expr = "satisfeita"; }
    else if (pct >= 40) { txt = G.manha40; expr = "seria"; }
    else { txt = G.manha0; expr = "preocupada"; }
    return [
      falaGerente(preencher(txt, { n: h.total, x: h.acertos, tema: h.temaMaisErrado }), expr),
      falaGerente(h.dicas > 0 ? G.usouIA : G.naoUsouIA, expr)
    ];
  }

  function telaManha() {
    novaTela();
    faixa("Dia " + estado.dia + ": manhã");
    dialogo(falasManha(), function () { telaMesa(); });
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
    const ret = estado.retornoManual;
    if (ret) {
      const d = pos(el("div", "dica painel", tela), 30, 512, 330);
      el("div", "balao-nome", d, D.ROBO);
      el("div", "", d, ret.texto);
    }
    pos(botao("< Anterior", function () { estado.pagina = Math.max(0, estado.pagina - 1); telaManual(); }), 380, 620, 190, 50);
    pos(botao("Próxima >", function () { estado.pagina = Math.min(D.MANUAL.length - 1, estado.pagina + 1); telaManual(); }), 585, 620, 190, 50);
    if (ret) pos(botao("Voltar à tarefa", function () { const c = ret.cartao; estado.retornoManual = null; abrirTarefa(c); }, "principal"), 790, 620, 225, 50);
    pos(botao("Voltar à mesa", function () { telaMesa(); }), 1030, 620, 220, 50);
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
        if (a[1]) b.falar("Você já está no setor de Animação. Volte para a mesa e continue o intensivo.", "feliz");
        else { sfx("sfx_erro"); b.falar("Trancado! Esse setor só abre no jogo completo, depois que você for contratado.", "confuso"); }
      }, a[1] ? "verde" : "trancado", p);
    });
    pos(botao("Voltar à mesa", function () { telaMesa(); }), 1030, 640, 220, 50);
  }

  // ------------------------------------------------------------ avaliação final (quiz)

  function avaliacaoFinal() {
    novaTela();
    dialogo([D.FALAS.avaliacao], quizIniciar);
  }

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
    faixa("Avaliação final: pergunta " + (z.i + 1) + " de " + z.lista.length);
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
          if (z.i >= z.lista.length) calcularResultado(Math.round(100 * z.acertos / z.lista.length), z.acertos, z.lista.length);
          else quizPergunta();
        }, "principal"), 860, 590, 360, 56);
      }, "", op);
    });
  }

  // ------------------------------------------------------------ ranking e finais

  // Acerto das tarefas no intensivo (dias encerrados + dia atual), usado no desempate.
  function acertoTarefas() {
    const dias = estado.historico.slice();
    if (!estado.historico.some(function (h) { return h.dia === estado.dia; })) dias.push(resumoDia(estado.cartoes));
    const total = dias.reduce(function (s, h) { return s + h.total; }, 0);
    const acertos = dias.reduce(function (s, h) { return s + h.acertos; }, 0);
    return total ? acertos / total : 0;
  }

  function calcularResultado(pct, acertos, total) {
    const desempatePositivo = acertoTarefas() >= 0.7;
    const lista = D.RIVAIS.map(function (r) {
      return { nome: r.nome, nota: Math.max(0, Math.min(100, r.base + inteiro(-5, 5))) };
    });
    lista.push({ nome: "Você", nota: pct, jogador: true });
    lista.sort(function (a, b) {
      if (a.nota !== b.nota) return b.nota - a.nota;
      if (a.jogador) return desempatePositivo ? -1 : 1;
      if (b.jogador) return desempatePositivo ? 1 : -1;
      return 0;
    });
    const posicao = lista.findIndex(function (x) { return x.jogador; }) + 1;
    estado.final = { pct: pct, acertos: acertos, total: total, ranking: lista, posicao: posicao };
    telaRanking();
  }

  function telaRanking() {
    const f = estado.final;
    novaTela("liso");
    faixa("Resultado da avaliação final");
    const nota = pos(el("div", "resultado painel", tela), 60, 100, 380, 420);
    el("div", "sub", nota, "Sua nota");
    el("div", "pct", nota, f.pct + "%");
    el("div", "sub", nota, f.acertos + " acertos em " + f.total + " perguntas");
    el("div", "detalhe", nota, "Tarefas do intensivo: " + Math.round(100 * acertoTarefas()) + "% de acerto (usado no desempate)").style.marginTop = "24px";

    const tab = pos(el("div", "ranking painel", tela), 480, 100, 740, 420);
    el("h2", "", tab, "Ranking dos candidatos");
    f.ranking.forEach(function (r, k) {
      if (k === D.VAGAS) el("div", "corte", tab, D.VAGAS + " vagas");
      const linha = el("div", "linha-ranking" + (r.jogador ? " voce" : "") + (k < D.VAGAS ? " vaga" : ""), tab);
      el("span", "posicao", linha, (k + 1) + "º");
      el("span", "nome", linha, r.nome);
      el("span", "nota", linha, r.nota + "%");
    });
    sfx(f.posicao <= D.VAGAS ? "sfx_acerto" : "sfx_erro");
    pos(botao("Ver resultado >", telaFinal, "principal"), 860, 580, 360, 60);
  }

  function telaFinal() {
    const f = estado.final;
    const G = D.FALAS_GERENTE;
    const contratado = f.posicao <= D.VAGAS;
    let titulo, fala, expr;
    if (contratado) { titulo = "Contratado!"; fala = G.contratado; expr = "satisfeita"; }
    else if (f.posicao === D.VAGAS + 1) { titulo = "Lista de espera"; fala = G.espera; expr = "seria"; }
    else { titulo = "Não foi desta vez"; fala = G.naoFoi; expr = "preocupada"; }
    novaTela();
    faixa("Fim do intensivo");
    pos(tela.appendChild(gerenteImg(expr, "retrato")), 110, 90, 240, 320);
    const c = el("div", "resultado painel", tela);
    el("div", "pct", c, f.posicao + "º lugar");
    el("div", "sub", c, "Nota " + f.pct + "% (" + f.acertos + " de " + f.total + ") na avaliação final");
    el("div", "titulo", c, titulo);
    el("div", "detalhe", c, "“" + fala + "”");
    el("div", "assinatura", c, D.GERENTE + ", gerente");
    const b = balao(40, 430, 380);
    if (contratado) b.falar(D.FALAS.contratado.texto, "feliz", D.FALAS.contratado.audio);
    else b.falar(D.FALAS.consolo.texto, "confuso", D.FALAS.consolo.audio);
    if (contratado) {
      pos(botao("Créditos", telaCreditos, "principal"), 460, 600, 360, 56);
      pos(botao("Jogar de novo", iniciarJogo), 840, 600, 360, 56);
    } else {
      pos(botao("Refazer a avaliação final", quizIniciar, "principal"), 460, 600, 360, 56);
      pos(botao("Recomeçar o intensivo", iniciarJogo), 840, 600, 360, 56);
    }
  }

  // ------------------------------------------------------------ atalho de apresentação (tecla P)

  // Preenche os dias anteriores com resultado médio (2 de 3 certas, 1 consulta à IA).
  function preencherDiasAte(diaAlvo) {
    if (!estado.iniciado) reiniciarIntensivo();
    while (estado.dia < diaAlvo) {
      estado.cartoes.forEach(function (c, k) { c.status = "feito"; c.acertou = k !== estado.cartoes.length - 1; });
      if (estado.cartoes.length) estado.cartoes[0].dicas = Math.max(1, estado.cartoes[0].dicas);
      estado.historico.push(resumoDia(estado.cartoes));
      estado.dia++;
      estado.cartoes = gerarCartoes(estado.dia);
    }
  }

  function fecharMenu() { camadaMenu.classList.remove("ativa"); camadaMenu.innerHTML = ""; }

  function abrirMenuApresentacao() {
    if (camadaMenu.classList.contains("ativa")) { fecharMenu(); return; }
    iniciarMusica();
    camadaMenu.innerHTML = "";
    camadaMenu.classList.add("ativa");
    const caixa = el("div", "menu-apresentacao painel", camadaMenu);
    el("h2", "", caixa, "Modo apresentação");
    el("div", "sub", caixa, "Pula etapas para caber nos 15 minutos. Os dias pulados ficam com resultado médio (2 de 3).");
    function ir(fn) {
      fecharMenu();
      camadaDialogo.classList.remove("ativa"); camadaDialogo.innerHTML = "";
      fn();
    }
    botao("Ir para o dia " + TOTAL_DIAS, function () {
      ir(function () { reiniciarIntensivo(); preencherDiasAte(TOTAL_DIAS); telaManha(); });
    }, "principal", caixa);
    botao("Ir para a avaliação final", function () {
      ir(function () {
        reiniciarIntensivo(); preencherDiasAte(TOTAL_DIAS);
        estado.cartoes.forEach(function (c, k) { c.status = "feito"; c.acertou = k !== estado.cartoes.length - 1; });
        avaliacaoFinal();
      });
    }, "", caixa);
    botao("Fechar", fecharMenu, "", caixa);
  }

  // ------------------------------------------------------------ início

  function iniciar() {
    tela = el("div", "tela fundo-mesa", palco);
    camadaDialogo = el("div", "camada-dialogo", palco);
    camadaMenu = el("div", "camada-menu", palco);
    quadros = M.quadros.length >= 4 ? M.quadros.slice(0, 12) : quadrosProvisorios(12);
    ajustarPalco();
    window.addEventListener("resize", ajustarPalco);
    window.addEventListener("keydown", function (e) {
      if ((e.key === "p" || e.key === "P") && !e.ctrlKey && !e.altKey && !e.metaKey) abrirMenuApresentacao();
      if (e.key === "Escape" && camadaMenu.classList.contains("ativa")) fecharMenu();
    });
    telaTitulo();
  }

  // Ganchos para testes automáticos.
  window.QUADRO = {
    estado: estado,
    telaMesa: telaMesa,
    quizIniciar: quizIniciar,
    quadros: function () { return quadros; },
    cartaoAtivo: cartaoAtivo,
    // Força a nota da avaliação final para testar os 3 finais.
    forcarResultado: function (pct) { calcularResultado(pct, Math.round(pct / 10), 10); return estado.final.posicao; }
  };

  iniciar();
})();
