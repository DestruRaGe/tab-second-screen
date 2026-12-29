#!/usr/bin/env python3
"""Build an EDID for a virtual 2960x1848 (Galaxy Tab S8 Ultra) monitor: 60/90 Hz DTDs, 120 Hz via DisplayID."""
import math, sys
W,H,HB,HFP,HS,VFP,VS=2960,1848,160,48,32,3,6
MMW,MMH=314,196
def timing(hz):
    line=(1/hz-460e-6)/H
    vb=max(math.ceil(460e-6/line),VFP+VS+6)
    return vb, round((W+HB)*(H+vb)*hz/10000)      # vblank, clock in 10 kHz
def dtd(hz):
    vb,c=timing(hz); assert c<65536
    return bytes([c&255,c>>8,W&255,HB&255,(W>>8)<<4|HB>>8,H&255,vb&255,(H>>8)<<4|vb>>8,
      HFP&255,HS&255,(VFP&15)<<4|VS&15,(HFP>>8)<<6|(HS>>8)<<4|(VFP>>4)<<2|VS>>4,
      MMW&255,MMH&255,(MMW>>8)<<4|MMH>>8,0,0,0x1A])
def text(tag,s): return bytes([0,0,0,tag,0])+(s.encode()+b'\n').ljust(13,b' ')
def ck(b): return b+bytes([-sum(b)&255])
mfg=(ord('T')-64)<<10|(ord('A')-64)<<5|(ord('B')-64)
b=bytes([0,255,255,255,255,255,255,0,mfg>>8,mfg&255,0x08,0x5D,1,0,0,0,1,36,1,4,0xA5,31,20,120,0x06])
b+=bytes([0xEE,0x91,0xA3,0x54,0x4C,0x99,0x26,0x0F,0x50,0x54])+bytes(3)+b'\x01\x01'*8
b+=dtd(60)+dtd(90)+bytes([0,0,0,0xFD,0,48,120,30,255,74,1])+b'\n'+b' '*6+text(0xFC,'Tab S8 Ultra')
b=ck(b+b'\x01'); assert len(b)==128
vb,c=timing(120); le=lambda v,n=2:v.to_bytes(n,'little')
blk=bytes([3,0,20])+le(c-1,3)+bytes([5])+le(W-1)+le(HB-1)+le(HFP-1|0x8000)+le(HS-1)+le(H-1)+le(vb-1)+le(VFP-1)+le(VS-1)
sec=ck(bytes([0x12,121,0,0])+blk.ljust(121,b'\0'))
x=ck((b'\x70'+sec).ljust(127,b'\0')); assert len(x)==128
open(sys.argv[1],'wb').write(b+x)
