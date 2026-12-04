#!/usr/bin/env python3
"""Gera o relatório técnico (.docx) do protótipo Quadro a Quadro."""
import json
import sys
from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

RAIZ = Path(sys.argv[1])          # cópia da pasta QuadroAQuadro
SHOTS = Path(sys.argv[2])         # capturas de tela do jogo
SAIDA = Path(sys.argv[3])         # arquivo .docx
CFG = json.loads(Path(sys.argv[4]).read_text(encoding="utf-8")) if len(sys.argv) > 4 else {}
AQUI = Path(__file__).parent

REL = RAIZ / "relatorio_imagens"
DET = json.loads((REL / "detalhes_midias.json").read_text(encoding="utf-8")) if (REL / "detalhes_midias.json").exists() else {}
LARANJA = RGBColor(0xD9, 0x6A, 0x22)

doc = Document()
sec = doc.sections[0]
sec.page_height, sec.page_width = Cm(29.7), Cm(21.0)
sec.left_margin = sec.right_margin = Cm(2.2)
sec.top_margin = sec.bottom_margin = Cm(2.0)

st = doc.styles["Normal"]
st.font.name = "Arial"
st.font.size = Pt(11)
st.element.rPr.rFonts.set(qn("w:eastAsia"), "Arial")
st.paragraph_format.space_after = Pt(6)
st.paragraph_format.line_spacing = 1.15
for nivel, tam in [(1, 16), (2, 13)]:
    h = doc.styles["Heading %d" % nivel]
    h.font.name = "Arial"; h.font.size = Pt(tam); h.font.bold = True
    h.font.color.rgb = RGBColor(0x1E, 0x24, 0x33)
    h.element.rPr.rFonts.set(qn("w:eastAsia"), "Arial")
    h.paragraph_format.space_before = Pt(14 if nivel == 1 else 10)
    h.paragraph_format.space_after = Pt(6)
    h.paragraph_format.keep_with_next = True


def p(texto="", negrito=False, centro=False, tam=None, cor=None, italico=False):
    par = doc.add_paragraph()
    if centro:
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = par.add_run(texto)
    r.bold = negrito; r.italic = italico
    if tam: r.font.size = Pt(tam)
    if cor: r.font.color.rgb = cor
    return par


def item(texto, rotulo=None):
    par = doc.add_paragraph(style="List Bullet")
    if rotulo:
        r = par.add_run(rotulo + " "); r.bold = True
    par.add_run(texto)
    return par


def sombrear(celula, cor="1E2433"):
    tcPr = celula._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear"); shd.set(qn("w:color"), "auto"); shd.set(qn("w:fill"), cor)
    tcPr.append(shd)


def tabela(cabecalho, linhas, larguras=None, tam=9.5):
    t = doc.add_table(rows=1, cols=len(cabecalho))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, c in enumerate(cabecalho):
        cel = t.rows[0].cells[i]
        cel.text = ""
        r = cel.paragraphs[0].add_run(c); r.bold = True; r.font.size = Pt(tam); r.font.color.rgb = RGBColor(255, 255, 255)
        sombrear(cel)
    for linha in linhas:
        cels = t.add_row().cells
        for i, v in enumerate(linha):
            cels[i].text = ""
            r = cels[i].paragraphs[0].add_run(str(v)); r.font.size = Pt(tam)
    if larguras:
        for row in t.rows:
            for i, w in enumerate(larguras):
                row.cells[i].width = Cm(w)
    doc.add_paragraph()
    return t


FIG = [0]


def figura(caminho, legenda, largura=16):
    caminho = Path(caminho)
    if not caminho.exists():
        return False
    FIG[0] += 1
    legenda = "Figura %d – %s" % (FIG[0], legenda)
    par = doc.add_paragraph(); par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.keep_with_next = True
    par.add_run().add_picture(str(caminho), width=Cm(largura))
    leg = doc.add_paragraph(); leg.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = leg.add_run(legenda); r.italic = True; r.font.size = Pt(9)
    return True


def quebra():
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)


# ------------------------------------------------------------------ capa
for _ in range(3):
    doc.add_paragraph()
p("Sistemas Multimídia", negrito=True, centro=True, tam=18)
p("Relatório Técnico – Unidade 2", centro=True, tam=14)
doc.add_paragraph()
p("Protótipo de Sistema Multimídia", centro=True, tam=13)
p("QUADRO A QUADRO", negrito=True, centro=True, tam=30, cor=LARANJA)
p("Jogo educativo sobre Animação como recurso para Sistemas Multimídia", centro=True, tam=12, italico=True)
for _ in range(6):
    doc.add_paragraph()
p("EQUIPE:", centro=True)
p("Gustavo Teixeira Bione · matrícula 01250733", centro=True)
p("Gabriela Caetano Correa · matrícula " + CFG.get("matricula_gabriela", "01701267"), centro=True)
p("TURMA: " + CFG.get("turma", "______"), centro=True)
p(CFG.get("data", "Novembro de 2026"), centro=True)
quebra()

# ------------------------------------------------------------------ 1. proposta revisada
doc.add_heading("1. Versão revisada da proposta", 1)
p("Tema: Animação como recurso para Sistemas Multimídia (1ª opção da proposta). Equipe: Gustavo Teixeira Bione e Gabriela Caetano Correa.")
p("O protótipo é o jogo educativo Quadro a Quadro. O jogador é um candidato no intensivo de 2 dias do Estúdio Lanterna Mágica, "
  "um estúdio de jogos que tem 2 vagas no setor de animação para 4 candidatos. O gerente Henrique Reynaud prende as tarefas no "
  "quadro kanban e dá o retorno na manhã seguinte; o Quadrinho, a IA do estúdio, ajuda a pesquisar. No fim do 2º dia, "
  "a avaliação final gera um ranking: quem fica entre os 2 primeiros é contratado.")
doc.add_heading("Mudanças em relação à proposta enviada", 2)
tabela(["Item", "Proposta inicial", "Versão final", "Motivo"], [
    ["Plataforma", "Godot Engine 4 (GDScript)", "Godot Engine 4.7 (GDScript), exportado como .exe para Windows", "Mantido"],
    ["Música MIDI", "Addon Godot MIDI Player", "Leitor de MIDI e sintetizador próprios em GDScript", "Sem depender de addon de terceiros; o arquivo .mid é lido e sintetizado quando o jogo abre"],
    ["Equipe", "Individual (Gustavo)", "Dupla: Gustavo Teixeira Bione e Gabriela Caetano Correa", "A Gabriela entrou na equipe e o professor foi avisado"],
    ["Minigames", "Stop Motion, FPS e outros em ideação", "6 programas de tarefa no computador do jogo: QuadroShop (montar e corrigir stop motion), VelociPlayer (FPS), Calculadora de Quadros 98, CelFolha (camadas), Interpola (quadros-chave e interpolação) e Pedidos.exe (técnicas e etapas do 3D)", "Os conteúdos que estavam em ideação ganharam prática; o jogador aprende fazendo e consertando entregas"],
    ["Imagem vetorial", "Personagens, cenários, ícones e interface no Figma", "Logo do jogo no Figma (SVG); personagens e cenário viraram pixel art (matricial); a interface é desenhada por código", "Direção de arte: pixel art no mundo e vetor na interface, com uma paleta única"],
    ["Áudio", "Narração e falas gravadas por mim", "Falas do Quadrinho gravadas pela Gabriela; efeitos sonoros gravados por mim", "Divisão do trabalho na dupla"],
    ["Música (autoria)", "Composta por mim no MuseScore", "Composta pela Gabriela; as notas foram transcritas para MIDI com apoio de IA (apoio na programação)", "Divisão do trabalho na dupla"],
    ["Vídeo", "Bastidores com tela e webcam (OBS) editados no CapCut", "Gravação da tela enquanto desenhei o cenário (OBS), acelerada 150× com FFmpeg (time-lapse de 87 s)", "3 h 38 min de processo real cabem em menos de 1,5 min"],
    ["Manual", "Ilusão de movimento, brinquedos ópticos, keyframes, princípios da animação…", "7 páginas alinhadas aos slides da disciplina e 11 tópicos de como fazer cada tarefa, com exemplo passo a passo", "O manual e o quiz seguem o que foi ensinado na disciplina"],
    ["Suporte da câmera", "Tripé", "Pilha de livros", "Suporte improvisado para manter a câmera parada"],
    ["Personagens", "Gerente e robô", "Gerente Henrique Reynaud e o robô Quadrinho, a IA do estúdio, em pixel art desenhada pela Gabriela (o Quadrinho com 4 expressões); 3 rivais aparecem só no ranking", "O gerente organiza o intensivo e dá o retorno; o robô ajuda sem competir"],
    ["Estrutura", "Semana de treinamento de um estagiário, com avaliação surpresa", "Intensivo de 2 dias de um candidato, com quadro kanban, retorno do gerente e avaliação final com ranking (top 2 contratado)", "Dá ritmo de jogo (rotina, retorno, comparação com rivais) sem aumentar o conteúdo"],
    ["Quiz", "10 perguntas de 30", "10 perguntas sorteadas de 30, com percentual", "Mantido"],
    ["Ferramentas", "Figma, Audacity, MuseScore, CapCut, FFmpeg, OBS", "Aseprite, Figma, Audacity, OBS Studio, Python (Pillow) e FFmpeg", "Tratamento das mídias automatizado por script, com o antes e depois registrado"],
], [2.6, 3.6, 4.0, 6.4], tam=8.5)

# ------------------------------------------------------------------ 2. descrição
doc.add_heading("2. Descrição do protótipo", 1)
p("O jogo foi feito no Godot Engine 4.7 e exportado como QuadroAQuadro.exe para Windows: abre com dois cliques, sem instalação e sem internet. A tela tem 1280 × 720 pixels e se ajusta ao tamanho da janela. Todas as telas são montadas por código (GDScript).")
doc.add_heading("Estrutura de navegação (não-linear)", 2)
p("O escritório é a tela central: no meio da parede fica o quadro kanban com as tarefas do dia, à direita o computador, à esquerda o elevador e, sobre a mesa, o recado do gerente. "
  "O usuário escolhe livremente a ordem das tarefas, pode sair de uma tarefa no meio (ela fica em Fazendo, com o progresso guardado) e, dentro do computador, "
  "consulta o manual, o vídeo de bastidores e o Quadrinho a qualquer momento, como no Material Didático Interativo das disciplinas DOL/EAD. O botão de voltar fica sempre no canto de cima, à esquerda.")
figura(AQUI / "navegacao.png", "Mapa de navegação do protótipo", 16.5)
doc.add_heading("Telas e funcionalidades", 2)
item("logo, botões Novo jogo (ou Continuar, se houver jogo salvo), Dificuldade e Créditos, controle da música e um flipbook com o stop motion tocando.", "Tela inicial:")
item("o gerente apresenta o intensivo; na primeira vez no computador, o Quadrinho se apresenta com texto animado (efeito máquina de escrever) e a voz gravada pela Gabriela, com efeito de voz robótica, e dá a definição clássica de animação. Nas falas sem gravação, toca o som de digitação gravado por mim. O Quadrinho muda de expressão (normal, acerto, confuso e erro) conforme a resposta e só existe dentro do computador.", "Abertura:")
item("cenário em pixel art desenhado por mim, com o quadro kanban no meio da parede, o computador à direita e o elevador à esquerda; os três são clicáveis (contorno laranja e etiqueta ao passar o mouse).", "Escritório:")
item("colunas A fazer, Fazendo e Feito, 4 cartões por dia, escolhidos para que todo o conteúdo da avaliação seja ensinado nos 2 dias; o cartão escolhido vai para o computador com uma transição.", "Quadro kanban:")
item("área de trabalho com seis programas de tarefa (QuadroShop, VelociPlayer, Calculadora de Quadros 98, CelFolha, Interpola e Pedidos.exe), o Manual, o vídeo de Bastidores e a lista de tarefas em andamento. Todo programa tem o mesmo layout: área de trabalho à esquerda, ferramentas à direita, lote, meta de qualidade e o painel do Quadrinho.", "Computador:")
item("cartão Montar: um trecho do stop motion (6 fotos no dia 1, pulando quadros para o movimento ficar claro) aparece embaralhado, junto com fotos estragadas (câmera mexida, cores invertidas, espelhada ou de cabeça para baixo) que devem ficar de fora; o jogador monta a linha do tempo, clicando ou arrastando as fotos, e testa a animação a 8 quadros por segundo. Cartão Corrigir: a equipe manda uma animação; se estiver errada, o jogador conserta na linha do tempo (move quadros trocados, exclui o repetido, insere o que falta da biblioteca) e depois aprova; no dia 2 os erros são mais sutis.", "Minigame Stop Motion:")
item("uma bola atravessa a tela em 1 segundo a 6, 12 ou 24 fps. Cartão Ajustar: o cliente pede uma taxa (no dia 2, em texto técnico, como \"padrão do cinema\") e o jogador escolhe a certa. Cartão Corrigir: a entrega toca sem mostrar a taxa; se estiver fora da regra, o jogador reexporta na taxa certa e aprova.", "Minigame FPS:")
item("o jogador confere e corrige contas de imagens (1 minuto a 24 qps = 1.440), de duração (12 qps tocado a 24 fica 2 vezes mais rápido) e aprova ou reprova um jogo pela taxa mínima de tempo real (15 qps).", "Calculadora de Quadros 98:")
item("monta o quadro em camadas: cenário desenhado uma vez na base e o personagem em cada folha de celuloide; corrige entregas com cenário redesenhado ou personagem preso na base.", "CelFolha:")
item("o jogador define os quadros-chave e o caminho (reta ou curva suave) e o computador gera os quadros intermediários; cobre interpolação, translação, rotação, morphing e mudança de cor.", "Interpola:")
item("pedidos de clientes, um por vez: o jogador carimba a técnica certa (pixilation, rotoscopia, película, areia, limited animation, sistema de pintura, edição não-linear, mocap, 3D) e ordena as etapas do 3D.", "Pedidos.exe:")
item("na primeira vez de cada tarefa, abre uma janela com um exemplo resolvido passo a passo (o mesmo que fica no Manual) e depois o Quadrinho acompanha, destacando o botão da vez; nas seguintes, lembra de consultar o Manual. Ao concluir cada tarefa ele conta um Você sabia?. O uso do Manual é contado e comentado pelo gerente.", "Quadrinho (tutorial):")
item("com o quadro vazio, o jogador usa a seta Finalizar o dia, escolhe o térreo no painel do elevador, encerra o dia e vê o resumo (tarefas, acertos, consultas à IA). Na manhã do dia 2, o gerente comenta o resultado do dia anterior com uma de quatro falas, conforme o percentual.", "Fim do dia e retorno:")
item("programa do computador com tópicos clicáveis, como um livro de regras: 11 tópicos de como fazer, cada um com passo a passo, um exemplo animado e a teoria por trás da tarefa, e 7 páginas com o conteúdo da disciplina (definição, técnicas, animação convencional e stop motion, quadros por segundo e tempo real, animação assistida por computador, 2D e 3D, aplicações), em qualquer ordem.", "Manual do Estagiário:")
item("programa do computador que toca o time-lapse do cenário sendo desenhado (3 h 38 min de gravação em 87 s).", "Bastidores:")
item("painel de botões redondos com o número do andar e o nome à direita: Música e voz e Vídeo trancados (expansão do jogo completo), Animação (onde o jogador está) e Térreo, que encerra o dia. A voz do Quadrinho anuncia os setores e avisa quando um andar está trancado.", "Elevador:")
item("no fim do dia 2, 10 perguntas sorteadas de um banco de 30 (pelo menos uma de stop motion e uma de FPS), com alternativas embaralhadas, retorno imediato e sons de acerto e erro. O sistema mostra o percentual de acerto e o ranking com os 3 rivais (notas sorteadas perto de 85%, 68% e 52%).", "Avaliação final (quiz):")
item("1º ou 2º lugar: contratado; 3º: lista de espera; 4º: não foi desta vez. Nos dois últimos, o jogador pode refazer a avaliação (novo sorteio) ou recomeçar o intensivo.", "Finais:")
item("a tecla P abre um menu que pula para o dia 2 ou para a avaliação final, para caber na apresentação.", "Modo apresentação:")

shots = [("01_titulo.png", "Tela inicial"), ("03b_escritorio.png", "Escritório: quadro kanban, computador e elevador"), ("03_mesa.png", "Quadro kanban"), ("26_computador.png", "Computador com os programas"), ("05_stopmotion_certo.png", "Minigame Stop Motion"),
         ("07_carimbo.png", "Entrega corrigida e aprovada"), ("09_fps.png", "Minigame FPS"), ("10_dica_manual.png", "Quadrinho abre o manual da tarefa"), ("04_tutorial_exemplo.png", "Exemplo passo a passo na primeira vez da tarefa"), ("28_orcamento.png", "Calculadora de Quadros 98"), ("29_celuloide.png", "CelFolha: camadas de celuloide"), ("31_quadros_chave.png", "Interpola: quadros-chave"), ("32_pedidos_tecnicas.png", "Pedidos.exe"), ("27_elevador.png", "Painel do elevador"),
         ("12_manha_gerente.png", "Retorno do gerente na manhã do dia 2"), ("13_quiz_feedback.png", "Avaliação final com retorno imediato"),
         ("14_resultado.png", "Percentual de acerto e ranking"), ("20_final_contratado.png", "Final: contratado")]
for arq, leg in shots:
    figura(SHOTS / arq, leg, 14)

# ------------------------------------------------------------------ 3. mídias
doc.add_heading("3. As seis mídias do protótipo", 1)
p("Todas as mídias foram produzidas pela equipe: eu fiz as fotos do stop motion, o cenário, o vídeo e os efeitos sonoros; a Gabriela gravou as falas do Quadrinho, desenhou o Quadrinho e o gerente em pixel art e compôs a música MIDI. Os arquivos originais, sem edição, estão na pasta midias_brutas e as versões tratadas em midias_editadas e jogo/assets.")
tabela(["Mídia", "Onde aparece no jogo", "Como foi produzida", "Formato final"], [
    ["Imagem matricial", "Quadros do stop motion (minigame, flipbook, manual), cenário em pixel art (escritório, elevador, quadro de tarefas, monitor, painel do elevador) e personagens (Quadrinho e gerente)", "72 fotos com o celular parado, movendo os dados entre cada foto (3 s a 24 qps; 6 s a 12 qps). Cenário desenhado por mim em pixel art, 640 × 360, no Aseprite, com os objetos clicáveis em camadas separadas. Personagens desenhados pela Gabriela em pixel art 120 × 160 no Aseprite (de 30 min a 1 h): o Quadrinho com 4 expressões e o gerente", "Fotos: HEIC 4032 × 3024 → JPEG 960 × 540 (640 × 360 no Godot). Cenário: PNG 640 × 360 com transparência, ampliado 2× sem suavização. Personagens: PNG 120 × 160, ampliados 2× nos diálogos"],
    ["Imagem vetorial", "Logo do jogo (tela inicial)", "Desenhado por mim no Figma com a ferramenta caneta: as letras de QUADRO A QUADRO, o lápis e a claquete, cada parte uma forma vetorial com preenchimento e contorno preto", "SVG 860 × 270 (37 caminhos, 9 KB); o Godot rasteriza na importação"],
    ["Áudio digitalizado", "5 efeitos sonoros (carimbo, clique de caneta, plim no copo, bzzz e digitação) e as falas do Quadrinho: 28 gravadas, 21 usadas nesta versão (abertura, tarefas, acerto, erro, avaliação, manual, contratado, elevador e os resultados das tarefas de stop motion e FPS)", "Efeitos: gravados por mim no Audacity com o microfone do headset Redragon Zeus Pro. Falas: gravadas pela Gabriela no computador, em M4A, sem edição. Tratamento com filtros (FFmpeg)", "MP3 128 kbps, mono, 44,1 kHz"],
    ["Música (MIDI)", "Trilha de fundo em loop", "Composta pela Gabriela para o protótipo dela (AnimaLab); as notas que ela escolheu foram transcritas para código com apoio de IA (apoio na programação). 2 trilhas (melodia em caixinha de música e baixo), 120 BPM, acordes Dó, Lá menor, Fá e Sol, 8 s em loop", ".mid (Standard MIDI File, 549 bytes) lido e sintetizado pelo jogo"],
    ["Vídeo", "Programa Bastidores, no computador", "Gravação da tela enquanto desenhei o cenário em pixel art: 3 partes, 3 h 38 min, 1920 × 1080 a 60 qps, gravadas com o OBS Studio", "Juntado sem som e acelerado 150× (time-lapse de 87 s, H.264 1280 × 720 a 30 qps); no Godot, OGV (Theora)"],
    ["Animação", "Stop motion, bola do FPS, carimbos, robô, botões", "Stop motion fotografado quadro a quadro; animações por interpolação (Tween do Godot) e por quadros desenhados em código em tempo real", "Código + JPEG"],
], [3.0, 4.4, 5.6, 3.6], tam=8.5)
if (RAIZ / "midias_brutas" / "figma" / "logo_exportado.png").exists():
    figura(RAIZ / "midias_brutas" / "figma" / "logo_exportado.png", "Logo vetorial desenhado por mim no Figma (exportado em SVG; aqui em PNG para o documento)", 13)

# ------------------------------------------------------------------ 4. técnicas
doc.add_heading("4. Técnicas utilizadas", 1)
item("recorte central na proporção 16:9, redimensionamento para 960 × 540 com filtro Lanczos, correção automática de contraste (1% de corte) e máscara de nitidez; compressão JPEG com qualidade 85.", "Imagens matriciais:")
item("logo desenhado por mim no Figma com a ferramenta caneta (curvas de Bézier): as letras foram desenhadas à mão, sem fonte, e cada parte (letras, lápis, claquete) é uma forma fechada com preenchimento e contorno de 3 px; exportado em SVG, que pode ser ampliado sem perder qualidade. No jogo, o Godot converte o SVG em imagem na importação.", "Imagens vetoriais:")
item("filtro passa-alta de 80 Hz, redução de ruído por FFT (afftdn), corte do silêncio do começo (a partir do primeiro pico acima de −40 dB) e do fim (abaixo de −60 dB, para não perder a ressonância do copo), fade-out de 30 ms e normalização pelo pico para −1 dBFS. Os arquivos brutos tinham de 1,3 a 5,8 s, quase tudo silêncio; os tratados têm de 0,2 a 3,8 s, para o som sair junto com o clique. Falas: filtro passa-alta de 80 Hz, redução de ruído por FFT, efeito de voz robótica (a fase de cada frequência é zerada na transformada de Fourier, com o filtro afftfilt) e normalização de loudness para −16 LUFS (loudnorm). No jogo, a voz toca quando o texto da fala aparece; nas falas sem gravação, toca a digitação, que para quando o texto termina.", "Áudio:")
item("arquivo Standard MIDI File (formato 1) com 2 trilhas e troca de instrumento (program change); no jogo, um leitor em GDScript interpreta o arquivo (cabeçalho MThd, trilhas MTrk, tempo e notas) e um sintetizador gera ondas quadrada, triangular e dente de serra, com envelope de volume, e ruído para a percussão; o áudio é gerado em segundo plano (thread) quando o jogo abre e tocado em loop.", "Música MIDI:")
item("as 3 gravações foram juntadas com o FFmpeg sem recodificar e sem o áudio (concat com cópia do fluxo de vídeo: mesma qualidade, 9,9 GB, guardado no Drive). O time-lapse usa só os quadros-chave (um a cada 2 s), muda o tempo de cada quadro para 1/150 (setpts=PTS/150), fixa 30 qps e reduz para 1280 × 720 com filtro Lanczos; H.264 CRF 21, 87,5 s e 6,7 MB. Para o Godot, conversão para OGV (Theora), o formato que o motor reproduz. Script: ferramentas/fazer_timelapse.py.", "Vídeo:")
item("stop motion exibido quadro a quadro de 8 a 24 qps (Timer trocando a textura); interpolação com Tween do Godot no robô, nos botões, nos cartões e nos carimbos; animação por quadros desenhada em código (_draw) no minigame de FPS; tudo gerado em tempo real.", "Animação:")

# ------------------------------------------------------------------ 5. equipamentos e software
doc.add_heading("5. Equipamentos de captura", 1)
item(CFG.get("celular", "celular") + ": câmera para as fotos do stop motion.", "Celular")
item("microfone do headset Redragon Zeus Pro, ligado ao computador, para gravar os 5 efeitos sonoros no Audacity. As falas do Quadrinho foram gravadas pela Gabriela no computador dela; os arquivos M4A são os originais, sem edição.", "Microfone:")
item("o vídeo é uma gravação da tela do computador com o OBS Studio, enquanto eu desenhava o cenário no Aseprite.", "Tela:")
item("apoio improvisado (pilha de livros) para manter a câmera parada.", "Suporte:")
item("computador pessoal com Windows para desenho, tratamento e desenvolvimento.", "Computador:")
doc.add_heading("6. Software e ferramentas", 1)
tabela(["Software", "Uso"], [
    ["Godot Engine 4.7 (GDScript)", "Autoria do protótipo (telas, navegação, quiz, animações, síntese da música MIDI) e exportação do .exe"],
    ["Fontes Bungee, Atkinson Hyperlegible, Patrick Hand, Overpass, VT323, Pixelify Sans e IBM Plex Mono (Google Fonts, licença SIL OFL)", "Tipografia do jogo, uma fonte por papel: títulos, texto corrido (escolhida pela legibilidade), post-its, painel do elevador, visor, computador e números. Material de terceiros, gratuito e citado nos créditos"],
    ["Figma", "Desenho vetorial do logo"],
    ["Python 3 + Pillow", "Script de tratamento das fotos e montagem das comparações"],
    ["FFmpeg", "Tratamento do áudio e conversão do vídeo"],
    ["Aseprite", "Cenário em pixel art (640 × 360, em camadas), feito por mim, e personagens em pixel art (120 × 160), feitos pela Gabriela"],
    ["Audacity", "Gravação dos efeitos sonoros"],
    ["OBS Studio", "Gravação da tela enquanto desenhei o cenário (vídeo)"],
    ["python-docx, PptxGenJS e LibreOffice", "Geração do relatório (.docx e .pdf) e dos slides (.pptx)"],
    ["Claude (assistente de IA)", "Apoio na programação"],
], [6.0, 10.6])

# ------------------------------------------------------------------ 7. problemas
doc.add_heading("7. Problemas encontrados e soluções", 1)
tabela(["Problema", "Solução"], [
    ["O Godot não toca arquivos MIDI", "Leitor de MIDI e sintetizador próprios em GDScript, rodando em segundo plano para não travar a abertura"],
    ["O Godot não reproduz MP4", "Conversão do vídeo para OGV (Theora + Vorbis) com o FFmpeg"],
    ["Textos longos não quebravam linha em alguns painéis", "Ligar a quebra de linha do rótulo antes de definir o texto e o tamanho"],
    ["O arquivo .mid não é um recurso que o Godot importa", "Incluir *.mid no filtro de exportação para ele ir dentro do .exe"],
    ["Gravação do cenário com 3 h 38 min e 9,9 GB, grande demais para o jogo e para o GitHub", "Juntada sem recodificar (original no Drive) e time-lapse 150× a partir dos quadros-chave: 87 s e 6,7 MB"],
    ["Ruído de fundo nas gravações", "Filtro passa-alta, redução de ruído e normalização de volume"],
    ["Volume baixo e diferente entre as falas gravadas pela Gabriela", "Normalização de loudness para −16 LUFS (loudnorm), igual para todas as falas"],
    ["Parte das falas foi gravada para um roteiro anterior do jogo", "Só as falas que batem com o texto atual tocam; o jogo acha a voz pelo começo do texto e, sem voz, usa o som de digitação"],
    ["Personagens em pixel art pequenos (120 × 160) ficariam borrados ampliados", "Ampliação inteira (2×) sem suavização nos diálogos; nos painéis menores, redução com suavização"],
    ["Garantir que o quiz cubra os minigames", "Sorteio com pelo menos uma pergunta de cada minigame"],
], [7.6, 9.0])

# ------------------------------------------------------------------ 8. antes e depois
doc.add_heading("8. Material antes e depois do tratamento", 1)
figura(REL / "antes_depois_foto.jpg", "Foto do stop motion: original do celular e tratada", 16)
figura(REL / "stopmotion_quadros.jpg", "Os 72 quadros do stop motion tratados", 15)
figura(REL / "onda_antes.png", "Forma de onda da fala de abertura do Quadrinho, original", 15)
figura(REL / "onda_depois.png", "Forma de onda da fala de abertura tratada (ruído reduzido, voz robótica e volume normalizado)", 15)
if (REL / "video_antes.jpg").exists() and (REL / "video_depois.jpg").exists():
    par = doc.add_paragraph(); par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.add_run().add_picture(str(REL / "video_antes.jpg"), height=Cm(6))
    par.add_run("    ")
    par.add_run().add_picture(str(REL / "video_depois.jpg"), height=Cm(6))
    leg = doc.add_paragraph(); leg.alignment = WD_ALIGN_PARAGRAPH.CENTER
    FIG[0] += 1
    r = leg.add_run("Figura %d – Quadro do vídeo original (esquerda) e convertido (direita)" % FIG[0]); r.italic = True; r.font.size = Pt(9)
for pr in sorted((RAIZ / "midias_brutas" / "prints").glob("*")) if (RAIZ / "midias_brutas" / "prints").exists() else []:
    if pr.suffix.lower() in {".png", ".jpg", ".jpeg"}:
        figura(pr, pr.stem.replace("_", " "), 15)

doc.add_heading("Arquivos originais e tratados", 2)
if CFG.get("link_drive"):
    p("Todo o material não editado (midias_brutas) e editado (midias_editadas), o projeto, o .exe, este relatório e os slides estão no Drive: " + CFG["link_drive"])
linhas = []
for f in DET.get("fotos", []):
    linhas.append(["Foto", f["bruto"], "%s, %s KB" % (f["bruto_res"], f["bruto_kb"]), f["editado"], "%s, %s KB" % (f["editado_res"], f["editado_kb"])])
for a in DET.get("audio", []):
    linhas.append(["Áudio", a["bruto"], "%s s, %s KB" % (a["bruto_dur"], a["bruto_kb"]), a["editado"], "%s s, %s KB" % (a["editado_dur"], a["editado_kb"])])
for v in DET.get("video", []):
    linhas.append(["Vídeo", v["bruto"], "%s, %s s, %s KB" % (v["bruto_fmt"], v["bruto_dur"], v["bruto_kb"]), v["editado"], "%s, %s s, %s KB" % (v["editado_fmt"], v["editado_dur"], v["editado_kb"])])
for d in DET.get("desenhos", []):
    linhas.append(["Desenho", d["arquivo"], "%s KB" % d["kb"], d["usado_como"], "%s KB" % d["kb"]])
for m in DET.get("midi", []):
    linhas.append(["MIDI", m["arquivo"], "%s KB" % m["kb"], "trilha.mid", "%s KB" % m["kb"]])
if linhas:
    tabela(["Mídia", "Original", "Detalhes", "Tratado", "Detalhes"], linhas, [1.8, 4.2, 3.6, 3.4, 3.6], tam=8)

# ------------------------------------------------------------------ 9. código-fonte
doc.add_heading("9. Código-fonte", 1)
tabela(["Arquivo", "Conteúdo"], [
    ["jogo_godot/project.godot", "Configuração do projeto Godot (janela 1280 × 720, renderer Compatibility)"],
    ["jogo_godot/scripts/main.gd", "Telas, quadro kanban, minigames, avaliação, ranking e percentual de acerto"],
    ["jogo_godot/scripts/dados.gd", "Falas, manual, banco de 30 perguntas e regras dos dias"],
    ["jogo_godot/scripts/midi_synth.gd", "Leitor de arquivos MIDI e sintetizador"],
    ["ferramentas/copiar_midias_godot.py", "Copia as mídias tratadas para o Godot e converte o vídeo para OGV"],
    ["ferramentas/processar_midias.py", "Tratamento das mídias e comparações de antes e depois"],
], [6.0, 10.6])
p("O código completo está na pasta do projeto entregue no Drive. Os trechos principais estão no Anexo A.")
if CFG.get("link_github"):
    p("Código-fonte completo, com histórico de versões (GitHub, público): " + CFG["link_github"])
if CFG.get("link_drive"):
    p("Drive da entrega: " + CFG["link_drive"])
if CFG.get("link_itch"):
    p("Jogo para baixar (itch.io): " + CFG["link_itch"])

# ------------------------------------------------------------------ referências
doc.add_heading("Referências", 1)
for ref in [
    "FRANÇA NETO, L. R. Animação Assistida por Computador. Material da disciplina Sistemas Multimídia.",
    "FRANÇA NETO, L. R. Animação Digital. Slides da disciplina Sistemas Multimídia.",
    "Sistemas Multimídia – A Animação. Slides da disciplina.",
    "Sistemas Multimídia – Autoria e Projetos. Slides da disciplina.",
    "PAULA FILHO, W. P. Multimídia: Conceitos e Aplicações. Rio de Janeiro: LTC, 2000.",
]:
    item(ref)

# ------------------------------------------------------------------ anexos
quebra()
doc.add_heading("Anexo A – Trechos do código-fonte", 1)


def codigo(titulo, caminho, inicio=None, fim=None):
    caminho = Path(caminho)
    if not caminho.exists():
        return
    linhas = caminho.read_text(encoding="utf-8").splitlines()
    if inicio is not None:
        a = next((i for i, l in enumerate(linhas) if inicio in l), None)
        if a is None:   # marcador sumiu do código: melhor não pôr o trecho do que despejar o arquivo inteiro
            print("aviso: trecho não encontrado:", inicio)
            return
        b = next((i for i, l in enumerate(linhas) if fim and fim in l and i > a), len(linhas))
        linhas = linhas[a:b]
    doc.add_heading(titulo, 2)
    par = doc.add_paragraph()
    par.paragraph_format.line_spacing = 1.0
    par.paragraph_format.space_after = Pt(4)
    r = par.add_run("\n".join(linhas))
    r.font.name = "Consolas"; r.font.size = Pt(7)
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")


JS = RAIZ / "jogo" / "js"
GD = RAIZ / "jogo_godot" / "scripts"
codigo("Avaliação final: sorteio, perguntas e percentual (main.gd)", GD / "main.gd", "# ---------------------------------------------------------------- avaliação final (quiz)", "# ---------------------------------------------------------------- ranking e finais")
codigo("QuadroShop: montar stop motion (main.gd)", GD / "main.gd", "# ---------------------------------------------------------------- QuadroShop: montar stop motion", "# ---------------------------------------------------------------- QuadroShop: corrigir entrega de stop motion")
codigo("Leitor de MIDI e sintetizador (midi_synth.gd)", GD / "midi_synth.gd")
codigo("Tratamento das mídias (processar_midias.py)", RAIZ / "ferramentas" / "processar_midias.py")

quebra()
doc.add_heading("Anexo B – Banco de perguntas do quiz", 1)
dados = (JS / "dados.js").read_text(encoding="utf-8")
import re
perguntas = re.findall(r'p: "((?:[^"\\]|\\.)*)", certa: "((?:[^"\\]|\\.)*)"', dados)
tabela(["#", "Pergunta", "Resposta certa"], [[i + 1, q.replace('\\"', '"'), c.replace('\\"', '"')] for i, (q, c) in enumerate(perguntas)], [0.8, 9.6, 6.2], tam=8)

SAIDA.parent.mkdir(parents=True, exist_ok=True)
doc.save(SAIDA)
print("ok", SAIDA)
