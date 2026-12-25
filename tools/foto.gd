extends SceneTree
var cam; var n; var f=0; var i=-1; var out; var m
var L=[["auto",0,Vector3(4.2,2.0,3.6),Vector3(0,.6,0)],["auto",1,Vector3(4.0,2.6,3.0),Vector3(.3,.6,0)],["auto",1,Vector3(-4.3,2.2,-3.0),Vector3(-.3,.6,0)],["auto",1,Vector3(2.3,1.9,1.1),Vector3(1.3,.55,0)],["auto",0,Vector3(-.2,1.17,-.36),Vector3(1,.95,-.3)],["autobus",0,Vector3(8.5,3.0,7.0),Vector3(.5,1.3,0)],["autobus",1,Vector3(-8.5,3.0,5.0),Vector3(-1.5,1.3,0)],["autobus",1,Vector3(-3.4,2.2,0),Vector3(3,1.6,-.1)],["trolejbus",0,Vector3(8,4.5,-7.5),Vector3(-.5,1.8,0)],["trolejbus",1,Vector3(-7.4,1.9,2.0),Vector3(-4.7,.9,0)]]
func _initialize():
	out=OS.get_cmdline_user_args()[0]
	var e=WorldEnvironment.new();var en=Environment.new();en.background_mode=1;en.background_color=Color(.62,.74,.86);en.ambient_light_source=2;en.ambient_light_color=Color(.75,.8,.9);en.ambient_light_energy=.55;e.environment=en;root.add_child(e)
	var s=DirectionalLight3D.new();s.rotation=Vector3(-.9,.7,0);s.shadow_enabled=true;root.add_child(s)
	var g=MeshInstance3D.new();g.mesh=PlaneMesh.new();g.mesh.size=Vector2(60,60);var gm=StandardMaterial3D.new();gm.albedo_color=Color(.45,.46,.47);g.material_override=gm;root.add_child(g)
	cam=Camera3D.new();cam.near=.03;cam.fov=60;root.add_child(cam)
func _process(_d):
	f+=1
	if f%6==1:
		i+=1
		if i>=L.size(): quit();return true
		if n: n.free()
		n=load("res://models/"+L[i][0]+".glb").instantiate();root.add_child(n)
		for mi in n.find_children("*","MeshInstance3D",true,false):
			for k in mi.mesh.get_surface_count():
				var mt=mi.mesh.surface_get_material(k)
				if mt.resource_name=="lak": mt.albedo_color={"auto":Color(.62,.1,.08),"autobus":Color(.66,.12,.08),"trolejbus":Color(.1,.3,.5)}[L[i][0]]
				if mt.resource_name=="lak2": mt.albedo_color=Color(.9,.86,.74) if L[i][0]!="auto" else Color(.5,.09,.07)
		if L[i][1]:
			for nm in ["Kapota","Kufr"]:
				var q=n.find_child(nm,true,false);q.rotation.z=(-1.0 if nm=="Kufr" else 1.0) if L[i][0]=="auto" else 0.0
				if L[i][0]!="auto":
					if nm=="Kufr": q.rotation.x=1.4
					else: q.rotation.z=-1.5
			for q in n.find_children("Dvere_*","",true,false):
				var l=String(q.name)
				if L[i][0]=="auto": q.rotation.y=1.1 if l.ends_with("P") else -1.1
				else: q.rotation.y=(1.4 if l.ends_with("A") else -1.4)
		cam.position=L[i][2];cam.look_at(L[i][3])
	if f%6==0: root.get_texture().get_image().save_jpg(out+"/f%d.jpg"%i,.9)
	return false
