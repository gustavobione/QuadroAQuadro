---
name: ligar-arte
description: Coloca no jogo Godot a arte que o Gustavo desenhou (pixel art do cenário em camadas, logo e robô em SVG, retratos da gerente, componentes de HUD do Figma) no lugar do desenho provisório em código. Use quando ele mandar imagens, PNGs do Aseprite ou SVGs do Figma.
---

# Ligar a arte do Gustavo no jogo

Toda a arte do jogo é dele (o amigo pixel artist não fez nada até hoje). Não desenhe, não "melhore" nem gere arte: só integre. Se faltar um pedaço, peça a ele.

## 1. Receber e guardar

- Originais: copie para `arte/cenario/` (pixel art) ou `midias_brutas/figma/` (SVG) sem alterar.
- Cópia do jogo, com nome padronizado: `jogo_godot/assets/cenario/` ou `jogo_godot/assets/img/`.
- Confira com Python/Pillow: tamanho, modo RGBA, `getbbox()` da transparência. As telas são **640 × 360** (o jogo amplia 2× sem suavizar).

## 2. Pixel art do cenário (camadas)

- Cada camada é uma imagem 640 × 360 com transparência, já na posição certa. Desenho em tela cheia: `_arte(nome, pai)` em `jogo_godot/scripts/main.gd`.
- Fundos por tela: `FUNDOS_ARTE` (mesa = diálogos, escritorio, quadro, elevador, pc).
- Objeto clicável: `_objeto_pixel(arquivo, nome, id, acao, pos_etiqueta, arquivo_mascara)`. O clique vale só no desenho (`ObjetoPixel._has_point`). O contorno branco é gerado com Pillow: alfa > 20, `MaxFilter(3)` menos o original → `<arquivo>_contorno.png`.
- Objeto parcialmente atrás de outra camada (ex.: elevador atrás da mesa): gere `<arquivo>_mascara.png` = alfa do objeto menos alfa da camada da frente, e tire do contorno a parte coberta.
- Ordem do escritório: fundo → elevador → mesa → quadro → monitor (`_tela_escritorio`).
- Medidas dentro de uma tela desenhada (colunas do quadro, círculos do elevador, área da tela do monitor): meça com Pillow (pixels escuros/cor das faixas) e multiplique por 2. Exemplo: `COLUNAS_QUADRO`, `PC_ESCALA`/`PC_POS`.

## 3. SVG (logo, robô, HUD)

- Logo: `jogo_godot/assets/img/logo.svg` (a tela inicial usa sozinha se existir). Robô: `img/robo.svg` (painel do Quadrinho e diálogos).
- Gerente: `img/gerente_<normal|satisfeita|seria|preocupada|sorrindo>.png` (ou um só `gerente.png`); filtro *nearest* se for pixel art.
- Carimbo: `img/carimbo_aprovado.(svg|png)` 400 × 140 é usado por `_carimbo` se existir.
- Outros componentes de HUD (botão, barra dos programas, painel do Quadrinho, ícones, post-it, bolinhas, meta): hoje são desenhados em código (`_botao`/`_estilizar_botao`, `_faixa_app`, `_painel_quadrinho`, `_barra_lote`, `_meta_qualidade`, `_desenhar_cartao`). Troque pelo SVG mantendo tamanho e posição; para botões com estados, use `StyleBoxTexture` com o SVG rasterizado no tamanho final.
- SVG é rasterizado na importação do Godot: entregue os `.svg` originais no Drive e diga isso no relatório.

## 4. Fechar

1. `ferramentas/testar_godot.ps1` = PASSOU (skill `testar-e-exportar`); olhe as capturas das telas mexidas.
2. Créditos já dizem "cenário em pixel art … Gustavo Teixeira Bione"; se a ferramenta mudar, ajuste o relatório (`ferramentas/gerar_relatorio.py`, tabela das mídias) sem inventar nada.
3. Linha no `contexto/10_historico_de_decisoes.md` e atualize a seção 0 do `contexto/17_checklists_para_completar.md` (HUD e arte que faltam).
