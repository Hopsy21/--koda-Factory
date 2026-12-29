extends "res://tools/test.gd"
# VYROBA MASKY SNEHU: snimky mapy shora, bila = trava a hlina. Spousti se s obrazovkou: -s tools/snih.gd -- 990
const X0 = -1800.0
const Z0 = -150.0
const SI = 4096
const VY = 1240
func cast990():
	root.size = Vector2i(1024, 620)
	var C = Camera3D.new()
	root.add_child(C)
	C.projection = Camera3D.PROJECTION_ORTHOGONAL
	C.keep_aspect = Camera3D.KEEP_HEIGHT
	C.size = 310.0
	C.near = 0.05
	C.far = 1.6
	M.hud.visible = false
	M.sez.volba = 5
	M.sez.nastav()
	M.sez.krok(9.0)
	M.vlaky._npc_pryc()
	M.set_physics_process(false)
	M.set_process(false)
	var env = M.prostredi
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.fog_enabled = false
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.adjustment_enabled = false
	var bi = StandardMaterial3D.new()
	bi.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ce = bi.duplicate()
	ce.albedo_color = Color.BLACK
	var O = null
	for den in [1.0, 51.0]:
		M.vlaky.den = int(den)
		M.vlaky.cas = 600.0
		M.stavby._krok_dne(true)
		M.zel.krok_dne(true)
		await w(0.5)
		var B = Image.create(SI, VY, false, Image.FORMAT_L8)
		for iz in range(2):
			for ix in range(4):
				var st = Vector3(X0 + 256.0 + ix * 512.0, 1.0, Z0 + 155.0 + iz * 310.0)
				M.hrac.global_position = Vector3(st.x, 0.3, st.z)
				M.zel.krok_dne(true)
				for mi in M.find_children("*", "GeometryInstance3D", true, false):
					if mi is Label3D or mi is CPUParticles3D or mi is GPUParticles3D:
						mi.visible = false
						continue
					mi.visibility_range_end = 0.0
					if mi is MultiMeshInstance3D:
						mi.material_override = ce
						continue
					if not mi is MeshInstance3D or mi.mesh == null:
						continue
					if mi.material_override != null:
						if mi.material_override != bi and mi.material_override != ce:
							mi.material_override = bi if _tr(mi.material_override) else ce
						continue
					for k in range(mi.mesh.get_surface_count()):
						var m = mi.get_surface_override_material(k)
						if m == bi or m == ce:
							continue
						if m == null:
							m = mi.mesh.surface_get_material(k)
						mi.set_surface_override_material(k, bi if m != null and _tr(m) or mi.mesh.surface_get_name(k) == "trava" else ce)
				C.global_position = st
				C.rotation = Vector3(-PI * 0.5, 0, 0)
				C.make_current()
				await w(0.15)
				C.make_current()
				await process_frame
				await process_frame
				var im = root.get_texture().get_image()
				im.convert(Image.FORMAT_L8)
				B.blit_rect(im, Rect2i(0, 0, 1024, 620), Vector2i(ix * 1024, iz * 620))
		if O == null:
			O = B
		else:
			var a = O.get_data()
			var b = B.get_data()
			for i in range(a.size()):
				a[i] = 255 if a[i] > 120 and b[i] > 120 else 0
			O.set_data(SI, VY, false, Image.FORMAT_L8, a)
	_uprav(O)
	print("maska hotova")

func _uprav(O):
	# dalnice a vsechno, co neni v rovine nula, je bez vrstvy snehu
	for j in range(0, VY, 4):
		for i in range(0, SI, 4):
			if M.kraj.od_dalnice(X0 + i * 0.5 + 1.0, Z0 + j * 0.5 + 1.0) < 12.0:
				O.fill_rect(Rect2i(i, j, 4, 4), Color.BLACK)
	for j in range(0, VY, 2):
		for i in range(0, SI, 2):
			if O.get_pixel(i, j).r > 0.5 or O.get_pixel(i + 1, j + 1).r > 0.5:
				if M.mesto.zem(X0 + i * 0.5 + 0.5, Z0 + j * 0.5 + 0.5) != 0.0:
					O.fill_rect(Rect2i(i, j, 2, 2), Color.BLACK)
	O.save_png("res://tools/snih_maska.png")
	ResourceSaver.save(O, "res://models/snih_maska.res", ResourceSaver.FLAG_COMPRESS)

func _tr(m):
	var z = M.sez.zeme
	if z.has(m):
		return z[m][0] in ["zem_trava", "zem_hlina"]
	return m.resource_name in ["trava", "zem_trava"]

func cast991():
	# jen doplneni hotove masky (bez obrazovky)
	_uprav(load("res://models/snih_maska.res"))
	print("maska upravena")
