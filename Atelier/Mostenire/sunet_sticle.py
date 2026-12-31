"""One-shot serving cues. Cut points in seconds in the dry foley take."""
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly, butter, sosfilt
BASE=Path(__file__).parent
sr, take=wavfile.read(next((BASE/'Sunet').glob('*49.6*.wav')))
rate=24000
track=sosfilt(butter(2,70,fs=sr,btype='high',output='sos'),take.astype(float).mean(axis=1))
cuts=dict(pop=(.765,1.35),fizz=(1.5,2.95),berry=(3.13,3.98),gulp=(4.70,5.39),ice=(6.2,7.36),bass=(9.53,10.8),
 hiss=(11.1,12.36),water=(12.7,13.98),wood=(14.33,15.92),soda=(15.98,17.65),pour=(19.1,20.66),snap=(22.31,22.72),crush=(22.8,23.99),
 glug=(25.58,26.83),ring=(27.09,27.8),bell=(28.69,29.8),pot=(31.96,32.61),lid=(32.71,33.94),
 paper=(35.04,36.98),wolf=(37.48,39.16),air=(39.96,40.93),cup=(43.1,43.45),china=(43.61,44.39),foam=(44.6,46.),flask=(46.3,47.87))
# Leading gesture, pour, pitch and delay from first impact to flow for each brew.
mixes=[
 ('pop','glug',1.06,.12),('berry','gulp',.94,.26),('ice','water',1.1,.19),('gulp','berry',.78,.22),
 ('cup','pour',1.15,.12),('snap','crush',1.1,.07),('lid','bass',.92,.17),('pop','water',1.26,.15),
 ('ring','fizz',1.15,.06),('pot','gulp',.88,.18),('berry','soda',1.32,.19),('snap','water',.97,.09),
 ('crush','hiss',1.28,.16),('ring','ice',.85,.13),('berry','flask',.91,.15),('bell','glug',.93,.11),
 ('pot','berry',1.13,.14),('air','bell',1.24,.15),('lid','flask',.76,.18),('cup','foam',1.19,.06),
 ('pot','bass',.79,.11),('wood','glug',1.16,.21),('pour','ice',1.03,.18),('paper','pop',1.21,.23),
 ('ring','wolf',1.02,.08),('snap','soda',.84,.11),('pop','flask',.89,.14),('bell','bass',1.17,.08),
 ('wood','pour',.94,.26),('china','glug',1.14,.18),('lid','crush',.68,.22)]
out=BASE.parents[1]/'Sunete'/'Sticle'
out.mkdir(exist_ok=True)
def segment(key,speed):
    a,b=cuts[key]
    y=resample_poly(track[round(sr*a):round(sr*b)],100,round(sr/rate*100*speed))
    start=max(0,np.argmax(abs(y)>.13*abs(y).max())-220)
    y=y[start:]
    y[:90]*=np.linspace(0,1,90)
    y[-900:]*=np.linspace(1,0,900)
    return y/np.percentile(abs(y),99.7)
for i,(first,last,pitch,delay) in enumerate(mixes):
    dst=np.zeros(round(rate*(1.38 if i==24 else .85)))
    for key,sp,offset,level in [(first,pitch,0,.7),(last,1+(pitch-1)*.52,round(rate*delay),.47)]:
        src=segment(key,sp)[:len(dst)-offset]
        dst[offset:offset+len(src)]+=src*level
    dst[-3400:]*=np.linspace(1,0,3400)**2
    dst=np.tanh(dst*.112/np.sqrt(np.mean(dst**2)))
    wavfile.write(out/f'{i:02}.wav',rate,np.int16(dst*29600))
assert len({p.read_bytes() for p in out.glob('*.wav')})==31
