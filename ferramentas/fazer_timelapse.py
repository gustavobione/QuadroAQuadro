"""Vídeo do cenário: junta as gravações, tira o som e acelera (time-lapse) para o jogo.

Uso (na raiz do projeto):
  python ferramentas/fazer_timelapse.py "C:\\pasta\\com\\as\\gravacoes" [--fator 150] [--pular-juntar]

1. Junta as gravações da pasta (em ordem de nome) num vídeo só, SEM som e sem recodificar
   (mesma qualidade). Fica ao lado da pasta: <pasta>/../cenario_pixel_art_completo_sem_som.mp4.
   Esse arquivo é grande (GB): vai só para o Drive, não para o GitHub.
2. Faz o time-lapse: lê só os quadros-chave, acelera pelo fator (150× = 3 h 38 min → 87 s),
   30 quadros por segundo, 1280 × 720, H.264 sem som → midias_editadas/video/cenario_timelapse_<fator>x.mp4
   e jogo/assets/video/bastidores.mp4 (depois: python ferramentas/copiar_midias_godot.py).
3. Gera relatorio_imagens/video_antes.jpg e video_depois.jpg e o registro
   midias_editadas/video/cenario_timelapse.json (lido pelo processar_midias.py para o relatório).
"""
import argparse
import json
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from copiar_midias_godot import _achar_ferramenta  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
FFMPEG = _achar_ferramenta("ffmpeg")
FFPROBE = _achar_ferramenta("ffprobe")


def sonda(p):
    r = subprocess.run([FFPROBE, "-v", "error", "-print_format", "json", "-show_format", "-show_streams", str(p)],
                       capture_output=True, text=True, check=True)
    return json.loads(r.stdout)


def resumo(d):
    v = next((s for s in d["streams"] if s["codec_type"] == "video"), {})
    fps = v.get("r_frame_rate", "0/1").split("/")
    fps = round(int(fps[0]) / max(1, int(fps[1])))
    audio = any(s["codec_type"] == "audio" for s in d["streams"])
    return "%s %dx%d %d qps%s" % (v.get("codec_name", "?").upper(), v.get("width", 0), v.get("height", 0), fps, " + áudio" if audio else ", sem som")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pasta")
    ap.add_argument("--fator", type=int, default=150)
    ap.add_argument("--pular-juntar", action="store_true", help="usa o vídeo juntado que já existe")
    a = ap.parse_args()
    pasta = Path(a.pasta)
    partes = sorted(p for p in pasta.iterdir() if p.suffix.lower() in {".mp4", ".mov", ".mkv"})
    completo = pasta.parent / "cenario_pixel_art_completo_sem_som.mp4"
    if not a.pular_juntar or not completo.exists():
        lista = RAIZ / "midias_editadas" / "video" / "_lista_partes.txt"
        lista.parent.mkdir(parents=True, exist_ok=True)
        lista.write_text("".join("file '%s'\n" % p.as_posix() for p in partes), encoding="utf-8")
        subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(lista),
                        "-map", "0:v:0", "-c", "copy", "-an", "-movflags", "+faststart", str(completo)], check=True)
        lista.unlink()
    saida = RAIZ / "midias_editadas" / "video" / ("cenario_timelapse_%dx.mp4" % a.fator)
    if not saida.exists() or not a.pular_juntar:
        subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y", "-skip_frame", "nokey", "-i", str(completo),
                        "-vf", "setpts=PTS/%d,fps=30,scale=1280:720:flags=lanczos" % a.fator, "-an",
                        "-c:v", "libx264", "-preset", "slow", "-crf", "21", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
                        str(saida)], check=True)
    jogo = RAIZ / "jogo" / "assets" / "video" / "bastidores.mp4"
    jogo.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(saida, jogo)

    # antes e depois para o relatório (um quadro do meio da gravação e o mesmo momento no time-lapse)
    rel = RAIZ / "relatorio_imagens"
    rel.mkdir(exist_ok=True)
    dc, ds = sonda(completo), sonda(saida)
    meio = float(dc["format"]["duration"]) * 0.75
    subprocess.run([FFMPEG, "-v", "error", "-y", "-ss", str(meio), "-i", str(completo), "-frames:v", "1", "-vf", "scale=960:-1",
                    str(rel / "video_antes.jpg")], check=True)
    subprocess.run([FFMPEG, "-v", "error", "-y", "-ss", str(meio / a.fator), "-i", str(saida), "-frames:v", "1", "-vf", "scale=960:-1",
                    str(rel / "video_depois.jpg")], check=True)

    registro = {
        "bruto": "%d gravações da tela (%s)" % (len(partes), ", ".join(p.name for p in partes)),
        "bruto_kb": sum(p.stat().st_size for p in partes) // 1024,
        "bruto_fmt": resumo(sonda(partes[0])) if partes else "",
        "bruto_dur": round(float(dc["format"]["duration"]), 1),
        "editado": saida.name + " (no jogo: bastidores.ogv)",
        "editado_kb": saida.stat().st_size // 1024,
        "editado_fmt": resumo(ds) + ", %d× mais rápido" % a.fator,
        "editado_dur": round(float(ds["format"]["duration"]), 1),
    }
    (saida.parent / "cenario_timelapse.json").write_text(json.dumps(registro, ensure_ascii=False, indent=2), encoding="utf-8")
    print("vídeo completo:", completo, "(%.0f s)" % registro["bruto_dur"])
    print("time-lapse:", saida, "(%.1f s)" % registro["editado_dur"])
    print("agora rode: python ferramentas/copiar_midias_godot.py")


if __name__ == "__main__":
    main()
