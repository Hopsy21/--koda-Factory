extends SceneTree
# spocita stredy sedaku z modelu -> scripts/mista.gd; spust po zmene modelu
func _init():
	var R="extends RefCounted\n# VYGENEROVANO: tools/mista.gd (stredy sedaku v souradnicich uzlu; o = posun uzlu v modelu)\nconst M = {\n"
	for t in ["autobus","p20","century","c10","c18","t30","trolejbus","dvacet","zaks1","zaks2"]:
		var s=load("res://models/%s.glb"%t).instantiate();var L=[]
		for nm in ["Sedacky_Z","Sedacky_Z2"]:
			var u=s.find_child(nm,true,false)
			if u==null:continue
			var B={};var P=[]
			for mi in [u]+u.find_children("*","MeshInstance3D",true,false):
				if not mi is MeshInstance3D:continue
				for i in mi.mesh.get_surface_count():
					for v in mi.mesh.surface_get_arrays(i)[0]:
						if v.y>.38 and v.y<.392:B[Vector2i(roundi(v.x*100),roundi(v.z*100))]=true
			var je=func(x,z):
				for a in [-1,0,1]:
					for b in [-1,0,1]:
						if B.has(Vector2i(x+a,z+b)):return true
				return false
			for k in B:
				if je.call(k.x+36,k.y) and je.call(k.x,k.y+36) and je.call(k.x+36,k.y+36):
					var c=Vector2(k.x+18,k.y+18)/100.
					if P.all(func(q):return q.distance_to(c)>.2):P.append(c)
			P.sort_custom(func(a,b):return a.x>b.x or a.x==b.x and a.y<b.y)
			var pos=Vector3.ZERO;var y=u
			while y!=s:
				pos+=y.position;y=y.get_parent()
			L.append('"%s": {"o": Vector3%s, "p": [%s]}'%[nm,str(pos),", ".join(P.map(func(q):return "Vector2(%.2f, %.2f)"%[q.x,q.y]))]);print(t," ",nm," ",P.size()," ",pos)
		R+='\t"%s": {%s},\n'%[t,", ".join(L)]
	FileAccess.open("res://scripts/mista.gd",FileAccess.WRITE).store_string(R+"}\n");quit()
