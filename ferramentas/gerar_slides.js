// Gera a apresentação (.pptx) do protótipo Quadro a Quadro.
// Uso: node gerar_slides.js <pasta QuadroAQuadro> <pasta capturas> <saida.pptx> <cfg.json>
const path = require("path");
const fs = require("fs");
const pptxgen = require("pptxgenjs");
const { applyTheme } = require("./aplicar_tema.js");

const [RAIZ, SHOTS, SAIDA, CFGP] = process.argv.slice(2);
const CFG = CFGP && fs.existsSync(CFGP) ? JSON.parse(fs.readFileSync(CFGP, "utf8")) : {};
const REL = path.join(RAIZ, "relatorio_imagens");
const NAV = path.join(__dirname, "navegacao.png");
const existe = (p) => fs.existsSync(p);
const shot = (n) => path.join(SHOTS, n);

const THEME = {
  name: "Quadro a Quadro",
  headFontFace: "Calibri",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1E2433", lt1: "FFFFFF", dk2: "2D3650", lt2: "EEF1F6",
    accent1: "FF8A3D", accent2: "2FBF71", accent3: "3A4566", accent4: "E5484D", accent5: "7FA7D9", accent6: "AAB3CC",
    hlink: "D96A22", folHlink: "B35617"
  }
};

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5 pol
pres.title = "Quadro a Quadro";
pres.author = "Gustavo Teixeira Bione e Gabriela Caetano Correa";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;

// ---------------------------------------------------------------- layouts
pres.defineSlideMaster({
  title: "CAPA",
  background: { color: C.text1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.7, y: 1.2, w: 6.4, h: 1.5, fontSize: 54, bold: true, color: C.accent1, valign: "bottom" }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.7, y: 2.8, w: 6.2, h: 2.6, fontSize: 20, color: C.background1, valign: "top" }, text: "" } }
  ]
});
pres.defineSlideMaster({
  title: "CONTEUDO",
  background: { color: C.background1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.35, w: 12.1, h: 0.9, fontSize: 36, bold: true, color: C.text1, valign: "middle" }, text: "" } }
  ],
  slideNumber: { x: 12.4, y: 7.0, w: 0.6, h: 0.3, fontSize: 11, color: C.accent6 }
});
pres.defineSlideMaster({
  title: "FECHAMENTO",
  background: { color: C.text1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.7, y: 0.6, w: 12, h: 1.0, fontSize: 40, bold: true, color: C.accent1 }, text: "" } }
  ]
});

let n = 0;
function slide(layout, secao) {
  n++;
  return pres.addSlide({ masterName: layout, sectionTitle: secao });
}

function texto(s, t, o) {
  s.addText(t, Object.assign({ isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0.05 }, o));
}

function imagem(s, p, x, y, w, h, nome) {
  if (!existe(p)) {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, fill: { color: C.background2 }, rectRadius: 0.12, objectName: nome + "_vazio" });
    texto(s, "(imagem)", { x, y: y + h / 2 - 0.2, w, h: 0.4, align: "center", color: C.accent6 });
    return;
  }
  s.addImage({ path: p, x, y, w, h, sizing: { type: "contain", w, h }, objectName: nome });
}

function cartao(s, x, y, w, h, nome, cor) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, fill: { color: cor || C.background2 }, rectRadius: 0.15, line: { color: cor || C.background2 }, objectName: nome });
}

// Logo vetorial do Gustavo (Figma → SVG). Enquanto não existir, fica um espaço tracejado no lugar.
const LOGO = [path.join(RAIZ, "midias_brutas", "figma", "logo_exportado.png")].concat(
  ["logo.png", "logo.svg"].map((f) => path.join(RAIZ, "jogo_godot", "assets", "img", f))).find(existe);
function logoSlot(s, x, y, w, h, escuro) {
  if (LOGO) {
    s.addImage({ path: LOGO, x, y, w, h, sizing: { type: "contain", w, h }, objectName: "logo" });
    return;
  }
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, fill: { color: escuro ? C.text2 : C.background2 }, rectRadius: 0.1,
    line: { color: C.accent1, width: 1.5, dashType: "dash" }, objectName: "logo_espaco" });
  texto(s, "LOGO (vetorial, Figma)", { x, y: y + h / 2 - 0.22, w, h: 0.44, align: "center", bold: true, fontSize: 16, color: C.accent1 });
}

function numero(s, x, y, rotulo) {
  s.addShape(pres.shapes.OVAL, { x, y, w: 0.55, h: 0.55, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: "num_" + rotulo });
  texto(s, rotulo, { x, y, w: 0.55, h: 0.55, align: "center", valign: "middle", bold: true, color: C.background1, fontSize: 18, margin: 0 });
}

// ---------------------------------------------------------------- 1. capa
pres.addSection({ title: "Abertura" });
let s = slide("CAPA", "Abertura");
logoSlot(s, 0.7, 0.35, 3.2, 1.0, true);
s.addText("Quadro a Quadro", { placeholder: "title" });
s.addText([
  { text: "Jogo educativo sobre Animação como recurso para Sistemas Multimídia", options: { breakLine: true, italic: true } },
  { text: " ", options: { breakLine: true } },
  { text: "Gustavo Teixeira Bione · 01250733", options: { breakLine: true } },
  { text: "Gabriela Caetano Correa · 01701267", options: { breakLine: true } },
  { text: "Sistemas Multimídia · Protótipo da Unidade 2", options: {} }
], { placeholder: "body" });
imagem(s, shot("01_titulo.png"), 7.3, 1.45, 5.4, 3.04, "captura_titulo");
s.addNotes("Apresentar o projeto: Quadro a Quadro é um jogo educativo, feito no Godot, que ensina animação para sistemas multimídia. A equipe é Gustavo Teixeira Bione e Gabriela Caetano Correa. Eu fiz a programação, com apoio de IA, as fotos, o cenário, o vídeo e os efeitos sonoros; a Gabriela gravou as falas do Quadrinho, desenhou o Quadrinho e o gerente em pixel art e compôs a música. Em 15 minutos: a ideia, como o jogo funciona, como cada mídia foi produzida e uma demonstração.");

// ---------------------------------------------------------------- 2. ideia
pres.addSection({ title: "O protótipo" });
s = slide("CONTEUDO", "O protótipo");
s.addText("Um candidato disputa uma vaga no estúdio", { placeholder: "title" });
const ideia = [
  ["Tema", "Animação como recurso para Sistemas Multimídia (1ª opção da proposta)"],
  ["História", "Intensivo de 2 dias no Estúdio Lanterna Mágica: 4 candidatos, 2 vagas na animação"],
  ["Guia", "O gerente Henrique dá as tarefas e o retorno; o Quadrinho, a IA do estúdio, ajuda com texto e voz"],
  ["Objetivo", "Cumprir as tarefas do quadro e ficar entre os 2 primeiros no ranking da avaliação final"]
];
ideia.forEach(([r, t], i) => {
  numero(s, 0.6, 1.6 + i * 1.25, String(i + 1));
  texto(s, r, { x: 1.35, y: 1.55 + i * 1.25, w: 4.6, h: 0.4, bold: true, fontSize: 20 });
  texto(s, t, { x: 1.35, y: 1.95 + i * 1.25, w: 4.7, h: 0.75, fontSize: 15, color: C.text2 });
});
imagem(s, shot("03b_escritorio.png"), 6.4, 1.55, 6.3, 3.55, "captura_mesa");
texto(s, "O escritório: quadro kanban, computador e elevador", { x: 6.4, y: 5.2, w: 6.3, h: 0.4, fontSize: 12, color: C.accent6, italic: true });
s.addNotes("A história: o jogador é um dos 4 candidatos de um intensivo de 2 dias num estúdio de jogos que tem só 2 vagas. O gerente prende as tarefas no quadro kanban e, na manhã seguinte, comenta o resultado. O robô Quadrinho é a IA do estúdio: ajuda a pesquisar, mas quem decide é o jogador. No fim do 2º dia, a avaliação final gera um ranking e os 2 primeiros são contratados.");

// ---------------------------------------------------------------- 3. proposta revisada
s = slide("CONTEUDO", "O protótipo");
s.addText("O que mudou desde a proposta", { placeholder: "title" });
const linhas = [
  ["Plataforma", "Godot Engine 4", "Godot Engine 4.7 (mantido)"],
  ["Música MIDI", "Addon do Godot", "Leitor de MIDI e sintetizador próprios em GDScript"],
  ["Equipe", "Individual", "Dupla (Gustavo e Gabriela)"],
  ["Minigames", "Stop Motion, FPS e outros", "6 programas de tarefa: fazer e corrigir"],
  ["Personagens", "Gerente e robô", "Gerente e robô Quadrinho em pixel art"],
  ["Estrutura", "Semana de treinamento", "Intensivo de 2 dias com ranking"],
  ["Quiz", "10 de 30 perguntas", "10 de 30 perguntas, com percentual"]
];
const cab = { bold: true, color: C.background1, fill: { color: C.text1 }, fontSize: 16 };
s.addTable([[{ text: "Item", options: cab }, { text: "Proposta", options: cab }, { text: "Versão final", options: cab }]].concat(
  linhas.map((l, i) => l.map((c, j) => ({ text: c, options: { fontSize: 15, color: C.text1, bold: j === 0, fill: { color: i % 2 ? C.background1 : C.background2 } } })))
), { x: 0.6, y: 1.5, w: 8.0, colW: [2.0, 2.6, 3.4], rowH: 0.6, border: { type: "solid", pt: 0.5, color: "DDE2EA" }, objectName: "tabela_mudancas" });
cartao(s, 9.0, 1.5, 3.7, 3.6, "cartao_motivo", C.text1);
texto(s, "Por que Godot?", { x: 9.25, y: 1.7, w: 3.3, h: 0.5, bold: true, fontSize: 20, color: C.accent1 });
texto(s, [
  { text: "Motor de jogos gratuito e de código aberto", options: { bullet: true, breakLine: true } },
  { text: "Exporta um .exe que abre com dois cliques, sem instalar", options: { bullet: true, breakLine: true } },
  { text: "Animação por interpolação (Tween) e por quadros já embutida", options: { bullet: true } }
], { x: 9.25, y: 2.3, w: 3.3, h: 2.6, fontSize: 15, color: C.background1, paraSpaceAfter: 8 });
s.addNotes("A plataforma da proposta, o Godot, foi mantida: o jogo é exportado como um .exe que abre com dois cliques em qualquer computador com Windows. Como o Godot não toca MIDI, foi programado um leitor de MIDI com sintetizador em GDScript, em vez de usar um addon. A história virou um intensivo de 2 dias com ranking, e o quiz manteve 10 perguntas sorteadas de 30.");

// ---------------------------------------------------------------- 4. navegação
s = slide("CONTEUDO", "O protótipo");
s.addText("Navegação não-linear: o escritório é o centro", { placeholder: "title" });
imagem(s, NAV, 0.6, 1.4, 12.1, 5.0, "mapa_navegacao");
texto(s, "O jogador escolhe a ordem das tarefas e, no computador, consulta o manual, o vídeo e o Quadrinho a qualquer momento. Todas as telas voltam ao escritório.", { x: 0.6, y: 6.5, w: 11.6, h: 0.5, fontSize: 15, color: C.text2 });
s.addNotes("Este é o mapa de navegação. Depois da apresentação do gerente, tudo parte do escritório: o quadro kanban e o computador (com seis programas de tarefa, o manual e o vídeo de bastidores) abrem em qualquer ordem, e dá para sair de uma tarefa no meio. Com o quadro vazio, a seta Finalizar o dia leva ao painel do elevador, que encerra o dia; na manhã do dia 2 o gerente dá o retorno e, no fim do dia 2, vem a avaliação final com o ranking. É uma navegação não-linear, como no material interativo do EAD.");

// ---------------------------------------------------------------- 5. minigames
s = slide("CONTEUDO", "O protótipo");
s.addText("Seis programas de tarefa, cada um com revisão", { placeholder: "title" });
imagem(s, shot("05_stopmotion_certo.png"), 0.6, 1.45, 5.9, 3.32, "captura_stopmotion");
imagem(s, shot("31_quadros_chave.png"), 6.8, 1.45, 5.9, 3.32, "captura_interpola");
texto(s, "Stop Motion e FPS", { x: 0.6, y: 4.9, w: 5.9, h: 0.45, bold: true, fontSize: 20, color: C.accent1 });
texto(s, "QuadroShop: montar e corrigir trechos do stop motion de 72 fotos. VelociPlayer: ajustar a taxa (6, 12 ou 24 qps) e reexportar entregas fora da regra.", { x: 0.6, y: 5.35, w: 5.9, h: 1.2, fontSize: 15 });
texto(s, "Mais 4 programas", { x: 6.8, y: 4.9, w: 5.9, h: 0.45, bold: true, fontSize: 20, color: C.accent1 });
texto(s, "Calculadora de Quadros 98 (contas e tempo real), CelFolha (camadas de celuloide), Interpola (quadros-chave e interpolação) e Pedidos.exe (técnicas e etapas do 3D).", { x: 6.8, y: 5.35, w: 5.9, h: 1.2, fontSize: 15 });
s.addNotes("Cada minigame tem dois tipos de cartão: fazer e corrigir, sempre num programa do computador (QuadroShop e VelociPlayer). No Stop Motion, as fotos aparecem embaralhadas; o jogador monta a linha do tempo e testa. Se errar, o robô aponta o quadro fora de ordem. Na correção ele recebe a animação de um colega, encontra o erro, conserta na linha do tempo e só então carimba APROVADO. No FPS, a bola atravessa a tela em 1 segundo com 6, 12 ou 24 quadros por segundo, mostrando por que poucos quadros travam o movimento. No dia 2 os cartões ficam mais difíceis. Em qualquer tarefa, o botão Quadrinho / Manual abre o tópico que explica como fazer.");

// ---------------------------------------------------------------- 6. manual e quiz
s = slide("CONTEUDO", "O protótipo");
s.addText("Manual, avaliação final e ranking", { placeholder: "title" });
[["7", "páginas no manual"], ["30", "perguntas no banco"], ["10", "sorteadas por partida"], ["3", "finais pelo ranking"]].forEach(([v, r], i) => {
  const x = 0.6 + (i % 2) * 2.9, y = 1.55 + Math.floor(i / 2) * 2.3;
  cartao(s, x, y, 2.65, 2.05, "stat_" + i);
  texto(s, v, { x, y: y + 0.15, w: 2.65, h: 1.1, align: "center", fontSize: 60, bold: true, color: C.accent1 });
  texto(s, r, { x: x + 0.15, y: y + 1.3, w: 2.35, h: 0.6, align: "center", fontSize: 15, color: C.text2 });
});
imagem(s, shot("13_quiz_feedback.png"), 6.6, 1.55, 6.1, 3.43, "captura_quiz");
texto(s, "Retorno imediato a cada resposta, percentual de acerto e ranking com 3 rivais; nos finais sem vaga, refazer faz um novo sorteio.", { x: 6.6, y: 5.1, w: 6.1, h: 0.8, fontSize: 15, color: C.text2 });
s.addNotes("O manual tem 7 páginas com o conteúdo dos slides da disciplina: técnicas de animação, stop motion, quadros por segundo e tempo real, animação assistida por computador, 2D e 3D. A avaliação sorteia 10 perguntas de um banco de 30, com pelo menos uma de stop motion e uma de FPS. No fim aparece o percentual e o ranking com os outros 3 candidatos: 1º ou 2º lugar, contratado; 3º, lista de espera; 4º, não foi desta vez. Para a apresentação, a tecla P pula para o dia 2 ou para a avaliação.");

// ---------------------------------------------------------------- 7. seis mídias
pres.addSection({ title: "Produção das mídias" });
s = slide("CONTEUDO", "Produção das mídias");
s.addText("As seis mídias, todas produzidas pela equipe", { placeholder: "title" });
const midias = [
  ["Imagem matricial", "72 fotos do stop motion, cenário e personagens em pixel art"],
  ["Imagem vetorial", "Logo do jogo, desenhado no Figma"],
  ["Áudio digitalizado", "Falas do Quadrinho (Gabriela) e 5 efeitos sonoros (Gustavo)"],
  ["Música (MIDI)", "Trilha composta pela Gabriela e tocada pelo sintetizador do jogo"],
  ["Vídeo", "Time-lapse do cenário sendo desenhado (150×), no computador do jogo"],
  ["Animação", "Stop motion quadro a quadro e animações por interpolação"]
];
midias.forEach(([t, d], i) => {
  const x = 0.6 + (i % 3) * 4.1, y = 1.55 + Math.floor(i / 3) * 2.6;
  cartao(s, x, y, 3.85, 2.35, "midia_" + i);
  numero(s, x + 0.25, y + 0.25, String(i + 1));
  texto(s, t, { x: x + 0.95, y: y + 0.27, w: 2.8, h: 0.5, bold: true, fontSize: 19 });
  texto(s, d, { x: x + 0.25, y: y + 1.0, w: 3.4, h: 1.2, fontSize: 15, color: C.text2 });
});
s.addNotes("O enunciado pede as seis mídias, todas originais. Eu fiz as fotos do stop motion, o cenário, os efeitos sonoros, o vídeo de bastidores e o logo; a Gabriela gravou as falas do Quadrinho, desenhou o Quadrinho e o gerente em pixel art e compôs a música MIDI. A animação aparece no stop motion e nas animações por interpolação do jogo.");

// ---------------------------------------------------------------- 8. imagens
s = slide("CONTEUDO", "Produção das mídias");
s.addText("Imagens: antes e depois", { placeholder: "title" });
imagem(s, path.join(REL, "antes_depois_foto.jpg"), 0.6, 1.45, 7.4, 3.6, "antes_depois_foto");
cartao(s, 8.3, 1.45, 4.4, 3.6, "cartao_logo");
logoSlot(s, 8.5, 2.1, 4.0, 1.25);
texto(s, "Imagem vetorial: logo do jogo (SVG)", { x: 8.5, y: 3.7, w: 4.0, h: 0.5, align: "center", bold: true, fontSize: 15 });
texto(s, "Vetor: amplia sem perder qualidade", { x: 8.5, y: 4.2, w: 4.0, h: 0.45, align: "center", fontSize: 13, color: C.text2 });
texto(s, [
  { text: "Fotos: recorte 16:9, redimensionamento para 960 × 540, correção de contraste e nitidez, JPEG qualidade 85", options: { bullet: true, breakLine: true } },
  { text: "Logo vetorial: letras, lápis e claquete desenhados por mim com a caneta do Figma, exportado em SVG (amplia sem perder qualidade)", options: { bullet: true } }
], { x: 0.6, y: 5.3, w: 12.1, h: 1.4, fontSize: 15, paraSpaceAfter: 6 });
s.addNotes("As fotos saíram do celular em alta resolução. Um script em Python recortou na proporção 16:9, reduziu para 960 por 540, corrigiu o contraste e aplicou nitidez. À direita está o logo, a imagem vetorial: desenhei no Figma com a ferramenta caneta, letra por letra, o lápis e a claquete, e exportei em SVG. Por ser vetor, ele amplia sem perder qualidade, ao contrário das fotos.");

// ---------------------------------------------------------------- 9. áudio e MIDI
s = slide("CONTEUDO", "Produção das mídias");
s.addText("Áudio e música MIDI", { placeholder: "title" });
texto(s, "Fala do Quadrinho gravada (original)", { x: 0.6, y: 1.45, w: 6.4, h: 0.4, bold: true, fontSize: 16 });
imagem(s, path.join(REL, "onda_antes.png"), 0.6, 1.9, 6.4, 1.15, "onda_antes");
texto(s, "Depois: sem ruído, voz robótica e volume padronizado", { x: 0.6, y: 3.25, w: 6.4, h: 0.4, bold: true, fontSize: 16 });
imagem(s, path.join(REL, "onda_depois.png"), 0.6, 3.7, 6.4, 1.15, "onda_depois");
texto(s, "Falas: passa-alta de 80 Hz, redução de ruído por FFT, voz robótica (fase zerada) e loudness −16 LUFS. Efeitos: corte do silêncio e pico em −1 dBFS. MP3 128 kbps.", { x: 0.6, y: 5.05, w: 6.4, h: 1.0, fontSize: 15, color: C.text2 });
cartao(s, 7.4, 1.45, 5.3, 4.6, "cartao_midi", C.text1);
texto(s, "Música MIDI", { x: 7.65, y: 1.65, w: 4.8, h: 0.5, bold: true, fontSize: 20, color: C.accent1 });
texto(s, [
  { text: "Composta pela Gabriela: melodia e baixo, 120 BPM, em loop", options: { bullet: true, breakLine: true } },
  { text: "O Godot não toca MIDI: o jogo lê o arquivo (notas, tempo, instrumentos)", options: { bullet: true, breakLine: true } },
  { text: "Um sintetizador gera ondas quadrada, triangular e dente de serra, e ruído para a percussão", options: { bullet: true } }
], { x: 7.65, y: 2.25, w: 4.8, h: 3.6, fontSize: 15, color: C.background1, paraSpaceAfter: 8 });
s.addNotes("A Gabriela gravou as falas do Quadrinho; no tratamento, o ruído foi reduzido, a voz ganhou um efeito robótico e o volume foi padronizado, e dá para ver a diferença nas formas de onda. Eu gravei cinco efeitos: carimbo, clique de caneta, plim no copo, bzzz e digitação, que toca quando uma fala não tem voz gravada. Nos efeitos, o silêncio do começo e do fim foi cortado. A música MIDI foi composta pela Gabriela, com melodia e baixo. Como o Godot não toca MIDI, o jogo lê o arquivo e sintetiza as notas quando abre.");

// ---------------------------------------------------------------- 10. vídeo e animação
s = slide("CONTEUDO", "Produção das mídias");
s.addText("Vídeo e animação", { placeholder: "title" });
imagem(s, path.join(REL, "video_antes.jpg"), 0.6, 1.45, 3.0, 3.6, "video_antes");
imagem(s, path.join(REL, "video_depois.jpg"), 3.8, 1.45, 3.0, 3.6, "video_depois");
texto(s, "3 h 38 min de gravação da tela juntados sem som e acelerados 150×: time-lapse de 87 s, depois OGV (Theora) para o Godot", { x: 0.6, y: 5.25, w: 6.2, h: 0.9, fontSize: 15, color: C.text2 });
const anim = [
  ["Quadro a quadro", "Stop motion com as 72 fotos (8 a 24 qps)"],
  ["Interpolação", "Robô flutuando, botões, cartões e carimbos (Tween)"],
  ["Por quadros em código", "Bola do minigame de FPS (_draw)"],
  ["Tempo real", "Tudo é gerado enquanto o jogo roda"]
];
anim.forEach(([t, d], i) => {
  const y = 1.45 + i * 1.2;
  cartao(s, 7.2, y, 5.5, 1.05, "anim_" + i);
  texto(s, t, { x: 7.45, y: y + 0.12, w: 5.0, h: 0.4, bold: true, fontSize: 17, color: C.accent1 });
  texto(s, d, { x: 7.45, y: y + 0.52, w: 5.0, h: 0.45, fontSize: 15 });
});
s.addNotes("O vídeo é a gravação da tela enquanto eu desenhava o cenário: três partes, 3 horas e 38 minutos. Elas foram juntadas sem som com o FFmpeg e aceleradas 150 vezes, virando um time-lapse de 87 segundos, convertido depois para OGV, o formato que o Godot reproduz. As animações usam três técnicas da disciplina: o stop motion quadro a quadro, a interpolação entre quadros-chave nas animações da interface e a animação por quadros gerada em código no minigame de FPS. Tudo roda em tempo real.");

// ---------------------------------------------------------------- 11. ferramentas
s = slide("CONTEUDO", "Produção das mídias");
s.addText("Ferramentas e equipamentos", { placeholder: "title" });
const ferr = [
  ["Godot 4.7 + GDScript", "autoria do jogo"], ["Aseprite", "cenário (Gustavo) e personagens (Gabriela)"],
  ["Figma", "logo vetorial"],
  ["Audacity e OBS", "gravação do áudio e da tela"], ["Python + FFmpeg", "tratamento de fotos, áudio e vídeo"],
  ["Claude (IA)", "apoio na programação"]
];
ferr.forEach(([t, d], i) => {
  const x = 0.6 + (i % 2) * 4.0, y = 1.5 + Math.floor(i / 2) * 1.2;
  texto(s, t, { x, y, w: 3.8, h: 0.42, bold: true, fontSize: 17 });
  texto(s, d, { x, y: y + 0.42, w: 3.8, h: 0.4, fontSize: 15, color: C.text2 });
});
cartao(s, 8.9, 1.5, 3.8, 4.6, "cartao_equip", C.text1);
texto(s, "Equipamentos", { x: 9.15, y: 1.7, w: 3.3, h: 0.5, bold: true, fontSize: 20, color: C.accent1 });
texto(s, [
  { text: (CFG.celular || "Celular") + ": câmera das fotos", options: { bullet: true, breakLine: true } },
  { text: "Headset Redragon Zeus Pro: microfone dos sons", options: { bullet: true, breakLine: true } },
  { text: "Pilha de livros como suporte fixo", options: { bullet: true, breakLine: true } },
  { text: "Computador com Windows", options: { bullet: true } }
], { x: 9.15, y: 2.3, w: 3.3, h: 3.6, fontSize: 15, color: C.background1, paraSpaceAfter: 8 });
s.addNotes("Estas foram as ferramentas usadas, todas gratuitas: o jogo no Godot, programado em GDScript; o Aseprite para o cenário em pixel art; o Figma para o logo; o Audacity para gravar os sons, com o microfone do headset Redragon Zeus Pro; o OBS para gravar a tela; e um script em Python com FFmpeg para tratar fotos, áudio e vídeo. As fotos foram feitas com o celular, usando uma pilha de livros para deixar a câmera parada.");

// ---------------------------------------------------------------- 12. problemas
s = slide("CONTEUDO", "Produção das mídias");
s.addText("Problemas e soluções", { placeholder: "title" });
const probs = [
  ["O Godot não toca MIDI", "Leitor de MIDI e sintetizador próprios"],
  ["O Godot não reproduz MP4", "Conversão do vídeo para OGV com o FFmpeg"],
  ["Textos longos não quebravam linha", "Ligar a quebra de linha antes do texto"],
  ["O .mid não vai sozinho no .exe", "Incluir *.mid no filtro de exportação"],
  ["Ruído nas gravações", "Redução de ruído e normalização"]
];
probs.forEach(([pr, so], i) => {
  const y = 1.5 + i * 1.0;
  cartao(s, 0.6, y, 5.6, 0.82, "prob_" + i);
  texto(s, pr, { x: 0.85, y, w: 5.2, h: 0.82, valign: "middle", fontSize: 16 });
  texto(s, "→", { x: 6.3, y, w: 0.6, h: 0.82, valign: "middle", align: "center", fontSize: 24, bold: true, color: C.accent1 });
  cartao(s, 7.0, y, 5.7, 0.82, "sol_" + i, "FFE7D6");
  texto(s, so, { x: 7.25, y, w: 5.3, h: 0.82, valign: "middle", fontSize: 16, bold: true });
});
s.addNotes("Os principais problemas: o Godot não toca MIDI, então foi feito um sintetizador. Ele também não reproduz MP4, então o vídeo foi convertido para OGV. Alguns textos longos não quebravam linha, o que foi resolvido mudando a ordem em que o rótulo é configurado. E o arquivo .mid precisou ser incluído no filtro de exportação para ir dentro do .exe.");

// ---------------------------------------------------------------- 13. requisitos
pres.addSection({ title: "Encerramento" });
s = slide("CONTEUDO", "Encerramento");
s.addText("O que o enunciado pede, e onde está", { placeholder: "title" });
const reqs = [
  ["Software educacional sobre o tema", "Jogo Quadro a Quadro sobre Animação, em Godot 4.7.2 (.exe para Windows)"],
  ["Interação não-linear", "O escritório é o centro: tarefas, computador, manual e vídeo em qualquer ordem"],
  ["Linguagem de programação", "GDScript, com leitor de MIDI e sintetizador próprios"],
  ["6 mídias originais da equipe", "Matricial, vetorial, áudio, MIDI, vídeo e animação (slides 7 a 10)"],
  ["Quiz: ≥ 5 de um banco de ≥ 15", "10 sorteadas de 30, sorteio novo a cada partida, percentual no fim"],
  ["Relatório técnico (PDF e texto)", "Proposta revisada, técnicas, equipamentos, software, problemas, antes e depois, código-fonte"],
  ["Material editado e não editado", "Mídias brutas e tratadas soltas no Drive, sem compactar"],
  ["Slides e demo ao vivo (15 min)", "Esta apresentação em PowerPoint e o jogo rodando agora"]
];
const cabR = { bold: true, color: C.background1, fill: { color: C.text1 }, fontSize: 15 };
s.addTable([[{ text: "Requisito", options: cabR }, { text: "Como foi cumprido", options: cabR }, { text: "", options: cabR }]].concat(
  reqs.map((r, i) => [
    { text: r[0], options: { bold: true, fontSize: 14, color: C.text1, fill: { color: i % 2 ? C.background1 : C.background2 } } },
    { text: r[1], options: { fontSize: 14, color: C.text1, fill: { color: i % 2 ? C.background1 : C.background2 } } },
    { text: "✓", options: { bold: true, fontSize: 18, align: "center", color: C.accent2, fill: { color: i % 2 ? C.background1 : C.background2 } } }
  ])
), { x: 0.6, y: 1.4, w: 12.1, colW: [3.6, 7.8, 0.7], rowH: 0.6, valign: "middle", border: { type: "solid", pt: 0.5, color: "DDE2EA" }, objectName: "tabela_requisitos" });
s.addNotes("Para fechar, o que o enunciado pede e onde está cada item. É um software educacional sobre animação, feito em Godot com GDScript. A navegação é não-linear: o jogador escolhe a ordem das tarefas e abre o manual e o vídeo quando quiser. As seis mídias são originais da equipe. O quiz sorteia 10 perguntas de um banco de 30, diferentes a cada partida, e mostra o percentual. O relatório técnico está em PDF e em Word, com a proposta revisada, técnicas, equipamentos, software, problemas e soluções, o antes e depois e o código-fonte. No Drive estão as mídias brutas e as tratadas, os slides e o .exe. Agora, a demonstração.");

// ---------------------------------------------------------------- 14. demonstração
s = slide("FECHAMENTO", "Encerramento");
s.addText("Vamos jogar", { placeholder: "title" });
texto(s, [
  { text: "1.  Abrir QuadroAQuadro.exe (tecla P pula para o dia 2 ou a avaliação)", options: { breakLine: true } },
  { text: "2.  Pegar um cartão no quadro, corrigir uma entrega no QuadroShop e aprovar", options: { breakLine: true } },
  { text: "3.  Mostrar o FPS a 6 e a 24 quadros por segundo", options: { breakLine: true } },
  { text: "4.  Abrir o manual e o vídeo de bastidores no computador", options: { breakLine: true } },
  { text: "5.  Responder a avaliação e mostrar o percentual e o ranking", options: { } }
], { x: 0.7, y: 1.8, w: 6.0, h: 4.2, fontSize: 20, color: C.background1, paraSpaceAfter: 12 });
imagem(s, shot("14_resultado.png"), 7.1, 1.8, 5.6, 3.15, "captura_resultado");
texto(s, "Obrigado! · Gustavo e Gabriela", { x: 7.1, y: 5.3, w: 5.6, h: 0.5, fontSize: 18, color: C.accent6 });
const links = [];
if (CFG.link_drive) links.push({ text: "Drive da entrega (mídias, relatório e .exe)", options: { hyperlink: { url: CFG.link_drive }, color: C.accent1, breakLine: true } });
if (CFG.link_github) links.push({ text: "Código no GitHub: " + CFG.link_github.replace(/^https?:\/\//, ""), options: { hyperlink: { url: CFG.link_github }, color: C.accent1, breakLine: !!CFG.link_itch } });
if (CFG.link_itch) links.push({ text: "Baixar o jogo: " + CFG.link_itch.replace(/^https?:\/\//, ""), options: { hyperlink: { url: CFG.link_itch }, color: C.accent1 } });
if (links.length) texto(s, links, { x: 7.1, y: 5.85, w: 5.6, h: 0.8, fontSize: 14, color: C.accent1, paraSpaceAfter: 4 });
s.addNotes("Roteiro da demonstração (cerca de 5 minutos): abrir o QuadroAQuadro.exe, pegar um cartão no quadro, corrigir uma entrega no computador e aprovar, mostrar o FPS, abrir o manual e o vídeo de bastidores, apertar P para ir à avaliação final e responder até o ranking. Se algo falhar, mostrar as capturas dos slides anteriores.");

(async () => {
  fs.mkdirSync(path.dirname(path.resolve(SAIDA)), { recursive: true });
  await pres.writeFile({ fileName: SAIDA });
  await applyTheme(SAIDA, THEME);
  console.log("ok", SAIDA, n, "slides");
})();
