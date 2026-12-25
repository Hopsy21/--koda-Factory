extends SceneTree
# upece sedici postavy do models/tela: r = ridic autobusu, a = ridic auta, s = spolujezdec/cestujici; k = kamaradi, c = cizi
const POZY = {
	"r": {"Stehno": -1.45, "Lytko": 1.15, "Paze": -0.5, "Pred": -0.72},
	"a": {"Stehno": -1.62, "Lytko": 0.8, "Paze": -0.72, "Pred": -0.62},
	"s": {"Stehno": -1.5, "Lytko": 1.5, "Paze": -0.5, "Pred": -0.8}}
const SATY = [[0, "7a2f2a", "2b3550", "5a3a22"], [3, "2f5a7a", "3a3a3e", "22201e"], [4, "4d6b3a", "4a3f33", "8a6a3a"], [7, "c9b48a", "2b3550", "7a4a2a"], [2, "5a3f6a", "26282c", "8a8a8a"], [5, "b5552b", "44506a", "141212"], [0, "e0e0dc", "3a3a3e", "6a6a68"], [6, "2a6a5a", "34507c", "3a2416"]]

func _init():
	for k in 8:
		for p in POZY:uloz("k%d_%s"%[k,p],k,p,null)
	for i in SATY.size():
		for p in POZY:uloz("c%d_%s"%[i,p],SATY[i][0],p,SATY[i])
	quit()

func bar(c,cast,kuze,vlas,s):
	if s==null or c.is_equal_approx(kuze):return c
	if cast=="Hlava":
		return Color(s[3])*(c.get_luminance()/maxf(.05,vlas.get_luminance())) if absf(c.r-vlas.r)+absf(c.g-vlas.g)+absf(c.b-vlas.b)<.02 else c
	if cast.begins_with("Lytko") and c.get_luminance()<.1:return c
	if cast.begins_with("Stehno") or cast.begins_with("Lytko"):return Color(s[2])
	if c.is_equal_approx(Color("dca882")) or c.is_equal_approx(Color("e8bc9a")):return c
	return Color(s[1]).darkened(.25) if c.get_luminance()<.12 else Color(s[1])

func uloz(nm,k,poza,s):
	var m=load("res://models/k_kamarad_%d.glb"%k).instantiate();root.add_child(m)
	for e in ["L","P"]:
		var z=1. if e=="L" else -1.
		for q in POZY[poza]:
			m.find_child(q+e,true,false).rotation=Vector3(POZY[poza][q],0,{"Stehno":.1,"Lytko":0.,"Paze":.05,"Pred":-.22}[q]*z)
	var hl=m.find_child("Hlava",true,false);var tr=func(x):
		var t=x.transform;var p=x.get_parent()
		while p!=m:
			t=p.transform*t;p=p.get_parent()
		return t
	var kyc=tr.call(m.find_child("StehnoL",true,false)).origin
	var oko=tr.call(hl)*Vector3(0,.12,.05)
	# auto a kabina: pocatek v ocich; cestujici: stred sedaku na hornim okraji
	var poc=Transform3D(Basis(Vector3.UP,PI*.5),Vector3.ZERO)*Transform3D(Basis.IDENTITY,-(oko if poza!="s" else Vector3(0,kyc.y-.085,0.)))
	var V=PackedVector3Array();var N=PackedVector3Array();var C=PackedColorArray();var I=PackedInt32Array()
	var hc=hl.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR];var h={}
	for c in hc:h[c]=h.get(c,0)+1
	var L=h.keys();L.sort_custom(func(a,b):return h[a]>h[b]);var ku=L[0] if L[0].to_html(false) in ["dca882","e8bc9a","e8c0a0"] or L[0].get_luminance()>.45 and L[0].r>L[0].b*1.3 else L[1]
	if s!=null:
		for c in L:
			if c.to_html(false) in ["dca882","e8bc9a"]:ku=c
	var vl=L[0] if L[0]!=ku else L[1]
	for x in m.find_children("*","MeshInstance3D",true,false):
		var a=x.mesh.surface_get_arrays(0);var t=poc*tr.call(x);var b=t.basis.inverse().transposed();var o=V.size()
		for p in a[Mesh.ARRAY_VERTEX]:V.append(t*p)
		for n in a[Mesh.ARRAY_NORMAL]:N.append((b*n).normalized())
		for c in a[Mesh.ARRAY_COLOR]:C.append(bar(c,str(x.name),ku,vl,s))
		for i in a[Mesh.ARRAY_INDEX]:I.append(o+i)
	var A=[];A.resize(Mesh.ARRAY_MAX);A[Mesh.ARRAY_VERTEX]=V;A[Mesh.ARRAY_NORMAL]=N;A[Mesh.ARRAY_COLOR]=C;A[Mesh.ARRAY_INDEX]=I
	var im=ImporterMesh.new();var mt=StandardMaterial3D.new();mt.vertex_color_use_as_albedo=true;mt.vertex_color_is_srgb=true;mt.roughness=.85
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,[],{},mt);im.generate_lods(25,60,[])
	var r=im.get_mesh();ResourceSaver.save(r,"res://models/tela/%s.res"%nm,ResourceSaver.FLAG_COMPRESS)
	var lod=[];for i in im.get_surface_lod_count(0):lod.append(im.get_surface_lod_indices(0,i).size()/3)
	if poza=="s":print(nm," ",I.size()/3," lody ",lod," oko nad sedakem ",oko.y-kyc.y+.085," aabb ",r.get_aabb())
	root.remove_child(m);m.free()
