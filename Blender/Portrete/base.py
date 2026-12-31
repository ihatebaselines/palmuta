import numpy as np,gzip,json
from pathlib import Path
V=[];groups={};mg={}
for row in open('Atelier/base.obj'):
 if row.startswith('v '):V.append([float(j) for j in row.split()[1:]])
 if row.startswith('g '):g=row[2:].strip();groups[g]=[]
 if row.startswith('f '):groups[g].append([int(k.split('/')[0])-1 for k in row.split()[1:]])
V=np.array(V)
for f in Path("Atelier").glob('*.gz'):
 a=np.zeros_like(V)
 for l in gzip.open(f,'rt'):
  d=l.split();a[int(d[0])]=[float(x) for x in d[1:]]
 mg[f.stem]=a
def figure(i):
 a=V+mg['caucasian-male-young']+[.28,.15,.78,.26,.38,.1][i]*mg['universal-male-young-maxmuscle-averageweight']+[0,.47,0,.37,0,.51][i]*mg['universal-male-young-averagemuscle-minweight']
 a=a[:,[0,2,1]]*[1,-1,1]
 a[:,2]-=a[:13380,2].min()
 a*=1.8/a[:13380,2].max()
 a[:,0]*=[1,.94,1.05,.96,1.04,.96][i]
 return a
if __name__=='__main__':
 a=figure(0)
 for k,v in groups.items():
  if k.startswith('joint-') and not any(s in k for s in ['finger','toe','-r-','facial']):print(k,np.mean(a[np.unique(v)],axis=0).round(3))
 f=a[np.unique(groups['body'])]
 for z in np.arange(.05,1.8,.05):
  p=f[np.abs(f[:,2]-z)<.022]
  if len(p):
   q=p[np.abs(p[:,0])<.19]
   print(round(z,3),p.min(0).round(3),p.max(0).round(3),q[:,1].min().round(3) if len(q) else '')
