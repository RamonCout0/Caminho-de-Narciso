"""
Trilhas ambientes do Caminho de Narciso, feitas no Chipforge.

São músicas BAIXAS de propósito: ficam por baixo dos efeitos de paranoia,
quase no limite do audível. Rode de novo para regerar os .ogg em musicas/:

    python tools/trilha_chipforge.py
    (precisa do Chipforge em ../chipforge e do ffmpeg no PATH)

Faixas:
  hospital_vazio  — Ré menor, 56 BPM. Pad oco + baixo cromático descendente
                    (luto) + caixinha de música da filha, rara e fora de lugar.
  sala_vermelha   — Hatman. Pulso grave de coração, trítono no pad, ruído.
  memoria         — Fragmento de memória: valsa quebrada da esposa (3/4).
"""
from __future__ import annotations
import subprocess, sys
from pathlib import Path

RAIZ_JOGO = Path(__file__).resolve().parents[1]
CHIPFORGE = RAIZ_JOGO.parent / "chipforge"
sys.path.insert(0, str(CHIPFORGE))

from chipforge.audio import engine                      # noqa: E402
from chipforge.audio.instrument import factory_by_name  # noqa: E402
from chipforge.core.project import Project              # noqa: E402

Q = 480
BAR = Q * 4


def _track(p, nome, preset, vol, pan=0.0, rev=0.6):
    t = p.new_track(nome, factory_by_name(preset))
    t.volume, t.pan, t.reverb_send = vol, pan, rev
    return t


def hospital_vazio() -> Project:
    p = Project("Hospital vazio", bpm=56, bit_depth=8)
    p.key_root, p.scale = 2, "natural_minor"
    p.master_reverb = {"sala": "caverna", "tamanho": 0.95, "wet": 0.8}
    pad = _track(p, "Pad", "Hollow Pad", 0.32, rev=0.8)
    baixo = _track(p, "Baixo", "NES Triangle Bass", 0.45, rev=0.4)
    caixa = _track(p, "Caixinha", "Chip Bell", 0.16, pan=0.4, rev=0.9)

    # baixo de luto: Ré, Dó#, Dó, Si♭, Lá — cinco compassos (frase ímpar)
    pb = p.new_pattern("baixo", bars=5)
    for i, n in enumerate([38, 37, 36, 34, 33]):
        pb.add(n, i * BAR, BAR - 40, 70)
    # pad: quintas vazias + a segunda menor que incomoda
    pp = p.new_pattern("pad", bars=5)
    for i, ac in enumerate([(50, 57, 63), (49, 56, 62), (48, 55, 61),
                            (46, 53, 59), (45, 52, 58)]):
        for n in ac:
            pp.add(n, i * BAR, BAR - 20, 55)
    # caixinha: três notas da cantiga, que nunca termina
    pc = p.new_pattern("caixinha", bars=5)
    for n, t in [(74, BAR + Q * 2), (77, BAR + Q * 3), (76, BAR * 2),
                 (74, BAR * 4 + Q), (73, BAR * 4 + Q * 3)]:
        pc.add(n, t, Q - 30, 60)
    for k in range(3):
        p.place(pb, baixo, k * 5)
        p.place(pp, pad, k * 5)
    p.place(pc, caixa, 5)
    return p


def sala_vermelha() -> Project:
    p = Project("Sala vermelha", bpm=64, bit_depth=8)
    p.key_root, p.scale = 4, "phrygian"
    p.master_reverb = {"sala": "caverna", "tamanho": 0.9, "wet": 0.7}
    pulso = _track(p, "Coracao", "Kick", 0.5, rev=0.3)
    pulso.instrument.is_drum = True
    grave = _track(p, "Grave", "Growl Bass", 0.3, rev=0.3)
    pad = _track(p, "Tritono", "Warm Pad", 0.22, rev=0.8)
    ruido = _track(p, "Estatica", "Hi-hat aberto", 0.08, pan=-0.5, rev=0.9)
    ruido.instrument.is_drum = True

    pk = p.new_pattern("coracao", bars=4)
    for b in range(4):                      # tum-tum ... tum-tum
        pk.add(36, b * BAR, Q // 2, 100)
        pk.add(36, b * BAR + Q // 2 + 60, Q // 2, 80)
    pg = p.new_pattern("grave", bars=4)
    for b, n in enumerate([28, 29, 28, 34]):  # Mi, Fá (frígio), Mi, Si♭ (trítono)
        pg.add(n, b * BAR, BAR - 60, 80)
    pp = p.new_pattern("pad", bars=4)
    for b, ac in enumerate([(52, 58), (53, 59), (52, 58), (46, 52)]):
        for n in ac:
            pp.add(n, b * BAR, BAR - 20, 60)
    pr = p.new_pattern("estatica", bars=4)
    for t in (Q * 3, BAR * 2 + Q, BAR * 3 + Q * 3 + Q // 2):
        pr.add(92, t, Q // 4, 50)
    for k in range(4):
        for pat, tr in ((pk, pulso), (pg, grave), (pp, pad), (pr, ruido)):
            p.place(pat, tr, k * 4)
    return p


def memoria() -> Project:
    # valsa (3 semínimas por compasso), com a última nota sempre atrasada
    p = Project("Memoria", bpm=84, bit_depth=8)
    p.key_root, p.scale = 9, "harmonic_minor"
    p.master_reverb = {"sala": "hall", "tamanho": 0.85, "wet": 0.75}
    caixa = _track(p, "Caixinha", "Chip Bell", 0.22, rev=0.85)
    baixo = _track(p, "Baixo", "NES Triangle Bass", 0.3, rev=0.4)
    W = Q * 3
    pb = p.new_pattern("valsa", bars=8)
    pm = p.new_pattern("tema", bars=8)
    harm = [(45, 52), (40, 47), (45, 52), (44, 52), (41, 48), (38, 45), (40, 44), (45, 52)]
    tema = [76, 72, 71, 69, 72, 74, 71, 69]
    for c, ((r, f), m) in enumerate(zip(harm, tema)):
        b0 = c * W
        pb.add(r, b0, Q - 20, 70)
        pb.add(f, b0 + Q, Q - 20, 45)
        pb.add(f, b0 + Q * 2, Q - 20, 45)
        pm.add(m, b0 + (60 if c % 2 else 0), Q * 2, 65)       # rubato torto
        pm.add(m - 1, b0 + Q * 2 + 90, Q - 90, 40)            # nota que escorrega
    # O Project mede em compassos de 4/4: posiciona a valsa por ticks
    for k in range(3):
        p.place(pb, baixo, k * 6)
        p.place(pm, caixa, k * 6)
    return p


def main():
    destino = RAIZ_JOGO / "musicas"
    for nome, fab in (("hospital_vazio", hospital_vazio),
                      ("sala_vermelha", sala_vermelha),
                      ("memoria", memoria)):
        proj = fab()
        audio = engine.render_project(proj)
        wav = engine.export_wav(audio, destino / f"_{nome}", proj.sample_rate, 16)
        ogg = destino / f"{nome}.ogg"
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
                        "-i", str(wav), "-af", "loudnorm=I=-26:TP=-3",
                        "-c:a", "libvorbis", "-q:a", "4", str(ogg)], check=True)
        Path(wav).unlink()
        print(f"{ogg.name}: {len(audio) / proj.sample_rate:.1f}s")


if __name__ == "__main__":
    main()
