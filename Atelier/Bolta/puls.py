# Extract timing only from the local band recordings. The animation uses file time.
from pathlib import Path
import numpy as np, soundfile as sf, json, re
from scipy.signal import correlate, resample_poly, find_peaks
t=np.arange(17280)/48000.
def thud(t,f):
 a=np.maximum(0,t)
 return np.exp(-a*27)*(1-np.exp(-a*400))*np.sin(2*np.pi*(f*a-60*a*a))
x=thud(t,70)+.68*thud(t-.149,86)+.24*thud(t,123)
sf.write('Sunete/Puls.wav',.91*x/np.max(np.abs(x)),48000,subtype='PCM_16')
tunes=re.search('const TUNES=(.*)',Path("Han/han.gd").read_text('utf8')).group(1)
timing={}
for name in set(json.loads(tunes)+['Platesc']):
 y,sr=sf.read('Sunete/'+name+'.ogg',dtype='float32',always_2d=True)
 mono=resample_poly(y.mean(axis=1),8000,sr)
 bins=np.lib.stride_tricks.sliding_window_view(mono,512)[::80]
 s=np.log1p(np.abs(np.fft.rfft(bins*np.hanning(512),axis=1))*5)
 flux=np.maximum(0,np.diff(s,axis=0))
 a=flux[:,:15].mean(axis=1)*.52+flux[:,15:].mean(axis=1)
 c=correlate(a-a.mean(),a-a.mean(),mode='full',method='fft')[len(a)-1:]
 lag=max(range(32,76),key=lambda j:c[j]+.56*c[j*2]+.32*c[j*3])
 edges=find_peaks(a,distance=int(lag*.65),prominence=np.percentile(a,55)*.34)[0]
 grid=np.arange(lag)
 start=max(grid,key=lambda x:a[x::lag].mean())
 beats=[start]
 while beats[-1]+lag<len(a):
  goal=beats[-1]+lag
  near=edges[abs(edges-goal)<lag*.175]
  beats.append(round(goal*.32+near[np.argmax(a[near])]*.68) if len(near) else goal)
 timing[name]=[int(i+3) for i in beats]
 print(name,round(6000/lag),len(beats))
Path('Han/Ritm.json').write_text(json.dumps(timing,sort_keys=True,separators=(',',':')),'utf8')
