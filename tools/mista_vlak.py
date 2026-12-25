# stredy sedaku ve vagonech -> scripts/mista_vlak.gd; spoustej z korene projektu (potrebuje numpy)
from mer_vlak import nacti
import numpy as np
D='models/vlaky/zdroj/'
T={'panter':('panter',None,None),'sysel':('sysel',None,1.22),'v814':('v814',None,1.14),'v809':('v809',None,1.14),'td8':('td8_cvrcek',None,1.14),'td20':('td20_krecek','Vuz_A',1.14),'td20b':('td20_krecek','Vuz_B',1.14),'td90':('td90_svist',None,1.22),'tdbt':('td_vagon_bt',None,1.22),'tdbdk':('td_vagon_bdk',None,1.22),'tdjid':('td_vagon_jidelni',None,1.22)}
out={}
for typ,(f,uz,fl) in T.items():
    _,O=nacti(D+f+'.glb');P=[]
    for c,m,t in O:
        if m in('latka','latka_modra','kozenka_hneda') and (uz is None or uz in c):
            t=t.copy()
            if uz=='Vuz_A':t[:,:,0]-=7.55
            if uz=='Vuz_B':t=t*[-1,1,-1];t[:,:,0]-=7.55
            P.append(t)
    P=np.concatenate(P);n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);A=np.linalg.norm(n,axis=1);n=n/np.maximum(A,1e-9)[:,None];c=P.mean(1)
    R=[]
    fls=[1.0,.62] if fl is None else [fl]
    # vrsky sedaku: plochy nahoru ve vysce 0.36-0.56 nad podlahou, po mrizce 5 cm
    up=(abs(n[:,1])>.75)
    G={}
    for t,cc,a in zip(P[up],c[up],A[up]):
        k=max(1,int(np.ceil(np.ptp(t,axis=0).max()/.05)))
        for i in range(k+1):
            for j in range(k+1-i):
                q=t[0]+(t[1]-t[0])*i/k+(t[2]-t[0])*j/k
                if fls[-1]+.33<q[1]<fls[0]+.6:
                    g=(round(q[0]/.05),round(q[2]/.05));G[g]=max(G.get(g,0),q[1])
    pts=set(G);used=set()
    comp=[]
    for p in list(pts):
        if p in used:continue
        st=[p];used.add(p);C=[]
        while st:
            a=st.pop();C.append(a)
            for dx in(-1,0,1):
                for dz in(-1,0,1):
                    b=(a[0]+dx,a[1]+dz)
                    if b in pts and b not in used and abs(G[a]-G[b])<.09:used.add(b);st.append(b)
        if len(C)>=20:comp.append(np.array([(x*.05,G[(x,z)],z*.05) for x,z in C]))
    # svisle casti (operadla)
    V=P.reshape(-1,3)
    for C in comp:
        lo,hi=C.min(0),C.max(0);w=hi-lo
        nz=max(1,round(w[2]/.47)) if w[0]<.75 else 1
        for i in range(nz):
            z=lo[2]+w[2]*(i+.5)/nz;x=(lo[0]+hi[0])/2;y=float(np.median(C[:,1]))
            b=V[(abs(V[:,2]-z)<.2)&(V[:,1]>y+.3)&(V[:,1]<y+.75)&(abs(V[:,0]-x)<.55)]
            if len(b)<3 or w[0]>.8 or w[0]<.25:continue
            s=1 if b[:,0].mean()<x else -1
            R.append((round(float(x),2),round(y,2),round(float(z),2),s))
    R.sort();out[typ]=R;print(typ,len(R),R[:6])
open('scripts/mista_vlak.gd','w').write('extends RefCounted\n# VYGENEROVANO: stredy sedaku ve vagonech [x, vyska sedaku, z, kam sedadlo kouka (1 = dopredu)]\nconst M = {\n'+''.join('\t"%s": [%s],\n'%(k,', '.join('[%s, %s, %s, %d]'%r for r in v)) for k,v in out.items())+'}\n')
