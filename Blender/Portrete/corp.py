exec(Path('base.py').read_text(encoding="UTF8").split("if __name__")[0])
def unit(a):return a/max(.000001,np.linalg.norm(a))
def basis(axis,b):
 x=unit(axis);z=unit(np.cross(x,b));return np.array([x,np.cross(z,x),z]).T
def rotax(v,deg):
 t=radians(deg);x,y,z=unit(v)
 G=np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
 return np.eye(3)+sin(t)*G+(1-cos(t))*(G@G)
W=json.load(open("Atelier/weights.json"))['weights']
def pose(i):
 a=figure(i);q=a.copy();joints={}
 for s in (-1,1):
  prefix='joint-'+('l-' if s==1 else 'r-')
  def jt(n):return a[np.unique(groups[prefix+n])].mean(0)
  adj='mixamorig:'+('Left' if s==1 else 'Right')
  def weight(n):
   rr=np.zeros(len(a))
   for k in W:
    if k==adj+n or (n=='Hand' and k.startswith(adj+n)):
     z=np.array(W[k]);rr[z[:,0].astype(int)]+=z[:,1]
   return rr[:,None]
  S,E,H=[jt(k) for k in ('shoulder','elbow','hand')]
  D=np.array([.271*s,-.15,.948]);forward=(.04*s,-.22,-1);thumb=(0,-1,.22);curl=24
  if i==0 and s==-1:D=np.array([-.235,-.229,1.027]);forward=(.33,-.43,-.9)
  if i==1 and s==1:D=np.array([.20,-.313,1.226]);forward=(-.48,-1,.5);thumb=(0,0,1);curl=68
  if i==1 and s==-1:D=np.array([-.193,-.320,1.205]);forward=(.62,-1,.04);thumb=(0,0,1);curl=46
  if i==2:D=np.array([s*.186,-.332,1.117]);forward=(-s*.47,-1,.19);thumb=(s,-.47,0);curl=14
  if i==3 and s==-1:D=np.array([-.32,-.295,1.235]);forward=(.14,-1,.16);thumb=(0,0,1);curl=59
  if i==4:D=np.array([s*.043,-.283,1.278]);forward=(-s*.23,-.04,1);thumb=(0,1,.04);curl=3
  if i==5 and s==1:D=np.array([.297,-.323,1.236]);forward=(-.18,-1,.1);thumb=(0,0,1);curl=63
  de=unit(D-S);l1=np.linalg.norm(E-S);l2=np.linalg.norm(H-E);L=np.linalg.norm(D-S)
  dis=(l1*l1+L*L-l2*l2)/2/L
  pole=np.array([s*.6,.9,-1])
  ee=S+de*dis+unit(pole-de*np.dot(pole,de))*sqrt(max(.0001,l1*l1-dis*dis))
  r1=basis(ee-S,np.array([0,-1,0]))@basis(E-S,np.array([0,-1,0])).T
  r2=basis(D-ee,np.array([s,0,.2]))@basis(H-E,np.array([s,0,.2])).T
  hdir=jt('finger-3-1')-H;up=jt('finger-2-1')-jt('finger-5-1')
  r3=basis(np.array(forward),np.array(thumb))@basis(hdir,up).T
  R=a.copy()
  for f,k in enumerate(['Thumb','Index','Middle','Ring','Pinky'],1):
   if f==1:continue
   for seg in (3,2,1):
    anchor=jt('finger-'+str(f)+'-'+str(seg))
    w=sum(weight('Hand'+k+str(o)) for o in range(seg,4))
    rot=rotax(up,-s*curl*(.74 if seg==3 else .85 if seg==1 else 1))
    R+=((R-anchor)@rot.T+anchor-R)*w
  q+=((a-S)@r1.T+S-a)*weight('Arm')+((a-E)@r2.T+ee-a)*weight('ForeArm')+((R-H)@r3.T+D-a)*weight('Hand')
  joints[s]=(S,ee,D)
  print(i,s,'elbow',ee.round(3),'hand',D,'fingers',[q[np.unique(groups[prefix+'finger-3-'+str(j)])].mean(0).round(3) for j in [1,4]],flush=True)
 return a,q,joints
