"""do manifestu exportni sablony doplni <queries> pro TTS (Android 11+ jinak hlas telefonu skryje). python3 sablona_tts.py vstup.apk vystup.apk"""
import struct,sys,zipfile
u=lambda b,o:struct.unpack_from('<I',b,o)[0]
def uprav(b):
    assert u(b,0)==0x00080003;o=8;assert struct.unpack_from('<H',b,o)[0]==1
    L=u(b,o+4);n,ns,fl,so,_=struct.unpack_from('<5I',b,o+8);assert ns==0;P=b[o:o+L];utf8=fl&256
    of=list(struct.unpack_from('<%dI'%n,P,28));S=[]
    for k in of:
        p=so+k
        if utf8:
            p+=2 if P[p]&128 else 1;l=P[p];p+=1
            if l&128:l=((l&127)<<8)|P[p];p+=1
            S.append(P[p:p+l].decode())
        else:
            l=struct.unpack_from('<H',P,p)[0];S.append(P[p+2:p+2+2*l].decode('utf-16le'))
    def idx(s):
        if s not in S:S.append(s)
        return S.index(s)
    q,it,ac,tt=[idx(s) for s in('queries','intent','action','android.intent.action.TTS_SERVICE')];nm=S.index('name');ns_=S.index('http://schemas.android.com/apk/res/android')
    D=b'';O=[]
    for s in S:
        O.append(len(D));e=s.encode()
        D+=(b''.join(bytes([l]) if l<128 else bytes([128|l>>8,l&255]) for l in(len(s),len(e)))+e+b'\0') if utf8 else struct.pack('<H',len(s))+s.encode('utf-16le')+b'\0\0'
    D+=b'\0'*(-len(D)%4);h=28+4*len(S);pool=struct.pack('<HHIIIIII',1,28,h+len(D),len(S),0,fl&~1,h,0)+struct.pack('<%dI'%len(S),*O)+D
    N=0xffffffff
    def zac(s,at=()):return struct.pack('<HHIII',0x102,16,36+20*len(at),2,N)+struct.pack('<IIHHHHHH',N,s,20,20,len(at),0,0,0)+b''.join(struct.pack('<IIIHBBI',ns_,nm,v,8,0,3,v) for v in at)
    kon=lambda s:struct.pack('<HHIIIII',0x103,16,24,2,N,N,s)
    novy=zac(q)+zac(it)+zac(ac,(tt,))+kon(ac)+kon(it)+kon(q)
    r=b[o+L:];p=0;app=S.index('application')
    while True:
        t=struct.unpack_from('<H',r,p)[0]
        if t==0x102 and u(r,p+20)==app:break
        p+=u(r,p+4)
    x=pool+r[:p]+novy+r[p:];return struct.pack('<II',0x00080003,len(x)+8)+x
a=zipfile.ZipFile(sys.argv[1]);z=zipfile.ZipFile(sys.argv[2],'w')
for i in a.infolist():d=a.read(i);z.writestr(i,uprav(d) if i.filename=='AndroidManifest.xml' else d,i.compress_type)
z.close()
