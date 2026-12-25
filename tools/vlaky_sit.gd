extends "res://tools/npc.gd"
# slouci vozy vlaku (telo, vnitrek) -> models/vlaky/*.res; napevno napsane LED cedule vynecha, hra je kresli sama
const VN = ["latka", "latka_modra", "kozenka_hneda", "stolek", "plast_sedy", "svetelny_pas", "podlaha", "displej", "bila"]
var ruz = {}
# pruchod mezi vozy: co z cel zmizi, aby se dalo projit [typ: kvadry]; steny se podel hran rozriznou
const PRUCHOD = {"v854": [AABB(Vector3(-12.7, 1.16, -0.46), Vector3(2.8, 1.99, 0.92))],
	"vagon_mb": [AABB(Vector3(10.2, 1.16, -0.46), Vector3(2.6, 1.99, 0.92)), AABB(Vector3(-12.8, 1.16, -0.46), Vector3(2.6, 1.99, 0.92))]}

func _patri(typ, p, vel):
	# celych dilu se zbavime: cerna deska prechodu, ridici pult a sedacka ve spojenem cele 854, tyc uprostred pruchodu
	if typ == "vagon_mb":
		return not (absf(p.x) > 12.3 and vel.y > 2.0) and not (vel.y > 1.8 and vel.x < 0.1 and vel.z < 0.1 and absf(p.z) < 0.1)
	if typ == "v854" and absf(p.x) < 10.0 and vel.y > 1.8 and vel.x < 0.1 and vel.z < 0.1 and absf(p.z) < 0.1:
		return false
	if typ == "v854" and p.x < -10.2 and p.x > -12.2:
		return not (p.y < 2.3 and p.y > 1.3 and vel.x < 0.8 and absf(p.z) < 0.7) and not (vel.y > 1.8 and vel.x < 0.1 and vel.z < 0.1)
	return true

func _vyriz(A, x, bx):
	# vystrihne z trojuhelniku kvadr bx (v souradnicich vozu)
	var V = A[Mesh.ARRAY_VERTEX]
	var N = A[Mesh.ARRAY_NORMAL]
	var U = A[Mesh.ARRAY_TEX_UV]
	var I = A[Mesh.ARRAY_INDEX]
	var n = I.size() if I != null else V.size()
	var o = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array()]
	var zpet = x.affine_inverse()
	for t in range(0, n, 3):
		var P = []
		for j in range(3):
			var i = I[t + j] if I != null else t + j
			P.append([x * V[i], N[i], U[i] if U != null else Vector2.ZERO])
		var ven = []
		var b = AABB(P[0][0], Vector3.ZERO).expand(P[1][0]).expand(P[2][0]).grow(0.0005)
		if not b.intersects(bx):
			ven.append(P)
		else:
			for os in range(3):
				for str_ in [-1.0, 1.0]:
					var h = bx.position[os] if str_ < 0.0 else bx.end[os]
					var a = []
					var c = []
					for i in range(P.size()):
						var q = P[i]
						var r = P[(i + 1) % P.size()]
						var dq = (q[0][os] - h) * str_
						var dr = (r[0][os] - h) * str_
						(a if dq > 0.0 else c).append(q)
						if (dq > 0.0) != (dr > 0.0):
							var f = dq / (dq - dr)
							var m = [q[0].lerp(r[0], f), q[1].lerp(r[1], f), q[2].lerp(r[2], f)]
							a.append(m)
							c.append(m)
					if a.size() >= 3:
						ven.append(a)
					P = c
					if P.size() < 3:
						break
				if P.size() < 3:
					break
		for Q in ven:
			for i in range(1, Q.size() - 1):
				for q in [Q[0], Q[i], Q[i + 1]]:
					o[0].append(zpet * q[0])
					o[1].append(q[1])
					o[2].append(q[2])
	if o[0].is_empty():
		return null
	var B = []
	B.resize(Mesh.ARRAY_MAX)
	B[Mesh.ARRAY_VERTEX] = o[0]
	B[Mesh.ARRAY_NORMAL] = o[1]
	B[Mesh.ARRAY_TEX_UV] = o[2]
	return B

# nove vlaky TD: [soubor, ktery uzel]; u lokomotiv zustavaji dvere soucasti skrine
const TD = {"td40": ["td40_blesk", ""], "td70": ["td70_brucoun", ""], "td8": ["td8_cvrcek", ""], "td20": ["td20_krecek", "Vuz_A"], "td20b": ["td20_krecek", "Vuz_B"], "td90": ["td90_svist", ""],
	"tdbt": ["td_vagon_bt", ""], "tdbdk": ["td_vagon_bdk", ""], "tdjid": ["td_vagon_jidelni", ""], "tdspa": ["td_vagon_spaci", ""]}

func _kridlo(mi, m, typ):
	# uzel dveri, ktere se ve stanici oteviraji (kabina a kupe ne)
	if typ in ["td40", "td70"]:
		return null
	var q = mi
	var k = null
	while q != m:
		var n = str(q.name).to_lower()
		if n.begins_with("dvere_") and not n.begins_with("dvere_k") or n.length() == 5 and n.begins_with("door"):
			if k == null:
				k = q
		q = q.get_parent()
	return k

func _init():
	for typ in (Array(OS.get_cmdline_user_args()) if not OS.get_cmdline_user_args().is_empty() else ["panter", "v809", "v814", "sysel", "v854", "vagon_mb"] + TD.keys()):
		var m = load("res://models/vlaky/zdroj/" + (TD[typ][0] if TD.has(typ) else typ) + ".glb").instantiate()
		root.add_child(m)
		if TD.has(typ) and TD[typ][1] != "":
			m = m.find_child(TD[typ][1], true, false)
		var dv = {}                # kridla dveri: uzel -> site
		var a = []
		var b = []
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var za = ArrayMesh.new()
			var zb = ArrayMesh.new()
			var xf = Transform3D.IDENTITY
			var qq = mi
			while qq != m:
				xf = qq.transform * xf
				qq = qq.get_parent()
			var bb = xf * mi.get_aabb()
			if PRUCHOD.has(typ) and not _patri(typ, bb.get_center(), bb.size):
				continue
			for i in range(mi.mesh.get_surface_count()):
				var mt = mi.mesh.surface_get_material(i).duplicate()
				var nm = mt.resource_name.strip_edges()
				if typ in ["v854", "vagon_mb"]:      # modely z Mlade Boleslavi nemaji pojmenovane materialy
					var p = mi.get_aabb().get_center()
					var q = mi
					while q != m:
						p = q.transform * p
						q = q.get_parent()
					nm = "m%d" % (hash(str(mt.albedo_color) + str(mt.metallic)) % 9999)
					if mt.emission_enabled:
						nm = "svetelny_pas" if absf(p.x) < 12.2 else (("koncove" if mt.albedo_color.g < 0.5 else "reflektor") + ("_z" if p.x < 0.0 else ""))
				if nm.begins_with("led") or nm == "info":
					continue
				mt.resource_name = nm + ("_z" if nm in ["reflektor", "koncove"] and typ == "v809" and str(mi.name).begins_with("zadek") else "")
				if mt.albedo_texture != null:
					var h = FileAccess.get_md5(mt.albedo_texture.resource_path)
					if not ruz.has(h):
						ruz[h] = mt.albedo_texture
					mt.albedo_texture = ruz[h]
				var kam = zb if nm in VN or nm == "strop" and TD.has(typ) else za
				var A = mi.mesh.surface_get_arrays(i)
				if PRUCHOD.has(typ):
					for k in PRUCHOD[typ]:
						A = _vyriz(A, xf, k) if A != null else null
				if A == null:
					continue
				kam.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
				kam.surface_set_material(kam.get_surface_count() - 1, mt)
			var kr = _kridlo(mi, m, typ)
			if kr != null and not dv.has(kr):
				dv[kr] = []
			for q in ([[za, a], [zb, b]] if kr == null else [[za, dv[kr]], [zb, dv[kr]]]):
				if q[0].get_surface_count() > 0:
					var x = MeshInstance3D.new()
					x.mesh = q[0]
					mi.add_child(x)
					q[1].append(x)
		slouc(a, m, typ + "_telo", "vlaky")
		slouc(b, m, typ + "_vnitrek", "vlaky")
		# dvere: zavrene po stranach dohromady (L = zaporne z) a kazde kridlo zvlast
		var st = {"L": [], "P": []}
		var n = 0
		for kr in dv:
			var z = 0.0
			for x in dv[kr]:
				var g = Transform3D.IDENTITY
				var qq = x
				while qq != m:
					g = qq.transform * g
					qq = qq.get_parent()
				z += (g * x.get_aabb()).get_center().z
			st["P" if z > 0.0 else "L"].append_array(dv[kr])
			slouc(dv[kr], m, "%s_dv%d" % [typ, n], "vlaky")
			n += 1
		for x in st:
			slouc(st[x], m, typ + "_dvere" + x, "vlaky")
		(m if m.get_parent() == root else m.get_parent()).free()
	quit()
