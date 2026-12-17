# Izgara halindeki şeffaf arka planlı resmi nesnelere ayırır: python3 tools/cut_props.py kaynak.png hedef_klasör SÜTUN SATIR ad1,ad2,...
import sys
from PIL import Image
import numpy as np
src,outdir,cols,rows=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); names=sys.argv[5].split(',')
im=Image.open(src).convert('RGBA'); a=np.asarray(im).copy(); H,W=a.shape[:2]; cw,ch=W//cols,H//rows
print('transparent', (a[...,3]<10).mean())
chk=Image.new('RGBA',im.size,(190,190,190,255))
for i,n in enumerate(names):
    if not n: continue
    cx,cy=(i%cols)*cw,(i//cols)*ch
    c=a[cy:cy+ch,cx:cx+cw].copy(); m=c[...,3]>128
    ys,xs=np.where(m); y0,y1,x0,x1=max(ys.min()-6,0),ys.max()+7,max(xs.min()-6,0),xs.max()+7
    c=c[y0:y1,x0:x1]; Image.fromarray(c).save(f'{outdir}/{n}.png'); chk.alpha_composite(Image.fromarray(c),(cx+x0,cy+y0)); print(n,c.shape[:2])
chk.save(f'{outdir}/_check.png')
