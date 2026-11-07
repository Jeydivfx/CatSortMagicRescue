"""Original combo/star SFX. Meow signature is triggered separately only for x10."""
from pathlib import Path
import wave
import numpy as np
SR=44100
folder=Path(__file__).resolve().parents[1]/"assets/audio/sfx_v2"
rng=np.random.default_rng(284)
def save(name,x):
    x*=np.minimum(np.arange(len(x))[::-1]/int(SR*.08),1)
    peak=np.max(abs(x))
    if peak>.55:x*=.55/peak
    with wave.open(str(folder/(name+".wav")),"wb") as w:
        w.setparams((1,2,SR,0,"NONE","not compressed"));w.writeframes((x*32767).astype("<i2").tobytes())
def bell(x,start,f,gain,decay=10):
    t=np.arange(len(x))/SR-start;q=np.maximum(t,0)
    env=np.where(t>=0,np.minimum(q/.007,1)*np.exp(-q*decay),0)
    x[:]+=gain*env*(np.sin(2*np.pi*f*q)+.21*np.sin(2*np.pi*f*2.01*q)*np.exp(-q*8))
def pop(x,start,gain):
    t=np.arange(len(x))/SR-start;q=np.maximum(t,0)
    x[:]+=gain*np.where(t>=0,np.minimum(q/.003,1)*np.exp(-q*45),0)*np.sin(2*np.pi*(300*q-100*q*q))
for tier,length,start,n in [(3,.8,.12,3),(5,1.1,.25,4),(10,1.4,.3,5)]:
    x=np.zeros(int(SR*length));t=np.arange(len(x))/SR
    pop(x,0 if tier==3 else .15,.13 if tier==3 else .18)
    if tier>3:
        air=rng.normal(0,1,len(x));air=np.convolve(air,np.ones(11)/11,"same")
        x+=air*.075*np.sin(np.minimum(t/.30,1)*np.pi)**2*np.exp(-t*4)
    for i,f in enumerate([659.25,830.61,987.77,1318.51,1661.22][:n]):bell(x,start+i*.065,f,.12 if tier==3 else .14)
    for i,f in enumerate([2093,2637,3136]):bell(x,(.3 if tier==3 else (.5 if tier==5 else .6))+i*.025,f,.028,19)
    save("combo_"+str(tier),x)
for tier in [1,2,3]:
    x=np.zeros(int(SR*.6));bell(x,0,[1046.5,1174.66,1318.51][tier-1],.20,9)
    bell(x,.15,2093,.04,19)
    if tier==3:bell(x,.035,987.77,.08,10);bell(x,.07,1567.98,.07,10)
    save("star_fill_"+str(tier),x)
print("Created six original combo/star cues")
