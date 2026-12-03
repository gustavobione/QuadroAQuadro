#!/usr/bin/env python3
"""Quadro a Quadro - tratamento das mídias originais.

Lê os arquivos brutos (sem edição) de midias_brutas/, gera as versões
tratadas em midias_editadas/ e jogo/assets/, monta as comparações de
"antes e depois" para o relatório e atualiza js/manifesto.js e
js/trilha_midi.js do jogo.

Uso:  python3 processar_midias.py <pasta QuadroAQuadro>
Requer: Python 3 com Pillow e o FFmpeg instalado.
"""
import base64
import json
import os
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

RAIZ = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
BRUTAS = RAIZ / "midias_brutas"
EDITADAS = RAIZ / "midias_editadas"
JOGO = RAIZ / "jogo"
ASSETS = JOGO / "assets"
RELAT = RAIZ / "relatorio_imagens"

MAX_QUADROS = 120  # o stop motion do Gustavo tem 72 quadros (3 s a 24 qps)
EXT_IMG = {".jpg", ".jpeg", ".png", ".webp", ".heic", ".heif"}
EXT_AUDIO = {".m4a", ".mp3", ".wav", ".ogg", ".opus", ".aac", ".amr", ".3gp", ".flac", ".webm", ".mp4"}
EXT_VIDEO = {".mp4", ".mov", ".mkv", ".avi", ".3gp", ".webm"}

FALAS = 6
SONS = ["sfx_carimbo", "sfx_clique", "sfx_acerto", "sfx_erro"]
# Efeitos reconhecidos pelo nome do arquivo (o Gustavo gravou só efeitos, sem falas; 30/11).
# "Typing" toca enquanto o texto do diálogo aparece, no lugar da voz do Quadrinho.
SONS_POR_NOME = [("sfx_carimbo", ["carimbo"]), ("sfx_clique", ["clique", "caneta"]),
                 ("sfx_acerto", ["plin", "acerto", "copo", "palma"]), ("sfx_erro", ["bzzz", "erro"]),
                 ("sfx_digitando", ["typing", "digit"])]
# Efeito de voz robótica (fase das frequências zerada), filtro de ruído e volume padronizado.
FILTRO_LIMPEZA = "highpass=f=80,afftdn=nf=-25"
# Efeitos curtos: corta o silêncio do começo (pico acima de -40 dB, deixa 20 ms) e do fim
# (mais suave, -60 dB, para não perder a ressonância do copo), fade-out de 30 ms e normaliza pelo pico.
_CORTE_INICIO = "silenceremove=start_periods=1:start_threshold=-40dB:start_silence=0.02:detection=peak"
_CORTE_FIM = "silenceremove=start_periods=1:start_threshold=-60dB:start_silence=0.05:detection=peak"
FILTRO_CORTE = ",".join([_CORTE_INICIO, "areverse", _CORTE_FIM, "afade=t=in:d=0.03", "areverse"])
PICO_DB = -1.0
FILTRO_ROBO = "afftfilt=real='hypot(re,im)*sin(0)':imag='hypot(re,im)*cos(0)':win_size=512:overlap=0.75"
FILTRO_VOLUME = "loudnorm=I=-16:TP=-1.5:LRA=11"

info = {"fotos": [], "audio": [], "video": [], "desenhos": [], "midi": []}


def _achar_ferramenta(nome):
    """Acha ffmpeg/ffprobe no PATH ou na pasta onde o winget instala (Gyan.FFmpeg)."""
    import glob
    import shutil
    achado = shutil.which(nome)
    if achado:
        return achado
    base = os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\WinGet\Packages")
    candidatos = sorted(glob.glob(os.path.join(base, "Gyan.FFmpeg*", "*", "bin", nome + ".exe")))
    return candidatos[-1] if candidatos else nome


def rodar(cmd):
    cmd = [_achar_ferramenta(cmd[0])] + list(cmd[1:]) if cmd[0] in ("ffmpeg", "ffprobe") else cmd
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def kb(p):
    return round(Path(p).stat().st_size / 1024, 1)


def sondar(p):
    """Duração e dimensões de áudio/vídeo com ffprobe."""
    out = subprocess.run([_achar_ferramenta("ffprobe"), "-v", "error", "-show_entries",
                          "format=duration:stream=codec_name,width,height,sample_rate,channels",
                          "-of", "json", str(p)], capture_output=True, text=True).stdout
    try:
        return json.loads(out)
    except json.JSONDecodeError:
        return {}


def arquivos(pasta, exts):
    if not pasta.exists():
        return []
    lista = [p for p in pasta.rglob("*") if p.is_file() and p.suffix.lower() in exts]
    # Se todos os nomes começam com número (01_..., 02_...), vale a ordem do nome;
    # senão, a ordem em que foram gravados (data de modificação).
    if lista and all(p.name[:1].isdigit() for p in lista):
        return sorted(lista, key=lambda p: p.name)
    return sorted(lista, key=lambda p: (p.stat().st_mtime, p.name))


def fonte(tam):
    for nome in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "DejaVuSans-Bold.ttf"]:
        try:
            return ImageFont.truetype(nome, tam)
        except OSError:
            pass
    return ImageFont.load_default()


def antes_depois(img_antes, img_depois, destino, legenda_antes="ANTES", legenda_depois="DEPOIS"):
    """Monta uma imagem lado a lado para o relatório."""
    h = 360
    a = img_antes.copy(); a.thumbnail((640, h))
    d = img_depois.copy(); d.thumbnail((640, h))
    tela = Image.new("RGB", (a.width + d.width + 30, h + 60), "white")
    tela.paste(a, (10, 50)); tela.paste(d, (a.width + 20, 50))
    g = ImageDraw.Draw(tela)
    g.text((10, 12), legenda_antes, fill="black", font=fonte(26))
    g.text((a.width + 20, 12), legenda_depois, fill="black", font=fonte(26))
    tela.save(destino, quality=90)


# ------------------------------------------------------------------ fotos (imagens matriciais)

def abrir_imagem(p):
    # HEIC (iPhone) é lido pelo pillow-heif direto no Pillow, sem gerar arquivo convertido
    # (o "convert" do Windows não é o ImageMagick: não usar).
    if p.suffix.lower() in {".heic", ".heif"}:
        import pillow_heif
        pillow_heif.register_heif_opener()
    return ImageOps.exif_transpose(Image.open(p)).convert("RGB")


def tratar_fotos():
    fotos = arquivos(BRUTAS / "fotos", EXT_IMG)[:MAX_QUADROS]
    if not fotos:
        print("fotos: nenhuma encontrada")
        return []
    saida = []
    (EDITADAS / "fotos").mkdir(parents=True, exist_ok=True)
    (ASSETS / "stopmotion").mkdir(parents=True, exist_ok=True)
    for i, p in enumerate(fotos, 1):
        img = abrir_imagem(p)
        orig = img.copy()
        # Recorte central em 16:9, redimensionamento, correção automática de contraste e nitidez.
        img = ImageOps.fit(img, (960, 540), method=Image.LANCZOS, centering=(0.5, 0.5))
        img = ImageOps.autocontrast(img, cutoff=1)
        img = img.filter(ImageFilter.UnsharpMask(radius=1.2, percent=60, threshold=2))
        nome = "quadro_%02d.jpg" % i
        img.save(ASSETS / "stopmotion" / nome, quality=85, optimize=True)
        img.save(EDITADAS / "fotos" / nome, quality=85, optimize=True)
        info["fotos"].append({"bruto": p.name, "bruto_res": "%dx%d" % orig.size, "bruto_kb": kb(p),
                              "editado": nome, "editado_res": "960x540", "editado_kb": kb(ASSETS / "stopmotion" / nome)})
        if i == 1:
            antes_depois(orig, img, RELAT / "antes_depois_foto.jpg")
        saida.append("assets/stopmotion/" + nome)
    # Folha de contato com todos os quadros (para o relatório e os slides).
    miniaturas = [Image.open(ASSETS / "stopmotion" / Path(s).name) for s in saida]
    cols = 4 if len(miniaturas) <= 12 else 8
    linhas = (len(miniaturas) + cols - 1) // cols
    folha = Image.new("RGB", (cols * 330 + 10, linhas * 196 + 10), "white")
    for k, m in enumerate(miniaturas):
        t = m.copy(); t.thumbnail((320, 180))
        folha.paste(t, (10 + (k % cols) * 330, 10 + (k // cols) * 196))
        ImageDraw.Draw(folha).text((16 + (k % cols) * 330, 14 + (k // cols) * 196), str(k + 1), fill="yellow", font=fonte(22))
    folha.save(RELAT / "stopmotion_quadros.jpg", quality=88)
    print("fotos:", len(saida))
    animacao_completa(len(saida))
    return saida


def animacao_completa(n):
    """Junta todos os quadros num vídeo (24 e 12 qps) para a entrega e para a apresentação."""
    if n < 2:
        return
    for fps in (24, 12):
        destino = EDITADAS / ("stopmotion_completo_%dfps.mp4" % fps)
        try:
            rodar(["ffmpeg", "-y", "-framerate", str(fps), "-i", str(ASSETS / "stopmotion" / "quadro_%02d.jpg"),
                   "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", str(destino)])
            print("animação completa:", destino.name, "(%d quadros a %d qps = %.1f s)" % (n, fps, n / fps))
        except Exception as e:
            print("não consegui gerar", destino.name, e)


def quadros_html(lista):
    """O HTML (plano B) foi feito para 12 quadros: usa 12 espalhados pela animação."""
    if len(lista) <= 12:
        return lista
    # Pula o começo e o fim (cena quase vazia) para os 12 quadros ficarem diferentes entre si.
    ini, fim = (2, min(len(lista), 62) - 1) if len(lista) >= 48 else (0, len(lista) - 1)
    return [lista[ini + round(k * (fim - ini) / 11)] for k in range(12)]


# ------------------------------------------------------------------ áudio digitalizado

def forma_de_onda(p, destino, cor):
    rodar(["ffmpeg", "-y", "-i", str(p), "-filter_complex",
           "aformat=channel_layouts=mono,showwavespic=s=900x160:colors=%s" % cor, "-frames:v", "1", str(destino)])


def pico_db(p, filtros):
    """Volume máximo (dB) do áudio depois dos filtros, medido pelo volumedetect do FFmpeg."""
    out = subprocess.run([_achar_ferramenta("ffmpeg"), "-hide_banner", "-i", str(p), "-af",
                          filtros + ",volumedetect", "-f", "null", "-"], capture_output=True, text=True).stderr
    for linha in out.splitlines():
        if "max_volume:" in linha:
            return float(linha.split("max_volume:")[1].split("dB")[0])
    return PICO_DB


def nomear_audios(brutos):
    """Arquivos com o nome do efeito (Carimbo, Typing...) viram o som certo; os com "fala" viram
    fala_01..06; o resto segue a ordem antiga (6 falas e depois os 4 sons)."""
    pares, usados, falas, resto = [], set(), 0, []
    for p in brutos:
        baixo = p.name.lower()
        # Falas da Gabriela (02/12): o nome do arquivo já é o nome usado no jogo (fala_abertura.m4a).
        # Voz do gerente (Gustavo, 03/12): gerente_chegada.m4a etc.; sem efeito de robô.
        if baixo.startswith("gerente_"):
            pares.append((p, p.stem.lower()))
            continue
        if baixo.startswith("fala_") and not p.stem[5:].isdigit():
            pares.append((p, p.stem.lower()))
            continue
        nome = next((n for n, chaves in SONS_POR_NOME if n not in usados and any(c in baixo for c in chaves)), None)
        if nome is None and "fala" in baixo and falas < FALAS:
            falas += 1
            nome = "fala_%02d" % falas
        if nome is None:
            resto.append(p)
            continue
        usados.add(nome)
        pares.append((p, nome))
    livres = [n for n in ["fala_%02d" % k for k in range(1, FALAS + 1)] + SONS if n not in usados]
    return pares + list(zip(resto, livres))


def tratar_audio():
    brutos = arquivos(BRUTAS / "audio", EXT_AUDIO)
    if not brutos:
        print("áudio: nenhum encontrado")
        return {}
    (EDITADAS / "audio").mkdir(parents=True, exist_ok=True)
    (ASSETS / "audio").mkdir(parents=True, exist_ok=True)
    mapa = {}
    pares = nomear_audios(brutos)
    exemplo = next((n for _, n in pares if n in ("fala_abertura", "fala_01")), None) or next((n for _, n in pares if n == "sfx_carimbo"), pares[0][1])
    for p, nome in pares:
        filtros = [FILTRO_LIMPEZA]
        if nome.startswith("fala"):
            filtros.append(FILTRO_ROBO)
            filtros.append(FILTRO_VOLUME)
        elif nome.startswith("gerente_"):
            filtros.append(FILTRO_VOLUME)
        else:
            filtros.append(FILTRO_CORTE)
            filtros.append("volume=%.1fdB" % (PICO_DB - pico_db(p, ",".join(filtros))))
        destino = ASSETS / "audio" / (nome + ".mp3")
        rodar(["ffmpeg", "-y", "-i", str(p), "-af", ",".join(filtros), "-ac", "1", "-ar", "44100",
               "-c:a", "libmp3lame", "-b:a", "128k", str(destino)])
        rodar(["ffmpeg", "-y", "-i", str(destino), "-c", "copy", str(EDITADAS / "audio" / (nome + ".mp3"))])
        sb, se = sondar(p), sondar(destino)
        info["audio"].append({"bruto": p.name, "bruto_kb": kb(p),
                              "bruto_dur": round(float(sb.get("format", {}).get("duration", 0)), 2),
                              "editado": nome + ".mp3", "editado_kb": kb(destino),
                              "editado_dur": round(float(se.get("format", {}).get("duration", 0)), 2),
                              "robo": nome.startswith("fala")})
        if nome == exemplo:
            forma_de_onda(p, RELAT / "onda_antes.png", "0x888888")
            forma_de_onda(destino, RELAT / "onda_depois.png", "0xff8a3d")
        mapa[nome] = "assets/audio/" + nome + ".mp3"
    print("áudio:", len(mapa))
    return mapa


# ------------------------------------------------------------------ música MIDI

def tratar_midi():
    mids = arquivos(BRUTAS, {".mid", ".midi"})
    if not mids:
        print("midi: nenhum encontrado")
        return None
    p = mids[-1]
    (ASSETS / "music").mkdir(parents=True, exist_ok=True)
    destino = ASSETS / "music" / "trilha.mid"
    destino.write_bytes(p.read_bytes())
    (EDITADAS / "musica").mkdir(parents=True, exist_ok=True)
    (EDITADAS / "musica" / "trilha.mid").write_bytes(p.read_bytes())
    b64 = base64.b64encode(destino.read_bytes()).decode()
    (JOGO / "js" / "trilha_midi.js").write_text(
        "// Trilha MIDI em base64 (o navegador não lê arquivos locais com fetch).\n"
        "window.TRILHA_MIDI = \"%s\";\n" % b64, encoding="utf-8")
    info["midi"].append({"arquivo": p.name, "kb": kb(p)})
    print("midi:", p.name)
    return "assets/music/trilha.mid"


# ------------------------------------------------------------------ vídeo

def tratar_video():
    # O vídeo do cenário (horas de gravação) é feito pelo ferramentas/fazer_timelapse.py:
    # se o registro dele existe, vale o time-lapse e este passo não mexe no vídeo.
    registro = EDITADAS / "video" / "cenario_timelapse.json"
    if registro.exists() and (ASSETS / "video" / "bastidores.mp4").exists():
        info["video"].append(json.loads(registro.read_text(encoding="utf-8")))
        print("vídeo: time-lapse do cenário (fazer_timelapse.py)")
        return "assets/video/bastidores.mp4"
    videos = arquivos(BRUTAS / "video", EXT_VIDEO)
    if not videos:
        print("vídeo: nenhum encontrado")
        return None
    p = videos[0]
    (ASSETS / "video").mkdir(parents=True, exist_ok=True)
    (EDITADAS / "video").mkdir(parents=True, exist_ok=True)
    destino = ASSETS / "video" / "bastidores.mp4"
    # H.264 + AAC (toca em qualquer navegador), no máximo 720p e 90 segundos, áudio normalizado.
    rodar(["ffmpeg", "-y", "-i", str(p), "-t", "90",
           "-vf", "scale='if(gt(iw,ih),min(1280,iw),-2)':'if(gt(iw,ih),-2,min(720,ih))',fps=30",
           "-c:v", "libx264", "-crf", "26", "-preset", "medium", "-pix_fmt", "yuv420p",
           "-af", FILTRO_VOLUME, "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", str(destino)])
    rodar(["ffmpeg", "-y", "-i", str(destino), "-c", "copy", str(EDITADAS / "video" / "bastidores.mp4")])
    for nome, arq in [("video_antes.jpg", p), ("video_depois.jpg", destino)]:
        rodar(["ffmpeg", "-y", "-ss", "1", "-i", str(arq), "-frames:v", "1", "-q:v", "3", str(RELAT / nome)])
    sb, se = sondar(p), sondar(destino)

    def resumo(s):
        v = next((x for x in s.get("streams", []) if x.get("width")), {})
        return "%sx%s %s" % (v.get("width"), v.get("height"), v.get("codec_name"))
    info["video"].append({"bruto": p.name, "bruto_kb": kb(p), "bruto_fmt": resumo(sb),
                          "bruto_dur": round(float(sb.get("format", {}).get("duration", 0)), 1),
                          "editado": "bastidores.mp4", "editado_kb": kb(destino), "editado_fmt": resumo(se),
                          "editado_dur": round(float(se.get("format", {}).get("duration", 0)), 1)})
    print("vídeo:", p.name)
    return "assets/video/bastidores.mp4"


# ------------------------------------------------------------------ desenhos (imagens vetoriais)

def tratar_desenhos():
    pasta = BRUTAS / "figma"
    img = {}
    if not pasta.exists():
        return img
    todos = [p for p in pasta.rglob("*") if p.is_file()]
    (ASSETS / "img").mkdir(parents=True, exist_ok=True)
    (EDITADAS / "desenhos").mkdir(parents=True, exist_ok=True)
    for chave, palavras in [("robo", ["robo", "robô", "robot", "quadrinho"]), ("logo", ["logo", "titulo", "título"])]:
        candidatos = [p for p in todos if any(w in p.name.lower() for w in palavras)]
        svg = [p for p in candidatos if p.suffix.lower() == ".svg"]
        png = [p for p in candidatos if p.suffix.lower() == ".png"]
        escolhido = (svg or png or [None])[0]
        if escolhido is None:
            continue
        destino = ASSETS / "img" / (chave + escolhido.suffix.lower())
        destino.write_bytes(escolhido.read_bytes())
        (EDITADAS / "desenhos" / destino.name).write_bytes(escolhido.read_bytes())
        img[chave] = "assets/img/" + destino.name
        info["desenhos"].append({"arquivo": escolhido.name, "kb": kb(escolhido), "usado_como": destino.name})
    print("desenhos:", img)
    return img


def tratar_personagens():
    """Pixel art dos personagens (Gabriela, Aseprite/02-12): robo_<expressão>.png e gerente.png.
    São imagens matriciais pequenas (120 × 160); o jogo amplia sem suavizar. Só copia."""
    pasta = BRUTAS / "personagens"
    if not pasta.exists():
        return {}
    (ASSETS / "img").mkdir(parents=True, exist_ok=True)
    (EDITADAS / "personagens").mkdir(parents=True, exist_ok=True)
    img = {}
    for p in sorted(pasta.glob("*.png")):
        nome = p.stem.lower().replace(" ", "_")
        (ASSETS / "img" / (nome + ".png")).write_bytes(p.read_bytes())
        (EDITADAS / "personagens" / (nome + ".png")).write_bytes(p.read_bytes())
        with Image.open(p) as im:
            info["desenhos"].append({"arquivo": p.name, "kb": kb(p), "usado_como": nome + ".png",
                                     "res": "%dx%d" % im.size, "tipo": "pixel art (matricial)"})
        img[nome] = "assets/img/" + nome + ".png"
    print("personagens:", list(img))
    return img


def main():
    RELAT.mkdir(parents=True, exist_ok=True)
    manifesto = {"quadros": [], "img": {}, "audio": {}, "video": None}
    antigo = JOGO / "js" / "manifesto.js"
    manifesto["quadros"] = quadros_html(tratar_fotos())
    manifesto["audio"] = tratar_audio()
    manifesto["video"] = tratar_video()
    manifesto["img"] = tratar_desenhos()
    manifesto["img"].update(tratar_personagens())
    tratar_midi()
    antigo.write_text("// Gerado automaticamente por processar_midias.py (mídias disponíveis).\n"
                      "window.MANIFESTO = %s;\n" % json.dumps(manifesto, ensure_ascii=False, indent=2), encoding="utf-8")
    (RELAT / "detalhes_midias.json").write_text(json.dumps(info, ensure_ascii=False, indent=2), encoding="utf-8")
    print("pronto")


if __name__ == "__main__":
    main()
