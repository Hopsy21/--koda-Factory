extends RefCounted
# SEDICI LIDE: tela upecena v tools/tela.gd (k = kamaradi, c = ostatni; r = ridic autobusu, a = ridic auta, s = cestujici),
# mista na sedackach jsou predpocitana v mista.gd (tools/mista.gd)
const Mista = preload("res://scripts/mista.gd")
const CIZICH = 8

static func telo(nm):
	return load("res://models/tela/%s.res" % nm)

static func clovek(i, p, kde, dal = 45.0, nm = ""):
	var n = MeshInstance3D.new()
	n.mesh = telo(nm if nm != "" else "c%d_s" % (int(i) % CIZICH))
	n.position = p
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = dal
	n.lod_bias = 0.35 if nm == "" else 1.0
	kde.add_child(n)
	return n

static func mista(typ):
	return Mista.M.get(typ, {})
