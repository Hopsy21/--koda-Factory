"""vahy modelu Piper ulozi jako float16 (polovicni velikost); pri nacteni se prevedou zpet, vypocet zustava ve float32"""
import sys,onnx,numpy as np
from onnx import numpy_helper as nh,helper,TensorProto as T
m=onnx.load(sys.argv[1]);g=m.graph;nov=[];n=0
for i in list(g.initializer):
    if i.data_type==T.FLOAT and np.prod(i.dims)>256:
        a=nh.to_array(i);b=a.astype(np.float16)
        if not np.isfinite(b).all():continue
        j=i.name;g.initializer.remove(i);g.initializer.append(nh.from_array(b,j+'_f16'));nov.append(helper.make_node('Cast',[j+'_f16'],[j],to=T.FLOAT));n+=1
s=list(g.node);del g.node[:];g.node.extend(nov+s);onnx.save(m,sys.argv[2]);print(n,'vah',[p.key for p in m.metadata_props])
