"""Original nonverbal cartoon vocal synthesis; no recorded person or spoken language."""
from pathlib import Path
import wave
import numpy as np
SR=22050
rng=np.random.default_rng(718)
out=Path(__file__).resolve().parents[1]/"assets/audio/sfx_v2"
def feminine_huff(take):
    # Brighter feminine cartoon register, nasal hmm / airy oof, no low growl.
    duration=[.78,.84,.90][take]
    t=np.arange(int(SR*duration))/SR;u=t/duration
    f0=([262,282,250][take])*(1+.035*np.sin(np.pi*u)-.09*u)
    phase=2*np.pi*np.cumsum(f0)/SR
    openness=np.sin(np.pi*u)**1.2 if take!=0 else np.full(len(t),.12)
    signal=np.zeros(len(t))
    for h in range(1,38):
        f=f0*h
        gain=.018/h
        for center,width,weight in [(350+280*openness,150,1),(1620+180*openness,220,.85),(3020,340,.42)]:
            gain+=weight*np.exp(-.5*((f-center)/width)**2)/h**.72
        signal+=np.sin(phase*h)*gain*np.exp(-h*.065)
    air=rng.normal(0,1,len(t));air=np.convolve(air,np.ones(3)/3,"same")
    envelope=np.sin(np.pi*u)**.65
    voicing=(1-.75*np.maximum(0,(u-.55)/.45)) if take else np.ones(len(t))
    signal=signal*envelope*voicing+air*envelope*(.045 if take==0 else .16)*u
    signal*=np.minimum(t/.045,1)*np.minimum((duration-t)/.10,1)
    signal*=.50/max(.50,np.max(abs(signal)))
    return signal
def vocal(kind,take):
    duration={"nervous":.50,"angry":.48,"defeat":.82}[kind]+take*.055
    t=np.arange(int(SR*duration))/SR;u=t/duration
    pitch={"nervous":230,"angry":180,"defeat":200}[kind]+take*13
    contour={"nervous":1+.15*np.sin(np.pi*u)-.10*u,"angry":1+.08*np.sin(np.pi*u)-.20*u,"defeat":1+.16*np.exp(-u*7)-.30*u}[kind]
    f0=pitch*contour*(1+.012*np.sin(t*2*np.pi*5.7))
    phase=2*np.pi*np.cumsum(f0)/SR
    signal=np.zeros(len(t))
    # Nasal hm -> open uh -> closed breath, shaped with formant resonances.
    open_vowel=np.sin(np.pi*u)**1.3
    formants=[(290+330*open_vowel,110),(1180+260*open_vowel,180),(2450+180*open_vowel,260)]
    for h in range(1,37):
        freq=f0*h
        gain=np.full(len(t),.045/h)
        for center,width in formants:gain+=np.exp(-.5*((freq-center)/width)**2)/(h**.65)
        signal+=np.sin(phase*h+(.12 if h%2 else -.12))*gain*np.exp(-h*.06)
    noise=rng.normal(0,1,len(t));noise=np.convolve(noise,np.ones(5)/5,"same")
    envelope=np.sin(np.pi*u)**.9
    if kind=="nervous":envelope*=.65+.35*np.sin(np.minimum(u/.45,1)*np.pi)**2
    signal=signal*envelope+noise*(.16 if kind=="nervous" else .075)*envelope
    # The final little puff makes the huff finish cleanly rather than loop.
    signal+=noise*.10*np.exp(-((u-.80)/.09)**2)
    signal*=np.minimum(t/.025,1)*np.minimum((duration-t)/.06,1)
    signal*=.58/max(.58,np.max(abs(signal)))
    return signal
import sys
for kind in (["angry"] if "--angry-only" in sys.argv else ["nervous","angry","defeat"]):
    for take in range(3):
        x=feminine_huff(take) if kind=="angry" else vocal(kind,take)
        with wave.open(str(out/("witch_angry_feminine_v2_"+str(take)+".wav" if kind=="angry" else "witch_"+kind+"_"+str(take)+".wav")),"wb") as w:
            w.setparams((1,2,SR,0,"NONE","not compressed"));w.writeframes((x*32767).astype("<i2").tobytes())
print("Created nine original language-neutral cartoon vocal reactions")
