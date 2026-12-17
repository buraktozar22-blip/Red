# Yandan karakter resimlerini (assets/chars/side/<id>.png) katmanlara ayırır:
#   <id>_body.png (bacaklar çıkarılmış gövde), <id>_lb.png (arka bacak), <id>_lf.png (ön bacak) — hepsi aynı tuval boyutunda.
# Bacaklar: alttan yukarı taranır; tabana inen İKİ ayrı parçanın hâlâ ayrı olduğu en üst satır = kasık.
# Kalça (dönme) noktaları src/player/char_side_data.gd dosyasına yazılır.  Kullanım: python3 tools/split_side.py
import glob, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

OUT_GD = 'src/player/char_side_data.gd'
rows = []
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
    o.write('}\n')
