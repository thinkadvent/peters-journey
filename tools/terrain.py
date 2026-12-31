"""Render Mapzen Terrarium DEM measurements as a shaded relief map."""
from pathlib import Path
import numpy as np
from PIL import Image
import math,urllib.request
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
lat=np.degrees(np.arctan(np.sinh(math.pi*(1-2*(y/256+205)/512))))
dy,dx=np.gradient(z)
light=np.clip((dx+dy)/185,-.37,.32)
def tint(v,levels,palette):
    return np.stack([np.interp(v,levels,p) for p in zip(*palette)],axis=2)
c=tint(z,[-420,0,250,550,1100,2100],[(204,151,89),(227,201,140),(182,179,119),(144,155,105),(192,164,114),(250,228,184)])
c*=1+light[:,:,None]
sea=((lon<35.3)&(z<=0))|((lon>35.48)&(lon<35.7)&(lat>32.68)&(lat<32.91)&(z<-207))|((lat<31.78)&(z<-395))
c[sea]=tint(z,[-1500,-30,0],[(21,69,88),(39,119,135),(62,147,154)])[sea]
Image.fromarray(np.clip(c,0,255).astype('uint8')).save(root/'game/atlas/terrain.png')
