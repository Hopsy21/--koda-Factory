import json,struct,sys,glob,os
import numpy as np
def nacti(p):
    b=open(p,'rb').read();k=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+k]);bn=b[28+k:]
    CT={5120:'i1',5121:'u1',5122:'i2',5123:'u2',5125:'u4',5126:'f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];o=v.get('byteOffset',0)+a.get('byteOffset',0);n=NC[a['type']];t=np.dtype(CT[a['componentType']]);st=v.get('byteStride',n*t.itemsize)
        r=np.lib.stride_tricks.as_strided(np.frombuffer(bn,t,offset=o,count=((a['count']-1)*st//t.itemsize+n)),(a['count'],n),(st,t.itemsize));r=np.array(r,dtype=float)
        if a.get('normalized'):r/=np.iinfo(t).max
        return r
    def mat(n):
        if 'matrix' in n:return np.array(n['matrix']).reshape(4,4).T
        x,y,z,w=n.get('rotation',[0,0,0,1]);R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
        M=np.eye(4);M[:3,:3]=R*np.array(n.get('scale',[1,1,1]));M[:3,3]=n.get('translation',[0,0,0]);return M
    O=[]
    def jdi(i,M,c):
        n=j['nodes'][i];M=M@mat(n);c=c+[n.get('name','')]
        if 'mesh' in n:
            for q in j['meshes'][n['mesh']]['primitives']:
                V=acc(q['attributes']['POSITION']);V=(np.c_[V,np.ones(len(V))]@M.T)[:,:3];I=acc(q['indices']).astype(int).reshape(-1,3) if 'indices' in q else np.arange(len(V)).reshape(-1,3)
                O.append((c,j['materials'][q['material']]['name'],V[I]))
        for d in n.get('children',[]):jdi(d,M,c)
    for i in j['scenes'][0]['nodes']:jdi(i,np.eye(4),[])
    return j,O
if __name__=='__main__':
    D=sys.argv[1]
    for p in sorted(glob.glob(D+'/*.glb')):
        j,O=nacti(p);nm=os.path.basename(p)[:-4]
        A=np.concatenate([t.reshape(-1,3) for _,_,t in O]);print('==',nm,'bb',A.min(0).round(2),A.max(0).round(2),'rot',[(n['name'],n['rotation']) for n in j['nodes'] if 'rotation' in n][:4],'neg-scale',[n['name'] for n in j['nodes'] if 'scale' in n][:3])
        K=[t.reshape(-1,3) for c,m,t in O if m.startswith('lak') and len(c)==2+(nm=='td20_krecek')]
        K=np.concatenate(K) if K else A;K=K[(K[:,1]>1.6)&(K[:,1]<3)];print('  skrin x',K[:,0].min().round(2) if len(K) else '',K[:,0].max().round(2) if len(K) else '')
        # displeje: shluky
        for m0 in ['displej','podlaha']:
            T=[t for c,m,t in O if m==m0]
            if not T:continue
            T=np.concatenate(T);cen=T.mean(1);S=[]
            for t,c in zip(T,cen):
                for s in S:
                    if np.all(t.min(0)-.06<=s[1]) and np.all(t.max(0)+.06>=s[0]):
                        s[0]=np.minimum(s[0],t.min(0));s[1]=np.maximum(s[1],t.max(0));break
                else:S.append([t.min(0),t.max(0)])
            if m0=='displej':
                for s in S:
                    v=s[1]-s[0]
                    if v.max()>.5:print('  displej',((s[0]+s[1])/2).round(2),v.round(2))
            else:print('  podlaha y',np.unique(T[:,:,1].round(2)))
