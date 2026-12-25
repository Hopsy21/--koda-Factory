"""do exportni sablony (uz upravene pres sablona_tts.py) prida zasuvny modul PiperHlas.
python3 sablona_piper.py vstup.apk vystup.apk classes.dex slozka_so slozka_modelu
slozka_so/<abi>/*.so ze sherpa-onnx 1.12.9, slozka_modelu: jirka.onnx (viz piper_plugin/zmensi.py), tokens.txt, espeak-ng-data"""
import struct,sys,zipfile,os
u=lambda b,o:struct.unpack_from('<I',b,o)[0]
def uprav(b):
    o=8;L=u(b,o+4);n,ns,fl,so,_=struct.unpack_from('<5I',b,o+8);assert ns==0;P=b[o:o+L];utf8=fl&256;S=[]
    for k in struct.unpack_from('<%dI'%n,P,28):
        p=so+k
        if utf8:
            p+=2 if P[p]&128 else 1;l=P[p];p+=1
            if l&128:l=((l&127)<<8)|P[p];p+=1
            S.append(P[p:p+l].decode())
        else:l=struct.unpack_from('<H',P,p)[0];S.append(P[p+2:p+2+2*l].decode('utf-16le'))
    def idx(s):
        if s not in S:S.append(s)
        return S.index(s)
    r=b[o+L:];assert struct.unpack_from('<H',r,0)[0]==0x180;mapa=struct.unpack_from('<%dI'%((u(r,4)-8)//4),r,8)
    nm,va=mapa.index(0x01010003),mapa.index(0x01010024);assert S[nm]=='name' and S[va]=='value'
    kl,ho,md=idx('org.godotengine.plugin.v2.PiperHlas'),idx('cz.fanmade.piper.PiperHlas'),idx('meta-data');ns_=S.index('http://schemas.android.com/apk/res/android');D=b'';O=[]
    for s in S:
        O.append(len(D));e=s.encode()
        D+=(b''.join(bytes([l]) if l<128 else bytes([128|l>>8,l&255]) for l in(len(s),len(e)))+e+b'\0') if utf8 else struct.pack('<H',len(s))+s.encode('utf-16le')+b'\0\0'
    D+=b'\0'*(-len(D)%4);h=28+4*len(S);pool=struct.pack('<HHIIIIII',1,28,h+len(D),len(S),0,fl&~1,h,0)+struct.pack('<%dI'%len(S),*O)+D;N=0xffffffff
    at=((nm,kl),(va,ho));novy=struct.pack('<HHIII',0x102,16,36+40,2,N)+struct.pack('<IIHHHHHH',N,md,20,20,2,0,0,0)+b''.join(struct.pack('<IIIHBBI',ns_,a,v,8,0,3,v) for a,v in at)+struct.pack('<HHIIIII',0x103,16,24,2,N,N,md)
    p=0;app=S.index('application')
    while not(struct.unpack_from('<H',r,p)[0]==0x102 and u(r,p+20)==app):p+=u(r,p+4)
    p+=u(r,p+4);x=pool+r[:p]+novy+r[p:];return struct.pack('<II',0x00080003,len(x)+8)+x
if __name__=='__main__':
    _,vst,vys,dex,so,mod=sys.argv;a=zipfile.ZipFile(vst);z=zipfile.ZipFile(vys,'w',zipfile.ZIP_DEFLATED);nd=0
    for i in a.infolist():
        d=a.read(i);nd+=i.filename.startswith('classes') and i.filename.endswith('.dex');z.writestr(i,uprav(d) if i.filename=='AndroidManifest.xml' else d,i.compress_type)
    z.write(dex,'classes%d.dex'%(nd+1))
    for abi in('arm64-v8a','x86_64'):
        for f in('libonnxruntime.so','libsherpa-onnx-jni.so'):z.write(os.path.join(so,abi,f),'lib/%s/%s'%(abi,f))
    for r,_,F in os.walk(mod):
        for f in F:
            if f=='m.onnx':continue
            c=os.path.join(r,f);z.write(c,'assets/piper/'+os.path.relpath(c,mod))
    z.close()
