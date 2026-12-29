extends Node3D
# PANELAK S VYTAHEM u Potravin: osm podlazi, schodiste, vytah do vsech pater a zarizeny byt 3+1 v 6. patre
const MISTO = Vector3(51.6, 0, 78)
const FL = 2.8
const Y0 = 0.3
const F = 8
const BYT = 5                # podlazi, ve kterem je muj byt
const POPIS = {"vytah": "PŘIVOLAT VÝTAH", "vytah_v": "VÝTAH\nzvolit patro", "soused": "ZAZVONIT", "vlacky": "ROZJET VLÁČKY", "byt_volny": "BYT K PRONÁJMU\nprohlédnout smlouvu"}
const PLACHTA = Vector3(10.05, 14.8, 7.31)      # reklama na zabradli balkonu
var cedulka = null
const SOUSEDI = [["Paní Nováková: Dobrý den! Už zase nejde teplá voda?", "Pan Dvořák: Tiše, dávají detektivku!", "Haf! Haf! ... nikdo neotvírá.", "Slečna Malá: Jé, sousede, půjčíte mi vajíčko?"],
	["Pan Kučera: Výtah už zase jede, sláva!", "Paní Veselá: Peču bábovku, stavte se večer.", "Nikdo není doma.", "Kluk od vedle: Můžu se někdy svézt trolejbusem?"]]
var H = null
var u = null
var telo = null
var patra = []
var byt = null
var zas = {}
var kab = null               # kabina vytahu
var kabt = null
var dvk = []                 # kridla dveri kabiny
var dv = []                  # patro -> [leve, prave, otevreni, zavora]
var p_ = 0.0                 # poloha vytahu v patrech
var cil = 0
var fronta = []
var stoji = 0.0
var vchod = []
var otv = 0.0
var bytd = null
var otb = 0.0
var sv = null
var vlak = []
var vl_s = 0.0
var vl_v = 0.0
var cisla = []
var zvoni = 0

func postav():
	u = load("res://models/d_panelak_vytah.glb").instantiate()
	u.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), MISTO)
	add_child(u)
	telo = StaticBody3D.new()
	telo.collision_layer = 1
	telo.collision_mask = 0
	telo.transform = u.transform
	add_child(telo)
	var s = _n("Srazka")
	var cs = CollisionShape3D.new()
	cs.shape = s.mesh.create_trimesh_shape()
	cs.shape.backface_collision = true
	telo.add_child(cs)
	s.queue_free()
	for k in range(F):
		patra.append(_n("Patro_%d" % k))
		var a = _n("Dvere_vytah_%d_L" % k)
		var b = _n("Dvere_vytah_%d_P" % k)
		dv.append([a, b, 0.0, _zavora(Vector3(1.5, Y0 + k * FL + 1.05, -1.76), Vector3(1.2, 2.1, 0.08))])
		for d in [a, b]:
			d.set_meta("x", d.position.x)
			d.visibility_range_end = 45.0
	byt = [_n("Byt"), _n("Televize"), _n("Dvere_balkon"), _n("Vlacek")]
	zas = {"byt": _n("Zaslep_byt"), "schody": _n("Zaslep_schody"), "vchod": _n("Zaslep_vchod")}
	kab = _n("Vytah")
	kabt = AnimatableBody3D.new()
	kabt.collision_layer = 1
	kabt.collision_mask = 0
	kabt.sync_to_physics = false
	for q in [[Vector3(0, -0.06, 0.05), Vector3(1.9, 0.12, 2.1)], [Vector3(-0.92, 1.2, 0), Vector3(0.08, 2.4, 2)], [Vector3(0.92, 1.2, 0), Vector3(0.08, 2.4, 2)], [Vector3(0, 1.2, -0.97), Vector3(1.9, 2.4, 0.08)], [Vector3(-0.78, 1.2, 0.95), Vector3(0.34, 2.4, 0.1)], [Vector3(0.78, 1.2, 0.95), Vector3(0.34, 2.4, 0.1)], [Vector3(0, 2.4, 0), Vector3(1.9, 0.1, 2)]]:
		var c = CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = q[1]
		c.position = q[0]
		kabt.add_child(c)
	kab.add_child(kabt)
	dvk = [_n("Vytah_dvere_L"), _n("Vytah_dvere_P")]
	vchod = [_n("Dvere_vchod_L"), _n("Dvere_vchod_P"), _zavora(Vector3(0, Y0 + 1.1, 5.56), Vector3(1.5, 2.2, 0.08))]
	for d in dvk + [vchod[0], vchod[1]]:
		d.set_meta("x", d.position.x)
	bytd = [_n("Dvere_byt"), _zavora(Vector3(3.25, Y0 + BYT * FL + 1.0, -0.3), Vector3(0.08, 2.0, 0.9))]
	for i in range(3):
		vlak.append(_n("Vlacek_%d" % i))
	sv = OmniLight3D.new()
	sv.omni_range = 7.5
	sv.light_color = Color(1, 0.93, 0.8)
	sv.shadow_enabled = false
	sv.visible = false
	add_child(sv)
	_napisy()
	for x in u.find_children("*", "MeshInstance3D", true, false):
		if x.name != "Plast_domu" and x.name != "Vchod":
			x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			x.visibility_range_end = 300.0 if x.name == "Plast_domu" else 110.0
		for i in range(x.mesh.get_surface_count()):
			var m = x.mesh.surface_get_material(i)
			if m != null and m.resource_name == "okno_sviti" and not m in H.okna_sv:
				H.okna_sv.append(m)
	# chodnik od vchodu k zastavkam u silnice
	H._plocha(59.2, 60.5, 60.9, 81.5, 0.013, H._mat("zem_kocky", 0.5))
	H._plocha(57.2, 75.2, 59.2, 80.8, 0.013, H._mat("zem_kocky", 0.5))
	_ukaz(Vector3(0, -99, 0), 999.0)

func _n(nm):
	return u.find_child(nm, true, false)

func _zavora(p, v):
	var b = StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var c = CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = v
	b.add_child(c)
	b.position = p
	u.add_child(b)
	return b

func _lab(s, p, ry, v, c = Color(0.15, 0.17, 0.2)):
	var l = Label3D.new()
	l.text = s
	l.font_size = 64
	l.pixel_size = v / 64.0
	l.outline_size = 0
	l.modulate = c
	l.position = p
	l.rotation.y = ry
	l.visibility_range_end = 30.0
	u.add_child(l)
	return l

func _napisy():
	for k in range(F):
		var y = Y0 + k * FL
		_lab("PŘÍZEMÍ" if k == 0 else "%d. PATRO" % k, Vector3(1.5, y + 2.4, -1.69), 0.0, 0.17, Color(0.2, 0.35, 0.3))
		cisla.append(_lab("0", Vector3(1.5, y + 2.23, -1.66), 0.0, 0.11, Color(1, 0.45, 0.15)))
		_lab(["", "Novákovi", "Dvořák", "Malá", "Kučera", "Veselí", "Procházka", "Horákovi"][k] if k else "Domovník", Vector3(-3.17, y + 1.195, 0.34), PI * 0.5, 0.045)
	cedulka = _lab("K PRONÁJMU", Vector3(3.17, Y0 + BYT * FL + 1.195, 0.34), -PI * 0.5, 0.05, Color(0.7, 0.15, 0.1))
	_lab("SÍDLIŠTĚ 1304", Vector3(0, Y0 + 2.6, 7.46), 0.0, 0.24, Color(1, 1, 1))
	_lab("DOMOVNÍ ŘÁD", Vector3(3.08, Y0 + 1.86, 2.3), -PI * 0.5, 0.09)
	_lab("SKLEP", Vector3(-2.47, Y0 + 2.07, -1.68), 0.0, 0.08, Color(1, 1, 1))
	cisla.append(_lab("0", Vector3(2.345, 0, 0), 0.0, 0.09, Color(1, 0.45, 0.15)))
	var l = cisla[-1]
	l.reparent(kab, false)
	l.position = Vector3(0.845, 1.58, 0.5)
	l.rotation.y = -PI * 0.5

func _ukaz(q, d):
	# kresli se jen to, co je opravdu videt
	var kp = clampi(int(floor((q.y - Y0 + 0.3) / FL)), 0, F - 1)
	var uv = uvnitr(q)
	for k in range(F):
		patra[k].visible = uv and absi(k - kp) <= 1 or k == 0 and d < 45.0 and q.y < 3.0
	var b = uv and absi(kp - BYT) <= 1 or not uv and d < 34.0
	for x in byt:
		x.visible = b
	bytd[0].visible = b
	zas["byt"].visible = not b
	zas["schody"].visible = not uv
	zas["vchod"].visible = not patra[0].visible

func uvnitr(q):
	return absf(q.x) < 13.0 and q.z > -5.8 and q.z < 5.8 and q.y > -0.5 and q.y < 24.0 or q.y > 10.0 and q.y < 20.0 and absf(q.x) < 13.0 and q.z > 5.0 and q.z < 7.3

func moje():
	return telo.global_transform.affine_inverse() * H.hrac.global_position

func patro(q):
	return clampi(int(floor((q.y - Y0 + 0.3) / FL)), 0, F - 1)

func krok(d):
	if H.hrac == null:
		return
	var ja = H.mesto._kde()
	var dal = Vector2(ja.x - MISTO.x, ja.z - MISTO.z).length()
	if dal > 90.0:
		if sv.visible or zas["byt"].visible == false or patra[0].visible:
			sv.visible = false
			_ukaz(Vector3(0, -99, 0), 999.0)
		return
	var q = moje() if H.v_aute == null else Vector3(0, -99, 0)
	_ukaz(q, dal)
	var uv = uvnitr(q)
	sv.visible = uv and (not H.sml.v_byte() or H.sml.proud())
	if uv:
		sv.position = H.hrac.global_position + Vector3(0, 2.0, 0)
		sv.light_energy = 0.55 + 0.35 * [0.0, 0.5, 1.0, H.vlaky.tma][H.noc]
	# vchod
	var c = 1.0 if H.v_aute == null and Vector2(q.x, q.z - 5.5).length() < 2.6 and q.y < 2.0 else 0.0
	if otv != c:
		if otv == 0.0:
			H.zvuk3("dvere", telo.global_transform * Vector3(0, 1.3, 5.5), -14.0)
		otv = move_toward(otv, c, d * 1.6)
		vchod[0].position.x = vchod[0].get_meta("x") - otv * 0.68
		vchod[1].position.x = vchod[1].get_meta("x") + otv * 0.68
		vchod[2].collision_layer = 0 if otv > 0.6 else 1
	# dvere bytu
	c = 1.0 if H.v_aute == null and patro(q) == BYT and Vector2(q.x - 3.25, q.z + 0.3).length() < 1.5 and (H.sml.bydlim() or q.x > 3.3) else 0.0
	if otb != c:
		if otb == 0.0:
			H.zvuk3("cvak", H.hrac.global_position, -8.0)
		otb = move_toward(otb, c, d * 2.2)
		bytd[0].rotation.y = 1.62 * smoothstep(0.0, 1.0, otb)
		bytd[1].collision_layer = 0 if otb > 0.35 else 1
	_vytah(d, q)
	# vlacky na stole
	if byt[0].visible:
		vl_v = move_toward(vl_v, 0.0, d * 0.012)
		vl_s = fposmod(vl_s + minf(vl_v, 0.35) * d, TAU)
		for i in range(3):
			var a = vl_s - i * 0.215
			var p = Vector3(0.66 * cos(a), 0, 0.85 * sin(a))
			var t = Vector3(-0.66 * sin(a), 0, 0.85 * cos(a)).normalized()
			vlak[i].transform = Transform3D(Basis(t, Vector3.UP, t.cross(Vector3.UP)), p)

# ------------------------------------------------------------ VYTAH
func v_kabine(q):
	return absf(q.x - 1.5) < 0.95 and q.z < -1.8 and q.z > -3.9 and absf(q.y - (Y0 + p_ * FL)) < 1.0

func _dvere(k, o):
	var x = dv[k]
	x[2] = o
	for i in [0, 1]:
		x[i].position.x = x[i].get_meta("x") + (-1.0 if i == 0 else 1.0) * o * 0.56
		if absf(p_ - k) < 0.02:
			dvk[i].position.x = dvk[i].get_meta("x") + (-1.0 if i == 0 else 1.0) * o * 0.56
	x[3].collision_layer = 0 if o > 0.7 else 1

func _vytah(d, q):
	var tu = roundi(p_)
	if absf(p_ - cil) > 0.001:
		if dv[tu][2] > 0.0 and absf(p_ - tu) < 0.001:      # nejdriv zavrit
			var ve = absf(q.x - 1.5) < 0.7 and q.z < -1.35 and q.z > -2.05 and patro(q) == tu
			_dvere(tu, move_toward(dv[tu][2], 1.0 if ve else 0.0, d * 1.1))
			return
		var zb = absf(cil - p_)
		stoji = minf(stoji + d * 0.5, 0.62)                  # rozjezd
		p_ = move_toward(p_, float(cil), d * minf(stoji, 0.1 + zb * 0.9))
		if absf(p_ - cil) < 0.002:
			p_ = float(cil)
			stoji = 0.0
			H.zvuk3("cvak", kab.global_position, -4.0)
	else:
		_dvere(tu, move_toward(dv[tu][2], 1.0 if fronta.is_empty() else 0.0, d * 1.1))
		stoji += d
		if not fronta.is_empty() and stoji > 2.0:
			cil = fronta.pop_front()
			stoji = 0.0
	kab.position.y = Y0 + p_ * FL
	for l in cisla:
		l.text = str(roundi(p_)) + ("  ▲" if cil > p_ + 0.01 else ("  ▼" if cil < p_ - 0.01 else ""))

func jed(k):
	if k == cil and absf(p_ - k) < 0.01:
		return
	if absf(p_ - cil) < 0.001:
		cil = k
		stoji = 0.0
	elif not k in fronta and k != cil:
		fronta.append(k)

func _volba(k):
	H.hud.sez_zavri()
	if v_kabine(moje()):
		jed(k)

# ------------------------------------------------------------ CO SE TU DA DELAT
func co():
	if u == null or H.v_aute != null or H.hrac.global_position.distance_to(MISTO) > 32.0:
		return ""
	var q = moje()
	if not uvnitr(q):
		return ""
	if v_kabine(q):
		return "vytah_v" if absf(p_ - cil) < 0.001 else ""
	var k = patro(q)
	var y = q.y - Y0 - k * FL
	if absf(y) < 0.5 and Vector2(q.x - 1.2, q.z + 1.3).length() < 1.3 and q.z < 0.0 and (absf(p_ - k) > 0.01 or dv[k][2] < 0.05) and cil != k and not k in fronta:
		return "vytah"
	if k == BYT and q.x > 3.3 and H.sml.bydlim():
		for b in [["Bod_postel", "domu", 1.4], ["Bod_lednice", "lednice", 1.0], ["Bod_sprcha", "sprcha", 1.0], ["Bod_gauc", "gauc", 1.5], ["Bod_vlacky", "vlacky", 1.3]]:
			var n = _n(b[0]).position
			if Vector2(q.x - n.x, q.z - n.z).length() < b[2]:
				return b[1]
	if absf(y) < 0.5 and absf(absf(q.x) - 2.75) < 0.6 and absf(q.z + 0.3) < 0.75 and not (k == BYT and q.x > 0.0):
		return "soused"
	if k == BYT and not H.sml.bydlim() and absf(y) < 0.5 and absf(q.x - 2.6) < 0.7 and absf(q.z + 0.3) < 0.9:
		return "byt_volny"
	return ""

func udelej(k):
	if k == "vytah":
		jed(patro(moje()))
		H.zvuk3("cvak", H.hrac.global_position, -4.0)
	elif k == "vytah_v":
		var R = []
		for i in range(F):
			var tu = absf(p_ - i) < 0.01
			R.append(["PŘÍZEMÍ" if i == 0 else ("%d. PATRO%s" % [i, "\nmůj byt" if i == BYT and H.sml.bydlim() else ""]), _volba.bind(i), Color(0.45, 0.28, 0.06, 0.95) if tu else Color(0.12, 0.22, 0.3, 0.95)])
		H.hud.seznam("VÝTAH: kam to bude?", R)
	elif k == "soused":
		H.zvuk3("cvak", H.hrac.global_position)
		var q = moje()
		zvoni += 1
		H.zprava(SOUSEDI[1 if q.x > 0.0 else 0][(patro(q) + zvoni) % 4], 4.0)
	elif k == "byt_volny":
		H.tel.ukaz()
		H.tel.smlouva("byt")
	elif k == "vlacky":
		if not H.sml.smim(k):
			return
		vl_v = 0.9
		H.zvuk3("cvak", H.hrac.global_position)
		H.zprava("Vláčky se rozjely!", 3.0)
