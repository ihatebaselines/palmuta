from pathlib import Path
import numpy as np
import soundfile as sf
src=Path(__file__).parent
# Extract short independent steps for real movement and two longer
# off-trail cues. Retain the stereo wind bed, spatialize the rest in 3D.
clips = {
    'Somes': ('Somes',0,None), 'Lemn': ('Scandura',.0,.38),
    'Hoia': ('Hoia',0,None), 'Ramuri': ('Ramuri',0,None),
    'PasA': ('Frunze',.14,.79), 'PasB': ('Frunze',1.09,1.71),
    'PasC': ('Frunze',2.73,3.38), 'PasD': ('Frunze',6.01,6.6),
    'Pereche': ('Frunze',5.09,6.67), 'Goana': ('Fosnet',.34,2.95),
}
for name,(original,start,stop) in clips.items():
    assert (src/(original+'.dat')).exists()
    x,sr=sf.read(src/(original+'.wav'),dtype='float32')
    x=x[round(start*sr):round(stop*sr) if stop else None]
    if name in ['Hoia','Somes']:
        n=sr*2
        w=np.linspace(0,np.pi/2,n)[:,None]
        x=np.concatenate((x[n:-n],x[-n:]*np.cos(w)+x[:n]*np.sin(w)))
    else:
        x=x.mean(axis=1)
        n=sr//40
        x[:n]*=np.linspace(0,1,n)
        x[-n:]*=np.linspace(1,0,n)
    rms=np.mean(x*x)**.5
    x*=min(.85/abs(x).max(),.14/rms)
    dst=Path('Han/Codru')/(name+'.ogg')
    if dst.exists() and dst.stat().st_mtime>=(src/(original+'.wav')).stat().st_mtime: continue
    import subprocess
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(sr),'-ac',str(1 if x.ndim==1 else 2),'-i','pipe:0','-c:a','libvorbis','-q:a','5',str(dst)],input=x.astype('<f4').tobytes(),check=True)
    check,_=sf.read(dst)
    print(name,len(check)/sr,np.mean(check*check)**.5,abs(check).max())
