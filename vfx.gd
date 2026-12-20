extends Node3D
class_name CombatVFX

const KUNAI_PATH = "res://assets/props/kunai_naruto.glb"
var kunai_scene: PackedScene
var projectiles := [] # Array of dicts: {node, pos, vel, owner, dmg, life, is_shuriken}
var particles := []   # Lightweight billboard/sphere particles for Web GL compatibility
var sphere_mesh := SphereMesh.new()
var box_mesh := BoxMesh.new()
var cyl_mesh := CylinderMesh.new()

func _ready():
	if ResourceLoader.exists(KUNAI_PATH):
		kunai_scene = load(KUNAI_PATH)
	sphere_mesh.radius = 0.14
	sphere_mesh.height = 0.28
	sphere_mesh.radial_segments = 8
	sphere_mesh.rings = 4
	box_mesh.size = Vector3(0.14, 0.14, 0.14)
	cyl_mesh.top_radius = 0.22
	cyl_mesh.bottom_radius = 0.24
	cyl_mesh.height = 0.92
	cyl_mesh.radial_segments = 10

func _mat(col: Color, alpha := 1.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func spawn_burst(pos: Vector3, color: Color, count := 8, speed := 5.5, size := 0.7, upward := 1.8):
	for i in count:
		var p = MeshInstance3D.new()
		p.mesh = sphere_mesh
		p.material_override = _mat(color, 0.9)
		add_child(p)
		p.position = pos + Vector3(randf_range(-0.18, 0.18), randf_range(-0.15, 0.25), randf_range(-0.18, 0.18))
		var ang = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.25, 0.25)
		var spd = speed * randf_range(0.55, 1.15)
		var vel = Vector3(cos(ang) * spd, upward + randf_range(-0.5, 1.5), sin(ang) * spd)
		p.scale = Vector3.ONE * size * randf_range(0.6, 1.25)
		particles.append({"node": p, "vel": vel, "life": 0.34, "max_life": 0.34, "grav": 9.5, "grow": -0.6})

func spawn_dust(pos: Vector3, count := 5, scale_mult := 1.0):
	var col = Color("dfd2b8")
	for i in count:
		var p = MeshInstance3D.new()
		p.mesh = sphere_mesh
		p.material_override = _mat(col, 0.65)
		add_child(p)
		var ang = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.3, 0.3)
		p.position = pos + Vector3(cos(ang) * 0.28, 0.14, sin(ang) * 0.28)
		p.scale = Vector3.ONE * (0.75 * scale_mult)
		var vel = Vector3(cos(ang) * 1.9, randf_range(0.8, 1.8), sin(ang) * 1.9)
		particles.append({"node": p, "vel": vel, "life": 0.42, "max_life": 0.42, "grav": 1.2, "grow": 1.4})

func spawn_chakra_aura(pos: Vector3, color := Color("47edff"), count := 3):
	for i in count:
		var p = MeshInstance3D.new()
		p.mesh = sphere_mesh
		p.material_override = _mat(color, 0.78)
		add_child(p)
		var ang = randf() * TAU
		var r = randf_range(0.32, 0.78)
		p.position = pos + Vector3(cos(ang) * r, randf_range(0.15, 0.9), sin(ang) * r)
		p.scale = Vector3.ONE * randf_range(0.45, 0.9)
		var vel = Vector3(cos(ang) * 0.3, randf_range(2.6, 4.4), sin(ang) * 0.3)
		particles.append({"node": p, "vel": vel, "life": 0.36, "max_life": 0.36, "grav": -1.5, "grow": -0.7})

func spawn_substitution_log(pos: Vector3):
	# Classic Kawarimi wooden log + white smoke cloud
	spawn_burst(pos + Vector3.UP * 0.85, Color("f4f6f8"), 12, 3.8, 1.7, 1.5)
	var log_node = MeshInstance3D.new()
	log_node.mesh = cyl_mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("7b4b2a")
	mat.roughness = 0.92
	log_node.material_override = mat
	add_child(log_node)
	log_node.position = pos + Vector3.UP * 0.55
	log_node.rotation = Vector3(randf_range(-0.35, 0.35), randf() * TAU, randf_range(-0.35, 0.35))
	var tween = create_tween()
	tween.tween_property(log_node, "position:y", pos.y + 0.24, 0.25)
	tween.tween_interval(1.6)
	tween.tween_property(log_node, "scale", Vector3.ONE * 0.01, 0.25)
	tween.tween_callback(log_node.queue_free)

func spawn_guard_break(pos: Vector3):
	spawn_burst(pos + Vector3.UP * 1.0, Color("63e5ff"), 14, 7.5, 1.05, 2.5)
	spawn_burst(pos + Vector3.UP * 1.0, Color("ffca59"), 8, 5.2, 0.8, 1.8)

func weapon(is_shuriken: bool) -> Node3D:
	var root = Node3D.new()
	if is_shuriken:
		# Four swept blades with a polished bevel and an open centre.
		var star = MeshInstance3D.new()
		var mesh = ImmediateMesh.new()
		var metal = _mat(Color.WHITE)
		metal.vertex_color_use_as_albedo = true
		metal.cull_mode = BaseMaterial3D.CULL_DISABLED
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, metal)
		for i in 4:
			var angle = i * PI * 0.5
			var tip = Vector3(0.17,0,0.022).rotated(Vector3.UP,angle)
			var a = Vector3(0.04,0,-0.04).rotated(Vector3.UP,angle)
			var b = Vector3(0.04,0,0.04).rotated(Vector3.UP,angle)
			var ridge = Vector3(0.12,0.009,0.016).rotated(Vector3.UP,angle)
			mesh.surface_set_color(Color("273852"))
			for v in [a,b,ridge,a,b*0.35,b,a,a*0.35,b*0.35]:
				mesh.surface_add_vertex(v)
			mesh.surface_set_color(Color("b3c8dd"))
			for v in [a,ridge,tip,b,ridge,tip]:
				mesh.surface_add_vertex(v)
		mesh.surface_end()
		star.mesh = mesh
		root.add_child(star)
	elif kunai_scene:
		var k = kunai_scene.instantiate()
		# Raw kunai_naruto.glb is ~409.7 units long along +Z; scale to ~0.41m and point tip along -Z.
		k.scale = Vector3.ONE * 0.0010
		k.rotation.y = PI
		k.position = Vector3(0.0, 0.0, 0.14)
		root.add_child(k)
	else:
		var blade = MeshInstance3D.new()
		blade.mesh = box_mesh
		blade.scale = Vector3(0.35, 0.18, 2.6)
		blade.material_override = _mat(Color("cfd8dc"), 1.0)
		root.add_child(blade)
	return root

func launch(root: Node3D, dir: Vector3, owner_body: Node, dmg: int, is_shuriken: bool, kind := "weapon"):
	var origin = root.global_position
	root.reparent(self)
	var forward = dir.normalized() if not dir.is_zero_approx() else Vector3.FORWARD
	# Subtle flight streak behind projectile
	var streak = MeshInstance3D.new()
	streak.mesh = box_mesh
	streak.scale = Vector3(0.18, 0.18, 4.2)
	streak.position = Vector3(0.0, 0.0, 0.42)
	streak.material_override = _mat(Color("b6f6ff"), 0.55)
	root.add_child(streak)
	root.look_at(origin + forward, Vector3.UP)
	var spd = 27.0 if is_shuriken else 32.0
	if kind != "weapon": spd = 13.0 if kind == "fire" else 21.0
	projectiles.append({
		"node": root,
		"kind": kind,
		"origin": origin,
		"pos": origin,
		"vel": forward * spd,
		"owner": owner_body,
		"dmg": dmg,
		"life": 1.7 if kind != "weapon" else 1.35,
		"is_shuriken": is_shuriken
	})

func clear_projectiles():
	for pr in projectiles:
		if is_instance_valid(pr.node):
			pr.node.queue_free()
	projectiles.clear()

func step(dt: float, world_space: PhysicsDirectSpaceState3D, on_hit: Callable):
	# Update particles
	var keep_p := []
	for p in particles:
		p.life -= dt
		if p.life <= 0.0 or not is_instance_valid(p.node):
			if is_instance_valid(p.node):
				p.node.queue_free()
			continue
		p.vel.y -= p.grav * dt
		p.node.position += p.vel * dt
		var ratio = p.life / p.max_life
		var s = maxf(0.02, p.node.scale.x + p.grow * dt)
		p.node.scale = Vector3.ONE * s
		var mat = p.node.material_override as StandardMaterial3D
		if mat:
			mat.albedo_color.a = ratio * 0.85
		keep_p.append(p)
	particles = keep_p

	# Update projectiles with wall & fighter raycast
	var keep_pr := []
	for pr in projectiles:
		pr.life -= dt
		if pr.life <= 0.0 or not is_instance_valid(pr.node):
			if is_instance_valid(pr.node):
				pr.node.queue_free()
			continue
		var next_pos: Vector3 = pr.pos + pr.vel * dt
		# Wall check (layer 1)
		var q_wall = PhysicsRayQueryParameters3D.create(pr.pos, next_pos, 1)
		var wall_hit = world_space.intersect_ray(q_wall)
		if not wall_hit.is_empty():
			spawn_burst(wall_hit.position, Color("ffca59"), 5, 3.2, 0.45, 1.0)
			pr.node.queue_free()
			continue
		# Fighter hit callback
		var hit_done = on_hit.call(pr, next_pos)
		if hit_done:
			pr.node.queue_free()
			continue
		pr.pos = next_pos
		if pr.kind == "fire": spawn_burst(pr.pos, Color("ff7e20"),2,1.8,0.8,1.0)
		if pr.kind == "wind": spawn_burst(pr.pos, Color("83eaff"),1,1.6,0.45,0.2)
		pr.node.position = pr.pos
		if pr.is_shuriken:
			pr.node.rotate_y(dt * 24.0)
		else:
			pr.node.rotate_z(dt * 12.0)
		keep_pr.append(pr)
	projectiles = keep_pr

func energy_core(root, radius, color):
	var core = MeshInstance3D.new()
	core.mesh = SphereMesh.new()
	core.mesh.radius = radius
	core.mesh.height = radius*2
	core.material_override = _mat(color)
	root.add_child(core)
	return core

func wind_blade(root):
	var star = root.get_child(0)
	star.scale = Vector3.ONE*4.2
	star.material_override = _mat(Color("b5faff"),0.86)
	var core = energy_core(root,0.21,Color.WHITE)
	var spiral = ShaderMaterial.new()
	spiral.shader = preload("res://rasengan.gdshader")
	core.material_override = spiral
	for radius in [0.38,0.58]:
		var ring = MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.outer_radius = radius
		ring.mesh.inner_radius = radius-0.028
		ring.material_override = _mat(Color("74faff"),0.65)
		root.add_child(ring)

func fireball(body,dir):
	var fire = Node3D.new()
	add_child(fire)
	fire.global_position = body.global_position + Vector3.UP*1.3 + dir*0.35
	energy_core(fire,0.34,Color("fff095"))
	energy_core(fire,0.49,Color("ff6215")).material_override = _mat(Color("ff6510"),0.63)
	launch(fire,dir,body,26,false,"fire")
