// Uso: node testar_jogo.js <pasta do jogo> <pasta das capturas>
// Joga a versão 2 inteira (2 dias + avaliação final + ranking), confere os 3 finais e o atalho P,
// tira as capturas e termina com erro se o console do navegador tiver erros ou se alguma verificação falhar.
// Precisa de "playwright" (com navegador) ou "playwright-core" (usa o Edge ou o Chrome instalado).
let pw;
try { pw = require('playwright'); } catch (e) { pw = require('playwright-core'); }
const path = require('path');
const fs = require('fs');
const { pathToFileURL } = require('url');

async function abrirNavegador() {
  for (const opt of [{}, { channel: 'msedge' }, { channel: 'chrome' }]) {
    try { return await pw.chromium.launch(opt); } catch (e) { /* tenta o próximo */ }
  }
  throw new Error('Nenhum navegador encontrado (instale o playwright ou tenha Edge/Chrome).');
}

(async () => {
  const dir = path.resolve(process.argv[2] || 'jogo'), out = path.resolve(process.argv[3] || 'capturas');
  fs.mkdirSync(out, { recursive: true });
  const browser = await abrirNavegador();
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const erros = [];
  const falhas = [];
  const conferir = (ok, msg) => { if (!ok) falhas.push(msg); };
  page.on('console', m => { if (m.type() === 'error') erros.push(m.text()); });
  page.on('pageerror', e => erros.push('PAGEERROR ' + e.message));
  await page.goto(pathToFileURL(path.join(dir, 'index.html')).href);
  await page.waitForTimeout(800);
  const shot = async (n) => page.screenshot({ path: path.join(out, n + '.png') });
  const espera = (ms) => page.waitForTimeout(ms);
  const dialogoAtivo = () => page.evaluate(() => !!document.querySelector('.camada-dialogo.ativa'));
  const continuarDialogos = async () => { while (await dialogoAtivo()) { await page.click('.camada-dialogo >> text=Continuar >'); await espera(250); } };
  const est = () => page.evaluate(() => JSON.parse(JSON.stringify(window.QUADRO.estado)));
  const fotos = {};

  // Abre o primeiro cartão de "A fazer" e espera a tarefa.
  async function abrirPrimeiro() {
    await page.click('.tarefa.afazer >> nth=0');
    await espera(900);
    await continuarDialogos();
    return page.evaluate(() => JSON.parse(JSON.stringify(window.QUADRO.cartaoAtivo())));
  }

  // Faz o cartão aberto; acertar=false erra de propósito.
  async function fazerCartao(c, acertar) {
    if (c.tipo === 'montar_sm') {
      if (!fotos.incompleto) {
        await page.click('.miniatura >> nth=0'); await page.click('.miniatura >> nth=1');
        await page.click('button:has-text("Testar animação")'); await espera(300); await shot('04_stopmotion_incompleto'); fotos.incompleto = 1;
        await page.click('button:has-text("Limpar")');
      }
      const ordem = c.params.indices.slice();
      if (!acertar) [ordem[0], ordem[1]] = [ordem[1], ordem[0]];
      for (const idx of ordem) {
        await page.evaluate((idx) => {
          const q = window.QUADRO.quadros()[idx];
          const m = [...document.querySelectorAll('.miniatura')].find(x => x.querySelector('img').src.endsWith(q) && !x.classList.contains('usada'));
          m.click();
        }, idx);
      }
      await page.click('button:has-text("Testar animação")'); await espera(600);
      if (acertar && !fotos.smCerto) { await shot('05_stopmotion_certo'); fotos.smCerto = 1; }
    } else if (c.tipo === 'ajustar_fps') {
      const f = acertar ? c.params.pedido : (c.params.pedido === 24 ? 6 : 24);
      await page.click('button:text-is("' + f + ' fps")'); await espera(400);
      if (!fotos.fps) { await shot('09_fps'); fotos.fps = 1; }
      await page.click('button:has-text("Confirmar entrega")'); await espera(400);
    } else {
      if (!fotos.inspecao) { await shot('06_inspecao'); fotos.inspecao = 1; }
      const certa = c.params.certa;
      const resp = acertar ? certa : (certa === 'aprovado' ? 'devolvido' : 'aprovado');
      await page.click('button:has-text("' + resp.toUpperCase() + '")'); await espera(500);
      if (!fotos.carimbo) { await shot('07_carimbo'); fotos.carimbo = 1; }
    }
    await page.click('button:has-text("Concluir tarefa")'); await espera(400);
  }

  // ---------------------------------------------------------------- dia 1
  await shot('01_titulo');
  await page.click('button:has-text("Começar")'); await espera(1500); await shot('02_dialogo_gerente');
  await continuarDialogos(); await espera(300); await shot('03_mesa');
  let e = await est();
  conferir(e.dia === 1 && e.cartoes.length === 3, 'dia 1 deveria ter 3 cartões');
  conferir(e.cartoes.some(c => c.tipo.endsWith('_sm')) && e.cartoes.some(c => c.tipo.endsWith('_fps')), 'dia 1 sem SM e FPS');

  // Voltar à mesa no meio da tarefa devolve o cartão para "A fazer".
  await abrirPrimeiro();
  await page.click('button:has-text("Voltar à mesa")'); await espera(300);
  e = await est();
  conferir(e.cartoes.every(c => c.status === 'afazer'), 'cartão não voltou para A fazer');

  // Perguntar ao Quadrinho abre o manual na página certa e volta à tarefa.
  let c = await abrirPrimeiro();
  await page.click('button:has-text("Perguntar ao Quadrinho")'); await espera(400); await shot('10_dica_manual');
  e = await est();
  conferir(e.pagina === (c.tipo.endsWith('_sm') ? 2 : 3), 'dica abriu página errada do manual');
  await page.click('button:has-text("Voltar à tarefa")'); await espera(500); await continuarDialogos();
  await fazerCartao(c, true);
  await shot('08_mesa_andamento');
  c = await abrirPrimeiro(); await fazerCartao(c, true);
  c = await abrirPrimeiro(); await fazerCartao(c, false);   // um erro de propósito
  e = await est();
  conferir(e.cartoes.filter(x => x.acertou).length === 2, 'dia 1 deveria ter 2 acertos');
  const temaEsperado = e.cartoes.find(x => !x.acertou).tipo.endsWith('_sm') ? 'stop motion' : 'quadros por segundo';
  await page.click('button:has-text("Encerrar o dia")'); await espera(400); await shot('11_fim_do_dia');
  await page.click('button:has-text("Ir para o dia 2 >")'); await espera(1500); await shot('12_manha_gerente');
  await espera(2500);
  const fala = await page.textContent('.dialogo-texto');
  conferir(fala.indexOf('2 de 3') >= 0 && fala.indexOf(temaEsperado) >= 0, 'retorno da gerente não bate com o dia 1');
  await continuarDialogos(); await espera(300);
  e = await est();
  conferir(e.dia === 2 && e.historico.length === 1 && e.historico[0].acertos === 2, 'histórico do dia 1 errado');
  conferir(e.cartoes.length === 3 && e.cartoes.some(x => x.tipo.endsWith('_sm')) && e.cartoes.some(x => x.tipo.endsWith('_fps')), 'dia 2 sem SM e FPS');
  await page.waitForTimeout(100);
  await shot('24_mesa_dia2');

  // ---------------------------------------------------------------- dia 2
  for (let k = 0; k < 3; k++) { c = await abrirPrimeiro(); await fazerCartao(c, true); }
  await page.click('button:has-text("Fazer a avaliação final")'); await espera(400);
  await continuarDialogos(); await espera(300); await shot('12_quiz');
  for (let i = 0; i < 10; i++) {
    const certa = await page.evaluate(() => { const z = window.QUADRO.estado.quiz; return z.lista[z.i].certa; });
    await page.evaluate((t) => [...document.querySelectorAll('.opcoes .btn')].find(b => b.textContent === t).click(), certa);
    await espera(150);
    if (i === 0) await shot('13_quiz_feedback');
    const b = (await page.$('text=Próxima pergunta >')) || (await page.$('text=Ver resultado'));
    await b.click(); await espera(150);
  }
  await espera(500); await shot('14_resultado');
  e = await est();
  conferir(e.final && e.final.pct === 100 && e.final.posicao === 1 && e.final.ranking.length === 4, 'ranking com 100% deveria dar 1º de 4');
  await page.click('button:has-text("Ver resultado >")'); await espera(500); await shot('20_final_contratado');
  conferir(await page.isVisible('text=Contratado!'), 'final contratado não apareceu');

  // ---------------------------------------------------------------- os 3 finais (notas forçadas)
  const esperado = [[75, 2, 'Contratado!'], [60, 3, 'Lista de espera'], [30, 4, 'Não foi desta vez']];
  for (const [nota, posicao, titulo] of esperado) {
    const p = await page.evaluate((n) => window.QUADRO.forcarResultado(n), nota);
    conferir(p === posicao, 'nota ' + nota + ' deveria dar ' + posicao + 'º, deu ' + p);
    await page.click('button:has-text("Ver resultado >")'); await espera(400);
    conferir(await page.isVisible('text=' + titulo), 'final "' + titulo + '" não apareceu');
    if (posicao === 3) await shot('21_final_espera');
    if (posicao === 4) await shot('22_final_nao_foi');
  }
  await page.click('button:has-text("Refazer a avaliação final")'); await espera(300);
  conferir(await page.isVisible('.pergunta'), 'refazer a avaliação não abriu o quiz');

  // ---------------------------------------------------------------- atalho de apresentação
  await page.keyboard.press('p'); await espera(300); await shot('23_menu_apresentacao');
  await page.click('button:has-text("Ir para o dia 2")'); await espera(1200);
  e = await est();
  conferir(e.dia === 2 && e.historico.length === 1, 'atalho dia 2 não funcionou');
  await continuarDialogos(); await espera(300);
  conferir(await page.isVisible('.kanban'), 'depois do atalho não voltou ao quadro');
  await page.keyboard.press('p'); await espera(300);
  await page.click('button:has-text("Ir para a avaliação final")'); await espera(800);
  await continuarDialogos(); await espera(300);
  conferir(await page.isVisible('.pergunta'), 'atalho avaliação não abriu o quiz');

  // ---------------------------------------------------------------- manual, TV, elevador, créditos
  await page.evaluate(() => window.QUADRO.telaMesa()); await espera(300);
  await page.click('.objeto >> nth=0'); await espera(300); await continuarDialogos(); await espera(300); await shot('15_manual');
  for (const k of [2, 3, 5]) { await page.click('.indice .btn >> nth=' + k); await espera(200); await shot('16_manual_p' + (k + 1)); }
  await page.click('button:has-text("Voltar à mesa")'); await page.click('.objeto >> nth=1'); await espera(300); await shot('17_tv');
  await page.click('button:has-text("Voltar à mesa")'); await page.click('.objeto >> nth=2'); await espera(300);
  await page.click('.painel-elevador .btn >> nth=0'); await espera(300); await shot('18_elevador');
  await page.click('button:has-text("Voltar à mesa")'); await page.click('button:has-text("Menu inicial")'); await page.click('button:has-text("Créditos")'); await espera(300); await shot('19_creditos');

  // Textos que saíram na v2 não podem aparecer.
  const codigo = fs.readFileSync(path.join(dir, 'js', 'jogo.js'), 'utf8');
  for (const t of ['Beto', 'Carla', 'Davi', 'robô ficou com a vaga']) conferir(codigo.indexOf(t) < 0, 'texto da v1 ainda no jogo: ' + t);

  console.log('Fala da manhã: ' + fala);
  console.log('ERROS:', JSON.stringify(erros));
  console.log('FALHAS:', JSON.stringify(falhas));
  await browser.close();
  if (erros.length) { console.error('FALHOU: o jogo tem erros no console.'); process.exit(1); }
  if (falhas.length) { console.error('FALHOU: verificações do fluxo.'); process.exit(1); }
  console.log('OK: jogo testado de ponta a ponta, capturas em ' + out);
})().catch(err => { console.error('FALHOU:', err.message); process.exit(1); });
