"""Five-pointed golden stars over the ears of Lazileo and Navileón, on every picture of both.

  .venv/bin/python engine/lillomon/tools/art/star_ears.py   (from the repo root)
Run once after creatures.py, poses.py and backs.py have cut those two: it draws over the pictures
in assets/creatures, at places written for the pictures as they are drawn today. Billed nothing.
"""
from pathlib import Path
from PIL import Image

B = Path(__file__).resolve().parents[2] / "assets" / "creatures"
INK=(0,0,66,255); GOLD=(250,202,70,255); LIGHT=(255,236,150,255); SHADE=(222,160,48,255)
STAR7=["...#...","...#...","#######",".#####.","..###..",".##.##.",".#...#."]
STAR9=["....#....","....#....","...###...","#########",".#######.","..#####..","..#####..",".###.###.",".#.....#."]
def stamp(im,cx,cy,big):
    S=STAR9 if big else STAR7; n=len(S); h=n//2
    cells=[(x-h,y-h) for y,row in enumerate(S) for x,c in enumerate(row) if c=="#"]
    for dx,dy in cells:
        for ox,oy in ((1,0),(-1,0),(0,1),(0,-1)):
            q=(cx+dx+ox,cy+dy+oy)
            if 0<=q[0]<im.width and 0<=q[1]<im.height and (dx+ox,dy+oy) not in cells: im.putpixel(q,INK)
    for dx,dy in cells:
        q=(cx+dx,cy+dy)
        if 0<=q[0]<im.width and 0<=q[1]<im.height:
            im.putpixel(q, LIGHT if (dy<0 and dx<=0) else SHADE if dy>=h-1 else GOLD)
PLACES={
 "navileon.png":[(8,15,0),(33,13,1)],
 "poses/navileon.png":[(18,8,0),(41,9,1),(88,19,0),(110,20,1),(192,8,0),(214,13,1)],
 "back/navileon.png":[(9,14,1),(31,11,0)],
 "back/poses/navileon.png":[(31,16,1),(51,13,0),(114,11,1),(134,8,0),(246,7,1),(267,9,0)],
 "lazileo.png":[(13, 18, 1), (40, 17, 1)],
 "poses/lazileo.png":[(14, 12, 1), (41, 12, 1), (82, 13, 1), (108, 12, 1), (172, 8, 1), (196, 13, 1)],
 "back/lazileo.png":[(12, 18, 1), (38, 17, 1)],
 "back/poses/lazileo.png":[(26, 20, 1), (51, 18, 1), (97, 10, 1), (121, 8, 1), (220, 7, 1), (239, 15, 1)],
}


if __name__ == "__main__":
    for rel, spots in PLACES.items():
        im = Image.open(B / rel).convert("RGBA")
        for cx, cy, big in spots:
            stamp(im, cx, cy, big)
        im.save(B / rel)
        print("starred", rel)
