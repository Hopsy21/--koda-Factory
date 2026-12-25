extends SceneTree
var M
func t(i,p,d):
	var e=InputEventScreenTouch.new();e.index=i;e.position=root.get_final_transform()*p;e.pressed=d;Input.parse_input_event(e)
func g(i,p,r):
	var e=InputEventScreenDrag.new();e.index=i;e.position=root.get_final_transform()*p;e.relative=r;Input.parse_input_event(e)
func st(n): return M.hud.tl[n].u.get_global_rect().get_center()
func w(n): 
	for i in n: await physics_frame
func _initialize(): 
	for u in DirAccess.get_files_at("user://"):
		if u.begins_with("save") or u=="pozice.txt": DirAccess.remove_absolute(ProjectSettings.globalize_path("user://"+u))
	M=load("res://main.tscn").instantiate();M.novy_start=false;root.add_child(M);jed()
func jed():
	await w(20);t(0,st("hrat"),true);await w(3);t(0,st("hrat"),false);await w(5);print("menu zavreno ",not M.hud.skup.menu.visible)
	var p=M.hrac.global_position;var y=M.hrac.yaw;t(0,Vector2(150,570),true);g(0,Vector2(150,490),Vector2(0,-80));t(1,Vector2(900,300),true);g(1,Vector2(960,300),Vector2(60,0));await w(20);print("dva prsty: chuze ",M.hrac.global_position.distance_to(p)>.3," pohled ",M.hrac.yaw!=y);t(0,Vector2(150,490),false);t(1,Vector2(960,300),false);await w(3);print("stoji ",M.hud.joy==Vector2.ZERO)
	# lezici motor: namontovat a podrzet utahnout
	var A=M.vozy.auto;var c=A.dily.motor.uzly[0].global_position;M.hrac.global_position=c+Vector3(1.2,.1,1.0);var d=c-(M.hrac.global_position+Vector3(0,1.6,0));M.hrac.yaw=atan2(-d.x,-d.z);M.hrac.pit=atan2(d.y,Vector2(d.x,d.z).length());await w(4);print("mirim: ",M.hud.napis.text," / ",M.hud.tl.akce.l.text)
	t(0,st("akce"),true);await w(3);t(0,st("akce"),false);await w(70);print("motor je ",A.dily.motor.je," dotah ",A.dily.motor.dotah)
	A.prepni("Kapota",true) if A.dily.kapota.je else null
	c=A.dily.motor.uzly[0].global_position+Vector3(0,.1,0);M.hrac.global_position=c+Vector3(0,-c.y+.1,1.7);d=c-(M.hrac.global_position+Vector3(0,1.6,0));M.hrac.yaw=atan2(-d.x,-d.z);M.hrac.pit=atan2(d.y,Vector2(d.x,d.z).length());await w(4);print("mirim: ",M.hud.napis.text," / ",M.hud.tl.akce.l.text);t(0,st("akce"),true);await w(80);t(0,st("akce"),false);await w(3);print("utazeno ",A.dily.motor.dotah)
	A.oprav_vse();M.jet("Vozovka");await w(5);M.hrac.global_position=A.global_transform*(A.MDL*Vector3(-.3,.1,-1.3));await w(5);t(0,st("ridit"),true);await w(3);t(0,st("ridit"),false);await w(3);t(0,st("start"),true);await w(3);t(0,st("start"),false);await w(60);t(0,st("nahoru"),true);t(1,st("vlevo"),true);await w(90);print("plyn+zataceni naraz: ",A.plyn," ",A.volant," v ",A.rychlost());quit()
