extends "res://tools/test.gd"
# hledac der: okoli sviti ruzove, skla jsou nepruhledna. Ruzova videna zevnitr = dira v karoserii.
# godot -s tools/diry.gd -- <typ> <slozka> [max pocet fotek]
func _initialize():
	var a=OS.get_cmdline_user_args();out=a[1];foto=true
	for u in DirAccess.get_files_at("user://"):
		if u.begins_with("save") or u=="pozice.txt": DirAccess.remove_absolute(ProjectSettings.globalize_path("user://"+u))
	M=load("res://main.tscn").instantiate();M.novy_start=false;root.add_child(M);hledej(a[0])
func hledej(typ):
	await w(.5);M.hrat();var ms=M.Vozidlo.DRUH[typ]
	while M.vozy[ms].typ!=typ:M.zmen(ms)
	var V=M.vozy[ms];V.oprav_vse();await w(.3);M.hud.visible=false
	var e=M.prostredi;e.background_mode=Environment.BG_COLOR;e.background_color=Color(1,0,1);e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color.WHITE;e.ambient_light_energy=1.;e.fog_enabled=false;e.tonemap_mode=0;e.adjustment_enabled=false
	V.freeze=true;V.global_position=Vector3(0,300,0)
	for n in M.find_children("*","VisualInstance3D",true,false):
		if not V.is_ancestor_of(n) and not n is Light3D:n.visible=false
	var okna=StandardMaterial3D.new();okna.albedo_color=Color(.3,.8,1);okna.shading_mode=0;okna.cull_mode=2
	for n in V.find_children("*","MeshInstance3D",true,false):
		for i in n.mesh.get_surface_count():
			var m=n.mesh.surface_get_material(i)
			if m and m.resource_name.begins_with("sklo"):n.set_surface_override_material(i,okna)
	M.set_process(false);M.set_physics_process(false);V.set_physics_process(false);V.set_process(false);M.hrac.set_process(false);M.hrac.set_physics_process(false)
	var c=Camera3D.new();V.add_child(c);c.near=.02;c.fov=90;c.make_current();await w(.1)
	var B=[]
	if ms=="auto":B=[Vector3(-.3,1.12,0),Vector3(-1.05,1.12,0),Vector3(-.3,.75,0)]
	else:
		for x in [4.3,2.9,1.3,-.4,-2.2,-3.7]:B.append(Vector3(x,1.75,.1))
		if V.cl2:
			for x in [-5.6,-7.6,-9.6]:B.append(Vector3(x,1.75,.1))
			B.append(Vector3(-5.6+0,1.1,.1))
		else:B.append(Vector3(-4.9,1.75,0))
	var k=0
	for p in B:
		for d in [Vector3(1,0,0),Vector3(-1,0,0),Vector3(0,0,1),Vector3(0,0,-1),Vector3(0,1,0),Vector3(0,-1,0)]:
			c.position=V.MDL*p;c.basis=Basis.looking_at(V.MDL*d,Vector3.UP if absf(d.y)<.5 else V.MDL*Vector3(1,0,0))
			RenderingServer.render_loop_enabled=true
			for i in 3:await process_frame
			var g=root.get_texture().get_image();RenderingServer.render_loop_enabled=false
			var n=0
			for y in range(0,g.get_height(),2):
				for x in range(0,g.get_width(),2):
					var q=g.get_pixel(x,y)
					if q.r>.9 and q.b>.9 and q.g<.12:n+=1
			if n>3:g.save_jpg(out+"/dira_%s_%02d_%d.jpg"%[typ,k,n],.9);print("DIRA ",typ," z ",p," smer ",d," bodu ",n)
			k+=1
	print("VYSLEDEK diry ",typ," hotovo");quit()
