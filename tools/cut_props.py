# Izgara halindeki şeffaf arka planlı resmi nesnelere ayırır:
#   python3 tools/cut_props.py kaynak.png hedef_klasör SÜTUN SATIR ad1,ad2,... [uzun_kenar]
# Bağlı parçalar tüm resimde bulunur, ağırlık merkezinin düştüğü hücreye atanır (komşu kırıntısı girmez).
import sys
from PIL import Image
import numpy as np
from scipy import ndimage as nd
src, outdir, cols, rows = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
names = sys.argv[5].split(',')
maxs = int(sys.argv[6]) if len(sys.argv) > 6 else 384
im = Image.open(src).convert('RGBA'); a = np.asarray(im).copy(); H, W = a.shape[:2]
solid = a[..., 3] > 60
lab, n = nd.label(nd.binary_dilation(solid, iterations=4))
cells = {}
for i, sl in enumerate(nd.find_objects(lab), 1):
    m = lab == i
    size = int((m & solid).sum())
    if size < 30: continue
    cy, cx = nd.center_of_mass(m & solid)
    k = min(int(cy / (H / rows)), rows - 1) * cols + min(int(cx / (W / cols)), cols - 1)
    cells.setdefault(k, []).append((size, m))
for k, nm in enumerate(names):
    if not nm or k not in cells: continue
    parts = sorted(cells[k], key=lambda t: -t[0])
    big = parts[0][0]
    mask = np.zeros((H, W), bool)
    for s, m in parts:
        if s >= big * 0.01: mask |= m
    ys, xs = np.where(mask)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    c = a[y0:y1, x0:x1].copy(); c[..., 3] = np.where(mask[y0:y1, x0:x1], c[..., 3], 0)
    out = Image.fromarray(c); s = maxs / max(out.size)
    if s < 1: out = out.resize((round(out.width * s), round(out.height * s)), Image.LANCZOS)
    out.save(f'{outdir}/{nm}.png', optimize=True); print(nm, out.size)
