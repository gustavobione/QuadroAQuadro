// Gera jogo_godot/scripts/dados.gd a partir de jogo/js/dados.js (única fonte do conteúdo).
// Uso (na raiz do projeto): node ferramentas/gerar_dados_godot.js
const fs = require('fs');
const path = require('path');
const raiz = path.resolve(__dirname, '..');
const window = {};
new Function('window', fs.readFileSync(path.join(raiz, 'jogo', 'js', 'dados.js'), 'utf8'))(window);
const D = window.DADOS;
// JSON é um literal válido em GDScript (dicionários, listas, strings, números, true/false/null).
let out = '# Gerado automaticamente por ferramentas/gerar_dados_godot.js a partir de jogo/js/dados.js.\n' +
  '# Não edite à mão: mude o dados.js e rode o gerador de novo.\nextends RefCounted\n\n';
for (const [k, v] of Object.entries(D)) out += 'const ' + k + ' = ' + JSON.stringify(v, null, '\t') + '\n\n';
fs.writeFileSync(path.join(raiz, 'jogo_godot', 'scripts', 'dados.gd'), out.replace(/\r?\n/g, '\n'));
console.log('dados.gd gerado: ' + Object.keys(D).join(', '));
