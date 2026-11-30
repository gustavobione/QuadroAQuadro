---
name: gerar-entrega
description: Gera capturas de tela, relatório técnico (.docx e .pdf) e slides (.pptx) do Quadro a Quadro e monta a pasta da entrega para o Drive. Use quando as mídias reais já estiverem no jogo e o Gustavo pedir o relatório, os slides ou a entrega.
---

# Gerar a entrega

Pré-requisito: mídias reais processadas (skill `processar-midias`). Se `jogo/js/manifesto.js` estiver vazio, pare e avise.

## 1. Dados que só o Gustavo sabe

Se `ferramentas/cfg.json` não existir, copie `ferramentas/cfg_exemplo.json` e **pergunte** turma (NA/NB) e modelo do celular. Não invente.

Pergunte também, uma vez, se algo foi feito diferente do previsto em `contexto/07_midias_e_pipeline.md` (ferramenta da música, onde gravou, robô em PNG etc.). Se sim, ajuste os textos de `ferramentas/gerar_relatorio.py` e `ferramentas/gerar_slides.js` antes de gerar.

## 2. Dependências (uma vez)

`pip install -r ferramentas/requirements.txt` · `cd ferramentas && npm install && npx playwright install chromium`

## 3. Gerar

```
node ferramentas/testar_jogo.js jogo capturas
python ferramentas/gerar_relatorio.py . capturas entrega/Relatorio_Quadro_a_Quadro.docx ferramentas/cfg.json
node ferramentas/gerar_slides.js . capturas entrega/Slides_Quadro_a_Quadro.pptx ferramentas/cfg.json
```

O teste precisa terminar em `OK`. Se `gerar_slides.js` não achar o pptxgenjs, rode de dentro de `ferramentas/` ou com `NODE_PATH=ferramentas/node_modules`.

PDF: se houver LibreOffice, `soffice --headless --convert-to pdf --outdir entrega entrega/Relatorio_Quadro_a_Quadro.docx`; senão, oriente o Gustavo a abrir o .docx no Google Docs e baixar como PDF.

## 4. Conferir antes de entregar

- Abra o .docx (ou converta páginas em imagem) e confira: capa com turma, as 9 seções, figuras com as mídias **reais**, tabela de arquivos preenchida, Claude só como "apoio na programação", nenhum `______` sobrando.
- Slides: 13, notas presentes, sem texto estourando a caixa.
- Rode a skill `conferir-requisitos` (ou o agente `revisor-requisitos`).

## 5. Pasta do Drive (sem compactar)

```
entrega/Quadro a Quadro – Gustavo Bione/
  jogo/   midias_brutas/   midias_editadas/   ferramentas/
  Relatorio_Quadro_a_Quadro.pdf   Relatorio_Quadro_a_Quadro.docx   Slides_Quadro_a_Quadro.pptx
```

Copie (não mova) as pastas. Diga ao Gustavo o caminho e lembre de mandar o .pptx para a amiga com as notas.
