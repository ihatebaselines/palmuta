"""Accent the actual attacks in each performance, including tempo changes."""
import numpy as np,soundfile as sf
from scipy.signal import find_peaks,resample_poly
from pathlib import Path
src=Path(__file__).parent
hits,r=sf.read(src/'Tambur.wav',dtype='float32')
def pick(at,length):
    y=hits[int(at*r):int((at+length)*r)].copy()
    y[-1600:]*=np.linspace(1.,0.,1600)[:,None]
    y[:124]*=np.linspace(0.,1.,124)[:,None]
    return y
kit=[pick(0,.224),pick(.244,.235),pick(.738,.219),pick(8.232,.244)]
names=[["Fierar","Zale","Nicovala","Potcoava"],["Cojoc","Cerdac","Latra","Berbec"],["Scantei","Fugar","Furat","Felinare"],["Craii","Sarba","Ultimul","Jar"],["Hangiu0","HangiuJoc","Comanda","Hangiu1"],["Pivnita","Spuma","Datoria"],["Cipri","Pinten","Herceg"],["Trei","Rocada"],["Datoria","Viitura","Pivnita"]]
for who,row in enumerate(names):
    for name in row:
        path=Path("Sunete")/(name+'.ogg')
        if not path.exists(): continue
        target=Path("Sunete")/("Ritm"+name+'.ogg')
        if target.exists() and target.stat().st_size>10000 and target.stat().st_mtime>path.stat().st_mtime:
            try:
                if abs(sf.info(target).duration-sf.info(path).duration)<.02:continue
            except Exception: pass
        x,s=sf.read(path,dtype='float32',always_2d=True)
        a=resample_poly(x.mean(1),8000,s)
        spec=np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(a,320)[::80]*np.hanning(320)))
        flux=np.maximum(0,np.diff(np.log1p(3*spec),axis=0))
        beats=.51*flux[:,:8].mean(1)+.32*flux[:,8:46].mean(1)+.17*flux[:,46:].mean(1)
        idx=find_peaks(beats,distance=[18,21,17,17,21,26,18,23,19][who],height=np.percentile(beats,62),prominence=np.mean(beats)*.41)[0]
        layer=np.zeros((round(len(x)*r/s),2),dtype=np.float32)
        strong=np.percentile(beats[idx],63)
        for k,t in enumerate(idx):
            start=int((t*.01+.024)*r)
            drum=0 if beats[t]>strong else [1,2,1,3,2,1,3,1][(k+who)%8]
            clip=kit[drum][:len(layer)-start]
            layer[start:start+len(clip)]+=clip*min(1.25,beats[t]/strong)
        layer*=.85/max(.001,np.max(abs(layer)))
        import subprocess
        subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(r),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',str(target)],input=layer.tobytes(),check=True)
        print(name,len(idx),round(float(np.std(layer)),3),flush=True)
