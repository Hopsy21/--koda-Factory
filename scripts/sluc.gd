extends RefCounted
# Slouceni kvadru: nadrazi, zastavky a ploty jsou slozene ze stovek malych kvadru a kazdy by se kreslil zvlast.
# Tady se kvadry se stejnym rodicem spoji do par siti, takze telefon kresli mnohem min veci. Vypada to stejne.
const DILEK = 40.0
static var L = []            # vsechny kvadry od mesto.kvadr
static var P = []            # pruhy podel trati (kolejnice, draty): [sit, skupina]
static var barevny : Variant = null

static func _obycejny(m):
	# jen barva, nic vic: takove se daji spojit i mezi sebou a barva zustane ve vrcholech
	return m is StandardMaterial3D and m.albedo_texture == null and not m.emission_enabled and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and m.next_pass == null and m.resource_name == "" and m.metallic == 0.0 and m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL and m.cull_mode == BaseMaterial3D.CULL_BACK and m.get_meta_list().is_empty()

static func hotovo(vynech):
	# vynech = kvadry, ktere se samy hybou
	if barevny == null:
		barevny = StandardMaterial3D.new()
		barevny.vertex_color_use_as_albedo = true
		barevny.vertex_color_is_srgb = true
		barevny.roughness = 0.9
	var S = {}
	for mi in L:
		if not is_instance_valid(mi) or mi in vynech or not mi.is_inside_tree() or not mi.visible or mi.get_child_count() > 0 or not mi.mesh is BoxMesh or mi.material_override == null or mi.material_overlay != null:
			continue
		var m = mi.material_override
		var o = _obycejny(m)
		var v = mi.mesh.size
		# velke kusy maji vlastni skupinu, at drobne muzou mizet driv
		var kl = [mi.get_parent().get_instance_id(), "b" if o else m.get_instance_id(), mi.visibility_range_end, mi.cast_shadow, int(floor(mi.position.x / DILEK)), int(floor(mi.position.z / DILEK)), 0 if maxf(v.x, maxf(v.y, v.z)) > 2.2 else 1]
		if not S.has(kl):
			S[kl] = []
		S[kl].append(mi)
	L.clear()
	var n = 0
	for kl in S:
		var q = S[kl]
		if q.size() < 2:
			continue
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var stred = Vector3.ZERO
		for mi in q:
			stred += mi.position / q.size()
		for mi in q:
			_kvadr(st, mi.mesh.size * 0.5, Transform3D(mi.transform.basis, mi.position - stred), mi.material_override.albedo_color if kl[1] is String else Color.WHITE)
		var x = MeshInstance3D.new()
		x.mesh = st.commit()
		x.material_override = barevny if kl[1] is String else q[0].material_override
		x.position = stred
		x.visibility_range_end = kl[2]
		x.cast_shadow = kl[3]
		q[0].get_parent().add_child(x)
		for mi in q:
			mi.free()
		n += q.size() - 1
	n += _pruhy()
	return n

static func _pruhy():
	var S = {}
	for q in P:
		if is_instance_valid(q[0]) and q[0].mesh != null and q[0].mesh.get_surface_count() == 1:
			if not S.has(q[1]):
				S[q[1]] = []
			S[q[1]].append(q[0])
	P.clear()
	var n = 0
	for kl in S:
		if S[kl].size() < 2:
			continue
		var V = PackedVector3Array()
		var N = PackedVector3Array()
		for mi in S[kl]:
			var A = mi.mesh.surface_get_arrays(0)
			V.append_array(A[Mesh.ARRAY_VERTEX])
			N.append_array(A[Mesh.ARRAY_NORMAL])
		var A = []
		A.resize(Mesh.ARRAY_MAX)
		A[Mesh.ARRAY_VERTEX] = V
		A[Mesh.ARRAY_NORMAL] = N
		var m = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		S[kl][0].mesh = m
		for i in range(1, S[kl].size()):
			S[kl][i].free()
		n += S[kl].size() - 1
	return n

static func _kvadr(st, h, T, c):
	st.set_color(c)
	for q in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD], [Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.BACK, Vector3.LEFT], [Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]:
		var R = []
		for s in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			R.append(T * ((q[0] + q[1] * s[1] + q[2] * s[0]) * h))
		st.set_normal((T.basis * q[0]).normalized())
		for i in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(R[i])
