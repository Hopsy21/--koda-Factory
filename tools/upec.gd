extends SceneTree
# Upece svet do models/svet.res:  godot --path . -s tools/upec.gd (ne --headless, ten modely neuklada)
# S "-- kontrola" jen spocita svet znovu a porovna ho s upecenym.
func _initialize():
	var P=load("res://scripts/pec.gd");P.pece=true;P.D=null
	var M=load("res://main.tscn").instantiate();M.volba_obdobi=4;root.add_child(M);b(M,P)
func ot(v):
	if v is ArrayMesh:
		var L=[];for i in v.get_surface_count():
			for a in v.surface_get_arrays(i):L.append(hash(a))
		return L
	if v is Array:return v.map(ot)
	if v is Dictionary:
		var L=[];for k in v:L.append([k,ot(v[k])])
		return L
	return hash(v)
func b(M,P):
	for i in 10:await physics_frame
	for t in M.Vozidlo.TYPY:M.vlaky._kolo_mista(t)
	print("UPEC polozek ",P.D.size())
	if "kontrola" in OS.get_cmdline_user_args():
		var r=load(P.KDE);var S=r.get_meta("d");var zle=P.D.keys().filter(func(k):return not S.has(k) or ot(S[k])!=ot(P.D[k]));print("KONTROLA otisk ",r.get_meta("otisk")==P.otisk()," pocet ",S.size()==P.D.size()," jinak ",zle.slice(0,20))
	else:
		var r=Resource.new();r.set_meta("d",P.D);r.set_meta("otisk",P.otisk());print("ulozeno ",ResourceSaver.save(r,P.KDE,ResourceSaver.FLAG_COMPRESS))
	quit()
