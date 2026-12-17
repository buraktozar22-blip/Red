# Yandan karakter resimlerini (assets/chars/side/<id>.png) katmanlara ayırır:
#   <id>_body.png (bacaklar çıkarılmış gövde), <id>_lb.png (arka bacak), <id>_lf.png (ön bacak) — hepsi aynı tuval boyutunda.
# Bacaklar: alttan yukarı taranır; tabana inen İKİ ayrı parçanın hâlâ ayrı olduğu en üst satır = kasık.
# Kalça (dönme) noktaları src/player/char_side_data.gd dosyasına yazılır.  Kullanım: python3 tools/split_side.py
import glob, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

OUT_GD = 'src/player/char_side_data.gd'
# Kollar (resim oranı): (arka omuz, arka yumruk, ön omuz, ön yumruk). Kol = omuz->yumruk kapsülü (omuza yakın
# ilk %25 gövdede kalır). Gövdenin üstündeki kısım gövdede de kalır (boşluk olmasın), dışarı taşan kısım silinir.
ARMS = {
    'boxer':    ((0.30, 0.40), (0.12, 0.62), (0.55, 0.40), (0.86, 0.48)),
    'butcher':  ((0.38, 0.38), (0.13, 0.57), (0.60, 0.42), (0.92, 0.55)),
    'chemist':  ((0.35, 0.38), (0.17, 0.60), (0.55, 0.40), (0.82, 0.53)),
    'courier':  ((0.50, 0.45), (0.30, 0.65), (0.65, 0.45), (0.90, 0.57)),
    'cultist':  ((0.35, 0.36), (0.09, 0.55), (0.60, 0.40), (0.86, 0.53)),
    'engineer': ((0.35, 0.40), (0.12, 0.60), (0.60, 0.42), (0.88, 0.55)),
    'farmer':   ((0.30, 0.38), (0.08, 0.58), (0.60, 0.40), (0.88, 0.53)),
    'hunter':   ((0.33, 0.42), (0.12, 0.62), (0.60, 0.45), (0.90, 0.53)),
    'medic':    ((0.35, 0.42), (0.12, 0.62), (0.60, 0.45), (0.90, 0.55)),
    'miner':    ((0.32, 0.40), (0.12, 0.62), (0.58, 0.42), (0.88, 0.50)),
    'police':   ((0.35, 0.42), (0.10, 0.60), (0.60, 0.42), (0.87, 0.52)),
    'skater':   ((0.40, 0.42), (0.15, 0.60), (0.60, 0.42), (0.85, 0.50)),
    'veteran':  ((0.35, 0.40), (0.12, 0.60), (0.60, 0.45), (0.90, 0.55)),
}


def capsule(H, W, a, b, rad, t0):
    yy, xx = np.mgrid[0:H, 0:W]
    ax, ay = a[0] * W, a[1] * H
    bx, by = b[0] * W, b[1] * H
    dx, dy = bx - ax, by - ay
    L2 = dx * dx + dy * dy
    t = ((xx - ax) * dx + (yy - ay) * dy) / L2
    tc = np.clip(t, 0, 1.12)   # yumruğun ucu da girsin
    d = np.hypot(xx - (ax + tc * dx), yy - (ay + tc * dy))
    return (d < rad) & (t > t0)


def fill_holes(img, hole, iters=60):
    # komşu ortalamasıyla yayılarak doldurur (basit inpaint)
    a = img.astype(np.float32)
    known = ~hole & (a[..., 3] > 40)
    for _ in range(iters):
        if not hole.any():
            break
        acc = np.zeros_like(a); cnt = np.zeros(a.shape[:2], np.float32)
        for sy, sx in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            sh = np.roll(np.roll(a, sy, 0), sx, 1); kn = np.roll(np.roll(known, sy, 0), sx, 1)
            acc += sh * kn[..., None]; cnt += kn
        new = hole & (cnt > 0)
        a[new] = acc[new] / cnt[new][:, None]
        known |= new; hole = hole & ~new
    return a.clip(0, 255).astype(np.uint8)
rows = []
arms = []
for f in sorted(glob.glob('assets/chars/side/*.png')):
    cid = os.path.basename(f)[:-4]
    if '_' in cid:
        continue
    im = np.asarray(Image.open(f).convert('RGBA')).copy()
    H, W = im.shape[:2]
    solid = im[..., 3] > 40
    crotch = None
    for y in range(int(H * 0.97), int(H * 0.45), -2):
        lab, n = nd.label(solid[y:])
        feet = [i for i in range(1, n + 1) if (lab[max(0, int(H * 0.95) - y):] == i).sum() > 20]
        if len(feet) >= 2:
            crotch = y
        elif crotch is not None:
            break
    if crotch is None:
        print('kasık bulunamadı:', cid); continue
    lab, n = nd.label(solid[crotch:])
    sizes = sorted(((int((lab == i).sum()), i) for i in range(1, n + 1)), reverse=True)[:2]
    comps = []
    for _, i in sizes:
        m = np.zeros((H, W), bool); m[crotch:] = lab == i
        xs = np.where(m)[1]
        comps.append((xs.mean(), m))
    comps.sort(key=lambda t: t[0])   # sol = arka bacak (karakter sağa bakar)
    band = int(H * 0.06)   # kasığın üstündeki uyluk şeridi: bacağa eklenir (gövde üstte örter)
    cx = int((comps[0][1].nonzero()[1].max() + comps[1][1].nonzero()[1].min()) / 2)
    layers = {}
    piv = []
    for k, (mx, m) in enumerate(comps):
        mm = m.copy()
        sl = solid[crotch - band:crotch].copy()
        if k == 0: sl[:, cx:] = False
        else: sl[:, :cx] = False
        mm[crotch - band:crotch] |= sl
        a = im.copy(); a[~mm] = 0
        layers['lb' if k == 0 else 'lf'] = a
        top = m[crotch:crotch + 6].nonzero()[1]
        piv.append((cx / W, (crotch - band * 2.0) / H))   # ortak kalça: kasığın üstü, iki bacağın arası
    body = im.copy()
    for k, (mx, m) in enumerate(comps):
        body[m] = 0
    if cid in ARMS:
        sb, fb, sf, ff = ARMS[cid]
        rad = H * 0.1
        for nm, sh_, fi in (('ab', sb, fb), ('af', sf, ff)):
            m = capsule(H, W, sh_, fi, rad, 0.25) & (body[..., 3] > 0)
            arm = body.copy(); arm[~m] = 0
            Image.fromarray(arm).save(f[:-4] + '_' + nm + '.png')
            rest = (body[..., 3] > 40) & ~m
            closed = nd.binary_fill_holes(nd.binary_closing(rest, iterations=int(H * 0.05)))
            inside = m & closed
            body[m & ~closed] = 0   # gövdenin dışına taşan kol kısmı silinir
            filled = fill_holes(body, inside)   # gövdenin üstündeki kısım: komşu renkle doldurulup gölgelenir
            sh = filled[inside].astype(np.float32); sh[:, :3] *= 0.62
            body = filled; body[inside] = sh.astype(np.uint8)
        arms.append((cid, sb, sf))
    Image.fromarray(body).save(f[:-4] + '_body.png')
    Image.fromarray(layers['lb']).save(f[:-4] + '_lb.png')
    Image.fromarray(layers['lf']).save(f[:-4] + '_lf.png')
    rows.append((cid, piv[0], piv[1], crotch / H))
    print(cid, 'kasık %.2f' % (crotch / H), 'kalça', ['(%.2f,%.2f)' % p for p in piv])

with open(OUT_GD, 'w') as o:
    o.write('class_name CharSideData\n## tools/split_side.py üretir (elle düzenleme). Yandan karakter bacak dönme noktaları (oran).\n\n')
    o.write('const HIP := {\n')
    for cid, b, fr, c in rows:
        o.write('\t&"%s": [Vector2(%.3f, %.3f), Vector2(%.3f, %.3f)],\n' % (cid, b[0], b[1], fr[0], fr[1]))
    o.write('}\n\n## Kol omuz noktaları: [arka omuz, ön omuz]\nconst SHOULDER := {\n')
    for cid, sb, sf in arms:
        o.write('\t&"%s": [Vector2(%.3f, %.3f), Vector2(%.3f, %.3f)],\n' % (cid, sb[0], sb[1], sf[0], sf[1]))
    o.write('}\n')
