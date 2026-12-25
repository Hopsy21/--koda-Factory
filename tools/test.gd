extends SceneTree
# prujezd celou hrou: stavba, dvere, chuze v buse, jizda, naraz, trolej / bez proudu
var M; var out=""; var foto=false; var ok=0; var bad=0;var cast=0
func ck(n,a): 
	if a: ok+=1
	else: bad+=1
	print(("OK   " if a else "CHYBA ")+n)
func w(t): 
	for i in range(int(t*60)): await physics_frame
func f(n):
	if foto:
		RenderingServer.render_loop_enabled=true
		for i in range(3): await process_frame
		root.get_texture().get_image().save_jpg(out+"/"+n+".jpg",.9);RenderingServer.render_loop_enabled=false
func _initialize():
	var a=OS.get_cmdline_user_args();cast=int(a[0]);foto=a.size()>1
	if foto: out=a[1]
	for u in DirAccess.get_files_at("user://"):
		if u.begins_with("save") or u=="pozice.txt": DirAccess.remove_absolute(ProjectSettings.globalize_path("user://"+u))
	M=load("res://main.tscn").instantiate();M.novy_start=false;M.volba_obdobi=2;M.volba.trolejbus="trolejbus";root.add_child(M);jed()
func kam(p,c): M.hrac.global_position=p;var d=c-(p+Vector3(0,1.6,0));M.hrac.yaw=atan2(-d.x,-d.z);M.hrac.pit=atan2(d.y,Vector2(d.x,d.z).length())
func klid(v): v.plyn=0;v.brzdi=0
func dej(v,p,y): v.global_transform=Transform3D(Basis(Vector3.UP,y),p);v.linear_velocity=Vector3.ZERO;v.angular_velocity=Vector3.ZERO;v.minv=Vector3.ZERO
func jed():
	await w(.5);M.hrat()
	if cast!=0:
		M.vozy.auto.oprav_vse()
	await call("cast%d"%cast)
	print("VYSLEDEK ",cast," ok=",ok," chyb=",bad);quit()
func cast0():
	var A=M.vozy.auto;var B=M.vozy.autobus;var T=M.vozy.trolejbus
	await w(.5);await f("a_menu");M.hrat();await w(.3);await f("b_start")
	ck("Zeta rozebrana",A.hotovost()<.7);ck("bez motoru nejede",A.proc_nejede()!="")
	A.namontuj("chladic") if A.jde_na("chladic")=="" else null;ck("chladic ceka na motor",not A.dily.chladic.leti)
	A.namontuj("motor");await w(1.0);ck("motor namontovan",A.dily.motor.je);M.oprav();await w(8);ck("hotovo",A.hotovost()==1.0)
	kam(Vector3(-15.3,.1,5.0),Vector3(-18,.8,1));await w(.2);await f("c_zavrena")
	for n in A.panty: A.prepni(n,true)
	await w(1);await f("d_otevrena");kam(Vector3(-17.2,.1,3.1),Vector3(-18,.6,.4));await w(.2);await f("e_motor");kam(Vector3(-16.6,.1,-4.6),Vector3(-18,.6,-2.9));await w(.2);await f("e_kufr")
	for n in A.panty: A.prepni(n,false)
	await w(1);var L=A.volant;var d=A.global_transform*(A.MDL*Vector3(.1,.1,-1.3));kam(d,A.global_transform*(A.MDL*Vector3(-.3,1,0)));await w(.2);M.sednout();ck("sedim v aute",M.v_aute==A);await w(.3);await f("f_kabina");M.klicek();await w(1);ck("nastartovano",A.bezi)
	var z=A.global_position.z;M.hud.tl.nahoru.je=true;await w(3.2);print("rychlost ",A.rychlost()*3.6," z ",A.global_position);ck("jede dopredu z haly",A.global_position.z>z+6 and A.rychlost()>3);M.kamera();await w(.4);await f("g_venku")
	dej(A,Vector3(-24,.05,62),PI);await w(1);M.hud.tl.vpravo.je=true;var y=A.global_rotation.y;await w(1.2);var dy=wrapf(A.global_rotation.y-y,-PI,PI);print("zatoceni ",dy);ck("zataci vpravo",dy<-.1);M.hud.tl.vpravo.je=false;M.hud.tl.nahoru.je=false;M.hud.tl.dolu.je=true;await w(2.0);print("couva ",A.rychlost());await w(1);ck("brzdi a couva",A.rychlost()<-.5);M.hud.tl.dolu.je=false
	dej(A,Vector3(-40,.05,140),PI*.5*0+PI);dej(A,Vector3(-24,.05,62),PI);A.rucka=false;M.hud.tl.nahoru.je=true;var mx=0.
	for i in range(60*14):
		await physics_frame;mx=maxf(mx,A.rychlost())
		if A.global_position.z>120 and A.rychlost()<2: break
	M.hud.tl.nahoru.je=false;print("max ",mx*3.6," naraz na ",A.global_position);await w(.5);var n=0;var sc=0
	for i in A.dily:
		if not A.dily[i].je:n+=1
		if A.stav_dilu(i)<.99:sc+=1
	print("upadlo ",n," poskozeno ",sc," motor ",A.stav_dilu("motor"));ck("naraz poskodi",sc>2);ck("neco upadlo",n>0);M.kyaw=2.4;await w(.6);await f("h_naraz");M.kyaw=0
	M.menu();M.domu("auto");await w(.5);ck("zpet v hale, sedi mimo",M.v_aute==null and M.stani_pro(A));await f("i_v_hale");M.oprav();await w(8);ck("opraveno",A.hotovost()==1. and A.stav_dilu("motor")==1.);var kar=A.mdl.find_child("Karoserie",true,false);await f("j_opraveno")
func cast1():
	var A=M.vozy.auto;var B=M.vozy.autobus;var T=M.vozy.trolejbus
	var lp
	# autobus: nastup, chuze, rizeni
	for k in ["Dvere_1A","Dvere_2A","Dvere_3A","Kapota","Kufr"]:B.prepni(k,true)
	await w(1);kam(Vector3(-3.2,.1,-4.2) if false else B.global_transform*(B.MDL*Vector3(.55,0,3.2)),B.global_transform*(B.MDL*Vector3(.55,1.6,0)));await w(.2);await f("k_bus")
	M.hud.joy=Vector2(0,-1);await w(1.15);M.hud.joy=Vector2.ZERO
	lp=(B.global_transform*Transform3D(B.MDL,Vector3.ZERO)).affine_inverse()*M.hrac.global_position;print("v buse ",lp);ck("vesel jsem do autobusu",lp.y>.6 and absf(lp.z)<1.1);M.hrac.yaw=B.global_rotation.y;M.hrac.pit=-.1;await w(.1);await f("l_vnitrek")
	for i in range(170):
		var g=(B.global_transform*Transform3D(B.MDL,Vector3.ZERO)).affine_inverse()*M.hrac.global_position;var c=B.global_transform*(B.MDL*Vector3(9,0,.0)) if g.x<2.2 else B.global_transform*(B.MDL*Vector3(9,0,.0));var q=c-M.hrac.global_position;M.hrac.yaw=atan2(-q.x,-q.z);M.hud.joy=Vector2(0,-1);await physics_frame
	M.hud.joy=Vector2.ZERO;lp=(B.global_transform*Transform3D(B.MDL,Vector3.ZERO)).affine_inverse()*M.hrac.global_position;print("vpredu ",lp);ck("prosel jsem busem",lp.x>3);M.sednout();ck("ridim bus",M.v_aute==B);await w(.3);await f("m_ridic");M.klicek();await w(1);M.hud.tl.nahoru.je=true;await w(5);print("bus ",B.rychlost()*3.6);ck("bus jede",B.rychlost()>3);M.hud.tl.nahoru.je=false;M.kamera();await w(.3);await f("n_bus_venku");M.menu();M.domu("autobus");await w(.3)
func cast2():
	var A=M.vozy.auto;var B=M.vozy.autobus;var T=M.vozy.trolejbus
	# trolejbus
	kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);M.sednout();ck("ridim trolejbus",M.v_aute==T);M.klicek();await w(.6);ck("pod troleji",T.na_troleji);M.kamera();M.hud.tl.nahoru.je=true;await w(4.5);print("trolejbus ",T.rychlost()*3.6);ck("trolejbus jede",T.rychlost()>3);await f("o_trolej");M.hud.tl.nahoru.je=false
	dej(T,Vector3(60,.05,37.8),PI*.5);await w(1.5);M.kyaw=.8;await w(1);await f("p_trolej_silnice");M.kyaw=0
	dej(T,Vector3(-45,.05,90),0);await w(.6);M.hud.tl.nahoru.je=true;await w(3);print("bez proudu ",T.rychlost()," ",T.na_troleji);ck("bez elektriny nejede",absf(T.rychlost())<.5 and not T.ma_proud());T.bat_pohon=true;await w(3);ck("s baterii jede",T.rychlost()>1.5);M.hud.tl.nahoru.je=false;M.menu();M.domu("trolejbus");await w(.2)
func cast3():
	var A=M.vozy.auto;var B=M.vozy.autobus;var T=M.vozy.trolejbus
	kam(M.VOZ+Vector3(4,.1,24),M.VOZ+Vector3(0,4,12));await w(.3);await f("q_vozovna");kam(M.VOZ+Vector3(-1.4,.1,-9.6),M.vypinac);await w(.3);ck("vypinac",M.cil!=null and M.cil.druh=="vypinac");M.akce();ck("proud vypnut",not M.proud);await f("r_menirna");M.akce()
	kam(Vector3(-60,.1,33),Vector3(10,6,0));await w(.3);await f("s_tovarna");M.hrac.global_position=Vector3(4,.1,60);kam(Vector3(4,.1,60),Vector3(50,8,95));await w(.3);await f("t_sidliste");M.noc=2;M._doba();kam(Vector3(80,.1,43),Vector3(-10,4,30));await w(.3);await f("u_noc");M.noc=0
	M._doba();M.jet("Vozovka");await w(.8);await f("w_vozovka");M.jet("Trolejbusová čtvrť");await w(.8);await f("w_ctvrt");ck("trolej ve ctvrti",T.na_troleji);T.bat_pohon=true
	M.jet("Offroad");await w(.8);await f("w_offroad");kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.2)),A.global_position);M.sednout();ck("sedim offroad",M.v_aute==A);M.klicek();await w(1);M.kamera();dej(A,Vector3(-118,M.vyska(-118,-5)+.3,-5),.3);M.hud.tl.nahoru.je=true
	for i in range(4):
		await w(1);print(A.global_position," F ",A.kola.ZL.engine_force," br ",A.kola.ZL.brake," k ",A.kola.ZL.is_in_contact(),A.kola.PL.is_in_contact()," frz ",A.freeze," bz ",A.bezi,A.brzdi)
	print("offroad ",A.global_position," v ",A.rychlost());ck("offroad jede",A.rychlost()>1.5 and A.global_position.y>-.2);await f("w_offroad2");M.hud.tl.nahoru.je=false;M.menu();await f("a_menu2");M.domu("auto")
	M.rozeber() if false else null;kam(Vector3(-14.2,.1,9),Vector3(-18,.3,-2));M.rozeber();await w(.3);ck("rozebrano",A.hotovost()==0);await f("v_dily");M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("ulozeno",s.vozy.auto.dily.motor[0]==false and s.vozy.trolejbus.bat==true)
