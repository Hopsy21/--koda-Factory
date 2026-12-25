extends RefCounted
# Upeceny svet: silnice, koleje, kopce a trasy vychazeji vzdy stejne, tak se nepocitaji pri kazdem startu,
# ale jsou hotove v models/svet.res (dela tools/upec.gd). V projektu se pri zmene skriptu pocita zase poctive.
const KDE = "res://models/svet.res"
static var D: Variant = null
static var pece = false      # true = vsechno spocitat a zapamatovat (peceni a kontrola)

static func otisk():
	# otisk skriptu; v hotove hre jsou skripty prelozene a otisk se neresi
	var s = ""
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			s += FileAccess.get_md5("res://scripts/" + f)
	return s.md5_text()

static func _nacti():
	D = {}
	if pece or not ResourceLoader.exists(KDE):
		return
	var r = load(KDE)
	if not OS.has_feature("template") and r.get_meta("otisk", "") != otisk():
		print("POZOR svet.res je starsi nez skripty, svet se pocita znovu (tools/upec.gd)")
		return
	D = r.get_meta("d")

static func vem(k):
	if D == null:
		_nacti()
	return D.get(k)

static func dej(k, f):
	var v = vem(k)
	if v == null:
		v = f.call()
		D[k] = v
	return v
