# 20 · Guia dos personagens e do logo

Escrito em 30/11/2026. O que você desenha, em qual programa, com quais cores e em qual tamanho, para encaixar no cenário e no HUD que já existem.

> **Achado importante:** o cenário que você desenhou **não usa** a paleta de 18 cores do guia antigo (`arte/paleta_quadro_a_quadro.txt`).
> - Ele tem a paleta própria: oliva, cinza-azulado, marrom e mostarda, bem apagada, no estilo Cube Escape.
> - Mede **640 × 360**, ampliado **×2** na tela, e não 320 × 180 ×4.
>
> Como o código manda, este guia segue o cenário real. A paleta de 18 cores continua valendo só para a **interface** (HUD, botões, caixas).

## 0. Atualização de 02/12: arte da Gabriela (vale esta)

- **O gerente agora é homem:** Henrique Reynaud (nome escolhido no código para manter o sobrenome; trocar em `jogo/js/dados.js`, `GERENTE`, se quiserem outro). As seções sobre a "gerente Helena" abaixo ficam só como histórico.
- A Gabriela desenhou em pixel art, **120 × 160** cada (PNG com fundo transparente):
  - Quadrinho: `robo_normal.png`, `robo_acerto.png`, `robo_confuso.png`, `robo_erro.png` (TV bege com tela verde, gravata vermelha, base ciano);
  - gerente: `gerente.png` (óculos, barba, paletó vinho, camisa azul-petróleo), uma expressão só.
- Originais em `midias_brutas/personagens/`; no jogo em `jogo_godot/assets/img/`. Nos diálogos aparecem ampliados **2× (240 × 320) sem suavizar**.
- Paletas tiradas dos desenhos: `arte/paleta_robo_gabriela.gpl` (19 cores) e `arte/paleta_gerente_gabriela.gpl` (15 cores).
- Os desenhos provisórios feitos em código (robô e gerente em SVG) foram **apagados** do jogo.
- Isto é **imagem matricial**. A mídia **vetorial** continua sendo o **logo** (SVG do Figma), que ainda falta.

---

## 1. Pixel ou vetor? A decisão

O enunciado pede **pelo menos uma imagem vetorial** feita por você. O logo em vetor já cumpre isso, então os personagens **podem ser pixel art**.

| Peça | Formato | Programa | Por quê |
| --- | --- | --- | --- |
| **Logo** | **Vetor (SVG)** | Figma | Obrigatório: é a mídia vetorial. Fica na tela inicial, que é interface (vetor). Sim, é a melhor escolha. |
| **Quadrinho (robô)** | **Vetor (SVG)**, recomendado | Figma | Ele mora dentro do computador, que é interface vetorial. Aparece em 4 tamanhos (de 56 a 256 px), e o vetor fica nítido em todos; pixel art fica borrado nos tamanhos pequenos. Ainda reforça a mídia vetorial com uma segunda peça. |
| **Gerente Helena** | **Pixel art (PNG)** | Aseprite | Ela pertence ao escritório, que é pixel art. Com o mesmo tamanho de pixel do cenário, parece que sempre esteve lá. |

Se preferir o robô em pixel art, pode, desde que o logo seja vetor. Nesse caso use 48 × 64 px (seção 5).

---

## 2. As referências e o que tirar de cada uma

Use como referência para **olhar**: proporção, clima e cor. Não decalque nem copie os personagens.

| Referência | O que tirar | O que **não** tirar |
| --- | --- | --- |
| **Cube Escape / Rusty Lake** | Cores apagadas e "sujas", sombras chapadas em 2 ou 3 tons, rostos simples, clima de mistério leve. O seu cenário já tem essa cara. | O lado sinistro (cabeças de animal, olhos vazios, sangue). O jogo é educativo e leve. |
| **Habbo Hotel** | Cabeça grande e corpo pequeno, contorno escuro de 1 px, poucas cores por parte (base, luz, sombra), leitura clara em tamanho pequeno. | A paleta saturada e alegre demais (destoaria do cenário) e a visão isométrica (aqui é retrato de frente). |
| **Karen (Bob Esponja)** | A ideia de uma IA que **é** o computador: tela como rosto, expressões feitas na tela. Combina com o Quadrinho, a "IA do estúdio". | O desenho da Karen: monitor vertical com braço preso na parede e o rosto de linhas verdes. Faça o seu robô, com outro formato. |

**Mistura que funciona:** proporções do Habbo (cabeça grande, poucas cores) + cores e sombreado do Cube Escape (apagado, chapado).

---

## 3. Paleta dos personagens (tirada do seu cenário)

Arquivos prontos:
- **`arte/paleta_personagens.gpl`**: no Aseprite, Paleta → Load Palette.
- **`arte/paleta_personagens.png`**: a imagem com as amostras.

Das 24 cores, **21 foram tiradas do cenário**. As 3 marcadas "nova" são tons de pele e uma luz do terno, que não existiam no cenário, feitos na mesma linha apagada.

| Grupo | Cor | Hex | Onde está no cenário | Uso nos personagens |
| --- | --- | --- | --- | --- |
| Contorno | Contorno | `#191a1a` | lousa, linhas | contorno de tudo, pupilas |
| | Sombra profunda | `#232b2c` | tela do monitor | sombra mais escura, tela do robô |
| Cinzas | Cinza 1 | `#303c42` | painel do elevador | armação dos óculos, sombra do metal |
| | Cinza 2 | `#49555a` | elevador | prancheta, sombra |
| | Cinza 3 | `#637c80` | monitor | cabelo grisalho (sombra) |
| | Cinza monitor | `#819699` | moldura do monitor | corpo do robô, cabelo grisalho |
| | Metal | `#a2abb0` | porta do elevador | luz do metal, cabelo grisalho (luz) |
| | Metal claro | `#c0c9cf` | porta do elevador | brilho nas lentes |
| Quentes | Parede | `#ab9b76` | parede | **não** use em área grande do personagem (some na parede) |
| | Mesa | `#6f5a51` | frente da mesa | sombra quente, cinto, sapato |
| | Madeira escura | `#583c21` | moldura do quadro | cabelo castanho (sombra) |
| | Madeira clara | `#8d6034` | madeira | cabelo castanho |
| Pele | Pele luz | `#f2c8b3` | tampo da mesa | pele (base) |
| | Pele média, nova | `#d69f87` | — | pele (meio-tom) |
| | Pele sombra, nova | `#a8705c` | — | pele (sombra, nariz, pescoço) |
| Terno | Terno luz, nova | `#b85a45` | — | luz do terno |
| | Terno base | `#913d2f` | cabos | terno |
| | Terno sombra | `#55241c` | cabos | dobras e sombra do terno |
| Destaques | Mostarda | `#caa11a` | post-its, título do quadro | crachá, brinco, antena e olhos do robô |
| | Mostarda sombra | `#a38217` | post-its | sombra do crachá |
| | Papel | `#f3ead8` | (cor do HUD) | camisa, papel da prancheta |
| | Azul petróleo | `#2f6891` | "A FAZER" | alternativa para o terno, gravata |
| | Azul petróleo escuro | `#1c3d55` | — | sombra do azul |
| | Verde | `#457724` | "CONCLUÍDO" | detalhe pequeno (planta, botão) |

**Regras:**
- Use no máximo 12 a 14 cores por personagem.
- Cada parte do corpo leva 3 tons: luz, base e sombra.
- Sombra chapada, sem degradê e sem *anti-aliasing* suave.

### Gerente de terno vermelho: destoa?

**Não destoa, se for o vermelho tijolo do cenário** (`#913d2f`, que já está nos cabos). É até bom:
- o fundo é oliva e cinza, e um terno vinho deixa ela no foco da cena;
- na caixa de diálogo (azul-marinho `#2d3650`), o vinho aparece bem.

**Não use o vermelho do HUD** (`#e5484d`): no jogo ele significa "erro/devolvido". Uma gerente desse vermelho pareceria "bronca" o tempo todo.

Alternativas, se quiser testar: azul petróleo (`#2f6891`), mais séria e fria, ou mostarda (`#caa11a`), mais criativa.

---

## 4. Gerente Helena Reynaud (pixel art, Aseprite)

### Quem ela é (para guiar o desenho)
Diretora de animação do estúdio Lanterna Mágica, uns 38 a 40 anos, bonita e elegante, confiante. Exigente, mas justa: cobra e elogia. Ela avalia você.

### Ideias de visual (escolha e misture)
- Terno tijolo com camisa cor de papel e gola aparente.
- **Óculos de armação grossa e escura**: o provisório já tem e virou "a marca" dela.
- Cabelo:
  - loiro na altura do ombro, com volume e uma mecha atrás da orelha (rampa do cabelo loiro, seção 8);
  - ou coque castanho com um **lápis espetado** (detalhe de animadora).
- **Crachá mostarda** no peito e uma prancheta no braço, aparecendo na parte de baixo do retrato.
- Brinco pequeno mostarda.

### Tamanho e formato
- **Tela no Aseprite: 96 × 128 px** (busto: cabeça, ombros e começo do peito), fundo **transparente**, modo RGBA.
- No jogo, cada pixel vira **2 × 2 na tela**, o mesmo tamanho de pixel do cenário, e o retrato aparece com 192 × 256.
- A cabeça ocupa uns 55 a 60 px de altura (proporção Habbo: cabeça grande).
- Contorno de 1 px em `#191a1a`.
- **Não amplie** ao exportar: exporte a 100%. O jogo amplia sem borrar.

### As 5 expressões
Uma tela por expressão, todas do **mesmo tamanho e na mesma posição**. Desenhe a "normal", duplique o quadro e mude só o rosto (sobrancelhas, olhos e boca).

| Arquivo | Quando aparece | O que muda no rosto |
| --- | --- | --- |
| `gerente_normal.png` | apresentação, conversas | boca reta, sobrancelhas neutras |
| `gerente_satisfeita.png` | manhã do dia 2 com nota boa | sorriso de lado, olhos meio fechados |
| `gerente_seria.png` | nota média, lista de espera | boca reta, sobrancelhas baixas e retas |
| `gerente_preocupada.png` | nota baixa, "não foi desta vez" | sobrancelhas inclinadas para cima no meio, boca para baixo |
| `gerente_sorrindo.png` | final "Contratado!" | sorriso aberto, olhos fechados em arco |

Salve os 5 PNG e o `.aseprite` em `midias_brutas/pixel/gerente/`. Eu ligo no jogo e ajusto os tamanhos para ampliação inteira (×2).

---

## 5. Quadrinho, o robô (vetor, Figma)

### Ideias de conceito (escolha uma)

| Ideia | Como é | Por que combina |
| --- | --- | --- |
| **A. Monitor de tubo com bracinhos** (estilo Karen, mas seu) | Cabeça = monitor antigo de tubo, com a mesma cor e os mesmos cantos arredondados do monitor do cenário (`#819699`). O rosto aparece **na tela** (olhos e boca em mostarda ou azul claro). Corpo pequeno, 2 bracinhos e uma antena com luz. | Ele "é" o computador do escritório, e a expressão muda só na tela. É a mais fácil. |
| **B. Câmera de cinema antiga** | Corpo = câmera; as 2 bobinas de filme em cima viram "orelhas"; a lente vira um olho grande. | Tema animação/cinema, e o estúdio se chama Lanterna Mágica. |
| **C. Lanterna mágica** (projetor antigo) | Cabeça de projetor com chaminé, lente como olho e um feixe de luz quando fala. | É o nome do estúdio: vira mascote da marca. |
| **D. Claquete** | Corpo de claquete, e a parte de cima abre como uma boca. | Muito expressivo e simples de montar com retângulos. |

**Recomendação: A** (mais rápida e conversa com o cenário) ou **B** (mais temática).

### Tamanho e regras
- **Prancheta 280 × 380 px**, fundo transparente.
- Aparece pequeno (56 × 74) e grande (256 × 256): use **formas grandes**, olhos grandes e pouco detalhe fino.
- **Contorno de 8 a 10 px** em `#141a26`: no tamanho pequeno ele vira cerca de 2 px e continua visível. Um contorno de 4 px desaparece.
- Cantos arredondados, sombra **dura** (um retângulo mais escuro deslocado), sem degradê e sem desfoque.
- Cores:
  - corpo nos cinzas do monitor (`#819699`, `#637c80`, `#a2abb0`);
  - tela/rosto em `#232b2c`;
  - olhos em mostarda `#caa11a` ou azul claro `#7fa7d9`;
  - **só a luz da antena** em laranja `#ff8a3d` (laranja = "atenção", e ele é quem ajuda).
- Antes de exportar, reduza o zoom no Figma até ver o robô com uns 60 px. Se ainda dá para entender, está bom.
- Exportar: selecione o frame → Export → **SVG**, com **Outline text** ligado (se tiver texto) → `midias_brutas/figma/robo.svg`.

---

## 6. Logo (vetor, Figma): obrigatório

- **Prancheta 860 × 270 px**, fundo transparente. A tela inicial é azul-noite `#1e2433`.
- Cores do HUD:
  - letras em laranja `#ff8a3d` com sombra dura em `#d96a22` ou `#5c3a24` (como o provisório);
  - contorno em Tinta `#141a26`;
  - detalhes em Papel `#f3ead8`.
- Pode usar uma fonte grátis (a do jogo é a **Bungee**, licença livre), desde que **você monte o logo**. Exporte com **Outline text**.
- Ideias para ficar "seu" (escolha uma):
  1. **Fotogramas:** cada palavra dentro de um quadro de filme, com os furinhos nas bordas.
  2. **Os dois "Q" como bobinas de filme** (círculo com furos).
  3. **Flipbook:** "QUADRO" repetido com uma letra que "anda" entre as duas palavras, ou um "A" no meio como uma página virando.
  4. Um **quadradinho mostarda** (post-it) atrás do "a" do meio, puxando para o quadro de tarefas do cenário.
- Exportar: frame → Export → **SVG** → `midias_brutas/figma/logo.svg`.
- Tire prints do Figma durante o processo → `midias_brutas/prints/` (vão no relatório).

---

## 7. Resumo dos arquivos

| O que | Formato | Tamanho | Onde salvar |
| --- | --- | --- | --- |
| Logo | SVG (Figma) | 860 × 270 | `midias_brutas/figma/logo.svg` |
| Quadrinho | SVG (Figma) | 280 × 380 | `midias_brutas/figma/robo.svg` |
| Gerente × 5 | PNG (Aseprite) + `.aseprite` | 96 × 128 cada | `midias_brutas/pixel/gerente/gerente_<expressão>.png` |
| Prints do processo | PNG/JPG | qualquer | `midias_brutas/prints/` |

**Ordem para hoje:**
1. Logo (cerca de 1 h, obrigatório).
2. Quadrinho (cerca de 1 h).
3. Gerente (cerca de 1 h 30: a normal primeiro, depois as outras 4 mudando só o rosto).

Música e prints entram no meio, conforme der tempo. Quando chegar cada peça, peça ao Claude Code para ligar a arte (skill `ligar-arte`).

---

## 8. Paletas finais com sombras (30/11: Charlie Morningstar e robô de cabeça de TV)

Arquivos:

| Personagem | Para o programa | Amostras com nomes e hex |
| --- | --- | --- |
| Gerente | `arte/paleta_gerente.gpl` (Aseprite) | `arte/paleta_gerente.png` |
| Quadrinho | `arte/paleta_quadrinho.gpl` | `arte/paleta_quadrinho.png` (Figma: copie os hex) |

Cada material tem uma rampa **luz → base → sombra → dobra**:
- **base** é a maior área;
- **sombra** fica do lado oposto à luz (a luz vem de cima, à esquerda);
- **dobra** só nas dobras e encontros (sob a gola, entre os braços);
- **luz** é uma faixa fina no lado iluminado.

As duas paletas compartilham o **vinho `#9e3837`** como "cor do estúdio Lanterna Mágica": o terno da gerente e a gravata do robô.

### Gerente Helena: referência Charlie Morningstar

**Aproveitar:** terno inteiro vinho com lapela e gravata-borboleta pretas, camisa clara, cabelo loiro, bochecha corada, postura expressiva (mãos no rosto, gestos largos), sorriso grande na expressão "sorrindo".

**Não copiar** (para não virar a Charlie com outro nome): o cabelo comprido com franja dela, os círculos vermelhos das bochechas, o rosto de demônio e o estilo do desenho. A Helena tem marcas próprias:
- **óculos de armação grossa**;
- **cabelo loiro curto ou em coque com um lápis espetado**;
- **crachá mostarda**;
- prancheta;
- uns 38 a 40 anos: rosto liso, sem rugas (a "linha interna" fica só para nariz, orelha e queixo).

| Material | Luz | Base | Sombra | Dobra |
| --- | --- | --- | --- | --- |
| Terno | `#c25a4e` | `#9e3837` | `#6b2428` | `#44181b` |
| Lapela e gravata-borboleta | `#49555a` | `#303c42` | `#232b2c` | `#191a1a` |
| Camisa | `#f3ead8` | `#ddd0b5` | `#ab9b76` | — |
| Cabelo loiro | `#efdba6` | `#d2b46c` | `#a6864a` | `#6e5530` |
| Pele | `#f9e0d2` | `#f2c8b3` | `#d69f87` | `#a8705c` |
| Rosto | blush `#d9826f` | batom `#8a2f33` | linha interna `#6f4a3e` | — |
| Olhos | esclera `#f3ead8` | íris `#caa11a` | íris sombra `#a38217` | pupila `#191a1a` |
| Óculos | brilho `#c0c9cf` | armação `#232b2c` | — | — |
| Crachá e brinco | `#e3bf3c` | `#caa11a` | `#a38217` | — |
| Contorno | `#191a1a` | | | |

- O vinho é mais escuro e menos saturado que o vermelho de erro do HUD (`#e5484d`), então não se confunde com ele, e conversa com os cabos do cenário (`#913d2f`).
- A íris mostarda puxa os olhos amarelos da Charlie e o mostarda do quadro de tarefas.

### Quadrinho: robô de cabeça de TV

**Aproveitar:**
- TV antiga com antena;
- **rosto desenhado na tela**: as expressões mudam só ali;
- **barras de cor** na parte de baixo da tela;
- colete escuro com botões, mangas e luvas brancas, gravata-borboleta.

**Fazer diferente do desenho de referência** (é arte de outra pessoa):
- o gabinete na **cor do monitor do cenário** (cinza-azulado), não preto;
- as barras com **as 6 cores dos programas do computador** (o robô "mostra" os programas);
- sem chapéu-coco, ou troque por um fone de ouvido ou uma boina de animador;
- a luz laranja na ponta da antena acende quando ele fala.

| Material | Luz | Base | Sombra | Dobra |
| --- | --- | --- | --- | --- |
| Gabinete da TV | `#a2abb0` | `#819699` | `#637c80` | `#49555a` |
| Moldura da tela e botões | botão `#a2abb0` | moldura `#303c42` | fundo `#232b2c` | — |
| Tela (rosto) | reflexo `#f4f4f4` | `#dfe5e3` | borda `#b8c4c2` | traços `#141a26` |
| Antena | — | haste `#303c42` | luz `#ff8a3d` | luz sombra `#d96a22` |
| Colete | `#49555a` | `#303c42` | `#232b2c` | botões `#f3ead8` |
| Mangas e luvas | `#f4f4f4` | `#dde1ea` | `#aab3cc` | `#7d86a3` |
| Gravata (cor do estúdio) | `#c25a4e` | `#9e3837` | `#6b2428` | — |
| Contorno | `#141a26` | | | |

Barras de cor da tela, da esquerda para a direita (as cores dos programas no jogo):

| Programa | Cor |
| --- | --- |
| QuadroShop | `#7fa7d9` |
| VelociPlayer | `#ffd166` |
| Calculadora | `#9be7a1` |
| CelFolha | `#f2a7c3` |
| Interpola | `#c3a6ff` |
| Pedidos | `#e9dcc0` |

No vetor, a sombra é uma **forma chapada** por cima da base (sem degradê). As mangas brancas usam sombra lilás-acinzentada (`#aab3cc`, a "Névoa" do HUD), como na referência: o branco fica bonito no fundo azul-marinho da caixa de diálogo.
