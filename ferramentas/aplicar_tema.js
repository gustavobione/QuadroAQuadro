// Grava as cores do tema no .pptx gerado pelo pptxgenjs (ppt/theme/theme1.xml).
// O pptxgenjs usa a paleta padrão do Office; sem este passo as cores do tema saem azul e laranja do Office.
// Uso: const { applyTheme } = require("./aplicar_tema.js"); await applyTheme("deck.pptx", { name, colors: {dk1, lt1, ...} });
const fs = require("fs");

function carregarJSZip() {
  try { return require("jszip"); } catch (e) {}
  return require(require.resolve("jszip", { paths: [require.resolve("pptxgenjs")] }));
}

const SLOTS = ["dk1", "lt1", "dk2", "lt2", "accent1", "accent2", "accent3", "accent4", "accent5", "accent6", "hlink", "folHlink"];

async function applyTheme(arquivo, tema) {
  const JSZip = carregarJSZip();
  const zip = await JSZip.loadAsync(fs.readFileSync(arquivo));
  const caminho = "ppt/theme/theme1.xml";
  let xml = await zip.file(caminho).async("string");
  for (const slot of SLOTS) {
    const cor = tema.colors && tema.colors[slot];
    if (!cor) continue;
    if (!/^[0-9A-Fa-f]{6}$/.test(cor)) throw new Error("Cor inválida em " + slot + ": " + cor);
    const re = new RegExp("<a:" + slot + ">[\\s\\S]*?</a:" + slot + ">");
    xml = xml.replace(re, "<a:" + slot + "><a:srgbClr val=\"" + cor.toUpperCase() + "\"/></a:" + slot + ">");
  }
  if (tema.name) xml = xml.replace(/(<a:clrScheme name=")[^"]*(")/, "$1" + tema.name + "$2").replace(/(<a:theme [^>]*name=")[^"]*(")/, "$1" + tema.name + "$2");
  zip.file(caminho, xml);
  // conserto conhecido do pptxgenjs em gráficos (não usado aqui, mas inofensivo)
  for (const nome of Object.keys(zip.files).filter((n) => /^ppt\/charts\/.*\.xml$/.test(n))) {
    const x = await zip.file(nome).async("string");
    zip.file(nome, x.replace(/<c:crossesAt val="autoZero"\/>/g, '<c:crosses val="autoZero"/>'));
  }
  fs.writeFileSync(arquivo, await zip.generateAsync({ type: "nodebuffer", compression: "DEFLATE" }));
}

module.exports = { applyTheme };
