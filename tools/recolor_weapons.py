# ChatGPT'nin oyuncak renkli (turkuaz/turuncu) ateşli silah resimlerini paslı metal + eskimiş ahşaba çevirir.
# Parlak alev, kıvılcım ve sıvılar korunur. Kullanım: python3 tools/recolor_weapons.py giriş.png çıkış.png
import sys
import numpy as np
from PIL import Image


def recolor(a, keep_fire=False):
    rgb = a[..., :3].astype(float) / 255
    mx = rgb.max(-1); mn = rgb.min(-1); d = mx - mn + 1e-6
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    s = d / (mx + 1e-6); v = mx
    teal = (h > 150) & (h < 215) & (s > 0.18) & (v < 0.72)
    orng = (h > 8) & (h < 45) & (s > 0.45) & ((v < 0.9) if keep_fire else True)
    out = rgb.copy()
    gm = np.stack([v * 0.78, v * 0.76, v * 0.74], -1)
    out[teal] = gm[teal]
    hh = np.clip(h, 15, 35); ss = s * 0.62; vv = v * 0.72
    c = vv * ss; x = c * (1 - abs((hh / 60) % 2 - 1)); m = vv - c
    out[orng] = np.stack([c + m, x + m, m], -1)[orng]
    grey = out.mean(-1, keepdims=True)
    out = out * 0.85 + grey * 0.15
    return np.dstack([(np.clip(out, 0, 1) * 255).astype("uint8"), a[..., 3]])


if __name__ == "__main__":
    Image.fromarray(recolor(np.asarray(Image.open(sys.argv[1]).convert("RGBA")), "flame" in sys.argv[1])).save(sys.argv[2])
