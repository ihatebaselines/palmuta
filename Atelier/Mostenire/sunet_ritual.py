"""Assemble the four original takes and export separate music and foley buses."""
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly
import subprocess

base = Path(__file__).resolve().parent
sound = base / 'Sunet'
game = base.parents[1] / 'Sunete'
rate = 48000
foley = np.zeros((round(2.90*rate),2))
music = np.zeros_like(foley)
def add(dest, duration, start, offset, gain, speed=100, length=3, pan=0, tail=.07):
    sr, samples = wavfile.read(next(sound.glob('music-'+duration+'s-*.wav')))
    assert sr==rate
    samples = samples[int(offset*rate):].astype(float)
    samples /= np.abs(samples).max()
    samples = resample_poly(samples,100,speed,axis=0)
    pos = round(start*rate)
    samples = samples[:min(round(length*rate),len(dest)-pos)]
    ramp = np.clip(np.minimum(np.arange(len(samples))/(.003*rate),np.arange(len(samples))[::-1]/(tail*rate)),0,1)
    dest[pos:pos+len(samples)]+=samples*ramp[:,None]*gain*np.array([1-pan,1+pan])
def write(dest, array):
    assert np.abs(array).max()<1.0, np.abs(array).max()
    wavfile.write(dest, rate, (array*32760).astype(np.int16))
add(foley,'2.7',0,.19,.32,pan=-.08)
add(foley,'1.7',.32,.19,.56,pan=.07)
add(foley,'0.8',1.985,0,.69)
# The recorded hammered chord answers itself on the downbeat of the stamp.
add(music,'2.9',.09,.12,.43,100,1.52,-.09,.57)
add(music,'2.9',1.53,.14,.24,150,.36,.15,.19)
add(music,'2.9',1.71,.14,.28,200,.39,-.14,.17)
add(music,'2.9',1.96,.14,.48,100,1,0,.29)
write(game/'RitualFoc.wav',foley)
write(game/'RitualTambal.wav',music)
write(base/'Ritual.wav',foley+music*.74)
subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(base/'Ritual.wav'),'-q:a','2',str(base/'Ritual.mp3')],check=True)
