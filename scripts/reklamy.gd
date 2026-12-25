extends Node3D
# VLASTNI REKLAMY: hrac si napise nazev, slogan, zvoli barvy, vzor a obrazek.
# Polep pak jezdi na autobusech v provozu, na billboardech a kdyz chce, i na jeho vlastnim voze.
var H = null
const BARVY = [["ČERVENÁ", Color(0.8, 0.08, 0.08)], ["ZELENÁ", Color(0.05, 0.45, 0.2)], ["MODRÁ", Color(0.05, 0.25, 0.65)], ["ŽLUTÁ", Color(0.98, 0.78, 0.05)], ["ORANŽOVÁ", Color(0.95, 0.42, 0.03)], ["FIALOVÁ", Color(0.42, 0.12, 0.55)], ["RŮŽOVÁ", Color(0.95, 0.35, 0.6)], ["TYRKYSOVÁ", Color(0.05, 0.6, 0.62)], ["BÍLÁ", Color(0.96, 0.96, 0.94)], ["ČERNÁ", Color(0.08, 0.08, 0.1)]]
const VZORY = ["BEZ VZORU", "ŠIKMÉ PRUHY", "PUNTÍKY", "VLNA", "PAPRSKY"]
const OBR = ["BEZ OBRÁZKU", "SRDCE", "HVĚZDA", "SLUNCE", "HRNEK KÁVY", "VLOČKA", "AUTOBUS", "DORT"]
var R = [["PEKAŘSTVÍ U JIRKY", "Rohlíky ještě teplé!", 3, 0, 4, 7], ["AUTOSERVIS TĚSTO", "Spravíme i to, co nejde", 2, 8, 1, 2], ["KAVÁRNA NÁDRAŽÍ", "Vlak má zpoždění? Dej si kafe.", 5, 3, 2, 4], ["", "", 1, 8, 3, 0]]
var vyb = 0
var moje = -1                # ktera reklama je na mem voze
var verze = 0
var vp = []                  # SubViewporty s hotovym polepem
var pl = []
var pole = []
var nahled = null
var maty = {}
var bil = []

const S_POLEP = "shader_type spatial;
render_mode cull_back;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 obl = vec4(-4.0, 2.0, 0.4, 2.3);
varying vec3 p;
varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; VERTEX += NORMAL * 0.005; }
void fragment() {
	if (n.z * sign(p.z) < 0.6 || abs(p.z) < 0.95 || p.x < obl.x || p.x > obl.y || p.y < obl.z || p.y > obl.w) discard;
	float u = (p.x - obl.x) / (obl.y - obl.x);
	if (p.z < 0.0) u = 1.0 - u;
	ALBEDO = texture(tex, vec2(u, 1.0 - (p.y - obl.z) / (obl.w - obl.z))).rgb;
	ROUGHNESS = 0.4;
}"

class Platno extends Control:
	var W = null
	var i = 0
	func _draw():
		W.kresli(self, W.R[i])

func priprav():
	for i in range(R.size()):
		var v = SubViewport.new()
		v.size = Vector2i(1024, 320)
		v.disable_3d = true
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(v)
		var c = Platno.new()
		c.W = self
		c.i = i
		c.size = Vector2(1024, 320)
		v.add_child(c)
		vp.append(v)
		pl.append(c)

func obnov(i):
	pl[i].queue_redraw()
	vp[i].render_target_update_mode = SubViewport.UPDATE_ONCE

func je(i):
	return i >= 0 and i < R.size() and R[i][0].strip_edges() != ""

func platne():
	return range(R.size()).filter(je)

func kresli(c, r):
	var S = Vector2(1024, 320)
	var b = BARVY[r[2]][1]
	var t = BARVY[r[3]][1]
	var b2 = b.lightened(0.22) if b.get_luminance() < 0.6 else b.darkened(0.12)
	c.draw_rect(Rect2(Vector2.ZERO, S), b)
	match r[4]:
		1:
			for k in range(-4, 16):
				var x = k * 90.0
				c.draw_colored_polygon(PackedVector2Array([Vector2(x, 320), Vector2(x + 45, 320), Vector2(x + 205, 0), Vector2(x + 160, 0)]), b2)
		2:
			for y in range(5):
				for x in range(15):
					c.draw_circle(Vector2(x * 76 + (38 if y % 2 else 0), y * 76 + 8), 17, b2)
		3:
			var P = PackedVector2Array([Vector2(0, 320)])
			for x in range(0, 1025, 32):
				P.append(Vector2(x, 225 + 32 * sin(x * 0.0123)))
			P.append(Vector2(1024, 320))
			c.draw_colored_polygon(P, b2)
		4:
			for k in range(18):
				var a = k * TAU / 18.0
				c.draw_colored_polygon(PackedVector2Array([Vector2(170, 160), Vector2(170, 160) + Vector2.from_angle(a) * 1200, Vector2(170, 160) + Vector2.from_angle(a + TAU / 36.0) * 1200]), b2)
	var x0 = 36.0
	if r[5] > 0:
		x0 = 310.0
		_obrazek(c, r[5], Vector2(165, 160), t, b)
	_napis(c, r[0], Vector2(x0, 0), 1024 - x0 - 34, 100, 128 if r[1].strip_edges() != "" else 180, t, b)
	_napis(c, r[1], Vector2(x0, 0), 1024 - x0 - 34, 54, 200, t, b)

func _napis(c, s, p, w, v, y, t, b):
	if s.strip_edges() == "":
		return
	var f = ThemeDB.fallback_font
	while v > 14 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, v).x > w:
		v -= 2
	c.draw_string_outline(f, Vector2(p.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, w, v, 12, b.darkened(0.45) if t.get_luminance() > 0.45 else Color(1, 1, 1, 0.75))
	c.draw_string(f, Vector2(p.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, w, v, t)

func _obrazek(c, k, o, t, b):
	var bi = Color(0.98, 0.97, 0.94)
	c.draw_circle(o, 118, bi)
	c.draw_arc(o, 118, 0, TAU, 48, t, 10.0)
	var ce = Color(0.85, 0.1, 0.12)
	match k:
		1:
			var P = PackedVector2Array()
			for i in range(40):
				var a = i * TAU / 40.0
				P.append(o + Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * 4.6)
			c.draw_colored_polygon(P, ce)
		2:
			var P = PackedVector2Array()
			for i in range(10):
				P.append(o + Vector2.from_angle(-PI * 0.5 + i * TAU / 10.0) * (88.0 if i % 2 == 0 else 37.0))
			c.draw_colored_polygon(P, Color(0.97, 0.7, 0.05))
		3:
			for i in range(12):
				c.draw_line(o, o + Vector2.from_angle(i * TAU / 12.0) * 92, Color(0.97, 0.6, 0.05), 11.0)
			c.draw_circle(o, 52, Color(1.0, 0.8, 0.1))
		4:
			c.draw_arc(o + Vector2(52, 6), 26, -PI * 0.5, PI * 0.5, 16, ce, 12.0)
			c.draw_rect(Rect2(o + Vector2(-60, -32), Vector2(110, 82)), ce)
			c.draw_rect(Rect2(o + Vector2(-60, -32), Vector2(110, 14)), Color(0.3, 0.17, 0.08))
			c.draw_rect(Rect2(o + Vector2(-76, 56), Vector2(142, 10)), ce.darkened(0.3))
			for x in [-34, -4, 26]:
				c.draw_polyline(PackedVector2Array([o + Vector2(x, -42), o + Vector2(x + 9, -54), o + Vector2(x - 5, -66), o + Vector2(x + 4, -80)]), Color(0.55, 0.55, 0.58), 6.0)
		5:
			var m = Color(0.2, 0.55, 0.85)
			for i in range(6):
				var d = Vector2.from_angle(i * TAU / 6.0)
				c.draw_line(o, o + d * 90, m, 9.0)
				for s in [-0.7, 0.7]:
					c.draw_line(o + d * 54, o + d * 54 + d.rotated(s) * 28, m, 7.0)
		6:
			c.draw_rect(Rect2(o + Vector2(-88, -48), Vector2(176, 84)), Color(0.08, 0.5, 0.25))
			for x in range(4):
				c.draw_rect(Rect2(o + Vector2(-78 + x * 41, -36), Vector2(33, 34)), Color(0.7, 0.85, 0.95))
			for x in [-48, 50]:
				c.draw_circle(o + Vector2(x, 38), 21, Color(0.1, 0.1, 0.1))
				c.draw_circle(o + Vector2(x, 38), 9, Color(0.7, 0.7, 0.7))
		7:
			c.draw_rect(Rect2(o + Vector2(-74, 4), Vector2(148, 58)), Color(0.6, 0.35, 0.16))
			c.draw_rect(Rect2(o + Vector2(-74, -12), Vector2(148, 24)), Color(0.98, 0.65, 0.75))
			for x in range(5):
				c.draw_circle(o + Vector2(-60 + x * 30, 12), 13, Color(0.98, 0.65, 0.75))
			for x in [-40, 0, 40]:
				c.draw_rect(Rect2(o + Vector2(x - 4, -50), Vector2(8, 38)), Color(0.2, 0.5, 0.85))
				c.draw_circle(o + Vector2(x, -58), 8, Color(1.0, 0.7, 0.1))

# ------------------------------------------------------------ POLEP NA VOZE
func mat(typ, i, dalsi):
	var k = "%s|%d|%d" % [typ, i, dalsi.get_instance_id() if dalsi != null else 0]
	if not maty.has(k):
		var s = Shader.new()
		if not maty.has("sh"):
			s.code = S_POLEP
			maty["sh"] = s
		var m = ShaderMaterial.new()
		m.shader = maty["sh"]
		var q = H.vlaky.Vozidlo.TYPY[typ]["box"][0]
		m.set_shader_parameter("tex", vp[i].get_texture())
		m.set_shader_parameter("obl", Vector4(q[0] + 0.35, q[3] - 2.0, 0.4, 2.32))
		m.next_pass = dalsi
		maty[k] = m
	return maty[k]

func na_npc(m, typ, lak):
	# asi na polovine autobusu v provozu
	var L = platne()
	if m.has_meta("rek"):
		polep_npc(m, typ, lak, m.get_meta("rek"))
		return
	if L.is_empty() or H.vlaky.Vozidlo.DRUH[typ] == "auto" or typ in ["p20", "t89"] or randf() < 0.4:
		return
	polep_npc(m, typ, lak, L.pick_random())

func polep_npc(m, typ, lak, i):
	var te = m.get_node_or_null("telo")
	if te == null:
		return
	m.set_meta("rek", i)
	lak.next_pass = mat(typ, i, lak.next_pass)
	for k in range(te.mesh.get_surface_count()):
		var x = te.get_active_material(k)
		if x != lak and x.has_meta("rek"):
			continue
		if x != lak and x is StandardMaterial3D and x.resource_name in ["lak2", "guma_plast", "sklo", "sklo_tmave"]:
			var y = x.duplicate()
			y.next_pass = mat(typ, i, x.next_pass)
			y.set_meta("rek", true)
			te.set_surface_override_material(k, y)

# ------------------------------------------------------------ BILLBOARDY
func billboardy():
	var zd = H.kraj.osa(-330.0)
	for q in [[11.0, 246.0, 0.0], [139.5, 233.0, 0.0], [-330.0, zd + 15.0, PI * 0.5 + 0.35]]:
		var y = H.mesto.zem(q[0], q[1])
		var u = Node3D.new()
		u.transform = Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], y, q[1]))
		add_child(u)
		var kv = func(p, v, c):
			var a = MeshInstance3D.new()
			a.mesh = BoxMesh.new()
			a.mesh.size = v
			a.material_override = H._barva(c)
			a.position = p
			a.visibility_range_end = 260.0
			u.add_child(a)
		kv.call(Vector3(0, 3.4, 0), Vector3(6.6, 2.2, 0.14), Color(0.25, 0.26, 0.28))
		for x in [-2.4, 2.4]:
			kv.call(Vector3(x, 0.9, 0), Vector3(0.18, 2.8, 0.18), Color(0.4, 0.41, 0.43))
			H._zed(q[0] + cos(q[2]) * x - 0.15, q[1] - sin(q[2]) * x - 0.15, q[0] + cos(q[2]) * x + 0.15, q[1] - sin(q[2]) * x + 0.15, 3.0)
		for s in [0.0, PI]:
			var a = MeshInstance3D.new()
			a.mesh = QuadMesh.new()
			a.mesh.size = Vector2(6.4, 2.0)
			a.rotation.y = s
			a.position = Vector3(0, 3.4, 0.08 if s == 0.0 else -0.08)
			a.visibility_range_end = 260.0
			var m = StandardMaterial3D.new()
			m.roughness = 0.8
			a.material_override = m
			u.add_child(a)
			bil.append(a)
	_bil()

func _bil():
	var L = platne()
	for i in range(bil.size()):
		var j = L[i % L.size()] if not L.is_empty() else 0
		bil[i].material_override.albedo_texture = vp[j].get_texture()

# ------------------------------------------------------------ OBRAZOVKA
func hud_priprav(hud):
	var A = Vector2.ZERO
	hud.skupina("rek")
	var g = hud.skup["rek"]
	var po = ColorRect.new()
	po.color = Color(0.03, 0.05, 0.05, 0.96)
	po.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.add_child(po)
	for q in [["NÁZEV FIRMY NEBO VÝROBKU", 24, 460, 24], ["SLOGAN", 500, 620, 42]]:
		hud.popis(g, 18, A, Vector2(q[1], 12), q[2], 0).text = q[0]
		var le = LineEdit.new()
		le.position = Vector2(q[1], 42)
		le.size = Vector2(q[2], 58)
		le.max_length = q[3]
		le.add_theme_font_size_override("font_size", 25)
		var j = pole.size()
		le.text_changed.connect(func(s): _pis(j, s))
		g.add_child(le)
		pole.append(le)
	var se = Color(0.14, 0.18, 0.2, 0.95)
	for i in range(4):
		hud.tlac("rek", "r_%d" % i, "", A, Vector2(24 + i * 275, 112), Vector2(267, 58), vyber.bind(i), se, 17)
	hud.tlac("rek", "r_b", "", A, Vector2(24, 182), Vector2(267, 62), zmen.bind(2, BARVY.size()), Color(0.08, 0.28, 0.5, 0.95), 18)
	hud.tlac("rek", "r_p", "", A, Vector2(299, 182), Vector2(267, 62), zmen.bind(3, BARVY.size()), Color(0.08, 0.28, 0.5, 0.95), 18)
	hud.tlac("rek", "r_v", "", A, Vector2(574, 182), Vector2(267, 62), zmen.bind(4, VZORY.size()), Color(0.08, 0.28, 0.5, 0.95), 18)
	hud.tlac("rek", "r_o", "", A, Vector2(849, 182), Vector2(267, 62), zmen.bind(5, OBR.size()), Color(0.08, 0.28, 0.5, 0.95), 18)
	nahled = TextureRect.new()
	nahled.position = Vector2(24, 258)
	nahled.size = Vector2(816, 255)
	nahled.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.add_child(nahled)
	hud.tlac("rek", "r_m", "", A, Vector2(856, 258), Vector2(260, 78), na_muj, Color(0.42, 0.24, 0.02, 0.95), 18)
	hud.tlac("rek", "r_s", "SMAZAT REKLAMU", A, Vector2(856, 346), Vector2(260, 60), smaz, Color(0.4, 0.1, 0.07, 0.95), 18)
	hud.tlac("rek", "r_z", "ULOŽIT A ZAVŘÍT", A, Vector2(856, 416), Vector2(260, 97), zavri, Color(0.1, 0.45, 0.2, 0.95), 22)
	hud.popis(g, 17, A, Vector2(24, 526), 1090, 0).text = "Polep uvidíš na autobusech, které jezdí kolem, na billboardech u silnic a po ťuknutí i na svém trolejbusu nebo autobusu."
	g.visible = false

func otevri():
	H.hud.pust_vse()
	H.hud.skup["menu"].visible = false
	H.hud.skup["rek"].visible = true
	vyber(vyb)

func _pis(j, s):
	R[vyb][j] = s
	obnov(vyb)
	_popisky()

func vyber(i):
	vyb = i
	for j in range(2):
		pole[j].text = R[i][j]
	nahled.texture = vp[i].get_texture()
	obnov(i)
	_popisky()

func zmen(k, n):
	R[vyb][k] = (R[vyb][k] + 1) % n
	if k in [2, 3] and R[vyb][2] == R[vyb][3]:      # stejna barva pisma a podkladu by nesla precist
		R[vyb][k] = (R[vyb][k] + 1) % n
	obnov(vyb)
	_popisky()

func _popisky():
	var r = R[vyb]
	for i in range(4):
		H.hud.text("r_%d" % i, ("▶ " if i == vyb else "") + (R[i][0] if je(i) else "PRÁZDNÁ %d" % (i + 1)))
	H.hud.text("r_b", "PODKLAD: " + BARVY[r[2]][0])
	H.hud.text("r_p", "PÍSMO: " + BARVY[r[3]][0])
	H.hud.text("r_v", "VZOR: " + VZORY[r[4]])
	H.hud.text("r_o", "OBRÁZEK: " + OBR[r[5]])
	H.hud.text("r_m", "NA MÉM VOZE:\n" + ("ANO" if moje == vyb else ("JINÁ" if je(moje) else "NE")))

func na_muj():
	moje = -1 if moje == vyb else vyb
	_popisky()

func smaz():
	R[vyb][0] = ""
	R[vyb][1] = ""
	if moje == vyb:
		moje = -1
	vyber(vyb)

func zavri():
	for i in range(R.size()):
		obnov(i)
	verze += 1
	_bil()
	H.vlaky._npc_pryc()          # doprava prijede uz s novymi polepy
	H.hud.skup["rek"].visible = false
	H.menu()

func uloz():
	return {"R": R, "moje": moje}

func nacti(s):
	if not s is Dictionary or not s.get("R") is Array:
		return
	for i in range(mini(R.size(), s["R"].size())):
		var q = s["R"][i]
		if q is Array and q.size() == 6:
			R[i] = [str(q[0]).left(24), str(q[1]).left(42), clampi(int(q[2]), 0, BARVY.size() - 1), clampi(int(q[3]), 0, BARVY.size() - 1), clampi(int(q[4]), 0, VZORY.size() - 1), clampi(int(q[5]), 0, OBR.size() - 1)]
			obnov(i)
	moje = clampi(int(s.get("moje", -1)), -1, R.size() - 1)
	verze += 1
