---
paths:
  - "jogo_godot/assets/img/**"
  - "arte/**"
  - "arte_pixel/**"
  - "jogo_godot/**/*.tres"
---

# Direção de arte (detalhes em `contexto/11_checklist_e_direcao_de_arte.md` e `contexto/12_guia_do_artista_pixel.md`)

- **Mundo em pixel art, interface em vetor.** O cenário real (do Gustavo) é **640 × 360 ampliado ×2**, com paleta própria apagada (não a de 18 cores); personagens em pixel seguem a mesma escala ×2 e a `arte/paleta_personagens.gpl` (ver `contexto/20_guia_personagens_e_logo.md`). Ampliação sempre inteira, nunca suavizada. Texto, botões, caixas, ícones, logo: vetor chapado (CSS/SVG).
- **Paleta de 18 cores (só interface/HUD e logo)** em `arte/paleta_quadro_a_quadro.txt` (`.gpl` para o Aseprite). Não introduza cor nova no jogo nem em SVG sem pedir; use as constantes de cor (`C_*`) de `jogo_godot/scripts/main.gd`.
- **Grade de 4 px:** medidas da interface em múltiplos de 4 (1 pixel do mundo = 4 px de tela). Contorno 4 px na cor Tinta `#141a26`; cantos 8 ou 16; sombra dura (ex.: `0 8px 0`), sem desfoque e sem degradê.
- **Laranja `#ff8a3d` só para interação/atenção.** Verde = aprovado/acerto, vermelho = devolvido/erro; não use como decoração.
- **Contraste mínimo 4,5:1** para texto (XAG 102). Texto sobre laranja ou verde deve ser Tinta `#141a26`, não branco. Confira com um cálculo de contraste antes de propor cor nova.
- **Texto ≥ 18 px** no palco de 1280 × 720 (XAG 101 para TV/projetor). Fonte sem serifa no corpo; fonte pixel nunca em parágrafos.
- **Alvos de clique ≥ 48 px.**
- Animações de sprite a 8 fps (125 ms) ou 12 fps (83 ms); transições de interface entre 120 e 300 ms.
- **Pixel art do amigo do Gustavo não é mídia do trabalho.** Se algum arquivo de `arte_pixel/` entrar no jogo entregue, o nome dele vai nos créditos e o relatório diz que é arte de apoio de terceiro. Nunca descreva essa arte como feita pelo Gustavo.
- Nunca gere arte (sprites, ilustrações, ícones de personagem) com IA para preencher lacunas: use o provisório existente e avise.
