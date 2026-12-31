from pathlib import Path
exec(Path(__file__).with_name('atelier.py').read_text(encoding='UTF8'))
import json
names=['Nicu','Matei','Purcar','Robi','Bora','Petrut']
sk=['a76546','ad6a48','c37c55','be7b54','a45932','a76045']
hc=['422310','1e1311','1f1512','3d2117','231512','231714']
f0=[tuple(int(t.split('/')[0])-1 for t in s.split()[1:]) for s in open('Atelier/front.obj') if s.startswith('f ')]
outline=[10,109,67,103,54,21,162,127,234,93,132,58,172,136,150,149,176,148,152,377,400,378,379,365,397,288,361,323,454,356,389,251,284,332,297,338]
def pos(x,y,d):return ((x-255)*u,d*u,(465-y)*u)
def uv(x,y):return ((min(502,max(9,x))+off)/1536,1-min(905,max(1,y))/1024)
def head():
 P=np.array(fr);A=np.array(ar)
 a,b=P[:,:2]-P[:,:2].mean(0),A[:,:2]-A[:,:2].mean(0)
 U,S,V=np.linalg.svd(a.T@b)
 R=U@V;scale=S.sum()/(a*a).sum()
 M=np.c_[a@R*scale+A[:,:2].mean(0),P[:,2]*scale]
 v=A*.34+M*.66
 v[outline]=A[outline]*.75+M[outline]*.25
 # extract only the region occupied by the facial UV island into a Blender packed image
 tex=imagefile(source);w,h=tex.size
 xx,yy=P[:,:2].min(0).astype(int)-3;xx1,yy1=P[:,:2].max(0).astype(int)+4
 arr=np.empty(w*h*4,dtype=np.float32);tex.pixels.foreach_get(arr)
 crop=arr.reshape(h,w,4)[h-yy1:h-yy,xx:xx1,:].copy()
 bpy.data.images.remove(tex)
 real=bpy.data.images.new('Piele '+name+' • UV foto',width=xx1-xx,height=yy1-yy,alpha=True)
 real.pixels.foreach_set(crop.ravel());real.update();real.pack()
 fac=bump(uvmat('Chip • '+name,plate,sk[i],.51,.49,real,[(1.05,.72,.47),(1.05,.76,.62),(1.08,.75,.49),(.95,.60,.39),(.86,.43,.27),(.84,.6,.4)][i]),680,.00014,.21)
 ph=[((x-xx)/(xx1-xx),1-(y-yy)/(yy1-yy)) for x,y,z in P]
 faces=[*f0];points=v.tolist()
 k=np.ones(len(v));k[outline]=.03
 for _ in range(2):
  r=k.copy()
  for a,b,c in f0:
   for j in (a,b,c):r[j]=min(r[j],min(k[a],k[b],k[c])+.41)
  k=r
 pig=[(1,float(t),0,1) for t in k]
 # continuous surface for inner eye rims and smiling lips
 from collections import Counter
 edges=Counter(tuple(sorted((f[j-1],f[j]))) for f in faces for j in range(len(f)))
 ext={f[j-1]:f[j] for f in faces for j in range(len(f)) if edges[tuple(sorted((f[j-1],f[j])))]==1}
 while ext:
  start=next(iter(ext));loop=[];q=start
  while q in ext:loop.append(q);q=ext.pop(q)
  if start in outline:continue
  t=len(points);c=v[loop].mean(0);c[2]+=1.7 if len(loop)>16 else -3
  points.append(c.tolist());ph.append(np.mean([ph[j] for j in loop],0));pig.append((1,1,0,1))
  for j,l in enumerate(loop):faces.append((l,loop[j-1],t))
 # added rings continue along jaw, occiput and underside to close complete cranial volume
 x,y,z,w0,h0=[(271,188,121,119,154),(184,170,114,106,138),(318,152,121,110,142),(264,192,103,105,135),(277,197,122,131,156),(265,207,122,126,150)][i]
 last=outline
 for j,(f,rad,depth,weight) in enumerate([(.095,1,0,.98),(.35,1,2,.93),(.68,1,5,.73),(1,.99,21,.36),(1,.9,64,.08),(1,.72,94,0),(1,.49,119,0),(1,.25,132,0),(1,.04,138,0)]):
  row=[]
  for l,id0 in enumerate(outline):
   a=tau*l/len(outline)
   p=v[id0]*(1-f)+np.array([x-sin(a)*w0*rad,y-cos(a)*h0*rad,z+depth])*f
   row.append(len(points));points.append(list(p));ph.append(ph[id0]);pig.append((weight,0,0,1))
  for l,jj in enumerate(last):faces.append((jj,last[l-1],row[l-1],row[l]))
  last=row
 faces.append(tuple(reversed(last)))
 ob=mesh(name+' · chip și craniu',[pos(*p) for p in points],faces,fac,[uv(*p[:2]) for p in points],pig,ph,sub=2)
 return ob
def profile(n,rows,mat,seg=64,step=5,dis=0,sub=1,fade=False,exp=1):
 # Horizontal sections y, left edge, right edge, foremost depth, rear depth.
 vs=[];fs=[];uvs=[];pig=[]
 def add(y,l,r,d,b):
  for j in range(seg):
   a=tau*j/seg;c=cos(a);s=sin(a);x=(r+l)/2+(r-l)/2*s
   v=(b+d)/2-(b-d)/2*copysign(abs(c)**exp,c)
   if dis and c>0:
    raw=field[min(909,max(0,int(y))),min(509,max(0,int(x)))]
    v+=max(-44,min(45,raw-v))*dis*min(1,c*1.6)
   vs.append(pos(x,y,v));uvs.append(uv(x,y))
   p=max(0,min(1,(c+.10)*2.5))
   if fade:p*=min(1,max(0,(x+3)/30),max(0,(514-x)/30))
   pig.append((p,0,0,1))
 for a,b in zip(rows,rows[1:]):
  t=max(1,int((b[0]-a[0])/step))
  for j in range(t):add(*(np.array(a)+(np.array(b)-a)*j/t))
 add(*rows[-1])
 for j in range(0,len(vs)-seg,seg):band(fs,j,j+seg,seg,True)
 fs+=[tuple(range(seg)),tuple(range(len(vs)-1,len(vs)-seg-1,-1))]
 return mesh(n,vs,fs,mat,uvs,pig,sub=sub)
def ear(x,y,z,sz=1):
 profile('Pavilion',[(y+dy*sz,x-w*sz,x+w*sz,z-r,z+r) for dy,w,r in [(-38,6,6),(-32,14,12),(-16,17,17),(5,14,15),(25,12,12),(35,5,4)]],skin,32)
hairs=[
[(16,269,341,3,155),(35,184,394,-25,192),(63,136,439,-45,203),(112,116,460,-60,213),(138,121,452,-57,217),(147,129,442,-48,210),(161,130,433,-26,203),(174,134,418,-6,196),(195,137,311,7,180),(229,137,240,26,153),(283,155,204,57,139),(313,177,200,76,108)],
[(29,144,193,10,165),(39,114,222,-5,180),(75,78,260,-38,208),(113,61,284,-53,215),(134,58,287,-57,211),(141,59,288,-56,208),(150,59,288,-44,206),(173,64,288,7,195),(197,72,291,44,190),(227,82,286,80,172),(241,87,265,90,153)],
[(13,303,375,14,157),(21,263,391,-9,187),(48,228,425,-50,199),(80,203,439,-65,212),(104,205,441,-62,212),(118,210,444,-44,209),(135,218,442,-13,204),(158,249,441,30,200),(189,337,432,47,194),(218,377,422,56,161),(250,399,420,82,140)],
[(53,220,292,11,166),(70,189,338,-6,196),(106,161,374,-24,208),(121,156,380,-14,212),(153,149,391,31,220),(204,153,402,75,213),(282,135,407,85,191),(373,121,431,84,185),(419,113,437,80,182),(450,121,351,92,181)],
[(31,246,304,0,161),(47,173,358,-25,200),(92,128,408,-56,231),(143,105,427,-66,245),(171,107,418,-59,241),(191,115,412,-43,233),(201,119,403,-34,228),(216,120,402,9,211),(235,131,394,50,203),(264,144,374,95,184),(299,204,350,137,170)],
[(60,206,296,22,179),(78,157,349,3,208),(121,96,411,-23,239),(154,68,439,-32,241),(182,56,468,6,244),(212,48,476,70,249),(261,45,466,96,243),(318,62,444,91,224),(363,103,422,88,207),(405,143,389,92,183),(434,204,331,100,150)]]
torsos=[
[(288,156,211,91,179),(309,130,263,72,204),(350,92,318,19,244),(383,4,320,-57,268),(417,-63,327,-74,284),(466,-95,358,-96,294),(555,-89,380,-112,280),(655,-67,426,-138,279),(800,-49,421,-141,268),(905,-38,405,-135,260)],
[(223,287,323,57,132),(245,227,376,25,196),(273,163,440,4,218),(313,128,529,-14,271),(363,96,586,-27,292),(421,56,636,-32,301),(467,11,673,-46,310),(535,-32,679,-56,313),(696,-38,623,-66,305),(830,-24,598,-73,268),(900,-9,580,-80,250)],
[(251,285,367,76,201),(284,209,395,61,227),(331,188,422,51,261),(374,130,514,26,293),(403,73,578,1,304),(465,23,620,-12,318),(581,-12,641,-38,302),(734,-45,627,-55,306),(904,-24,570,-50,286)],
[(239,206,333,70,153),(309,166,382,50,222),(370,78,474,26,257),(409,27,546,-4,262),(457,-49,596,-37,286),(502,-93,607,-53,298),(701,-81,582,-80,275),(897,-42,560,-76,270)],
[(325,196,329,75,200),(367,163,366,38,227),(394,135,389,16,241),(427,65,412,-24,262),(455,-6,488,-50,286),(502,-74,582,-62,285),(612,-92,599,-64,267),(758,-71,551,-78,246),(897,-56,515,-72,252)],
[(286,197,315,49,202),(336,166,332,31,210),(376,85,397,-13,240),(403,2,422,-32,260),(449,-82,440,-76,271),(521,-142,463,-105,263),(693,-137,471,-127,247),(775,-118,451,-149,222),(901,-83,446,-167,213)]]
