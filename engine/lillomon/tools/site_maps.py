"""Draws the pictures of the game's page (jorgelillo7.github.io, assets/lillomon): the whole map, one
stretch per town in both languages, and the store captures. Each comes at the widths the page asks for
and, in `grande/`, at the game's own size.

  scripts/godot.sh --path engine/lillomon --script tools/draw_maps.gd -- MAPS_DIR 12 2 all
  scripts/godot.sh --path engine/lillomon --script tools/draw_maps.gd -- MAPS_DIR/wood 12 14 parque
  .venv/bin/python engine/lillomon/tools/site_maps.py MAPS_DIR OUT_DIR

A new town: its maps go in REG and SPALL as {map: (column, row)}, its name in TOWN, with its stamp or None. It stops when a place of
the atlas is in neither, and names every road that crosses another or runs over a map."""
import os,re,sys
from PIL import Image,ImageDraw,ImageFont
G=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','')
MAPS,OUT=sys.argv[1:3]
E=2  # the tiles of edge round every map, as draw_maps.gd was asked
INK=(40,48,78); PAPER=(248,246,234); ROAD=(238,218,168); EDGE=(122,84,52); GOLD=(255,201,60); RED=(226,85,58)
src=open(G+'game/maps.gd').read(); tx=open(G+'game/texts.gd').read()
name={'es':{},'en':{}}
for k,v in re.findall(r'"map_(\w+)": "([^"]*)"',tx):
    if k not in name['es']: name['es'][k]=v
    else: name['en'].setdefault(k,v)
def short(lang,SP):
    """The name each map of SP is labelled with: its town, or its own part where two maps share the town."""
    first={k:name[lang][k].split(' · ')[0] for k in SP}
    return {k:name[lang][k].split(' · ')[-1] if list(first.values()).count(first[k])>1 else first[k] for k in SP}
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

def compose(SP,gap,lang=None,ratio=None,margin=3,dash=(),label=.031,top=0,beasts=(),air=0):
    """The maps of SP {map: (column, row)} joined by their roads; the place of each on it. `air` is tiles more between rows."""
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
        fs=W*label; LAB=int(fs*.8) if lang else air*T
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
    seen=set(); runs=[]; of=[]
    for a in SP:
        for b in {t for _,t in ex[a]}:
            if b not in SP or (b,a) in seen or (a,b) in seen: continue
            seen.add((a,b)); p,q=ends(a,b),ends(b,a)
            if not p or not q: print('no road',a,b); continue
            if {a,b}=={'humedal','granja'} and pl[a][1]==pl[b][1]:
                l,o=sorted((a,b),key=lambda k:pos[k][0]); y=pos[l][1]+im[l].height//2; runs.append([(pos[l][0]+im[l].width,y),(pos[o][0],y)]); of.append((a,b)); continue
            (x1,y1),s=p;(x2,y2),t=q; D={'l':(-1,0),'r':(1,0),'u':(0,-1),'d':(0,1)}; k=g//2
            if s in 'lr' and t in 'lr':
                if s==t: m=(min if s=='l' else max)(x1,x2)+D[s][0]*k
                else: m=(x1+x2)//2 if abs(x1-x2)<g*3 else x1+D[s][0]*k
                pts=[(x1,y1),(m,y1),(m,y2),(x2,y2)]
            elif s in 'ud' and t in 'ud':
                m=(y1+y2)//2 if s!=t else (min if s=='u' else max)(y1,y2)+D[s][1]*k
                pts=[(x1,y1),(x1,m),(x2,m),(x2,y2)]
            else: pts=[(x1,y1),(x2,y1),(x2,y2)] if s in 'lr' else [(x1,y1),(x1,y2),(x2,y2)]
            runs.append(pts); of.append((a,b))
    clashes(runs,of,pos,im)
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
        said=short(lang,SP); tags(pos,im,{k:tag(d,(pos[k][0]+im[k].width//2,pos[k][1]-int(fs*.18)),said[k],fs,W) for k in SP})
    return out,pos,im
hit=lambda a,b: a[0]<b[2] and b[0]<a[2] and a[1]<b[3] and b[1]<a[3]
def tags(pos,im,at):
    """Prints the labels {map: box} that lie on one another or on a map that is not theirs."""
    for k,a in at.items():
        for o,b in at.items():
            if k<o and hit(a,b): print('labels meet',k,o)
        for o,(x,y) in pos.items():
            if o!=k and hit(a,(x,y,x+im[o].width,y+im[o].height)): print('label',k,'over',o)
def clashes(runs,of,pos,im):
    """Prints the roads that cross, and those that run over a map."""
    def boxes(r,w): return [(min(a[0],b[0])-w,min(a[1],b[1])-w,max(a[0],b[0])+w,max(a[1],b[1])+w) for a,b in zip(r,r[1:])]
    for i,r in enumerate(runs):
        for j in range(i):
            if any(hit(a,b) for a in boxes(r,T) for b in boxes(runs[j],T)): print('roads meet',of[i],of[j])
        for k,(x,y) in pos.items():
            if any(hit(a,(x,y,x+im[k].width,y+im[k].height)) for a in boxes(r,-1)): print('road over',k,of[i])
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
    return x-b,y-b,x+w+2*p+n+b,y+h+b

REG={
'coslada':({'estacion':(2,0),'puerto':(0,1),'casco':(1,1),'valleaguado':(2,1),'granja':(1,2),'humedal':(0,3),'elcerro':(2,3)},[('parlotin',(0,0)),('chivasco',(1,0))]),
'san-fernando':({'trebol':(1,0),'canada':(0,1),'realsitio':(1,1),'vega':(1,2)},[('cardillo',(0,0))]),
'mejorada':({'lagunas':(0,0),'mejorada':(0,1),'olivar':(1,1)},[('aceitun',(1,0))]),
'torrejon':({'torrejon_oeste':(0,0),'torrejon':(1,0),'torrejon_este':(2,0),'puente':(1,1),'parque':(2,1)},[('antenillo',(0,1))]),
'paracuellos':({'cuesta':(0,1),'berrocales':(0,2),'paracuellos':(1,0),'avalon':(2,1)},[('vencejin',(1,2))]),
'alcala':({'garena':(0,0),'palacio':(0,1),'alcala':(1,1),'complutum':(1,2),'isla':(2,1)},[('cigona',(1,0))]),
'los-santos':({'los_hueros':(0,2),'cerros':(1,1),'villalbilla':(1,2),'carcavas':(2,2),'lossantos':(2,1),'ermita':(2,0)},[('raposin',(0,0))]),
'meco':({'meco':(0,0),'llanos':(1,0),'apeadero':(2,1),'galiana':(2,2)},[('radiogrillo',(0,1))]),
'rivas':({'covibar':(0,0),'rivas_centro':(0,1),'riosur':(1,1),'velilla':(2,1),'rivas':(1,2),'cantiles':(0,2)},[('libelin',(2,0))]),
'vallecas':({'tiopio':(0,0),'albufera':(0,1),'palomeras':(0,2),'villa':(1,1),'valdecarros':(2,1)},[('tejagato',(2,0))]),
'vicalvaro':({'vicalvaro':(0,0),'ambroz':(1,0),'almodovar':(0,1)},[('latacol',(1,1))]),
'azuqueca':({'villanueva':(0,0),'alovera':(2,0),'tractores':(0,1),'azuqueca':(2,1),'carrizal':(2,2)},[('anadon',(0,2))]),
'guadalajara':({'puente_arabe':(0,0),'guadalajara':(1,0),'calle_mayor':(1,1),'sanroque':(2,1)},[('alcionin',(0,1))]),
'hita':({'hita':(1,0),'campina':(0,1)},[('sisonazo',(0,0))]),
}
# Tiles between the maps of a stretch whose names need more than 4.
GAP={'coslada':7,'vallecas':6,'azuqueca':10}
SPALL={'paracuellos':(7,0),'cuesta':(6,1),'berrocales':(6,2),'avalon':(8,1),'torrejon_oeste':(7,2),'torrejon':(8,2),'torrejon_este':(9,2),'garena':(10,1),'palacio':(10,2),'parque':(9,3),'puente':(8,3),
'estacion':(5,3),'puerto':(3,4),'casco':(4,4),'valleaguado':(5,4),'canada':(6,4),'trebol':(7,3),'realsitio':(7,4),'granja':(4,5),'humedal':(3,6),'elcerro':(5,6),
'vega':(7,5),'lagunas':(8,5),'mejorada':(8,6),'olivar':(9,6),'covibar':(6,6),'rivas_centro':(6,7),'riosur':(7,7),'velilla':(8,7),'rivas':(7,8),'cantiles':(6,8),
'ambroz':(2,6),'vicalvaro':(1,6),'almodovar':(2,7),'valdecarros':(2,8),'villa':(1,8),'albufera':(0,8),'tiopio':(0,7),'palomeras':(0,9),
'alcala':(11,2),'isla':(12,2),'complutum':(11,3),'cerros':(11,4),'los_hueros':(10,5),'villalbilla':(11,5),'carcavas':(12,5),
'lossantos':(13,4),'ermita':(13,3),'galiana':(13,2),'apeadero':(13,1),'llanos':(12,1),'meco':(11,1),
'tractores':(15,0),'villanueva':(15,-1),'alovera':(16,-1),'azuqueca':(16,0),'carrizal':(16,1),'puente_arabe':(17,0),'guadalajara':(18,0),'calle_mayor':(18,1),'sanroque':(19,1),'campina':(19,0),'hita':(19,-1)}
# Under the sky and left out: they open with the ninth stamp or later. The whole map only hints at sol (hidden).
UNSHOWN={'lago','feria','noria','rusa','sol'}
TOWN=[('casco','Coslada',0),('realsitio','San Fernando',1),('mejorada','Mejorada',2),('torrejon','Torrejón',3),('paracuellos','Paracuellos',4),
('alcala','Alcalá',5),('lossantos','Los Santos',6),('meco','Meco',7),('rivas','Rivas',8),('villa','Vallecas',9),('vicalvaro','Vicálvaro',None),('velilla','Velilla',None),

('los_hueros','Los Hueros',None),('villalbilla','Villalbilla',None),('villanueva','Villanueva',None),('alovera','Alovera',None),('azuqueca','Azuqueca',None),('guadalajara','Guadalajara',None),('hita','Hita',None)]
# How far a town's label moves sideways from the middle of its map, in pixels of the whole map.
ASIDE={'realsitio':-30,'torrejon':-640,'velilla':200,'villanueva':-300,'alovera':60,'los_hueros':-130}
def town(d,pos,im,k,text,num,W):
    """The label of town k over its map: large with its stamp's number (0: the start), smaller without one."""
    fs,up=(.017,.0092) if num is None else (.024,.018 if k=='realsitio' else .0125)
    return tag(d,(pos[k][0]+im[k].width//2+ASIDE.get(k,0),pos[k][1]-int(W*up)),text,W*fs,W,num)
# The road east: reached after the tale, and framed apart on the whole map.
EXTRA=('tractores','villanueva','alovera','azuqueca','carrizal','puente_arabe','guadalajara','calle_mayor','sanroque','campina','hita')
EXTRA_SAYS={'es':'Zona extra · después de la Lillostela','en':'Extra zone · after the Lillostela'}
def extra(d,out,pos,im,at,says):
    """Frames the maps of EXTRA and their town labels with cream dashes, and names the frame on its lower side.
    A dash that would lie on a road or a map is left out; it prints what its name would cover."""
    W=out.width; pad=int(W*.006); w=max(4,int(W*.0016)); dash=int(W*.007)
    boxes=[(pos[k][0],pos[k][1],pos[k][0]+im[k].width,pos[k][1]+im[k].height) for k in EXTRA]+[at[k] for k in at if k in EXTRA]
    x1=min(b[0] for b in boxes)-pad; y1=max(w,min(b[1] for b in boxes)-pad); x2=min(W-w-1,max(b[2] for b in boxes)+pad); y2=max(b[3] for b in boxes)+pad*3
    px=out.load()
    def piece(box):
        xs=range(max(0,box[0]),min(W,box[2]+1),4); ys=range(max(0,box[1]),min(out.height,box[3]+1),4)
        if any(px[x,y] in (ROAD,EDGE) for x in xs for y in ys): return
        if any(hit(box,(x,y,x+im[k].width,y+im[k].height)) for k,(x,y) in pos.items()): return
        d.rectangle(box,fill=PAPER)
    for x in range(x1,x2,dash*2):
        for y in (y1,y2): piece((x,y-w,min(x+dash,x2),y+w))
    for y in range(y1,y2,dash*2):
        for x in (x1,x2): piece((x-w,y,x+w,min(y+dash,y2)))
    fs=W*.017; f=F(fs); wide=d.textlength(says,font=f)
    box=tag(d,(x1+pad*3+wide/2+fs*.3,y2),says,fs,W)
    for k,(x,y) in pos.items():
        if hit(box,(x,y,x+im[k].width,y+im[k].height)): print('frame name over',k)
HIDDEN_SAYS={'es':'Desafío final','en':'Final challenge'}
def hidden(d,out,pos,im,says):
    """The last place, in the dark and named only as what it is, with a trail of dots to it from albufera, in Vallecas."""
    W=out.width; p=pic('sol').convert('L'); w=int(W*.042); p=p.resize((w,w*p.height//p.width),Image.LANCZOS)
    p=Image.merge('RGB',[p.point([a+(b-a)*v//255 for v in range(256)]) for a,b in ((18,40),(44,88),(44,78))])
    x,y=int(W*.03),int(out.height*.56); b=max(3,int(W*.0012)); dot=max(3,int(W*.001)); step=int(W*.0062)
    d.rectangle((x-b,y-b,x+w+b-1,y+p.height+b-1),fill=(22,52,48)); out.paste(p,(x,y))
    edge,top,foot=int(W*.0026),y+p.height//2,pos['albufera'][1]+im['albufera'].height//2
    for cx,cy in [(i,top) for i in range(x-step,edge,-step)]+[(edge,i) for i in range(top,foot,step)]:
        d.rectangle((cx-dot,cy-dot,cx+dot,cy+dot),fill=(160,188,140))
    tag(d,(x+w/2,y-int(W*.0092)),says,W*.017,W)
def missing():
    """The outdoor places of the game (those the atlas gives a spot) that the page neither shows nor leaves out."""
    under=set(re.findall(r'"(\w+)": \{"at": \[',open(G+'game/atlas.gd').read()))
    shown={k for sp,_ in REG.values() for k in sp}
    return sorted((under-UNSHOWN)^shown|(under-UNSHOWN)^set(SPALL))
def save(i,n,widths,q):
    for w in widths: i.resize((w,round(i.height*w/i.width)),Image.LANCZOS).save(f'{OUT}/{n}{w and "-"+str(w)}.webp',quality=q,method=6)
    print(n,i.size)
if __name__=='__main__':
    if missing(): sys.exit(f'not placed, or not in the game: {missing()}')
    os.makedirs(f'{OUT}/grande',exist_ok=True); size(16)
    o,pos,im=compose(SPALL,7,margin=5,top=240,air=10,dash=[('complutum','cerros')])
    d=ImageDraw.Draw(o); W=o.width
    for c,at,n in [('cigona',(0.9,0.9),22),('parlotin',(7.3,7.2),24)]:
        a=Image.open(G+f'assets/creatures/{c}.png').convert('RGBA'); a=a.crop(a.getbbox()); a=a.resize((a.width*n,a.height*n),Image.NEAREST)
        o.paste(a,(int(at[0]*W/10),int(at[1]*o.height/10)),a)
    at={k:town(d,pos,im,k,t,n,W) for k,t,n in TOWN}
    tags(pos,im,at)
    for lang,n in (('es','mapa'),('en','mapa-en')):
        i=o.copy(); extra(ImageDraw.Draw(i),i,pos,im,at,EXTRA_SAYS[lang]); hidden(ImageDraw.Draw(i),i,pos,im,HIDDEN_SAYS[lang])
        save(i,n,(720,1000,1600,2400),66)
        i.resize((5600,round(i.height*5600/W)),Image.LANCZOS).save(f'{OUT}/grande/{n}.webp',quality=74,method=6)
    size(32)
    for r,(sp,bs) in REG.items():
        es=compose(sp,GAP.get(r,4),'es',4/3,beasts=bs)[0]; en=compose(sp,GAP.get(r,4),'en',4/3,beasts=bs)[0]
        for n,i in ((r,es),(r+'-en',en)):
            if i is en and en.tobytes()==es.tobytes(): continue
            save(i,n,(520,840,1280),72); i.save(f'{OUT}/grande/{n}.webp',lossless=True,method=6)
    for folder,end in (('es-ES',''),('en-US','-en')):
        for n,f in (('portada','01-title'),('paseo','03-map'),('combate','04-fight'),('salvaje','05-wild')):
            i=Image.open(G+f'store/raw/{folder}/{f}.png').convert('RGB')
            for w,tail in ((440,''),(880,'-880')): i.resize((w,round(i.height*w/i.width)),Image.LANCZOS).save(f'{OUT}/{n}{end}{tail}.webp',quality=80,method=6)
            i.save(f'{OUT}/grande/{n}{end}.webp',**(dict(quality=88) if n=='portada' else dict(lossless=True)),method=6)
