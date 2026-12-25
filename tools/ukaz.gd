extends SceneTree
# foto modelu vlaku: ukaz.gd -- vystup typ...
func _initialize():
	var a=OS.get_cmdline_user_args();var w=WorldEnvironment.new();w.environment=Environment.new();w.environment.background_mode=1;w.environment.background_color=Color(.6,.7,.8);w.environment.ambient_light_source=2;w.environment.ambient_light_color=Color.WHITE;w.environment.ambient_light_energy=.6;root.add_child(w)
	var l=DirectionalLight3D.new();l.rotation=Vector3(-.8,.6,0);root.add_child(l);var c=Camera3D.new();c.fov=50;root.add_child(c)
	await process_frame
	for t in a.slice(1):
		var u=Node3D.new();root.add_child(u)
		for n in ["telo","vnitrek"].filter(func(x):return ResourceLoader.exists("res://models/vlaky/"+t+"_"+x+".res")):
			var m=MeshInstance3D.new();m.mesh=load("res://models/vlaky/"+t+"_"+n+".res");print(t,n,m.mesh.get_aabb());u.add_child(m)
		var i=0
		for q in [[Vector3(19,3,8),Vector3(8,1.8,0)],[Vector3(0,3,17),Vector3(0,1.6,0)],[Vector3(1,2.5,.0),Vector3(9,2.0,0)]]:
			c.position=q[0];c.look_at(q[1]);await process_frame;await process_frame;await process_frame;root.get_texture().get_image().save_jpg(a[0]+"/u_%s%d.jpg"%[t,i],.9);i+=1
		u.free()
	quit()
