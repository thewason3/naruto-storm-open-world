extends CharacterBody3D

var player: AnimationPlayer
var flank: int
var life := 7.0
var swing := 0.0
var cooldown := 0.0
var strikes := 0
var victim

func spawn(game, side: int, pos: Vector3):
	flank = side
	collision_layer = 0
	collision_mask = 1
	game.add_child(self)
	position = pos
	add_child(game.hero.find_children("*","CollisionShape3D",false,false)[0].duplicate())
	var model = preload("res://assets/characters/runner.glb").instantiate()
	add_child(model)
	model.scale = Vector3.ONE * 0.31
	model.position = -(model.basis * Vector3(1.47,0,-0.72))
	for m in model.find_children("*","MeshInstance3D"):
		m.custom_aabb = AABB(Vector3(-10,-10,-10),Vector3(20,20,20))
	player = model.find_children("*","AnimationPlayer")[0]
	player.add_animation_library("ninja",game.animator.get_animation_library("ninja"))
	player.play("ninja/run")
	cooldown = 0.32 if side > 0 else 0.65
	game.vfx.spawn_burst(position + Vector3.UP, Color.WHITE, 12, 3.0)

func step(game, dt):
	life -= dt
	cooldown -= dt
	var target = game._preferred_target()
	if target == null or life <= 0 or position.y < -20:
		life = 0
		return
	var foe = target.body.position
	var flat = (game.hero.position - foe).slide(Vector3.UP).normalized()
	var offset = flat.rotated(Vector3.UP, flank*1.28) * 0.86
	var travel = (foe + offset - position).slide(Vector3.UP)
	var close = position.distance_to(foe) < 1.36 and game.has_line_of_sight(position+Vector3.UP,foe+Vector3.UP)
	var dir = travel.normalized()
	game.face(self,foe-position if close else dir)
	var speed = minf(8.8, travel.length()/dt)
	if swing > 0:
		speed = 0
		swing -= dt
		if swing > 0.2 and close: speed = minf(3.8,travel.length()/dt)
		if swing <= 0.2 and victim != null:
			if victim == target and position.distance_to(foe) < 1.58 and game.has_line_of_sight(position+Vector3.UP,foe+Vector3.UP):
				var result = target.receive_hit(game,7,(foe-position).slide(Vector3.UP).normalized(),1.6,0.0,false,false)
				if result == "hit":
					game.vfx.spawn_burst(foe+Vector3.UP,game.GOLD,5,3.0)
					game.sfx.play_sfx("hit_light",1.18)
			victim = null
		if swing <= 0 and strikes >= 2: life = 0
	elif close and cooldown <= 0:
		victim = target
		swing = 0.40
		cooldown = 1.65
		strikes += 1
		speed = 0
		player.play("ninja/jab" if strikes == 1 else "ninja/cross",0.05,0.83)
	else:
		var clip = "ninja/run" if speed > 1.0 else "ninja/guard"
		if player.assigned_animation != clip: player.play(clip,0.08,1.5 if speed > 1 else 1.0)
	velocity = dir*speed + Vector3.UP*(velocity.y - 24*dt)
	move_and_slide()
