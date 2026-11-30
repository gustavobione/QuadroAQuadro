---
name: gerar-entrega
description: Gera as capturas, o relatório técnico (.docx e .pdf), os slides (.pptx) e monta a pasta do Drive do Quadro a Quadro (Godot). Use quando as mídias reais estiverem no jogo e o Gustavo pedir o relatório, os slides ou a entrega.
---

# Gerar a entrega

Pré-requisito: mídias reais no jogo (skill `processar-midias`). Se a linha `MIDIAS:` do teste ainda tiver "provisorio" em alguma das 6 mídias, avise antes de seguir.

## 1. Dados e fatos

- `ferramentas/cfg.json`: turma 6NA, celular iPhone 11 Pro Max, `matricula_gabriela` 01701267 (equipe: Gustavo Teixeira Bione 01250733 e Gabriela Caetano Correa 01701267).
- Procure `______` em `ferramentas/gerar_relatorio.py` e `ferramentas/gerar_slides.js` (programa de gravação da tela, programa do cenário etc.) e **pergunte** ao Gustavo. Não invente.
- Se algo foi feito diferente do previsto (só efeitos sem falas, outra ferramenta de música…), ajuste os textos dos dois geradores antes.

## 2. Gerar (na raiz do projeto)

```
powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1 -Capturas capturas_godot
python ferramentas/gerar_relatorio.py . capturas_godot entrega/Relatorio_Quadro_a_Quadro.docx ferramentas/cfg.json
node ferramentas/gerar_slides.js . capturas_godot entrega/Slides_Quadro_a_Quadro.pptx ferramentas/cfg.json
soffice --headless --convert-to pdf --outdir entrega entrega/Relatorio_Quadro_a_Quadro.docx
```

Dependências: `pip install -r ferramentas/requirements.txt`; `cd ferramentas && npm install`. Sem `soffice` no PATH: `C:\Program Files\LibreOffice\program\soffice.exe`.

## 3. Conferir

- Relatório: capa com a equipe, turma e data; as seções pedidas (proposta revisada, descrição, as 6 mídias, técnicas, equipamentos, software, problemas e soluções, antes e depois, código-fonte); figuras com as mídias **reais**; Claude só como "apoio na programação"; nenhum `______`.
- Slides: 13, notas para a Gabriela, nada estourando a caixa.
- Agente `revisor-requisitos` (ou skill `conferir-requisitos`).

## 4. Drive (tudo solto, sem compactar)

```
Quadro a Quadro – Gustavo Bione e Gabriela Correa/
  QuadroAQuadro.exe
  jogo_godot/                (projeto)
  midias_brutas/             (72 HEIC, áudio, figma, MIDI, prints)
  videos_brutos/             (as 3 gravações do cenário: ficam fora do projeto, em Downloads)
  midias_editadas/           (inclui stop motion 24/12 qps e time-lapse 150×)
  ferramentas/
  Relatorio_Quadro_a_Quadro.pdf · Relatorio_Quadro_a_Quadro.docx · Slides_Quadro_a_Quadro.pptx
```

Copie (não mova). Lembre o Gustavo de mandar o .pptx com as notas para a Gabriela e de testar o .exe num PC que não seja o dele.
