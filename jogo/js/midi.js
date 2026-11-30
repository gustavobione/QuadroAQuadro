// Quadro a Quadro - leitor de arquivo MIDI (.mid) e sintetizador simples.
// O navegador não toca MIDI sozinho: aqui as notas do arquivo viram ondas
// (quadrada, triangular ou dente de serra, conforme o instrumento) e ruído
// para a percussão (canal 10), geradas com a Web Audio API.

window.MIDI = (function () {
  const RATE = 22050;
  const MAX_SEGUNDOS = 90;
  const RELEASE = 0.08;

  function base64ParaBytes(b64) {
    const bin = atob(b64);
    const bytes = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    return bytes;
  }

  function u32(d, i) { return ((d[i] << 24) >>> 0) + (d[i + 1] << 16) + (d[i + 2] << 8) + d[i + 3]; }
  function u16(d, i) { return (d[i] << 8) | d[i + 1]; }
  function texto(d, i) { return String.fromCharCode(d[i], d[i + 1], d[i + 2], d[i + 3]); }

  // Número de tamanho variável (VLQ): devolve [valor, nova posição].
  function vlq(d, i) {
    let v = 0;
    while (i < d.length) {
      const b = d[i++];
      v = (v << 7) | (b & 0x7f);
      if (b < 0x80) break;
    }
    return [v, i];
  }

  function tickParaSegundos(tick, tempos, div) {
    let s = 0, ultT = 0, ultUs = 500000;
    for (const [t, us] of tempos) {
      if (t > tick) break;
      s += (t - ultT) * ultUs / 1e6 / div;
      ultT = t; ultUs = us;
    }
    return s + (tick - ultT) * ultUs / 1e6 / div;
  }

  // Lista de notas: {canal, tecla, vel, ini, fim, programa} (tempos em segundos).
  function lerNotas(d) {
    const notas = [];
    if (d.length < 14 || texto(d, 0) !== "MThd") return notas;
    const hlen = u32(d, 4), ntrk = u16(d, 10), div = u16(d, 12);
    if (div === 0 || div >= 0x8000) return notas;
    let pos = 8 + hlen;
    const tempos = [], cruas = [];
    for (let t = 0; t < ntrk; t++) {
      if (pos + 8 > d.length || texto(d, pos) !== "MTrk") break;
      const tlen = u32(d, pos + 4);
      let i = pos + 8;
      const fim = Math.min(i + tlen, d.length);
      pos = i + tlen;
      let tick = 0, status = 0;
      const programa = new Array(16).fill(0);
      const ativas = {};
      while (i < fim) {
        let r = vlq(d, i); tick += r[0]; i = r[1];
        if (i >= fim) break;
        if (d[i] >= 0x80) { status = d[i]; i++; }
        if (status === 0xff) {
          const tipo = d[i++];
          r = vlq(d, i); const tam = r[0]; i = r[1];
          if (tipo === 0x51 && tam === 3) tempos.push([tick, (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]]);
          i += tam;
          if (tipo === 0x2f) break;
          continue;
        }
        if (status === 0xf0 || status === 0xf7) { r = vlq(d, i); i = r[1] + r[0]; continue; }
        const tipoMsg = status & 0xf0, canal = status & 0x0f;
        if (tipoMsg === 0x80 || tipoMsg === 0x90) {
          const tecla = d[i], vel = d[i + 1]; i += 2;
          const chave = canal * 128 + tecla;
          if (tipoMsg === 0x90 && vel > 0) {
            (ativas[chave] = ativas[chave] || []).push([tick, vel, programa[canal]]);
          } else if (ativas[chave] && ativas[chave].length) {
            const ini = ativas[chave].shift();
            cruas.push([canal, tecla, ini[1], ini[0], tick, ini[2]]);
          }
        } else if (tipoMsg === 0xa0 || tipoMsg === 0xb0 || tipoMsg === 0xe0) {
          i += 2;
        } else if (tipoMsg === 0xc0) {
          programa[canal] = d[i++];
        } else if (tipoMsg === 0xd0) {
          i += 1;
        } else {
          break;
        }
      }
    }
    tempos.sort((a, b) => a[0] - b[0]);
    if (!tempos.length || tempos[0][0] !== 0) tempos.unshift([0, 500000]);
    for (const n of cruas) {
      notas.push({ canal: n[0], tecla: n[1], vel: n[2],
        ini: tickParaSegundos(n[3], tempos, div), fim: tickParaSegundos(n[4], tempos, div), programa: n[5] });
    }
    return notas;
  }

  // Sintetiza as notas em amostras (Float32Array, mono, 22050 Hz).
  function sintetizar(notas) {
    if (!notas.length) return new Float32Array(0);
    let total = 0;
    for (const n of notas) total = Math.max(total, n.fim);
    total = Math.min(MAX_SEGUNDOS, total + 0.3);
    const amostras = Math.floor(total * RATE);
    const buf = new Float32Array(amostras);
    let ruido = 12345;
    for (const n of notas) {
      if (n.ini >= total) continue;
      const familia = n.programa >> 3;
      const s0 = Math.floor(n.ini * RATE);
      const s1 = Math.min(amostras, Math.floor((n.fim + RELEASE) * RATE));
      const freq = 440 * Math.pow(2, (n.tecla - 69) / 12);
      const amp = n.vel / 127 * 0.16;
      const dur = n.fim - n.ini;
      for (let s = s0; s < s1; s++) {
        const t = (s - s0) / RATE;
        let env = 0.7;
        if (t < 0.01) env = t / 0.01;
        else if (t < 0.11) env = 1 - 0.3 * (t - 0.01) / 0.1;
        if (t > dur) env *= Math.max(0, 1 - (t - dur) / RELEASE);
        let w;
        if (n.canal === 9) {
          ruido = (ruido * 1103515245 + 12345) & 0x7fffffff;
          w = ruido / 0x7fffffff * 2 - 1;
          env = Math.max(0, 1 - t / 0.15);
        } else {
          const fase = (t * freq) % 1;
          if (familia === 4 || familia === 7 || familia === 10 || familia === 11) w = 4 * Math.abs(fase - 0.5) - 1; // triangular
          else if (familia === 5 || familia === 6) w = 2 * fase - 1;                                                 // dente de serra
          else w = fase < 0.5 ? 1 : -1;                                                                              // quadrada
        }
        buf[s] += w * env * amp;
      }
    }
    for (let s = 0; s < amostras; s++) buf[s] = Math.max(-1, Math.min(1, buf[s]));
    return buf;
  }

  let ctx = null, fonte = null, ganho = null;

  // Começa a tocar a trilha em loop (precisa de um clique do usuário antes).
  function tocar(b64) {
    if (!b64 || fonte) return;
    const Ctx = window.AudioContext || window.webkitAudioContext;
    if (!Ctx) return;
    ctx = ctx || new Ctx();
    const amostras = sintetizar(lerNotas(base64ParaBytes(b64)));
    if (!amostras.length) return;
    const buffer = ctx.createBuffer(1, amostras.length, RATE);
    buffer.copyToChannel(amostras, 0);
    ganho = ctx.createGain();
    ganho.gain.value = 0.45;
    ganho.connect(ctx.destination);
    fonte = ctx.createBufferSource();
    fonte.buffer = buffer;
    fonte.loop = true;
    fonte.connect(ganho);
    fonte.start();
  }

  function volume(v) { if (ganho) ganho.gain.value = v; }

  return { tocar, volume, lerNotas, sintetizar, base64ParaBytes };
})();
