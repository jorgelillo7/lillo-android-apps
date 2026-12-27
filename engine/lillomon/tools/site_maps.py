"""Draws the pictures of the game's page (jorgelillo7.github.io, assets/lillomon): the whole map, one
stretch per town in both languages, and the store captures. Each comes at the widths the page asks for
and, in `grande/`, at the game's own size.

  scripts/godot.sh --path engine/lillomon --script tools/draw_maps.gd -- MAPS_DIR 12 2 all
  scripts/godot.sh --path engine/lillomon --script tools/draw_maps.gd -- MAPS_DIR/wood 12 14 parque
  .venv/bin/python engine/lillomon/tools/site_maps.py MAPS_DIR OUT_DIR

A new town: its maps go in REG and SPALL as {map: (column, row)}, its name in TOWN."""
import os,re,sys
from PIL import Image,ImageDraw,ImageFont
G=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','')
MAPS,OUT=sys.argv[1:3]
E=2  # the tiles of edge round every map, as draw_maps.gd was asked
INK=(40,48,78); PAPER=(248,246,234); ROAD=(238,218,168); EDGE=(122,84,52); GOLD=(255,201,60); RED=(226,85,58)
src=open(G+'game/maps.gd').read(); tx=open(G+'game/texts.gd').read()
name={'es':{},'en':{}}
for k,v in re.findall(r'"map_(\w+)": "([^"]*)"',tx):
    v=v.split(' · ')[0]
    if k not in name['es']: name['es'][k]=v
    else: name['en'].setdefault(k,v)
ex={}
for m in re.finditer(r'\n\t"(\w+)": \{\n(.*?)(?=\n\t"\w+": \{\n|\n\}\n)',src,re.S):
    ex[m[1]]=[((int(a),int(b)),t) for a,b,t in re.findall(r'\{"at": \[(\d+), (\d+)\], "to": "(\w+)"',m[2])]
F=lambda s:ImageFont.truetype(G+'assets/fonts/Jersey15-Regular.ttf',max(8,int(s)))
def size(t):
    """Sets how many pixels a tile takes; the game's own is 32."""
    global T,_w,cache
    T=t; cache={}; _w=wood_strip()
def wood_strip():
    i=Image.open(os.path.join(MAPS,'wood','parque.png')).convert('RGB').crop((32,64,32*71,32*12))
    return i.resize((i.width*T//32,i.height*T//32),Image.BOX)
def pic(k):
    if k not in cache:
        i=Image.open(os.path.join(MAPS,k+'.png')).convert('RGB'); cache[k]=i.resize((i.width*T//32,i.height*T//32),Image.BOX)
    return cache[k]
def wood(W,H):
    out=Image.new('RGB',(W,H))
    for y in range(0,H,_w.height):
        for x in range(-(y//_w.height%3)*9*T,W,_w.width): out.paste(_w,(x,y))
    return Image.blend(out,Image.new('RGB',out.size,(29,64,56)),.6)

def compose(SP,gap,lang=None,ratio=None,margin=3,dash=(),label=.031,top=0,beasts=()):
    """The maps of SP {map: (column, row)} joined by their roads; the place of each on it."""
    im={k:pic(k) for k in SP}; g=gap*T; M=margin*T
    x0=min(c for c,_ in SP.values()); y0=min(r for _,r in SP.values())
    pl={k:(c-x0,r-y0) for k,(c,r) in SP.items()}
    nc=int(max(c for c,_ in pl.values()))+1; nr=int(max(r for _,r in pl.values()))+1
    cw=[max([im[k].width for k in pl if pl[k][0]==c],default=0) for c in range(nc)]
    rh=[max([im[k].height for k in pl if pl[k][1]==r],default=0) for r in range(nr)]
    LAB=0
    for _ in range(3):
        w=M*2+sum(cw)+g*(nc-1); h=M*2+top+sum(rh)+(LAB+g)*(nr-1)+LAB
        W,H=w,h
        if ratio: W,H=(w,max(h,round(w/ratio))) if w/h>ratio else (max(w,round(h*ratio)),h)
        fs=W*label; LAB=int(fs*.8) if lang else 0
    ox,oy=(W-w)//2,(H-h)//2
    out=wood(W,H); d=ImageDraw.Draw(out); pos={}
    for k,(c,r) in pl.items():
        x=ox+M+sum(cw[:c])+g*c+(cw[c]-im[k].width)//2; y=oy+M+top+LAB+sum(rh[:r])+(LAB+g)*r+(rh[r]-im[k].height)//2
        pos[k]=(x,y)
    def side(k,at):
        w,h=im[k].width//T-2*E,im[k].height//T-2*E; x,y=at
        px,py=pos[k][0]+(x+E)*T+T//2,pos[k][1]+(y+E)*T+T//2
        dist={'l':x,'r':w-1-x,'u':y,'d':h-1-y}; s=min(dist,key=dist.get)
        if dist[s]>0: return None
        return {'l':(pos[k][0],py),'r':(pos[k][0]+im[k].width,py),'u':(px,pos[k][1]),'d':(px,pos[k][1]+im[k].height)}[s],s
    def ends(a,b):
        e=[i for i in (side(a,at) for at,t in ex[a] if t==b) if i]
        return e and ((sum(i[0][0] for i in e)//len(e),sum(i[0][1] for i in e)//len(e)),e[0][1])
    def line(pts,col,w):
        for (x1,y1),(x2,y2) in zip(pts,pts[1:]): d.rectangle((min(x1,x2)-w,min(y1,y2)-w,max(x1,x2)+w,max(y1,y2)+w),fill=col)
    seen=set(); runs=[]
    for a in SP:
        for b in {t for _,t in ex[a]}:
            if b not in SP or (b,a) in seen or (a,b) in seen: continue
            seen.add((a,b)); p,q=ends(a,b),ends(b,a)
            if not p or not q: print('no road',a,b); continue
            if {a,b}=={'humedal','granja'} and pl[a][1]==pl[b][1]:
                l,o=sorted((a,b),key=lambda k:pos[k][0]); y=pos[l][1]+im[l].height//2; runs.append([(pos[l][0]+im[l].width,y),(pos[o][0],y)]); continue
            (x1,y1),s=p;(x2,y2),t=q; D={'l':(-1,0),'r':(1,0),'u':(0,-1),'d':(0,1)}; k=g//2
            if s in 'lr' and t in 'lr':
                if s==t: m=(min if s=='l' else max)(x1,x2)+D[s][0]*k
                else: m=(x1+x2)//2 if abs(x1-x2)<g*3 else x1+D[s][0]*k
                pts=[(x1,y1),(m,y1),(m,y2),(x2,y2)]
            elif s in 'ud' and t in 'ud':
                m=(y1+y2)//2 if s!=t else (min if s=='u' else max)(y1,y2)+D[s][1]*k
                pts=[(x1,y1),(x1,m),(x2,m),(x2,y2)]
            else: pts=[(x1,y1),(x2,y1),(x2,y2)] if s in 'lr' else [(x1,y1),(x1,y2),(x2,y2)]
            runs.append(pts)
    for r in runs: line(r,EDGE,T)
    for r in runs: line(r,ROAD,T-4)
    for a,b in dash:
        x=pos[a][0]+im[a].width//2; y=pos[a][1]+im[a].height+T*2
        while y<pos[b][1]-T:
            d.rectangle((x-20,y-20,x+20,y+20),fill=INK); d.rectangle((x-12,y-12,x+12,y+12),fill=GOLD); y+=T*5
    for k in SP:
        x,y=pos[k]; b=6; d.rectangle((x-b,y-b,x+im[k].width+b-1,y+im[k].height+b-1),fill=INK); out.paste(im[k],(x,y))
    for c,(cx,cy) in beasts:
        a=Image.open(G+f'assets/creatures/{c}.png').convert('RGBA'); a=a.crop(a.getbbox()); n=max(3,round(W*.13/a.width)); a=a.resize((a.width*n,a.height*n),Image.NEAREST)
        at=lambda v,sz: sum(sz[:v])+g*v+sz[v]/2
        out.paste(a,(int(ox+M+at(cx,cw)-a.width/2),int(oy+M+top+LAB+sum(rh[:cy])+(LAB+g)*cy+rh[cy]/2-a.height/2)),a)
    if lang:
        for k in SP: tag(d,(pos[k][0]+im[k].width//2,pos[k][1]-int(fs*.18)),name[lang][k],fs,W)
    return out,pos,im
def tag(d,at,text,fs,W,num=None):
    f=F(fs); w=d.textlength(text,font=f); p=int(fs*.28); h=int(fs*.92); b=max(3,int(fs*.08)); n=int(fs*.95) if num is not None else 0
    x=int(min(max(at[0]-(w+2*p+n)/2,b*2),W-(w+2*p+n)-b*2)); y=int(at[1]-h/2)
    d.rectangle((x-b,y-b,x+w+2*p+n+b,y+h+b),fill=INK); d.rectangle((x,y,x+w+2*p+n,y+h),fill=PAPER)
    if n:
        d.rectangle((x,y,x+n,y+h),fill=RED if num else (47,158,143))
        if num: d.text((x+n/2,y+h/2),str(num),font=f,fill=(255,255,255),anchor='mm')
        else:
            u=n/12; cx,cy=x+n/2,y+h/2  # a house: where the way starts
            d.polygon([(cx-4*u,cy),(cx,cy-4*u),(cx+4*u,cy)],fill=PAPER); d.rectangle((cx-2.6*u,cy,cx+2.6*u,cy+3.6*u),fill=PAPER)
    d.text((x+n+p,y+h/2),text,font=f,fill=INK,anchor='lm')

REG={
'coslada':({'estacion':(2,0),'puerto':(0,1),'casco':(1,1),'valleaguado':(2,1),'humedal':(0,2),'granja':(1,2)},[('parlotin', (0, 0)), ('chivasco', (2, 2))]),
'san-fernando':({'canada':(0,0),'realsitio':(1,0),'vega':(1,1)},[('cardillo', (0, 1))]),
'mejorada':({'olivar':(0,0),'mejorada':(0,1),'lagunas':(1,0)},[('aceitun', (1, 1))]),
'torrejon':({'torrejon':(0,0),'puente':(0,1),'parque':(1,1)},[('antenillo', (1, 0))]),
'paracuellos':({'cuesta':(0,1),'berrocales':(0,2),'paracuellos':(1,0),'avalon':(2,1)},[('vencejin', (1, 2))]),
'alcala':({'garena':(0,0),'alcala':(1,0),'complutum':(1,1),'isla':(2,1)},[('cigona', (0, 1))]),
'los-santos':({'cerros':(0,2),'villalbilla':(1,2),'carcavas':(2,2),'lossantos':(2,1),'ermita':(2,0)},[('raposin', (0, 0))]),
'meco':({'meco':(0,0),'llanos':(1,0),'apeadero':(2,1),'galiana':(2,2)},[('radiogrillo', (0, 1))]),
'rivas':({'riosur':(1,0),'rivas':(1,1),'cantiles':(0,1)},[('libelin', (0, 0))]),
'vallecas':({'tiopio':(0,0),'albufera':(0,1),'palomeras':(0,2),'villa':(1,1),'valdecarros':(2,1)},[('tejagato', (2, 0))]),
}
SPALL={'tiopio':(0,7),'albufera':(0,8),'palomeras':(0,9),'villa':(1,8),'valdecarros':(2,8),'cantiles':(3,8),'rivas':(4,8),'riosur':(4,7),
'humedal':(0,6),'granja':(1,5),'puerto':(0,4),'casco':(1,4),'valleaguado':(2,4),'estacion':(2,3),'canada':(3,3),'realsitio':(4,3),
'vega':(4,4),'olivar':(4,5),'mejorada':(4,6),'lagunas':(5,5),'puente':(5,4),'torrejon':(5,3),'parque':(6,4),
'berrocales':(3,2),'cuesta':(3,1),'paracuellos':(4,0),'avalon':(5,1),
'garena':(6,3),'alcala':(7,3),'isla':(8,3),'complutum':(7,4),'cerros':(7,6),'villalbilla':(8,6),'carcavas':(9,6),
'lossantos':(9,5),'ermita':(9,4),'galiana':(9,3),'apeadero':(9,2),'llanos':(8,2),'meco':(7,2)}
TOWN=[('casco','Coslada',0),('realsitio','San Fernando',1),('mejorada','Mejorada',2),('torrejon','Torrejón',3),('paracuellos','Paracuellos',4),
('alcala','Alcalá',5),('lossantos','Los Santos',6),('meco','Meco',7),('rivas','Rivas',8),('villa','Vallecas',9)]
def save(i,n,widths,q):
    for w in widths: i.resize((w,round(i.height*w/i.width)),Image.LANCZOS).save(f'{OUT}/{n}{w and "-"+str(w)}.webp',quality=q,method=6)
    print(n,i.size)
if __name__=='__main__':
    os.makedirs(f'{OUT}/grande',exist_ok=True); size(16)
    o,pos,im=compose(SPALL,9,margin=5,top=230,dash=[('complutum','cerros')])
    d=ImageDraw.Draw(o); W=o.width
    for c,at,n in [('cigona',(0.8,0.7),11),('parlotin',(7.2,7.4),17)]:
        a=Image.open(G+f'assets/creatures/{c}.png').convert('RGBA'); a=a.crop(a.getbbox()); a=a.resize((a.width*n,a.height*n),Image.NEAREST)
        o.paste(a,(int(at[0]*W/10),int(at[1]*o.height/10)),a)
    for k,t,n in TOWN: tag(d,(pos[k][0]+im[k].width//2+{'realsitio':-640,'torrejon':260,'casco':0,'lossantos':-60,'villa':60}.get(k,0),pos[k][1]-int(W*.0125)),t,W*.029,W,n)
    save(o,'mapa',(720,1000,1600,2400),66)
    o.resize((5600,round(o.height*5600/W)),Image.LANCZOS).save(f'{OUT}/grande/mapa.webp',quality=74,method=6)
    size(32)
    for r,(sp,bs) in REG.items():
        es=compose(sp,4,'es',4/3,beasts=bs)[0]; en=compose(sp,4,'en',4/3,beasts=bs)[0]
        for n,i in ((r,es),(r+'-en',en)):
            if i is en and en.tobytes()==es.tobytes(): continue
            save(i,n,(520,840,1280),72); i.save(f'{OUT}/grande/{n}.webp',lossless=True,method=6)
    for folder,end in (('es-ES',''),('en-US','-en')):
        for n,f in (('portada','01-title'),('paseo','03-map'),('combate','04-fight'),('salvaje','05-wild')):
            i=Image.open(G+f'store/raw/{folder}/{f}.png').convert('RGB')
            for w,tail in ((440,''),(880,'-880')): i.resize((w,round(i.height*w/i.width)),Image.LANCZOS).save(f'{OUT}/{n}{end}{tail}.webp',quality=80,method=6)
            i.save(f'{OUT}/grande/{n}{end}.webp',**(dict(quality=88) if n=='portada' else dict(lossless=True)),method=6)
