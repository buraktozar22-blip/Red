# assets/weapons/art/*.png (ChatGPT silah resimleri) için tutma noktası tahmini -> src/weapons/weapon_art_grips.gd
# Yakın dövüş: sapın sol ucuna yakın; tabancalı silahlar: alttaki kabzanın üst kısmı. Elle düzeltme: MANUAL.
import glob, os, sys
import numpy as np
from PIL import Image, ImageDraw

GUN = {"pistol", "revolver", "nailgun", "shotgun", "smg", "sniper", "rocket", "crossbow", "flamethrower", "assault_rifle",
       "grenade_launcher", "syringe_gun", "taser", "acid_sprayer", "hunting_rifle", "drill"}
MANUAL = {  # (x, y) oran
    "bow": (0.72, 0.5), "slingshot": (0.2, 0.75), "whip": (0.08, 0.2), "brass_knuckles": (0.3, 0.55),
    "dynamite": (0.3, 0.5), "molotov": (0.35, 0.75), "skateboard": (0.2, 0.4), "dart": (0.12, 0.3), "chainsaw": (0.15, 0.3),
    "acid_sprayer": (0.3, 0.72), "crossbow": (0.33, 0.62), "flamethrower": (0.5, 0.72), "sniper": (0.3, 0.6),
    "hunting_rifle": (0.3, 0.55), "shotgun": (0.33, 0.55), "drill": (0.2, 0.62), "grenade_launcher": (0.12, 0.72),
}


def grip(name, a):
    if name in MANUAL:
        return MANUAL[name]
    al = a[..., 3] > 128
    h, w = al.shape
    if name in GUN:
        band = al[int(h * 0.78):, : int(w * 0.75)]
        cols = np.where(band.any(0))[0]
        if len(cols):
            # en soldaki küme (kabza; şarjörden önce)
            start = cols[0]; end = start
            for c in cols[1:]:
                if c - end > 6:
                    break
                end = c
            gx = (start + end) / 2 / w
            colx = int((start + end) / 2)
            rows = np.where(al[:, colx])[0]
            gy = (rows.min() + (rows.max() - rows.min()) * 0.45) / h if len(rows) else 0.5
            return (round(gx, 3), round(gy, 3))
    x = int(w * 0.1)
    rows = np.where(al[:, x])[0]
    gy = rows.mean() / h if len(rows) else 0.5
    return (0.1, round(gy, 3))


root = sys.argv[1] if len(sys.argv) > 1 else "."
out = {}
for p in sorted(glob.glob(f"{root}/assets/weapons/art/*.png")):
    n = os.path.basename(p)[:-4]
    if n.startswith("_"):
        continue
    out[n] = grip(n, np.asarray(Image.open(p).convert("RGBA")))
with open(f"{root}/src/weapons/weapon_art_grips.gd", "w") as f:
    f.write("# OTOMATİK ÜRETİLDİ: tools/weapon_grips.py — elle düzenleme\nclass_name WeaponArtGrips\nextends RefCounted\n\n")
    f.write("## assets/weapons/art/<aile>.png içinde elin tuttuğu nokta (genişlik/yükseklik oranı)\nconst GRIP := {\n")
    for n, (x, y) in out.items():
        f.write(f'\t"{n}": Vector2({x}, {y}),\n')
    f.write("}\n")
if len(sys.argv) > 2:   # kontrol sayfası
    sheet = Image.new("RGBA", (8 * 200, 5 * 130), (70, 72, 76, 255))
    for i, (n, (x, y)) in enumerate(out.items()):
        im = Image.open(f"{root}/assets/weapons/art/{n}.png").convert("RGBA"); im.thumbnail((180, 110))
        ox, oy = (i % 8) * 200 + 10, (i // 8) * 130 + 10
        sheet.alpha_composite(im, (ox, oy))
        d = ImageDraw.Draw(sheet); cx, cy = ox + x * im.width, oy + y * im.height
        d.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], outline=(0, 255, 0, 255), width=2)
    sheet.save(sys.argv[2])
