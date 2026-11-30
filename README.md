# Quadro a Quadro

Jogo educativo sobre **Animação como recurso para Sistemas Multimídia**, feito em **Godot 4.7.2**.

Equipe: Gustavo Teixeira Bione (01250733) e Gabriela Caetano Correa (01701267) · Sistemas Multimídia, turma 6NA, 2026.

O jogo está em `jogo_godot/`. As mídias já vêm no repositório, então depois do clone o jogo abre com as imagens. O contexto completo do projeto fica em `contexto/` (comece por `contexto/00_LEIA_PRIMEIRO.md`).

## Rodar o jogo num PC novo

1. Instale o **Git** e baixe o projeto:
   ```powershell
   git clone https://github.com/gustavobione/QuadroAQuadro.git
   ```
2. Instale o **Godot 4.7.2** (versão *standard*, não a .NET): https://godotengine.org/download/archive/
3. Abra o Godot → **Importar** → escolha `jogo_godot/project.godot` → **Executar** (F5).

Só isso já roda o jogo.

## Para mexer nas mídias, gerar o .exe e a entrega

| Precisa | Para quê | Como instalar |
| --- | --- | --- |
| Export templates do Godot 4.7.2 | Gerar o `QuadroAQuadro.exe` | No Godot: Editor → Manage Export Templates → Download and Install |
| Python 3 | Tratar as mídias, gerar o relatório | python.org; depois `pip install -r ferramentas/requirements.txt` |
| FFmpeg | Áudio e vídeo | `winget install Gyan.FFmpeg` |
| Node.js | Gerar os slides | nodejs.org; depois `npm install` dentro de `ferramentas/` |
| LibreOffice | Relatório em PDF | libreoffice.org |

Comandos (na pasta do projeto):

```powershell
python ferramentas/processar_midias.py .
```
```powershell
python ferramentas/copiar_midias_godot.py
```
```powershell
powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1 -Godot "C:\caminho\Godot_v4.7.2-stable_win64_console.exe"
```

1. O primeiro comando trata as mídias de `midias_brutas/`.
2. O segundo leva as mídias tratadas para o Godot.
3. O terceiro joga o jogo inteiro sozinho e precisa terminar com **PASSOU**.

O vídeo do cenário (gravações longas, fora do GitHub) vira time-lapse com:

```powershell
python ferramentas/fazer_timelapse.py "C:\caminho\das\gravacoes" --fator 150
```

Para exportar o `.exe`, que não vai para o GitHub porque passa de 100 MB:

```powershell
& "C:\caminho\Godot_v4.7.2-stable_win64_console.exe" --headless --path jogo_godot --export-release "Windows Desktop" "$PWD\entrega\QuadroAQuadro.exe"
```

## Pastas

| Pasta | O que é |
| --- | --- |
| `jogo_godot/` | O jogo (Godot 4.7.2, GDScript) |
| `jogo/js/dados.js` | Textos do jogo: falas, manual, quiz, tarefas. O `jogo_godot/scripts/dados.gd` é gerado dele com `node ferramentas/gerar_dados_godot.js` |
| `midias_brutas/` | Originais, sem edição (não apagar) |
| `midias_editadas/` | Mídias tratadas pelo script |
| `ferramentas/` | Scripts de mídia, teste, relatório e slides |
| `contexto/` | Decisões, roteiro, requisitos e checklists |
| `entrega/` | Onde o `.exe` é exportado |

O HTML em `jogo/` foi o protótipo inicial e não é mais mantido. A pasta fica só porque o `dados.js` e os scripts de mídia ainda usam esse caminho.

Licenças de terceiros: as fontes em `jogo_godot/assets/fontes/` são SIL Open Font License (arquivos `OFL_*.txt` na mesma pasta).
