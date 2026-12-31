from pathlib import Path
exec(Path(__file__).with_name('atelier.py').read_text(encoding='UTF8'))
# Dimensions from the painted silhouettes, modelled about a vertical local axis.
sc.cycles.max_bounces=2
sc.cycles.use_denoising=False
sc.render.use_persistent_data=True
sc.cycles.use_adaptive_sampling=False
sc.render.threads_mode='FIXED'
sc.render.threads=10
names=['Țuică','Vișinată','Gin','Coacăzată','Tequila','Vodcă','Kamikaze','Bora','Bombardino','Gin roz','Vin roze','Șpriț','Limoncello','Lime Vodka','Afinată','Absint']
pal=['ba5d14','8a0615','0083ac','683410','329712','2c5da4','183fb9','37135e','441215','a52546','c8372f','b73709','e49c05','71a005','4d1f87','007f47']
offsets=[(255,228,200),(530,228,199),(788,228,202),(1060,228,197),(1316,228,199),(219,571,275),(479,571,211),(769,571,301),(1079,571,278),(1345,571,248),(168,900,257),(387,900,261),(615,900,251),(857,900,253),(1114,900,251),(1355,900,266)]
roots=[]
gold=shader('Aur șlefuit','f7b751',.23,.71,.18)
bronze=shader('Patină de bronz','9c511b',.35,.61,.11)
silver=shader('Argint','d7e5ff',.24,.74,.15)
green=shader('Codițe','5d8a19',.39,.24,.13)
deep=shader('Alamă arsă','48311b',.35,.5)
label=shader('Nume • alamă','edc181',.5,.1,.84)
ink=shader('Abanos','170e10',.44,.05,.04)
hot=shader('Scântei','ff8515',.29,0,4)
frost=shader('Arcuri','399fff',.25,0,4)
red=shader('Nimbul lui Bora','ff180c',.26,0,3.8)
def P(x,z,y=0):return ((x-C)*u,y*u,(B-z)*u)
def uv(vs):
 return [((C+x/u)/1536,1-(B-z/u)/1024) for x,y,z in vs]
def enamel(n,vs,fs,smooth=True,bev=0,mask=None,m=None):
 if m:return mesh(n,vs,fs,m,smooth=smooth,bevel=bev*u)
 return mesh(n,vs,fs,glaze,uv(vs),mask or [(1.,0,0,1)]*len(vs),smooth=smooth,bevel=bev*u)
def start(i):
 global C,B,u,glaze
 C,B,h=offsets[i]
 u=.286/h
 obj=root('%02d • %s'%(i+1,names[i]));roots.append(obj)
 obj.location=((i%5-2)*.436,0,(1.5-i//5)*.436-.126)
 obj['Model']=names[i];obj['Unitate']='metru';obj['Sursa email']='Pictură pe sticlă · proiecție frontală'
 glaze=uvmat('Email • '+names[i],art[2],pal[i],.26,.78)
 b=glaze.node_tree.nodes.get('Principled BSDF')
 inp(b,'Coat Weight',.23);inp(b,'Coat Roughness',.17);inp(b,'Metallic',.18)
def lat(n,A,x=None,d=0,k=48,ys=.76,power=1,twist=0,g=0,smooth=True,m=None,bev=.35):
 # A is the outer profile, measured from cork to base
 vs=[];fs=[];pig=[];x=C if x is None else x
 def sn(a):return copysign(abs(a)**power,a)
 for idx,(z,r) in enumerate(A):
  for j in range(k):
   t=2*pi*j/k+twist*(z-A[0][0])
   radius=r*(1+g*sin(6*t-(z-A[0][0])*.118))
   vs.append(P(x+radius*sn(sin(t)),z,d-radius*ys*sn(cos(t))))
   # The two flanks are made of tinted glass. The enamel repeats on the back.
   pigment=min(1.,.51+abs(cos(t))*1.78)
   pig.append((pigment,0,0,1))
  if idx:band(fs,(idx-1)*k,idx*k,k,True)
 fs+=[tuple(range(k)),tuple(reversed(range(len(vs)-k,len(vs))))]
 return enamel(n,vs,fs,smooth,bev,pig,m)
def knob(x,top,rx,h,d=0,n='Cabochon',k=24,m=None):
 return lat(n,[(top+h*(1-cos(pi*(j+.03)/12.06))/2,rx*sin(pi*(j+.03)/12.06)) for j in range(13)],x,d,k=k,ys=.9,smooth=k>12,m=m,bev=0)
def wire(n,pts,r=1.6,m=gold,close=False,curve=True):
 return path(n,[P(*a[:3])+tuple(a[3:]) for a in pts],m,r*u,close,bez=curve)
def band3(x,z,r,d=0,m=gold,t=1.55,ys=.76):
 return wire('Inel de gât',[(x+r*cos(a),z,d+ys*r*sin(a)) for a in np.arange(0,2*pi,.125)],t,m,True,False)
def relief(n,A,y,thick=6,facet=1,m=None,bev=.7):
 vs=[P(x,z,y) for x,z in A]+[P(x,z,y+thick) for x,z in A]
 l=len(A);fs=[]
 if sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(A,A[1:]+[A[0]]))>0:
  vs[:l]=vs[:l][::-1];vs[l:]=vs[l:][::-1]
 if facet:
  vs.append(P(sum(a[0] for a in A)/l,sum(a[1] for a in A)/l,y-facet))
  fs.extend([(j,(j+1)%l,l*2) for j in range(l)])
 else:fs.append(tuple(range(l)))
 fs.append(tuple(reversed(range(l,l*2))))
 band(fs,0,l,l,True)
 return enamel(n,vs,fs,False,bev,m=m)
def rim(n,A,y,m=gold,w=1.3,cur=False):return wire(n,[(x,z,y) for x,z in A],w,m,True,cur)
def leaf(x,z,x2,z2,w,y=-42,bend=0,m=None):
 dx=x2-x;dz=z2-z;r=hypot(dx,dz);a=-dz/r;b=dx/r
 pts=[(x,z)]
 for t in [.24,.46,.74,1,.74,.46,.24]:
  f=(w if len(pts)<4 else -w)*sin(t*pi)+bend*sin(t*pi)
  pts.append((x+t*dx+a*f,z+t*dz+b*f))
 return relief('Frunză',pts,y,2.4,2.1,m,.23)
def cap(x,z,r,h,k=10):
 return lat('Dop de cristal',[(z,r*.41),(z+h*.21,r*.95),(z+h*.36,r),(z+h*.88,r*.57),(z+h,r*.5)],x,k=k,smooth=False)
def ornament(x,z,r,m,d,g=8):
 wire('Rozetă',[(x+r*cos(a),z+r*sin(a),d) for a in np.arange(0,2*pi,.12)],1.2,m,True,False)
 for j in range(g):
  a=2*pi*j/g
  leaf(x+r*.86*cos(a),z+r*.86*sin(a),x+1.47*r*cos(a),z+1.47*r*sin(a),.215*r,d,m=m)
def burst(x,z,d,r=42):
 for j in range(24):
  a=2*pi*j/24;c=random.uniform(.38,1)*r
  wire('Scânteie',[(x,z,d,1.3),(x+c*cos(a),z+c*sin(a),d+random.uniform(-12,12),.04)],.83,hot,False,False)
start(0)
lat('Damigeană',[(32,19),(37,22),(55,18),(59,24),(66,23),(71,18),(90,19),(104,25),(136,51),(157,64),(180,70),(207,67),(223,59),(227,51)],254,k=56,ys=.93)
for z,r in [(61,23),(67,20),(79,20),(84,19)]:band3(255,z,r,t=1)
for j in range(8):
 z=179+j*6.2;r=70-(j*.9)**1.35
 wire('Împletitura de nuiele',[(254+(r+1.8*sin(16*a+j*pi))*cos(a),z+1.5*sin(16*a+pi*j),.94*(r+2.6*sin(16*a+j*pi))*sin(a)) for a in np.arange(0,2*pi,.032)],2.14,[bronze,gold,bronze][j%3],True,False)
for j in range(16):
 a=j*pi/8
 wire('Osier',[(254+r*cos(a),z,.94*r*sin(a)) for z,r in [(178,72),(201,70),(225,59)]],1.7,bronze)
for x,z in [(281,113),(314,124)]:
 wire('Codița prunei',[(273,82,-23),(x,103,-54),(x,z+7,-57)],1.6,bronze)
 knob(x,z,17.7,43,-55,'Prună')
leaf(275,86,335,111,7,-24,-6)
leaf(277,101,250,124,7,-38,3)
start(1)
for x in [484,574]:
 lat('Vișină • cristal tăiat',[(145,14),(150,33),(167,44),(184,47),(208,39),(221,26),(228,18)],x,k=12,ys=.93,twist=.012,smooth=False)
 wire('Gât verde',[(x,153,0,1.2),((x+530)/2,119,1,.88),(530,77,0,1.1)],5.4,green)
 band3(x,150,15,t=1.35)
cap(530,36,19,29)
lat('Guler dublu',[(62,16),(65,24),(70,23),(75,11),(82,8)])
band3(530,66,23,t=2.2)
start(2)
lat('Palatul de gheață',[(64,15),(69,21),(76,20),(89,17),(98,34),(120,35),(124,58),(145,60),(152,76),(157,81),(220,80),(227,75)],k=44,power=.28,ys=.6,smooth=False,bev=1.25)
cap(788,28,30,39,8)
band3(788,72,21,m=silver,t=2.3)
for sign in [-1,1]:
 for pts in [[(0,195),(4,181),(31,159),(43,136),(45,118)],[(30,158),(51,143),(58,125)],[(5,180),(17,163),(16,147)]]:
  wire('Coarne de cerb',[(788+sign*x,z,-54,1.4-i*.27) for i,(x,z) in enumerate(pts)],3,silver)
for x,z in [(782,191),(798,187),(772,208),(793,207),(811,206)]:knob(x,z,10.2,19,-58,'Boabe de ienupăr')
start(3)
glaze=shader('Rubin de coacăze','9d164f',.21,.32,.5)
lat('Coacăz',[(57,17),(98,21),(135,66),(175,77),(214,58),(224,44)],k=16,twist=.009,smooth=False)
lat('Dop',[(37,8),(44,23),(61,16)],m=gold)
for j in range(3):band3(C,63+9*j,21)
for s in [-1,1]:
 leaf(C,101,C+s*68,87,18,-32,-12,green)
 wire('Lujer',[(C,83,-24),(C+s*36,119,-48),(C+s*18,177,-64)],1.9)
for i in range(4):
 for j in range(4-i):
  knob(C+(j-(3-i)*.5)*22,112+i*22,12,23,-57-i*3,k=18,m=shader('Boabe',['521135','af0035','ea133b'][(i+j)%3],.24,.15,.4))
start(4)
lat('Agave',[(37,25),(42,28),(63,16),(75,17),(88,14),(130,23),(166,52),(226,49)],k=12,smooth=False)
for s in [-1,1]:
 for j,(x,z) in enumerate([(65,85),(105,115),(111,170)]):
  a=[(1316+s*10,225),(1316+s*x,z),(1316+s*55,226)]
  relief('Lamă de smarald',a,-31+j*6,39,17)
  wire('Punte',[(a[0][0],225,-33),(a[1][0],z,-32)],.95)
band3(1316,73,20)
ornament(1316,176,32,gold,-54,14)
knob(1316,147,30,60,-53,'Soarele din agave')
knob(1397,184,30,43,-42,'Lămâie verde')
start(5)
lat("Ciocan",[(457,84),(476,105),(552,105),(571,84)],ys=.53,power=.167,bev=1.6,smooth=False)
lat("Mâner",[(298,12),(306,28),(316,27),(330,19),(439,19),(449,31),(457,35)],ys=1)
for t in range(2):
 wire("Spirală",[(219+20*sin(a),332+a*5.7,20*cos(a)) for a in np.arange(0,18,.12)] if t==0 else [(219-20*sin(a),332+a*5.7,20*cos(a)) for a in np.arange(0,18,.12)],1.55,silver,False,False)
for z in [323,339,436,448]:band3(C,z,21,m=silver,ys=1)
A=[(219,466),(265,512),(219,560),(171,512)]
relief("Romb",A,-61,9,6)
rim('Rună',A,-64,silver,1.9)
for a in [-1,1]:
 wire('Fulger',[(C+a*x,y,-12) for x,y in [(56,456),(73,426),(67,429),(88,402),(83,401),(105,359)]],1.22,frost,False,False)
start(6)
lat("Cer",[(387,15),(402,14),(437,15),(476,46),(507,68),(566,38)],k=9,smooth=False)
cap(484,369,20,19)
for z in [394,414]:band3(484,z,20)
for A in [[(361,431),(400,394),(449,569),(432,567),(392,410)],[(454,510),(592,371),(515,561),(454,570)],[(423,497),(494,455),(575,502),(485,479),(453,569)],[(428,566),(516,565),(458,509)]]:
 relief('Cocor',A,-39,45,19,bev=.1)
 rim('Cant',A,-45,silver,.78)
start(7)
lat('Inima lui Bora',[(351,26),(384,23),(399,36),(421,82),(455,129),(488,154),(540,132),(569,103)],k=16,ys=.58,smooth=False,twist=.003)
A=[(769,273),(806,311),(798,337),(783,347),(751,347),(734,333),(732,311)]
relief("As",A,-17,35,3)
rim("Aur",A,-19,gold,2,True)
for z in [352,365]:band3(769,z,28,t=2.8)
for s in [-1,1]:
 for pa in [[(0,391),(22,421),(72,469),(80,506),(57,535),(30,530),(13,542),(0,566)],[(5,566),(37,568)],[(18,541),(67,537),(91,506),(86,481)]]:
  wire("Pică",[(769+s*x,z,-73 if z<561 else -69) for x,z in pa],2.65)
 relief('Rugă',[(769+s*x,z) for x,z in [(85,437),(112,422),(100,400),(92,371),(80,356),(82,393),(71,375),(71,407)]],-28,13,4)
for j in range(3):
 wire("Vârtej",[(C+a*cos(a*.144+j*2*pi/3),492+.72*a*sin(a*.144+j*2*pi/3),-89,1.6-a/33) for a in range(2,52,2)],1.28,shader("Suflu","d090ff",.2,.1,2))
wire("Eclipsă",[(C+145*cos(i),424+145*sin(i),44) for i in np.arange(0,2*pi,.05)],1.1,red,True,False)
start(8)
lat("Jar",[(400,22),(408,25),(429,30),(437,39),(449,61),(482,81),(511,84),(548,73),(570,52)],k=32,ys=.94)
wire("Fitil",[(1076,402,0),(1088,375,0),(1138,356,0)],6,bronze)
for z in [404,431,438]:band3(1079,z,22 if z==404 else 36)
burst(1138,356,-10)
start(9)
A=[(1344,571),(1273,504),(1246,458),(1252,422),(1275,407),(1312,404),(1345,424),(1379,404),(1414,409),(1444,436),(1443,467),(1424,503),(1363,559)]
relief('Inimă',A,-20,52,32,bev=2)
rim("Filigran",A,-24,gold,2.1,True)
lat("Parfum",[(370,19),(400,18),(413,41),(436,30)],d=7)
cap(1345,334,30,39)
for i in range(9):
 a=i*2*pi/9
 leaf(1345,468,1345+44*cos(a),468+41*sin(a),11,-55,4)
knob(1345,449,25,40,-54)
start(10)
lat('Vie',[(695,19),(710,14),(754,14),(786,31),(812,56),(846,62),(875,53),(899,36)])
wire("Lujer",[(124,864,-28),(169,830,-53),(211,781,-21)],2.1)
for x,z in [(183,689),(153,687),(169,678),(169,704)]:knob(x,z-9,9,18,-15)
for x,z in [(141,654),(180,644),(201,675)]:leaf(166,676,x,z,7,-24,m=gold)
band3(C,699,17)
start(11)
lat("Sifon",[(651,9),(685,15),(712,18),(737,23)]+[(740+t,30+31*sin(t*pi/164)**.67) for t in range(0,161,4)],g=.07,ys=.94)
for s in [-1,1]:wire("Pompă",[(387,667,0),(387+s*33,675,0),(387+s*55,699,0)],4.2)
for z in [686,710]:band3(387,z,22)
for j in range(3):
 wire("Spumă",[(387+(31+31*sin(t*pi/164)**.67)*cos(t*.053+j*2*pi/3),740+t,.94*(31+31*sin(t*pi/164)**.67)*sin(t*.053+j*2*pi/3)) for t in range(1,161,3)],1.45,gold,False,False)
start(12)
lat("Lămâie",[(692,17),(720,15),(735,39),(758,59),(796,71),(835,68),(875,45),(900,15)],g=.039)
knob(615,654,22,39)
for z in [672,694]:band3(C,z,20)
for x,z,b in [(517,738,18),(523,788,14),(703,733,-12),(711,754,-8)]:leaf(611,718,x,z,13,-24,b)
for j in range(5):leaf(636,728,636+24*cos(1.257*j),728+22*sin(1.257*j),7,-38)
start(13)
lat("Cristal",[(696,18),(724,18),(739,60),(889,78),(899,72)],ys=.66,power=.185,smooth=False)
cap(857,652,35,43,8)
for z in [698,716]:band3(C,z,20)
A=[(797,740),(857,769),(916,738),(895,813),(921,882),(858,853),(797,884),(818,815)]
rim("Stea",A,-56,silver,2)
knob(856,775,38,77,-50)
start(14)
lat("Pădure",[(695,18),(728,19),(742,46),(775,70),(816,84),(854,73),(883,55),(900,35)])
knob(1113,653,21,39)
band3(C,695,22)
for x,z in [(1032,700),(997,790),(1057,776)]:leaf(1099,742,x,z,11,-46,6)
for x,z in [(1077,738),(1106,741),(1133,745),(1099,767),(1084,790),(1121,780)]:knob(x,z,12,23,-59)
wire("Broderie",[(1114+78*cos(a),815+81*sin(a),-28) for a in np.arange(0,2*pi,.08)],1.5,gold,True,False)
start(15)
lat("Felină",[(662,8),(676,21),(707,17),(721,54),(739,63),(848,46),(869,32),(884,33),(899,53)],k=10,smooth=False)
cap(1354,638,12,26)
for z,r in [(678,25),(708,22),(865,37),(894,49)]:band3(C,z,r)
for s in [-1,1]:
 wire("Suport",[(1355+s*x,z,-21) for x,z in [(35,862),(57,838),(65,868),(91,892)]],3)
 for w,h in [(74,728),(43,772)]:
  leaf(1355,747,1355+s*w,h,11,-53,7)
knob(1354,730,6,40,-57)
# Four hand-cut decanters. Opaque jewelled bodies with dark recesses and
# bright metal ribs so the silhouette still reads in the cellar.
porcelain=shader('Email săsesc','fff1cd',.24,.05,.17)
cork=shader('Plută de stejar','a06137',.71)
for i,shade in enumerate(['691334','0d4375','a84913','075644']):
 names.append(['Cornată','Pălincă de lună','Mied','Socată'][i])
 pal.append(shade);offsets.append((0,260,260));start(i+16)
 glaze=shader(names[-1],shade,.17,.27,.15)
 gem=shader('Licăr', ['df243c','80d7fb','f8a320','8cd574'][i],.17,.23,.49)
 trim=silver if i==1 else gold
 shapes=[
 [(34,17),(80,16),(90,22),(100,40),(120,60),(152,76),(181,79),(203,72),(226,55),(243,42),(254,45)],
 [(34,17),(69,16),(83,27),(98,61),(118,80),(146,94),(179,93),(205,83),(226,69),(245,47),(254,54)],
 [(34,17),(63,17),(76,37),(91,58),(112,69),(149,78),(195,81),(223,76),(241,62),(254,63)],
 [(34,17),(85,15),(108,26),(137,51),(172,67),(197,69),(218,61),(244,36),(254,40)]]
 body=shapes[i]
 ys=[.78,.41,.83,.76][i]
 lat('Sticlă suflată',body,k=48,ys=ys,g=.026 if i!=1 else .006,m=glaze)
 foot=body[-1][1]
 lat('Picior',[(246,foot-3),(250,foot+2),(257,foot+3),(260,foot)],ys=ys,m=bronze)
 band3(0,254,foot+3,m=trim,t=1.5,ys=ys)
 for j in range(12):
  a=j*pi/6
  wire('Filigran',[(r*sin(a),z,-r*ys*cos(a)) for z,r in body[2:]],1.24,trim,False,False)
 for z,r in body[2:4]:band3(0,z,r+1,m=trim,t=1.7,ys=ys)
 if i==0:
  for s in [-1,1]:
   wire("Ramură",[(0,227,-64),(s*45,198,-64),(s*54,143,-64),(s*30,116,-58)],2.1,trim)
   leaf(0,139,s*41,107,11,-63,9,green)
  for j in range(4):
   for k in range(4-j):
    knob((k-(3-j)*.5)*18,140+j*19,9.3,24,-65,m=gem)
 elif i==1:
  wire('Semilună',[(-1+65*cos(a),165+66*sin(a),-42,abs(sin((a-.74)*.86))*2+.14) for a in np.arange(.83,5.25,.085)],6.8,gem,False,False)
  ornament(17,154,18,silver,-46)
  knob(17,140,12,27,-47,m=gold)
  for x,z in [(36,198),(55,167),(-13,121),(-22,183)]:knob(x,z,3,7,-46,m=porcelain)
 elif i==2:
  for j in range(5):band3(0,119+24*j,[72,78,81,82,80][j],m=bronze,t=2,ys=ys)
  for x,y in [(0,162),(-30,179),(30,179),(0,196),(-30,145),(30,145),(0,128)]:
   cell=[(x+19.7*cos(a*pi/3),y+19.7*sin(a*pi/3)) for a in range(6)]
   relief('Chihlimbar',cell,-69,5,4,m=gem)
   rim('Fagure',cell,-70,trim,1.52)
 else:
  for s in [-1,1]:
   wire('Toartă',[(s*15,71),(s*49,64),(s*76,102),(s*59,149)],3.3,trim)
   leaf(0,188,s*44,141,12,-52,9,gem)
   leaf(0,186,s*49,211,12,-53,7,green)
  for x,z in [(0,149),(-29,184),(23,187)]:
   for j in range(6):
    a=j*pi/3
    leaf(x,z,x+24*cos(a),z+24*sin(a),6,-60,m=porcelain)
   knob(x,z-7,7,14,-63,m=trim)
 lat('Dop',[(14,15),(16,17),(36,15),(46,13)],m=cork)
 lat("Montură",[(31,21),(37,23),(45,18),(50,19)],k=32,m=trim)
 for j in [32,43,58]:band3(0,j,21 if j!=58 else 17,m=trim,t=1.8)
 lat('Sigiliu',[(2,6),(7,16),(13,19),(20,13)],k=12,m=gem,smooth=False)
 band3(0,17,17,m=trim,t=2)
font=bpy.data.fonts.load('C:/Windows/Fonts/georgiab.ttf')
font.pack()
# Ian, square cut amber bottle with raised typography and brass inlay
names.append('Băutura lui Ian');pal.append('a44009');offsets.append((0,260,260));start(20)
roots[-1].location=(1.34,0,-.139)
glaze=shader('Chihlimbar de stejar','a43b07',.15,.37,.31)
whisky=shader('Aur de butoi','fe8117',.18,.38,.54)
lat('Sticlă',[(19,18),(43,18),(50,20),(71,19),(84,29),(92,59),(101,65),(244,65),(257,61)],ys=.72,power=.22,k=48,smooth=False,bev=1.6)
lat('Dop',[(0,20),(4,22),(32,22),(35,20)],m=ink,ys=1,g=.052)
for z in [4,27,34,52,75]:band3(C,z,22,t=1.4,m=gold,ys=.98)
for z in [107,235,248,255]:lat('Profil',[(z,65),(z+3,65)],ys=.73,power=.22,m=whisky)
A=[(-58,125),(-36,125),(-24,117),(24,117),(36,125),(58,125),(58,222),(25,222),(18,229),(-18,229),(-25,222),(-58,222)]
relief('Etichetă',A,-49,5,0,ink)
rim('Contur',A,-50,gold,1.3)
for t,z,sz in [('BĂUTURA LUI',140,11),('IAN',166,40),('WHISKEY',192,13),('•  STEJAR  •',211,9)]:
 d=bpy.data.curves.new(t,'FONT');d.font=font;d.body=t;d.align_x='CENTER';d.align_y='CENTER';d.size=sz*u;d.extrude=u*.5
 o=put(bpy.data.objects.new(t,d),label);o.location=P(0,z,-51);o.rotation_euler.x=pi/2
for s in [-1,1]:
 wire('Spic',[(s*45,215,-51),(s*51,172,-51),(s*46,132,-51)],1,gold)
 for j in range(5):leaf(s*49,151+j*10,s*41,139+j*10,2,-51,m=gold)
for j in range(10):
 a=j*.55
 knob(75*(-1)**j,82+16*j,1.3,3,-23*sin(a),m=hot)
studio(1.3)
pointcam(0,0,.014,2.18)
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.028,.012,.024,1)
for ob,txt in zip(roots,names):
 d=bpy.data.curves.new(txt,'FONT')
 d.font=font;d.body=txt.upper();d.align_x='CENTER';d.align_y='CENTER';d.size=.032
 lab=put(bpy.data.objects.new(txt,d),label)
 lab.location=ob.location+Vector((0,0,-.045));lab.rotation_euler.x=pi/2
if 'bolta' in args:
 save('Rezerva')
elif 'final' in args:
 pointcam(.235,0,.014,2.71)
 save('Pivnita-Noua')
 pointcam(0,0,.014,2.18)
 render('Randari/Colectie',2560,2048,5)
 pointcam(1.34,0,-.013,.42,0,4)
 render('Randari/Ian',1024,1024,12)
 for ob in roots:ob.rotation_euler.z=.59
 pointcam(0,0,.014,2.18)
 render('Randari/Profil',1600,1280,2)
else:render('Atelier/lot',1000,800,2)
if 'final' not in args and 'bolta' not in args:sys.exit(0)
# Export separate root meshes for the Godot shelf. Preserve save-game IDs.
order=[0,1,2,3,4,11,5,6,9,13,7,8,10,12,14,15,16,17,18,19,20]
for m in list(bpy.data.materials):
 if not m.name.startswith('Email • '):continue
 b,N,L=graph(m)
 node=next(o for o in m.node_tree.nodes if o.type=='TEX_IMAGE')
 L(node,b,0,'Base Color');L(node,b,0,'Emission Color');inp(b,'Emission Strength',.41)
def select(ls):
 bpy.ops.object.select_all(action='DESELECT')
 for o in ls:o.select_set(True)
 bpy.context.view_layer.objects.active=ls[0]
items=[]
for i,ob in enumerate(roots):
 ob.rotation_euler.z=0;ob.location=(0,0,0)
 ch=list(ob.children)
 select(ch)
 bpy.ops.object.convert(target='MESH')
 ch=list(ob.children)
 for g in ch:
  for a in list(g.data.color_attributes):g.data.color_attributes.remove(a)
 select(ch)
 bpy.ops.object.join()
 b=bpy.context.object
 b.parent=None;b.name='Flacon_%02d'%order[i];items.append(b)
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
 b.location=((i%5-2)*.436,0,(3-i//5)*.436)
select(items)
bpy.ops.export_scene.gltf(filepath=str(wd.parent.parent/'Recuzita'/'Pivnita.glb'),export_format='GLB',use_selection=True,export_animations=False,export_apply=True,export_yup=True)
print('EXPORT OK',flush=True)
