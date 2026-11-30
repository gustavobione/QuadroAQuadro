# 18 · Fontes (proposta de 30/11)

Hoje o Godot usa a fonte padrão dele e o HTML usa Segoe UI. Esta é a proposta para dar identidade ao jogo. Todas são gratuitas no Google Fonts, com licença **SIL Open Font License**: podem ir dentro do `.exe` e precisam ser citadas nos créditos e no relatório ("Fontes: … (SIL OFL)"). **Aplicadas no Godot em 30/11** (aprovado pelo Gustavo): arquivos e licenças em `jogo_godot/assets/fontes/`, papéis em `ARQ_FONTES` (`main.gd`), citadas nos créditos e no relatório. O HTML (plano B) continua com Segoe UI. Acentos conferidos: todas têm; ▶ ◀ ✓ ✗ vêm da fonte padrão do Godot (fallback).

| Uso | Fonte | Por quê | Alternativa |
| --- | --- | --- | --- |
| Títulos grandes (logo, tela inicial, títulos de tela, "Contratado!", ranking) | **Bungee** | Feita para letreiro e placa, combina com o estúdio num cinema antigo; grossa e legível de longe no projetor | Lilita One |
| Texto corrido (diálogos, manual, quiz, painel do Quadrinho, resumo do dia) | **Atkinson Hyperlegible** | Desenhada para máxima legibilidade (Braille Institute), boa em parágrafo e com acentos claros; reforça o cuidado de acessibilidade no relatório | Lexend |
| Post-it e balão da gerente no escritório, cartões do kanban | **Patrick Hand** | Letra de mão legível, sem virar "fonte de criança" | Kalam |
| Painel do elevador: placas e números | **Overpass** (Bold) | Inspirada nas placas de sinalização de estrada; parece placa gravada em metal | Barlow Condensed |
| Painel do elevador: visor ("ANDAR 1 · ANIMAÇÃO") | **VT323** | Parece visor de terminal ou de LED antigo | Share Tech Mono |
| Computador: barras de título, nomes dos programas, ícones, botões do "Lanterna OS" | **Pixelify Sans** | Pixel, mas legível em tamanho médio; liga a interface com a pixel art do amigo | Silkscreen (só em textos curtos) |
| Computador: números (Calculadora de Quadros 98, linha do tempo, "quadro 3 de 9", fps) | **IBM Plex Mono** | Monoespaçada: números alinhados, cara de software | Space Mono |

Regras:

- No máximo essas 7, cada uma com um papel só. Texto longo **sempre** em Atkinson Hyperlegible, mesmo dentro do computador: pixel e letra de mão cansam em parágrafo.
- Tamanho mínimo de 18 px no texto corrido (já é a regra do projeto).
- Conferir os acentos (ã, ç, é, õ) de cada fonte na hora de aplicar, principalmente VT323 e Pixelify Sans.
- Figma: o Figma já tem essas fontes. No logo, exportar com *Outline text*.
- Godot: os `.ttf` ficam em `jogo_godot/assets/fontes/`, com um tema por papel.
