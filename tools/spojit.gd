extends SceneTree
# Nadrazi a useky trati: z modelu .glb (slozka Z) udela hotove spojene sceny models/z/*.scn, at telefon nic nepocita.
# Godot --headless --path . -s tools/spojit.gd -- slozka [zacatek] [krok]
var KZ = ["Okoli", "Zavory_a_navestidla"]
func _init():
	var a = OS.get_cmdline_user_args()
	var F = Array(DirAccess.get_files_at(a[0])).filter(func(f): return f.ends_with(".glb"))
	F.sort()
	for i in range(int(a[1]) if a.size() > 1 else 0, F.size(), int(a[2]) if a.size() > 2 else 1):
		jeden(a[0] + "/" + F[i], F[i].get_basename())
	quit()

func jeden(cesta, jm):
	var d = GLTFDocument.new()
	var s = GLTFState.new()
	d.append_from_file(cesta, s)
	var u = d.generate_scene(s)
	var usek = jm.begins_with("usek")
	for n in KZ:
		var x = u.find_child(n, true, false)
		if x != null:
			x.get_parent().remove_child(x)
			x.free()
	root.add_child(u)
	var R = PackedVector3Array()
	var SCH = []
	var tri = 0
	for mi in u.find_children("*", "Node3D", true, false):
		if not (mi is MeshInstance3D or mi is ImporterMeshInstance3D):
			continue
		var me = mi.mesh.get_mesh() if mi is ImporterMeshInstance3D else mi.mesh
		var T = mi.transform
		var otec = mi.get_parent()
		while otec != u:
			T = otec.transform * T
			otec = otec.get_parent()
		var hybe = str(mi.name).begins_with("Dvere") or str(mi.name).begins_with("Jerab") and not str(mi.name).ends_with("_vez") or str(mi.name).begins_with("Bagr")
		for i in range(me.get_surface_count()):
			var A = me.surface_get_arrays(i)
			var V = A[Mesh.ARRAY_VERTEX]
			var I = A[Mesh.ARRAY_INDEX]
			var m = me.surface_get_material(i)
			tri += I.size() / 3
			for j in range(0, I.size(), 3):
				var q = [T * V[I[j]], T * V[I[j + 1]], T * V[I[j + 2]]]
				var h = maxf(q[0].y, maxf(q[1].y, q[2].y))
				var b = minf(q[0].y, minf(q[1].y, q[2].y))
				if m != null and m.resource_name == "schod" and h - b < 0.01 and h > 0.05:
					var nn = int(ceil(maxf(q[0].distance_to(q[1]), maxf(q[1].distance_to(q[2]), q[2].distance_to(q[0]))) / 0.4))
					for x in range(nn + 1):
						for y in range(nn + 1 - x):
							SCH.append(q[0] + (q[1] - q[0]) * x / nn + (q[2] - q[0]) * y / nn)
				if not hybe and h > 0.35 and b < 4.5 and not usek or usek and str(mi.name) == "Vybaveni" and h > 0.5 and b < 2.5:
					for x in q:
						R.append(x)
		var n = MeshInstance3D.new()
		n.name = mi.name
		n.mesh = spoj(me)
		n.transform = mi.transform
		for c in mi.get_children():
			mi.remove_child(c)
			c.owner = null
			n.add_child(c)
		var p = mi.get_parent()
		var ix = mi.get_index()
		p.remove_child(mi)
		n.name = mi.name
		p.add_child(n)
		p.move_child(n, ix)
		mi.free()
	root.remove_child(u)
	if not R.is_empty():
		var sh = ConcavePolygonShape3D.new()
		sh.backface_collision = true
		sh.set_faces(R)
		u.set_meta("srazka", sh)
	var vn = u.find_child("Vnitrek", true, false)
	u.set_meta("rampy", rampy(SCH, vn.mesh.get_aabb().get_center() if vn != null else Vector3.ZERO))
	vlastnik(u, u)
	var ps = PackedScene.new()
	ps.pack(u)
	var e = ResourceSaver.save(ps, "res://models/z/%s.scn" % jm, ResourceSaver.FLAG_COMPRESS)
	print("%s %d troj, srazky %d, rampy %s, %s" % [jm, tri, R.size() / 3, u.get_meta("rampy").map(func(r): return [r[0].snapped(Vector3.ONE * 0.1), r[1].snapped(Vector3.ONE * 0.1), snappedf(r[2], 0.1)]), e])
	u.free()

func vlastnik(n, u):
	for c in n.get_children():
		c.owner = u
		vlastnik(c, u)

func rampy(P, stred):
	# schody -> sikme plochy [dole, nahore, sirka]
	var G = {}
	for p in P:
		var k = Vector2i(floori(p.x / 0.7), floori(p.z / 0.7))
		if not G.has(k):
			G[k] = []
		G[k].append(p)
	var O = []
	while not G.is_empty():
		var F = [G.keys()[0]]
		var L = []
		while not F.is_empty():
			var k = F.pop_back()
			if not G.has(k):
				continue
			L.append_array(G[k])
			G.erase(k)
			for x in range(-2, 3):
				for y in range(-2, 3):
					F.append(k + Vector2i(x, y))
		var b = AABB(L[0], Vector3.ZERO)
		for p in L:
			b = b.expand(p)
		# schody vedou vzdy k budove; podlaha uvnitr i nastupiste jsou 0,5 m vysoko
		var c = b.get_center()
		var os = 0 if b.size.x < b.size.z else 2
		var zn = signf(stred[os] - c[os])
		var a1 = c
		var a2 = c
		a1[os] = c[os] - zn * (b.size[os] * 0.5 + 0.35)
		a2[os] = c[os] + zn * (b.size[os] * 0.5 + 0.05)
		a1.y = 0.0
		a2.y = 0.5
		O.append([a1, a2, b.size[2 - os]])
	return O

func spoj(z):
	var S_ = {}
	for i in range(z.get_surface_count()):
		var m = z.surface_get_material(i)
		var nm = str(m.resource_name) if m != null else ""
		var k = "b"
		if nm in ["trava", "zem_trava"]:
			k = "trava"
		elif nm in ["asfalt", "zem_asfalt"]:
			k = "asfalt"
		elif m is BaseMaterial3D and (m.albedo_texture != null or m.emission_enabled or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
			k = i
		if not S_.has(k):
			S_[k] = []
		S_[k].append(i)
	var im = ImporterMesh.new()
	for k in S_:
		var V = PackedVector3Array()
		var N = PackedVector3Array()
		var C = PackedColorArray()
		var U = PackedVector2Array()
		var I = PackedInt32Array()
		for i in S_[k]:
			var A = z.surface_get_arrays(i)
			var n0 = V.size()
			V.append_array(A[Mesh.ARRAY_VERTEX])
			N.append_array(A[Mesh.ARRAY_NORMAL])
			var c = PackedColorArray()
			c.resize(A[Mesh.ARRAY_VERTEX].size())
			var m = z.surface_get_material(i)
			c.fill(m.albedo_color if m is BaseMaterial3D else Color(0.7, 0.7, 0.7))
			C.append_array(c)
			if k is int and A[Mesh.ARRAY_TEX_UV] != null:
				U.append_array(A[Mesh.ARRAY_TEX_UV])
			for j in A[Mesh.ARRAY_INDEX]:
				I.append(j + n0)
		var A = []
		A.resize(Mesh.ARRAY_MAX)
		A[Mesh.ARRAY_VERTEX] = V
		A[Mesh.ARRAY_NORMAL] = N
		if k is String and k == "b":
			A[Mesh.ARRAY_COLOR] = C
		if U.size() == V.size():
			A[Mesh.ARRAY_TEX_UV] = U
		A[Mesh.ARRAY_INDEX] = I
		var m = null if k is String else z.surface_get_material(S_[k][0])
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, m, k if k is String else "m")
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()
