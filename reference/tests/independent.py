"""Independent reference for sampling deck orders. Indices 0..7."""
import json
from pathlib import Path
stock=[0,1,2,0,1,2,0,1]
face=[(0,1,3,0,0),(1,1,2,1,0),(2,2,7,0,0),(0,1,6,1,0),(1,0,3,0,0),(2,2,10,0,1),(0,1,8,0,1),(1,1,8,1,0),(2,2,15,1,1)]
goal=[34,45,56]
def shuffle(pile,x):
 for i in range(len(pile)-1,0,-1):
  x=(x*173+41)%65521
  k=x%(i+1)
  pile[k],pile[i]=pile[i],pile[k]
 return x
def paths(deck,h,d,r,x,ink=3,last=-1):
 yield (0,[],h,d,r,x)
 for slot,p in enumerate(h):
  if p==-1:continue
  f,c,v,draw,ret=face[deck[p]]
  if c>ink:continue
  hh=h[:];dd=d[:];rr=r[:];xx=x
  if draw and not dd and rr:
   dd=rr;rr=[];xx=shuffle(dd,xx)
  hh[slot]=dd.pop(0) if draw and dd else -1
  points=v+2*(last>=0 and f!=last)
  row=(slot,p,deck[p],points,ink-c+ret)
  for u,seq,*a in paths(deck,hh,dd,rr,xx,ink-c+ret,f):
   yield u+points,[row]+seq,*a
def play(n,job,deck):
 x=(n*773+job*101+19)%65521
 d=list(range(8));x=shuffle(d,x)
 r=[];tot=0;rows=[]
 for turn in range(4):
  h=[]
  for j in range(4):
   if not d:
    d=r;r=[];x=shuffle(d,x)
   h.append(d.pop(0))
  _,plan,h,d,r,x=max(paths(deck,h,d,r,x),key=lambda a:a[0])
  for slot,pos,f,add,ink in plan:
   tot+=add
   rows.append([turn+1,slot,f,add,ink,tot])
   r.append(pos)
   if tot>=goal[job]:return rows
  r.extend(i for i in h if i!=-1)
 return rows
def inspect(n,opts):
 deck=stock[:]
 res=[]
 for job in range(3):
  y=play(n,job,deck)
  res.append(y)
  if job<2:
   f,pos=opts[job];deck[pos]=f
 return res

def render():
 tests=[]
 for n in [412,*range(1,151)]:
  for duo in [[(3,0),(6,3)],[(5,2),(8,5)],[(4,1),(7,4)],[(5,7),(6,0)]]:
   moves=inspect(n,duo)
   assert all(moves[j][-1][-1]>=goal[j] for j in range(3))
   tests.append([n,duo,moves])
 return json.dumps(tests,separators=(',',':'))+'\n'
if __name__=='__main__':
 path=Path(__file__).with_name('runs.json')
 generated=render()
 if not path.exists():path.write_text(generated,encoding='utf-8')
 if generated!=path.read_text(encoding='utf-8'):raise ValueError('fixture differs')
 print('Agreed on 151 books x 4 pairs x 3 orders')
