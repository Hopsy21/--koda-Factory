extends SceneTree
# Rozdeli model T89 na jednotlive dily (okna, sedacky, tyce, zarivky...). Tvar se nemeni, jen se sit rozpadne
# na kusy, ktere spolu nesouvisi. Vysledek: models/t89_dily.res
# godot --headless --path . -s tools/t89_dily.gd
const Mista = preload("res://scripts/mista.gd")
const DELENE = ["Karoserie", "Karoserie2", "Skla", "Skla2", "Sedacky_Z", "Sedacky_Z2", "Napravy", "Odporniky", "Palubka", "Svetla_P", "Svetla_Z", "Sklo_P", "Naraznik_P", "Zavazadla"]
var okna = {}

func _kam(n, m, b):
	# do ktereho dilu patri souvisly kousek site; "" = zaklad (skelet nebo hlavni kus)
	var c = b.get_center()
	var s = b.size
	var z2 = n.ends_with("2")
	var L = "l" if c.z < 0.0 else "p"
	var P = "2" if z2 else "1"
	if n.begins_with("Karoserie"):
		if m == "chrom" and s.x > 4.0 and b.position.y > 2.3:
			return "mad%s_%s" % [P, L]
		if m == "chrom" and s.y > 1.2:
			return "tyc%s_%02d%s" % [P, roundi((c.x + 6.0) * 5.0), L]
		if m == "svetlo_studene":
			return "zar%s_%s" % [P, L]
		if m in ["lino", "nater_f0c020"] and b.position.y > 0.6 and b.position.y < 0.8:
			return "lino%s" % P
		if m == "chrom" and s.x > 1.5 and b.position.y > 1.2 and b.position.y < 1.3 and absf(c.z) > 1.18:
			return "lista%s_%s" % [P, L]
		if m == "preklizka":
			return "zaslepka%s" % P
		if m == "zakladovka" and b.position.y > 2.7:
			return "strecha"
		if not z2 and c.x > 5.1 and absf(c.z) > 1.215 and c.y > 1.4 and c.y < 2.1:
			return "zrc_" + L
		if z2 and c.x < -5.4 and c.y > 1.1 and c.y < 1.5 and m in ["rez_plech", "ocel", "zelezo", "dira"]:
			return "nav_" + L
	elif n.begins_with("Skla"):
		for o in okna[n]:
			if o[1].grow(0.05).has_point(c):
				return o[0]
	elif n.begins_with("Sedacky"):
		var naj = 9.0
		var k = 0
		var Q = Mista.M["t89"][n]["p"]
		for i in range(Q.size()):
			var d = Q[i].distance_to(Vector2(c.x, c.z))
			if d < naj:
				naj = d
				k = i
		return "sed%s_%02d" % [P, k + 1]
	elif n == "Napravy":
		return "kardan" if m == "chrom" else ("napr_1" if c.x > 1.0 else "")
	elif n == "Odporniky":
		return "kab_" + L if m == "guma_plast" else ""
	elif n == "Palubka":
		if m == "chrom" or m.begins_with("budik_"):
			return "bud_%d" % clampi(roundi((c.z + 0.375) / 0.2) + 1, 1, 3)
		if m.begins_with("nater_"):
			return "tlacitka"
	elif n.begins_with("Svetla"):
		return L
	elif n == "Sklo_P":
		return "sterac_" + L if m == "guma_plast" and s.z < 0.6 else ""
	elif n == "Naraznik_P":
		return "" if m == "chrom" else "znacka"
	elif n == "Zavazadla":
		return "" if c.x < -0.52 else ("zav_2" if c.x < 0.2 else "zav_3")
	return ""

func _souvisle(a):
	# seznam skupin trojuhelniku, ktere drzi pohromade
	var V = a[Mesh.ARRAY_VERTEX]
	var I = a[Mesh.ARRAY_INDEX]
	var R = range(V.size())
	var f = func(x):
		while R[x] != x:
			R[x] = R[R[x]]
			x = R[x]
		return x
	var P = {}
	for i in range(V.size()):
		var k = Vector3i(V[i] * 1000.0)
		if P.has(k):
			R[f.call(i)] = f.call(P[k])
		else:
			P[k] = i
	for i in range(0, I.size(), 3):
		R[f.call(I[i])] = f.call(I[i + 1])
		R[f.call(I[i + 2])] = f.call(I[i + 1])
	var S = {}
	for i in range(0, I.size(), 3):
		var r = f.call(I[i])
		if not S.has(r):
			S[r] = [AABB(V[I[i]], Vector3.ZERO), []]
		for j in range(3):
			S[r][0] = S[r][0].expand(V[I[i + j]])
			S[r][1].append(I[i + j])
	return S.values()

func _init():
	var g = load("res://models/t89.glb").instantiate()
	var i_o = 1
	for n in ["Skla", "Skla2"]:
		okna[n] = []
		var mi = g.find_child(n, true, false)
		var K = []
		for i in range(mi.mesh.get_surface_count()):
			if mi.mesh.surface_get_material(i).resource_name == "sklo":
				for q in _souvisle(mi.mesh.surface_get_arrays(i)):
					K.append(q[0])
		K.sort_custom(func(a, b): return a.get_center().x > b.get_center().x)
		for b in K:
			var kde = "zadní" if b.size.z > 1.0 else ("vlevo" if b.get_center().z < 0.0 else "vpravo")
			okna[n].append(["okno_%02d" % i_o, b, "Okno č. %d %s" % [i_o, kde]])
			i_o += 1
	var D = []
	for n in DELENE:
		var mi = g.find_child(n, true, false)
		var K = {}                      # dil -> material -> [zdrojova plocha, indexy]
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i).resource_name
			for q in _souvisle(mi.mesh.surface_get_arrays(i)):
				var k = _kam(n, m, q[0])
				if not K.has(k):
					K[k] = {}
				if not K[k].has(m):
					K[k][m] = []
				K[k][m].append([i, q[1]])
		var kl = K.keys()
		kl.sort()
		for k in kl:
			var me = ArrayMesh.new()
			var tri = 0
			for m in K[k]:
				var st = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for q in K[k][m]:
					var a = mi.mesh.surface_get_arrays(q[0])
					for j in q[1]:
						if a[Mesh.ARRAY_NORMAL] != null:
							st.set_normal(a[Mesh.ARRAY_NORMAL][j])
						st.set_color(a[Mesh.ARRAY_COLOR][j] if a[Mesh.ARRAY_COLOR] != null else Color.WHITE)
						if a[Mesh.ARRAY_TEX_UV] != null:
							st.set_uv(a[Mesh.ARRAY_TEX_UV][j])
						else:
							st.set_uv(Vector2.ZERO)
						st.add_vertex(a[Mesh.ARRAY_VERTEX][j])
					tri += q[1].size() / 3
				st.index()
				st.commit(me)
				me.surface_set_name(me.get_surface_count() - 1, m)
			var jm = ""
			for o in okna.get(n, []):
				if o[0] == k:
					jm = o[2]
			D.append({"z": n, "k": k, "jm": jm, "mesh": me})
			print("%s / %s  %d tri  %s" % [n, k, tri, me.get_aabb()])
	g.free()
	var r = Resource.new()
	r.set_meta("d", D)
	print(ResourceSaver.save(r, "res://models/t89_dily.res", ResourceSaver.FLAG_COMPRESS), " dilu ", D.size())
	quit()
