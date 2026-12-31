import faulthandler
faulthandler.dump_traceback_later(12,repeat=True)
from pathlib import Path
exec(Path(__file__).with_name('actori.py').read_text(encoding="UTF8"))
roots=[]
for i,name in enumerate(names):
 print(name,flush=True)
 off=[0,510,1025][i%3];plate=art[i//3]
 source,fr,ar=json.load(open('Date/'+name+'.json'))
 field=np.load('Date/'+name+'.npy')
 u=[.00070,.00077,.00072,.00081,.00072,.00081][i]
 ob=root(name);ob.scale=(1,1,1);roots.append(ob)
 skin=uvmat('Piele',plate,sk[i])
 hair=bump(uvmat('Păr',plate,hc[i],.42),410,.0004)
 cloth=bump(uvmat('Veșmânt',plate,['5d3324','211c1e','35211a','925e32','171218','433123'][i],.7,.45),620,.0006,.4)
 head()
 profile('Păr • calotă',hairs[i],hair,88,4,.26)
 for e in [[(191,234,32,1.08)],[(85,244,54,1.08),(293,212,83,1.03)],[(207,178,109,.78),(402,243,79,1.07)],[],[(364,268,67,.94)],[]][i]:ear(*e)
 profile('Croială',torsos[i],cloth,140,6,.60,fade=True,exp=.40)
 if Path('detalii.py').exists():exec(Path('detalii.py').read_text(encoding="UTF8"))
for i,r in enumerate(roots):
 r.location=((i%3-1)*.54,0,(.5-i//3)*.755)
faulthandler.cancel_dump_traceback_later()
studio()
board('Distribuție I',art[0],0,.38,.38,1.15)
board('Distribuție II',art[1],0,.38,-.38,1.15)
pointcam(0,0,0,1.8)
if 'test' in args:render('Atelier/lot',1200,1020,3)
if 'final' in args:
 for i,r in enumerate(roots):
  pointcam(r.location.x,0,r.location.z+.025,.694)
  render('Randari/'+names[i],810,1050,8)
  pointcam(r.location.x,0,r.location.z+.108,.49,[-24,22,22,24,24,-22][i],4)
  render('Randari/'+names[i]+'-unghi',540,630,6)
 pointcam(0,0,0,1.8)
 render('Randari/Distributie',1920,1660,6)
 save('Oaspetii')
