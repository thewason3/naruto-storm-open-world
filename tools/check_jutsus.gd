extends SceneTree
var errors := 0

func _initialize():
	call_deferred("run")

func check(condition, label):
	if not condition: errors += 1
	print("OK " if condition else "FAIL ",label)

func frames(n):
	for i in n: await physics_frame

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await frames(15)
	var e = g.enemies[0]
	seed(71)
	for skill in 3:
		g.reset()
		g.practice()
		check(g.training and g.locked_enemy == e and g.phase == g.Phase.FIGHT,"Practice")
		e.ai_react_cd = 99
		e.ai_cd = 99
		e.subs = 0
		g.cast_jutsu(skill)
		var cost = g.JUTSUS[skill].cost
		g.cast_jutsu(skill)
		check(g.cooldowns[skill] > 0 and g.chakra == 100-cost,"Single cost for "+g.JUTSUS[skill].title)
		if skill == 0:
			await frames(34)
			check(g.clones.size()==2,"Two allies")
			await frames(144)
			check(e.hp < e.max_hp,"Clones pursue and attack")
			check(g.clone_target(e.body) != g.hero,"Clones distract Sasuke")
		elif skill == 1:
			await frames(25)
			check(g.orb.visible and g.orb.scale.x > 2,"Giant orb")
			await frames(35)
			check(e.hp == e.max_hp-62,"Giant Rasengan impact")
		else:
			await frames(35)
			check(g.vfx.projectiles.size() == 1 and g.vfx.projectiles[0].kind == "wind","Rasenshuriken release")
			await frames(35)
			check(e.hp == e.max_hp-44,"Wind damage")
	g.reset()
	check(g.clones.is_empty() and g.cooldowns == [0.0,0.0,0.0] and g.vfx.projectiles.is_empty(),"Reset")
	g.practice()
	await frames(32)
	check(e.atk_move == "charge" and g.hp == g.MAX_HP,"Katon windup")
	await frames(90)
	check(g.hp < g.MAX_HP,"Katon impact")
	g.reset()
	g.practice()
	await frames(32)
	g.hero.position.z -= 3
	await frames(90)
	check(g.hp == g.MAX_HP,"Sidestep avoids fire")
	g.reset()
	g.practice()
	g.chakra = 20
	g.cast_jutsu(1)
	check(g.chakra == 20 and g.cooldowns[1] == 0,"Low chakra")
	g.hud_guard_t = 0.5
	await frames(5)
	g.hero_receive_hit(e,22,Vector3.RIGHT,2.0,false)
	check(g.hp == g.MAX_HP and g.chakra == 32 and e.guard_broken > 0,"Perfect block")
	print("JUTSU_FAILURES ",errors)
	quit(1 if errors else 0)
