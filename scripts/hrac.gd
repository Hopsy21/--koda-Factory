extends CharacterBody3D
# CHODEC z prvni osoby: chodi po hale, po meste i uvnitr autobusu
var H = null
var kam = null
var yaw = PI
var pit = 0.0
var stoji_v = null         # vozidlo, ve kterem se prochazi

func _ready():
	collision_layer = 0
	collision_mask = 1 | 2
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.35
	var cs = CollisionShape3D.new()
	var c = CapsuleShape3D.new()
	c.radius = 0.25
	c.height = 1.72
	cs.shape = c
	cs.position.y = 0.86
	add_child(cs)
	kam = Camera3D.new()
	kam.near = 0.04
	kam.far = 420.0
	kam.fov = 72.0
	kam.position.y = 1.6
	add_child(kam)

func krok(delta, pohyb, bezi):
	rotation.y = yaw
	kam.rotation.x = pit
	var v = Basis(Vector3.UP, yaw) * Vector3(pohyb.x, 0, pohyb.y)
	var r = (5.6 if bezi else 3.1) * (1.4 if H.stare.sila > 0.0 else 1.0)
	velocity.x = move_toward(velocity.x, v.x * r, 26.0 * delta)
	velocity.z = move_toward(velocity.z, v.z * r, 26.0 * delta)
	velocity.y = -0.5 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()
	if global_position.y < -5.0:
		global_position = Vector3(-18, 0.2, -2)
