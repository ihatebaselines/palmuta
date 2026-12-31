from pathlib import Path
import numpy as np, soundfile as sf, subprocess as sp, json, html, sys
src=Path(__file__).parent
out=Path('Preview/Seri')
items=json.loads((src/'album.json').read_text('utf-8'))
rows=[]
def entry(name,title,artist):
    rows.append(f'<section><small>{len(rows)+1:02d} &nbsp; ◆ &nbsp; {html.escape(artist)}</small><h2>{html.escape(title)}</h2><audio controls preload="none" src="{name}.mp3"></audio><p><a download href="{name}.wav">WAV</a> · <a download href="{name}.mp3">MP3</a></p></section>')
for name,title,dur,artist in items:
    wav=src/(name+'.wav')
    if sys.argv[1:] and name not in sys.argv[1:]:
        assert (out/(name+'.mp3')).exists()
        entry(name,title,artist)
        continue
    if not wav.exists() or not wav.with_suffix('.dat').exists():continue
    dest=out/(name+'.wav')
    ogg=Path('Sunete')/(name+'.ogg')
    mp3=out/(name+'.mp3')
    # Keep breaths and cadences but remove long dropouts before mastering.
    x,sr=sf.read(wav,dtype='float32',always_2d=True)
    env=(x.reshape(-1,sr//20,2)**2).mean((1,2))**.5
    cuts=np.flatnonzero(np.diff(np.r_[False,env<.0005,False])).reshape(-1,2)
    for a,b in ([] if name=='Lumina' else cuts[::-1]):
        pad=2 if a==0 or b==len(env) else 6
        if b-a>pad*2:
            x=np.concatenate((x[:(a+pad)*sr//20],x[(b-pad)*sr//20:]))
    if name in ['Sarba','PeLoc']:
        # The dance continues right to the cut. Let the band recede over the last phrase.
        end=round(3.4*sr)
        x[-end:]*=np.cos(np.linspace(0,np.pi/2,end))[:,None]**1.5
        wav=src/(name+'-edit.wav')
        sf.write(wav,x,sr)
    if name=='Urma':
        # The shortest walk lasts under a minute. Introduce the fiddle
        # and a few dulcimer notes there too, in the gaps of the doina.
        raw=x.copy()
        for start,a,b,level in [(1,93,105,.85),(14,109,115,.39),(27,93,105,.75),(34,66,79,.62),(69,93,105,.69),(86,109,115,.35)]:
            answer=raw[a*sr:b*sr].copy()
            ramp=np.sin(np.linspace(0,np.pi/2,sr))[:,None]**2
            answer[:sr]*=ramp
            answer[-sr:]*=ramp[::-1]
            x[start*sr:start*sr+len(answer)]+=answer*level
        wav=src/'Urma-edit.wav'
        sf.write(wav,x,sr)
    if name in ['Furat','Herceg'] and (not (src/(name+'-edit.wav')).exists() or wav.stat().st_mtime>(src/(name+'-edit.wav')).stat().st_mtime):
        from scipy.signal import resample_poly
        # The dancers come back in after the break. Reprise from this take only.
        if name=='Furat':
            tail=resample_poly(x[int(27*sr):int(64.5*sr)],25,28,axis=0)
            x=x[:int(81*sr)]
        else:
            tail=resample_poly(x[int(43.1*sr):int(58*sr)],10,13,axis=0)
            tail=np.concatenate([tail,resample_poly(x[int(43.1*sr):int(58*sr)],2,3,axis=0)])
        overlap=sr//3
        t=np.linspace(0,np.pi/2,overlap)[:,None]
        x=np.concatenate([x[:-overlap],x[-overlap:]*np.cos(t)+tail[:overlap]*np.sin(t),tail[overlap:]])
    elif name in ['Furat','Herceg']:
        wav=src/(name+'-edit.wav')
        x,sr=sf.read(wav,dtype='float32')
        dur=len(x)/sr
    if len(x)!=dur*sr:
        print("Trim",name,round(dur-len(x)/sr,2),flush=True)
        wav=src/(name+'-edit.wav')
        if not wav.exists() or name in ["Furat","Herceg"]:sf.write(wav,x,sr)
        dur=len(x)/sr
    if not dest.exists() or wav.stat().st_mtime>dest.stat().st_mtime:
        sp.run(['ffmpeg','-v','error','-y','-i',str(wav),'-af','loudnorm=I=-16:LRA=10:TP=-2,afade=t=in:d=0.012,afade=t=out:st='+str(dur-.09)+':d=.089'.replace('=.','=0.'),'-ar','48000','-ac','2',str(dest)],check=True)
    for target,codec in [(ogg,'libvorbis'),(mp3,'libmp3lame')]:
        if not target.exists() or target.stat().st_mtime<dest.stat().st_mtime:
            sp.run(['ffmpeg','-v','error','-y','-i',str(dest),'-metadata','title='+title,'-metadata','artist='+artist,'-metadata','album=Pălmuța · A doua seară','-c:a',codec,'-q:a','5' if target==ogg else '2',str(target)],check=True)
    stats=[]
    for f in [wav,dest,ogg,mp3]:
        x,sr=sf.read(f,dtype='float32',always_2d=True)
        assert abs(len(x)/sr-dur)<.1 and np.isfinite(x).all() and len(x)>0,f
        rms=(x[:len(x)//sr*sr].reshape(-1,sr,2)**2).mean((1,2))**.5
        peak=abs(x).max()
        stats.append('%.2f/%.3f/%d'%(peak,np.mean(rms),sum(rms<.0005)))
        assert np.mean(rms)>.001 and sum(rms<.0005)<2,f
    print(name,dur,*stats,flush=True)
    entry(name,title,artist)
page="""<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Pălmuța · A doua seară</title><style>body{background:#201816;color:#ffdca5;font-family:Georgia,serif;max-width:1120px;margin:6vh auto;padding:0 3vw}h1{text-align:center;font-size:clamp(2rem,4vw,4rem);font-weight:normal}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(300px,100%),1fr));gap:20px}section{display:flex;flex-direction:column;background:#fff0d3;color:#13294a;border:4px double #b6986a;padding:24px}audio{width:100%;margin-top:auto}small,a{color:#8e2419}small{font-weight:bold;letter-spacing:1px;text-transform:uppercase}p{margin-bottom:0}a{padding:9px}</style><h1>Pălmuța · A doua seară</h1><main>"""+''.join(rows)+"""</main><script>let all=[...document.querySelectorAll('audio')];all.forEach((a,i)=>{a.onplay=()=>all.forEach(b=>{if(a!==b)b.pause()});a.onended=()=>all[(i+1)%all.length].play()})</script>"""
(out/'Album.html').write_text(page,encoding='utf-8')
print(len(rows),'tracks')
