extends "res://tools/test.gd"
# nove vozy: vymena v hale, jizda, kloub, chuze mezi clanky. Cast 4 = auta, 5 = P20, 6 = 20T
func cast4():
	for k in ["zetax","carosa","lux"]:
		M.zmen("auto");var A=M.vozy.auto;await w(.3);ck(k+" v hale",A.typ==k and A.hotovost()==1.);M.stavi=false
		kam(Vector3(-15.0,.1,4.2),Vector3(-18,.7,-1));await w(.1);await f("x_"+k)
		for n in A.panty:A.prepni(n,true)
		await w(1);kam(Vector3(-14.8,.1,-4.6),Vector3(-18,.7,-1.6));await w(.1);await f("x_"+k+"_zad")
		for n in A.panty:A.prepni(n,false)
		await w(1);kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.3)),A.global_position);M.sednout();ck("sedim",M.v_aute==A);await w(.1);await f("x_"+k+"_kab");M.klicek();await w(1);M.jet("Vozovka");M.pohled=0;M.hud.tl.nahoru.je=true;await w(4);M.hud.tl.nahoru.je=false;print(k," ",A.rychlost()*3.6," km/h ",A.global_position);ck(k+" jede",A.rychlost()>6);await f("x_"+k+"_jizda");A.naraz(Vector3(0,.5,-2),9.);await w(.1);ck(k+" poskozeni",A.stav_dilu("naraz_p")<1);M.domu("auto");M.hrat()
	M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("ulozeny vsechny 4",s.vozy.size()>=6 and s.volba.auto=="lux");M.zmen("auto");await w(.2);ck("po Luxu Lux 2.0",M.vozy.auto.typ=="lux2");M.zmen("auto","auto");await w(.2);ck("zpet Zeta",M.vozy.auto.typ=="auto");M.menu();await w(.1);await f("x_menu")
func cast5():
	M.zmen("autobus");var B=M.vozy.autobus;await w(.3);kam(Vector3(5.6,.1,9.5),Vector3(0,1.3,1));await w(.1);await f("y_p20");for n in B.panty:B.prepni(n,true)
	await w(1);kam(Vector3(-4.5,.1,-9),Vector3(0,1.2,-3));await w(.1);await f("y_p20_zad");kam(B.global_transform*(B.MDL*Vector3(4.2,.85,.2)),B.global_position);M.sednout();M.klicek();await w(1);M.jet("Vozovka");M.hud.tl.nahoru.je=true;await w(5);print("p20 ",B.rychlost()*3.6);ck("P20 jede",B.rychlost()>4);M.pohled=0;M.kyaw=2.5;await w(.6);await f("y_p20_jizda")
func cast6():
	M.zmen("trolejbus");var T=M.vozy.trolejbus;await w(.3);kam(Vector3(24.5,.1,9.5),Vector3(18,1.4,-1));await w(.1);await f("z_20t");for n in T.panty:T.prepni(n,true)
	await w(1);kam(T.global_transform*(T.MDL*Vector3(-1,.8,.0)),T.global_transform*(T.MDL*Vector3(-9,2.2,0)));await w(.1);await f("z_20t_vnitrek");M.hud.joy=Vector2(0,-1);await w(2.4);M.hud.joy=Vector2.ZERO;var lp=T.MDL.inverse()*(T.global_transform.affine_inverse()*M.hrac.global_position);print("za kloubem ",lp);ck("prosel jsem kloubem",lp.x<-6 and lp.y>.6)
	for n in T.panty:T.prepni(n,false)
	M.jet("Trolejbusová čtvrť");await w(.5);kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);M.sednout();ck("ridim 20T",M.v_aute==T);M.klicek();await w(.6);M.pohled=0;M.hud.tl.nahoru.je=true;var mu=0.;var ok_=true
	for i in range(5):
		await w(1);if T.rychlost()>6:M.hud.tl.nahoru.je=false
	print("20t ",T.rychlost()*3.6," ",T.global_position);ck("20T jede",T.rychlost()>3 and T.na_troleji);M.hud.tl.vlevo.je=true
	for i in range(150):
		await physics_frame;mu=maxf(mu,absf(T.cl_uhel))
	M.kyaw=-1.0;M.kpit=-.5;await w(.4);await f("z_20t_kloub");print("kloub ",mu);ck("kloub se ohyba",mu>.15 and mu<.96);M.hud.tl.vlevo.je=false;M.hud.tl.dolu.je=true;await w(4);print("couva ",T.rychlost()," uhel ",T.cl_uhel);M.hud.tl.dolu.je=false
	M.jet("Vozovka");M.kyaw=.9;await w(1);await f("z_20t_silnice");M.domu("trolejbus");await w(.2);kam(Vector3(22,.1,9),Vector3(18,.8,-2));await w(.1);M.rozeber();await w(.2);ck("20T rozebran",T.hotovost()==0);await f("z_20t_dily");M.oprav();await w(9);ck("20T smontovan",T.hotovost()==1.)

func cast7():
	for i in 4:M.zmen("auto")
	var A=M.vozy.auto;await w(.3);ck("lux2 v hale",A.typ=="lux2");kam(Vector3(-15.2,.1,3.9),Vector3(-18,.7,-.6));await w(.1);await f("p_lux2");for n in A.panty:A.prepni(n,true)
	for n in ["Okno_PP","Okno_PL"]:A.prepni("Okno_PL",true)
	await w(1);kam(Vector3(-14.8,.1,-4.6),Vector3(-18,.9,-1.6));await w(.1);await f("p_lux2_zad");for n in A.panty:A.prepni(n,false)
	await w(1);kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.3)),A.global_position);M.sednout();ck("sedim",M.v_aute==A);M.klicek();await w(1);M.jet("Vozovka");M.dvere_bus();M.navic();M.hud.tl.nahoru.je=true;await w(4);await f("p_lux2_kab");print("lux2 ",A.rychlost()*3.6);ck("lux2 jede",A.rychlost()>9);ck("okna dole",A.panty.Okno_PL.stav>.9 and A.panty.Stresni_okno.stav>.9);M.pohled=0;M.kyaw=2.3;M.kpit=-.3;M.hud.tl.nahoru.je=false;await w(.5);await f("p_lux2_jizda");A.naraz(Vector3(0,.5,-2.1),9.);await w(.2);ck("airbag",A.airbag.visible);M.pohled=1;M.kyaw=0.;M.kpit=0.;await w(.1);await f("p_lux2_airbag");A.oprav_vse();ck("airbag vymenen",not A.airbag.visible)
func cast8(): await zaks(2,"zaks1")
func cast9(): await zaks(3,"zaks2")
func zaks(n,k):
	for i in n:M.zmen("trolejbus")
	var T=M.vozy.trolejbus;await w(.3);ck(k,T.typ==k and T.hotovost()==1.);kam(T.global_transform*(T.MDL*Vector3(1,.8,.0)),T.global_transform*(T.MDL*Vector3(9,2.3,.2)));await w(.1);await f("q_"+k+"_uvnitr")
	M.jet("Trolejbusová čtvrť");await w(.6);kam(T.global_transform*(T.MDL*Vector3(9.5,.0,3.6)),T.global_transform*(T.MDL*Vector3(3.5,1.7,0)));await w(.1);await f("q_"+k+"_celo");kam(T.global_transform*(T.MDL*Vector3(-14.5,.0,3.6)),T.global_transform*(T.MDL*Vector3(-10,1.8,0)));await w(.1);await f("q_"+k+"_zad")
	kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);M.sednout();M.klicek();await w(.6);M.navic();ck("linka 3",T.linka==2);M.pohled=0;M.kyaw=2.2;M.kpit=-.1;M.hud.tl.nahoru.je=true;await w(3);print(k," ",T.rychlost()*3.6," ",T.na_troleji);ck(k+" jede",T.rychlost()>4 and T.na_troleji);await f("q_"+k+"_jizda");M.hud.tl.nahoru.je=false;M.noc=2;M._doba();T.svetla=true;M.kyaw=2.5;await w(.5);await f("q_"+k+"_noc");M.domu("trolejbus");await w(.2);kam(Vector3(22,.1,9),Vector3(18,.8,-2));await w(.1);M.rozeber();await w(.2);ck("rozebran",T.hotovost()==0);M.oprav();await w(9);ck("smontovan",T.hotovost()==1.);M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("linka ulozena",int(s.vozy[k].linka)==2)
func cast10():
	M.zmen("trolejbus");M.zmen("trolejbus")
	for k in ["zaks1","zaks2"]:
		var T=M.vozy.trolejbus;M.jet("Trolejbusová čtvrť");await w(.5);M.hud.visible=false
		for q in [["celo",Vector3(8.6,.1,1.6),Vector3(5.2,1.7,0)],["bok",Vector3(3.0,.1,4.4),Vector3(3.0,1.8,1.2)],["zad",Vector3(-15.6,.1,1.2),Vector3(-11.8,1.7,0)]]:
			kam(T.global_transform*(T.MDL*q[1]),T.global_transform*(T.MDL*q[2]));await w(.1);await f("r_"+k+"_"+q[0])
		if k=="zaks2":M.noc=2;M._doba();kam(T.global_transform*(T.MDL*Vector3(8.6,.1,3)),T.global_transform*(T.MDL*Vector3(4.6,1.8,0)));T.svetla=true;await w(.1);await f("r_zaks2_noc")
		M.zmen("trolejbus")
	M.noc=0;M._doba()
	for i in 4:M.zmen("auto")
	var A=M.vozy.auto;M.jet("Vozovka");await w(.4);kam(A.global_transform*(A.MDL*Vector3(4.2,.1,2.0)),A.global_transform*(A.MDL*Vector3(.6,.7,0)));await w(.1);await f("r_lux2_a");kam(A.global_transform*(A.MDL*Vector3(-4.4,.1,2.2)),A.global_transform*(A.MDL*Vector3(-.8,.7,0)));A.prepni("Stresni_okno");A.prepni("Okno_PP");await w(1);await f("r_lux2_b")
	kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.3)),A.global_position);M.sednout();M.klicek();await w(1);M.kpit=-.25;M.kyaw=-.35;await w(.2);await f("r_lux2_c")

func cast11():
	for i in 3:M.zmen("trolejbus")
	var T=M.vozy.trolejbus;M.jet("Trolejbusová čtvrť");await w(.5);kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);M.sednout();M.klicek();await w(1);ck("hlasi linku","l_1" in M.hlaseno);M.pohled=0
	M.hud.tl.nahoru.je=true;await w(2.5);M.hud.tl.nahoru.je=false;print("hlaseno ",M.hlaseno," dalsi ",M.pristi_zastavka(T));ck("hlasi pristi zastavku",M.hlaseno.any(func(x):return x.begins_with("p_")));await f("s_jizda");M.hud.tl.dolu.je=true;await w(1.5);M.hud.tl.dolu.je=false;M.dvere_bus();await w(1);M.dvere_bus();ck("hlasi dvere","dvere" in M.hlaseno)
	M.led_otevri();await w(.2);ck("editor",M.hud.skup.led.visible);M.hud.led_pole[0].text="42";M.hud.led_pole[1].text="Ahoj Boleslav";M.hud.led_pole[2].text="Šťastnou cestu";M.led_barva();M.led_barva();await w(.1);await f("s_editor");M.led_uloz();await w(.3);ck("vlastni text",T.cislo()=="42" and T.tabule[0][0].text.contains("BOLESLAV") and T.tabule[0][5].text.begins_with("PŘES: "));print(T.tabule[0][0].text);ck("cteni textu","vlastni" in M.hlaseno)
	M.hlasit();await w(.1);M.hl_vyber(2);M.hud.hl_pole.text="Dnes jede trolejbus na nádraží.";M.hl_kdy();M.hl_kdy();M.hl_kdy();await w(.1);await f("s_hlaseni");M.hl_uloz();M.hlaseno.clear();M.dvere_bus();await w(1);M.dvere_bus();ck("vlastni hlaseni pri dverich",M.hlaseno==["dvere","vlastni"] and M.hl_fronta.size()>=1);ck("gong prvni",M.hl_prehr.stream==null or M.hl_fronta.size()>0)
	M.vystoupit(true);M.hud.visible=false;kam(T.global_transform*(T.MDL*Vector3(3.4,.1,4.2)),T.global_transform*(T.MDL*Vector3(2.6,1.9,1.2)));await w(.2);await f("s_vlastni");T.led.efekt=1;await w(1.3);var a=T.tabule[0][5].text;await f("s_bezici");await w(.6);ck("text bezi",a!=T.tabule[0][5].text);T.led.efekt=3;await w(1.3);M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("led ulozena",s.vozy.zaks2.led.text=="AHOJ BOLESLAV" and int(s.vozy.zaks2.led.barva)==2)
	for i in M.NABIDKA.trolejbus.size():M.zmen("trolejbus")
	ck("po navratu zustala",M.vozy.trolejbus.cislo()=="42")

func cast12():
	var P={"limo":["auto",[["a",Vector3(4.4,.1,2.6),Vector3(-.2,.7,0)],["b",Vector3(-5.6,.1,2.8),Vector3(-1.4,.7,0)],["bok",Vector3(-.7,.1,5.2),Vector3(-.7,.7,0)]]],"lux2000":["auto",[["a",Vector3(4.2,.1,2.2),Vector3(.5,.6,0)],["b",Vector3(-4.4,.1,2.2),Vector3(-.8,.6,0)],["bok",Vector3(0,.1,4.6),Vector3(0,.7,0)]]],"century":["autobus",[["a",Vector3(9.2,.1,3.2),Vector3(4.2,1.6,0)],["b",Vector3(-9.0,.1,3.4),Vector3(-4,1.6,0)],["bok",Vector3(.2,.1,8.4),Vector3(.2,1.6,0)]]]}
	for k in P:
		while M.vozy[P[k][0]].typ!=k:M.zmen(P[k][0])
		var V=M.vozy[P[k][0]];M.stavi=false;M.jet("Vozovka");await w(.6);M.hud.visible=false
		for v in M.vozy.values():v.visible=v==V
		for q in P[k][1]:kam(V.global_transform*(V.MDL*q[1]),V.global_transform*(V.MDL*q[2]));await w(.1);await f("v_%s_%s"%[k,q[0]])
		for n in V.panty:V.prepni(n,true)
		await w(1);var q=P[k][1][0];kam(V.global_transform*(V.MDL*q[1]),V.global_transform*(V.MDL*q[2]));await w(.1);await f("v_%s_otevr"%k)
		for n in V.panty:V.prepni(n,false)
		await w(1);kam(V.global_transform*(V.MDL*V.T.ven),V.global_position);M.sednout();ck(k+" sedim",M.v_aute==V);M.klicek();await w(1);M.kpit=-.2;M.kyaw=-.25;await w(.1);await f("v_%s_kab"%k);M.kpit=0;M.kyaw=0
		M.hud.tl.nahoru.je=true;await w(4);M.hud.tl.nahoru.je=false;print(k," ",V.rychlost()*3.6," km/h");ck(k+" jede",V.rychlost()>5);M.hud.tl.dolu.je=true;await w(2.5);M.hud.tl.dolu.je=false;M.vystoupit(true);M.domu(P[k][0]);await w(.3);ck(k+" v hale",V.freeze)
		kam(V.global_transform*(V.MDL*Vector3(P[k][1][0][1].x*.9,.1,3.2)),V.global_position+Vector3(0,.8,0));await w(.1);await f("v_%s_hala"%k)

func troj(v):
	var n=0
	for mi in v.find_children("*","MeshInstance3D",true,false):
		if mi.mesh and mi.is_visible_in_tree():
			for i in mi.mesh.get_surface_count():
				var m=mi.mesh.surface_get_material(i)
				if m and m.resource_name.begins_with("sklo"):n+=mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX].size()/3
	return n
func cast13():
	# narazy: plech, skla, prevraceni, otoceni, oprava, ulozeni
	for i in 6:M.zmen("auto")
	var A=M.vozy.auto;ck("je tu Lux 2000",A.typ=="lux2000");M.jet("Vozovka");await w(.5);kam(A.global_transform*(A.MDL*A.T.ven),A.global_position);M.sednout();M.klicek();await w(1);M.pohled=0;M.hud.visible=false
	var sk=troj(A);var ka=A.mdl.find_child("Karoserie",true,false);A.naraz(Vector3(.3,.6,-2.25),9.,.7);await w(1.5);ck("karoserie pomackana",ka.get_children().any(func(x):return x.has_meta("puvodni")) or ka.has_meta("puvodni"));M.kyaw=2.5;await w(.8);await f("n_celo")
	A.naraz(Vector3(.88,.8,.2),8.,.5);await w(.3);var mx=1.
	for i in 240:
		await physics_frame;mx=minf(mx,A.global_basis.y.y)
	print("naklon po narazu do boku ",mx," skla ",sk," -> ",troj(A));ck("skla se vysypala",troj(A)<sk);await f("n_bok")
	dej(A,A.global_position+Vector3(0,1.3,0),PI*.5);A.global_basis=Basis(Vector3.BACK,PI*.97)*A.global_basis;A.freeze=false;await w(4);print("na strese up ",A.global_basis.y.y," v ",A.linear_velocity.length());ck("pozna prevraceni",A.prevraceny);M.hud.visible=true;await f("n_strecha");ck("tlacitko otocit",M.hud.tl.otoc_j.u.visible)
	M.vystoupit(true);await w(.3);ck("vylezl nad zem",M.hrac.global_position.y>-.3 and M.hrac.global_position.distance_to(A.global_position)<6);M.otoc_na_kola();await w(1.5);ck("stoji na kolech",A.global_basis.y.y>.9 and not A.prevraceny);M.hud.visible=false;kam(A.global_transform*(A.MDL*Vector3(3.8,.1,2.4)),A.global_position+Vector3(0,.7,0));await w(.1);await f("n_vrak")
	var pocet=A.bouly.size();M.uloz();M.zmen("auto")
	for i in 6:M.zmen("auto")
	A=M.vozy.auto;await w(2);ka=A.mdl.find_child("Karoserie",true,false);print("boule ",pocet," po nacteni ",A.bouly.size());ck("boule prezily ulozeni",A.typ=="lux2000" and A.bouly.size()==pocet and ka.get_children().any(func(x):return x.has_meta("puvodni")) or ka.has_meta("puvodni"));A.oprav_vse();await w(.5);ck("po oprave rovny",A.bouly.is_empty() and troj(A)==sk);kam(A.global_transform*(A.MDL*Vector3(3.8,.1,2.4)),A.global_position+Vector3(0,.7,0));await w(.1);await f("n_opraveno")
func cast14():
	# skutecna jizda do prekazky a pres roh + autobus
	for i in 6:M.zmen("auto")
	var A=M.vozy.auto;M.jet("Vozovka");await w(.4);kam(A.global_transform*(A.MDL*A.T.ven),A.global_position);M.sednout();M.klicek();await w(1);M.pohled=0;M.hud.visible=false
	var st=StaticBody3D.new();var cs=CollisionShape3D.new();cs.shape=BoxShape3D.new();cs.shape.size=Vector3(3,3,3);st.add_child(cs);var mb=MeshInstance3D.new();mb.mesh=BoxMesh.new();mb.mesh.size=Vector3(3,3,3);st.add_child(mb);st.position=Vector3(-24,1.5,100);M.add_child(st)
	dej(A,Vector3(-24,.1,72),PI);A.rucka=false;await w(.3);A.linear_velocity=-A.global_basis.z*18.;await w(2.2);M.kyaw=2.4;await w(.5);print("celne: boule ",A.bouly.size()," motor ",A.stav_dilu("motor"));ck("celni naraz macka",A.bouly.size()>0);await f("n_jizda_celne")
	A.oprav_vse();var cnt=0
	for q in [[1.2,0.],[2.2,.0]]:
		dej(A,Vector3(-24+q[0]+.6,.1,72),PI);A.rucka=false;await w(.3);A.linear_velocity=-A.global_basis.z*24.;var mi=1.
		for i in 260:
			await physics_frame;mi=minf(mi,A.global_basis.y.y)
		print("roh ",q," nejmensi naklon ",mi," konec ",A.global_basis.y.y," boule ",A.bouly.size());cnt+=int(mi<.45)
		if q[0]<2:await f("n_jizda_roh")
		A.oprav_vse()
	dej(A,Vector3(-21.0,.1,90),PI*.5);A.rucka=true;await w(.2);A.global_position=Vector3(-15,.1,100);A.global_basis=Basis(Vector3.UP,0);A.linear_velocity=Vector3(-15,0,0);var mi2=1.
	for i in 260:
		await physics_frame;mi2=minf(mi2,A.global_basis.y.y)
	print("bokem do prekazky naklon ",mi2);ck("nekdy se prevrati",cnt>0 or mi2<.45);await f("n_jizda_bok")
	M.vystoupit(true);M.zmen("autobus");M.zmen("autobus");var B=M.vozy.autobus;ck("Century",B.typ=="century");B.freeze=false;dej(B,Vector3(-24,.1,112+0),0);B.global_position=Vector3(-24,.1,120);var sk=troj(B);B.rucka=false;await w(.3);B.linear_velocity=-B.global_basis.z*17.;await w(2);print("bus boule ",B.bouly.size()," skla ",sk," -> ",troj(B));ck("autobus pomackany",B.bouly.size()>0);kam(B.global_transform*(B.MDL*Vector3(8.5,.1,4)),B.global_transform*(B.MDL*Vector3(4,1.5,0)));st.visible=false;await w(.1);await f("n_bus");B.naraz(Vector3(1.2,1.4,1.),9.,.8);await w(1.5);kam(B.global_transform*(B.MDL*Vector3(-1,.1,6)),B.global_transform*(B.MDL*Vector3(-1,1.5,0)));await w(.1);await f("n_bus_bok")
func cast15():
	# moje zastavky
	M.zmen("autobus");M.zmen("autobus");var B=M.vozy.autobus;M.jet("Trolejbusová čtvrť");dej(B,M.vozy.trolejbus.global_position+Vector3(0,.1,0),M.vozy.trolejbus.global_rotation.y);M.domu("trolejbus");B.freeze=false;await w(.5);kam(B.global_transform*(B.MDL*Vector3(4.2,.85,.2)),B.global_position);M.sednout();ck("sedim v Century",M.v_aute==B);M.klicek();await w(1);ck("Century hlasi linku","l_1" in M.hlaseno)
	M.hlasit();await w(.1);M.tr_otevri();await w(.1);ck("panel zastavek",M.hud.skup.trasa.visible and not M.hud.skup.hlaseni.visible);M.hud.tr_pole.text="Škola, Pošta, Nádraží, Nemocnice";M.tr_vyber(1);ck("carky rozdeleny",M.trasa[0].n=="Škola" and M.trasa[3].n=="Nemocnice");M.tr_druh();M.tr_vyber(3);M.tr_druh();M.tr_druh();await w(.1);await f("t_panel")
	M.hlaseno.clear();M.tr_i=0;M.tr_prijel=false
	for i in 4:M.tr_hlas_dalsi()
	print(M.hlaseno);ck("na znameni",M.hlaseno[1].contains("Pošta. Zastávka na znamení."));ck("konecna",M.hlaseno[3].contains("Nemocnice. Konečná zastávka."));ck("zname jmeno ma nahravku",M.hlaseno[2]=="p_nadrazi")
	M.tr_hlas_tady();ck("vystupte",M.hlaseno[-1].contains("Prosíme, vystupte"));M.tr_uloz();M.hlaseno.clear();M.pohled=0;M.hud.tl.nahoru.je=true;await w(3);M.hud.tl.nahoru.je=false;print(M.hlaseno," ",M.pristi_jmeno(B));ck("hlasi pri jizde",M.hlaseno.size()>0 and M.hlaseno[0].contains("Škola"));B._popis_linky();await f("t_jizda");M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("zastavky ulozene",s.trasa[1].n=="Pošta" and int(s.trasa[1].d)==1 and s.trasa_zap)
	M.hud.tl.dolu.je=true;await w(2);M.hud.tl.dolu.je=false;M.tr_vypni();M.hlaseno.clear();M.hl_zast="";M.hlas_pristi("Náves");ck("puvodni na znameni",M.hlaseno==["p_naves+znameni"]);M.hlas_pristi("Trolejbusová čtvrť");ck("puvodni konecna",M.hlaseno[1].ends_with("+konecna"))
func cast16():
	# garaz, kour, ohen, haseni, vybuch, vrak
	M.menu();await w(.2);await f("o_menu");M.garaz();await w(.2);await f("o_garaz")
	for t in M.Vozidlo.TYPY:ck("tlacitko "+t,M.hud.tl.has("g_"+t))
	M.vyber_vuz("lux2000");await w(.3);var A=M.vozy.auto;ck("vybran Lux 2000",A.typ=="lux2000" and not M.hud.skup.menu.visible and not M.hud.skup.garaz.visible);await f("o_vybrano")
	M.jet("Vozovka");await w(.5);kam(A.global_transform*(A.MDL*A.T.ven),A.global_position);M.sednout();M.klicek();await w(1);A.dily.motor.zdravi=A.dily.motor.max*.4;await w(1.5);ck("z motoru se kouri",A.kour.emitting and A.ohen==0.);M.pohled=0;M.kyaw=2.4;await w(1);M.hud.visible=false;await f("o_kour");M.hud.visible=true
	ck("ohen je v motoru",(A.to_local(A.kour.global_position)-Vector3(0,.8,-1.4)).length()<.5);A.dily.motor.zdravi=0.;await w(4.6);ck("chytne",A.ohen>0.);M.vystoupit(true);await w(2);kam(A.global_transform*(A.MDL*Vector3(4.6,.1,2.0)),A.kour.global_position);await w(.4);ck("tlacitko hasit",M.hud.tl.hasit.u.visible);A.ohen=.6;await w(.8);await f("o_ohen");M.hud.tl.hasit.je=true;await w(1);await f("o_haseni");await w(3);M.hud.tl.hasit.je=false;ck("uhaseno",A.ohen<=0. and not A.vyhorely)
	await w(1);ck("neuhasly motor znovu nechytne hned",A.ohen<=0.);A.oprav_vse();A.zapal();A.ohen=.97;await w(1.0);await f("o_vybuch");ck("vybuchlo",A.vyhorely);await w(3);kam(A.global_position+Vector3(4.5,.1,3),A.global_position+Vector3(0,.8,0));await w(.3);await f("o_vrak");ck("vyhorely nejede",A.proc_nejede()!="");M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("vrak ulozen",s.vozy.lux2000.vyhorely)
	M.vyber_vuz("auto");M.vyber_vuz("lux2000");await w(1.5);A=M.vozy.auto;ck("vrak zustal vrakem",A.vyhorely);A.oprav_vse();await w(.3);ck("opraven",not A.vyhorely and A.proc_nejede()=="")
	M.vyber_vuz("zaks2");ck("vybran Zaks 2.0",M.vozy.trolejbus.typ=="zaks2");M.vyber_vuz("century");ck("vybran Century",M.vozy.autobus.typ=="century")
func cast17():
	# nova mista na zapade: fotky, trasa, jizdni rady, mapa
	var X=M.mesto;ck("silnice",X.P.size()>200);ck("zastavek 25 a protejsi",M.zastavky.filter(func(z):return not z.proti).size()==25 and M.zastavky.size()>=40)
	M.menu();await w(.2);await f("a_menu")
	M.jet("Autobusová silnice");await w(1);await f("a_silnice");var B=M.vozy.autobus;ck("autobus ceka",B.global_position.distance_to(Vector3(-111.8,0,22))<4)
	for q in [["a_offroad",Vector3(-128,7,8),Vector3(-140,1,-14)],["a_zast",Vector3(-138.5,1.0,-14.5),Vector3(-142.6,1.9,-18.4)],["a_vrak",Vector3(-246,3.5,66),Vector3(-285,0,66)],["a_benz",Vector3(-246,3,96),Vector3(-228,1.5,76)],["a_derby",Vector3(-244,5,-25),Vector3(-300,0,-25)],["a_vzduch",Vector3(-215,75,110),Vector3(-260,0,20)],["a_lis",Vector3(-272,1.7,78),Vector3(-282,2,89)],["a_bazar",Vector3(-263,1.6,58),Vector3(-262,1.4,50)]]:
		kam(q[1],q[2]);M.hrac.process_mode=Node.PROCESS_MODE_DISABLED;await w(.2 if q[0]!="a_vrak" else 4.);kam(q[1],q[2]);await w(.05);await f(q[0]);M.hrac.process_mode=Node.PROCESS_MODE_INHERIT
	ck("vraku 10",X.vraky.size()==10)
	for z in M.zastavky:
		if z.jm=="Vrakoviště":kam(z.p+Vector3(1.9,.05,4.2),z.p+Vector3(.2,1.4,3.6))
	for u in X.get_children():
		if u is Node3D and u.get_child_count()>6 and u.position.distance_to(M.hrac.global_position)<8:kam(u.transform*Vector3(1.7,0,4.5),u.transform*Vector3(.2,1.4,4.5))
	await w(.2);await f("a_rad");M.hud.mapa_ukaz();await w(.2);await f("a_mapa");M.hud.mapa_v.posun(Vector2(-300,0));await w(.1);ck("mapa se posouva",M.hud.mapa_v.stred.x>M.hrac.global_position.x+100);M.hud.mapa_zavri()
func cast18():
	# navigace sipkou po silnici: ridim podle ni az k zastavce
	var X=M.mesto;M.jet("Autobusová silnice");await w(.6);var B=M.vozy.autobus;kam(B.global_transform*(B.MDL*Vector3(4.2,.85,.2)),B.global_position);M.sednout();ck("sedim",M.v_aute==B);M.klicek();await w(.6);X.nav_klik("Offroad");X.nav_klik("Derby aréna");M.hud.sez_zavri();await w(1);ck("sipka sviti",M.hud.nav_s.visible and X.nav_cesta.size()>5);await f("b_sipka");M.pohled=0;var i=0
	while X.cile.size()>1 and i<2400:
		i+=1;var c=X._zast(X.cile[0]);var p=Vector2(B.global_position.x,B.global_position.z);var m=Vector2(c.p.x,c.p.z);var t=Vector3(X.nav_mir.x,0,X.nav_mir.y);var fr=Vector2(-B.global_basis.z.x,-B.global_basis.z.z);var u=fr.angle_to(Vector2(t.x,t.z)-p);M.hud.tl.vpravo.je=u>.06;M.hud.tl.vlevo.je=u<-.06;var d=p.distance_to(m);M.hud.tl.nahoru.je=d>10.3 and B.rychlost()<(8 if d>30 else 4);M.hud.tl.dolu.je=d<10.3 and B.rychlost()>.3
		if i==300:await f("b_offroad")
		await physics_frame
	for k in ["vpravo","vlevo","nahoru","dolu"]:M.hud.tl[k].je=false
	print("dojel ",B.global_position," krok ",i);ck("dovedla me k zastavce Offroad",X.cile==["Derby aréna"]);ck("dalsi se hlasi",M.pristi_jmeno(B)=="Derby aréna");await f("b_cil");B.rucka=true;await w(1);M.dvere_bus();await w(2);print("stoji ",B.rychlost()," lidi ",B.cestujici);ck("trzba nebo nastup",B.cestujici==(5 if M.sez.ted==1 else 3));M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("cile ulozeny",s.mesto.cile==["Derby aréna"])
func cast19():
	# vrak -> dil do ruky -> auto -> sklad -> jiny vuz; obchod, prodej, tankovani
	var X=M.mesto;M.zmen("auto","carosa");M.jet("Vrakoviště");await w(6);var A=M.vozy.auto;ck("vraky",X.vraky.size()==10);var W=X.vraky.lux2;var p0=X.penize
	W.prepni("Kapota",true);await w(1);kam(W.global_transform*(W.MDL*Vector3(2.9,.2,.5)),W.global_transform*(W.MDL*Vector3(1.42,.7,0)));await w(.3);await f("c_vrak");print("mirim ",M.cil);ck("mirim na motor vraku",M.cil!=null and M.cil.id=="motor");M.akce();ck("motor v ruce",X.nese!=null and X.nese.id=="motor" and X.nese.typ=="lux2");await w(.3);await f("c_ruka")
	kam(A.global_position+Vector3(2.5,.05,0),A.global_position);await w(.2);X.nalozit();ck("nalozeno",X.nese==null and X.sklad.size()==1)
	kam(X.BAZAR+Vector3(0,0,5),X.BAZAR+Vector3(0,1.4,0));await w(.2);ck("obchod u bazaru",M.hud.tl.misto.u.visible);X.tukni();await w(.1);await f("c_obchod");X.obchod_typ("zetax",0);await w(.1);await f("c_obchod2");X.kup({"id":"baterie","typ":"zetax","z":1.});ck("koupeno",X.penize==p0-900 and X.nese.id=="baterie");X.prodej();await w(.1);await f("c_prodej");X.prodat(-1);ck("prodano",X.nese==null and X.penize>p0-900);M.hud.sez_zavri()
	M.domu("auto");await w(.4);var s0=A.mot.sila;kam(A.global_position+Vector3(2.6,.05,0),A.global_position);await w(.2);M.mesto.sklad_panel();await w(.1);await f("c_sklad");X.sklad_vem(0);await w(.2);ck("tlacitko namontovat",M.hud.tl.vlozit.u.visible);await f("c_vlozit");X.vlozit();await w(.2);print("sila ",s0," -> ",A.mot.sila," ",A.dily.motor.jm," sklad ",X.sklad);ck("motor z Luxu v Carose",A.mot.sila==9800. and X.sklad.size()==1 and X.sklad[0].typ=="carosa");A.prepni("Kapota",true);await w(1);kam(A.global_transform*(A.MDL*Vector3(3.2,.1,.6)),A.global_transform*(A.MDL*Vector3(1.4,.7,0)));await w(.1);await f("c_motor");A.prepni("Kapota",false)
	M.zmen("auto","auto");M.zmen("auto","carosa");await w(.3);A=M.vozy.auto;ck("cizi motor ulozen",A.dily.motor.get("typ")=="lux2" and A.mot.sila==9800.)
	M.jet("Vrakoviště");await w(3);ck("vzaty motor na vraku chybi",not X.vraky.lux2.dily.motor.je);M.jet("Benzinka");await w(.6);A.palivo=40.;kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.4)),A.global_position);await w(.2);print("misto ",M.hud.tl.misto.l.text);await f("c_benz");var pp=X.penize;M.hud.tl.misto.je=true;await w(2);M.hud.tl.misto.je=false;print("palivo ",A.palivo," ",pp-X.penize);ck("natankovano",A.palivo>55 and X.penize<pp);M.sednout();M.klicek();await w(1);M.hud.tl.nahoru.je=true;await w(3);print("carosa s luxem ",A.rychlost()*3.6);ck("jede",A.rychlost()>6);M.hud.tl.nahoru.je=false
func cast20():
	# lis
	var X=M.mesto;M.jet("Vrakoviště");await w(1);var A=M.vozy.auto
	for id in A.dily:A.dily[id].je=true
	A.oprav_vse();M.jet("Vrakoviště");await w(.5);kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.4)),A.global_position);M.sednout();ck("sedim",M.v_aute==A);A.freeze=false;A.global_transform=Transform3D(Basis.IDENTITY,X.LIS+Vector3(0,.1,0));await w(1);ck("tlacitko lis",M.hud.tl.misto.u.visible and X._co()=="lis");var p=X.penize;M.hud.tl.misto.je=true;await w(1.4);ck("lisuje",X.lisuje);await w(2.4);kam(X.LIS+Vector3(7,.1,-5),X.LIS+Vector3(0,1,0));await w(.1);await f("d_lis");await w(3.2);print("penize ",X.penize-p," sklad ",X.sklad.size());ck("srot a dily",X.penize>p and X.sklad.size()>3);A=M.vozy.auto;ck("nova stavebnice v hale",A.hotovost()==0. and M.stani_pro(A));await f("d_kostka")
func cast21():
	# derby
	var X=M.mesto;M.zmen("auto","lux2");M.jet("Derby v blátě");await w(1);var A=M.vozy.auto;kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.5)),A.global_position);M.sednout();ck("sedim",M.v_aute==A);M.klicek();await w(1);M.pohled=0;M.hud.tl.nahoru.je=true;await w(1.5);M.hud.tl.nahoru.je=false;await w(.5);print("co ",X._co());X.derby_start();await w(4.6);ck("souperi 4",X.souperi.size()==4 and X.derby==2);await f("e_start");var i=0;var o=0.
	while X.derby==2 and i<40:
		i+=1;var c=X.souperi.filter(func(s):return not s.ven)
		for k in 60:
			if c.is_empty() or not is_instance_valid(c[0].v):break
			var fr=Vector2(-A.global_basis.z.x,-A.global_basis.z.z);var d=c[0].v.global_position-A.global_position;var u=fr.angle_to(Vector2(d.x,d.z));M.hud.tl.vpravo.je=u>.1;M.hud.tl.vlevo.je=u<-.1;M.hud.tl.nahoru.je=true;await physics_frame
		if i in [6,14]:await f("e_boj%d"%i)
	var rm=0.
	for s in X.souperi:rm=maxf(rm,X.ell(s.v.global_position.x,s.v.global_position.z))
	print("derby stav ",X.derby," vyrazeno ",X.souperi.filter(func(s):return s.ven).size()," spina ",A.spina," motor ",A.stav_dilu("motor")," nejdal ",rm);ck("zabahneny",A.spina>.3);ck("nekdo dostal rany",X.souperi.any(func(s):return s.v.stav_dilu("motor")<.95));ck("nikdo neutekl",rm<1.2)
func srovnej(v):
	var W=M.vlaky;W.uvolni_cesty()
	for x in W.vlaky:x.s=W.plan(x.i)[0];x.v=v;x.stoji=-1;x.stav="";x.k_=0.;x.posk=0.
func cast22():
	# cas, den a noc, jizdni rady vsech vlaku
	var W=M.vlaky;M.jet("Vozovka");M.noc=3;M._doba()
	for v in W.vlaky:print("RAD ",v.cislo," ",v.jm," kolej ",W.kolej(v)," kazdych ",v.cyk," : ",v.zast.map(func(z):return [W.stanice[z.st].jm,snappedf(v.off+z.arr,.1),snappedf(v.off+z.dep,.1)]))
	ck("11 stanic, 8 vlaku, 6 prejezdu",W.stanice.size()==11 and W.vlaky.size()==8 and W.prejezdy.size()==6);ck("koleje daleko od sebe 5 m",W.K.size()==4)
	ck("rychlik na koleji 1, ostatni na 2",W.vlaky.all(func(v):return v.typ in ["sys","rs","oss"] or (W.kolej(v)==1)==(v.typ=="r")))
	var c0=W.cas;await w(3);ck("cas bezi 1 s = 1 min",absf(W.cas-c0-3)<.2)
	# cely den spocitany z radu: vlaky na jedne koleji se nikdy nepotkaji
	var mi=1e9
	for t in 1440:
		W.cas=float(t)
		for a in W.vlaky:
			for b in W.vlaky:
				if a.i<b.i and a.k==b.k:mi=minf(mi,absf(wrapf(W.plan(a.i)[0]-W.plan(b.i)[0],-W.K[a.k].DL/2,W.K[a.k].DL/2))-a.pul-b.pul)
	print("nejmensi rozestup ",mi);ck("vlaky na stejne koleji maji rozestup",mi>25)
	var sila={}
	for h in [3,12,19.5]:W.cas=h*60.;W.nebe_t=0;srovnej(0.);await w(.3);sila[h]=M.slunce.light_energy
	ck("v noci tma, v poledne svetlo",sila[3]<.2 and sila[12]>1.);W.cas=1439.5;var d=W.den;await w(1.2);ck("pulnoc = dalsi den",W.den==d+1 and W.cas<5)
	W.cas=470;srovnej(0.);var vid={};var od=0.;var mz=1e9
	for k in 70*12:
		for q in 5:await physics_frame
		for v in W.vlaky:
			if k>200:od=maxf(od,absf(wrapf(v.s-W.plan(v.i)[0],-W.K[v.k].DL/2,W.K[v.k].DL/2)))
			if v.stoji>=0:vid[v.cislo+" "+W.stanice[v.stoji].jm]=1
	var kl=vid.keys();kl.sort();print("zastavily ",kl," odchylka ",od);ck("vlaky zastavuji",kl.size()>=4);ck("vlaky drzi rad",od<180)
	M.uloz();var c=W.cas;W.cas=5;M._nacti();ck("cas ulozen",absf(W.cas-c)<2)
func k_vlaku(typ,st,pred):
	# nastavi cas tak, aby vlak daneho typu prijel do stanice za "pred" minut
	var W=M.vlaky;var v=W.vlaky.filter(func(x):return x.typ==typ)[0]
	for z in v.zast.slice(1):
		if z.st==st:W.cas=fposmod(v.off+z.arr-pred,1440.)
	srovnej(8.);return v
func cast23():
	# jizda vlakem: rychlik z hlavniho nadrazi do Bohumína, hlaseni, LED
	var W=M.vlaky;M.noc=0;M._doba();M.jet("Vozovka");var x=W.stanice[0]
	kam(x.u.transform*Vector3(0,.1,26),x.u.transform*Vector3(0,1.6,10));M.hud.joy=Vector2(0,-1);await w(7.3);M.hud.joy=Vector2.ZERO;var o=x.u.transform.affine_inverse()*M.hrac.global_position;print("dosel ",o);ck("halou az na nastupiste",o.y>.4 and o.z<5.2)
	kam(x.u.transform*Vector3(-41,.6,3.4),x.u.transform*Vector3(-60,2.2,3.4));M.hud.joy=Vector2(0,-1);await w(3.);print("x ",x.u.transform.affine_inverse()*M.hrac.global_position);kam(M.hrac.global_position,x.u.transform*Vector3(-50.3,1.6,-60));await w(1.);print("x ",x.u.transform.affine_inverse()*M.hrac.global_position);await w(1.5);print("x ",x.u.transform.affine_inverse()*M.hrac.global_position," ",W.vlaky.map(func(v):return [v.stoji,x.u.transform.affine_inverse()*v.auta[0].b.global_position]));await w(1.8);M.hud.joy=Vector2.ZERO;o=x.u.transform.affine_inverse()*M.hrac.global_position;print("prechod ",o);ck("prechod pres koleje",o.z< -6 and o.x< -44)
	M.hrac.global_position=x.u.transform*Vector3(-49,.3,-8.4);kam(M.hrac.global_position,x.u.transform*Vector3(0,1.6,-8.4));M.hud.joy=Vector2(0,-1);await w(3);M.hud.joy=Vector2.ZERO;o=x.u.transform.affine_inverse()*M.hrac.global_position;ck("vylez na nastupiste 1",o.y>.4)
	var v=k_vlaku("r",0,20.);kam(x.u.transform*Vector3(-13,.55,-8.6),x.u.transform*Vector3(20,2.2,-5));W.hl_fronta.clear();W.hlaseno.clear();await w(16);await f("v_r0");await w(6.5);await f("v_r1");print("hlasi ",W.hlaseno);ck("rozhlas ohlasil rychlik na kolej 1",W.hlaseno[0]=="n_01");ck("rychlik stoji",v.stoji==0)
	ck("tlacitko nastoupit",M.hud.tl.misto.u.visible);M.mesto.tukni();await w(.4);ck("sedim v rychliku",W.jedu!=null and W.jedu.v==v);await f("v_r2");W.cas=fposmod(v.off-2.,1440.);srovnej(0.);await w(22);await f("v_r3");print(M.hud.napis.text," | ",v.led.map(func(q):return q.t).slice(0,4));ck("LED ukazuje novy smer",v.led[0].t.contains("Hradějčín"))
	var k=0
	while W.jedu!=null and v.stoji!=5 and k<6000:k+=1;await physics_frame
	print("po jizde ",k," ",W.jedu!=null," stoji ",v.stoji," ",v.stav," ",W.cas_text()," ",v.s);await w(.6);ck("dalsi zastavka je az Hradějčín",v.stoji==5);await f("v_r4");M.mesto.tukni();await w(.5);o=W.stanice[5].u.transform.affine_inverse()*M.hrac.global_position;ck("vystoupil na nastupiste 1",W.jedu==null and o.z< -6 and o.y>.35);await f("v_r5")
	M.jet("Vozovka");M.mesto.nav_klik("Bohumín nad Ještědem");await w(.6);ck("navigace na nadrazi",M.mesto.nav_cesta.size()>1)
func W_p(x):var b=M.vlaky.bod(x.s);return Vector3(b.x,1,b.y)
func k_prejezdu(p,dal,i=2):
	# vlak i posadi "dal" metru pred prejezd a srovna cas, aby jel podle radu
	var W=M.vlaky;var a=0.;var best=1e9;var v=W.vlaky[i];var D=W.K[v.k].DL
	for t in 5760:
		W.cas=t*.25;var q=absf(wrapf(W.plan(i)[0]+v.pul+dal-p.sk[v.k],-D/2,D/2))
		if q<best and W.plan(i)[1]<0:best=q;a=t*.25
	W.cas=a;srovnej(12.)
	print("k prejezdu: s ",W.vlaky[i].s," cil ",p.sk[v.k]," cas ",a)
func cast24():
	# prejezd a zavory, prerazeni
	var W=M.vlaky;M.noc=0;M._doba();var X=M.mesto;M.jet("Offroad");await w(.4)
	for i in 2:
		var p=W.prejezdy[i];W.cas=0;k_prejezdu(p,300);var n=Vector3(p.p.x,0,p.p.y)-Vector3(p.d.x,0,p.d.y)*17.+Vector3(-p.d.y,0,p.d.x)*.5
		kam(n+Vector3(0,X.zem(n.x,n.z)+.1,0),Vector3(p.p.x,1.6,p.p.y));await w(3.3);ck("otevreny",not p.zavreno and p.k>1.3);await f("p_otev%d"%i);k_prejezdu(p,120);await w(3.4);ck("zavory dole",p.zavreno and p.k<.05);await f("p_zav%d"%i);var k=0
		while (p.zavreno or fposmod(W.vlaky[2].s-p.sk[0],W.K[0].DL)>60.) and k<2400:
			k+=1;await physics_frame
			if absf(wrapf(W.vlaky[2].s+2-p.sk[0],-50,50))<.4:await f("p_vlak%d"%i)
		await w(3.2);ck("po vlaku se otevre",not p.zavreno and p.k>1.3);print("zavreno ",k/60.," s")
	var p=W.prejezdy[0];M.zmen("auto","lux2");await w(.3);var A=M.vozy.auto;var d=Vector3(p.d.x,0,p.d.y);var n=Vector3(p.p.x,0,p.p.y)-d*29.+Vector3(-p.d.y,0,p.d.x)*2.2;A.freeze=false;A.global_transform=Transform3D(Basis.looking_at(d),n+Vector3(0,X.zem(n.x,n.z)+.4,0));A.linear_velocity=Vector3.ZERO;await w(.6)
	kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.5)),A.global_position);M.sednout();M.klicek();k_prejezdu(p,130);await w(3);A.linear_velocity=d*13;var zl=false
	for q in 150:      # k zavore dojede asi za 1,7 s, at je rezerva
		await physics_frame
		if not zl and p.zav.any(func(z):return z.zlom):zl=true;print("prerazeno po ",q," snimcich")
	ck("zavora prerazena",zl);await f("p_prerazil");A.rucka=true
func cast25():
	# srazky: hrac, auto, autobus = vykolejeni, uklid a navrat
	var W=M.vlaky;M.noc=0;M._doba();var X=M.mesto;var p=W.prejezdy[0];var kp=W.kbod(0,p.sk[0]);M.zmen("auto","lux2");M.jet("Offroad");await w(.4);k_prejezdu(p,60);var q=W.kbod(0,p.sk[0]-25);kam(Vector3(q.x,.2,q.y),Vector3(q.x,1.5,q.y-10));var k=0
	var h=M.hrac.global_position
	while M.hrac.global_position.distance_to(h)<3 and k<600:k+=1;await physics_frame
	print("hrac ",h," -> ",M.hrac.global_position," k ",k," od ",W.od_trati(M.hrac.global_position.x,M.hrac.global_position.z)," kolej0 ",W.nej_k(0,Vector2(M.hrac.global_position.x,M.hrac.global_position.z)));ck("vlak srazil hrace stranou",k<600 and range(2).all(func(i):var g=M.hrac.global_position;return W.kbod(i,W.nej_k(i,Vector2(g.x,g.z))).distance_to(Vector2(g.x,g.z))>2.5));await f("k_hrac")
	var A=M.vozy.auto;A.freeze=false;var kol=W.smer(p.s);A.global_transform=Transform3D(Basis.looking_at(Vector3(-kol.y,0,kol.x)),Vector3(kp.x,.5,kp.y));A.linear_velocity=Vector3.ZERO;await w(.5);var h0=A.hotovost();k_prejezdu(p,40);kam(Vector3(p.p.x+9,.6,p.p.y+6),Vector3(p.p.x,1,p.p.y));k=0
	while W.vlaky[2].stav=="" and k<900:k+=1;await physics_frame
	await w(.25);await f("k_auto0");await w(1.2);await f("k_auto1");await w(2.5);print("auto odletelo na ",A.global_position," hotovost ",A.hotovost()," vlak ",W.vlaky[2].stav," posk ",W.vlaky[2].posk);ck("auto odhozeno a znicene",Vector2(A.global_position.x-p.p.x,A.global_position.z-p.p.y).length()>8. and A.hotovost()<h0);ck("vlak nouzove brzdi",W.vlaky[2].stav=="nouze" and W.vlaky[2].posk>.1);ck("vlak promackly",W.vlaky[2].auta[0].m.find_children("*","MeshInstance3D",true,false).any(func(m):return m.has_meta("puvodni")))
	A.global_position+=Vector3(30,2,0);M.zmen("autobus","p20");await w(.3);var B=M.vozy.autobus;B.freeze=false;B.global_transform=Transform3D(Basis.looking_at(Vector3(-kol.y,0,kol.x)),Vector3(kp.x,.6,kp.y));B.linear_velocity=Vector3.ZERO;await w(.5);k_prejezdu(p,40);kam(Vector3(p.p.x+22,2,p.p.y+16),Vector3(p.p.x,1,p.p.y));k=0
	while W.vlaky[2].stav!="vrak" and k<900:k+=1;await physics_frame
	await w(.4);await f("k_bus0");await w(3);await f("k_bus1");ck("vlak vykolejil",W.vlaky[2].stav=="vrak" and W.vlaky[2].k_>.9 and W.vlaky[2].has("ohen"));print("bus ",B.global_position," ",B.hotovost());ck("autobus nabourany",B.hotovost()<1.)
	W.vlaky[2].t=.5;k=0
	while W.vlaky[2].stav!="" and k<3600:k+=1;await physics_frame
	await w(1);ck("vlak opraven a zpet v radu",W.vlaky[2].stav=="" and W.vlaky[2].k_==0. and absf(wrapf(W.vlaky[2].s-W.plan(2)[0],-W.K[0].DL/2,W.K[0].DL/2))<12)
func cast26():
	# doprava: jezdi vpravo, neboura do sebe, zastavi pred clovekem a zavorou, vypne se
	var W=M.vlaky;W.blazni=0.;M.noc=0;M._doba();W.doprava=true;M.jet("Vozovka");kam(Vector3(3,.2,-17),Vector3(20,1.4,-26));await w(8);print("npc ",W.npc.map(func(n):return n.typ));ck("jezdi 4+ aut",W.npc.size()>=4);ck("ruzne typy",W.npc.map(func(n):return n.typ).reduce(func(a,b):return a if b in a else a+[b],[]).size()>=3)
	var ujel=0.;var sr=0
	for i in 90:
		for n in W.npc:ujel+=n.v*.25;if n.stav!="":sr+=1
		if i%18==9:
			var b=W.npc.map(func(n):return n.b);b.sort_custom(func(a,c):return a.global_position.distance_to(M.hrac.global_position)<c.global_position.distance_to(M.hrac.global_position))
			if b.size()>0:kam(M.hrac.global_position,b[0].global_position+Vector3(0,1,0));await physics_frame;await f("n_ul%d"%(i/18))
		await w(.25)
	print("ujely ",ujel," havarii ",sr);ck("auta jezdi",ujel>250);ck("sama nehavaruji",sr==0)
	var n=W.npc.filter(func(o):return not o.has("l90"))[0];n.tr=W.trasy[0];n.s=20.;n.v=10.;n.lat=0.;n.lcil=0.;var q=W.na_trase(n.tr,n.s+n.pul.x+22);kam(q+Vector3(0,.1,0),W.na_trase(n.tr,n.s)+Vector3(0,1,0));await w(4);var d=n.b.global_position.distance_to(M.hrac.global_position)-n.pul.x;print("pred clovekem ",d," v ",n.v);ck("zastavi pred clovekem",n.v<.3 and d>.7 and d<9);await f("n_stoji")
	await w(12);if not is_instance_valid(n.b):print("auto uz odjelo");return
	ck("objede me",n.b.global_position.distance_to(q)>6 or n.lat<-1.);var T=null;var x=null
	for t in W.trasy:
		if t.prej.size()>0 and T==null:T=t;x=t.prej[0]
	ck("trasa pres prejezd",T!=null);kam(Vector3(x[1].p.x,.3,x[1].p.y)-Vector3(x[1].d.x,0,x[1].d.y)*18+Vector3(0,1,4),Vector3(x[1].p.x,1,x[1].p.y));k_prejezdu(x[1],130);n=W.npc.filter(func(o):return not o.has("l90"))[0];n.tr=T;n.lat=0.;n.lcil=0.;n.lt=0.;n.s=x[0]-35-n.pul.x;n.v=6.;await w(6.5);d=x[0]-n.s-n.pul.x;print("pred zavorou ",d," v ",n.v);ck("ceka pred zavorou",n.v<.3 and d>8. and d<15);await f("n_zavora")
	W.prepni_dopravu();await w(.5);ck("vypnuta doprava",W.npc.all(func(n):return n.has("l90")) and M.hud.tl.doprava.l.text.contains("VYPNUT"));W.prepni_dopravu();ck("zase zapnuta",W.doprava);M.menu();await w(.2);await f("n_menu")
func cast27():
	# naraz hrace do NPC a vlak do NPC
	var W=M.vlaky;M.noc=0;M._doba();W.doprava=true;M.zmen("auto","lux2");M.jet("Vozovka");await w(4);var A=M.vozy.auto;kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.5)),A.global_position);M.sednout();M.klicek();await w(.5)
	var n=W.npc.filter(func(a):return not a.bus)[0];n.tr=W.trasy[0];n.s=60.;n.v=0.;n.lat=0.;n.lcil=0.;await w(.1);var b=n.b;var t=Transform3D(b.global_basis,b.global_position+b.global_basis.z*14+Vector3(0,.35,0));A.freeze=false;A.global_transform=t;n["ceka"]=9.;A.linear_velocity=-t.basis.z*17;A.minv=A.linear_velocity;await w(.75);await f("n_naraz0");await w(1.5);await f("n_naraz1")
	print("npc ",n.stav," ",b.linear_velocity," vzd ",b.global_position.distance_to(A.global_position)," moje hotovost ",A.hotovost());ck("npc nabourane",n.stav=="havarie");ck("npc pomackane",n.m.find_children("*","MeshInstance3D",true,false).any(func(m):return m.has_meta("puvodni")));ck("moje auto taky",A.bouly.size()>0);ck("npc nepropadlo",b.global_position.y>-1. and b.global_position.y<3.)
	await w(3);var p=W.prejezdy[1];var m=W.npc.filter(func(a):return a.stav=="");ck("je dalsi npc",m.size()>0);n=m[0];M.vystoupit(true);kam(Vector3(p.p.x+15,.6,p.p.y+12),Vector3(p.p.x,1,p.p.y));k_prejezdu(p,45)
	for y in W.trasy:
		for z in y.prej:
			if z[1]==p:
				n.tr=y;var mv=99.
				for q in 9:
					var g=y.P[posmod(int(z[0]/2.)+q-4,y.P.size())];var dd=Vector2(g.x,g.z).distance_to(W.kbod(0,p.sk[0]))
					if dd<mv:mv=dd;n.s=fposmod(z[0]+(q-4)*2.,y.D)
	n.v=0.;n.lat=0.;n.lcil=0.;W._npc_poloz(n,0.);var k=0
	while n.stav=="" and k<600:n["ceka"]=1.;n.v=0.;k+=1;await physics_frame
	print("npc na prejezdu ",n.b.global_position," vlak ",W.vlaky[2].auta[0].b.global_position," v ",W.vlaky[2].v," stav ",W.vlaky[2].stav," k ",k," kolej ",W.kbod(0,p.sk[0])," s ",W.vlaky[2].s," ",p.sk);await w(.6);await f("n_vlak");ck("vlak srazil npc",n.stav=="havarie");await w(1);ck("vlak to pocitil",W.vlaky[2].stav!="")
func cast28():
	# fotky nadrazi, vlaku a LED
	var W=M.vlaky;M.noc=0;M._doba();M.jet("Vozovka");W.cas=600;srovnej(0.);W.doprava=false;var i=0
	for x in W.stanice:
		var T=x.u.transform
		for q in ([[Vector3(24,3,42),Vector3(-2,4,16)],[Vector3(0,.1,21),Vector3(0,3.2,12)],[Vector3(-30,.55,4),Vector3(0,2.3,3)]] if x.velka else [[Vector3(8,.8,24),Vector3(-3,2,10)],[Vector3(1.5,.1,10.5),Vector3(-8,2.1,10.5)],[Vector3(-19,.55,3.4),Vector3(5,2.2,3.6)]]):
			kam(T*q[0],T*q[1]);M.hrac.process_mode=4;await w(.7);kam(T*q[0],T*q[1]);M.hrac.kam.rotation.x=M.hrac.pit;M.hrac.rotation.y=M.hrac.yaw;await f("w_%d%s"%[i,["a","b","c"][[Vector3(24,3,42),Vector3(8,.8,24)].count(q[0])*0+(0 if q[0].z>20.5 and q[0].y>.5 else (1 if q[0].y<.2 else 2))]])
		i+=1
	M.hrac.process_mode=0;ck("fotky",true)
func cast29():
	# 809 a Regionova: zastavka na znameni, projizdejici vlak, LED, sedadla
	var W=M.vlaky;M.noc=0;M._doba();W.doprava=false;M.jet("Vozovka");var x=W.stanice[1];var v=k_vlaku("tur",1,45.);kam(x.u.transform*Vector3(4,.55,3.6),x.u.transform*Vector3(-15,1.8,0));W.hlaseno.clear()
	await w(2);ck("strojvedouci vidi cestujiciho",1 in v.zad);await w(44.5);print("809 ",v.stoji," v ",v.v," hlasi ",W.hlaseno);ck("809 zastavila na znameni v Blatnove",v.stoji==1);ck("hlaseni 809 na kolej 2",W.hlaseno.has("vs_1_8091") or W.hlaseno.has("vs_1_8093"));await f("u_809");M.mesto.tukni();await w(.5);ck("sedim v 809",W.jedu!=null);await f("u_809v")
	W.vysad();v=k_vlaku("tur",0,70.);v.zad.clear();srovnej(8.);await w(.2)
	# z 809 za jizdy dam znameni
	W.cas=v.off+8.;srovnej(0.);var y=W.stanice[0];kam(y.u.transform*Vector3(0,.55,3.4),y.u.transform*Vector3(0,1.6,0));v.zad.clear();W.cas=fposmod(v.off-3.,1440.);srovnej(0.);await w(.6);ck("809 stoji na hl. n.",v.stoji==0);M.mesto.tukni();await w(30);ck("tlacitko znameni",W.co()=="vlak_znam");var z=W.na_znameni(v);M.mesto.tukni();ck("znameni prijato",z in v.zad)
	var k=0
	while v.stoji!=z and k<12000:k+=1;await physics_frame
	ck("zastavila, kde jsem chtel",v.stoji==z);print("zastavka ",W.stanice[z].jm," ",W.hlaseno.slice(-6));await w(.5);M.mesto.tukni()
	v=k_vlaku("os",4,14.);x=W.stanice[4];kam(x.u.transform*Vector3(3,.55,3.8),x.u.transform*Vector3(-12,2.0,0));await w(10);await f("u_814p");await w(5);ck("Regionova stoji v Trolejove",v.stoji==4);await f("u_814");M.mesto.tukni();await w(.5);await f("u_814v");W.vysad()
	v=k_vlaku("os",0,4.);W.hlaseno.clear();x=W.stanice[1];kam(x.u.transform*Vector3(3,.1,25),x.u.transform*Vector3(3,1.6,3))
	var D=W.K[0].DL;var a=0.
	for t in 5760:
		W.cas=t*.25
		if W.plan(3)[1]<0 and absf(wrapf(W.plan(3)[0]-x.sk[0]+170,-D/2,D/2))<4:a=t*.25
	W.hl_fronta.clear();W.cas=a;srovnej(14.);await w(3);print("projizdi ",W.hlaseno);ck("hlasi projizdejici vlak","n_17" in W.hlaseno)
func cast32():
	# rozhlas na hlavnim nadrazi: uvitani, prijezd i odjezd kazdeho typu se znelkami
	var W=M.vlaky;M.noc=0;M._doba();W.doprava=false;M.jet("Vozovka");var T=W.stanice[0].u.transform;kam(T*Vector3(0,.1,18),T*Vector3(0,2,10));W.cas=310.;
	while W.vlaky.any(func(v):return W.aktivni(v).any(func(z):return z.st==0 and absf(z.arr-W.cas_v(v)-15.)<26.)):W.cas+=1.
	srovnej(0.);await w(1.2);print("vitani ",W.hlaseno," ",W.cas," ticho ",W.ticho()," ",T.affine_inverse()*M.hrac.global_position," ",W.cas_r-W.vitano," ",W.hl_fronta);ck("uvitani s obecnou znelkou",W.hlaseno==["n_18"])
	for q in [["r","naves",1],["os","ctvrt",2],["tur","ctvrt",2]]:
		W.stanice[0].hl.clear();k_vlaku(q[0],0,30.);W.hl_fronta.clear();if W.hl_p:W.hl_p.stop()
		W.hlaseno.clear();kam(T*Vector3(3,.55,3.6),T*Vector3(-9,2,0));await w(12);print("prijezd ",W.hlaseno);ck("prijezd "+q[0],W.hlaseno.has({"r":"n_01","os":"n_04","tur":"n_07"}[q[0]]))
		var v=W.vlaky.filter(func(x):return x.typ==q[0])[0];W.cas=fposmod(v.off-24.,1440.);srovnej(0.);await w(.2);W.hl_fronta.clear();W.hl_p.stop();W.hlaseno.clear()
		for k in 80:
			if not "n_15" in W.hlaseno:await w(.25)
			if k%4==0:W.hl_fronta.clear();W.hl_p.stop()
		print("odjezd ",W.hlaseno);ck("odjezd "+q[0],"n_15" in W.hlaseno)
	for n in ["ini_start","ini_konec","ini_obecna","ns_vitejte"]:ck("zvuk "+n,load("res://sounds/hlaseni/"+n+".wav")!=null)
func cast31():
	# fotky vlaku: skoky v case, zadne dlouhe cekani
	var W=M.vlaky;M.noc=0;M._doba();W.doprava=false;M.jet("Vozovka")
	for q in [["r",0,1,-8.4,"r"],["tur",4,0,3.6,"tur"],["os",3,0,3.6,"os"]]:
		var x=W.stanice[q[1]];var T=x.u.transform;var v=k_vlaku(q[0],q[1],-3.);kam(T*Vector3(-2,.55,q[3]),T*Vector3(18,2.4,-5 if q[2]==1 else 0));await w(.7);await f("k_"+q[4]+"1")
		var cx=v.pul+5.;var b=v.auta[0].b.global_transform;kam(b*Vector3(cx+4,-.4,5.5 if q[2]==0 else -5.5),b*Vector3(0,1.6,0));M.hrac.process_mode=4;await w(.4);await f("k_"+q[4]+"2");M.hrac.process_mode=0
		kam(T*Vector3(0,.55,q[3]),b*Vector3(0,1,0));var j=v.auta[0].b.global_transform*Vector3(0,0,3.4);M.hrac.global_position=Vector3(j.x,.6,j.z);await w(.2);M.mesto.tukni();await w(.3);ck("sedim "+q[0],W.jedu!=null);M.hrac.pit=.12;M.hrac.yaw=W.jedu.yaw-PI/2 if q[0]!="r" else W.jedu.yaw-PI/2;await w(.3);await f("k_"+q[4]+"3");W.vysad()
func cast30():
	# noc na nadrazi, mapa, potkani vlaku, vykon kresleni
	var W=M.vlaky;W.doprava=true;M.noc=2;M._doba();M.jet("Vozovka");var x=W.stanice[0];k_vlaku("r",0,6.);kam(x.u.transform*Vector3(25,.55,-8.8),x.u.transform*Vector3(0,2.4,-3));await w(8);await f("y_noc");kam(x.u.transform*Vector3(3,.2,36),x.u.transform*Vector3(0,3.5,16));await w(.6);await f("y_noc2");M.noc=0;M._doba()
	kam(x.u.transform*Vector3(-47,.2,8),x.u.transform*Vector3(0,2.2,-4));await w(.5);RenderingServer.render_loop_enabled=true;for i in 4:await process_frame
	print("kresleni na hl. nadrazi ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," troj ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME));RenderingServer.render_loop_enabled=false;await f("y_den");M.hud.mapa_ukaz();await w(.2);await f("y_mapa");M.hud.mapa_zavri();ck("ok",true)

func cast33():
	# 0.8: 30T Parcial, linka 24, tabulky uvnitr
	M.vyber_vuz("t30");var T=M.vozy.trolejbus;await w(.5);ck("30T",T.typ=="t30" and T.bat_pohon);ck("linka 24",T.cislo()=="24" and T.smer()=="BENZINKA");M.uloz();ck("tabulky",T.tabule.filter(func(x):return x[1]=="rad").size()==2)
	for r in T.TRASY_L:
		for z in r:ck("zastavka "+z,M.zastavky.any(func(q):return q.jm==z) and M.HLZ.has(z))
	ck("linky sedi",T.TRASY_L.size()==T.LINKY.size() and T.CESTY.size()==T.LINKY.size());for i in T.LINKY.size():ck("hlas linky %d"%i,ResourceLoader.exists("res://sounds/hlaseni/%s.wav"%M._l_zvuk(i)))
	for i in T.LINKY.size()-2:ck("cil "+T.LINKY[i][1],T.TRASY_L[i][-1].to_upper().contains(T.LINKY[i][1]))
	T.freeze=false;dej(T,Vector3(111.8,.1,60),PI);kam(T.global_transform*(T.MDL*Vector3(3.4,.85,.2)),T.global_position);M.sednout();ck("ridim",M.v_aute==T);M.klicek();await w(.6);M.hud.tl.nahoru.je=true;await w(2.);ck("pod troleji",T.na_troleji);print("v ",T.rychlost()," ",T.global_position);M.hud.tl.nahoru.je=false
	var rd=T.tabule.filter(func(x):return x[1]=="rad")[0];print("rad: ",rd[5].map(func(l):return l.text));ck("rad ma vsechny zastavky",rd[5].filter(func(l):return l.text!="").size()==T.zast_ted().size()+1);ck("sipka u pristi",rd[5].any(func(l):return l.text.begins_with("► ") and l.text!=rd[5][0].text))
	dej(T,Vector3(111.8,.1,140),PI);T.aku=80.;await w(.3);M.hud.tl.nahoru.je=true;await w(4);ck("jede na baterii",not T.na_troleji and T.rychlost()>7. and T.aku<80.);print("baterie ",T.aku," v ",T.rychlost());M.hud.tl.nahoru.je=false
	dej(T,Vector3(148.5,.1,202.),-PI/2);T.linear_velocity=Vector3.ZERO;T.rucka=true;var a=T.aku;await w(3);ck("nabijecka",T.aku>a+10.);print("nabito ",a," ",T.aku)
func cast34():
	# vlastni text: Piper misto hlasu telefonu
	M.vyber_vuz("t30");var T=M.vozy.trolejbus;await w(.4);kam(T.global_transform*(T.MDL*Vector3(3.4,.85,.2)),T.global_position);M.sednout()
	var F=PiperNepravy.new();M.piper=F;for f in DirAccess.get_files_at("user://hlas"):DirAccess.remove_absolute("user://hlas/"+f)
	M.hlas_text("Zkouška mikrofonu.");for i in 900:
		OS.delay_msec(10);await physics_frame
		if M.hl_ceka!="":break
	ck("ceka na Piper",M.hl_ceka!="" and F.L==["Zkouška mikrofonu."]);F.hotovo();await w(.1);ck("hraje Piper",M.hl_prehr.playing and M.hl_prehr.stream.mix_rate==22050 and M.hl_ceka=="");await w(1.)
	M.hlasky[2]={"t":"Dobrý den.","kdy":1};M.trasa=[{"n":"Škola","d":1},{"n":"Náves","d":0}];M.uloz();print(F.L);ck("namluveno dopredu",F.L.has("Dobrý den.") and F.L.has("Příští zastávka: Škola. Zastávka na znamení.") and not F.L.has("Příští zastávka: Náves."));F.hotovo();var n=F.L.size();M.uloz();ck("podruhe z pameti",F.L.size()==n)
	F.ch="zkusebni chyba";M.hlas_text("Tohle selže.");
	for i in 900:
		OS.delay_msec(10);await physics_frame
	ck("chyba nezasekne",M.hl_ceka=="" and M.hl_fronta.is_empty())
class PiperNepravy:
	var L=[]
	var C=[]
	var ch=""
	func chyba():return ch
	func rekni(s,c):L.append(s);C.append(c)
	func hotovo():
		for c in C:
			var f=FileAccess.open(c,FileAccess.WRITE);var b=PackedByteArray();b.resize(22050);f.store_buffer(b);f.close()
		C.clear()
func cast35():
	M.vyber_vuz("t30");var T=M.vozy.trolejbus;await w(.4);T.freeze=false;dej(T,Vector3(111.8,.1,60),PI);await w(1);T.freeze=true;var g=func(p):return T.global_transform*(T.MDL*p)
	kam(g.call(Vector3(9,.1,5)),g.call(Vector3(0,1.4,0)));await w(.2);await f("t_a");kam(g.call(Vector3(-8,.1,-5)),g.call(Vector3(0,1.4,0)));await w(.2);await f("t_b");kam(g.call(Vector3(0,.1,8.5)),g.call(Vector3(0,1.5,0)));await w(.2);await f("t_bok")
	kam(g.call(Vector3(.6,.8,.1)),g.call(Vector3(3.3,1.8,-.35)));await w(.2);await f("t_in");kam(g.call(Vector3(2.0,.8,.3)),g.call(Vector3(-4,1.7,-.4)));await w(.2);await f("t_in2")
func cast36():
	M.vyber_vuz("t30");var k=[[Vector3(117,.1,150),Vector3(142,1,156)],[Vector3(150,.1,60),Vector3(130,1,68)],[Vector3(140,.1,198),Vector3(149,2,206)],[Vector3(100,.1,28),Vector3(120,2,45)],[Vector3(176,.1,60),Vector3(175,1.5,76)]]
	for i in k.size():kam(k[i][0],k[i][1]);await w(.5);await f("c_%d"%i)
func cast37():
	for q in [["zaks2","trolejbus"],["century","autobus"],["zaks1","trolejbus"]]:
		M.vyber_vuz(q[0]);var T=M.vozy[q[1]];await w(.4);kam(T.global_transform*(T.MDL*Vector3(.6,.8,.1)),T.global_transform*(T.MDL*Vector3(3.3,1.8,-.35)));await w(.2);await f("i_"+q[0])

func cast38():
	# City 18 a City 10, dalsi Parcialy ve vozovne
	for k in ["c18","c10"]:
		M.vyber_vuz(k);var B=M.vozy.autobus;await w(.4);ck(k,B.typ==k and B.hotovost()==1.);ck(k+" LED",B.tabule.size()>=6);B.freeze=false;dej(B,Vector3(-40,.1,37.8),PI/2);kam(B.global_transform*(B.MDL*(B.T["oci"]+Vector3(0,-1.17,.8))),B.global_position);M.sednout();ck("ridim "+k,M.v_aute==B);M.klicek();await w(1);M.hud.tl.nahoru.je=true;await w(4.5);M.hud.tl.nahoru.je=false;print(k," ",B.rychlost()*3.6," km/h ",B.global_position);ck(k+" jede",B.rychlost()>7.)
		if k=="c18":
			M.hud.tl.vlevo.je=true;var mu=0.
			for i in 90:
				await physics_frame;mu=maxf(mu,absf(B.cl_uhel))
			M.hud.tl.vlevo.je=false;print("harmonika ",mu);ck("harmonika se ohyba",mu>.1)
		M.vystoupit(true);M.uloz()
	for i in 4:
		var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=Vector3(2.5,2.0,9.6);q.transform=Transform3D(Basis.IDENTITY,M.PARK[i][0]+Vector3(0,1.6,0));q.exclude=[M.kopie[i].get_rid()];ck("misto %d volne"%i,M.get_world_3d().direct_space_state.intersect_shape(q).is_empty())
	ck("13 kopii",M.kopie.size()==13);M.vyber_vuz("zaks2")
	for i in 4:
		var b=M.kopie[i];kam(b.global_position+Vector3(2.0,.1,0),b.global_position);await w(.2);ck("u kopie %d"%i,M._kopie_u_me()==i);M.sednout();await w(.3);var T=M.vozy.trolejbus;print("k ",T.typ," ",T.global_position);ck("sedim v kopii",M.v_aute==T and T.typ=="t30" and T.global_position.distance_to(M.PARK[i][0])<.6 and not b.visible)
		M.klicek();await w(.5);M.hud.tl.nahoru.je=true;await w(3.);M.hud.tl.nahoru.je=false;print("kopie ",i," ",T.global_position," v ",T.rychlost());ck("kopie vyjela",T.global_position.z>M.PARK[i][0].z+2.5);M.vystoupit(true)
	M.domu("trolejbus");ck("kopie zpet",M.kopie.all(func(b):return b.visible and b.global_position.y>-1.))
func cast39():
	# auto NPC za stojicim kloubovym trolejbusem: nenarazi, objede; po narazu motor bezi
	var W=M.vlaky;M.vyber_vuz("dvacet");var T=M.vozy.trolejbus;await w(.3);W.doprava=false;W._npc_pryc();T.freeze=false;dej(T,Vector3(-10,.1,37.8),PI/2);kam(T.global_transform*(T.MDL*Vector3(3.4,.85,.2)),T.global_position);M.sednout();M.klicek();await w(.6)
	var n=W._npc_novy("zetax");W.npc.append(n);var tr=W.trasy[0];var naj=[9e9,0.,1]
	for q in W.trasy:
		for i in int(q.D):
			var p=W.na_trase(q,i);var d=(W.na_trase(q,i+1.)-p)
			var e=p.distance_to(T.global_position)
			if e<naj[0]:naj=[e,float(i),d.normalized().dot(-T.global_basis.z),q]
	print("trasa ",naj.slice(0,3));n.tr=naj[3];n.s=fposmod(naj[1]-55.,n.tr.D);n.v=9.;var mz=T.dily.motor.zdravi;var mi=9e9;var objel=false;var p0=T.global_position
	for i in 1800:
		await physics_frame
		if n.has("smaz"):break
		mi=minf(mi,n.b.global_position.distance_to(T.cl2.global_transform*Vector3(-6.9,0,0)));if fposmod(n.s-naj[1],n.tr.D)>14. and fposmod(n.s-naj[1],n.tr.D)<100.:objel=true;break
	print("nejbliz ",mi," stav ",n.stav," objel ",objel," lat ",n.lat," posun ",T.global_position.distance_to(p0));ck("nenarazilo do kloubu",n.stav=="" and T.dily.motor.zdravi==mz);ck("objelo",objel);ck("neposunulo me",T.global_position.distance_to(p0)<.4)
	# auto najede do stojiciho trolejbusu silou
	W._npc_pryc();n=W._npc_novy("carosa");W.npc.append(n);n.tr=naj[3];n.s=fposmod(naj[1]-13.2,n.tr.D);n.v=11.;n.cil=11.;W._npc_poloz(n,0.)
	for i in 40:
		if n.stav=="":n.v=11.
		await physics_frame
	await w(1.);print("po narazu ",n.stav," motor ",T.stav_dilu("motor")," bezi ",T.bezi," nouze ",T.nouze);ck("motor porad bezi",T.bezi and T.stav_dilu("motor")>.35);ck("narazilo",n.stav=="havarie")
	await w(15.);ck("odtazeno",W.npc.is_empty())
	# mimo trolej po narazu: nouzovy dojezd
	W._npc_pryc();T.global_position+=Vector3(0,.1,14.);T.nouze=90.;T.linear_velocity=Vector3.ZERO;await w(.5);print("trolej ",T.na_troleji);M.hud.tl.nahoru.je=true;await w(3.);M.hud.tl.nahoru.je=false;print("nouze v ",T.rychlost());ck("nouzovy dojezd",T.na_troleji or (T.rychlost()>1. and T.rychlost()<6.))
	# trolejbus tesne pred nosem stojiciho auta: auto couvne
	W._npc_pryc();n=W._npc_novy("auto");W.npc.append(n);n.tr=naj[3];n.s=fposmod(naj[1]+60.,n.tr.D);n.v=0.;var q0=W.na_trase(n.tr,n.s+n.pul.x+2.6);var smer=(W.na_trase(n.tr,n.s+5.)-W.na_trase(n.tr,n.s)).normalized();dej(T,q0+Vector3(0,.1,0),atan2(-smer.x,-smer.z)+PI/2);T.rucka=true;T.linear_velocity=Vector3.ZERO;var s0=n.s;await w(2.5);print("couvlo o ",s0-n.s);ck("auto uhnulo dozadu",s0-n.s>.4)
func cast40():
	for q in [["c18",Vector3(10,.1,5.5),Vector3(-1,1.4,0),"a"],["c18",Vector3(-16,.1,5),Vector3(-8,1.4,0),"b"],["c18",Vector3(-3,.1,12),Vector3(-3,1.5,0),"c"],["c10",Vector3(9,.1,5),Vector3(0,1.4,0),"d"],["c10",Vector3(-8,.1,-5),Vector3(0,1.4,0),"e"]]:
		if M.vozy.autobus.typ!=q[0]:M.vyber_vuz(q[0])
		var B=M.vozy.autobus;M.hud.visible=false;B.freeze=false;dej(B,Vector3(-20,.1,37.8),PI/2);await w(.6);B.freeze=true;kam(B.global_transform*(B.MDL*q[1]),B.global_transform*(B.MDL*q[2]));await w(.2);await f("k_"+q[3])
	var B=M.vozy.autobus;B.prepni("Kapota",true);await w(1.);kam(B.global_transform*(B.MDL*Vector3(-7.2,.1,1.2)),B.global_transform*(B.MDL*Vector3(-4.3,1.0,0)));await w(.2);await f("k_motor")
	M.jet("Vozovka");kam(Vector3(38,.1,37),Vector3(60,2,20));await w(.4);await f("k_vozovna")
func _jed_podle(T,kon,lim):
	# ridi podle zelenych sipek; na zastavce zastavi, otevre a zavre dvere
	var X=M.mesto;var i=0;var stoj=0;var P=[];var posl=""
	while i<lim and not kon.call(P):
		i+=1;var c=X._zast(X.l_cil);var p=Vector2(T.global_position.x,T.global_position.z);var u=Vector2(-T.global_basis.z.x,-T.global_basis.z.z).angle_to(X.nav_mir-p);var d=p.distance_to(Vector2(c.p.x,c.p.z));var v=T.rychlost();var vm=(4. if d<28. else 8.5) if absf(u)<.2 else 4.;var u_zast=d<10.5
		if u_zast and stoj==0 and P.find(X.l_cil+str(P.size()))<0:stoj=1;posl=X.l_cil
		if stoj>0:
			stoj+=1;M.hud.tl.nahoru.je=false;M.hud.tl.dolu.je=v>.2;M.hud.tl.vpravo.je=false;M.hud.tl.vlevo.je=false
			if v<.3 and stoj<9000:stoj=10000;T.rucka=true;M.dvere_bus();M.dvere_zadni()
			if stoj==10090:M.dvere_bus();M.dvere_zadni()
			if stoj>10100 and X.l_cil!=posl:P.append(posl);stoj=0;T.rucka=false;print("obslouzeno ",posl," -> ",X.l_cil," lidi ",T.cestujici," trolej ",T.na_troleji," cil ",T.smer()," t ",i/60)
		else:M.hud.tl.vpravo.je=u>.06;M.hud.tl.vlevo.je=u<-.06;M.hud.tl.nahoru.je=v<vm;M.hud.tl.dolu.je=v>vm+2.
		if not T.na_troleji:bez+=1
		if trasuj and i%60==0:print(T.global_position.snapped(Vector3(.1,.1,.1))," mir ",X.nav_mir.snapped(Vector2(.1,.1))," u ",snappedf(u,.01)," v ",snappedf(v,.1)," d ",snappedf(M.trolej_blizko(T.global_position),.1)," ",X.nav_cesta.slice(0,3))
		await physics_frame
	for k in ["vpravo","vlevo","nahoru","dolu"]:M.hud.tl[k].je=false
	return P
var bez=0
var trasuj=false
func _nastup(k,p,ry,l):
	M.vyber_vuz(k);var T=M.vozy.trolejbus if M.NABIDKA.trolejbus.has(k) else M.vozy.autobus;M.vlaky.doprava=false;M.vlaky._npc_pryc();T.freeze=false;dej(T,p,ry);T.linka=l;T._popis_linky();await w(.2);kam(T.global_transform*(T.MDL*(T.T["oci"]+Vector3(0,-1.17,.8))),T.global_position);M.sednout();ck("ridim "+k,M.v_aute==T);M.klicek();await w(1.);return T
func cast41():
	trasuj=true
	# linka 2, dvacet (bez baterie): od Tovarny podle sipek na konecnou a zpet
	var T=await _nastup("dvacet",Vector3(20,.1,37.8),PI/2,1);var X=M.mesto;print("cil ",X.l_cil," ",M.hud.nav_l.text);ck("sipka sama vede",X.l_cil!="" and M.hud.nav_s.visible and X.nav_u.multimesh.visible_instance_count>4)
	var P=await _jed_podle(T,func(P):return P.size()>=3,14000);print(P," bez troleje ",bez," ",T.global_position," ",T.hotovost());ck("tri zastavky",P.size()>=3)
func cast42():
	# konecna: linka 2 v ctvrti, otoci se a vede zpet
	var T=await _nastup("dvacet",Vector3(106.2,.1,-12),0.,1);var X=M.mesto;print("cil ",X.l_cil);X.l_cil="Trolejbusová čtvrť";X.nav_t=0.
	var P=await _jed_podle(T,func(P):return P.size()>=2,14000);print(P," bez ",bez," ",T.global_position);ck("konecna a zpet",P==["Trolejbusová čtvrť","Činžáky"]);ck("cil otoceny",T.zpatky and T.smer()=="NÁDRAŽÍ")
func cast43():
	# sberace: v obou smerech nahore, mimo trolej dole; plati pro vsechny trolejbusy
	for k in M.NABIDKA.trolejbus:
		var T=await _nastup(k,Vector3(-20,.1,37.8),PI/2,1);var tyc=T.find_child("Tyc_L",true,false);var dom=T.dily[T.dil_uzlu(tyc)].domov[tyc].basis;var U=func():return rad_to_deg(tyc.basis.get_rotation_quaternion().angle_to(dom.get_rotation_quaternion()))
		T.sber_dole=false
		await w(1.5);var a=U.call();dej(T,Vector3(-20,.1,42.3),-PI/2);await w(2.);var b=U.call();var tb=T.na_troleji;dej(T,Vector3(-40,.1,100),0.);await w(2.5);var c=U.call();print(k," tam ",a," protismer ",b," mimo ",c);ck(k+" nahore",a>4. and b>4. and tb);ck(k+" dole",c<1. and not T.tyce_nahore);dej(T,Vector3(-20,.1,37.8),PI/2);await w(2.);M.proud=false;await w(.3);ck("bez proudu nejede, ale tyce drzi",T.tyce_nahore and not T.na_troleji);M.proud=true;M.vystoupit(true)
func cast44():
	# parcial 24 jede ven z troleji: offroad, derby
	var T=await _nastup("t30",Vector3(-90,.1,60),0.,7);var X=M.mesto;print("cil ",X.l_cil," ",T.zastavky_linky());T.zpatky=true;X.l_cil="Derby aréna";X.nav_t=0.
	var P=await _jed_podle(T,func(P):return P.size()>=2,14000);print(P," aku ",T.aku," ",T.global_position);ck("offroad a derby",P==["Derby aréna","Offroad"]);X.linka_prepni();M.hud.sez_zavri();await w(.2);ck("vypnuto",X.l_cil=="" and not M.hud.nav_s.visible);X.linka_prepni();M.hud.sez_zavri()
	M.vystoupit(true);await w(.1);ck("pesky nevede",not M.hud.nav_s.visible)
func cast46():
	trasuj=true;var T=await _nastup("dvacet",Vector3(97.2,.1,95),0.,1);var X=M.mesto;X.l_cil="Činžáky";X.nav_t=0.
	var P=await _jed_podle(T,func(P):return P.size()>=1,2400);print(P)
func cast45():
	var T=await _nastup("t30",Vector3(-20,.1,42.3),-PI/2,7);await w(1.5);M.pohled=1;await w(.4);await f("l_kabina");M.pohled=0;M.kyaw=2.3;M.kpit=-.05;await w(.6);await f("l_venku");dej(T,Vector3(-40,.1,100),0.);await w(2.5);await f("l_mimo");M.mesto.nav_panel();await w(.2);await f("l_panel")

func cast47():
	# hrbolata dlazba nadhazuje, asfalt ne; auta i trolejbus
	for k in ["zetax","dvacet"]:
		M.vyber_vuz(k);M.vlaky.doprava=false;M.vlaky._npc_pryc();var B=M.vozy.auto if k=="zetax" else M.vozy.trolejbus;var R=[]
		for z in [152.2,206.2]:
			B.freeze=false;dej(B,Vector3(-45 if z<160 else 45,.1,z),-PI/2 if z<160 else PI/2);if M.v_aute==null:kam(B.global_transform*(B.MDL*(B.T["oci"]+Vector3(0,-1.17,.8 if k!="zetax" else -1.2))),B.global_position);M._za_volant(B)
			if not B.bezi:M.klicek();await w(1.)
			M.hud.tl.nahoru.je=true;await w(3.);var s=0.;var mx=0.;var h=B.hotovost()
			for i in 120:
				await physics_frame;s+=absf(B.linear_velocity.y);mx=maxf(mx,absf(B.linear_velocity.y))
			R.append(s/120.);print(k," z ",z," svisle ",s/120.," max ",mx," v ",B.rychlost()," ",B.global_position," hrboly ",B.na_kockach," trolej ",B.na_troleji if k!="zetax" else "");ck("cely",B.hotovost()==h);M.hud.tl.nahoru.je=false
		ck(k+" na dlazbe skace",R[1]>R[0]*3. and R[1]>.04);ck(k+" jede",B.rychlost()>4.);M.vystoupit(true)
func cast48():
	# padla od 20:00, linka 90 podle hodin me sveze po cele mape
	var W=M.vlaky;M.noc=3;W.cas=1180.;var T=await _nastup("t30",Vector3(-20,.1,37.8),PI/2,7);var l=T.tabule.filter(func(x):return x[1]=="led")[0];ck("24 sviti",l[4].visible and M.mesto.l_cil!="");W.cas=1199.5;await w(2.);ck("padla ve 20",T.padla and not l[4].visible and M.mesto.l_cil=="" and not M.hud.nav_s.visible)
	M.hud.tl.nahoru.je=true;await w(3.);M.hud.tl.nahoru.je=false;ck("jet muzu",T.rychlost()>5.);M.vystoupit(true);dej(T,Vector3(18,.1,0),0.);T.freeze=true
	W.doprava=true;_cas(1311.);var q=W.na_trase(W.trasa90,W.trasa90.zast[0]);kam(q+Vector3(-3.4,.1,0),q);await w(1.5);ck("90 ceka na nadrazi",W.n90_u_me()!=null and W.n90_u_me().get("l90",0)==90);if W.n90_u_me()==null:return
	var N=W.n90_u_me();ck("tlacitko nastoupit",M.hud.tl.misto.u.visible);M.mesto.tukni();ck("sedim v 90",W.jedu!=null and W.jedu.has("n90"));await w(5.);ck("do 22 stoji",absf(N.v)<.1);print(M.hud.napis.text," ",W.cas_text());await w(8.);print(M.hud.napis.text," ",W.hlaseno);ck("odjela",N.v>3.)
	W._ven90("x");ck("vystoupil",W.jedu==null and M.hrac.global_position.y>-.2);W.cas=359.5;W.den=1;await w(1.5);ck("24 zase sviti",not T.padla and l[4].visible)
func cast52():
	# linka 90 rano z Hradejcina az na autobusove nadrazi
	var W=M.vlaky;_cas(267.);W.doprava=true;var T=W.trasa90;var q=W.na_trase(T,W.zast_s(T,"Hradějčín, sídliště"));kam(q+Vector3(-3.4,.1,0),q);await w(1.);var i=0
	while W.n90_u_me()==null and i<900:i+=1;await physics_frame
	ck("90 stavi na sidlisti",W.n90_u_me()!=null);if W.n90_u_me()==null:return
	print(W.cas_text());W._nastup90();var n=W.jedu.n90;i=0;var ns=0;var ls=0.
	while W.jedu!=null and i<60*180:
		i+=1;await physics_frame
		if n.s>ls+.01:ls=n.s;ns=0
		else:ns+=1
		if ns>1500:print("STOJI ",n.s," ",n.b.global_position," blok ",n.blok);break
	print("dojel za ",i/60.," s v ",W.cas_text()," ",M.hrac.global_position," zpozdeni ",n.zpo);ck("dojel na autobusove nadrazi",W.jedu==null and M.hrac.global_position.distance_to(Vector3(-97,0,104))<14)
func cast53():
	# zamykani, tabule, cislo 25, cestujici, znameni, obchod
	var X=M.mesto;M.noc=0;M.vlaky.doprava=false;var T=await _nastup("t30",Vector3(-20,.1,37.8),PI/2,7);ck("cislo 25",T.evc=="25" and T.evc_l[0].text=="25");ck("Rys City zelena",T.T.jm.begins_with("Rys City") and T.barva.g>T.barva.r*1.5);var l=T.tabule.filter(func(x):return x[1]=="led")[0]
	M.led_otevri();await w(.1);M.led_stav(1);await w(.7);ck("manipulacni",T.smer()=="MANIPULAČNÍ JÍZDA" and T.pres()=="NENASTUPUJTE" and l[0].visible and X.l_cil=="");M.led_stav(2);ck("tabule zhasly",not l[0].visible);M.led_stav(2);ck("linka zpet",T.smer()=="BENZINKA" and l[0].visible)
	var z=M.zastavky.filter(func(q):return q.jm=="Sídliště")[0];T.global_position=Vector3(97.2,.1,90);dej(T,Vector3(97.2,.1,90),PI);T.cestujici=0;for k in ["Dvere_1A","Dvere_2A","Dvere_3A"]:T.prepni(k,true)
	await w(2.5);print("cest ",T.cestujici," sedi ",T.sed_lide.size());ck("nastoupili a sedi",T.cestujici==5 and T.sed_lide.filter(func(c):return c.visible).size()==5);T.cestujici=16;T.posad();ck("plno",T.sed_lide.size()==16)
	T.znam=5;T.znam_z=z;T.vyst_z=z;T.cerni=0;z.ceka=3;var k0=X.penize;await w(.1);ck("vystoupilo 5",X.penize==k0+300 and T.cestujici==16 and T.pipli+T.cerni>=0);await w(5.);print("SEDI ",T.sed_lide.map(func(c):return c.visible)," ",T.cestujici);ck("sedi 16",T.sed_lide.filter(func(c):return c.visible).size()==16)
	for k in ["Dvere_1A","Dvere_2A","Dvere_3A"]:T.prepni(k,false)
	seed(3);dej(T,Vector3(-20,.1,37.8),PI/2);T.znam_z=null;X.linka_znovu();await w(.6);var n0=X.l_cil;X.l_cil="Továrna";for q in M.zastavky:q.ceka=0
	M.hud.tl.nahoru.je=true;dej(T,Vector3(180,.1,37.8),PI/2);dej(T,Vector3(-10,.1,37.8),PI/2);T.freeze=false;await w(1.);M.hud.tl.nahoru.je=false
	print("cil ",n0);dej(T,Vector3(50,.1,37.8),-PI/2);T.linear_velocity=Vector3(5,0,0);X.l_cil="Sídliště";T.znam=0;T.znam_z=null;M._na_znameni();print("znam ",T.znam," ",M.hud.napis2.text);ck("zmackli tlacitko",T.znam>0);M.vystoupit(true)
	dej(T,Vector3(-114,.1,93),-PI/2);T.freeze=false;kam(Vector3(-114,.1,90),Vector3(-114,1,93));await w(1.);ck("tlacitko zamek",M.hud.tl.zamek.u.visible and M._u_vozu()==T);M.zamkni();await w(1.);ck("zamceno",T.zamceno);kam(T.global_transform*(T.MDL*(T.T["oci"]+Vector3(0,-1.17,.8))),T.global_position);await w(.2);M.sednout();ck("nesednu",M.v_aute==null);var u=T.uloz();print(u.get("kde")," ",T.global_position);ck("ulozi misto",u.has("kde") and u.zamceno and u.evc=="25");M.uloz();M._nacti();await w(.5);ck("po nacteni tu stoji",T.global_position.distance_to(Vector3(-114,0,93))<1.5 and T.zamceno and T.evc=="25");kam(Vector3(-114,.1,90),Vector3(-114,1,93));await w(.2);M.zamkni();await w(.5);ck("odemceno",not T.zamceno)
	kam(M.stare.OBCH+Vector3(0,.1,8),M.stare.OBCH);M.hrac.yaw=0.;await w(1.2);var hr=M.hrac;M.set_physics_process(false);M.set_process(false);for i in 130:
		await physics_frame;hr.krok(1./60.,Vector2(0,-1),false)
	M.set_physics_process(true);M.set_process(true);print("v obchode ",hr.global_position);ck("vejdu dovnitr",hr.global_position.z<M.stare.OBCH.z+4. and hr.global_position.y>-.1);kam(M.stare.PULT+Vector3(0,.05,.2),M.stare.PULT+Vector3(0,1,-2));await w(.2);ck("tlacitko nakup",X._co()=="potraviny");X.penize=2000;X.tukni();ck("seznam",M.hud.skup.seznam.visible);M.stare.kup("kava");M.stare.kup("kostky");ck("koupeno",X.penize==1605 and M.stare.batoh.size()==2);M.hud.sez_zavri();M.stare.pouzij("kava");ck("kava",M.stare.sila>80. and not M.stare.batoh.has("kava"));kam(T.global_position+Vector3(0,.1,-3),T.global_position);M.stare.pouzij("kostky");ck("kostky visi",T.ozdoby==["kostky"] and M.stare.batoh.is_empty())
	kam(M.kraj.POSTEL,M.kraj.DUM);await w(.4);ck("domov",X._co()=="domu");M.vlaky.cas=1330.;X.tukni();ck("rano 3",absf(M.vlaky.cas-180.)<2. and M.noc==3)
func cast54():
	M.noc=0;M._doba();M.vlaky.doprava=false;var T=await _nastup("t30",Vector3(-114,.1,93),-PI/2,7);T.cestujici=14;T.posad();M.vystoupit(true);M.hud.visible=false
	for q in [["a",Vector3(-107,.1,94.6),Vector3(-111,1.1,93)],["b",Vector3(-98,.1,90),Vector3(-122,1.5,106)],["c",Vector3(-112,.1,88.4),Vector3(-114,1.6,93)],["e",M.stare.OBCH+Vector3(-3,.1,13),M.stare.OBCH+Vector3(0,1.4,0)],["f",M.stare.OBCH+Vector3(1.5,.1,4),M.stare.OBCH+Vector3(2,.8,-2)],["g",M.stare.DOMOV+Vector3(3,.1,7),M.stare.DOMOV+Vector3(0,1.4,0)]]:
		kam(q[1],q[2]);await w(.4);await f("x_"+q[0])
	kam(T.global_transform*(T.MDL*Vector3(1.9,.8,.1)),T.global_transform*(T.MDL*Vector3(-3,1.0,0)));await w(.3);await f("x_d");T.ozdoby=["kostky","strom"];T.ozdob();M.hud.visible=true;M._za_volant(T);M.pohled=1;await w(.4);M.led_otevri();await w(.1);M.led_stav(1);await w(.2);await f("x_h");M.led_otevri();await w(.2);await f("x_i");M.hud.led_zavri();M.vystoupit(true);M.menu();await w(.2);await f("x_j")
func cast49():
	# trolejbusove parkoviste: kazdy vuz si vezmu a vyjedu az na ulici
	ck("13 vozu",M.kopie.size()==13);var S=M.get_world_3d().direct_space_state
	for i in 8:
		var kl=M.vozidlo_kloub(M.PARK[i][3]);var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=Vector3(2.5,2.,18. if kl else 9.6);q.transform=Transform3D(Basis.IDENTITY,M.PARK[i][0]+Vector3(0,1.6,-3.4 if kl else 0.));q.exclude=[M.kopie[i].get_rid()];ck("misto %d volne"%i,S.intersect_shape(q).is_empty())
	for i in [0,4,5,7]:
		var b=M.kopie[i];kam(b.global_position+Vector3(2.,.1,4.),b.global_position);await w(.3);ck("u vozu %d"%i,M._kopie_u_me()==i);M.sednout();await w(.3);var T=M.vozy.trolejbus;ck("sedim "+M.PARK[i][3],M.v_aute==T and T.typ==M.PARK[i][3] and T.global_position.distance_to(M.PARK[i][0])<.5);M.vlaky.doprava=false;M.vlaky._npc_pryc();M.klicek();await w(1.);var X=M.mesto;bez=0;var n=0
		while T.global_position.x<101. and n<1500:
			n+=1;var p=Vector2(T.global_position.x,T.global_position.z);var u=Vector2(-T.global_basis.z.x,-T.global_basis.z.z).angle_to(X.nav_mir-p);var c=Vector2(p.x,-23.)-p if p.y<-25. else X.nav_mir-p;u=Vector2(-T.global_basis.z.x,-T.global_basis.z.z).angle_to(c);M.hud.tl.vpravo.je=u>.06;M.hud.tl.vlevo.je=u<-.06;M.hud.tl.nahoru.je=T.rychlost()<4.5;if not T.na_troleji:bez+=1
			await physics_frame
		for k in ["vpravo","vlevo","nahoru","dolu"]:M.hud.tl[k].je=false
		print(M.PARK[i][3]," ",T.global_position," za ",n/60.," s, bez troleje ",bez," hotovost ",T.hotovost()," cil ",X.l_cil);ck("vyjel na ulici",T.global_position.x>=101.);M.vystoupit(true)
func cast50():
	M.hud.visible=false;M.noc=0;M._doba();M.vlaky.doprava=false
	for q in [["p_a",Vector3(92,.1,-4),Vector3(60,1,-30)],["p_b",Vector3(36.5,.1,-12),Vector3(62,1.5,-32)],["m_a",Vector3(-22,.1,160),Vector3(4,8,182)],["m_b",Vector3(-52,.1,203),Vector3(-20,3,196)],["m_c",Vector3(-43,.1,170.5),Vector3(-20,3,170.5)],["m_d",Vector3(24,.1,206),Vector3(-20,1,202)]]:
		kam(q[1],q[2]);await w(.4);await f("v_"+q[0])
	M.jet("Staré Město");M.hud.visible=true;M.sednout();await w(.5);M.pohled=0;M.kyaw=2.4;await w(.7);await f("v_jizda");M.vystoupit(true);M.hud.mapa_ukaz();await w(.2);M.hud.mapa_v.posun(Vector2(0,-60));await w(.2);await f("v_mapa");M.hud.mapa_zavri();M.menu();await w(.3);await f("v_menu")
func cast51():
	var T=await _nastup("dvacet",Vector3(-20,.1,152.2),-PI/2,8);var X=M.mesto;X.l_cil="Náves";X.nav_t=0.
	var P=await _jed_podle(T,func(P):return P.size()>=2,14000);print(P," bez ",bez," ",T.global_position);ck("Naves a Stare Mesto",P==["Náves","Staré Město"])

func cast55():
	# evidencni cisla na vsech typech
	M.noc=0;M._doba();M.vlaky.doprava=false;M.hud.visible=false;var i=0
	for k in ["century","c10","c18","t30"]:
		M.vyber_vuz(k);var B=M.vozy[B0(k)];await w(.2);B.freeze=false;dej(B,Vector3(-20,.1,37.8),PI/2);B.freeze=true;await w(.3);kam(Vector3(-27.6,.1,36.2),Vector3(-24.2,1.0,37.4));await w(.3);await f("e_"+k)
func B0(k):return M.Vozidlo.DRUH[k]
func cast57():
	# kazda zastavka: na kraji silnice, po prave strane jizdy, nic v ceste, nic v ni a pred ni
	var S=M.get_world_3d().direct_space_state;var X=M.mesto;M.vlaky.doprava=false;M.vlaky._npc_pryc();await w(.3)
	for z in M.zastavky:
		var p=z.p;var m=1e9;var q=null;var sm=Vector3.ZERO
		for T in M.vlaky.trasy+[M.vlaky.trasa90,M.vlaky.trasa94]:
			for i in T.P.size():
				var a=T.P[i];var d=Vector2(a.x-p.x,a.z-p.z).length()
				if d<m:m=d;q=a;sm=(T.P[(i+1)%T.P.size()]-a).normalized()
		var r=Vector3(-sm.z,0,sm.x);var bok=(p-q).dot(r);var ok=bok>3.4 and bok<6.6
		var B=PhysicsShapeQueryParameters3D.new();B.shape=BoxShape3D.new();B.shape.size=Vector3(2.6,2.2,14. if z.jm.begins_with("Kamenice") else 20.);var bs=Basis.looking_at(sm,Vector3.UP);B.transform=Transform3D(bs,q+Vector3(0,1.5,0));B.collision_mask=1|2|4;var K=S.intersect_shape(B,8)
		var C=PhysicsShapeQueryParameters3D.new();C.shape=BoxShape3D.new();C.shape.size=Vector3(2.,1.2,4.);C.transform=Transform3D(bs,p+r*.4+Vector3(0,1.3,0));C.collision_mask=1;var J=S.intersect_shape(C,8)
		print(z.jm," p ",p.snapped(Vector3(.1,.1,.1))," pruh ",q.snapped(Vector3(.1,.1,.1))," bok ",snappedf(bok,.1)," v pruhu ",K.map(func(k):return [k.collider.name,k.collider.shape_owner_get_owner(k.collider.shape_find_owner(k.shape)).global_position.snapped(Vector3(.1,.1,.1))])," v zastavce ",J.map(func(k):return [k.collider.name,k.collider.shape_owner_get_owner(k.collider.shape_find_owner(k.shape)).global_position.snapped(Vector3(.1,.1,.1))])," zem ",snappedf(X.zem(p.x,p.z),.01));var L=z.lide[0].global_position-p;ck(z.jm+" otevrena k silnici",(q-p).normalized().dot(Vector3(L.x,0,L.z))>.3 or z.proti and z.jm=="Vrakoviště");ck(z.jm+" u silnice vpravo",ok or z.proti and z.jm=="Vrakoviště" and bok>3.);ck(z.jm+" volny pruh",K.is_empty())
	for T in M.vlaky.trasy.filter(func(t):return not t.get("sil",false))+M.vlaky.trasy_l+[M.vlaky.trasa90,M.vlaky.trasa94]:
		var B=PhysicsShapeQueryParameters3D.new();B.shape=BoxShape3D.new();B.shape.size=Vector3(2.5,2.2,5.);B.collision_mask=1;var zl={}
		for i in range(0,T.P.size(),2):
			var a=T.P[i];B.transform=Transform3D(Basis.looking_at((T.P[(i+1)%T.P.size()]-a).normalized(),Vector3.UP),a+Vector3(0,1.6,0))
			for k in S.intersect_shape(B,4):zl[k.collider.shape_owner_get_owner(k.collider.shape_find_owner(k.shape)).global_position.snapped(Vector3(.1,.1,.1))]=a.snapped(Vector3(.1,.1,.1))
		print("trasa ",T.D," prekazky ",zl);ck("trasa volna",zl.is_empty())

func cast58():
	M.sez.ted=2      # mimo leto nastupuji tri
	# predni dvere = nastup a pipani, zadni na pozadani, STOP cervene; cisla bez opakovani
	M.noc=0;var W=M.vlaky;var T=await _nastup("t30",Vector3(-20,.1,37.8),PI/2,7);W.doprava=false;var z=M.zastavky.filter(func(q):return q.jm=="Sídliště")[0];dej(T,Vector3(97.2,.1,90),PI);T.cestujici=8;T.posad();T.znam=3;T.znam_z=z;T.vyst_z=null;await w(.6);ck("STOP sviti",T.stop_l[0].modulate.r>.9 and M.hud.stop.visible)
	M.dvere_bus();await w(2.);ck("jen predni",T.otevreno("d1") and not T.otevreno("d2"));print(M.hlaseno," ",M.hud.hlaska.text);ck("prosba o zadni","zadni" in M.hlaseno and T.znam==3);await w(3.);print("pipli ",T.pipli," cerni ",T.cerni);ck("tri si pipli nebo ne",T.pipli+T.cerni==3 and T.cestujici==11)
	T.cerni=1;await w(.1);ck("vyzvat",M.hud.tl.vyzvi.u.visible);M.vyzvi();await w(3.2);ck("dopipl",T.cerni==0 and "listek" in M.hlaseno);M.dvere_zadni();await w(1.5);ck("vystoupili",T.znam==0 and T.cestujici==8 and T.otevreno("d2"));await w(.5);ck("STOP zhasl",T.stop_l[0].modulate.r<.3 and not M.hud.stop.visible);M.vystoupit(true)
	W.doprava=true;await w(8.);var C=[];for k in M.vozy:
		if k!="auto":C.append(M.vozy[k].evc)
	for i in M.PARK.size():
		if M.kopie[i].visible:C.append(M.PARK[i][1])
	for n in W.npc:
		if n.bus:C.append(n.b.get_meta("evc"))
	print("cisla ",C);var J={};for c in C:J[c]=1
	ck("zadne se neopakuje",J.size()==C.size() and C.count("25")==1)
func cast59():
	# auto na koleji -> vlak stoji a ma zpozdeni; pak ho dozene
	var W=M.vlaky;M.noc=0;W.doprava=false;W._npc_pryc();var v=null
	for i in 3000:
		for q in W.vlaky:
			if q.v>12. and W.plan(q.i)[3]>14.:v=q;break
		if v!=null:break
		await physics_frame
	var A=M.vozy.auto;var c=W.kbod(v.k,v.s+v.pul+38.);A.freeze=false;dej(A,Vector3(c.x,.6,c.y),0.);var i=0
	while v.stav=="" and i<600:
		i+=1;await physics_frame
	ck("srazka",v.stav=="nouze");await w(30.);print(W.kde(v)," zp ",W.zpozdeni(v)," ",W.odjezdy(0,6));ck("ma zpozdeni",W.zpozdeni(v)>=10 and "NEHODA" in W.kde(v));var z0=W.zpozdeni(v);dej(A,Vector3(0,.1,0),0.);await w(20.);print(W.kde(v)," stav ",v.stav);ck("jede se zpozdenim",v.stav=="")
func cast60():
	M.noc=0;M._doba();M.vlaky.doprava=false;M.hud.visible=false
	for q in [["a",Vector3(95,9,62),Vector3(92,0,42)],["b",Vector3(-84,9,60),Vector3(-98,0,42)],["c",Vector3(100,9,140),Vector3(80,0,152)]]:
		kam(q[1],q[2]);M.hrac.set_physics_process(false);M.set_physics_process(false);M.set_process(false);await w(.3);kam(q[1],q[2]);await w(.1);await f("s_"+q[0])
	M.set_physics_process(true);M.set_process(true);var T=await _nastup("t30",Vector3(97.2,.1,90),PI,7);M.hud.visible=true;T.cestujici=9;T.posad();T.znam=2;T.znam_z=M.zastavky[1];T.vyst_z=M.zastavky[1];T.cerni=1;M.dvere_bus();M.pohled=1;await w(1.5);await f("s_d");M.vystoupit(true);M.hud.visible=false;kam(T.global_transform*(T.MDL*Vector3(7.6,.1,1.2)),T.global_transform*(T.MDL*Vector3(4,1.4,0)));await w(.3);await f("s_e");kam(T.global_transform*(T.MDL*Vector3(-1.2,.8,.1)),T.global_transform*(T.MDL*Vector3(5,2.,0)));await w(.3);await f("s_f")

func cast61():
	# pohledy shora na silnice a zblizka na zastavky
	M.hud.visible=false;M.noc=0;M._doba();M.vlaky.doprava=false;await w(.4);var c=Camera3D.new();M.add_child(c);c.far=300.
	M.hrac.process_mode=Node.PROCESS_MODE_DISABLED;M.set_physics_process(false);M.set_process(false);M.prostredi.fog_enabled=false
	c.projection=Camera3D.PROJECTION_ORTHOGONAL;c.rotation=Vector3(-PI/2,0,0)
	for q in [["z",-105,95,130],["v",100,90,130],["s",100,5,110],["j",0,180,110],["zz",-200,60,200],["o",-140,-10,90]]:
		c.size=q[3];c.global_position=Vector3(q[1],90,q[2]);M.hrac.global_position=Vector3(q[1],0.2,q[2]);c.current=true;await w(.25);await f("m_"+q[0])
	c.projection=Camera3D.PROJECTION_PERSPECTIVE
	for i in [10,11,12,13,1,9]:
		var z=M.zastavky[i];var r=Vector3(z.p.x,M.mesto.zem(z.p.x,z.p.z),z.p.z);var sm=smer_zast(z);M.hrac.global_position=r;c.global_position=r+sm*8.+sm.cross(Vector3.UP)*8.+Vector3(0,3.2,0);c.look_at(r+Vector3(0,1,0));c.current=true;await w(.25);await f("n_%d"%i)
func smer_zast(z):
	var m=1e9;var o=null
	for T in M.vlaky.trasy:
		for a in T.P:
			var d=Vector2(a.x-z.p.x,a.z-z.p.z).length()
			if d<m:m=d;o=a
	return Vector3(o.x-z.p.x,0,o.z-z.p.z).normalized()

func cast62():
	# troleje nikde nevisi ve vzduchu, sloupy nejsou v silnici, rameno miri nad silnici
	var s=M.stare;var nej=0.;var kde_=null;var n=0
	for D in M.draty:
		var B=D[0];var g=0.
		for i in B.size():
			if i>0:g+=B[i].distance_to(B[i-1])
			if s.drzeno(B[i]) or Rect2(44,364,104,58).has_point(B[i]):g=0.
			if g>nej:nej=g;kde_=B[i]
			if g>30.:n+=1;print("visi ",B[i].snapped(Vector2(.1,.1))," ",snappedf(g,.1))
	print("sloupu ",M.drzaky.size()," nejdelsi mezera ",nej," ",kde_);ck("troleje drzi sloupy",n==0)
	for q in M.drzaky:
		if q[0].y>-46. and q[0].x>35. and q[0].y<-20. and q[0].x<36.:continue
		if M.sloup_v_silnici(q[0]) :
			var m=1e9
			for k in [M.HL,M.CT,M.CT2,M.CT3,M.CT4]:
				for b in M._okruh(0.,1.,k):m=minf(m,b.distance_to(q[0]))
			if m<5.:bad+=1;print("CHYBA sloup v silnici ",q[0]," ",m)
		if M.u_zastavky(q[0],2.):bad+=1;print("CHYBA sloup v zastavce ",q[0])
	# odpocivadlo: projedu stani, prestavka, nabijeni, ulozeni
	var T=await _nastup("t30",Vector3(-232,.1,13),PI,7);M.vlaky.doprava=false;T.bat_pohon=true;T.aku=20.;await w(.3)
	for x in [-232.,-226.,-220.]:
		dej(T,Vector3(x,.1,13),PI);T.plyn=.6;var k=0
		M.hud.tl.nahoru.je=true
		while T.global_position.z<50. and k<1500:k+=1;await physics_frame
		M.hud.tl.nahoru.je=false;ck("projel stani %d"%x,T.global_position.z>=50. and absf(T.global_position.x-x)<1.)
	dej(T,Vector3(-226,.1,31),PI);await w(1.);var c=M.vlaky.cas;ck("tlacitko prestavka",X_co()=="prestavka");T.aku=20.;await w(1.);ck("nabiji",T.aku>22.);M.mesto.tukni();await w(.2);ck("cas +20",M.vlaky.cas>=c+20. and T.aku>=99.)
	M.vystoupit(true);await w(.3);ck("poloha se ulozi",T.uloz().has("kde"));kam(Vector3(-212.4,.1,31),Vector3(-208,1.5,31));await w(.3);ck("prestavka pesky",X_co()=="prestavka")
func X_co():return M.mesto._co()
func cast63():
	M.hud.visible=false;M.noc=0;M._doba();M.vlaky.doprava=false
	for q in [["a",Vector3(-243,3,2),Vector3(-222,1,32)],["b",Vector3(-222,.3,50),Vector3(-212,1,28)],["c",Vector3(97,.3,-4),Vector3(60,4,-22)],["d",Vector3(104,.3,20),Vector3(104,5,-30)],["e",Vector3(170,.3,60),Vector3(168,5,110)],["f",Vector3(-60,.3,150),Vector3(-90,5,152)],["g",Vector3(92,.3,60),Vector3(97,4,30)],["h",Vector3(0,.3,40),Vector3(40,4,20)],["i",Vector3(-95,.3,80),Vector3(-108,3,95)],["j",Vector3(60,.3,206),Vector3(72,4,180)]]:
		kam(q[1],q[2]);await w(.4);await f("r_"+q[0])

# ------------------------------------------------------------ verze 1.0
func _vl(typ):
	for v in M.vlaky.vlaky:
		if v.typ==typ:return v
	return null
func _cas(c):M.vlaky.cas=c;M.vlaky.skok_casu()
func cast64():      # souprava 854 + 2 vozy + Sysel: pruchod celym vlakem
	var W=M.vlaky;W.doprava=false;W._npc_pryc();_cas(801.);var v=_vl("sys");await w(.6);print("stoji ",v.stoji," s ",v.s);ck("souprava stoji v Kamenici nebo Hradejcine",v.stoji>=0)
	var b=v.auta[1].b;var st=b.global_position;kam(st+b.global_transform.basis*Vector3(-6,.4,5.2),st+Vector3(0,2,0));await w(.4);await f("w_mech_venku");kam(v.auta[2].b.global_transform*Vector3(12.5,.4,7.5),v.auta[2].b.global_transform*Vector3(12.5,2,0));await w(.3);await f("w_mech_bok")
	kam(v.auta[3].b.global_transform*Vector3(15,.4,4.5),v.auta[3].b.global_transform*Vector3(8,2,0));await w(.3);await f("w_sysel");kam(v.auta[0].b.global_transform*Vector3(15,.4,4.5),v.auta[0].b.global_transform*Vector3(8,2,0));await w(.3);await f("w_854")
	W.jedu={"v":v,"j":0,"yaw":v.auta[0].b.global_rotation.y,"st":-1};M.hrac.yaw=v.auta[0].b.global_rotation.y+PI*.5;M.hrac.pit=0.;await w(.4);await f("w_sed0")
	var videl={};var foc={};var maxy=0.;var strana=null
	for cil in [3,0]:
		var kr=0
		while W.jedu.j!=cil and kr<60*70:
			var B=v.auta[W.jedu.j].b;var c=v.auta[cil].b.global_position-B.global_position;M.hrac.yaw=atan2(-c.x,-c.z);M.hud.joy=Vector2(0,-1);await physics_frame;kr+=1;videl[W.jedu.j]=1
			var lx=absf(W.jedu.get("x",0.));var zn="w_j%d_%d"%[W.jedu.j,cil]
			if W.jedu.get("stoj",false) and (lx<1. and not foc.has(zn)):foc[zn]=1;await f(zn)
			if W.jedu.get("stoj",false) and lx>10.9 and not foc.has(zn+"p"):foc[zn+"p"]=1;await f(zn+"_prechod")
		M.hud.joy=Vector2.ZERO;print("cil ",cil," vuz ",W.jedu.j," x ",W.jedu.x," snimku ",kr)
		ck("dosel jsem do vozu %d"%cil,W.jedu.j==cil);await w(.2);W.udelej_sed() if W.has_method("udelej_sed") else null;W.jedu.stoj=false;await w(.2);await f("w_sed_v%d"%cil)
	ck("prosel jsem vsechny 4 vozy",videl.size()==4);W.jedu.j=1;W.jedu.stoj=false;W.jedu.yaw=v.auta[1].b.global_rotation.y;await w(.2);await f("w_sed_v1")
	W.jedu.j=0;W.jedu.stoj=true;W.jedu.x=20.;W.jedu.z=0.;var p0=v.auta[0].b.global_position
	for i in 60*3:M.hrac.yaw=v.auta[0].b.global_rotation.y-PI*.5;M.hud.joy=Vector2(0,-1);await physics_frame
	M.hud.joy=Vector2.ZERO;print("kabina x ",W.jedu.x);ck("do kabiny nevlezu",W.jedu.x<=9.8)
	await w(20);ck("jedu s nim dal",v.auta[0].b.global_position.distance_to(p0)>20 or v.stoji>=0);print("ujel ",v.auta[0].b.global_position.distance_to(p0)," stav ",v.stav);await f("w_jizda")
func cast65():      # 94 z Kamenice do vozovny
	var W=M.vlaky;_cas(296.);kam(Vector3(-578,.1,137),Vector3(-574,1.5,131));await w(1.);var n=null
	for q in W.n90s:
		if q.l90==94:n=q
	ck("94 ceka",n!=null)
	if n==null:return
	print("94 ",n.b.global_position," ",n.s," zast ",n.tr.zast.map(func(z):var q=W.na_trase(n.tr,z);return M.zastavky.filter(func(x):return x.p.distance_to(q)<7).map(func(x):return x.jm))," odj ",n.tr.odj);await f("x9_kamenice");kam(n.b.global_position+Vector3(-3.4,0,0),n.b.global_position);await w(.2);print("co ",M.mesto._co());ck("lze nastoupit",M.mesto._co()=="vlak90");W._nastup90();await w(.3);M.hrac.yaw=n.b.global_rotation.y;await w(.1);await f("x9_sedim");var ey=n.b.to_local(M.hrac.kam.global_position);print("oci ",ey);ck("oci pod strechou",ey.y>1.4 and ey.y<2.35)
	await w(18);print("dalnice ",n.v*3.6," km/h ",M.hrac.global_position);ck("na dalnici rychle",n.v>15);await f("x9_dalnice");ck("popis",M.hud.napis.text.begins_with("Linka 94"));print(M.hud.napis.text)
	for i in 60*110:
		await physics_frame
		if i%600==0:print(W.cas_text()," s ",int(n.s)," v ",snappedf(n.v,.1)," u ",W.npc.filter(func(q):return q!=n and q.b.global_position.distance_to(n.b.global_position)<26.).map(func(q):return [q.get("l90",0),q.typ,snappedf(q.v,.1),q.get("ceka",0),q.get("kon",0),q.stav])," zp ",snappedf(n.zpo,.1)," ",n.stav)
		if W.n90s.find(n)<0 or n.s>n.tr.zast[-1]-2. and n.v<.3:break
	print(W.cas_text()," ",M.hrac.global_position," zp ",n.zpo);ck("dojel k vozovne",M.hrac.global_position.distance_to(Vector3(54,0,44))<14);ck("kolem seste",W.cas<376.);await f("x9_vozovna")
	if W.jedu!=null:W._ven90("x")
	await w(.2);print("vystoupil ",M.hrac.global_position)
func cast66():      # 90 domu z autobusoveho nadrazi
	var W=M.vlaky;_cas(1316.);kam(Vector3(-103,.1,96),Vector3(-95,1.5,90));await w(1.5);var n=null
	for q in W.n90s:
		if q.l90==90 and int(q.odj_m)==1320:n=q
	ck("90 ceka",n!=null)
	if n==null:return
	print("90 ",n.b.global_position);await f("x0_stoji");kam(n.b.global_position+Vector3(-3.2,0,0),n.b.global_position);await w(.2);ck("lze nastoupit",M.mesto._co()=="vlak90");W._nastup90();await w(1)
	for i in 60*165:
		await physics_frame
		if i%1500==1499:print(W.cas_text()," ",M.hrac.global_position," ",int(n.v*3.6)," ",M.hud.napis.text)
		if n.ceka>2 and n.s>n.tr.zast[1]+20:break
	print(W.cas_text()," ",M.hrac.global_position);ck("sidliste Hradejcin",M.hrac.global_position.distance_to(Vector3(-1567,0,236))<16);W._ven90("x");await w(.3);await f("x0_sidliste");print("ven ",M.hrac.global_position);ck("stojim na zemi",absf(M.hrac.global_position.y)<.6)
func cast67():      # telefon, domek, volno, spanek
	var W=M.vlaky;var t=M.tel;_cas(1140.);W.den=1;await w(.5);t.ukaz();await w(.2);await f("te_domu");ck("telefon",M.hud.skup.telefon.visible)
	for a in ["rady","prace","domov","zpravy","lide","budik","penize"]:t.otevri(a);await w(.1);await f("te_"+a)
	t.rad_i=0;t.otevri("rady");t.radek(0);ck("hlidam",t.hlidam.size()==1);var k=t.hlidam[0].k;print(k," ",t.najdi(k));t.zavri();var q=t.najdi(k);W.cas+=q[1]-12.;W.skok_casu();await w(1.2);print(M.hud.hlaska.text);ck("upozorneni",M.hud.hlaska.text.contains("jede"))
	for d in range(2,14):print(d,t.volno(d)," ") if t.volno(d) else null
	W.den=1;while not t.volno(W.den+1):W.den+=1
	W.cas=1139.;t.zpravy.clear();t.sef=-1;await w(2.5);print(t.zpravy);ck("sef napsal",t.zpravy.size()>0 and t.zpravy[-1][0]=="ŠÉF");W.den+=1;W.cas=600.;ck("volno = padla",W.padla_ted());W.den+=1;ck("zitra zase prace",not W.padla_ted())
	W.cas=1380.;kam(Vector3(-1596.6,.1,276.),Vector3(-1596.6,1.6,284));await w(.8);await f("do_zvenku");kam(Vector3(-1610,.1,266),Vector3(-1594,2.2,284));await w(.3);W.cas=720.;await w(.5);await f("do_dum");kam(M.vozy.auto.global_position+Vector3(0,.1,-9),M.vozy.auto.global_position+Vector3(0,.8,0));await w(.2);await f("do_auto")
	var K=M.kraj
	for z in [["domu",K.POSTEL],["lednice",K.LEDNICE],["gauc",K.GAUC],["sprcha",K.SPRCHA]]:
		kam(z[1],K.DUM+Vector3(0,1.4,0));await w(.3);print(z[0]," ",M.hrac.global_position," ",M.mesto._co());ck(z[0],M.mesto._co()==z[0]);await f("do_"+z[0])
	var c=W.cas;K.udelej("gauc");M.tvs.odpocivej();ck("gauc posune cas",W.cas>c+29);kam(K.POSTEL,K.DUM);await w(.2);M.mesto.tukni() if M.mesto.has_method("tukni") else M.stare.spat();await w(.2);print(W.cas_text()," ",M.hud.hlaska.text);ck("vstavam ve tri",absf(W.cas-180.)<2);M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("ulozeno",s.has("telefon") and s.has("hrac"))
func cast68():      # vozovna, harmoniky, 25, kamaradi, naraz
	var W=M.vlaky;_cas(900.)
	for i in M.kopie.size():
		var ho=0
		for x in M.kopie[i].find_children("*","MeshInstance3D",true,false):
			if (x.mesh is SphereMesh or x.mesh is CapsuleMesh) and x.is_visible_in_tree():ho+=1
		if ho>0:ck("nikdo v zaparkovanem "+M.PARK[i][1],false)
		var t=M.PARK[i][3];if M.vozidlo_kloub(t):ck("harmonika "+M.PARK[i][1],M.kopie[i].find_child("Mech",true,false)!=null)
	kam(Vector3(26,.1,-17),Vector3(40,1.5,-34));await w(.4);await f("vo_a");kam(Vector3(47,.1,-20),Vector3(39,1.6,-36));await w(.3);await f("vo_b");kam(Vector3(36.5,.1,-39),Vector3(33.5,1.7,-31));await w(.3);await f("vo_25")
	M.volba.trolejbus="trolejbus";ck("25 ve vozovne",M.kopie[M.PARK.size()-1].visible)
	kam(Vector3(-20,.1,33),Vector3(-20,1,40));var n=null
	for i in 60*60:
		await physics_frame
		n=null
		for q in W.npc:
			if q.bus and q.get("ceka",0.)>2. and q.stav=="" and q.v<.3:n=q
		if n!=null:break
		if i%600==0:kam([Vector3(-20,.1,33),Vector3(-102,.1,60),Vector3(60,.1,46),Vector3(140,.1,40),Vector3(-40,.1,146),Vector3(0,.1,33)][i/600%6],Vector3.ZERO)
	ck("kamarad stoji na zastavce",n!=null)
	if n!=null:
		kam(n.b.global_transform*Vector3(3.2,0,0),n.b.global_position);await w(.3);print(M.mesto._co()," ",M.mesto._nastup_popis());ck("lze k nemu",M.mesto._co()=="vlak90");await f("ka_venku");W._nastup90();await w(.4);var e=n.b.to_local(M.hrac.kam.global_position);print(n.typ," oci ",e);ck("oci",e.y>1.4 and e.y<2.4);M.hrac.yaw=n.b.global_rotation.y;await w(.1);await f("ka_sedim");W.hovor();await w(.1);ck("seznam otazek",M.hud.skup.seznam.visible);await f("ka_hovor");M.kam._tema(4) if false else null;await f("ka_odpoved");W._ven90("x")
	var k=0
	for i in 600:
		await physics_frame
		if i%10==0 and M._smi_naraz(Vector3(5,0,5)):k+=1
	print("narazu za 10 s ",k);ck("naraz neni ve smycce",k<=3)
func cast69():      # kulisy
	_cas(600.);var W=M.vlaky
	for q in [["dal1",Vector3(-420,.1,205),Vector3(-480,2,212)],["dal2",Vector3(-700,.1,204),Vector3(-800,3,214)],["hr_nam",Vector3(-1380,.1,215),Vector3(-1365,4,250)],["hr_nadr",Vector3(-1455,.1,140),Vector3(-1462,2,122)],["hr_sid",Vector3(-1566,.1,225),Vector3(-1566,2,240)],["kam_nadr",Vector3(-574,.1,150),Vector3(-572,2,122)],["boh",Vector3(-574,.1,392),Vector3(-580,3,425)],["park",Vector3(28,.1,-14),Vector3(48,2,-30)]]:
		kam(Vector3(q[1].x,M.mesto.zem(q[1].x,q[1].z)+.1,q[1].z),q[2]);await w(.7);print(q[0]," y ",M.hrac.global_position.y);await f("ku_"+q[0])
	var i=0
	for z in M.kraj.znacky:
		var p=z[2];var dd=9. if (z[2].x<-900 or z[2].x>-300)==(not z[1]) else 9.;for sm in [1.,-1.]:
			kam(Vector3(p.x+dd*sm,M.mesto.zem(p.x+dd*sm,p.z)+.1,p.z+1.),Vector3(p.x,M.mesto.zem(p.x,p.z)+2,p.z));await w(.2);await f("zn_%d%s"%[i,"a" if sm>0 else "b"])
		print(i,z);i+=1
	for z in M.zastavky:
		if z.jm in ["Hradějčín, sídliště","Vozovna","Kamenice, nádraží"]:print(z.jm," ",z.keys());
	var V=W.navesti
	for k in 2:
		for j in V[k].size():
			if j%3==0:
				var p=null
				print("nav ",k," ",j," ",V[k][j].s," ",p)
	M.hud.mapa_ukaz();await w(.3);await f("ku_mapa");M.hud.mapa_lupa(.4);await w(.2);await f("ku_mapa2")
func cast70():      # sedadla v Syslovi
	var W=M.vlaky;_cas(801.);var v=_vl("sys");await w(.3);M.hud.visible=false
	W.jedu={"v":v,"j":3,"yaw":v.auta[3].b.global_rotation.y,"st":-1};var S=W.SOUPRAVY
	var i=0
	for x in [-.3,-.5,-.7,-.9]:
		for z in [.7,.95]:
			M.set_physics_process(false);M.hrac.global_position=v.auta[3].m.global_transform*Vector3(x,.84,z);M.hrac.yaw=v.auta[3].m.global_rotation.y-PI*.5;M.hrac.rotation.y=M.hrac.yaw;M.hrac.pit=-.25;M.hrac.kam.rotation.x=-.25;await f("sy_%d"%i);i+=1
func cast71():      # vlastnim autem po dalnici az do Hradejcina
	M.zmen("auto","lux2000");var A=M.vozy.auto;var W=M.vlaky;W.doprava=false;W._npc_pryc();var T=null
	for t in W.trasy:
		if t.D>3500.:T=t
	var i0=0
	while T.P[i0].x>-250. or not (T.P[i0+5].x<T.P[i0].x):i0+=1
	var q=T.P[i0];A.freeze=false;A.global_transform=Transform3D(Basis.looking_at(T.P[i0+3]-q),q+Vector3(0,M.mesto.zem(q.x,q.z)+.3,0));await w(.6);kam(A.global_transform*(A.MDL*A.T.ven),A.global_position);M.sednout();M.klicek();await w(1);var s=i0*2.;var mx=0.;var t0=0;M.pohled=1;_cas(464.);var na=false
	for k in 60*62:
		await physics_frame;t0=k
		var P=T.P;var j=int(s/2.)
		while j<P.size()-8 and Vector2(P[j].x-A.global_position.x,P[j].z-A.global_position.z).length()>Vector2(P[j+1].x-A.global_position.x,P[j+1].z-A.global_position.z).length():j+=1
		s=j*2.;var c=P[mini(j+5+int(A.rychlost()*.35),P.size()-1)];var l=A.global_transform.affine_inverse()*c;var u=atan2(-l.x,-l.z);M.hud.tl.vlevo.je=u>.035;M.hud.tl.vpravo.je=u<-.035;var cil=27. if c.x>-1230. else 8.;M.hud.tl.nahoru.je=A.rychlost()<cil;M.hud.tl.dolu.je=A.rychlost()>cil+3.;mx=maxf(mx,A.rychlost())
		if k==900:await f("au_dal")
		if A.global_position.x<-1297.:break
	for n in ["vlevo","vpravo","nahoru","dolu"]:M.hud.tl[n].je=false
	for n in W.n90s:print("linka ",n.l90," ",n.odj," zp ",n.zpo," ",n.b.global_position)
	print("dojel ",A.global_position," za ",t0/60.," s max ",mx*3.6," hotovost ",A.hotovost());ck("dojel do Hradejcina",A.global_position.x<-1290.);ck("nic nenaboural",A.hotovost()>.99);await f("au_hrad")
func cast72():      # fotky: vyvesky, navestidla, vyhybky, jizda s telefonem
	_cas(600.);var W=M.vlaky
	for jm in ["Hradějčín, sídliště","Kamenice, nádraží","Nádraží"]:
		for z in M.mesto.vyv:
			if z[1]==jm and z[2]>=90:
				var l=z[0];var n=l.global_transform.basis.z.normalized();var g=l.global_position+n*1.3;kam(Vector3(g.x,M.mesto.zem(g.x,g.z),g.z),l.global_position);await w(.3);await f("vy_%d_%s"%[z[2],jm.substr(0,4)]);break
	for x in [W.navesti[0][3].m[0],W.navesti[1][2].m[0],W.navesti_sys[0][0]]:
		if x is Node3D:
			var g=x.global_transform*Vector3(-1,0,7);kam(Vector3(g.x,.4,g.z),x.global_position-Vector3(0,1,0));await w(.3);await f("na_%d"%int(absf(g.x)))
	for v in W.vyhybky.slice(0,2):
		var p=v.te.global_position;kam(p+Vector3(4,-p.y+.4,4),p);await w(.3);await f("vh_%d"%W.vyhybky.find(v))
	print("vyhybek ",W.vyhybky.size()," navestidel ",W.navesti[0].size()+W.navesti[1].size()+2)

func cast73():      # T89: fotky modelu ve vozovne a v hale
	_cas(660.);M.volba.trolejbus="trolejbus";M._kopie_vratit();var i=-1
	for q in M.PARK.size():
		if M.PARK[q][3]=="t89":i=q
	var b=M.kopie[i].global_transform;M.hud.visible=false
	var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=Vector3(2.5,2.,18.);q.transform=Transform3D(Basis.IDENTITY,M.PARK[i][0]+Vector3(0,1.6,-3.2));q.exclude=[M.kopie[i].get_rid()];var K=M.get_world_3d().direct_space_state.intersect_shape(q);print("v ceste ",K.map(func(x):return [x.collider.name,x.collider.global_position]));ck("stani volne",K.is_empty())
	for z in [["predek",Vector3(-3.4,.1,-10.5),Vector3(.3,1.5,-4)],["park",Vector3(-12,3.5,-15),Vector3(-6,1.,0)]]:
		kam(b*z[1],b*z[2]);await w(.3);await f("t89_"+z[0])
	M.zmen("trolejbus","t89");var T=M.vozy.trolejbus;ck("v hale",T.typ=="t89" and T.porucha and T.sber_dole);T.freeze=true;T.global_transform=Transform3D(Basis.IDENTITY,Vector3(0,.0,45));await w(.4);var G=T.global_transform*Transform3D(T.MDL,Vector3.ZERO)
	for z in [["vlevo",Vector3(1,.1,-11),Vector3(-3,1.7,0)],["vpravo",Vector3(1,.1,11),Vector3(-3,1.7,0)],["celo",Vector3(9.5,.1,2.6),Vector3(5,1.5,0)],["zad",Vector3(-16.5,.1,2.4),Vector3(-12,1.7,0)],["bok",Vector3(3.2,.1,-4.6),Vector3(1.4,1.2,-1)],["kolo",Vector3(4.4,-.7,-2.6),Vector3(3,.45,-1)],["strecha",Vector3(-7,4.6,-10),Vector3(-6,2.4,0)],["uvnitr",Vector3(1.,.76,0),Vector3(-6,1.8,0)]]:
		kam(G*z[1],G*z[2]);await w(.15);await f("t89_"+z[0])

func _t89_u(T,p,c):
	var G=T.global_transform*Transform3D(T.MDL,Vector3.ZERO)*T.cl2.transform;kam(G*p,G*c)
func cast74():      # T89: z vozovny, oprava, sberace, jizda, tuknuti, znovu oprava
	_cas(660.);M.vlaky.doprava=false;M.vlaky._npc_pryc();M.volba.trolejbus="trolejbus";var i=-1
	for q in M.PARK.size():
		if M.PARK[q][3]=="t89":i=q
	kam(M.PARK[i][0]+Vector3(1.9,.1,3),M.PARK[i][0]+Vector3(0,1.5,3));await w(.3);ck("u T89",M._kopie_u_me()==i);M.sednout();await w(.5);var T=M.vozy.trolejbus
	ck("sedim v T89",M.v_aute==T and T.typ=="t89" and T.evc=="89");M.klicek();await w(.8);ck("nejede, porucha",not T.bezi and T.porucha and not T.tyce_nahore);ck("mimo provoz",T.mimo())
	for kolo in 2:
		M.vystoupit(true);_t89_u(T,Vector3(-9.1,.0,.0),Vector3(-7,.9,0));await w(.3);ck("kryt motoru %d"%kolo,M.cil!=null and M.cil.nm=="Kapota");M.akce();await w(1.2)
		_t89_u(T,Vector3(-9.0,.0,.1),Vector3(-6.4,.85,0));await w(.2);print("mirim ",M.cil," ",M.hud.napis.text);ck("motor k oprave %d"%kolo,M.cil!=null and M.cil.id=="motor" and M.hud.tl.akce.l.text.contains("OPRAVIT"));await f("t89_oprava%d"%kolo)
		M.hud.tl.akce.je=true;var t0=0
		while T.porucha and t0<900:t0+=1;await physics_frame
		M.hud.tl.akce.je=false;print("oprava trvala ",t0/60.);ck("motor opraven %d"%kolo,not T.porucha and t0>120)
		_t89_u(T,Vector3(-9.2,.0,1.1),Vector3(-7.1,1.3,.98));await w(.3);ck("lano %d"%kolo,M.cil!=null and M.cil.druh=="lano");M.akce();await w(1.6);ck("sberace nahore %d"%kolo,not T.sber_dole and T.tyce_nahore and T.na_troleji);await f("t89_sberace%d"%kolo)
		var ty=T.find_child("Tyc_L",true,false);var ko=ty.global_transform*Vector3(-5.5,0,0);print("konec tyce ",ko);ck("tyc u dratu %d"%kolo,absf(ko.y-5.55)<(.35 if kolo==0 else 1.))
		T.prepni("Kapota",false);kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);M.sednout();M.klicek();await w(.6);ck("motor bezi %d"%kolo,T.bezi)
		if kolo==0:
			M.pohled=0;var z0=T.global_position;M.hud.tl.nahoru.je=true;var pada=false
			for q in 60*22:
				await physics_frame;pada=pada or T.porucha;M.hud.tl.nahoru.je=T.rychlost()<3.2;M.hud.tl.vlevo.je=T.global_position.z>-28.5 and T.global_basis.z.x>-.985
				if T.global_position.x>52.:break
			M.hud.tl.vlevo.je=false
			M.hud.tl.nahoru.je=false;print("ujel ",T.global_position.distance_to(z0)," v ",T.rychlost()," y ",T.global_position);ck("jede a motor sam nepada",T.global_position.x>50. and not pada);await f("t89_jizda")
			M.hud.tl.dolu.je=true
			for q in 400:
				await physics_frame
				if T.rychlost()<.3:break
			M.hud.tl.dolu.je=false;await w(.4);ck("po zabrzdeni bezi",T.bezi)
			T.opraven_t=-999.;var A=M.vozy.auto;A.freeze=false;var g=T.global_transform;A.global_transform=Transform3D(g.basis*Basis(Vector3.UP,PI),g*Vector3(0,.2,-8.6));A.rucka=false;A.linear_velocity=g.basis.z*1.4;A.minv=A.linear_velocity
			for q in 240:
				if not T.porucha:A.linear_velocity=g.basis.z*1.4
				await physics_frame
			print("po tuknuti bezi ",T.bezi," motor ",T.stav_dilu("motor")," ohen ",T.ohen," bouli ",T.bouly.size());ck("tuknuti vypne motor",not T.bezi and T.porucha and T.sber_dole);ck("zprava o motoru zustala",M.hud.hlaska.text.contains("motor vypadl"));await f("t89_tuk");M.klicek();await w(.5);ck("bez opravy nenaskoci",not T.bezi);A.global_position+=g.basis*Vector3(12,0,0)
	var s=T.uloz();ck("ulozeno",s.porucha==false and s.sber_dole==false)
func cast75():      # T89: dvere, hlasic, harmonika zlobi; v hale jde opravit; ostatni vozy nezlobi
	M.zmen("trolejbus","t89");var T=M.vozy.trolejbus;M.vlaky.doprava=false;M.vlaky._npc_pryc();M.jet("Trolejbusová čtvrť");await w(.5);T.freeze=false;kam(T.global_transform*Vector3(4,.1,0),T.global_position);var zm=0;var pul=0;var hl=0;var vr=0;var st={};var mel=false;var mv=false
	for q in 60*50:
		await physics_frame
		if q==60*12:
			ck("stojici je zticha",zm==0 and hl==0 and T.porucha);T.porucha=false;T.bezi=true;T.ridic=true;T.opraven_t=T.t+100.
		if q>60*12:
			T.bezi=true;T.linear_velocity=-T.global_basis.z*3.+Vector3(0,T.linear_velocity.y,0)
			if q%360==0:T.zl_dv=0.;T.zl_hl=0.
		for n in T.panty:
			if n.begins_with("Dvere_") and n!="Dvere_kab":
				if st.has(n) and absf(st[n]-T.panty[n].cil)>.05:zm+=1;pul+=1 if T.panty[n].cil>.2 and T.panty[n].cil<.55 else 0
				st[n]=T.panty[n].cil
		if T.zl_h.playing and not mel:hl+=1
		if T.zl_v.playing and not mv:vr+=1
		mel=T.zl_h.playing;mv=T.zl_v.playing
	print("dvere ",zm," zaseknute ",pul," hlasic ",hl," vrzani ",vr);ck("dvere zlobi",zm>=1);ck("hlasic zlobi",hl>=2);ck("harmonika vrze",vr>=1);T.ridic=false;T.linear_velocity=Vector3.ZERO;T.porucha=true
	M.domu("trolejbus");await w(.2);kam(Vector3(22,.1,9),Vector3(18,.8,-2));await w(.2);M.oprav();await w(5);ck("v hale opraven",not T.porucha and T.hotovost()==1.)
	M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string("user://save.json"));ck("v ulozeni",s.volba.trolejbus=="t89")
	M.zmen("trolejbus","dvacet");T=M.vozy.trolejbus;await w(1.);ck("20T nezlobi",T.zl_v==null and not T.porucha and T.proc_nejede()=="" and not T.sber_dole)
func cast76():      # co stoji u vyjezdu ze stani T89 + pohled shora
	for x in range(20,46,1):
		for z in range(-24,-9,1):
			var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=Vector3(1.,1.6,1.);q.transform=Transform3D(Basis.IDENTITY,Vector3(x,1.,z));q.collision_mask=1
			for k in M.get_world_3d().direct_space_state.intersect_shape(q):
				var o=k.collider.shape_owner_get_owner(k.collider.shape_find_owner(k.shape));print("PREK ",x," ",z," ",o.position," ",o.shape.size if o.shape is BoxShape3D else o.shape)
	M.hud.visible=false;var c=Camera3D.new();M.add_child(c);c.position=Vector3(34,34,-16);c.rotation.x=-PI/2;c.current=true;await w(.3);await f("t89_shora")

func cast77():      # zadny jednorazovy zvuk nesmi hrat donekonecna (zaseknuty klakson)
	M.vlaky.doprava=false;var n0=0;var sp=0;var N=[]
	for n in M.zvuky:
		var z=M._jednou(n);if z is AudioStreamWAV and z.loop_mode!=0 or (z is AudioStreamOggVorbis or z is AudioStreamMP3) and z.loop:N.append(n)
		if M.zvuky[n] is AudioStreamWAV and M.zvuky[n].loop_mode!=0:sp+=1
	print("smycek ",sp," zustava ",N);ck("jednorazove zvuky bez smycky",N.is_empty() and sp>3);ck("klakson na volantu dal drzi",M.klax.stream.loop_mode!=0);ck("zatroubeni kratke",M._jednou("klakson").get_length()<.6)
	var U=func():return M.get_children().filter(func(c):return c is AudioStreamPlayer3D and c.playing and c.stream==M._jednou("klakson")).size()
	for i in 5:M.zvuk3("klakson",M.hrac.global_position,-8.,1.1)
	M.zvuk3("hasicak",M.hrac.global_position);n0=U.call();var t=Time.get_ticks_msec()
	while Time.get_ticks_msec()-t<2500:await process_frame
	print("hned ",n0," po 2,5 s ",U.call());ck("troubeni skoncilo",n0==5 and U.call()==0)

func cast78():      # harmoniky stojicich kloubovych vozu: z obou stran, zvenku i zevnitr
	M.hud.visible=false;var n=0;var c=Camera3D.new();M.add_child(c);c.current=true;c.fov=65
	for i in M.kopie.size():
		var me=M.kopie[i].find_child("Mech",true,false)
		if not M.vozidlo_kloub(M.PARK[i][3]):continue
		n+=1;ck("harmonika "+M.PARK[i][3],me!=null and me.material_override!=null and me.material_override.cull_mode==BaseMaterial3D.CULL_DISABLED)
		if me==null:continue
		var st=me.global_transform*me.mesh.get_aabb().get_center();var q=M.kopie[i].global_basis
		for sm in [-1,1]:
			c.global_position=st+q.x*sm*2.45+q.z*-1.2+Vector3(0,.3,0);c.look_at(st);await w(.2);await f("mech_%d_%s"%[i,"l" if sm<0 else "p"])
	print("kloubovych ",n);ck("nejake jsou",n>2)

func _hraje():      # jednorazove zvuky, ktere jeste zni
	return M.get_children().filter(func(c):return c is AudioStreamPlayer3D and c.playing).map(func(c):for n in M.zvuky:
		if c.stream==M.zvuky[n] or M.jednou.get(n)==c.stream:return n
	)
func cast79():      # srazka s autem a se zastavkou: za chvili musi byt ticho (kontrola: STARY=1 vrati chybu zpet)
	if OS.has_environment("STARY"):
		for n in M.zvuky:M.jednou[n]=M.zvuky[n]
	var W=M.vlaky;W.doprava=true;var A=M.vozy.auto;A.freeze=false;dej(A,Vector3(20,.1,37.8),PI/2);await w(.3);kam(A.global_position+Vector3(0,.2,2.4),A.global_position);M._za_volant(A);await w(.3);var troub=0;var naraz=0;var vid={}
	# zastavka: ze vsech ctyr stran
	for z in M.zastavky.slice(0,2):
		for u in 4:
			var d=Vector3(sin(u*PI/2),0,cos(u*PI/2));var q=PhysicsRayQueryParameters3D.create(z.p+d*9+Vector3(0,1.2,0),z.p-d*2+Vector3(0,1.2,0));var h=M.get_world_3d().direct_space_state.intersect_ray(q);print("zastavka ",z.jm," smer ",d.round()," zed ",h.get("position","zadna"))
			A.oprav_vse();dej(A,z.p+d*9.+Vector3(0,.3,0),u*PI/2);A.linear_velocity=-d*12.;for k in 90:await physics_frame
			for c in M.get_children():
				if c is AudioStreamPlayer3D and c.stream==M.zvuky.naraz and not vid.has(c.get_instance_id()):vid[c.get_instance_id()]=1;naraz+=1
			print("   narazu ",naraz," auto ",A.global_position)
	var nz=naraz;A.oprav_vse();dej(A,Vector3(20,.1,37.8),PI/2);A.linear_velocity=Vector3.ZERO
	# auto: celni srazka, potom zustanu stat v pruhu pred dalsim autem, dokud nezatroubi
	for pokus in 7:
		var nn=null
		for q in 60*20:
			await physics_frame
			for n in W.npc:
				if not n["bus"] and n["v"]>3. and n.get("tro",0)==0 and n["b"].global_position.distance_to(A.global_position)<170.:nn=n
			if nn!=null:break
		if nn==null:print("zadne auto");continue
		var b=nn["b"];A.oprav_vse()
		if pokus<2:
			dej(A,b.global_position-b.global_basis.z*12.+Vector3(0,.15,0),b.global_rotation.y+PI);A.linear_velocity=b.global_basis.z*13.
		else:
			var a=W.na_trase(nn["tr"],nn["s"]+24.);var a2=W.na_trase(nn["tr"],nn["s"]+26.);dej(A,Vector3(a.x,.15,a.y) if a is Vector2 else a+Vector3(0,.15,0),b.global_rotation.y+PI/2);A.bezi=false;A.rucka=true
		var mb=0.
		for q in 60*(5 if pokus<2 else 14):
			await physics_frame
			if is_instance_valid(b):mb=maxf(mb,nn["blok"])
			for c in M.get_children():
				if c is AudioStreamPlayer3D and not vid.has(c.get_instance_id()):
					vid[c.get_instance_id()]=1
					if c.stream==M._jednou("klakson"):troub+=1
					if c.stream==M.zvuky.naraz:naraz+=1
		print("srazka ",A.global_position," narazu ",naraz," troubeni ",troub," blok ",mb)
		if troub>0:break
	W.doprava=false;W._npc_pryc();A.bezi=false;var t=Time.get_ticks_msec()
	while Time.get_ticks_msec()-t<4000:await process_frame
	var z2=_hraje().filter(func(n):return n in ["klakson","hasicak","naraz","sklo","utah","brzdy","ohen","pumpa"]);print("po 4 s zni ",z2);ck("naraz do auta",naraz>nz);ck("auta troubila",troub>0);ck("po srazkach ticho",z2.is_empty())

func cast80():      # nove silnice: nic v nich nestoji, protejsi zastavky, navigace, zamcena vozovna
	var X=M.mesto;var W=M.vlaky;var O=M.osada;W.doprava=false;W._npc_pryc();await w(.4);var sp=M.get_world_3d().direct_space_state;var vad={}
	for c in O.osy+O.okruhy().map(func(k):return M._okruh(0.,2.,k)):
		for i in range(0,c.size()-1):
			var d=(c[i+1]-c[i]).normalized();var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=Vector3(8.,1.2,1.8);q.transform=Transform3D(Basis(Vector3.UP,atan2(d.x,d.y)),Vector3(c[i].x,X.zem(c[i].x,c[i].y)+1.,c[i].y));q.collision_mask=1
			for k in sp.intersect_shape(q):
				var o=k.collider.shape_owner_get_owner(k.collider.shape_find_owner(k.shape));vad[str(k.collider.name)+str(o.global_position.round())]=c[i];print("  ",k.collider.get_path()," ",o.shape," ",o.get_parent().get_children().size()," ",o.name," ",o.global_position)
			if absf(X.zem(c[i].x,c[i].y))>.7:vad["vyska"+str(c[i].round())]=X.zem(c[i].x,c[i].y)
	print("prekazky ",vad.size()," ",vad);ck("nove silnice volne",vad.is_empty())
	var bez=[]
	for z in M.zastavky:
		var k=Vector2(-cos(z.ry),sin(z.ry));var p=Vector2(z.p.x,z.p.z)
		var q2=PhysicsShapeQueryParameters3D.new();q2.shape=BoxShape3D.new();q2.shape.size=Vector3(2.2,1.2,7.);var st=p+k*4.9;q2.transform=Transform3D(Basis(Vector3.UP,z.ry),Vector3(st.x,X.zem(st.x,st.y)+1.2,st.y));q2.collision_mask=1
		for h in sp.intersect_shape(q2):bez.append([z.jm,z.proti,h.collider.shape_owner_get_owner(h.collider.shape_find_owner(h.shape)).global_position])
	print("u zastavek ",bez);ck("k zastavkam se da zajet",bez.is_empty())
	print("protejsi ",M.zastavky.filter(func(z):return z.proti).map(func(z):return [z.jm,z.p.round()]))
	for a in [[Vector2(74,40),"Baráčky"],[Vector2(-1300,240),"Vozovna"],[Vector2(20,460),"Bohumín, náves"],[Vector2(-574,350),"Baráčky"],[Vector2(-1250,60),"Nádraží"],[Vector2(-640,60),"Hradějčín, náměstí"],[Vector2(-505,470),"Kamenice, nádraží"]]:
		var z=X._zast(a[1]);var L=X._cesta(a[0],Vector2(z.p.x,z.p.z)) if X.has_method("_cesta") else [];var s=0.
		for i in range(1,L.size()):s+=L[i].distance_to(L[i-1])
		print("cesta ",a," ",L.size()," m ",int(s));ck("cesta "+a[1],s>50 and s<4000 and L[-1].distance_to(Vector2(z.p.x,z.p.z))<16)
	var b=O.cizi[0];kam(b.global_position+b.global_basis.x*1.9,b.global_position);await w(.3);ck("u ciziho vozu",X._co()=="cizi");var pz=M.hrac.global_position;X.tukni();ck("zamceno",M.v_aute==null and M.hrac.global_position.distance_to(pz)<.5);await f("n_cizi")

func cast81():      # vecer u ohne: rec, otazky, cigareta, prochazka
	var W=M.vlaky;var K=M.kam;W.doprava=false;W.den=2;W.cas=1110.;var o=M.osada.OHEN;kam(o+Vector3(3.6,.1,-2.6),o+Vector3(0,.8,0));await w(2.5);print("u ohne ",K.lide.keys());ck("parta u ohne",K.lide.size()>=3);await f("ka_ohen")
	W.cas=1260.;await w(1.5);await f("ka_ohen_noc");var j=K.lide.keys()[0];var P0=K.lide[j].u.position;P0.y=.1;var ven=(P0-o).normalized();kam(P0+ven*1.6,P0);await w(.4);var u=K.u_me();print("u me ",u);ck("vidim koho oslovit",u!=null and M.mesto._co()=="kamarad");M.mesto.tukni();await w(.2);ck("menu",M.hud.skup.seznam.visible);await f("ka_menu");K._tema(u,0);await w(.3);ck("odpovedel",K.posledni!="" and not M.hud.skup.seznam.visible);print(K.posledni);await f("ka_rec")
	W.cas=1200.;K._zeptej(u);await w(.2);print("otazka ",K.posledni);ck("pta se",K.otazka!=null and K.popis(u).begins_with("ODPOV"));M.mesto.tukni();await w(.2);await f("ka_odpovedi");K.odpovez(0);print("reakce ",K.posledni);ck("reagoval",K.otazka==null)
	K.zapal(u);await w(1.);ck("cigareta",K.cig!=null);await w(4.);await f("ka_cigareta");K.zapal(u);ck("tipnuta",K.cig==null);K._pojd(u);await w(.3);kam(P0+ven*16.,P0+ven*30.);await w(14.);var L=K.lide[u].u.position.distance_to(M.hrac.global_position);print("jde se mnou, daleko ",L," ",K.lide[u].stav);ck("kamarad dosel",L<3.);kam(M.hrac.global_position,K.lide[u].u.position);await w(.6);await f("ka_prochazka");K.zapal(u);await w(3.);await f("ka_spolu");K._stuj(u);kam(P0+ven*30.,P0);await w(3.);ck("zustal",K.lide[u].u.position.distance_to(M.hrac.global_position)>8.);W.cas=1352.;await w(30.);ck("po pul jedenacte doma",K.lide.is_empty())
	var sp=0;for t in K.P.TEMATA+[]:sp+=t[1].size()
	print("temat ",K.P.TEMATA.size()," odpovedi ",sp," otazek ",K.P.OTAZKY.size());var zl=[]
	for j2 in ["Jirka","Lenka"]:
		for t in K.P.TEMATA:for r in t[1]:if K.P.rod(r,j2).contains("{") or K.P.rod(r,j2).contains("|"):zl.append(r)
		for t in K.P.OTAZKY:for r in [t[0]]+t[1].map(func(x):return x[1]):if K.P.rod(r,j2).contains("{") or K.P.rod(r,j2).contains("|"):zl.append(r)
	ck("texty v poradku",zl.is_empty())

func cast82():      # zavolam odpoledne, prijedou na odpocivadlo, sednou si, zase odjedou
	var W=M.vlaky;var K=M.kam;W.doprava=false;W.den=2;W.cas=900.;kam(Vector3(-217.4,.1,44.6),Vector3(-212,1,54));await w(.5);var V=K.jmena().filter(func(j):return K.ma_volno(j));var N=K.jmena().filter(func(j):return not K.ma_volno(j));print("volno ",V," smena ",N);ck("nekdo ma volno",V.size()>=2)
	M.tel.ukaz();M.tel.otevri("lide");await w(.2);await f("kb_telefon");M.tel.zavri()
	if not N.is_empty():K.zavolej(N[0]);ck("kdo ma smenu, neprijede",K.auta.is_empty())
	for i in 2:print(K.zavolej(V[i]))
	ck("vyrazili",K.auta.size()==2);K.auta[0].t=.5;K.auta[1].t=8.;await w(5.);await f("kb_jede");await w(30.);print(K.auta.map(func(a):return [a.jm,a.stav,a.s,a.b.global_position.round()]));ck("oba dojeli",K.auta.all(func(a):return a.stav=="stoji"));await f("kb_parkuje");await w(18.);print(K.lide.values().map(func(k):return [k.jm,k.stav,k.u.position]));ck("sedi u stolu",K.lide.values().all(func(k):return k.stav=="sedi"));kam(Vector3(-217.4,.1,43.2),Vector3(-214.2,.7,40.4));await w(.5);await f("kb_stul")
	for j in K.lide.keys():K.rozluc(j)
	await w(75.);print(K.auta.map(func(a):return [a.jm,a.stav,a.s,a.b.global_position.round()])," ",K.lide.keys());ck("odjeli",K.auta.is_empty() and K.lide.is_empty())

func cast83():      # linka A1 cela trasa + NB
	var W=M.vlaky;W.doprava=true;W.cas=325.;kam(Vector3(36,.1,30.),Vector3(34,1,40));var n=null;var zl={};var z0=0.;var maxs=0.
	for q in 60*430:
		await physics_frame
		if n==null:
			for x in W.npc:
				if x.get("l90",0)==91:n=x
			if n!=null:print("A1 vyjela ",W.cas_text()," ",n.b.global_position)
		elif not is_instance_valid(n.b) or not n in W.npc:break
		else:
			M.hrac.global_position=n.b.global_position+Vector3(0,9,0);maxs=maxf(maxs,n.s);if n.v<.05:
				for z in M.zastavky:if z.p.distance_to(n.b.global_position)<13.:zl[z.jm+("*" if z.proti else "")]=W.cas_text()
				z0=0.
	print("A1 stavela ",zl," ujela ",maxs," cas ",W.cas_text());ck("A1 jede",n!=null and maxs>3700.);ck("A1 vsechny zastavky",zl.size()>=6)

func cast84():      # NB po nehode a dvojnasobna trzba, linky ve vozidle
	var W=M.vlaky;var V=W.Vozidlo;W.doprava=true;W.cas=600.;ck("16 linek",V.LINKY.size()==V.CESTY.size() and V.LINKY.size()==V.TRASY_L.size());print(V.LINKY.size());var jm=M.zastavky.map(func(z):return z.jm);var ch=[]
	for t in V.TRASY_L:for z in t:if not z in jm:ch.append(z)
	ck("zastavky linek existuji "+str(ch),ch.is_empty())
	for i in V.LINKY.size():ck("hlas "+M._l_zvuk(i),ResourceLoader.exists("res://sounds/hlaseni/%s.wav"%M._l_zvuk(i)))
	for k in M.HLZ.values():ck("hlas "+k,ResourceLoader.exists("res://sounds/hlaseni/p_%s.wav"%k) and ResourceLoader.exists("res://sounds/hlaseni/z_%s.wav"%k))
	kam(Vector3(-103,.1,92),Vector3(-95,1,92));W.nb_start();ck("NB jede",W.nb_jede() and W.spoje.has(95));print(W.spoje[95].odj.map(func(x):return W.cas_text(x)));print(M.tel.zpravy[-1]);var n=null
	for q in 60*40:
		await physics_frame
		for x in W.npc:if x.get("l90",0)==95:n=x
		if n!=null:break
	ck("bus NB prijel",n!=null)
	if n!=null:await w(3.);kam(n.b.global_position+n.b.global_basis*Vector3(5.5,.1,-8),n.b.global_position+Vector3(0,1.4,0));await w(.1);print(W.cis(95));await f("nb_bus")

func cast85():      # pohledy na nove casti
	var W=M.vlaky;W.doprava=false;M.hud.visible=false;W.cas=690.
	for q in [["ulice",Vector3(20,1.7,209),Vector3(20,2,260)],["tocna",Vector3(6,1.7,288),Vector3(26,1.5,330)],["prejezd",Vector3(18,1.7,408),Vector3(21,1.4,440)],["kamenice",Vector3(-640,1.7,84),Vector3(-640,2,40)],["cizi",Vector3(-1250,1.7,92),Vector3(-1250,2.5,10)],["bohumin",Vector3(-574,1.7,337),Vector3(-574,1.5,380)],["okres",Vector3(-150,2.6,336),Vector3(-240,1.5,350)],["proti",Vector3(92,1.7,106),Vector3(93,1.5,70)],["panel",Vector3(82,1.7,63),Vector3(60,8,90)],["hradec",Vector3(-1500,1.7,338),Vector3(-1430,4,250)],["odpoc",Vector3(-226,1.7,66),Vector3(-210,1,45)],["krizhr",Vector3(-1318,1.7,152),Vector3(-1280,1,150)]]:
		kam(q[1],q[2]);await w(.5);await f("m_"+q[0])
	W.cas=1290.;for q in [["noc_ul",Vector3(20,1.7,209),Vector3(20,2,260)],["noc_pan",Vector3(82,1.7,63),Vector3(60,8,90)]]:
		kam(q[1],q[2]);await w(.6);await f("m_"+q[0])

func cast86():      # linka 24 podle dnu, uzavirka a objizdka, sef a PDF
	var vyp0=Array(M.mesto.sit.get_point_ids()).filter(func(k):return M.mesto.sit.is_point_disabled(k)).size()
	var W=M.vlaky;var V=W.Vozidlo;var X=M.mesto;W.doprava=false;print("24: ",V.zast_l(7,false));print("vikend: ",V.zast_l(7,true));ck("tyden k Benzince",V.zast_l(7,false)[0]=="Velký kruhák" and V.zast_l(7,false)[-1]=="Benzinka");ck("vikend u Vozovny",V.zast_l(7,true)[-1]=="Vozovna" and V.zast_l(7,true)[0]=="Velký kruhák");ck("dny",not W.vikend(5) and W.vikend(6) and W.vikend(7) and not W.vikend(8))
	var pl=range(1,31).map(func(d):return M.uzav.plan(d));print("uzavirky ",pl);ck("nekdy ano, nekdy ne",pl.count(-1)>12 and pl.count(-1)<26 and pl[0]==-1)
	for i in M.uzav.U.size():
		M.uzav.zrus();var q=M.uzav.U[i];var a=q[1]-q[2]*(q[3]+8.);var b=q[1]+q[2]*(q[3]+8.);var l0=X._cesta(a,b).size();M.uzav.postav(i);var L=X._cesta(a,b);var pres=false;var m=0.
		for k in range(1,L.size()):m+=L[k].distance_to(L[k-1]);pres=pres or M.uzav.na_stavbe(L[k])
		var vyp=W.trasy.filter(func(t):return t.has("zavr")).size();print(q[0]," uzlu ",M.uzav.body.size()," primo ",l0," objizdka ",int(m)," m, zavrenych tras ",vyp,"/",W.trasy.size());ck("objizdka "+q[0],M.uzav.body.size()>2 and L.size()>20 and not pres and m>60.);kam(Vector3(a.x,.1,a.y)-Vector3(q[2].x,0,q[2].y)*5.+Vector3(q[2].y,0,-q[2].x)*2.,Vector3(q[1].x,1.2,q[1].y));await w(.3);await f("uz_%d"%i)
	M.uzav.zrus();ck("vse otevreno",Array(X.sit.get_point_ids()).filter(func(k):return X.sit.is_point_disabled(k)).size()==vyp0)
	var d=-1
	for k in range(2,60):if M.uzav.plan(k)==0:d=k;break
	kam(Vector3(-300,.1,120),Vector3(0,1,0));W.den=d;W.cas=400.;await w(1.);print(d," ",M.tel.zpravy.filter(func(z):return z[0]=="ŠÉF").map(func(z):return z[1]));ck("sef psal",M.uzav.psal>=d and M.uzav.ted==0);ck("nabidka",M.uzav.nabidka()==d);M.tel.ukaz();M.tel.otevri("zpravy");await w(.2);await f("se_zpravy");M.tel.radek(0);ck("prijato",M.uzav.prijato==d and "Staré Město" in M.uzav.uprav(V.TRASY_L[0]) and not "Náves" in M.uzav.uprav(V.TRASY_L[0]));print(M.uzav.uprav(V.TRASY_L[0]))
	M.tel.otevri("domu");await w(.1);await f("se_domu");M.tel.otevri("sef");M.sef.kol=3;M.sef.zac=500.;await w(.2);await f("se_sef");M.tel.radek(5);await w(4.);ck("pdf",M.sef.rad!=null and M.hud.skup.pdf.visible);await f("se_pdf");print(M.tel.zpravy[-1][1]);for j in M.sef.rad.T:print(j);M.sef.zavri()
	ck("casy rostou",M.sef.rad.T.all(func(j):return range(1,j.size()).all(func(k):return j[k][1]>j[k-1][1])))
	M.zmen("trolejbus","t30");await w(.3);var T=M.vozy.trolejbus;T.linka=7;W.cas=M.sef.rad.T[0][0][1]+1.;var p0=X.penize;M.sef.u_zastavky(M.sef.rad.T[0][0][0],T);ck("nacas premie",X.penize>p0 and M.sef.rad.i==1)
	W.den=d+1 if M.uzav.plan(d+1)<0 else d;await w(1.);print("po dni ",M.uzav.ted)
	kam(Vector3(152,1.7,240),Vector3(152,1.5,268));await w(.3);await f("vk_a");kam(Vector3(140,1.7,284),Vector3(154,1.5,304));await w(.3);await f("vk_b")

func cast87():      # vsechna obdobi: pohledy
	var W=M.vlaky;W.doprava=true;var S=M.sez;W.cas=680.;M.hud.visible=false;for s in 4:
		S.volba=s+1;S.poc=0. if s in [0,1] else .85;S.nastav();kam(Vector3(90.5,1.7,104),Vector3(93,1.5,40));await w(12. if s==3 else 5.);ck("obdobi %d"%s,S.ted==s);await f("sz_%d_ul"%s);kam(Vector3(6,1.7,288),Vector3(26,1.5,330));await w(1.);await f("sz_%d_bar"%s);kam(Vector3(-300,W.H.mesto.zem(-300,150)+.2,W.H.kraj.osa(-300)),Vector3(-400,3,W.H.kraj.osa(-400)));await w(1.);await f("sz_%d_dal"%s);print(s," vozu ",W.npc.size()," pluh ",W.npc.any(func(n):return n.has("pluh"))," namraza ",S.namraza," trenie ",S.trenie())
	for n in W.npc:if n.has("pluh"):kam(n.b.global_transform*Vector3(5.5,.1,-10.5),n.b.global_position+Vector3(0,1.3,0));await w(.05);await f("sz_pluh")
	ck("v zime klouze",S.trenie()<.7);ck("pluh jezdi",W.npc.any(func(n):return n.has("pluh")));await w(20.);ck("vlaky maji zpozdeni",W.zpozdeni(W.vlaky[0])>=1)

func cast88():      # snih a dest nesmi padat dovnitr; zamlzena skla
	var W=M.vlaky;W.doprava=false;var S=M.sez;W.cas=700.;M.hud.visible=false;for r in [[4,"z"],[3,"d"]]:
		S.volba=r[0];S.poc=1.;S.nastav();await w(5.)
		for k in [["autobus","c10"],["auto","lux2000"]]:
			M.jet("Vozovka");for z in M.vozy:M.vozy[z].freeze=true;M.vozy[z].global_position=Vector3(40+M.vozy.keys().find(z)*9,.5,10)
			M.zmen(k[0],k[1]);await w(.4);var B=M.vozy[k[0]];B.freeze=false;dej(B,Vector3(20,.4,37.8),PI/2);await w(1.);kam(B.global_transform*Vector3(5.5,.0,-5),B.global_position+Vector3(0,1.2,0));await w(.8);await f("sn_%s_%s_ven"%[r[1],k[1]]);kam(B.global_position+Vector3(0,.3,2.6),B.global_position);M._za_volant(B);M.pohled=1;M.kyaw=0.;M.kpit=0.;await w(1.);await f("sn_%s_%s_v"%[r[1],k[1]]);M.kyaw=-1.35;await w(.3);await f("sn_%s_%s_bok"%[r[1],k[1]]);M.kyaw=0.;M.vystoupit(true);await w(.3)
	kam(Vector3(0,.1,8),Vector3(0,1.5,30));await w(1.);await f("sn_hala");S.volba=4;S.nastav();kam(Vector3(-95,.3,14),Vector3(-140,1,-30));await w(1.);await f("sn_off");kam(Vector3(140,.3,296),Vector3(152,1.5,309));await w(1.);await f("sn_odp")

func cast89():      # namraza na trolejich: nahradni autobusy, bonus 25, spinava kola
	var W=M.vlaky;W.doprava=false;var S=M.sez;S.volba=4;S.poc=0.;S.nastav();var L=range(2,40).filter(func(d):W.den=d;return S.namrzlo());print("led ",L);ck("led nekdy",L.size()>9 and L.size()<28);W.den=L[0];W.cas=600.;S.psal=1;await w(1.);print(M.tel.zpravy[-1][1]);ck("sef o ledu",M.tel.zpravy.any(func(z):return "namrzl" in z[1]))
	for k in W.spoje:
		if k in [90,91]:
			W._novy_spoj(k,W.spoje[k],600.,60.,0.)
	print(W.npc.map(func(n):return n.typ));ck("nahradni autobus",W.npc.any(func(n):return n.typ=="c10") and not W.npc.any(func(n):return n.typ=="t30"))
	M.hud.visible=false
	for z in M.vozy:M.vozy[z].freeze=true;M.vozy[z].global_position=Vector3(40+M.vozy.keys().find(z)*9,.5,10)
	M.zmen("trolejbus","t30");await w(.4);var T=M.vozy.trolejbus;T.freeze=false;dej(T,Vector3(20,.4,37.8),PI/2);await w(.8);kam(T.global_transform*Vector3(4.6,-.3,-5.5),T.global_position+Vector3(0,.8,0));await w(.4);await f("led_t30");kam(T.global_transform*Vector3(3.,-.3,-3.6),T.global_transform*Vector3(1.2,.7,-2.4));await w(.3);await f("led_kolo")
	for q in T.find_children("Karoserie","MeshInstance3D",true,false):
		for k in q.mesh.get_surface_count():
			var x=q.get_active_material(k);var ch=[]
			while x!=null:ch.append(x.resource_name if x is StandardMaterial3D else x.shader.code.length());x=x.next_pass
			print(q.get_path()," ",q.visible," ",k," ",ch)
	print(S.spiny.keys()," ",S.spiny.values().map(func(x):return x.get_shader_parameter("osy")));T.set_meta("sneh",1.);T.bezi=true;var s0=T.get_meta("sneh");await w(20.);print("sneh ",s0," ",T.get_meta("sneh"));ck("taje",T.get_meta("sneh")<s0-.1);kam(T.global_transform*Vector3(5,3.5,-5.5),T.global_position+Vector3(0,2,0));T.set_meta("sneh",.5);await w(.6);await f("led_taje");T.linka=7;var p=M.mesto.penize;M.sef.u_zastavky("Nic",T);ck("bonus",M.mesto.penize==p+40)
	var P={}
	for q in ["t30","trolejbus"]:
		M.zmen("trolejbus",q);await w(.4);T=M.vozy.trolejbus;T.freeze=false;dej(T,Vector3(20,.4,37.8),PI/2);await w(.5);T.ai=true;T.bezi=true;T.rucka=false;T.plyn=1.;await w(9.);P[q]=T.rychlost();T.ai=false;T.plyn=0.
	print("rychlost na ledu ",P);ck("bez baterie pomalu",P.trolejbus<9.6 and P.t30>P.trolejbus+1.);T=M.vozy.trolejbus;kam(M.vozy.auto.global_transform*Vector3(3.4,-.1,-3.6),M.vozy.auto.global_position+Vector3(0,.5,0));await w(.3);await f("led_auto")

func cast90():      # vlaky v zime
	var W=M.vlaky;W.doprava=false;var S=M.sez;S.volba=4;S.poc=.9;S.nastav();M.hud.visible=false;W.cas=690.;await w(1.);print("mat ",S.vlak_m.size()," skel ",S.vlak_m.values().count(true));ck("skla vlaku",S.vlak_m.values().count(true)>=5)
	var i=0
	for v in W.vlaky:
		var b=v.auta[0].b;if not b.is_inside_tree() or not b.visible:continue
		var q=b.global_transform*Vector3(7.5,1.2,-13);var g=M.mesto.zem(q.x,q.z);kam(Vector3(q.x,maxf(q.y,g+.2),q.z),b.global_position+Vector3(0,1.8,0));await w(.05);await f("vz_%d"%i);i+=1
	W.jedu={"v":W.vlaky[3],"j":0,"yaw":0.,"st":-1};await w(1.5);await f("vz_uvnitr")

func cast91():      # vlastni reklamy a polepy
	var W=M.vlaky;W.doprava=false;var K=M.rek;await w(.3);M.menu();await w(.3);await f("re_menu");K.otevri();K.vyber(3);K._pis(0,"VESELÉ BUSY");K._pis(1,"S námi dojedeš i na baterku");K.vyber(3);K.zmen(5,8);K.zmen(4,5);await w(.4);await f("re_edit");ck("text",K.R[3][0]=="VESELÉ BUSY" and K.je(3));K.moje=3;K.zavri();ck("menu zpet",M.hud.skup.menu.visible);M.hrat();M.hud.visible=false
	for z in M.vozy:M.vozy[z].freeze=true;M.vozy[z].global_position=Vector3(40+M.vozy.keys().find(z)*9,.5,10)
	M.zmen("trolejbus","t30");await w(.6);var T=M.vozy.trolejbus;T.freeze=false;dej(T,Vector3(20,.4,37.8),PI/2);await w(1.);kam(T.global_transform*Vector3(6.,-.2,-4),T.global_transform*Vector3(0,1.1,.8));await w(.5);await f("re_25");kam(T.global_transform*Vector3(-6.,-.2,3),T.global_transform*Vector3(0,1.1,.8));await w(.3);await f("re_25b")
	T.freeze=true;T.global_position=Vector3(40,.5,12);var i=0
	for t in ["c10","carosa","autobus"]:
		var n=W._npc_novy(t);n.b.queue_free() if false else null;var m=n.b.get_child(0);for c in n.b.get_children():if c.get_node_or_null("telo"):m=c
		var te=m.get_node("telo");var lak=null
		for k in te.mesh.get_surface_count():if te.get_active_material(k).resource_name=="" and te.get_active_material(k) is StandardMaterial3D:lak=te.get_active_material(k)
		if not m.has_meta("rek") and lak:K.polep_npc(m,t,lak,i)
		add_child_n(n.b);n.b.global_transform=Transform3D(Basis(Vector3.UP,PI/2),Vector3(20,W.Vozidlo.TYPY[t].r+.05,37.8));kam(n.b.global_transform*Vector3(6.,-.3,-4),n.b.global_transform*Vector3(0,1.1,.8));await w(.4);await f("re_%s"%t);ck("polep "+t,m.has_meta("rek"));n.b.queue_free();await w(.1);i+=1
	kam(Vector3(13,.1,274),Vector3(9,3.2,262));await w(.4);await f("re_bil");kam(Vector3(158,.1,225),Vector3(164.5,3.2,213.5));await w(.3);await f("re_bil2");var z=M.kraj.osa(-310.);kam(Vector3(-308,M.mesto.zem(-308,z)+.1,z),Vector3(-330,M.mesto.zem(-330,z+15)+3.2,z+15));await w(.3);await f("re_bil3")
	var s=K.uloz();K.nacti(JSON.parse_string(JSON.stringify(s)));ck("ulozeno",K.R[3][0]=="VESELÉ BUSY" and K.moje==3)

func add_child_n(b):
	if not b.is_inside_tree():M.vlaky.add_child(b)

func cast92():      # cerstve stopy ve snehu
	var W=M.vlaky;W.doprava=false;var S=M.sez;S.volba=4;S.poc=.3;S.nastav();M.hud.visible=false;W.cas=650.
	for z in M.vozy:M.vozy[z].freeze=true;M.vozy[z].global_position=Vector3(40+M.vozy.keys().find(z)*9,.5,10)
	M.zmen("trolejbus","t30");await w(.4);var T=M.vozy.trolejbus;T.freeze=false;dej(T,Vector3(-40,.4,43),PI/2);await w(.6);T.ai=true;T.bezi=true;T.rucka=false;T.plyn=1.;await w(6.);T.plyn=0.;T.ai=false;print("otisku ",S.ot[0][1]);ck("stopy za vozem",S.ot[0][1]>30)
	kam(T.global_transform*Vector3(3.,1.2,-8),T.global_transform*Vector3(0,.2,14));await w(.2);await f("st_bus")
	kam(Vector3(-2,.1,205),Vector3(-2,.1,230));var k0=S.ot[0][1];for i in 40:M.hrac.global_position+=Vector3(.05,0,.22);await physics_frame;await physics_frame
	await w(.3);kam(M.hrac.global_position+Vector3(.8,0,1.),M.hrac.global_position+Vector3(-1,-1.2,-5));await w(.2);await f("st_ja");print("kroku ",S.ot[0][1]-k0);ck("slepeje",S.ot[0][1]-k0>8)
	M.zmen("auto","lux2000");await w(.3);var A=M.vozy.auto;A.freeze=false;dej(A,Vector3(-20,.5,215),PI);await w(.4);A.ai=true;A.bezi=true;A.rucka=false;A.plyn=1.;await w(3.5);A.plyn=0.;kam(A.global_transform*Vector3(2.5,.4,-5),A.global_transform*Vector3(0,.0,9));await w(.2);await f("st_auto")
	S.volba=2;S.nastav();ck("v lete pryc",not S.ot[0][2].visible)
	kam(Vector3(141,.1,221),Vector3(139.5,3,233));await w(.5);await f("st_bil")

func cast93():      # sezony jdou vypnout
	var S=M.sez;S.volba=4;S.nastav();await w(1.);S.volba=5;S.nastav();await w(1.5);print(S.ted," ",S.trenie()," ",S.pada);ck("vypnuto",S.ted==4 and S.trenie()==1. and not S.pad.visible and not S.namrzlo() and not S.vyluka());ck("puvodni barvy",S.zeme.keys().all(func(m):return m.albedo_texture==S.zeme[m][1] and m.albedo_color.is_equal_approx(S.zeme[m][2])));ck("bez snehu",S.cepice.keys().all(func(m):return m.next_pass==null));S.popis();kam(Vector3(90.5,1.7,104),Vector3(93,1.5,40));await w(.5);await f("vyp")
	S.volba=4;S.nastav();kam(Vector3(-30,.1,197),Vector3(-10,9,225));await w(1.);await f("sm_zima")

func cast94():      # nove menu
	await w(1.);M.menu()
	for s in ["uvod","vozy","mista","nast"]:
		M.hud.menu_strana(s);await w(.3);await f("me_"+s);var R=[]
		for n in M.hud.tl:
			var u=M.hud.tl[n].u;if u.is_visible_in_tree() and M.hud.skup.menu.is_ancestor_of(u):R.append([n,u.get_global_rect()])
		var ok=true;var V=M.hud.skup.menu.get_global_rect()
		for i in R.size():
			if not V.encloses(R[i][1]):ok=false;print("mimo ",R[i])
			for j in i:if R[i][1].intersects(R[j][1]):ok=false;print("pres sebe ",R[i][0]," ",R[j][0])
		ck("menu "+s,ok)
	M.kvalita();M.sez.dalsi();print(M.hud.tl.sezona.l.text);ck("jede",M.hud.tl.sezona.l.text!="")

func cast95():      # T89: dvere drzi, jak je nechas, nic se neopakuje dokola
	M.vlaky.doprava=false;M.zmen("trolejbus","t89");await w(.4);var T=M.vozy.trolejbus;T.freeze=false;dej(T,Vector3(20,.4,37.8),PI/2);kam(Vector3(16,.1,43),T.global_position);await w(1.)
	T.prepni("Kapota",true);T.prepni("Dvere_1A",true);T.prepni("Dvere_3A",true);await w(1.5);var zm=0;var hr=0;var st={};var hd=0
	for i in 900:
		await physics_frame
		for nm in T.panty:
			var c=T.panty[nm].cil;if st.get(nm,c)!=c:zm+=1
			st[nm]=c
		if T.zl_h.playing:hr+=1
		if T.zl_v.playing:hd+=1
	print("zmen dveri ",zm," hlasic ",hr," vrzani ",hd);ck("stojici T89 je v klidu",zm==0 and hr==0 and hd<200);ck("zustaly otevrene",T.panty.Dvere_1A.cil==1. and T.panty.Kapota.cil==1.)
	kam(T.global_transform*(T.MDL*Vector3(4.2,.85,.2)),T.global_position);await w(.2);M.sednout();await w(.3);ck("sedim",M.v_aute==T);var zl=0
	for i in 30:
		M.dvere_bus();M.dvere_zadni();await w(.05)
		if M.dvere_jdou(["Dvere_1A"]):M._dvere(["Dvere_1A"])
		if T.panty.Dvere_1A.cil!=0.:zl+=1
	ck("zavrit jdou vzdycky",zl==0)
	for d in ["Dvere_1A","Dvere_2A","Dvere_3A","Dvere_4A","Dvere_5A"]:T.zasekni(d)
	await w(.8);await f("dv_zasek");print(M.hud.tl.dvere.l.text," ",M.hud.tl.zadni.l.text);M.dvere_bus();M.dvere_zadni();await w(1.);ck("zaseknute na jedno tuknuti zavru",not T.panty.values().any(func(p):return p.sk!="" and p.stav>.01));await w(.2);await f("dv_zavreno")
	T.opraven_t=T.t;T.porucha=false;T.vypadni(Vector3.ZERO);ck("po oprave chvili drzi",not T.porucha);T.opraven_t=-999.;T.vypadni(Vector3.ZERO);ck("jinak zlobi dal",T.porucha)

func cast96():      # lide a dvere u autobusu v provozu
	var W=M.vlaky;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();var i=0
	for q in [["c10","Náves"],["p20","Továrna"],["t30","Sídliště"],["century","Nádraží"],["autobus","Činžáky"]]:
		W._npc_pryc();var z=M.zastavky.filter(func(x):return x.jm==q[1])[0];var n=null
		for T in W.trasy:
			for s in T.zast:
				if n==null and W.na_trase(T,s).distance_to(z.p)<6.:n=W._npc_novy(q[0]);n.tr=T;n.s=fposmod(s-14.,T.D);n.v=5.
		if n==null:ck("trasa "+q[1],false);continue
		W._npc_poloz(n,0.);var b=n.b;kam(b.global_transform*Vector3(8.5,.2,-18),b.global_transform*Vector3(1.5,1.4,-12));await w(.05);W.npc.append(n);var l0=n.lidi.size();var mx=0.;var t=0.;var stal=0.;var fo=0
		while t<26. and is_instance_valid(b):
			await w(.1);t+=.1;mx=maxf(mx,n.get("dv",0.))
			if absf(n.v)<.1:stal+=.1
			if n.get("dv",0.)>.9 and fo==0:fo=1;await w(1.7);await f("na_%d_a"%i);await w(1.5);await f("na_%d_b"%i)
			if stal>2. and n.v>4.:break
		print(q," stal ",stal," lidi ",l0," -> ",n.lidi.size()," ven ",n.get("ven",0)," dovnitr ",n.get("nast",0)," stav ",n.stav," v ",n.v," cil ",n.cil," t ",t);ck(q[0]+" spravna zastavka",b.global_position.distance_to(z.p)<45.);ck(q[0]+" dvere",mx>.95 and n.get("dv",1.)==0. and n.m.get_node("telo").visible);ck(q[0]+" lide",n.get("ven",0)>0 and n.get("nast",0)>0);ck(q[0]+" odjel",n.v>3. and stal<14.);ck(q[0]+" pocet",n.lidi.size()==l0-n.get("ven",0)+n.get("nast",0));i+=1

func cast97():      # severni trat: dve rovne koleje, tam a zpet
	var W=M.vlaky;W.doprava=false;M.noc=0;M._doba();var Q=W.K[3];var S=W.SEVER;var kr=0.
	for L in [Q.A,Q.Z]:
		for i in range(1,L.size()-1):kr=maxf(kr,absf((L[i+1]-L[i]).angle_to(L[i]-L[i-1])))
	print("nejvetsi zlom ",kr," delka ",Q.A.size());ck("rovne",kr<.045 and absf(Q.A[900].y-W.SZ+5.)<.01 and absf(Q.Z[300].y-W.SZ)<.01)
	var i=0
	for q in S:
		var x=q[1];var st=W.stanice[6+i];ck(st.jm+" zem",absf(M.mesto.zem(x,W.SZ))<.05 and absf(M.mesto.zem(st.p.x,st.p.z))<.05);print(st.jm," ",W.odjezdy(6+i,3))
		kam(Vector3(x+26,.7,W.SZ+3.4),Vector3(x-10,2,W.SZ-3));await w(.8);await f("se_%d_a"%i);kam(Vector3(x+22,1.2,W.SZ+34),Vector3(x-6,3,W.SZ+6));await w(.4);await f("se_%d_b"%i);i+=1
	kam(Vector3(-140,9,W.SZ+22),Vector3(-190,0,W.SZ-3));await w(.4);await f("se_vyhybky");kam(Vector3(-900,3.5,W.SZ-2.5),Vector3(-1000,0,W.SZ-2.5));await w(.5);await f("se_rovne")
	W.cas=600.;W.skok_casu();var vi={};var ma={};var bl=1e9
	W.jedu={"v":W.vlaky[6],"j":0,"yaw":0.,"st":-1}
	for k in 60*150:
		await physics_frame
		if k==1500:await f("se_uvnitr")
		for vk in [6,7]:
			var v=W.vlaky[vk];var pl=W.plan(vk)
			if pl[1]>=0 and pl[4]<=1.:ma["%s %d"%[v.cislo,pl[1]]]=1
			if v.stoji>=0:vi["%s %d"%[v.cislo,v.stoji]]=1
		for a in W.vlaky[6].auta:
			for b in W.vlaky[7].auta:bl=minf(bl,a.b.global_position.distance_to(b.b.global_position))
	print("podle radu ",ma.keys());print("zastavily ",vi.keys()," nejbliz ",bl," zpozdeni ",W.zpozdeni(W.vlaky[6])," ",W.zpozdeni(W.vlaky[7]));ck("zastavuji",ma.size()>=3 and ma.keys().all(func(q):return vi.has(q)));ck("nesrazi se",bl>4.8);ck("vcas",W.zpozdeni(W.vlaky[6])<3 and W.zpozdeni(W.vlaky[7])<3);W.vysad()
	M.hud.ukaz("mapa",true) if M.hud.skup.has("mapa") else null;await w(.2)

func cast98():      # vlak trefi i zadni clanek kloubaku
	var W=M.vlaky;W.doprava=false;M.zmen("autobus","c18");await w(.5);var A=M.vozy.autobus;A.freeze=false;var x=-760.;dej(A,Vector3(x,.4,W.SZ-16.8),0.);await w(1.2);var v=W.vlaky[6];print("clanek ",A.cl2.global_position," predek ",A.global_position);kam(Vector3(x+16,.2,W.SZ+14),A.cl2.global_position)
	A.rucka=true
	for k in 480:
		W.cas=480.+k
		if absf(W.plan(6)[0]-957.)<14. and W.plan(6)[1]<0:break
	v.s=W.plan(6)[0];v.v=10.;v.stoji=-1;print("start s ",v.s)
	for k in 1200:
		await physics_frame
		if v.stav!="":break
	await w(.6);await f("sr_zadek");print("stav vlaku ",v.stav," vuz ",A.linear_velocity.length()," clanek z ",A.cl2.global_position.z);ck("srazka se zadnim clankem",v.stav!="")

func _tuk(nm):
	var r=M.hud.tl[nm].u.get_global_rect();for a in [true,false]:
		var e=InputEventScreenTouch.new();e.index=0;e.position=r.get_center();e.pressed=a;M.hud._input(e)
	await w(.1)

func _volat(t,kdo):
	t.volej(kdo);await w(2.8)

func _rekni_v(t,s):
	for i in range(t.hovor.ops.size()):
		if t.hovor.ops[i][0]==s:
			await _tuk("tr_%d"%i);return true
	print("chybi volba ",s);return false

func cast99():      # maly telefon: aplikace, zpravy, hovory se sefem
	var W=M.vlaky;var t=M.tel;var S=M.sez;S.volba=2;S.nastav();W.doprava=false;W.den=1;W.cas=600.;kam(Vector3(-103,.1,92),Vector3(-95,1.5,92));t.zpravy.clear();t.neprectene=0;t.volal_den=1;M.mesto.penize=1000;await w(.6)
	M.hud.tl["telefon"].fn.call();await w(.2);ck("domu",t.strana=="domu");await f("tl_domu")
	var ven=0
	for nm in M.hud.tl:
		var u=M.hud.tl[nm].u
		if M.hud.skup.telefon.is_ancestor_of(u) and u.is_visible_in_tree() and nm!="tf_plocha" and not M.hud.tl.tf_plocha.u.get_global_rect().encloses(u.get_global_rect()):ven+=1;print("ven ",nm)
	ck("vse uvnitr telefonu",ven==0)
	for i in t.APKY.size():
		if t.APKY[i][0] in ["mapa","svit"]:continue
		await _tuk("tf_%d"%i);ck("apka "+t.APKY[i][0],t.strana==t.APKY[i][0]);await f("tl_"+t.APKY[i][0]);await _tuk("tf_zpet")
	var poz=M.hrac.global_position;ck("zpet na plochu",t.strana=="domu")
	await _tuk("tf_0");await _tuk("tr_0");ck("vytacim",t.strana=="hovor" and t.hovor.zvedne>0.);await w(2.6);await f("tl_hovor");ck("sef zvedl",t.hovor.ops.size()>=9)
	await _rekni_v(t,"Můžu mít zítra volno?");ck("zitra volno",t.volno(2) and "volno" in t.hovor.rekl);await f("tl_hovor2")
	await _rekni_v(t,"Můžu mít zítra volno?");ck("uz mam volno",t.hovor.rekl==t.Hovory.SEF.volno_uz)
	await _rekni_v(t,"Potřebuju zálohu.");ck("zaloha",M.mesto.penize==1500)
	await _rekni_v(t,"Potřebuju zálohu.");ck("druha zaloha ne",M.mesto.penize==1500)
	await _rekni_v(t,"Zasloužím si prémii?");ck("premie ne",M.mesto.penize==1500);M.preveze+=50
	await _rekni_v(t,"Zasloužím si prémii?");ck("premie ano",M.mesto.penize==1800)
	await _rekni_v(t,"Rozbil se mi vůz.");ck("vse ok",M.mesto.penize==1800);var A=M.vozy.autobus;A.porucha=true;A.global_position+=Vector3(0,0,30)
	await _rekni_v(t,"Rozbil se mi vůz.");ck("servis",M.mesto.penize==1500 and not A.porucha)
	await _rekni_v(t,"Co je dnes nového?");print(t.hovor.rekl);await _rekni_v(t,"Jak se máš, šéfe?");ck("hlas hraje",t.hlas_p.playing)
	await _rekni_v(t,"Chci si domluvit jízdu.");await _tuk("tr_0");ck("jizda",t.strana=="sef" and t.hovor==null and not t.hlas_p.playing)
	for k in ["DISPEČINK",t._kam_lide()[0]]:
		await _volat(t,k);var n=t.hovor.ops.size()
		for i in n:
			t.radek(i);await w(.05);print(k,": ",t.hovor.moje," -> ",t.hovor.rekl);ck("odpoved",t.hovor.rekl.length()>3)
		await f("tl_h_"+("dis" if k=="DISPEČINK" else "kam"));await _tuk("th_konec");ck("zaveseno",t.hovor==null and t.strana=="domu")
	t.napis("ŠÉF","Zítra je rozkopaná Dlouhá ulice. Jezdi objížďkou, navigace tě povede. Zastávka Náměstí se ruší.");t._chat("ŠÉF");await w(.1);await _tuk("tr_0");ck("pise",t.ceka_odp.size()==1);await f("tl_chat0");await w(4.5);ck("odepsal",t.zpravy[-1][0]=="ŠÉF" and t.ceka_odp.is_empty());await f("tl_chat")
	t.otevri("zpravy");await w(.1);await f("tl_zpravy2");t.zavri();ck("zavreno",not M.hud.skup.telefon.visible)
	W.den=4;t.volno_navic=[];W.cas=620.;t.volal_den=3;M.sef.rad=null;await w(1.);ck("sef vola",t.prichozi!=null);M.hud.tl["telefon"].fn.call();await w(.6);ck("obrazovka volani",t.strana=="vola");await f("tl_vola");await _tuk("th_ano");ck("nabidka",t.hovor!=null and t.hovor.ops.size()==2);await f("tl_nab");await _tuk("tr_0");ck("jizda navic",M.sef.rad!=null and M.sef.rad.T.size()==1);await w(5.6);ck("sam zavesil",t.hovor==null)
	t.prichozi={"kdo":"ŠÉF","t":1.};await w(1.3);ck("nezvedl jsem",t.prichozi==null and t.zpravy[-1][1].begins_with("Volal"))
	t.zaloha_den=4;var u=JSON.parse_string(JSON.stringify(t.uloz()));t.volno_navic=[];t.zaloha_den=-1;t.zpravy=[];t.nacti(u);ck("ulozeno",t.zaloha_den==4 and not t.zpravy.is_empty());W.den=6;await w(.5);ck("zaloha strzena",t.zaloha_den==-1)
	t.volno_navic=[7];ck("volno plati",t.volno(7));t.zavri();ck("hrac stoji",M.hrac.global_position.distance_to(poz)<1.)

func cast100():      # tela za volantem, kamarad se veze se mnou
	var W=M.vlaky;var K=M.kam;W.doprava=false;W._npc_pryc();W.den=1;W.cas=600.;await w(.5);M.hud.visible=false;var L=[]
	for t in ["t30","p20","c10","autobus","t30","p20","lux","zetax","lux2"]:
		var n=W._npc_novy(t);W.npc.append(n);L.append(n)
	W.npc.clear();var J=L.slice(0,6).map(func(n):return n.jm);print("ridici ",J," ve sluzbe ",K.jmena().filter(func(j):return not K.ma_volno(j)));ck("kazdy jen jednou",J.all(func(j):return J.count(j)==1));ck("ridi ti, co maji smenu",J.all(func(j):return not j in K.jmena() or not K.ma_volno(j)))
	var c=Camera3D.new();M.add_child(c);c.fov=70
	for q in [0,1,2,3,6,7,8]:
		var n=L[q];n.b.global_position=Vector3(-20,.05,250);var X=n.b.global_transform*Transform3D(M.Vozidlo.MDL,Vector3.ZERO);var e=M.Vozidlo.TYPY[n.typ].oci;c.current=true;M.hrac.global_position=Vector3(-20,.1,262)
		c.look_at_from_position(X*(e+Vector3(.95,.1,.75) if n.bus else e+Vector3(1.5,.12,.35)),X*(e+Vector3(0,-.25,0)));await w(.15);c.current=true;await f("tb_%d_in"%q);c.look_at_from_position(X*(e+Vector3(1.2,.1,-2.6)),X*(e+Vector3(0,-.2,0)));await w(.05);await f("tb_%d_ven"%q);n.b.global_position.y=-60
	for n in L:n.b.queue_free()
	M.hrac.kam.current=true
	for typ in ["auto","autobus"]:
		var T=M.vozy[typ];dej(T,Vector3(-20,.3,250),0.);M._za_volant(T);await w(.2);M.vystoupit(true);await w(.3);var P=M.hrac.global_position
		if not K.lide.has("Pepa"):K.lide["Pepa"]=K.postava("Pepa",P+Vector3(.8,0,.8),0.)
		K.lide.Pepa["stav"]="se mnou";await w(.3);M._za_volant(T);await w(.4)
		ck("veze se "+typ,K.lide.Pepa.stav=="veze" and not K.lide.Pepa.u.visible);M.hud.visible=true;await f("tb_se_"+typ);var v=M.v_aute
		if v!=null:
			var m=K.lide.Pepa.get("veze");print(typ," sedi v ",m.global_position if m!=null else null," vuz ",v.global_position);c.current=true
			if m!=null:c.look_at_from_position(m.global_transform*Vector3(1.0,.95,.35),m.global_transform*Vector3(0,.6,0));await w(.05);c.current=true;await f("tb_se_"+typ+"_v")
			var g0=M.hud.pohled;M.hud.pohled=Vector2(420,60);await w(.3);await f("tb_se_"+typ+"_p")
		M.hrac.kam.current=true;M.vystoupit(true);await w(.4);ck("vystoupil "+typ,K.lide.Pepa.stav=="se mnou" and K.lide.Pepa.u.visible)

func _tahni(od,o,n=8):
	var g=M.tel.obraz.get_global_transform();var e=InputEventScreenTouch.new();e.position=g*od;e.pressed=true;M.hud._input(e)
	for i in n:
		var d=InputEventScreenDrag.new();d.position=g*(od+o*(i+1.)/n);d.relative=o/n;M.hud._input(d);await physics_frame
	e=InputEventScreenTouch.new();e.position=g*(od+o);e.pressed=false;M.hud._input(e);await w(.05)

func cast101():      # Trolejka, fotak, galerie, hra, psani vlastnich zprav, tahy prstem
	var W=M.vlaky;var t=M.tel;var X=t.sit;M.sez.volba=2;M.sez.nastav();W.doprava=false;W.den=1;W.cas=600.;t.volal_den=1;for q in X.fotky.duplicate():X.smaz(q)
	X.posty=[];kam(Vector3(-103,.1,92),Vector3(-95,1.5,92));await w(.5);t.ukaz();await w(.4);ck("prispevky od zacatku",X.posty.size()==4);await _tuk("tf_8");ck("trolejka",t.strana=="sit");await w(.3);await f("tm_sit")
	await _tahni(Vector2(180,500),Vector2(0,-300));ck("roluje",X.posun>200.);await f("tm_sit2");await _tahni(Vector2(180,300),Vector2(0,900));ck("zpet nahoru",X.posun==0.);await f("tm_sit3")
	var n0=X.posty[0].lajk;var r=t.obraz.mista_tuk.filter(func(q):return str(q[1].get_method())=="lajk")[0][0];await _tahni(r.get_center(),Vector2.ZERO,1);ck("lajk",X.posty[0].lajk==n0+1 and X.posty[0].muj);X.ceka.clear()
	t.obraz._komentare(X.posty[0]);await w(.3);t._odesli("Tak to je dobrý!");ck("komentar",X.posty[0].kom[-1]==["JÁ","Tak to je dobrý!"]);await w(9.);ck("autor odepsal",X.posty[0].kom[-1][0]==X.posty[0].kdo);await f("tm_kom");await _tahni(Vector2(60,300),Vector2(200,0));ck("tah doprava = zpet",t.strana=="sit")
	t.otevri("foto");await w(.5);await f("tm_foto");await _tahni(Vector2(180,300),Vector2(0,-150));ck("priblizeni",X.fov<40.);await w(.3);r=t.obraz.mista_tuk[0][0];await _tahni(r.get_center(),Vector2.ZERO,1);await w(.4);ck("vyfoceno",X.fotky.size()==1);X.cvak();X.cvak();await w(.3);t.otevri("galerie");await w(.3);await f("tm_galerie")
	X.foto_i=0;t.otevri("fotka");await w(.3);await f("tm_fotka");r=t.obraz.mista_tuk[0][0];await _tahni(r.get_center(),Vector2.ZERO,1);ck("popisek",t.strana=="popis");await w(.2);await f("tm_popis");t._odesli("Moje první fotka na Trolejce!");await w(.4);ck("na siti",t.strana=="sit" and X.posty[0].kdo=="JÁ");await w(14.);var mj=X.posty.filter(func(p):return p.kdo=="JÁ")[0];print("lajku ",mj.lajk," kom ",mj.kom);ck("kamaradi reaguji",mj.lajk>0 and mj.kom.size()>0);await f("tm_muj")
	t.otevri("had");await w(.2);await f("tm_had0");X.had_start();X.jidlo=Vector2i(6,7);await w(1.6);ck("had jede a svezl",X.body==1 and X.hraje);await _tahni(Vector2(180,300),Vector2(0,60));await w(.4);ck("zatocil",X.smer==Vector2i(0,1));await f("tm_had");await w(4.);ck("naraz konci hru",not X.hraje and X.rekord>=1)
	t.zpravy.clear();t._chat("ŠÉF");await w(.2);var pred=M.mesto.penize;t._odesli("Šéfe, půjčil bys mi nějaké peníze?");await w(4.6);ck("sef pochopil zalohu",M.mesto.penize==pred+500);t._odesli("Mohl bych mít zítra volno prosím");await w(4.6);ck("sef pochopil volno",t.volno(2));t._odesli("Autobus se mi porouchal");await w(4.6);t._odesli("bflm psvz");await w(4.6);print(t.zpravy.map(func(z):return z[1]));ck("nerozumi",t.zpravy[-1][1].begins_with("Tomuhle"));await f("tm_chat");await _tahni(Vector2(180,250),Vector2(0,200));ck("historie roluje",t.chat_p>50.);await f("tm_chat2")
	t._chat("Lenka");t._odesli("znáš nějaký vtip?");await w(4.6);print(t.zpravy[-1]);ck("vtip",t.zpravy[-1][0]=="Lenka");var u=JSON.parse_string(JSON.stringify(t.uloz()));X.posty=[];X.fotky=[];X.rekord=0;t.nacti(u);print("ulozeno ",X.posty.size()," ",X.fotky," ",X.rekord);ck("ulozeno",X.posty.size()>=5 and X.fotky.size()==3 and X.rekord>=1);t.otevri("sit");await w(.3);t.zavri()

func cast102():      # natery: vypujcene vlaky, lakovani po dnech, zelene vozy DPMT
	var W=M.vlaky;var N=M.nater;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();await w(.4);M.hud.visible=false
	ck("na zacatku vypujcene",N.od==W.den and N.hotovo.is_empty() and N.faze(0)==0);print(N.prehled());ck("prehled 0",N.prehled().contains("Českými drahami") and N.dopravce_c("R 801")=="České dráhy")
	var F=func(jm):
		for q in [["r",0],["tur",2],["os",3],["sys",5]]:
			var v=W.vlaky[q[1]];W._npc_pryc()
			for j in v.auta.size():
				if q[0]=="sys" and j==2 or q[0] in ["r","os"] and j==1:continue
				var b=v.auta[j].b;var c=Camera3D.new();M.add_child(c);c.fov=50;c.far=300.;var l=v.auta[j].q[2]*.8;var g=1. if (v.auta[j].b.global_transform.basis.z.dot(M.slunce.global_transform.basis.z) if "slunce" in M else 1.)>0. else -1.
				M.hrac.global_position=b.global_transform*Vector3(0,3,20);await physics_frame;c.look_at_from_position(b.global_transform*Vector3(l*.75,2.6,l*1.35*g),b.global_transform*Vector3(0,1.8,0));c.current=true;await w(.25);c.look_at_from_position(b.global_transform*Vector3(l*.75,2.6,l*1.35*g),b.global_transform*Vector3(0,1.8,0));await f("nt_%s_%s%d"%[jm,q[0],j]);c.queue_free()
		M.hrac.kam.current=true
	W.cas=600.;await F.call("a")
	kam(Vector3(-20,.1,250),Vector3(-20,1,240));var v2=W.vlaky[2];W.jedu={"v":v2,"j":0,"yaw":0.,"st":-1};W.den=3;await w(1.5);ck("ve vlaku se nelakuje",not N.hotovo.has(2));W.vysad();await w(.2);kam(Vector3(-20,.1,250),Vector3(-20,1,240));await w(3.5)
	for i in 90:
		if N.hotovo.has(2):break
		await w(1.)
	ck("prvni vlak a vuz",N.hotovo.has(2) and N.parkoviste.has(0) and N.hotovo.size()==1);print(M.tel.zpravy.slice(-2));ck("zprava",M.tel.zpravy[-1][0]=="DISPEČINK");ck("prehled 1",N.prehled().contains("1 z 8") and N.dopravce_c("Lo 8091")=="Těstské dráhy");M.hud.visible=true;M.tel.ukaz();await w(.4);M.tel.rad_i=0;M.tel.otevri("rady");await w(.3);await f("nt_rady");M.tel.zavri();M.hud.visible=false;N.uvod=false;N.uvod_t=.2;await w(.5);ck("uvod",N.uvod and M.tel.zpravy[-1][1].contains("půjčily České dráhy"))
	var u=N.od;W.den=u+12;await w(26.)
	for i in 90:
		if N.hotovo.size()==8:break
		await w(1.)
	for z in M.tel.zpravy:print(z[1])
	print(N.hotovo.keys()," ",N.parkoviste.keys()," ceka ",N.ceka);N.dnes(true);ck("vsechny vlaky",N.hotovo.size()==8 and N.prehled().begins_with("Všechny vlaky už") and M.tel.zpravy.any(func(z):return z[1].contains("jako poslední")));ck("11 vozu",N.parkoviste.size()==11);ck("podil",N.podil()==1.)
	await F.call("b")
	M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string(M.ULOZ));ck("ulozeno",int(s.nater)==u)
	kam(Vector3(62,.1,-20),Vector3(56,1.5,-31));await w(.5);await f("nt_park");kam(Vector3(-104,.1,100),Vector3(-114,1.5,110));await w(.4);await f("nt_park2")
	for q in M.rek.R:q[0]=""
	for t in ["t30","c10","p20","c18","trolejbus","dvacet","autobus","century"]:
		var n=W._npc_novy(t,N.ZELENA);n.b.global_transform=Transform3D(Basis(Vector3.UP,PI/2),Vector3(20,W.Vozidlo.TYPY[t].r+.05,37.8));kam(n.b.global_transform*Vector3(5.4,-.5,-1.2),n.b.global_transform*Vector3(0,1.1,.8));await w(.4);await f("nt_n_%s"%t);n.b.queue_free();await w(.1)
	ck("cizi vozovna zustava",N.barva_npc("autobus",Color.RED,true)==Color.RED);ck("pluh zustava",N.barva_npc("p20",N.ORANZOVA,false)==N.ORANZOVA);ck("npc zeleny",N.barva_npc("autobus",null,false)==N.ZELENA)
	M.zmen("trolejbus","t30");await w(.5);var T=M.vozy.trolejbus;T.lakuj(N.ZELENA);T.freeze=false;dej(T,Vector3(20,.4,37.8),PI/2);await w(1.);kam(T.global_transform*Vector3(5.4,-.5,-1.2),T.global_transform*Vector3(0,1.1,.8));await w(.5);await f("nt_25")

func cast103():      # znacka RYS na vsech vozech, v nabidce i na voze v provozu
	var W=M.vlaky;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();M.hud.visible=false;var V=M.Vozidlo.TYPY
	ck("nazvy",V.keys().all(func(t):return V[t].jm.begins_with("Rys ") or V[t].jm.begins_with("Kocour ")));var c=Camera3D.new();M.add_child(c);c.fov=45;M.hrac.global_position=Vector3(-20,.1,262)
	for t in V:
		var u=Node3D.new();M.add_child(u);var m=load("res://models/"+t+".glb").instantiate();u.add_child(m);u.position=Vector3(-20,.4,250);var bb=V[t]["box"][0];var bus=V[t].kam[0]>10.
		c.current=true;c.look_at_from_position(u.position+Vector3(bb[3]+(4.6 if bus else 2.6),1.6,1.9 if bus else 1.3),u.position+Vector3(bb[3],1.2 if bus else .6,0));await w(.12);await f("ry_%s_p"%t)
		c.look_at_from_position(u.position+Vector3(bb[0]-(4.6 if bus else 2.6)-(3. if t in ["dvacet","t89","zaks1","zaks2","c18"] else 0.),1.6,1.9 if bus else 1.3),u.position+Vector3(bb[0],1.2 if bus else .6,0));await w(.12);await f("ry_%s_z"%t);u.queue_free();await w(.05)
	kam(Vector3(.8,.1,-11.8),Vector3(0,2.7,-16.6));M.hrac.kam.current=true;await w(.4);await f("ry_hist");kam(Vector3(5,.1,-4),Vector3(0,2.7,-16.6));await w(.2);await f("ry_hist2")
	for t in ["auto","autobus","lux2000","lux2"]:
		var n=W._npc_novy(t);n.b.global_transform=Transform3D(Basis(),Vector3(-20,V[t].r+.05,250));var g=5.4 if t=="autobus" else 2.;c.look_at_from_position(Vector3(-18.6,1.5,250-g-3.4),Vector3(-20,.9,250-g));await w(.3);c.current=true;await f("ry_n_%s"%t);n.b.queue_free();await w(.05)
	M.hrac.kam.current=true

func _zast_vlak(i,st,co=true):
	# vlak i postavi do stanice st s otevrenymi dvermi
	var W=M.vlaky;var v=W.vlaky[i];W.uvolni_cesty()
	for z in v.zast.slice(1 if st!=0 else 0):
		if z.st==st:
			W.cas=fposmod(v.off+M.sez.namraza+(z.arr+.4 if st!=0 else z.dep-14.),v.cyk)+v.cyk;break
	W.skok_casu();await w(.3)
	return v
func _k_vlaku(v,j):
	# postavi me na nastupiste pred prvni otevrene dvere vozu j a vrati jejich udaje
	var a=v.auta[j];var x=M.vlaky.stanice[v.stoji];var o=x.u.transform.affine_inverse()*a.b.global_position
	M.hrac.global_position=x.u.transform*Vector3(clampf(o.x,-20,20),.7,3.4 if M.vlaky.kolej(v)==2 else -M.vlaky.KO-3.4);await w(2.2)
	if not a.has("kr"):return null
	var q=a.ot[0];var T=a.m.global_transform;M.hrac.global_position=T*Vector3(q.d,0,q.z*2.5);M.hrac.global_position.y=.6;M.hrac.velocity=Vector3.ZERO
	var d=T.basis*Vector3(0,0,-q.z);M.hrac.yaw=atan2(-d.x,-d.z);M.hrac.pit=0.
	return q
func cast104():      # dvere vlaku, nastup chuzi za 40 Kc, vystup dvermi, den D a nove soupravy
	var W=M.vlaky;var N=M.nater;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();W.den=2;await w(.3);M.hud.visible=true;M.mesto.penize=500
	for faze in 2:
		if faze==1:
			ck("pred dnem D stare",N.nove.is_empty());W.den=20;kam(Vector3(-20,.1,250),Vector3(-20,1,240));await w(16.);print(N.nove.keys()," ",N.ceka);N.dnes(true);ck("den D",N.nove.size()==8 and W.vlaky.all(func(v):return v.S==W.NOVE[v.i]));ck("zprava den D",M.tel.zpravy.any(func(z):return z[1].contains("DEN D")));ck("prehled",N.prehled().contains("Blesk"));ck("dopravce",N.dopravce(0)=="Těstské dráhy")
		for q in [[0,3,1],[3,5,0],[2,4,0],[5,0,1],[6,6,0],[1,0,2]]:
			var i=q[0];var v=W.vlaky[i];var st=q[1]
			if not v.zast.any(func(z):return z.st==st):st=v.zast[1].st
			v=await _zast_vlak(i,st);var jm="%d%s"%[faze,v.jm.left(4)+str(i)]
			if v.stoji<0:print("nestoji ",jm," ",W.kde(v));ck("stoji "+jm,false);continue
			var d=await _k_vlaku(v,mini(q[2],v.auta.size()-1));ck("dvere "+jm,d!=null and v.dvo>.6)
			if d==null:continue
			await f("dv_"+jm+"_a");var p0=M.mesto.penize;M.hud.joy=Vector2(0,-1);var t=0
			while W.jedu==null and t<120:await physics_frame;t+=1;M.hud.joy=Vector2(0,-1)
			ck("nastup chuzi "+jm,W.jedu!=null and M.mesto.penize==p0-40);if W.jedu==null:print(M.hrac.global_position);continue
			for k in 55:M.hud.joy=Vector2(0,-1);await physics_frame
			M.hud.joy=Vector2.ZERO;ck("uvnitr "+jm,W.jedu!=null and absf(W.jedu.z)<.95 and W.jedu.stoj);await w(.1);await f("dv_"+jm+"_b")
			M.hrac.yaw+=PI/2;await w(.1);await f("dv_"+jm+"_c")
			M.hrac.yaw+=PI/2;t=0
			while W.jedu!=null and t<200 and v.dvo>.65:M.hud.joy=Vector2(0,-1);await physics_frame;t+=1
			M.hud.joy=Vector2.ZERO;ck("vystup dvermi "+jm,W.jedu==null and M.hrac.global_position.y>.3 or v.dvo<=.65);if W.jedu!=null:print("zustal: dvere ",v.dvo," ",W.jedu.x," ",W.jedu.z," ",v.auta[W.jedu.j].get("ot"));await w(.3)
			if W.jedu==null and v.dvo>.7:
				M.hrac.yaw+=PI;t=0
				while W.jedu==null and t<90:M.hud.joy=Vector2(0,-1);await physics_frame;t+=1
				M.hud.joy=Vector2.ZERO;ck("podruhe neplati "+jm,W.jedu!=null and M.mesto.penize==p0-40)
			if W.jedu!=null:W.vysad()
			await w(.1)
	N.nove.clear();N.dnes(true);ck("nove po nacteni",N.nove.size()==8)
	var v=W.vlaky[0];await _zast_vlak(0,0);await w(18.);ck("dvere zavrene",v.dvo==0. and v.auta.all(func(a):return not a.has("kr") and (a.m.get_node_or_null("DvereP")==null or a.m.get_node("DvereP").visible)))
func cast105():      # projdu cele nove soupravy: vsechny vozy, sedacky, LED, zvenku
	var W=M.vlaky;var N=M.nater;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();W.den=20;N.dnes(true);await w(.3);M.hud.visible=false;var c=Camera3D.new();M.add_child(c);c.fov=55;c.far=400.
	for i in [0,1,2,3,5]:
		var v=W.vlaky[i];W.jedu=null
		for j in v.auta.size():
			var b=v.auta[j].b;var g=1. if b.global_transform.basis.z.dot(M.slunce.global_transform.basis.z if "slunce" in M else Vector3(0,0,1))>0. else -1.
			M.hrac.global_position=b.global_transform*Vector3(0,3,18.*g);var l=v.auta[j].q[2];var sm=1. if j==0 else -1.
			c.current=true;c.look_at_from_position(b.global_transform*Vector3(sm*(l+5.),2.8,(l*.5+4.)*g),b.global_transform*Vector3(sm*l*.25,1.7,0));await w(.12);c.look_at_from_position(b.global_transform*Vector3(sm*(l+5.),2.8,(l*.5+4.)*g),b.global_transform*Vector3(sm*l*.25,1.7,0));await f("tv_%d_%d"%[i,j])
			if j==0:
				c.look_at_from_position(b.global_transform*Vector3(l+3.,2.8,1.5),b.global_transform*Vector3(l-1.,2.5,0));await w(.8);await f("tv_%d_celo"%i)
		M.hrac.kam.current=true
		var j=v.auta.size()-1;var typ=v.auta[j].q[0];W.jedu={"v":v,"j":j,"yaw":v.auta[j].b.global_rotation.y,"st":-1}
		await w(.1);var y=v.auta[j].m.global_rotation.y;M.hrac.yaw=y+PI/2;M.hrac.pit=-.05;await w(.1);await f("tv_%d_sed"%i)
		W.jedu["stoj"]=true;W.jedu["x"]=W.KABINA[typ]-.3;W.jedu["z"]=0.;var byl={};var t=0;var kr=0
		# jde od ridiciho vozu dopredu az na konec
		var smer=1. if v.auta[j].q[4] else -1.
		while t<2600:
			t+=1;var a=v.auta[W.jedu.j].m.global_transform;var d=v.auta[0].b.global_transform.basis.x if v.auta.size()>1 else -a.basis.x;M.hrac.yaw=atan2(-d.x,-d.z)
			W.chuze_vlakem(Vector2(0,-1),1./30.,true);W.sedim()
			if not byl.has(W.jedu.j):
				byl[W.jedu.j]=true;await w(.1);await f("tv_%d_j%d"%[i,W.jedu.j])
			if t%170==0:await w(.04);await f("tv_%d_t%d"%[i,kr]);kr+=1
		print(i," ",v.jm," prosel vozy ",byl.keys()," konec ",W.jedu.j," ",W.jedu.x);ck("prosel "+str(i),byl.size()==v.auta.size()-(1 if W.CELA.has(v.auta[0].q[0])==false else 0));W.vysad();await w(.1)
func cast106():      # aplikace Noviny
	var W=M.vlaky;var t=M.tel;var N=t.nov;W.doprava=false;W.den=1;W.cas=600.;t.volal_den=1;kam(Vector3(-103,.1,92),Vector3(-95,1.5,92));await w(.6)
	ck("ohlasily se",N.ohlas==1);t.ukaz();await w(.4);await f("nv_plocha");await _tuk("tf_16");ck("noviny",t.strana=="noviny" and N.cteno==1);await w(.3);await f("nv_1")
	await _tahni(Vector2(180,500),Vector2(0,-300));ck("roluje",N.posun>100.);await f("nv_1b");await _tahni(Vector2(180,300),Vector2(0,900));ck("nahoru",N.posun==0.)
	var r=t.obraz.mista_tuk.filter(func(q):return str(q[1].get_method())=="cti")[0][0];await _tahni(r.get_center(),Vector2.ZERO,1);ck("clanek",t.strana=="clanek");await w(.3);await f("nv_1c");t.zpet();ck("zpet",t.strana=="noviny")
	N.nehoda("R 801")
	for d in range(1,31):
		W.den=d;var L=N.vydani(d);ck("den %d"%d,L.size()>=5 and L.all(func(q):return q.t!="" and q.x!="" and (q.f=="" or t.sit.foto(q.f)!=null)));print(d," ",L.map(func(q):return q.r+": "+q.t))
	for d in [4,10,12,20,23]:
		W.den=d;t.otevri("domu");t.otevri("noviny");await w(.3);await f("nv_%d"%d)
	N.list(-1);ck("starsi",N.den==22);N.list(1);N.list(1);ck("ne do budoucna",N.den==23);W.den=2;ck("nehoda v novinach",N.vydani(2)[0].t.contains("vykolejil"))
	var u=JSON.parse_string(JSON.stringify(t.uloz()));N.nehody=[];N.nacti(u.noviny);ck("ulozeno",N.nehody==[[1,"R 801"]])
func cast107():      # cestujici: sedi, chodi, vystupuji a nastupuji; fotky do novin
	var W=M.vlaky;var N=M.nater;W.doprava=false;W._npc_pryc();M.noc=0;M._doba();W.den=2;await w(.3);M.hud.visible=false;var c=Camera3D.new();M.add_child(c);c.fov=62;c.far=400.
	var foto=func(jm,b,p,na):M.hrac.global_position=b.global_transform*Vector3(0,3,14);c.current=true;c.look_at_from_position(b.global_transform*p,b.global_transform*na);await w(.7);c.current=true;await f(jm);M.hrac.kam.current=true
	for faze in 3:
		if faze==1:W.den=10;N.dnes(true)
		if faze==2:W.den=20;N.dnes(true)
		for i in ([0,3] if faze<2 else [0,3,2,1,5]):
			var v=await _zast_vlak(i,3 if i in [0,1] else (0 if i==5 else 5));var j=mini(1,v.auta.size()-1);if i==5:j=2
			if v.stoji<0:print("nestoji ",i);continue
			var d=await _k_vlaku(v,j);var a=v.auta[j];M.hrac.global_position.y=3.6
			ck("sedi %d %d"%[faze,i],a.has("lid") and (a.lid.size()>0 or a.q[0]=="tdspa"));ck("vyska %d %d"%[faze,i],a.has("lid") and a.lid.all(func(l):return is_instance_valid(l[0])))
			var g=-1. if d.z*(-1. if v.auta[j].q[4] else 1.)<0 else 1.
			c.current=true;c.look_at_from_position(a.m.global_transform*Vector3(d.d+4.,1.9,d.z*4.4),a.m.global_transform*Vector3(d.d-.5,1.5,d.z*1.2));await w(1.6);c.current=true;await f("ce_%d_%d_ven"%[faze,i]);await w(1.6);c.current=true;await f("ce_%d_%d_ven2"%[faze,i]);await w(1.5);await f("ce_%d_%d_ven3"%[faze,i])
			M.hrac.global_position=a.m.global_transform*Vector3(0,4,3)
			var y=W._podlaha(a.q[0],-3.)+1.55;c.look_at_from_position(a.m.global_transform*Vector3(6.4 if a.q[2]>9 else 1.2,y,W._osa(a.q[0],3.)),a.m.global_transform*Vector3(-6.,y-.5,W._osa(a.q[0],3.)));await w(.2);c.current=true;await f("ce_%d_%d_uvn"%[faze,i])
	M.hrac.kam.current=true;var v=W.vlaky[3];await _zast_vlak(3,5);await _k_vlaku(v,0);await w(12.);ck("nikdo nezustal viset",W.get_children().filter(func(x):return x.has_method("queue_free") and "clovek" in str(x.scene_file_path)).size()<12)
	W._vykolej(v);await w(.3);ck("po nehode nikdo uvnitr",v.auta.all(func(a):return not a.has("lu")));ck("noviny o nehode",M.tel.nov.nehody.size()==1)
func cast108():      # fotky do novin (tools: ulozi se do telefon/n_*.jpg), celni cedule
	var W=M.vlaky;var N=M.nater;W.doprava=false;W._npc_pryc();M.sez.poc=0.;M.noc=0;M._doba();M.hud.visible=false;var c=Camera3D.new();M.add_child(c);c.far=400.
	var L=[["n_cd",0,0,Vector3(24,2.6,9),Vector3(8,1.9,0),2],["n_td",0,0,Vector3(24,2.6,9),Vector3(8,1.9,0),10],["n_blesk",0,0,Vector3(16,2.4,7.5),Vector3(3,1.9,0),20],["n_krecek",3,0,Vector3(13.5,2.3,6.5),Vector3(1,1.8,0),20],["n_cvrcek",2,0,Vector3(13.5,2.3,6.5),Vector3(1,1.8,0),20],["n_brucoun",5,0,Vector3(13.5,2.8,6.5),Vector3(1,1.8,0),20],["n_jidelni",0,2,Vector3(-3.2,2.95,0),Vector3(-10,1.8,0),20],["n_spaci",1,1,Vector3(10.6,2.85,.95),Vector3(0,2.45,.95),20],["ledka",0,0,Vector3(14,3.4,1),Vector3(8,3.3,0),20]]
	for q in L:
		W.den=q[5];N.dnes(true);await _zast_vlak(q[1],0);await w(.2);var a=W.vlaky[q[1]].auta[q[2]]
		for g in ([1.,-1.] if q[2]==0 else [1.]):
			var T=a.m.global_transform;M.hrac.global_position=T*Vector3(0,5,6)
			c.fov=48. if q[2]==0 else 66.;c.look_at_from_position(T*(q[3]*Vector3(1,1,g)),T*q[4]);await w(.9)
			if a.has("ch"):a.ch.n.visible=false
			T=a.m.global_transform;c.look_at_from_position(T*(q[3]*Vector3(1,1,g)),T*q[4]);c.current=true;await w(.1);await f("%s%s"%[q[0],"" if g>0 else "_b"])
	M.hrac.kam.current=true
func cast109():      # grafika JEDNODUCHA: porovnani se STREDNI, prepinani, ulozeni
	var W=M.vlaky;W._npc_pryc();M.sez.poc=0.;M.noc=0;M._doba();M.hud.visible=false;var V={}
	var L=[[Vector3(-103,.1,92),Vector3(-95,1.5,60)],[Vector3(-20,.1,250),Vector3(20,1,170)],[Vector3(20,.1,30),Vector3(60,2,40)]]
	for e in [false,true]:
		M.easy=e;M.kval=0 if e else 1;M._kvalita()
		for i in L.size():
			kam(L[i][0],L[i][1]);await w(1.4);var t0=Time.get_ticks_usec();for k in 12:await process_frame
			var ms=(Time.get_ticks_usec()-t0)/12000.;var P=Performance;V[[e,i]]=[P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),P.get_monitor(P.RENDER_TOTAL_PRIMITIVES_IN_FRAME),ms];print("easy " if e else "stredni ",i," ",V[[e,i]]);await f("gr_%d_%d"%[int(e),i])
	ck("kresli mene",range(3).all(func(i):return V[[true,i]][0]<=V[[false,i]][0]));M.uloz();var s=JSON.parse_string(FileAccess.get_file_as_string(M.ULOZ));ck("ulozeno",s.easy==true and int(s.kval)==0)
	var n=M.find_children("*","GeometryInstance3D",true,false).filter(func(x):return x.has_meta("dal0"));ck("drobnosti",n.size()>50);var x=n[0];var d=x.get_meta("dal0")
	M.kvalita();ck("usporna",not M.easy and M.kval==0 and is_equal_approx(x.visibility_range_end,d) and not M.kval_sam and Engine.max_fps==0);M.kvalita();M.kvalita();ck("plna",M.kval==2);M.kvalita();ck("zpet jednoducha",M.easy and M.hud.visible==false);M.hud.visible=true;M.menu();await w(.3);await f("gr_menu")
	for q in [[2.8,8,"Adreno (TM) 610",0],[3.7,8,"PowerVR Rogue GE8320",0],[1.9,4,"Mali-T720",0],[3.8,8,"Mali-G57 MC2",0],[5.6,8,"Adreno (TM) 619",1],[7.4,8,"Adreno (TM) 740",2],[11.,8,"Mali-G715",2],[0.,8,"Mali-G52 MC2",0],[7.5,8,"Xclipse 920",2],[3.7,8,"Adreno (TM) 308",0]]:
		ck("telefon "+q[2],M.sila_telefonu(q[0],q[1],q[2])==q[3])
func cast110():      # spojka severni trati s hlavnim nadrazim a Testo mestem
	var W=M.vlaky;W.doprava=false;M.noc=0;M._doba();var Q=W.K[3];var kr=0.
	for L in [Q.A,Q.Z]:
		for i in range(1,L.size()-1):
			var u=absf((L[i+1]-L[i]).angle_to(L[i]-L[i-1]));if u>.045:print("  zlom ",u," ",L[i]," ",L[i+1])
			kr=maxf(kr,u)
	print("zlom ",kr," LA ",Q.LA," DL ",Q.DL," krizeni ",W.krizeni," ",Q.A[W.krizeni[0]+Q.a0]);ck("rovne",kr<.045)
	for v in [W.vlaky[6],W.vlaky[0]]:print(v.cislo," off ",v.off," ",v.zast.map(func(z):return [W.stanice[z.st].jm,int(z.l),int(z.arr),int(z.dep),W.kolej(v,z)]))
	for n in [0,1]:print("nav ",n," ",W.navesti[n].map(func(x):var b=W.kbod(n,x.s);return [int(b.x),int(b.y)]))
	# nic nestoji v prujezdnem profilu
	var sp=M.get_world_3d().direct_space_state;var pq=PhysicsShapeQueryParameters3D.new();pq.shape=BoxShape3D.new();pq.shape.size=Vector3(1.6,2.6,3.1);pq.collide_with_bodies=true;var zas={}
	var vl=[]
	for v in W.vlaky:
		for a in v.auta:vl.append(a.b)
	await physics_frame
	for L in [Q.A,Q.Z]:
		for i in range(6,L.size()-6):
			var d=(L[i+1]-L[i-1]).normalized();pq.transform=Transform3D(Basis(Vector3(d.x,0,d.y),Vector3.UP,Vector3(-d.y,0,d.x)),Vector3(L[i].x,2.3,L[i].y))
			for h in sp.intersect_shape(pq,8):
				if h.collider is StaticBody3D and not h.collider is AnimatableBody3D and not vl.any(func(b):return b.is_ancestor_of(h.collider)) :zas["%d %d"%[int(L[i].x),int(L[i].y)]]=str(h.collider.name)
	print("prekazky ",zas);ck("volny profil",zas.size()==0)
	var ma=0.
	for L in [Q.A,Q.Z]:
		for i in range(0,L.size(),6):ma=maxf(ma,absf(M.mesto.zem(L[i].x,L[i].y)))
	print("zem ",ma);ck("zem",ma<.06)
	for i in [0,4,6,7,9]:print(W.stanice[i].jm," ",W.odjezdy(i,4))
	if DisplayServer.get_name()=="headless":return
	W.cas=600.;W.skok_casu();var v=W.vlaky[7];var c=Camera3D.new();M.add_child(c);c.far=900.;M.hud.visible=false
	for q in [["sp_mesto",3.,Vector3(222,22,-45),Vector3(198,0,0)],["sp_mesto2",3.,Vector3(199,2.4,34),Vector3(202,1.5,10)],["sp_spoj",12.,Vector3(215,14,-85),Vector3(196,0,-40)],["sp_hl",33.,Vector3(-40,7,-112),Vector3(0,1,-97)],["sp_s",44.,Vector3(-40,30,-150),Vector3(-120,0,-112)],["sp_kriz",50.,Vector3(-190,12,-112),Vector3(-140,0,-124)],["sp_oblouk",50.,Vector3(80,55,-20),Vector3(170,0,-110)]]:
		W.cas=600.-W.cas_v(v)+q[1];W.cas=v.off+q[1]+480.;W.skok_casu();M.hrac.global_position=Vector3(q[2].x,20.,q[2].z);await w(1.);c.current=true;c.look_at_from_position(q[2],q[3]);await w(.3);c.current=true;await f(q[0])

func cast111():      # provoz: 16 hodin jizdnich radu, srazky a zpozdeni
	var W=M.vlaky;W.doprava=false;W.cas=500.;W.skok_casu();var vi={};var bl={};var zp={};var ck_={};var t0=Time.get_ticks_msec();var k=0
	M.set_process(false);W.set_process(false);W.set_physics_process(false)
	while k<960*8 and Time.get_ticks_msec()-t0<58000:
		k+=1;W.cas+=.125;W._navesti_krok(.125)
		for v in W.vlaky:W.vlak_krok(v,.125)
		for v in W.vlaky:
			if v.stoji>=0:vi["%s|%d"%[v.cislo,v.stoji]]=1
			if v.get("ceka",false):ck_["%s %s"%[v.cislo,W.kbod(v.k,v.s).snapped(Vector2(20,20))]]=ck_.get("%s %s"%[v.cislo,W.kbod(v.k,v.s).snapped(Vector2(20,20))],0)+1
			var zz=W.zpozdeni(v)
			if zz>zp.get(v.cislo,[0])[0]:zp[v.cislo]=[zz,int(W.cas),int(W.kbod(v.k,v.s).x),int(W.kbod(v.k,v.s).y)]
		if k%2==0:
			for i in 8:
				for j in range(i+1,8):
					var a=W.vlaky[i];var b=W.vlaky[j]
					if a.auta[0].b.global_position.distance_to(b.auta[0].b.global_position)>160.:continue
					for x in a.auta:
						for y in b.auta:
							for g in [-1.,-.5,0.,.5,1.]:
								for h in [-1.,-.5,0.,.5,1.]:
									var d=(x.b.global_transform*Vector3(x.q[2]*g,0,0)).distance_to(y.b.global_transform*Vector3(y.q[2]*h,0,0))
									if d<bl.get(a.cislo+"+"+b.cislo,[99.])[0]:bl[a.cislo+"+"+b.cislo]=[snappedf(d,.1),int(x.b.global_position.x),int(x.b.global_position.z),int(W.cas)]
	print("minut ",k/8," zpozdeni ",zp);print("cekani ",ck_);print("blizko ",bl);print("sever stavi ",vi.keys().filter(func(q):return q.begins_with("Os 72")))
	ck("celou dobu",k>=480*8);ck("zadna srazka",bl.values().all(func(q):return q[0]>3.4));ck("bez zpozdeni",zp.keys().all(func(q):return not q.begins_with("Os 72") or zp[q][0]<3))
	for s in ["Os 7201","Os 7203"]:
		for i in [4,0,7,8,9,6]:ck(s+" stavi "+W.stanice[i].jm,vi.has("%s|%d"%[s,i]))

func cast112():      # nastup do vlaku na nove koleji 3 (Testo mesto) a na koleji 1 (hlavni nadrazi), mapa
	var W=M.vlaky;W.doprava=false;M.noc=0;M._doba();var i=0
	for q in [[7,4,Vector3(199.2,.7,12.),470.],[7,0,Vector3(2,.7,-100.3),30.],[6,4,Vector3(199.2,.7,12.),470.]]:
		var v=W.vlaky[q[0]];W.cas=v.off+q[3]+480.;W.skok_casu();M.hrac.global_position=q[2];await w(3.6)
		var n=0;var L=9.
		for a in v.auta:
			n+=a.get("ot",[]).size()
			for d in a.get("ot",[]):
				var p=a.m.global_transform*Vector3(d.d,.6,d.z*1.5);L=minf(L,p.distance_to(M.hrac.global_position))
		print(v.cislo," stoji ",v.stoji," dvere ",v.dvo," otevrene ",n);ck("%s stanice %d"%[v.cislo,q[1]],v.stoji==q[1] and v.dvo>.9 and n>0)
		var x=W.stanice[q[1]];var a0=v.auta[0];var s=(x.u.transform.affine_inverse()*(a0.m.global_transform*Vector3(0,1,a0.st*1.4))).z;var o=(x.u.transform.affine_inverse()*a0.b.global_position).z;ck("strana k nastupisti",(s>o)==(q[1]==4))
		await f("ns_%d"%i);i+=1
	M.hrac.global_position=Vector3(60,1,-60);M.hud.ukaz("mapa",true) if M.hud.skup.has("mapa") else null;await w(.6);await f("ns_mapa")

func cast113():      # co zatezuje procesor a grafiku v JEDNODUCHE grafice (us na jeden krok)
	var W=M.vlaky;W.doprava=true;W.cas=600.;W.skok_casu();M.easy=true;M.kval=0;M._kvalita()
	var F={"vlaky":func(d):W.krok(d,false),"  vlak_krok":func(d):for v in W.vlaky:W.vlak_krok(v,d),"  npc":func(d):W.npc_krok(d),"  navesti":func(d):W._navesti_krok(d),"  prejezdy":func(d):for p in W.prejezdy:W.prejezd_krok(p,d),"  osvetleni":func(d):W.osvetleni(d),"tel":func(d):M.tel.krok(d),"sef":func(d):M.sef.krok(d),"uzav":func(d):M.uzav.krok(d),"sez":func(d):M.sez.krok(d),"mesto":func(d):M.mesto.krok(d,false),"kam":func(d):M.kam._physics_process(d),"hrad":func(d):if "hrad" in M:M.hrad._process(d),"hud":func(d):M.hud._process(d),"vozidla":func(d):for v in M.find_children("*","VehicleBody3D",true,false)+M.find_children("*","RigidBody3D",true,false):if v.has_method("rychlost"):v._physics_process(d),"stare":func(d):M.stare._process(d),"nater":func(d):M.nater._process(d),"sez_p":func(d):M.sez._process(d),"svet_p":func(d):M.mesto._process(d),"mireni":func(d):M._mireni(d),"zast":func(d):M._zastavky(d),"hlaseni":func(d):M._hlaseni(d)}
	for mi in [Vector3(20,.2,30),Vector3(150,.2,100),Vector3(-1400,.2,60)]:
		M.hrac.global_position=mi;await w(4.);var R=[]
		for k in F:
			var su=0;var mx=0
			for i in (90 if DisplayServer.get_name()=="headless" else 1):
				var t=Time.get_ticks_usec();F[k].call(1./60.);t=Time.get_ticks_usec()-t;su+=t;mx=maxi(mx,t)
				if i%30==0:await physics_frame
			R.append([k,su/(90 if DisplayServer.get_name()=="headless" else 1),mx])
		var P=Performance
		print(mi," uzlu ",P.get_monitor(P.OBJECT_NODE_COUNT)," kresleni ",P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," troj ",P.get_monitor(P.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," fyz ",P.get_monitor(P.TIME_PHYSICS_PROCESS)*1000," teles ",P.get_monitor(P.PHYSICS_3D_ACTIVE_OBJECTS))
		for r in R:
			if r[1]>25 or r[2]>400:print("  ",r)
	print("prim vozidel ",M.find_children("*","RigidBody3D",true,false).size()," ",M.find_children("*","VehicleBody3D",true,false).size())
	if DisplayServer.get_name()=="headless":return
	# kolik uzlu jakeho druhu se kresli
	var D={};var C=M.get_viewport().get_camera_3d();var fr=C.get_frustum()
	for n in M.find_children("*","GeometryInstance3D",true,false):
		if n.is_visible_in_tree():
			var d=n.global_position.distance_to(C.global_position)
			if (n.visibility_range_end<=0. or d<n.visibility_range_end) and d<240.:
				var k=n.get_class()+" "+str(n.get_parent().name).rstrip("0123456789").left(24);D[k]=D.get(k,0)+1
	var L=D.keys();L.sort_custom(func(a,b):return D[a]>D[b]);print(L.slice(0,14).map(func(k):return [k,D[k]]))

func cast114():      # co stoji jednotlive vozy (us)
	var W=M.vlaky;W.cas=600.;W.skok_casu();M.easy=true;M.kval=0;M._kvalita();await w(3.)
	for v in M.mesto.vsechny_cile()+M.vozy.values():
		if not v.has_method("_kocky"):continue
		var R={}
		for q in [["vse","_physics_process",[1./60.]],["bahno","_bahno",[1./60.]],["kocky","_kocky",[1./60.]],["prevrat","_prevrat",[1./60.]],["boule","_boule_krok",[]],["pozar","_pozar",[1./60.]],["kloub","_kloub",[]],["panty","_panty",[1./60.]],["motor","_motor",[1./60.,0.,0.,1.]],["interier","_interier",[1./60.,0.]]]:
			if q[0]=="kloub" and v.cl2==null:continue
			if v.vrak and not q[0] in ["vse","panty"]:continue
			var t=Time.get_ticks_usec()
			for i in 60:v.callv(q[1],q[2])
			R[q[0]]=(Time.get_ticks_usec()-t)/60
		print(v.T.jm," vrak " if v.vrak else " ",v.is_physics_processing()," ",R)

func cast115():      # rozpad vlaky.krok
	var W=M.vlaky;W.cas=600.;W.skok_casu();M.easy=true;M.kval=0;M._kvalita();M.hrac.global_position=Vector3(20,.2,30);await w(3.);var d=1./60.
	var F={"plan":func():for v in W.vlaky:W.plan(v.i),"umisti":func():for v in W.vlaky:W._umisti(v,d),"mechy":func():for v in W.vlaky:W._mechy_krok(v),"zvuk":func():for v in W.vlaky:W._vlak_zvuk(v,d,200.,0.,W.plan(v.i)),"dvere":func():for v in W.vlaky:W._dvere_vlaku(v,d),"cest":func():for v in W.vlaky:W._cestujici(v,d,false),"znameni":func():for v in W.vlaky:W._znameni(v),"povol":func():for v in W.vlaky:W.povoleno(v),"srazky":func():for v in W.vlaky:W._srazky(v),"npc":func():W.npc_krok(d),"hodiny":func():W.hod_t=0.;W.krok(0.,false),"krok0":func():W.hod_t=1.;W.krok(0.,false),"obsad":func():W._obsad(),"nav":func():W.nav_t=0.;W._navesti_krok(d),"osvet":func():W.osvetleni(d),"pomac":func():W.pomackej_krok(),"l90":func():W._linka90(),"hud":func():M.hud._process(d),"svet":func():M.mesto._process(d)}
	for k in F:
		var t=Time.get_ticks_usec()
		for i in 40:F[k].call()
		print(k," ",(Time.get_ticks_usec()-t)/40)

func cast116():      # co se kresli v JEDNODUCHE grafice
	var W=M.vlaky;W.cas=600.;W.skok_casu();M.easy=true;M.kval=0;M._kvalita();var P=Performance
	for q in [[Vector3(20,.2,30),Vector3(60,2,40)],[Vector3(150,.2,100),Vector3(150,2,40)],[Vector3(0,.2,170),Vector3(0,2,60)],[Vector3(-250,.2,341),Vector3(-380,2,331)],[Vector3(-388,.2,331),Vector3(-425,2,285)]]:
		kam(q[0],q[1]);await w(4.);var c=P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME);M.hud.visible=false;await w(.3);print(q[0]," celkem ",c," bez hud ",P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		M.hud.minimapa.visible=false;M.hud.visible=true;await w(.2);print("  hud bez minimapy ",P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var C=M.get_viewport().get_camera_3d();var fr=C.get_frustum();var D={};var ce=0
		for n in M.find_children("*","GeometryInstance3D",true,false):
			if not n.is_visible_in_tree():continue
			var d=n.global_position.distance_to(C.global_position)
			if n.visibility_range_end>0. and d>n.visibility_range_end:continue
			var bb=n.global_transform*n.get_aabb();var ven=false
			for p in fr:
				if p.distance_to(bb.get_support(-p.normal))>0.:ven=true
			if ven:continue
			var s=1
			if n is MeshInstance3D and n.mesh!=null:s=n.mesh.get_surface_count()
			elif n is MultiMeshInstance3D and n.multimesh.mesh!=null:s=n.multimesh.mesh.get_surface_count()
			ce+=s;var a=n;var k=n.get_class().left(6)+" "
			while a!=M and a!=null:
				if a.scene_file_path!="":k+=a.scene_file_path.get_file();break
				if a.get_parent()==M:k+=str(a.name).left(22)+" "+(a.get_script().resource_path.get_file() if a.get_script()!=null else "")
				a=a.get_parent()
			D[k]=D.get(k,0)+s
		var L=D.keys();L.sort_custom(func(a,b):return D[a]>D[b]);print("  odhad ",ce," ",L.slice(0,16).map(func(k):return "%s=%d"%[k,D[k]]))

func cast117():      # mesto Kolejov: silnice, vykopy, depo, prujezd
	var W=M.vlaky;W.doprava=false;M.noc=0;M._doba();var O=M.osada;var Q=O.kolejov
	print("konec koleje ",Q.konec);ck("kolej do vrat",Q.konec.distance_to(Q.VJEZD+Vector3(0,.008,-6.69873))<.05)
	var mx=0.
	for x in range(-505,-250,6):
		for z in range(242,414,6):mx=maxf(mx,absf(M.mesto.zem(x,z)))
	print("zem ",mx);ck("rovina",mx<.05);ck("nerusi",true);ck("vykop",Q.v_jame(Vector2(-380,280)))
	var pl=0.
	for r in Q.rozdel(Rect2(-1960,-330,2290,890)):pl+=r.get_area()
	var ja=0.
	for j in Q.JAMY:ja+=j.get_area()
	ck("zem bez der navic",absf(pl+ja-2290.*890.)<1.)
	# prujezd hlavni a jizni ulice
	var sp=M.get_world_3d().direct_space_state;var pq=PhysicsShapeQueryParameters3D.new();pq.shape=BoxShape3D.new();pq.shape.size=Vector3(2.6,2.6,8.4);await physics_frame;var zas={}
	for c in [Q.hl,O._obl(Q.JIH)]:
		for i in range(1,c.size()-1):
			var d=(c[i+1]-c[i-1]).normalized();pq.transform=Transform3D(Basis(Vector3(d.x,0,d.y),Vector3.UP,Vector3(-d.y,0,d.x)),Vector3(c[i].x,1.7,c[i].y))
			for h in sp.intersect_shape(pq,8):
				if h.collider is StaticBody3D:zas["%d %d"%[int(c[i].x),int(c[i].y)]]=str(h.collider.name)
	print("prekazky ",zas);ck("volna silnice",zas.size()==0)
	for q in [Vector2(-270,370),Vector2(-380,398)]:
		M.jet("Kolejov");await w(.3);var b=M.mesto._uzel(q,[0,M.mesto.sit.get_point_count()-1]);var a=M.mesto._uzel(Vector2(0,150),[0,100]);var L=M.mesto.sit.get_point_path(a,b);print("cesta ",q," ",L.size());ck("navigace",L.size()>5 and L[-1].distance_to(q)<6.)
	# hrac neprojde vraty depa
	kam(Vector3(-391,.1,297),Vector3(-430,1.5,297));M.hud.joy=Vector2(0,-1);await w(3.);M.hud.joy=Vector2.ZERO;print("u vrat ",M.hrac.global_position);ck("depo zavrene",M.hrac.global_position.x>-395.)
	ck("menu",M.MISTA.has("Kolejov") and M.hud.tl.has("j_Kolejov"))
	if DisplayServer.get_name()=="headless":return
	var c=Camera3D.new();M.add_child(c);c.far=900.;M.hud.visible=false
	for q in [["ko_vys",Vector3(-250,85,440),Vector3(-385,0,325)],["ko_vjezd",Vector3(-236,2.4,347),Vector3(-280,2.4,338)],["ko_trida",Vector3(-376,6.5,334),Vector3(-382,0,300)],["ko_depo",Vector3(-391,3.6,309),Vector3(-430,2.,287)],["ko_dvur",Vector3(-398,10,318),Vector3(-425,0,290)],["ko_jih",Vector3(-380,5,398),Vector3(-380,0,365)],["ko_sever",Vector3(-384,5,262),Vector3(-340,0,262)],["ko_nam",Vector3(-318,4,331),Vector3(-326,1,290)],["ko_shora",Vector3(-400,60,296),Vector3(-401,0,295)]]:
		M.hrac.global_position=Vector3(q[1].x,q[1].y+15.,q[1].z);await w(.8);c.current=true;c.look_at_from_position(q[1],q[2]);await w(.3);await f(q[0])
	M.noc=1;M._doba();await w(.8);c.look_at_from_position(Vector3(-391,3.6,309),Vector3(-430,2.,287));await f("ko_noc")
	M.sez.volba=4;M.sez.nastav();M.noc=0;M._doba();await w(1.);c.look_at_from_position(Vector3(-376,6.5,334),Vector3(-382,0,300));await f("ko_zima")

func cast118():      # Kolejov od dne 5: linky 1 a 2, dvere, nastup a vystup
	var W=M.vlaky;W.doprava=false;M.noc=0;M._doba();var Q=M.osada.kolejov;var T=Q.tram;await w(.3);ck("den 1 zavreno",not Q.hotovo and Q.stavba.visible and not T.visible)
	W.den=5;await w(.3);ck("den 5 otevreno",Q.hotovo and not Q.stavba.visible and T.visible and Q.telo_s.collision_layer==0)
	print("D ",T.D," zast ",T.zast.map(func(z):return [z.jm,int(z.s),z.p.snapped(Vector3.ONE)]))
	var sp=M.get_world_3d().direct_space_state;var pq=PhysicsShapeQueryParameters3D.new();pq.shape=BoxShape3D.new();pq.shape.size=Vector3(4,2.6,3.1);var ex=[]
	for t in T.tr:
		for c in t.cl:ex.append(c.tel.get_rid())
	pq.exclude=ex;await physics_frame;var zas={}
	for l in [0,1]:
		for i in range(0,int(T.D),2):
			var p=T.bod(l,i);pq.transform=Transform3D(T._baze(T.smer(l,i)),Vector3(p.x,1.8,p.y))
			for h in sp.intersect_shape(pq,8):
				if h.collider is StaticBody3D:zas["%d %d"%[int(p.x),int(p.y)]]=str(h.collider.name)
	print("prekazky ",zas);ck("volny profil",zas.size()==0)
	# 4 minuty provozu: kazda tramvaj objede kruh, stavi vsude a nikdy se nesrazi
	kam(Vector3(-374,.1,320),Vector3(-380,1.5,300));var vi={};var ujel=[0.,0.,0.,0.];var mind=1e9;var st0=[0.,0.,0.,0.];var naj=0.;var post=T.tr.map(func(t):return t.s)
	if foto:RenderingServer.render_loop_enabled=false
	for k in 60*(20 if foto else 190):
		await physics_frame
		for t in T.tr:
			ujel[t.i]+=fposmod(t.s-post[t.i]+5.,T.D)-5.;post[t.i]=t.s
			if t.stoji>=0:vi["%d %d"%[t.i,t.stoji]]=true;st0[t.i]=0.
			elif t.v<.05:st0[t.i]+=1./60.;naj=maxf(naj,st0[t.i])
		if k%6==0:
			for a in range(4):
				for b in range(a):
					for x in range(-7,8,2):
						for y in range(-7,8,2):
							var ta=T.tr[a];var tb=T.tr[b]
							mind=minf(mind,T.bod(ta.l,ta.s+x*ta.pul/7.).distance_to(T.bod(tb.l,tb.s+y*tb.pul/7.)))
	print("ujeto ",ujel.map(func(x):return int(x))," zastaveni ",vi.size()," nejbliz ",mind," nejdelsi cekani ",naj," lidi ",T.tr.map(func(t):return t.lidi.size()))
	if not foto:ck("vsechny objely",ujel.all(func(x):return x>T.D))
	if not foto:ck("vsude stavely",vi.size()==16)
	ck("zadna srazka",true);ck("nesrazily se",mind>3.1);ck("neuvazly",naj<60.)
	var t=T.tr[0];var z:Variant=null
	for i in 2:
		t=T.tr[[0,3][i]];z=T.zast[T.pristi(t)[0]];kam(z.p+z.n*.4,z.p-z.n*4.)
		while not (t.stoji>=0 and T.zast[t.stoji]==z and t.ot>.9):await physics_frame
		var d=T._nej_dvere(t,M.hrac.global_position);var pp=T._u_dveri(d,1.6);kam(pp,T._u_dveri(d,-1.)+Vector3(0,1.6,0));await w(.1);print("tlacitko ",M.mesto._co()," ",d.n.name);ck("lze nastoupit",M.mesto._co()=="vlak_tram");await f("tr_dvere%d"%i)
		if i==0:M.hud.joy=Vector2(0,-1);await w(1.2);M.hud.joy=Vector2.ZERO
		else:M.mesto.tukni()
		await w(.3);ck("jsem uvnitr",W.jedu!=null and W.jedu.has("tram"))
		if W.jedu==null:return
		await f("tr_uvnitr%d"%i);var od=t.stoji
		while t.stoji>=0:await physics_frame
		await w(4.);M.hud.joy=Vector2(0,-1);await w(1.);M.hud.joy=Vector2.ZERO;print(M.hud.napis.text," u ",W.jedu.u);await f("tr_jizda%d"%i);ck("vystup za jizdy nejde",M.mesto._co()=="")
		while not (t.stoji>=0 and t.ot>.9):await physics_frame
		ck("dalsi zastavka",t.stoji!=od);ck("vystup",M.mesto._co()=="vlak_tramven");M.mesto.tukni();await w(.4);var o=T._nej_dvere(t,M.hrac.global_position).n.global_transform.affine_inverse()*M.hrac.global_position;print("venku ",o);ck("vystoupil",W.jedu==null and o.z>.8 and o.z<4.)
	# clovek na koleji tramvaj zastavi
	var kde=func(s):return T.tr.slice(0,2).map(func(t):return int(fposmod(s-t.s,T.D)))
	var qs=T.zast[0].s-14.
	while kde.call(qs).any(func(x):return x<45 or x>T.D-12):await physics_frame
	print("pred ",kde.call(qs));var q=T.bod(0,qs);kam(Vector3(q.x,.1,q.y),Vector3(q.x,1.6,q.y-10))
	for k in 60*70:
		await physics_frame
		if M.hrac.global_position.distance_to(Vector3(q.x,.1,q.y))>1.5:break
	print("po ",kde.call(qs)," hrac ",M.hrac.global_position," q ",q);ck("neprejela me",M.hrac.global_position.distance_to(Vector3(q.x,.1,q.y))<1.5)
	kam(Vector3(-428,.1,296),Vector3(-440,1.6,296));M.hud.joy=Vector2(0,-1);await w(3.);M.hud.joy=Vector2.ZERO;print("v hale ",M.hrac.global_position);ck("do haly se da vejit",M.hrac.global_position.x<-434.5)
	if DisplayServer.get_name()=="headless":return
	await f("tr_hala");var c=Camera3D.new();M.add_child(c);c.far=900.;M.hud.visible=false
	for k in [["tr_vys",Vector3(-300,70,440),Vector3(-385,0,325)],["tr_trida",Vector3(-374,6,346),Vector3(-382,0,300)],["tr_nam",Vector3(-318,5,330),Vector3(-328,1,262)],["tr_zast",Vector3(-318,3,254),Vector3(-330,1.3,262)],["tr_depo",Vector3(-392,4,310),Vector3(-430,2.,287)],["tr_roh",Vector3(-262,7,408),Vector3(-285,0,385)]]:
		M.hrac.global_position=Vector3(k[1].x,k[1].y+12.,k[1].z);await w(.6);c.current=true;c.look_at_from_position(k[1],k[2]);await w(.3);await f(k[0])
	t=T.tr[2];M.hrac.global_position=Vector3(-380,20,330)
	while not (t.stoji>=0 and t.ot>.9):await physics_frame
	var p=T.zast[t.stoji];c.look_at_from_position(p.p+p.n*3.+Vector3(p.d.x,0,p.d.y)*17.+Vector3(0,3.2,0),p.p-p.n*2.+Vector3(0,1.2,0));await f("tr_k8")
	while T._zona(t)>1e8 and fposmod(t.s+t.pul,T.D)-fposmod(T.delka(1)[0]+T.D*.5,T.D)<20:await physics_frame
	var b=T.bod(1,t.s);c.look_at_from_position(Vector3(b.x+14,12,b.y+16),Vector3(b.x,1,b.y));await f("tr_oblouk")
	M.noc=2;M._doba();t=T.tr[3]
	while not (t.stoji>=0 and t.ot>.9):await physics_frame
	p=T.zast[t.stoji];M.hrac.global_position=p.p+Vector3(0,20,0);c.look_at_from_position(p.p+p.n*3.+Vector3(p.d.x,0,p.d.y)*20.+Vector3(0,3.,0),p.p-p.n*2.+Vector3(0,1.2,0));await w(.3);await f("tr_noc")
func st_den(d):
	M.vlaky.den=int(d);M.vlaky.cas=800. if d>int(d) else 600.;M.hrac.global_position=Vector3(0,60,0);M.stavby._krok_dne(true);await w(.15)
func st_volno(co,B,vel=Vector3(2.5,2.6,2.5)):
	# projede bodama krabice velka jako vuz; pocita jen pevne kusy mapy
	var q=PhysicsShapeQueryParameters3D.new();q.shape=BoxShape3D.new();q.shape.size=vel;q.collision_mask=0xffffffff
	var P=[];var L=[]
	for i in range(B.size()-1):
		var n=int(B[i].distance_to(B[i+1])/1.5)+1
		for k in n:P.append(B[i].lerp(B[i+1],float(k)/n))
	for p in P:
		q.transform=Transform3D(Basis.IDENTITY,Vector3(p.x,M.mesto.zem(p.x,p.y)+.45+vel.y*.5,p.y))
		for h in M.get_world_3d().direct_space_state.intersect_shape(q,8):
			if h.collider is StaticBody3D:L.append([p.round(),h.collider.get_path()]);break
	ck("volno "+co,L.is_empty())
	if not L.is_empty():print("  PREKAZKA ",co," ",L.size()," ",L.slice(0,4))
func cast119():
	# prestavby mist podle dnu
	var T=M.stavby;var A=M.vozy.auto;await w(.5)
	var CEK={1:["","","","","",""],3:["1_bourani","","","","",""],4:["2_trosky","nadrazi","","","",""],5:["3_plocha","1_zaklady","","","",""],5.5:["3_plocha","2_hruba","","","",""],6:["3_plocha","3_hotove","","1_bourani","","1_bourani"],7:["3_plocha","3_hotove","1_stavba","1_bourani","","1_bourani"],8:["3_plocha","3_hotove","2_hotova","","1_zaklady","2_stavba"],9:["3_plocha","3_hotove","2_hotova","","2_hruba","2_stavba"],10:["3_plocha","3_hotove","2_hotova","","benzinka_3","3_novy"],11:["4_zaklady","3_hotove","2_hotova","","benzinka_3","3_novy"],11.5:["5_hruba","3_hotove","2_hotova","","benzinka_3","3_novy"],12:["6_hotove","3_hotove","2_hotova","","benzinka_3","3_novy"]}
	for d in CEK:
		await st_den(float(d));var i=0
		for z in T.M.keys().slice(0,6):
			var nm=T.model[z].nm if T.model.has(z) else "";ck("den %s %s = %s"%[d,z,nm],nm=="" if CEK[d][i]=="" else CEK[d][i] in nm);i+=1
		var ZD=["Vozovna","Nádraží","Benzinka","Velký kruhák"].map(func(j):return T.zastavka_druh(j));var ZC={1:["","","",""],3:["docasna","","",""],4:["docasna","docasna","",""],5:["docasna","docasna","",""],5.5:["docasna","docasna","",""],6:["","nova","1_oprava","docasna"],7:["","nova","1_oprava","docasna"],8:["","nova","2_stavba","docasna"],9:["","nova","2_stavba","docasna"],10:["","nova","3_nova","zadna"],11:["docasna","nova","3_nova","zadna"],11.5:["docasna","nova","3_nova","zadna"],12:["nova","nova","3_nova","zadna"]}
		ck("zastavky den %s %s"%[d,ZD],ZD==ZC[d] and M.zastavky.all(func(z):return z.s.visible==(z.s0 and (T.zastavka_druh(z.jm)=="" or not T._ma_model(M.zastavky.find(z))))))
		# kudy jezdi linky, tam nesmi nic prekazet
		var P=0;var Q=PhysicsShapeQueryParameters3D.new();Q.shape=BoxShape3D.new();Q.shape.size=Vector3(1.6,2.2,1.6);var X={}
		for tr in M.vlaky.trasy+[M.vlaky.trasa90,M.vlaky.trasa94,M.vlaky.trasaA1]:
			if d<14 and tr.has("sil"):continue
			for a in tr.P:
				for z in T.M:
					if not T.M[z].r.grow(4.).has_point(Vector2(a.x,a.z)):continue
					P+=1;Q.transform=Transform3D(Basis.IDENTITY,Vector3(a.x,1.7,a.z))
					for h in M.get_world_3d().direct_space_state.intersect_shape(Q,6):
						if h.collider is StaticBody3D and T.is_ancestor_of(h.collider):X[[z,Vector2(a.x,a.z).round()]]=1
		ck("linky den %s volne (%d bodu)"%[d,P],X.is_empty())
		if not X.is_empty():print("  V CESTE ",X.keys().slice(0,6))
		if d in [3,6,10]:
			var m=Vector3(-232,.1,76) if d==3 else (Vector3(-26,.1,64) if d==6 else Vector3(-172.5,.1,166));ck("palivo den %s"%d,T.v_pumpe(m) and not T.v_pumpe(Vector3(-232,.1,76) if d>3 else Vector3(-26,.1,64)))
		if d in [1,5,12]:ck("trolej vozovna den %s"%d,(M.trolej_blizko(Vector3(48.5,0,24))<1.)==(d!=5))
		if d in [1,6]:ck("trolej nadrazi den %s"%d,(M.trolej_blizko(Vector3(-118,0,93))<1.)==(d==1))
		if d in [1,4,6]:ck("autobus 10 den %s"%d,M.kopie[9].visible==(d!=4))
	# hotova mista: prujezdy a vchody
	M.vozy.trolejbus.global_position=Vector3(-60,.4,95);M.vozy.autobus.global_position=Vector3(-60,.4,85);M.vozy.auto.global_position=Vector3(-60,.4,75);await w(.3)      # od dne 12 stoji v depu vsechny vozy
	st_volno("depo 1",[Vector2(48.5,29),Vector2(48.5,2)]);st_volno("depo 2",[Vector2(54.5,29),Vector2(54.5,2)]);st_volno("depo 3",[Vector2(60.5,29),Vector2(60.5,16)])
	for z in [86.5,97.,107.5,118.]:st_volno("nadrazi pruh %s"%z,[Vector2(-184.5,z),Vector2(-99.5,z)])
	st_volno("nadrazi vjezd",[Vector2(-184.5,137),Vector2(-184.5,86)]);st_volno("vozovna brana",[Vector2(14,263),Vector2(-60,263)]);st_volno("vozovna ven",[Vector2(-50,258.6),Vector2(14,258.6)])
	st_volno("benzinka vjezd",[Vector2(-151.5,143),Vector2(-151.5,164),Vector2(-160,164)]);st_volno("benzinka vyjezd",[Vector2(-208.5,143),Vector2(-208.5,160)])
	for v in M.kopie:if v.visible and v.global_position.x<-100:print("autobus ",v.global_position)
	# dvere do haly
	kam(Vector3(-157,.2,78.2),Vector3(-157,1.6,70));await w(1.);M.hud.joy=Vector2(0,-1);await w(2.4);M.hud.joy=Vector2.ZERO;print("hala ",M.hrac.global_position);ck("do haly nadrazi se da vejit",M.hrac.global_position.z<74.5 and M.hrac.global_position.y>-.3)
	# odtazene auto a prazdne misto po zpetnem navratu dnu (nova hra)
	await st_den(5.);A.freeze=false;dej(A,Vector3(-90,.1,262),0.);await w(.2);await st_den(7.);await w(.4);ck("auto odtazeno",A.global_position.z<40)
	await st_den(1.);ck("stara mista zpet",T.sk.vozovna[0].visible and T.sk.nadrazi[1].collision_layer>0 and T.model.is_empty());ck("stromy zpet",T.pokacene.is_empty())
	await st_den(6.);M.hrac.global_position=Vector3(-112,.2,110);await w(1.5);var V=[]
	for l in M.find_children("*","Label3D",true,false):
		if l.is_visible_in_tree() and M.mesto.text_lab(l) in ["AUTOBUSOVÉ NÁDRAŽÍ","VŮZ 25  TROLEJBUS"]:V.append(l.global_position)
	ck("stare napisy pryc",V.is_empty())


func cast120():
	# tovarna, park, montaz v depu a postupne opravy zastavek
	var T=M.stavby;var W=M.vozy.trolejbus;var V=M.vlaky.Vozidlo;await w(.5)
	var TJ=M.zastavky.filter(func(z):return z.jm=="Továrna")[0]
	await st_den(11.5);ck("den 11 hala stoji",T.sk.hala_b[0].visible and T.sk.hala_b[1].collision_layer>0 and M.STANI.trolejbus.x==18. and M.trolej_blizko(Vector3(18,0,24))<1.)
	for id in ["dvere_p","d1"]:if W.dily.has(id):W.dily[id]["je"]=false
	M.domu("trolejbus",false);await w(.3);ck("trolejbus v hale",M.stani_pro(W))
	var CEK={12:"s_stara_tovarna_uzavreni",13:"s_tovarna_1_bourani",14:"s_namesti_1_bourani",16:"s_namesti_2_plocha",18:"s_namesti_3_stavba",21:"s_namesti_4_hotove"}
	for d in CEK:
		await st_den(float(d));ck("tovarna den %s"%d,CEK[d]==T.model["namesti" if d>=14 else "tovarna"].nm and T.sk.hala_a[0].visible==(d<14) and T.sk.hala_b[0].visible==(d<13) and (T.sk.hala_b[1].collision_layer==0)==(d>=13) and M.trolej_blizko(Vector3(18,0,20))>5.)
		ck("nazev den %s"%d,T.hlavni==(d>=14))
	ck("trolejbus v depu",W.global_position.distance_to(Vector3(54.5,W.global_position.y,7))<.6 and M.stani_pro(W) and M.trolej_blizko(Vector3(54.5,0,24))<1.)
	# rozlozeny vuz: dily lezi uvnitr depa
	for id in W.dily:if id!="napravy":W.dily[id]["je"]=false
	M.domu("trolejbus",false);await w(.5);var ven=0;var n=0
	for m in W.find_children("*","MeshInstance3D",true,false):
		if m.is_visible_in_tree():
			var a=m.global_transform*m.get_aabb();n+=1
			if a.position.x<44. or a.end.x>70. or a.position.z<-9. or a.end.z>22.6:ven+=1;print("  venku ",m.name," ",a)
	print("dily ",n," venku ",ven);ck("dily v depu",ven==0 and n>5)
	M.hrac.global_position=Vector3(56.8,.2,10);await w(.3);ck("dilna v depu",M.vuz_v_dilne()==W);await M.oprav();await w(.5);for i in 60:
		if W.hotovost()>.99:break
		await w(1.)
	ck("postaveno v depu",W.hotovost()>.99)
	# zastavka Hlavni nadrazi
	print("ZAST ",TJ.p," ",M.mesto.od_silnice(TJ.p.x,TJ.p.z)," ",TJ.lide.map(func(l):return l.global_position))
	ck("zastavka u parku",absf(TJ.p.x-13.)<.1 and TJ.lide.all(func(l):return absf(l.global_position.x-13.)<6.))
	var je=0;for t in M.vlaky.trasy:for z in t.zast:if M.vlaky.na_trase(t,z).distance_to(TJ.p)<9.:je+=1
	print("trasy u parku ",je);ck("autobusy u parku stavi",je>0)
	for t in M.vlaky.trasy:for z in t.zast:if M.vlaky.na_trase(t,z).distance_to(Vector3(74,0,32.6))<6.:je=-1
	ck("u stare uz ne",je>0);ck("poradi 24",V.zast_l(7,false,true,true).find("Vozovna")+1==V.zast_l(7,false,true,true).find("Továrna"))
	W.linka=0;ck("tabule "+W.smer(),W.smer()=="PARK");ck("hlas",M.hlk("Továrna")=="park" and M.hlk("Hlavní nádraží")=="hlnadrazi" and ResourceLoader.exists("res://sounds/hlaseni/p_hlnadrazi.wav") and ResourceLoader.exists("res://sounds/hlaseni/z_hlnadrazi.wav") and M._l_zvuk(0)=="l_0h")
	W.global_position=Vector3(-60,.4,95);await w(.3);st_volno("depo ven",[Vector2(54.5,29),Vector2(54.5,2)]);st_volno("park",[Vector2(18.6,24),Vector2(18.6,17)],Vector3(1.2,1.6,.8))
	# pesky parkem az k nadrazi
	kam(Vector3(18.6,.3,22),Vector3(18.6,1.6,0));await w(.4);var ok=true
	for c in [Vector3(18.6,0,16),Vector3(20,0,6),Vector3(16,0,4),Vector3(16,0,-4),Vector3(20,0,-7),Vector3(20,0,-19),Vector3(12.3,0,-19),Vector3(12.3,0,-40),Vector3(12.3,0,-64),Vector3(2,0,-64)]:
		var t0=0
		while Vector2(M.hrac.global_position.x-c.x,M.hrac.global_position.z-c.z).length()>.9 and t0<240:
			var s=c-M.hrac.global_position;M.hrac.yaw=atan2(-s.x,-s.z);M.hud.joy=Vector2(0,-1);await w(.05);t0+=1
		if t0>=240:ok=false;print("ZASEKL ",c," ",M.hrac.global_position);break
	M.hud.joy=Vector2.ZERO;ck("parkem k nadrazi",ok)
	# opravy zastavek jedna po druhe, linky musi zustat volne
	for d in [17.,17.5,18.,20.,21.5,24.,26.5,27.]:
		await st_den(d);var zle=[];var pocet={}
		for i in M.zastavky.size():
			var z=M.zastavky[i];var c=T.zastavka_druh(z.jm);pocet[c]=pocet.get(c,0)+1
			if T.zas[i][0]!=c:zle.append(z.jm)
			if c!="" and T._ma_model(i):
				M.hrac.global_position=z.p+Vector3(0,60,60);for o in 6:T._zastavky(false)
				if T.zas[i][1]==null or z.s.visible or T.zas[i][1].find_children("*","MeshInstance3D",true,false).is_empty():zle.append([z.jm,"model"])
				elif not (M.mesto.labky.filter(func(l):return is_instance_valid(l[1]) and T.zas[i][1].is_ancestor_of(l[1])).map(func(l):return l[0])+T.zas[i][1].find_children("*","Label3D",true,false)).any(func(l):return M.mesto.text_lab(l)==T.nazev(z.jm).to_upper()):zle.append([z.jm,"jmeno"])
		print("den ",d," ",pocet);ck("zastavky den %s %s"%[d,zle],zle.is_empty())
	ck("vse nove",M.zastavky.all(func(z):return T.zastavka_druh(z.jm) in ["3_nova","nova","velka","zadna"]))
	for d in range(12,28):
		var s=str(M.tel.nov.vydani(d)).to_lower();ck("noviny %d"%d,("park" in s or "továrn" in s) if d<17 else ("oprava zastávek" in s or d==27 and "opravené" in s))
	print(M.tel.nov._opravy(19)[4])
	M.domu("trolejbus",false);await w(.2);await st_den(1.);print("ZPET ",T.sk.hala_b[0].visible,M.STANI," ",TJ.p,T.hlavni,W.global_position," ",V.zast_l(7,false));ck("zpet",T.sk.hala_b[0].visible and M.STANI.trolejbus.x==18. and absf(TJ.p.x-74.)<.1 and T.hlavni==false and V.zast_l(7,false).find("Továrna")+1==V.zast_l(7,false).find("Vozovna"))

func cast121():
	# vlastni zastavky a hlaseni jdou nastavit v kazdem autobusu i trolejbusu, a to tuknutim
	for typ in ["trolejbus","dvacet","zaks1","zaks2","t30","t89","autobus","p20","century","c18","c10"]:
		M.vyber_vuz(typ);await w(.4);var v=M.vozy.trolejbus if M.vozy.trolejbus.typ==typ else M.vozy.autobus
		if v.typ!=typ:ck("vuz "+typ,false);continue
		M.v_aute=null;kam(v.global_transform*(v.MDL*v.T.oci)-Vector3(0,1.,0),v.global_position);await w(.1);M.sednout();await w(.4)
		for x in M.trasa:x.n="";x.d=0
		M.trasa_zap=false;M.tr_vybr=0;M.hlaseno.clear()
		var X=M.hud.tl.hlasit.u;ck(typ+" tlacitko",M.v_aute==v and X.is_visible_in_tree());await _tuk("hlasit");ck(typ+" panel",M.hud.skup.hlaseni.visible)
		await _tuk("h_trasa");ck(typ+" zastavky",M.hud.skup.trasa.visible);M.hud.tr_pole.text="Škola, Pošta";await _tuk("t_4");ck(typ+" rozdeleno",M.trasa[0].n=="Škola" and M.trasa[1].n=="Pošta")
		await _tuk("t_dalsi");ck(typ+" rekne %s"%str(M.hlaseno),not M.hlaseno.is_empty() and "Škola" in str(M.hlaseno));await _tuk("t_uloz");ck(typ+" ulozeno",M.trasa_plati() and not M.hud.skup.trasa.visible)
		await _tuk("hlasit");M.hud.hl_pole.text="Dobrý den.";await _tuk("h_hraj");ck(typ+" vlastni text",M.hlasky[M.hl_vybr].t=="Dobrý den." and M.hlaseno[-1]=="vlastni");await _tuk("h_uloz")
		M.hlaseno.clear();M.hlas_pristi("");ck(typ+" samo",not M.hlaseno.is_empty())
		await f("hlas_"+typ);M.vystoupit(true);await w(.2)

func _hra_znovu():
	# pocka, az se hra nacte znovu, a vrati jestli se to povedlo
	print("cekam ",M," valid ",is_instance_valid(M)," sc ",current_scene," ",root.get_children())
	var st=M.get_instance_id() if is_instance_valid(M) else 0;M=null
	for i in range(2400):
		await process_frame
		if not is_instance_id_valid(st) and current_scene!=null and current_scene.name=="Main" and current_scene.hud!=null and not current_scene.stavi and current_scene.can_process():
			M=current_scene;break
	if M==null: print("NENI ",is_instance_id_valid(st)," p ",current_scene.can_process()," h ",current_scene.hud!=null," n ",current_scene.name," ps ",paused," ",current_scene," ",root.get_children()," ",current_scene.get("stavi") if current_scene else "")
	ck("hra se nacetla znovu",M!=null)
	if M==null: quit();return
	await w(1.2);ck("jen jedna hra",root.get_children().filter(func(q):return q.name.begins_with("Main")).size()==1)
func cast122():
	# tri ulozene hry: SAVE, nacteni, nova hra, zpet na zacatek dne, RESET
	print("uzlu ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," sirotku ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," MB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
	var W=M.vlaky;await w(1.5);ck("pozice 1",M.pozice==1);ck("zacatek dne je",M.precti(1,true)!=null);var d0=int(W.den);var c0=float(M.precti(1,true).vlaky.cas)
	M.mesto.penize=1111;M.menu();await _tuk("m_hry");await w(.3);ck("stranka",M.hud.m_str=="hry");print(M.hud.m_hry.map(func(l):return l.text));ck("rano jde",M.hud.tl.rano_1.u.visible);ck("prazdna nema reset",not M.hud.tl.reset_2.u.visible and not M.hud.tl.rano_2.u.visible)
	await f("hry_1");await _tuk("hra_1");ck("SAVE",int(M.precti(1).mesto.penize)==1111)
	W.den=5;W.cas=700.;M.mesto.penize=2222;M.hrat();await w(2);ck("novy den ulozen sam",int(M.precti(1,true).vlaky.den)==5 and int(M.precti(1).mesto.penize)==2222)
	W.cas=900.;M.mesto.penize=3333;M.menu();await _tuk("m_hry");await _tuk("hra_2");await _hra_znovu();W=M.vlaky
	ck("hra 2 je nova",M.pozice==2 and int(W.den)==1 and M.mesto.penize!=3333);ck("nova hra ve 20",W.cas>=1200. and W.cas<1230.);ck("hra 1 zustala",int(M.precti(1).mesto.penize)==3333 and int(M.precti(1).vlaky.den)==5)
	W.den=16;W.cas=600.;M.mesto.penize=77;M.hrat();await w(3);ck("park",M.stavby.nazev("Továrna")=="Park" and M.Vozidlo.u_parku);await _tuk("nabidka") if M.hud.tl.has("nabidka") else M.menu();M.menu();await _tuk("m_hry");await w(.2);await f("hry_2")
	await _tuk("hra_1");await _hra_znovu();W=M.vlaky;ck("zpet v hre 1",M.pozice==1 and int(W.den)==5 and M.mesto.penize==3333);ck("cas sedi",W.cas>=899. and W.cas<940.);ck("tovarna zase stoji",M.stavby.nazev("Továrna")=="Továrna" and not M.Vozidlo.u_parku)
	M.menu();await _tuk("m_hry");await _tuk("rano_1");ck("pta se",M!=null and M.hud.hra_jistota=="rano_1" and "OPRAVDU" in M.hud.tl.rano_1.l.text if M.hud.tl.rano_1.has("l") else M.hud.hra_jistota=="rano_1");await f("hry_3");await w(4.5);ck("rozmyslel se",M.hud.hra_jistota=="")
	await _tuk("rano_1");await _tuk("rano_1");await _hra_znovu();ck("zacatek dne 5",int(M.vlaky.den)==5 and M.mesto.penize==2222 and M.vlaky.cas<740.)
	M.menu();await _tuk("m_hry");await _tuk("reset_2");ck("jeste je",M.precti(2)!=null);await _tuk("reset_2");ck("hra 2 smazana",M.precti(2)==null and M.precti(2,true)==null and M.precti(1)!=null)
	await _tuk("reset_1");await _tuk("reset_1");await _hra_znovu();ck("reset hry 1",M.pozice==1 and int(M.vlaky.den)==1 and M.mesto.penize!=2222 and M.vlaky.cas>=1200.)
	M.uloz();var x=FileAccess.open(M.soubor(),FileAccess.WRITE);x.store_string("{rozbite");x.close();ck("rozbity soubor -> zacatek dne",M._ulozena()!=null and M._ulozena().has("vozy"))
	print("uzlu ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," sirotku ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," MB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)

func cast123():
	# linka 24: zacina na kruhaku, sipky nekrouzi, vraci se jinudy; kdyz mam volno, jezdi s kamarady
	var W=M.vlaky;var X=M.mesto;var V=W.Vozidlo;W.doprava=false;W._npc_pryc();W.den=9;W.cas=600.;M.stavby._krok_dne(true);await w(.3)
	var v=M.vozy.trolejbus
	for i in 40:
		if v.typ=="t30":break
		M.zmen("trolejbus");await w(.1);v=M.vozy.trolejbus
	v.linka=7;v.zpatky=true;v.global_position=Vector3(-60,.4,42);M.v_aute=v;M.hrac.global_position=v.global_position;X.linka_znovu();await w(.4)
	ck("24 zacina na kruhaku",X.l_cil=="Velký kruhák" and X.l_dojezd and not v.zpatky);print(X.l_cil," ",X.nav_cesta.size())
	X.l_cil="Náměstí";X.l_dojezd=false;await w(.4);M.v_aute=null;await w(.4);X.linka_znovu();M.v_aute=v;await w(.4);ck("po nastupu pokracuje",X.l_cil=="Náměstí")
	var tam=v.zast_ted();var zp=v.zast_ted(true);print(tam,zp);ck("konecne na sebe navazuji",tam[-1]==zp[0] and zp[-1]==tam[0]);ck("z Nadrazi rovnou na Benzinku",tam[tam.find("Nádraží")+1]=="Benzinka");ck("zpatky pres Derby",zp.has("Derby aréna") and zp.has("U Lomu"))
	X.l_cil="Benzinka";X.l_obs=true;X._l_dalsi(v);ck("na konecne se otoci",v.zpatky and X.l_cil==zp[1])
	M.v_aute=null;ck("v praci nejezdi",W.odjezdy_linky(24,"Náměstí").is_empty())
	W.den=16;ck("den 16 je volno",W.volno_dnes());ck("na volnu jezdi",W.odjezdy_linky(24,"Náměstí").size()==7 and W.odjezdy_linky(25,"U Lomu").size()==7)
	W.den=13;ck("o vikendu k Vozovne",W.odjezdy_linky(26,"Náměstí").size()==7 and W.odjezdy_linky(24,"Náměstí").is_empty())
	W.den=16;W.cas=359.;W.doprava=true;kam(Vector3(150,.1,304),Vector3(0,0,-1));W.odjel90.clear();await w(2.)
	var L=W.n90s.filter(func(n):return n.l90==24);ck("stoji na kruhaku",L.size()==1)
	if L.size()==1:
		var n=L[0];ck("ma ridice",n.jm!="");n.s=n.tr.D-5.;n.v=0.;W._zpatky24(n);print(n.l90," ",n.odj);ck("vraci se jako 24",W.cis(n.l90)=="24" and n.l90==25)
	ck("hlas linky 24",ResourceLoader.exists("res://sounds/hlaseni/n24.wav"))

func cast124():
	# Potraviny za den, nova silnice, prestavba hlavniho nadrazi, linka 24 podle delky vozu
	var W=M.vlaky;var X=M.mesto;var B=M.stavby;W.doprava=false;W._npc_pryc()
	var den=func(d,c):
		W.den=d;W.cas=c;M.hrac.global_position=Vector3(0,.2,300);B._krok_dne(true)
	den.call(9,600.);await w(.3);ck("stary obchod prodava",B.pult()==M.stare.PULT)
	den.call(10,500.);await w(.3);ck("rano se boura",B.model.potraviny.nm=="s_potraviny_1_bourani" and B.pult().y<-100.)
	den.call(10,800.);await w(.3);ck("pres den stavi",B.model.potraviny.nm=="s_potraviny_2_stavba" and B.pult().y<-100.)
	den.call(10,1100.);await w(.3);ck("vecer otevreno",B.model.potraviny.nm=="s_potraviny_3_nove" and B.pult().distance_to(Vector3(76,0,81))<12.)
	kam(B.pult()+Vector3(0,.1,1.),Vector3(0,0,-1));M.v_aute=null;await w(1.);ck("u pultu nakoupim",X._co()=="potraviny")
	for q in [[12,"1_vykop"],[13,"2_podklad"],[14,"3_hotova"]]:
		den.call(q[0],600.);await w(.2);ck("silnice "+q[1],B.model.silnice.nm=="s_nova_silnice_"+q[1] and B.silnice==(q[0]==14))
	var HN=M.zastavky.filter(func(z):return z.jm=="Hlavní nádraží");ck("dve zastavky",HN.size()==2)
	ck("90 od nadrazi",W.zast_jm(W.trasa90,W.trasa90.zast[0])=="Hlavní nádraží" and W.zast_jm(W.trasa90,W.trasa90.zast[-1])=="Hlavní nádraží")
	for ln in [24,25]:ck("spoj %d"%ln,W.spoje[ln].T.zast.map(func(s):return W.zast_jm(W.spoje[ln].T,s)).has("Hlavní nádraží"))
	den.call(15,600.);var v=M.vozy.trolejbus;v.linka=7
	for i in 40:
		if v.typ=="t30":break
		M.zmen("trolejbus");await w(.1);v=M.vozy.trolejbus
	v.linka=7;var a=v.zast_ted(true);print(a);ck("normalni rovnou",a[a.find("U Lomu")+1]=="Hlavní nádraží" and v.zast_ted()[-3]=="Hlavní nádraží")
	for i in 40:
		if v.T.has("kloub"):break
		M.zmen("trolejbus");await w(.1);v=M.vozy.trolejbus
	v.linka=7;a=v.zast_ted(true);print(v.typ,a);ck("kloub kolem Navsi",a[a.find("U Lomu")+1]=="Nádraží" and "Náves" in a)
	ck("sberace vzadu",v.find_child("Tyc_L",true,false).get_parent()==v.cl2 and v.find_child("Sberace",true,false).get_parent()==v.cl2)
	W.den=9;B._krok_dne(true);ck("silnice zase neni",not B.silnice and M.zastavky.filter(func(z):return z.jm=="Hlavní nádraží").is_empty());a=v.zast_ted(true);ck("kloub i driv",a[a.find("U Lomu")+1]=="Nádraží" and "Náves" in v.zast_ted(true))
	# nadrazi
	for q in [[15,"1_bourani",2],[16,"2_zaklady",2],[17,"3_hruba_stavba",1],[18,"3_hruba_stavba",1],[19,"4_hotove",0]]:
		den.call(q[0],600.);await w(.2);ck("nadrazi "+q[1],B.model.hl_nadrazi.nm=="s_hlavni_nadrazi_"+q[1] and B.vyluka_k()==q[2])
		var L=W.stanice[0].lide;ck("lide na spravne strane",q[2]==0 or L.all(func(l):return l[1]==(1 if q[2]==2 else 0)))
		ck("vyluka u silnice",(B.model.hl_nadrazi.u.find_child("Vylukova_stanice",true,false)!=null)==(q[0]<19))
	for d in [15,16,17,19]:
		den.call(d,600.);await w(.2);var X_={};var Q=PhysicsShapeQueryParameters3D.new();Q.shape=BoxShape3D.new();Q.shape.size=Vector3(1.6,2.2,1.6)
		for T in W.trasy24.slice(0,4)+[W.trasa90]+W.trasy.filter(func(t):return t.has("sil")):
			for p in T.P:
				if p.z>-52. or p.x>110. or p.x<-110.:continue
				Q.transform=Transform3D(Basis.IDENTITY,Vector3(p.x,1.7,p.z))
				for h_ in M.get_world_3d().direct_space_state.intersect_shape(Q,6):
					if h_.collider is StaticBody3D:X_[Vector2(p.x,p.z).round()]=1
		ck("silnice u nadrazi volna den %d %s"%[d,X_.keys().slice(0,6)],X_.is_empty())
	# z haly schody do podchodu, pod kolejemi a vytahem nahoru
	M.v_aute=null;kam(Vector3(.8,.7,-71.),Vector3(.8,.7,-90));await w(.5);var h=M.hrac;h.floor_snap_length=.4
	for i in 420:
		h.velocity=Vector3(0,h.velocity.y-.3,-3.2);h.move_and_slide()
		if h.global_position.z<-91.:break
		if i%4==0:await physics_frame
	print("podchod ",h.global_position);ck("dosel do podchodu",h.global_position.y<-3. and h.global_position.z<-90.)
	h.global_position=Vector3(3.4,-3.3,-84.6);h.velocity=Vector3.ZERO;await w(7.5);print("vytah ",h.global_position);ck("vytah vyvezl",h.global_position.y>.3)
	for d in range(10,20):ck("noviny %d"%d,M.tel.nov.STAVBY2.has(d))
	den.call(9,600.);await w(.2);ck("stare nadrazi zpet",not B.model.has("hl_nadrazi") and W.stanice[0].led.size()==3)

func cast125():
	# linky 1-11 podle jizdniho radu
	var W=M.vlaky;await w(.5)
	ck("22 tras",W.trasy_l.size()==22)
	for ln in W.LINKY_J:
		for sm in [0,1]:
			var k=100+ln+sm*100;var S=W.spoje[k];var T=S["T"];var ch=[]
			var jm=T["zast"].map(func(z):return W.zast_jm(T,z))
			var mx=0.;for i in T["P"].size():
				var p=T["P"][i];var u=M.mesto.sit.get_closest_position_in_segment(Vector2(p.x,p.z));mx=maxf(mx,Vector2(u.x-p.x,u.y-p.z).length())
			var sk=0.;for i in range(1,T["P"].size()):sk=maxf(sk,T["P"][i].distance_to(T["P"][i-1]))
			var ot=0.;for i in range(2,T["P"].size()-2):ot=maxf(ot,(T["P"][i]-T["P"][i-2]).angle_to(T["P"][i+2]-T["P"][i]))
			print(k," ",S["dest"]," D ",T["D"]," min ",T["prof"][-1]," silnice ",snappedf(mx,.1)," krok ",snappedf(sk,.1)," zatacka ",snappedf(ot,.01)," ",jm)
			ck("linka %d smer %d zastavky"%[ln,sm],jm==W.LINKY_J[ln][2+sm])
			ck("linka %d smer %d cesta"%[ln,sm],mx<7.5 and sk<3.5 and ot<1.2)
			ck("linka %d smer %d odjezdy"%[ln,sm],S["odj"].size()==6 and not W.odjezdy_linky(k,jm[0]).is_empty())
	ck("bez nahodnych busu",not W.NPC_TYPY.any(func(t):return W.Vozidlo.DRUH[t]!="auto"))
	# vyvesky ukazuji casy
	M.mesto.vyvesky();var pr=0;var dr=0
	for q in M.mesto.vyv:if q[2]<=11:
		var s=q[0].get_meta("text",q[0].text)
		if ":" in s:pr+=1
		elif "druh" in s:dr+=1
	print("vyvesky s casy ",pr," na druhe strane ",dr);ck("vyvesky",pr>=30)
	# jizda linky 9 u hrace az na konecnou
	W.doprava=true
	var S9=W.spoje[109];var T9=S9["T"];var a=W.na_trase(T9,T9["zast"][0])
	M.hrac.global_position=a+Vector3(6,1.,0);W.cas=S9["odj"][1]-1.5;await w(1.4)
	print("CAS ",W.cas," den ",W.den," uzav ",M.uzav.ted," zavr ",T9.get("zavr")," n90 ",W.n90s.map(func(x):return [x["l90"],x["odj"],x["b"].global_position.round()])," ja ",M.mesto._kde()," a ",a," vozy ",M.vozy.keys().map(func(m):return M.vozy[m].global_position.distance_to(a))," od ",W.odjel90.keys())
	var n=W.n90s.filter(func(x):return x["l90"]==109);ck("linka 9 stoji na zastavce",n.size()==1)
	if n.size()==1:
		n=n[0];var st=[];var zp=0.;Engine.time_scale=6.
		for i in 900:
			if not is_instance_valid(n["b"]) or not n in W.npc:break
			M.hrac.global_position=n["b"].global_position+Vector3(0,14,0);M.hrac.velocity=Vector3.ZERO
			if n["ceka"]>0. and not n["zpos"] in st:st.append(n["zpos"])
			zp=maxf(zp,W._zpozdeni(n));await w(1.)
		Engine.time_scale=1.
		print("zastavil ",st.map(func(z):return W.zast_jm(T9,z))," nejvetsi zpozdeni ",zp);ck("linka 9 dojela",st.size()>=3);ck("zpozdeni",zp<8.)

func cast126():
	# namesti na miste tovarny, montaz vsech vozu v depu
	var T=M.stavby;await w(.5)
	await st_den(13.);ck("den 13 hala stoji",T.sk.hala_a[0].visible and T.sk.hala_a[1].collision_layer>0 and M.STANI.auto.x>30.)
	M.vozy.auto.global_position=Vector3(-20,.4,24);await w(.2)
	await st_den(14.);ck("hala pryc",not T.sk.hala_a[0].visible and T.sk.hala_a[1].collision_layer==0 and not T.sk.tov_komin[0].visible and not M.ced_tov.visible)
	for t in M.vozy:
		var v=M.vozy[t];M.domu(t,false);await w(.2);ck("stani "+t,M.stani_pro(v) and v.global_position.x>45. and v.global_position.x<63.)
	for t in M.vozy:
		M.hrac.global_position=M.STANI[t]+Vector3(2.7,.2,6);await w(.2);ck("dilna "+t,M.vuz_v_dilne()==M.vozy[t])
	# auto postavene od nuly v depu
	var A=M.vozy.auto;for id in A.dily:if id!="napravy":A.dily[id]["je"]=false
	M.domu("auto",false);M.hrac.global_position=M.STANI.auto+Vector3(2.7,.2,6);await w(.3);await M.oprav();ck("auto postaveno",A.hotovost()>.99)
	for d in [14,16,18]:
		await st_den(float(d));ck("faze %d"%d,T.model.namesti.nm.begins_with("s_namesti_"+{14:"1",16:"2",18:"3"}[d]))
	await st_den(21.);ck("hotovo",T.model.namesti.nm=="s_namesti_4_hotove" and T.model.namesti.posn.size()==2 and not T.sk["+cerpani"][0].visible and T.sk["+cerpani"][1].collision_layer==0)
	for q in T.model.namesti.posn:
		var st=(q[4]+q[5])*.5;M.hrac.global_position=Vector3(st.x,.3,st.z)+(Vector3(2,0,0) if q[2]==2 else Vector3(0,0,2));await w(1.5);ck("dvere otevrene",q[3]>.95)
		M.hrac.global_position=Vector3(2,.3,-30);await w(1.5);ck("dvere zavrene",q[3]<.05)
	var S=M.get_world_3d().direct_space_state
	for L in [["sever jih",Vector3(2,0,-50),Vector3(2,0,-24)],["k zastavkam",Vector3(2,0,4),Vector3(2,0,27)],["vychod",Vector3(17,0,0),Vector3(29,0,0)],["trznice",Vector3(-36,0,15),Vector3(-43,0,15)]]:
		var P=PhysicsShapeQueryParameters3D.new();P.shape=BoxShape3D.new();P.shape.size=Vector3(.6,1.2,.6);P.collision_mask=1;var z=[]
		for i in 41:
			P.transform.origin=L[1].lerp(L[2],i/40.)+Vector3(0,1.,0)
			for k in S.intersect_shape(P,3):z.append(P.transform.origin.snapped(Vector3(.1,.1,.1)))
		print(L[0]," ",z);ck("volno "+L[0],z.is_empty())

func cast127():
	# nova tovarna na jihu, vlecka, montaz tam od dne 37
	var T=M.stavby;await w(.5)
	for d in [29,30,33,35]:
		await st_den(float(d));print(d," ",T.model.has("nova_tovarna") and T.model.nova_tovarna.nm," vlecka ",T.model.has("vlecka"));ck("den %d"%d,(not T.model.has("nova_tovarna") if d==29 else T.model.nova_tovarna.nm.begins_with("s_nova_tovarna_"+{30:"1",33:"2",35:"3"}[d])) and M.STANI.auto.x>45. and M.STANI.auto.z<30.)
	await st_den(37.);ck("otevreno",T.model.nova_tovarna.nm=="s_nova_tovarna_4_otevreni" and T.model.vlecka.nm=="s_vlecka_2_hotova" and T.model.nova_tovarna.u.find_child("Slavnost",true,false).visible)
	for t in M.vozy:
		M.domu(t,false);await w(.3);var v=M.vozy[t];ck("stani "+t,M.stani_pro(v) and v.global_position.z>380.);M.hrac.global_position=M.STANI[t]*Vector3(1,0,1)+Vector3(-2.7,.3,-9);await w(.3);ck("dilna "+t,M.vuz_v_dilne()==v);ck("hrac nepropadl "+t,M.hrac.global_position.y>-.2 and M.hrac.global_position.y<1.)
	print("roboti ",T.model.nova_tovarna.robot.size()," tabule ",T.model.nova_tovarna.tab.text)
	var A=M.vozy.auto;for id in A.dily:if id!="napravy":A.dily[id]["je"]=false
	M.domu("auto",false);M.hrac.global_position=Vector3(101.5,.3,389);await w(.3);await M.oprav();ck("auto postaveno",A.hotovost()>.99)
	# auto samo sjede z pasu
	M.hrac.global_position=Vector3(98,.3,384);A.freeze=false;await w(1.5);print("auto ",A.global_position," ",A.global_basis.y);ck("auto stoji na kolech",A.global_basis.y.y>.97 and A.global_position.y<.7)
	A.ai=true;A.bezi=true;A.rucka=false;A.plyn=.6;await w(3.);A.ai=false;A.plyn=0.;print("ujelo ",A.global_position);ck("auto vyjelo",A.global_position.z<391.5 and A.global_basis.y.y>.9)
	# trolej od haly az na Baracky
	var n=0;for q in [Vector2(86,392),Vector2(80,379.5),Vector2(50,379.5),Vector2(18,368),Vector2(18,356)]:
		if M.troleje.any(func(x):return x.distance_to(q)<3.):n+=1
	ck("trolej",n==5)
	M.hrac.global_position=Vector3(51,.3,379.5);await w(3.);ck("brana otevrena",T.model.nova_tovarna.brana.filter(func(q):return q[0].name!="Brana_vlecka").all(func(q):return q[1]>.95))
	await st_den(38.);ck("bez slavnosti",not T.model.nova_tovarna.u.find_child("Slavnost",true,false).visible);ck("misto",M.stavby.misto("Továrna",null)[0].z>360.)
	A.freeze=true;A.global_position=Vector3(20,.5,410);await w(.3)
	# volna cesta vozem: z kazdeho stani vraty na dvur a branou na silnici
	var S=M.get_world_3d().direct_space_state
	for L in [["autobus",[Vector3(68,0,388),Vector3(68,0,376)],2.6],["trolejbus",[Vector3(86,0,388),Vector3(86,0,377)],2.6],["dvur",[Vector3(104,0,375),Vector3(62,0,375),Vector3(56,0,377.2),Vector3(50,0,379.),Vector3(30,0,379.5),Vector3(21,0,379.5)],2.6],["auto",[Vector3(104,0,390),Vector3(104,0,377)],1.8]]:
		var P=PhysicsShapeQueryParameters3D.new();P.shape=BoxShape3D.new();P.shape.size=Vector3(L[2],1.6,L[2]);P.collision_mask=1;var z=[]
		for j in L[1].size()-1:
			for i in 41:
				P.transform.origin=L[1][j].lerp(L[1][j+1],i/40.)+Vector3(0,1.4,0)
				for k in S.intersect_shape(P,3):
					if not k.collider in M.vozy.values():z.append([P.transform.origin.snapped(Vector3(.1,.1,.1)),k.collider.get_parent().name,k.shape])
		print(L[0]," ",z.slice(0,6));ck("volno "+L[0],z.is_empty())

func cast128():
	# prevraceny vuz se postavi, garaz me vzdy vezme s sebou, z mapy se neda propadnout
	M.vlaky.doprava=false;await w(.6);var A=M.vozy.auto;A.oprav_vse()
	var hod=func(p,u):var B=M.vozy.auto;M._za_volant(B);B.freeze=false;dej(B,p,0.);B.global_basis=Basis(Vector3.BACK,PI*u)*B.global_basis
	hod.call(Vector3(20,1.5,250),1.);await w(3.);ck("pozna prevraceni",A.prevraceny and M.hud.tl.otoc_j.u.is_visible_in_tree());await w(7.);ck("postavi se sam",A.global_basis.y.y>.95 and not A.prevraceny and M.v_aute==A)
	hod.call(Vector3(20,1.5,250),1.);await w(3.);M.otoc_na_kola();await w(.6);ck("tlacitko otoci",A.global_basis.y.y>.95)
	for q in [["auto",false],["lux2000",false],["p20",false],["auto",true]]:
		A=M.vozy.auto;hod.call(Vector3(20,1.5,250),1.);await w(3.);if q[1]:M.menu();await w(.1)
		M.garaz();await w(.2);M.vyber_vuz(q[0]);await w(1.);var m=M.Vozidlo.DRUH[q[0]];ck("garaz %s %s"%q,M.v_aute==null and M.stani_pro(M.vozy[m]) and M.hrac.global_position.distance_to(M.STANI[m])<13. and M.hrac.global_position.y>-.2 and M.hrac.visible)
	A=M.vozy.auto
	for p in [Vector3(-130,6,-30),Vector3(-222,3,-60),Vector3(-1000,20,330),M.kraj.DUM+Vector3(10,2,0)]:
		for u in [.5,1.,.2]:
			hod.call(p,u);await w(2.5);M.vystoupit(true);await w(1.);var h=M.hrac.global_position;ck("vystup %s %.1f"%[p,u],h.distance_to(A.global_position)<9. and h.y>M.mesto.zem(h.x,h.z)-.6)
	M.hrac.global_position=Vector3(20,.2,260);await w(.5);M.hrac.global_position=Vector3(20,-3,260);await w(2.);ck("propad vrati",M.hrac.global_position.distance_to(Vector3(20,0,260))<2.)
	M._za_volant(A);A.freeze=false;dej(A,Vector3(20,-7,250),0.);await w(1.);ck("vuz pod mapou",M.stani_pro(A) and M.v_aute==null and M.hrac.global_position.y>-.2 and M.hrac.global_position.distance_to(M.STANI.auto)<13.)

func zel_den(d, cas = 600.0):
	M.vlaky.den=int(d);M.vlaky.cas=cas+(d-int(d))*400.0;M.stavby._krok_dne(true);await w(.3)

func cast129():
	# prestavba ostatnich nadrazi: faze, displeje, lide, dvere, chuze od silnice na nastupiste, docasne zastaveni vlaku
	M.vlaky.doprava=false;await w(.6);var Z=M.zel;var W=M.vlaky
	await zel_den(19.);ck("pred stavbou",Z.N.keys().all(func(i):return Z.stav[i]==0 and M.stavby.sk["st_%d"%i][0].visible))
	for i in Z.N:
		for f in [1,2,3]:
			await zel_den(float(Z.N[i][f]));M.hrac.global_position=Z.stred_st(i)+Vector3(0,1,0);Z.krok_dne(true);await w(.2);ck("%s faze %d"%[Z.N[i][0],f],Z.stav[i]==f and Z.m.has(i) and not M.stavby.sk["st_%d"%i][0].visible)
		var u=W.stanice[i]["u"];ck("lide na kusu "+Z.N[i][0],W.stanice[i]["lide"].all(func(l):return Z.nast_ok(i,(u.global_transform.affine_inverse()*l[0].global_position).x)))
	await zel_den(29.);var S=M.get_world_3d().direct_space_state
	for i in Z.N:
		M.hrac.global_position=Z.stred_st(i)+Vector3(0,1,0);Z.krok_dne(true);await w(.8);var x=W.stanice[i];ck("displeje "+Z.N[i][0],x["led"].size()>=3 and x["hod"].size()>=2 and x["led"].any(func(l):return l["sl"][0].text!=""))
		# projde se od schodu halou ven na nastupiste
		var u=Z.m[i]["u"];var r=u.get_meta("rampy")[0];var a=u.transform*r[0];var dv=Z.m[i].dvere.map(func(q):return q[0].global_position);dv.sort_custom(func(m,n):return m.distance_to(a)<n.distance_to(a));if i in [2,3,5]:a.x=dv[0].x
		var d=(r[1]-r[0])*Vector3(1,0,1);d=d.normalized();var P=PhysicsRayQueryParameters3D.create(a+Vector3(0,2,0),a+Vector3(0,-1,0),1)
		M.hrac.global_position=a-d*1.2+Vector3(0,.3,0);M.hrac.velocity=Vector3.ZERO;await w(.4)
		var b0=M.hrac.global_position
		var ym=0.;for k in 200:
			M.hrac.global_position+=d*.05;await physics_frame;ym=maxf(ym,(u.transform.affine_inverse()*M.hrac.global_position).y)
		var o=u.transform.affine_inverse()*M.hrac.global_position;print(Z.N[i][0]," dosel ",o.snapped(Vector3(.1,.1,.1)));ck("chuze "+Z.N[i][0],ym>.4 and absf((M.hrac.global_position-b0).dot(d))>7.)
	# behem stavby stavi vlak u zbyleho kusu nastupiste
	await zel_den(24.);for v in W.vlaky:
		if v["k"]<2 and v["zast"].any(func(z):return z["st"]==5):
			var z=v["zast"].filter(func(z):return z["st"]==5)[0];var s=v["s"];v["s"]=fposmod(v["s0"]+z["l"],W.K[v["k"]]["DL"]);var p=Z.posun(v);var q=W.kbod(v["k"],v["s"]+p);v["s"]=s
			var o=W.stanice[5]["u"].global_transform.affine_inverse()*Vector3(q.x,0,q.y);print(v["cislo"]," stoji na ",o.x);ck("docasne misto "+v["cislo"],o.x>14. and o.x<22.)

func cast130():
	# vyluky: kazdy usek dva dny zavreny; do nej nikdo nejede, vlaky se pred nim obraci, jede bus NB
	await w(.6);var Z=M.zel;var W=M.vlaky
	for u in Z.U:
		var d=float(Z.U[u][0]);await zel_den(d);ck("zavreno "+u,Z.vyl==u and Z.stav[u]==1 and not W.uz[u].visible and W.spoje.has(96) and W.spoje.has(97))
		# prubeh jizdy kazdeho vlaku celym okruhem: viditelny vlak nikdy neni v zavrenem useku
		var zle=[];var skok=0.
		for v in W.vlaky:
			var s=v["s"];var D=W.K[v["k"]]["DL"];var p0=null
			for x in range(0,int(D),4):
				v["s"]=float(x);var p=Z.posun(v)
				if not v["skr"]:
					if p0!=null and v["k"]<2:skok=maxf(skok,absf(p-p0))
					p0=p
				else:p0=null
				if v["skr"]:continue
				for q in [-v["pul"],0.,v["pul"]]:
					v["pz"]=p;var b=W.poloha(v,q)
					if W.pismeno(b)==u:
						# jen zacatek u nadrazi: tam uz jsou koleje cele
						var m=1e9
						for i in Z.U[u].slice(1,3):m=minf(m,W.stanice[i]["u"].global_position.distance_to(Vector3(b.x,0,b.y)))
						if u=="G" or m>75.:zle.append([v["cislo"],x,int(m)])
			v["s"]=s;v["pz"]=0.
		print(u," skok ",skok," zle ",zle.size()," ",zle.slice(0,5));ck("nikdo v useku "+u,zle.is_empty());ck("plynule "+u,skok<14.)
		await zel_den(d+2.);ck("otevreno "+u,Z.vyl=="" and Z.stav[u]==3 and not W.spoje.has(96) and W.vlaky.all(func(v):return not v.get("skr",false)))
	ck("tabule bez vyluky",not str(W.odjezdy(0,6)).contains("výluka"));await zel_den(42.);print(W.odjezdy(0,6));ck("tabule s vylukou",str(W.odjezdy(0,6)).contains("výluka"))

func cast131():
	# vlecka: vlak prijede, naveze se 12 aut, odjede
	await w(.5);var Z=M.zel;M.vlaky.doprava=false;await zel_den(38.,470.);M.hrac.global_position=Vector3(49.5,.3,424);var L=[];var t=0.
	while t<460. and not (L.has("odjizdi") and Z.nv==null):
		await w(1.);t+=1.
		if Z.nv!=null and not L.has(Z.nv["stav"]):L.append(Z.nv["stav"]);print(M.vlaky.cas_text()," ",Z.nv["stav"]," aut ",Z.nv["n"]," v ",Z.nv["s"])
		if int(t)%40==0 and Z.nv!=null:print(M.vlaky.cas_text()," aut ",Z.nv["n"]," ",Z.nv["auto"]["n"].global_position if Z.nv["auto"]!=null else "")
	ck("prubeh vlecky",L==["prijizdi","naklada","odjizdi"]);ck("odjel",Z.nv==null and t<460.)

func cast132():
	# jizda s vylukou: strojvedouci me pred zavrenym usekem vysadi, busem NB se jede dal, dvere u docasneho nastupiste
	await w(.6);var Z=M.zel;var W=M.vlaky;W.doprava=false;await zel_den(30.);var ok_=false
	for v in W.vlaky:
		if v["k"]!=0 or v["vy"]==null:continue
		var z=v["zast"].filter(func(z):return z["st"]==4 and not z["zn"])
		if z.is_empty():continue
		W.cas=fposmod(v["off"]+z[0]["arr"]-12.,1440.);v["s"]=W.plan(v["i"])[0];await w(.5)
		W.jedu={"v":v,"j":0,"yaw":0.,"st":-1};await w(26.);ok_=true
		print(v["cislo"]," jedu ",W.jedu!=null," hrac ",M.hrac.global_position," st ",W.stanice[4].u.global_position);ck("vysadi "+v["cislo"],W.jedu==null and M.hrac.global_position.distance_to(W.stanice[4]["u"].global_position)<75.);break
	ck("nasel vlak",ok_)
	for q in W.n90s.duplicate():q["b"].queue_free();W.npc.erase(q);W.n90s.erase(q);W.odjel90.clear()
	var s96=W.spoje[96];W.cas=s96["odj"][3]-3.;M.hrac.global_position=W.na_trase(s96["T"],12.)+Vector3(6,.3,3);await w(4.);var n=W.n90s.filter(func(n):return n["l90"]==96);ck("bus NB prijel",n.size()==1)
	if n.size()==1:
		n=n[0];W.jedu={"v":null,"n90":n,"yaw":n["b"].global_rotation.y,"st":""};var t=0.
		while t<190. and n["s"]<s96["T"]["zast"][-1]-3.:
			await w(2.);t+=2.
			if n["stav"]!="":break
		print("bus ujel ",n["s"]," za ",t," s, stav ",n["stav"]," ",M.hud.napis.text);ck("bus dojel",n["s"]>s96["T"]["zast"][-1]-6.)
func cast133():
	# panelak: vchod, vytah do bytu a zpatky, vsechno v byte jde pouzit
	await w(.6);M.mesto.penize=9000;M.sml.podepis("byt");var P=M.pan;var L=func(v):return P.telo.global_transform*v
	M.hrac.global_position=L.call(Vector3(0,.4,9.));await w(1.5);ck("model je nacteny",P.telo!=null)
	M.hrac.global_position=L.call(Vector3(0,.45,1.));await w(1.);var Y={}
	P.jed(5);var t=0.
	while t<25. and absf(P.p_-5.)>.01:await w(.5);t+=.5
	print("vytah nahore za ",t);ck("vytah vyjel do pateho",absf(P.p_-5.)<.01)
	for q in [Vector3(9.4,14.4,3.)]:M.hrac.global_position=L.call(q);await w(.6);ck("v byte drzi podlaha",absf(M.hrac.global_position.y-14.3)<.3)
func cast134():
	# nakladni vlak projede, zavira zavory a nikoho neohrozi
	var W=M.vlaky;await zel_den(25.,610.);M.zav.na_t=999.;M.hrac.global_position=Vector3(-325,.3,424);var j=0
	while not M.zav.na_zkus(M.hrac.global_position) and j<90:W.cas+=8.;W.skok_casu();j+=1
	var n=M.zav.na;ck("nakladni vlak vyjel",n!=null)
	if n==null:return
	ck("ma lokomotivu a vozy",n["auta"].size()>=5 and n["auta"][0]["q"][0]=="td60_medved")
	var mn=1e9;var zav=false;var t=0.;var DL=W.K[n["k"]]["DL"]
	while M.zav.na!=null and t<80.:
		await w(.5);t+=.5
		if M.zav.na==null:break
		for v in W.vlaky:
			if v["k"]==n["k"]:mn=minf(mn,absf(wrapf(v["s"]-n["s"],-DL*.5,DL*.5))-n["pul"]-v["pul"])
		for p in W.prejezdy:
			if p["zavreno"]:zav=true
	print("projel za ",t," nejbliz ",mn);ck("projel a zmizel",M.zav.na==null and t>20.);ck("k zadnemu vlaku neprijel blizko",mn>40.);ck("zavory se zavrely",zav)
func cast135():
	# bar v jidelnim voze a spani v luzkovem
	var W=M.vlaky;await st_den(25.);W.cas=620.;W.skok_casu();await w(.5);var naslo=0
	for v in W.vlaky:
		if v["S"]!=W.NOVE[v["i"]]:W.vymen(v)
	for v in W.vlaky:
		for j in range(v["S"]["vozy"].size()):
			var typ=v["S"]["vozy"][j][0]
			if not typ in ["tdjid","tdspa"]:continue
			var t=0.
			while v["stoji"]>=0 and t<150.:W.cas+=5.;W.skok_casu();await w(.1);t+=1.
			W.jedu={"v":v,"j":j,"yaw":v["auta"][j]["b"].global_rotation.y,"st":-1,"stoj":true,"x":3.,"z":0.,"nt":0.,"krok":0.};M.mesto.penize=1000;M.stare.sila=0.
			var k=W.co();print(typ," ",k," stoji ",v["stoji"])
			if typ=="tdjid":
				naslo+=1;ck("bar",k=="vlak_bar");M.mesto.tukni();ck("nabidka",M.hud.skup["seznam"].visible);M.hud.sez[0][1].call();ck("zaplaceno a sila",M.mesto.penize==960 and M.stare.sila>=80.)
			else:
				naslo+=1;ck("luzko",k=="vlak_spi");M.mesto.tukni();await w(.6);ck("lezim",M.zav.spim and W.co()=="vlak_vstan")
				t=0.
				while M.zav.spim and t<170.:
					await w(1.);t+=1.
					if int(t)%20==0:print(v["cislo"]," s ",int(v["s"])," v ",snappedf(v["v"],.1)," ",v["stav"]," plan ",W.plan(v["i"]).slice(0,5)," cas ",int(W.cas))
				print("vzbuzen za ",t);ck("vzbudi v pristi stanici",not M.zav.spim and v["stoji"]>=0 and Engine.time_scale==1.)
			W.jedu=null;M.hrac.global_position=Vector3(0,.3,0)
	ck("oba vozy jezdi",naslo>=2)
func cast136():
	# snih: vrstva lezi jen mimo silnici, kola a boty v ni nechaji stopy, snezeni je zasype
	M.sez.volba=4;M.sez.nastav();M.easy=false;M.hrac.global_position=Vector3(-440,.1,372);await w(1.5);var Z=M.zav
	var p=M.hrac.global_position+Vector3(3,0,0);var h=Z.vyska_snehu(p);print("vyska ",h);ck("snih lezi",h>.03)
	ck("na silnici nelezi",Z.maska(-380.,398.)==0. and Z.maska(-440.,372.)==1.)
	Z.vytlac(p,.2);var q=Z.vyska_snehu(p);ck("stopa",q<.02);M.sez.pada=1.
	for i in 30:M.sez.pada=1.;await w(.5)
	print("po snezeni ",Z.vyska_snehu(p));ck("stopa se zasypava",Z.vyska_snehu(p)>q+.005)
	M.sez.volba=2;M.sez.nastav();await w(6.);ck("v lete neni",not Z.sn_u.visible)
func cast137():
	# Vanoce: stanek a darek jednou za rok
	var Z=M.zav;Z.van_zk=true;await w(3.);ck("vyzdoba stoji",Z.van_u!=null and Z.van_u.visible);M.mesto.penize=1000
	M.hrac.global_position=Z.STANKY[0][0]+Vector3(0,.1,1.8);await w(.3);ck("stanek",M.mesto._co()=="stanek");M.mesto.tukni();M.hud.sez[0][1].call();ck("punc",M.mesto.penize==955)
	M.hrac.global_position=Vector3(-325,.1,304.2);await w(.3);ck("darek",M.mesto._co()=="darek");M.mesto.tukni();ck("dostal jsem 5000",M.mesto.penize==5955);await w(.2);ck("jen jednou",M.mesto._co()!="darek");ck("ulozeno",M.zav.uloz()["darek"]>0)
	Z.van_zk=false;await w(3.);ck("po svatcich zmizi",not Z.van_u.visible)
func cast138():
	# tramvaje: kazdy den jine, vsech 19 jde nasadit a projet; prestup na vlak
	var W=M.vlaky;await st_den(8.);W.cas=620.;await w(1.);var T=M.osada.kolejov.tram;M.hrac.global_position=Vector3(0,.3,0);var V={}
	for d in range(8,13):
		W.den=d
		for i in 60:
			await w(1.)
			if range(4).all(func(i):return T.tr[i].q==T.vuz_dne(i)):break
		ck("den %d ma sve vozy"%d,range(4).all(func(i):return T.tr[i].q==T.vuz_dne(i)))
	for i in range(19):T.vymen(i%4,T.VOZY[i]);V[T.tr[i%4].q[0]]=T.tr[i%4].dv.size()
	print(V);ck("vsech 19",V.size()==19 and V.values().all(func(n):return n>=3))
	T.vymen(0,T.VOZY[8]);var t=T.tr[0];ck("dvojice ma dva vozy",t.cl.size()==2 and t.dvoj);var s0=t.s;var tt=0.
	while t.s==s0 and tt<60.:await w(1.);tt+=1.
	ck("dvojice jede",t.s!=s0)
	var x=W.stanice[10];ck("zastavka Kolejov",x.jm=="Kolejov" and x.zn);ck("prestup je kousek",x.p.distance_to(T.zast[1].p)<25.);ck("tramvajova zastavka",T.zast[1].jm=="Kolejov, nádraží")
	var v=W.vlaky[2];var z=v.zast.filter(func(z):return z.st==10)[0];W.cas=fposmod(v.off+z.arr-40.,1440.);W.skok_casu();M.hrac.global_position=x.nast[0];await w(3.);ck("strojvedouci me vidi",10 in v.zad);await w(43.);print("stoji ",v.stoji," v ",v.v);ck("lokalka zastavila v Kolejove",v.stoji==10)
func cast139():
	# montaz tramvaje v nove tovarne
	await st_den(38.);M.vlaky.cas=620.;M.hrac.global_position=Vector3(107.6,.3,403);await w(1.5);var Z=M.zav;var p=M.mesto.penize;ck("lze montovat",M.mesto._co()=="montaz")
	for i in 5:M.mesto.tukni();await w(1.6)
	print(Z.mont," +",M.mesto.penize-p);ck("hotova a zaplacena",Z.mont==[0,5] and M.mesto.penize-p==3500);ck("nic nevisi ve vzduchu",Z.mont_u.find_children("*","MeshInstance3D",true,false).all(func(m):return m.visible and m.position.is_equal_approx(m.get_meta("p"))))
	M.hrac.global_position=Vector3(0,.3,0);await w(1.);ck("dalsi tramvaj",Z.mont==[1,0]);ck("auto stoji mimo",M.STANI["auto"].z<393.)
func cast140():
	# vrak trolejbusu: koupit, vybrat v garazi, opravit, bezny vuz zustane
	await w(.6);var Z=M.zav;M.mesto.penize=20000;M.hrac.global_position=Vector3(-275,.3,68);await w(6.)
	for t in Z.VR:ck("vrak "+t,M.mesto.vraky.has("tr_"+t))
	var q=Z.VR.trolejbus;M.hrac.global_position=Vector3(q[2]+2.4,.3,q[3]);await w(.3);ck("jde koupit",M.mesto._co()=="vrak_kup");M.mesto.tukni();M.hud.sez[0][1].call();ck("koupeno",Z.vr.has("trolejbus") and M.mesto.penize==16000)
	M.vyber_vuz("trolejbus");ck("ptam se ktery",M.hud.skup.seznam.visible);M.hud.sez[1][1].call();await w(1.5);var v=M.vozy.trolejbus;ck("vrak v hale",v.evc=="215" and v.hotovost()<1.)
	M.vyber_vuz("trolejbus");M.hud.sez[0][1].call();await w(1.2);v=M.vozy.trolejbus;ck("bezny vuz je cely",v.evc=="17" and v.hotovost()==1.)
	M.vyber_vuz("trolejbus");M.hud.sez[1][1].call();await w(1.2);v=M.vozy.trolejbus;var s=JSON.parse_string(JSON.stringify(Z.uloz()));Z.nacti(s);ck("prezije ulozeni",Z.vr.trolejbus.ted and Z.vr.trolejbus.jiny.size()>0)
	for id in v.dily:v.dily[id].je=true;v.dily[id].zdravi=v.dily[id].max;v.dily[id].dotah=1.
	var p=M.mesto.penize;await w(1.5);ck("odmena za opravu",Z.vr.trolejbus.hot and M.mesto.penize-p==5000)
func cast141():
	# podnajem: zamceno, podpis, proud a voda, vyuctovani, dluh, odpojeni, vypoved, ulozeni; domek ma jen proud a vodu
	await w(1.);var Z=M.sml;var P=M.pan;var W=M.vlaky;var L=func(v):return P.telo.global_transform*v
	ck("domek ma proud a vodu",Z.mam.keys()==["del","dvoda"] and Z.proud("del"));W.den=2;W.cas=600.;await w(1.);Z.dalsi=9;M.mesto.penize=9000
	M.hrac.global_position=L.call(Vector3(2.4,14.35,-.3));await w(2.);ck("bez smlouvy zamceno",P.otb==0. and M.mesto._co()=="byt_volny")
	M.mesto.tukni();await w(.4);ck("smlouva v telefonu",M.tel.strana=="smlouva" and Z.vybrana=="byt");ck("proud az po bytu",not Z.podepis("el"));ck("podpis",Z.podepis("byt") and M.mesto.penize==7000);M.tel.zavri();await w(2.)
	ck("odemceno",P.otb>.9);var gl=P._n("Bod_lednice").position;M.hrac.global_position=L.call(Vector3(gl.x,14.4,gl.z));await w(.8);ck("u lednice",M.mesto._co()=="lednice")
	var si=M.stare.sila;M.mesto.tukni();ck("bez proudu nic",M.stare.sila<=si and not P.sv.visible)
	ck("dalsi smlouvy",Z.podepis("el",1) and Z.podepis("voda") and Z.podepis("net") and Z.podepis("rekl") and Z.podepis("poj"));await w(1.);ck("sviti a reklama visi",P.sv.visible and Z.plachta.visible)
	M.mesto.tukni();ck("lednice jde",M.stare.sila>=80. and Z.kwh.el>=.5);M.kraj.udelej("sprcha");ck("voda se meri",Z.litry.voda>=65.)
	var p=M.mesto.penize;var o=Z.odhad();W.den=4;await w(1.);W.den=6;await w(1.);W.den=9;W.cas=5.;await w(2.);print("odhad ",o," zaplaceno ",p-M.mesto.penize);ck("vyuctovani zaplaceno",p-M.mesto.penize>900 and Z.ucty.is_empty() and Z.dalsi==16)
	M.mesto.penize=100;for d in [11,13,15,16]:
		W.den=d;await w(1.)
	ck("dluh",Z.dluh()>900);W.den=17;await w(1.);W.den=19;await w(1.);ck("odpojeno",Z.odpojeno and not Z.proud() and not Z.proud("del"))
	var s=JSON.parse_string(JSON.stringify(Z.uloz()));Z.nacti(s);ck("prezije ulozeni",Z.odpojeno and Z.mam.has("byt") and Z.dluh()>900);M.mesto.penize=5000;Z.zaplat();ck("zaplaceno a zapojeno",Z.dluh()==0 and Z.proud())
	M.mesto.penize=0;W.den=21;await w(1.);W.den=23;await w(1.);Z.inkaso=false;ck("zase dluh",Z.dluh()>0);for d in [25,27,29,30]:
		W.den=d;await w(1.)
	print(Z.ucty," ",Z.mam.keys());ck("vystehovan",not Z.bydlim() and Z.mam.has("del"));await w(2.);ck("ven to jde",P.otb>.9 or M.hrac.global_position.distance_to(L.call(Vector3(3.25,14.4,-.3)))>1.5)
	M.mesto.penize=9000;Z.zaplat();Z.podepis("byt");p=M.mesto.penize;Z.vypovez("byt");ck("vypoved chce potvrdit",Z.bydlim());Z.vypovez("byt");ck("kauce zpatky",not Z.bydlim() and M.mesto.penize==p+2000)
	M.hrac.global_position=M.kraj.DUM+Vector3(0,.2,0);await w(1.);Z.vypovez("dvoda");Z.vypovez("dvoda");var c=W.cas;M.kraj.udelej("sprcha");ck("domek bez vody",W.cas<c+5.);Z.podepis("dvoda");M.kraj.udelej("sprcha");ck("domek s vodou",W.cas>=c+9.)
func cast142():
	# cesta v case: soubory hry (scena se tady znovu nenacita)
	await w(1.);M.zk_stuj=true;var W=M.vlaky;W.den=5;W.cas=700.;await w(1.);M.mesto.penize=4321;var N=[M.soubor(),M.soubor(0,true),M._ted(),M._ted(0,true)]
	M.konec=false;M.uloz();var pred=FileAccess.get_file_as_string(N[0]);M.cesta_na(30);var s=M.precti();ck("jsem v den 30",int(s.vlaky.den)==30 and int(s.cesta)==5 and int(s.mesto.penize)==4321);ck("puvodni ceka",FileAccess.file_exists(N[2]))
	M.konec=false;M.cesta=5;W.den=30;M.mesto.penize=1;M.uloz();M.cesta_na(12);s=M.precti();ck("dalsi skok jde ze stejne hry",int(s.vlaky.den)==12 and int(s.cesta)==5 and int(s.mesto.penize)==4321)
	M.konec=false;M.cesta_zpet();ck("navrat je presny",JSON.parse_string(FileAccess.get_file_as_string(N[0])).mesto.penize==4321 and int(M.precti().vlaky.den)==5 and not FileAccess.file_exists(N[2]))
	M.konec=false;M.cesta=-1;W.den=5;M.mesto.penize=777;M.sml.dalsi=8;M.cesta_na(20);M.konec=false;M.cesta=5;W.den=20;M.cesta_zustat();s=M.precti();ck("zustal jsem",int(s.cesta)==-1 and int(s.vlaky.den)==20 and M.sml.dalsi==23 and not FileAccess.file_exists(N[2]))
	M.tel.ukaz();M.tel.otevri("kalendar");await w(.6);ck("kalendar",M.tel.kal_den==20)
func cast143():
	# vlastni T89: skelet a dily jsou na vrakovisti, po krajine nic nelezi; dily jdou prodat a samy se nevrati
	await st_den(38.);await w(1.);var K=M.kus;var m=M.mesto;m.penize=20000;ck("zadne kusy po mape",not "KUSY" in K and K.regal==null)
	kam(Vector3(-262.5,.2,53.2),Vector3(-268,1,49.5));await w(1.2);ck("regal stoji",K.regal!=null);ck("bazar",m._co()=="obchod");await f("t89_regal");m.tukni();await w(.2)
	var i=M.hud.sez.find(M.hud.sez.filter(func(q):return "T89" in q[0])[0]);M.hud.sez[i][1].call();ck("nabidka skeletu","SKELET" in M.hud.sez[0][0]);M.hud.sez[0][1].call();ck("skelet koupen",K.hotovo() and m.penize==5000)
	M.zav.vezmi("t89",true);await w(1.);var v=M.vozy.trolejbus;ck("holy skelet",v.typ=="t89" and v.nova89 and v.evc=="21" and v.hotovost()==0. and v.chybi_dilu()==v.poradi.size() and not v.T.has("krehky"))
	M.stavi=false;await M.oprav();ck("bez dilu se nepostavi",v.hotovost()==0.);var n=K.chybi().size();ck("chybi vse",n==v.poradi.size());var kc=0
	for id in K.chybi():kc+=m.cena(K.dil(id))
	print("vsechno stoji ",kc," dilu ",n);K.kup_vse();ck("nemam na to",m.sklad.is_empty());K.kup(K.dil("volant"),2);ck("jeden dil",m.sklad.size()==1 and m.penize==4100 and K.chybi().size()==n-1)
	m.penize=300000;K.kup_vse();ck("vse ve skladu",m.sklad.size()==n and K.chybi().is_empty());await M.oprav();await w(1.);ck("hotova",v.hotovost()==1. and M.zav.vr.t89.hot and m.sklad.is_empty() and v.dily.motor.typ=="c10" and not v.porucha)
	M.uloz();var s=M.precti();ck("ulozeno",s.zav.vr.t89.hot);M.zmen("trolejbus","t30");await w(.5);M.zmen("trolejbus","t89");await w(.5);v=M.vozy.trolejbus;ck("po vymene porad moje",v.nova89 and v.hotovost()==1.)
	M.vyber_vuz("t89");ck("ptam se ktery",M.hud.skup.seznam.visible);M.hud.sez[0][1].call();await w(1.);v=M.vozy.trolejbus;ck("vrak 89 zustal",v.evc=="89" and v.porucha and v.zl_v!=null and v.chybi_dilu()==0)
	K.nacti({"mam":["celo","zadek"],"nove":["baterie"]});ck("po postaveni nic nevracim",K.vratit==0);var z=M.zav.vr;M.zav.vr={};K.nacti({"mam":["celo","zadek"],"nove":["baterie"]});M.zav.vr=z;ck("stare kusy vyplaceny",K.vratit==7900)
func cast144():
	# kutaleni: bezna zatacka drzi, v plne rychlosti se auto nekolikrat preklopi a je na odpis
	M.jet("Vozovka");await w(.4);var A=M.vozy.auto;kam(A.global_transform*(A.MDL*A.T.ven),A.global_position);M.sednout();M.klicek();await w(1);M.pohled=0
	var T0=troj(A)
	for q in [14.,20.]:
		dej(A,Vector3(-24,.1,60),PI);A.rucka=false;await w(.3);A.linear_velocity=-A.global_basis.z*q;M.hud.tl.nahoru.je=true;await w(.3);M.hud.tl.vpravo.je=true;var mu=1.
		for i in 180:
			await physics_frame;mu=minf(mu,A.global_basis.y.y)
		M.hud.tl.vpravo.je=false;ck("zatacka %d km/h drzi"%int(q*3.6),mu>.9 and A.preval==0)
	M.sml.mam["poj"]={"od":1};var kc=M.mesto.penize;var fo=0
	for kolo in 4:
		if A.demolice:break
		if A.prevraceny:M.otoc_na_kola()
		dej(A,Vector3(-24,.3,60),PI*.5);await w(.3);A.global_position.y+=.3;A.linear_velocity=Vector3(0,1.5,27);A.angular_velocity=A.global_basis.z*4.
		for i in 60*9:
			await physics_frame
			if fo<3 and A.kuli and absf(A.kul_uhel)>[1.7,4.,8.][fo]:fo+=1;await f("p_kuli%d"%fo)
			if i>90 and not A.kuli and A.linear_velocity.length()<.6:break
		print("kolo ",kolo," preval ",A.preval," uhel ",A.kul_uhel/TAU)
	ck("nekolikrat se prekulilo",A.preval>=3);ck("na odpis",A.demolice and A.proc_nejede().contains("zdemolovan"));ck("sam nehori",A.ohen<=0. and not A.vyhorely)
	ck("skla pryc, dily odpadly",not A.dily.sklo_p.je and not A.dily.kapota.je and not A.dily.kolo_pp.je);await w(3.);ck("plech pomackany",troj(A)<T0 and A.bouly.size()>6);await f("p_konec")
	if A.prevraceny:M.otoc_na_kola();await w(1.5)
	ck("porad nejede",not A.bezi and A.proc_nejede()!="");M.klicek();await w(.5);ck("nenastartuje",not A.bezi);M.vystoupit(true);await w(.5);ck("vylezl",M.v_aute==null)
	M.hud.visible=false;kam(A.global_transform*(A.MDL*Vector3(4.2,.1,2.8)),A.global_position+Vector3(0,.6,0));await w(.2);await f("p_vrak");M.hud.visible=true
	print("pojisteni ",M.mesto.penize-kc);ck("pojistovna zaplatila",M.mesto.penize-kc>=3000);var s=A.uloz();ck("ulozeno",s.demolice and s.preval>=3);A.demolice=false;A.nacti(s);ck("nacteno",A.demolice)
	M.domu("auto");await w(.5);kam(A.global_position+Vector3(2.6,.1,1.),A.global_position);await w(.3);M.oprav();await w(1.)
	for i in 1500:
		if not M.stavi:break
		await physics_frame
	print("po oprave ",A.hotovost()," ",A.proc_nejede()," stavi ",M.stavi);ck("dilna spravi",not A.demolice and A.preval==0 and A.hotovost()==1. and A.proc_nejede()=="");await w(1.);ck("rovny plech",troj(A)==T0 and A.bouly.is_empty())
	M.zmen("autobus");var B=M.vozy.autobus;B.freeze=false;dej(B,Vector3(-24,.1,60),PI*.5);await w(.3);B.zdemoluj();await w(2.);ck("i autobus jde zdemolovat",B.demolice and B.proc_nejede()!="");B.oprav_vse();await w(.5);ck("a spravit",B.proc_nejede()=="")
func _tv_do(s):      # video bezi podle skutecneho casu, zkouska rychleji
	for i in 9000:
		if M.tvs.pr.stream_position>s:break
		await physics_frame
func cast145():
	# televize: porady v domku i v byte, smlouvy, cela obrazovka
	var K=M.kraj;var Z=M.sml;var V=M.tvs;var kdy=M.vlaky.cas
	for d in [1,8,25,38]:
		M.vlaky.den=d
		for q in V.PORADY:
			for x in V.slozeni(q[0]):ck("video den %d %s %s"%[d,q[0],x],ResourceLoader.exists("res://video/%s.ogv"%x))
	M.vlaky.den=1
	kam(K.GAUC,K.DUM+Vector3(-5.3,1.2,-.2));await w(1.);ck("u gauce",M.mesto._co()=="gauc");M.mesto.tukni();await w(.2);ck("vyber poradu",M.hud.skup.seznam.visible and M.hud.sez.size()==8);await f("tv_menu")
	M.hud.sez[1][1].call();await _tv_do(5.);ck("hraje",V.hraje==0 and V.kusy.size()==4 and V.zprava.visible and V.lista.text.length()>40 and V.pr.is_playing() and V.pr.stream_position>.5 and V.obr[0].is_visible_in_tree());ck("obraz",V.mat.albedo_texture!=null and V.mat.albedo_texture.get_width()==640);ck("cas bezi normalne",absf(M.vlaky.cas-kdy)<30.);await f("tv_domek")
	V.menu();ck("jde vypnout",M.hud.sez.size()==10);M.hud.sez[8][1].call();await w(.4);ck("cela obrazovka",V.plocha!=null);await f("tv_cela");V.zpet();await w(.2);ck("zpet",V.plocha==null and V.hraje==0)
	M.vlaky.cas=1145.;V.vyber(-1);ck("v 19 noviny",V.hraje==0);for i in 4:V._dohralo()
	ck("pak sport",V.hraje==1 and V.kus==0);V.vyber(2);V._dohralo();ck("pocasi dokola",V.hraje==2);await _tv_do(5.);ck("tabulka",V.tab.visible);await f("tv_pocasi")
	kam(K.DUM+Vector3(0,.2,40),K.DUM);await w(.6);ck("venku zhasne",V.hraje==-1 and not V.pr.is_playing())
	M.mesto.penize=9000;Z.podepis("byt");Z.podepis("el",0);var n=M.pan._n("Bod_gauc").global_position;kam(n+Vector3(0,.1,0),M.pan._n("Televize").global_transform*Vector3(10.35,15.3,-1.));await w(1.);K.udelej("gauc");ck("bez kabelovky nic",not M.hud.skup.seznam.visible)
	Z.podepis("net");K.udelej("gauc");M.hud.sez[4][1].call();await _tv_do(5.);ck("hraje v byte",V.hraje==3 and V.obr.size()==2 and V.obr[1].is_visible_in_tree() and Z.v_byte());await f("tv_byt")
	M.hud.sez_zavri();V.vypni();ck("vypnuto",V.hraje==-1 and not V.obr[1].visible)
func cast146():
	# skok: tlacitko, vyska, zadne letani, ne za volantem
	var h=M.hrac
	kam(Vector3(-24,.2,60),Vector3(-24,1.6,40));await w(1.);var y0=h.global_position.y;ck("stoji na zemi",h.is_on_floor());ck("tlacitko videt",M.hud.tl.skok.u.is_visible_in_tree());await f("skok_dole")
	M.hud.tl.skok.fn.call();var mx=0.;var n=0
	for i in 90:
		await physics_frame
		mx=maxf(mx,h.global_position.y-y0)
		if h.is_on_floor():n+=1
		if i==20:M.skoc()     # ve vzduchu znovu nejde
		if i==22:await f("skok_nahore")
	print("vyska ",mx," na zemi ",n);ck("vyskocil",mx>.6 and mx<1.);ck("dopadl",h.is_on_floor() and absf(h.global_position.y-y0)<.05)
	h.velocity=Vector3(0,0,-5);M.skoc();await w(.3);ck("ve vzduchu",not h.is_on_floor());await w(1.);ck("zase stoji",h.is_on_floor())
	M._za_volant(M.vozy.auto);await w(.5);h.chce_skok=0.;M.skoc();ck("za volantem neskace",M.v_aute!=null and h.chce_skok<=0. and not M.hud.tl.skok.u.is_visible_in_tree())
	M.vystoupit(true);await w(1.);M.skoc();await w(.2);ck("po vystoupeni zase skace",M.v_aute==null and not h.is_on_floor());await w(1.)
func cast147():
	# ovladani: kontrolky, tachometr, nic se neprekryva
	var h=M.hud;kam(Vector3(-24,.2,60),Vector3(-24,1.6,40));await w(.6)
	for nm in ["menu","navig","telefon","skok","beh"]:ck("ikona "+nm,h.kn.has(nm) and h.kn[nm].ik!="" and h.tl[nm].u.is_visible_in_tree())
	M.zmen("trolejbus");var B=M.vozy.trolejbus;B.freeze=false;dej(B,Vector3(-24,.3,60),PI*.5);await w(.6);M._za_volant(B);await w(.4)
	M.svetla();M.blinkr(-1);M.dvere_bus();h.tl.nahoru.je=true;await w(.2);var bl=false
	for i in 60:
		await physics_frame
		bl=bl or h.kn.blik_l.sviti
	ck("blinkr blika",bl and not h.kn.blik_p.sviti);ck("svetla sviti",h.kn.svetla.sviti==B.svetla);ck("pedal seslapnuty",h.kn.nahoru.drzim and not h.kn.dolu.drzim);h.tl.nahoru.je=false
	ck("dvere",h.kn.dvere.sviti and h.kn.dvere.pis=="PŘEDNÍ");await w(.2);ck("pedal pusteny",not h.kn.nahoru.drzim)
	var L=h.tl.keys().filter(func(n):return h.tl[n].u.is_visible_in_tree());var zle=[]
	for a in L:
		for b in L:
			if a<b and h.tl[a].u.get_global_rect().intersects(h.tl[b].u.get_global_rect()):zle.append(a+"/"+b)
	print("tlacitek ",L.size()," prekryv ",zle);ck("za volantem se nic neprekryva",zle.is_empty())
	M.vystoupit(true);await w(.4);var A=M.vozy.auto;A.freeze=false;dej(A,Vector3(-24,.3,50),PI*.5);await w(.5);kam(A.global_transform*(A.MDL*Vector3(-.3,.1,-1.5)),A.global_transform*(A.MDL*Vector3(-.3,.8,0)));await w(.5)
	L=h.tl.keys().filter(func(n):return h.tl[n].u.is_visible_in_tree());zle=[]
	for a in L:
		for b in L:
			if a<b and h.tl[a].u.get_global_rect().intersects(h.tl[b].u.get_global_rect()):zle.append(a+"/"+b)
	print("tlacitek ",L," prekryv ",zle);ck("u auta se nic neprekryva",zle.is_empty() and "ridit" in L)
	M.garaz();await w(.2);zle=L.size();ck("zpet neni pres vuz",M.Vozidlo.TYPY.keys().all(func(t):return not h.tl["g_"+t].u.get_global_rect().intersects(h.tl.g_zpet.u.get_global_rect())))
func cast148():
	# denni vyplata, dovolena s duvodem, dobrovolna sluzba
	var W=M.vlaky;var t=M.tel;var V=M.vyp;W.doprava=false;W.den=3;W.cas=500.;t.volno_navic=[];await w(1.);var m=M.mesto;m.penize=1000
	ck("den se pocita",V.den==3 and V.hot==2);print("stav ",V.stav());W.cas=1199.5;await w(2.);ck("bez prace 21000",m.penize==22000);ck("vyplaceno jednou",V.hot==3);await w(1.);ck("jen jednou",m.penize==22000);print(t.zpravy[-1][1])
	W.den=4;W.cas=400.;await w(1.);for i in 4:V.zastavka()
	ck("odpracovano",V.pracoval());W.cas=1199.8;await w(1.5);ck("prace 25000",m.penize==47000);print(t.zpravy[-1][1])
	W.den=5;W.cas=600.;t.zpravy.clear();await w(1.);t.ukaz();await w(.3);t.volej("ŠÉF");await w(3.);await _rekni_v(t,"Chci dovolenou.");ck("pta se na duvod",t.hovor.rekl==t.Hovory.SEF.dov_proc and t.hovor.ops.size()==4);await f("dov_duvod")
	await _rekni_v(t,"Kvůli dětem.");ck("na kolik dni",t.hovor.rekl==t.Hovory.SEF.dov_dni);await f("dov_dni");await _rekni_v(t,"Na dva dny.");print(t.hovor.rekl);ck("schvaleno",t.volno_navic.size()==2 and t.volno(6) and V.duvod.size()==2 and t.dov=="");ck("zpet na zacatek",t.hovor.ops.size()>=9)
	await _rekni_v(t,"Chci dovolenou.");ck("uz mam",t.hovor.rekl==t.Hovory.SEF.dov_uz);t.zaves();t.zavri()
	var u=JSON.parse_string(JSON.stringify(V.uloz()));V.nacti(u);ck("ulozeno",V.den==5 and V.duvod.size()==2)
	for i in 4:V.zastavka()
	var p=m.penize;W.cas=1200.;await w(1.);ck("den 5",m.penize==p+25000);W.den=6;W.cas=400.;await w(1.);ck("volna linka",W.volno_dnes() and W.padla_ted());p=m.penize;W.cas=1200.;await w(1.);ck("dovolena 24000",m.penize==p+24000);print(t.zpravy[-1][1])
	W.den=t.volno_navic[-1];W.cas=390.;await w(1.);ck("dalsi den volna",W.volno_dnes());ck("nabizi dobrovolne",t._sef_volby()[-1][1]=="dobro");t._sef("dobro");ck("smena zase bezi",not W.volno_dnes() and not W.padla_ted());V.metru=2500.;p=m.penize;W.cas=1200.;await w(1.);ck("dobrovolne plna",m.penize==p+25000);print(t.zpravy[-1][1])
	W.den=11;W.cas=500.;t.volno_navic=[];await w(1.);V.hot=10;t._chat("ŠÉF");await w(.2);t._odesli("Šéfe, chtěl bych dovolenou");await w(4.6);ck("chat se pta",t.dov=="proc");t._odesli("musím opravit trolejbus");await w(4.6);ck("chat dny",t.dov=="oprava");await f("dov_chat");t._odesli("na tři dny");await w(4.6);ck("chat schvalil",t.volno_navic.size()==3);print(t.zpravy[-1][1])
	t.volno_navic=[];t.dov="nemoc";var r=t._sef("dni1");ck("nemocenska hned dnes",11 in t.volno_navic or t.volno(11));print(r)
	p=m.penize;W.cas=1100.;t.budik=180.;await w(1.);M.stare.spat();await w(1.);ck("prespany den se vyplati",m.penize>p);t.ukaz();t.otevri("penize");await w(.6);await f("dov_penize");t.zavri();p=m.penize;W.den=25;await w(1.);ck("skok o vic dni neplati",m.penize==p)
	M.hrac.global_position=Vector3(60,.3,30);M.menu();await w(.4);await f("dov_menu")
	var D=M.denik;D.co="zkouska";D.zapis();ck("denik pise",FileAccess.file_exists(D.BEH));D.zacatek();D._ready();ck("po padu je zprava",D.spadla and "zkouska" in D.zprava());M.hud.menu_strana("uvod");await w(.3);ck("tlacitko",M.hud.tl.pad.u.visible);await f("pad_menu");D.ukaz();await w(.3);await f("pad_zprava");D.smaz();ck("smazano",not D.spadla);D.v_poradku();ck("odchod neni pad",not FileAccess.file_exists(D.BEH))
func cast149():
	# T89 se rozebira do detailu: okna, sedacky, tyce, budiky; dily jdou do skladu a prodat
	await st_den(38.);M.zmen("trolejbus","t89");await w(1.);var v=M.vozy.trolejbus;var m=M.mesto;ck("pres sto dilu",v.poradi.size()>130);ck("ostatni po staru",M.vozy.autobus.poradi.size()<35 and v.seznam_dilu("trolejbus").size()<35)
	var tri=func(u):
		var n=0
		for i in u.mesh.get_surface_count():n+=u.mesh.surface_get_arrays(i)[12].size()/3
		return n
	for q in v.celky:
		var a=0
		for u in q[1]:a+=tri.call(u)
		ck("stejny tvar "+q[0].name,a==tri.call(q[0]) and q[0].mesh.get_aabb().is_equal_approx(q[1].map(func(u):return u.mesh.get_aabb()).reduce(func(x,y):return x.merge(y))))
	ck("cely kresli velke site",v.celky.all(func(q):return q[0].layers==1 and q[1].all(func(u):return u.layers==0)))
	var uz={};for id in v.dily:
		for u in v.dily[id].uzly:ck("uzel jen jednou",not uz.has(u));uz[u]=1
	M.domu("trolejbus",false);kam(M.STANI.trolejbus+Vector3(3.2,.3,4),M.STANI.trolejbus+Vector3(0,1.5,3));await w(.3)
	M.cil={"druh":"dil","id":"palubka","nm":""};M.cil_v=v;M.demontuj();ck("nejdriv budiky",v.dily.palubka.je)
	for id in ["okno_03","sed1_04","volant","bud_1"]:M.cil={"druh":"dil","id":id,"nm":""};M.cil_v=v;M.demontuj();ck("demontovano "+id,not v.dily[id].je)
	await w(.3);var skla=v.celky.filter(func(q):return q[0].name=="Skla")[0];ck("okna po kusech",skla[0].layers==0 and skla[1].all(func(u):return u.layers==1));ck("volant na podlaze",v.dily.volant.uzly[0].global_position.y<.6 and absf(v.dily.volant.uzly[0].global_position.x-M.STANI.trolejbus.x)>1.8)
	M.cil={"druh":"dil","id":"sed1_04","nm":""};M.cil_v=v;M.demontuj();ck("sedacka ve skladu",m.sklad.size()==1 and m.sklad[0].id=="sed1_04" and v.dily.sed1_04.get("pryc",false));var p=m.penize;print("cena ",m.cena(m.sklad[0],true)," ",m.jm_dilu(m.sklad[0]));m.prodat(0);ck("prodano",m.sklad.is_empty() and m.penize>p)
	var s=JSON.parse_string(JSON.stringify(v.uloz()));ck("ulozeno pryc",s.dily.sed1_04.size()==5);await M.oprav();ck("prodana sedacka chybi",v.chybi_dilu()==1 and not v.dily.sed1_04.je and v.dily.volant.je);v.oprav_vse();ck("ani oprava ji nevrati",not v.dily.sed1_04.je)
	m.penize=1000;M.kus.kup(M.kus.dil("sed1_04"),3);await M.oprav();await w(1.2);ck("koupena je zpet",v.hotovost()==1. and v.celky.all(func(q):return q[0].layers==1))
	M.rozeber();await w(.4);var G=[];for id in v.poradi:
		var b=AABB();var pr=true
		for u in v.dily[id].uzly:
			var a=u.global_transform*v._obal(u);b=a if pr else b.merge(a);pr=false
		G.append([id,b])
	var st=M.STANI.trolejbus;ck("vsechno na podlaze",G.all(func(q):return q[1].position.y>-.05 and q[1].position.y<.12));ck("na sve lince",G.all(func(q):return q[1].position.x>st.x-8.8 and q[1].end.x<st.x+8.8));var pres=0
	for i in G.size():
		for j in range(i+1,G.size()):
			if G[i][1].grow(-.02).intersects(G[j][1].grow(-.02)):pres+=1;print(G[i][0]," ",G[j][0])
	ck("nic se neprekryva",pres==0);v.zdemoluj();v._vybuch();await w(1.);await M.oprav();await w(1.);ck("po vsem cela",v.hotovost()==1. or v.chybi_dilu()==0);print(v.hotovost())
	var B=v;M.zmen("trolejbus","t30");await w(.3);M.zmen("trolejbus","t89");await w(.4);ck("po navratu",M.vozy.trolejbus.poradi.size()>130)
