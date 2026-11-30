"""Copia as mídias já tratadas de jogo/assets/ para jogo_godot/assets/.

Rode depois de processar_midias.py (que trata as mídias e grava em jogo/assets/).
O Godot não toca MP4: o vídeo é convertido para .ogv (Theora) com o FFmpeg.
Uso (na raiz do projeto):  python ferramentas/copiar_midias_godot.py
"""
import glob
import os
import shutil
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ORIGEM = RAIZ / "jogo" / "assets"
DESTINO = RAIZ / "jogo_godot" / "assets"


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


def main() -> int:
    copiados = []
    for pasta in ["img", "audio", "stopmotion", "music"]:
        (DESTINO / pasta).mkdir(parents=True, exist_ok=True)
        for arq in sorted((ORIGEM / pasta).glob("*")):
            if arq.is_file() and arq.name != "icone.svg":
                if pasta == "stopmotion":
                    # 72 quadros em 960 × 540 pesam na memória de vídeo; no jogo, 640 × 360 basta.
                    from PIL import Image
                    Image.open(arq).resize((640, 360), Image.LANCZOS).save(DESTINO / pasta / arq.name, quality=88)
                else:
                    shutil.copy2(arq, DESTINO / pasta / arq.name)
                copiados.append(f"{pasta}/{arq.name}")
    video = ORIGEM / "video" / "bastidores.mp4"
    if video.exists():
        (DESTINO / "video").mkdir(parents=True, exist_ok=True)
        saida = DESTINO / "video" / "bastidores.ogv"
        cmd = [_achar_ferramenta("ffmpeg"), "-y", "-i", str(video), "-c:v", "libtheora", "-q:v", "7", "-c:a", "libvorbis", "-q:a", "5", str(saida)]
        try:
            subprocess.run(cmd, check=True, capture_output=True)
            copiados.append("video/bastidores.ogv")
        except (OSError, subprocess.CalledProcessError) as e:
            print("Não consegui converter o vídeo para .ogv (o FFmpeg está instalado?):", e)
    print(f"{len(copiados)} arquivos em jogo_godot/assets:")
    for c in copiados:
        print("  " + c)
    print("Abra o projeto no Godot (ou rode o teste) para ele importar as mídias novas.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
