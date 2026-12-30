import sys, os
from PIL import Image, ImageChops
d=sys.argv[1]; same=0; rows=[]
for f in sorted(os.listdir(d+'/a')):
    a=Image.open(f'{d}/a/{f}').convert('RGB'); b=Image.open(f'{d}/b/{f}').convert('RGB')
    if a.size!=b.size: rows.append((f,'size',a.size,b.size)); continue
    x=ImageChops.difference(a,b); box=x.getbbox()
    if not box: same+=1; continue
    m=max(c[1] for c in x.getextrema()); g=x.convert('L').point(lambda v:255 if v else 0); n=g.histogram()[255]
    rows.append((f,'px',n,'most',m,'box',box))
print(same,'the same;',len(rows),'differ')
for r in rows[:60]: print(*r)
