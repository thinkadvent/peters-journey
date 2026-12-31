"""Build illustrated map tiles from Mapzen terrain heights. See design/地图系统.md."""
from pathlib import Path
import numpy as np
from PIL import Image
import urllib.request
root=Path(__file__).resolve().parents[1]
cache=root/'tools/geo'
cache.mkdir(exist_ok=True)
def heights(x,y):
    p=cache/f'{x}_{y}.png'
    if not p.exists():urllib.request.urlretrieve(f'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/9/{x}/{y}.png',p)
    return np.asarray(Image.open(p),dtype=float)[:,:,:3]@[256,1,1/256]-32768
z=np.block([[heights(x,y) for x in range(304,308)] for y in range(205,210)])
y,x=np.indices(z.shape)
lon=(x/256+304)*360/512-180
lat=np.degrees(np.arctan(np.sinh(np.pi*(1-2*(y/256+205)/512))))
sea=((lon<35.3)&(z<=0))|((lon>35.48)&(lon<35.7)&(lat>32.68)&(lat<32.91)&(z<-207))|((lat<31.78)&(z<-395))
def smooth(v,n):
    for _ in range(n):
        v=(v*4+np.roll(v,1,0)+np.roll(v,-1,0)+np.roll(v,1,1)+np.roll(v,-1,1))/8
    return v
rng=np.random.default_rng(568)
h=smooth(z,12)
r=smooth(rng.standard_normal(z.shape),8)
a=h+r*120
dry=(lon>35.7)|(lat<31.95)
pal=['e5ac60','f4d183','f5db94','d7c967','b6c766','8eb95b','78a34d','b6894f','f1c384','fff0cd']
def colors(p): return np.array([list(bytes.fromhex(i)) for i in p],float)
idx=np.digitize(a,[-210,-50,80,180,300,480,680,980,1480])
c=colors(pal)[idx]
c[dry]=colors(['d3884b','f5bb72','f3ce88','f6d38d','eac378','dc9e55','dda760','dc995c','efbc85','fff0cd'])[idx[dry]]
dv,du=np.gradient(h)
c*=np.clip(1+np.round((du+dv)/10)*0.075,0.65,1.21)[:,:,None]
shore=smooth(sea.astype(float),72)
c[(shore>.025)&(~sea)]=[255,220,143]
c[(shore>.30)&(~sea)]=[255,237,178]
wave=3*np.sin(y/17+x/27)+smooth(rng.standard_normal(z.shape),3)*5
water=colors(['196f94','148a9e','17a2a6','30bfba','78d8be','dbfadc'])[np.digitize(z+wave,[-850,-220,-48,-12,0])]
water[(shore<.98)]=[53,192,180]
water[(shore<.8)]=[119,220,194]
water[(shore<.6)]=[220,254,213]
c[sea]=water[sea]
for i in range(2100):
    yy,xx=rng.integers(0,1270),rng.integers(0,1010)
    if sea[yy,xx]:
        c[yy:yy+2,xx:xx+rng.integers(2,12)]+=rng.integers(15,63)
c+=rng.normal(0,5,z.shape)[:,:,None]
Image.fromarray(np.clip(c,0,255).astype('uint8')).save(root/'game/atlas/storyland.png')
