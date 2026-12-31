from pathlib import Path
import numpy as np, cv2 as cv, onnxruntime as rt,json
files=sorted(Path('../../Referinte/Distributie').glob('0*.png'))
net=rt.InferenceSession('Atelier/profil.onnx',providers=['CPUExecutionProvider'])
for i,n in enumerate(['Nicu','Matei','Purcar','Robi','Bora','Petrut']):
 x=[0,510,1025][i%3]
 c=cv.imread(str(files[i//3]))[:910,x:x+510,::-1]
 src,b,a=json.load(open('Date/'+n+'.json'))
 b,a=map(np.array,(b,a))
 raw=cv.imread(src)[:,:,::-1]
 q=cv.resize(c,(434,770)).astype(float)/255
 q=(q-[.485,.456,.406])/[.229,.224,.225]
 m=net.run(None,{'pixel_values':q.transpose(2,0,1)[None].astype('f')})[0][0]
 m=cv.resize(m,(510,910))
 def at(p):
  x,y=np.round(p[:2]).astype(int)
  return m[y,x]
 z=np.polyfit(np.array([at(p) for p in a]),a[:,2],1)
 base=at(a[1]);m=(m-base)*np.clip(z[0],-65,-10)+a[1,2]
 rgb=np.array([raw[int(y),int(x)] for x,y,_ in b])
 rgb1=np.array([c[int(y),int(x)] for x,y,_ in a])
 print(n,z.round(1),rgb.mean(0).round(),rgb1.mean(0).round())
 print((m[80:900:100,30:500:75]).round().astype(int).tolist())
 np.save('Date/'+n+'.npy',m)
