extends SceneTree
# slouci modely vozu pro dopravu NPC do jedne site (telo, vnitrek, kolo) -> models/npc/*.res
const V = preload("res://scripts/vozidlo.gd")
func _dvere():
	# autobusy v provozu: telo bez dveri a kazde kridlo zvlast, aby se na zastavce mohly otevrit
	for typ in ["p20", "autobus", "century", "t30", "c10"]:
		var m = load("res://models/" + typ + ".glb").instantiate()
		root.add_child(m)
		for nm in ["Motor", "Chladic", "Baterie", "Rezerva", "Zavazadla", "Vyfuk", "Napravy", "Kolo_PL", "Kolo_PP", "Kolo_ZL", "Kolo_ZP"]:
			var u = m.find_child(nm, true, false)
			if u != null:
				u.free()
		for i in range(1, 6):
			for e in ["A", "B"]:
				var u = m.find_child("Dvere_%d%s" % [i, e], true, false)
				if u != null:
					uloz([], u, typ + "_" + str(u.name))
					u.free()
		var a = []
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var vn = false
			var q = mi
			while q != m:
				for x in ["Sed", "Palub", "Volant", "Prih", "Rucicka", "Budik"]:
					vn = vn or str(q.name).begins_with(x)
				q = q.get_parent()
			if not vn:
				a.append(mi)
		slouc(a, m, typ + "_telo2")
		m.free()

func _init():
	if "dvere" in OS.get_cmdline_user_args():
		_dvere()
		quit()
		return
	DirAccess.make_dir_recursive_absolute("res://models/npc")
	for typ in OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else ["auto", "zetax", "carosa", "lux", "lux2", "lux2000", "limo", "p20", "autobus", "century", "t30", "c10", "trolejbus", "dvacet", "zaks1", "zaks2", "c18", "t89"]:
		var m = load("res://models/" + typ + ".glb").instantiate()
		root.add_child(m)
		for nm in ["Motor", "Chladic", "Baterie", "Rezerva", "Zavazadla", "Vyfuk", "Napravy"]:
			var u = m.find_child(nm, true, false)
			if u != null:
				u.free()
		for nm in ["Kolo_PL", "Kolo_PP", "Kolo_ZL", "Kolo_ZP"]:
			var u = m.find_child(nm, true, false)
			uloz([[u, Transform3D.IDENTITY]] if u is MeshInstance3D else [], u, typ + "_" + nm)
			u.free()
		var a = []
		var b = []
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var vn = false
			var q = mi
			while q != m:
				for x in ["Sed", "Palub", "Volant", "Prih", "Rucicka", "Budik"]:
					vn = vn or str(q.name).begins_with(x)
				q = q.get_parent()
			(b if vn else a).append(mi)
		slouc(a, m, typ + "_telo")
		slouc(b, m, typ + "_vnitrek")
		m.free()
	quit()
func uloz(_a, u, nm):
	slouc(([u] if u is MeshInstance3D else []) + u.find_children("*", "MeshInstance3D", true, false), u, nm)
func slouc(L, koren, nm, kam = "npc"):
	var S = {}
	var M = {}
	for mi in L:
		var x = Transform3D.IDENTITY
		var q = mi
		while q != koren:
			x = q.transform * x
			q = q.get_parent()
		for i in range(mi.mesh.get_surface_count()):
			var mt = mi.mesh.surface_get_material(i)
			var k = mt.resource_name + str(mt.albedo_texture.resource_path if mt.albedo_texture != null else "") + str(mt.albedo_color) + str(mt.transparency)
			if not S.has(k):
				S[k] = SurfaceTool.new()
				M[k] = mt.duplicate()
				M[k].resource_name = mt.resource_name
			S[k].append_from(mi.mesh, i, x)
	var im = ImporterMesh.new()
	var n = 0
	for k in S:
		S[k].index()
		var A = S[k].commit_to_arrays()
		A[Mesh.ARRAY_TANGENT] = null
		n += A[Mesh.ARRAY_VERTEX].size()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, M[k])
	if S.is_empty():
		return
	im.generate_lods(60.0, 25.0, [])
	ResourceSaver.save(im.get_mesh(), "res://models/" + kam + "/" + nm + ".res", ResourceSaver.FLAG_COMPRESS)
	print(nm, " povrchu ", S.size(), " vrcholu ", n)
