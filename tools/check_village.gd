extends SceneTree

func _initialize(): call_deferred("test")

func test():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	for tick in 16: await physics_frame
	g.set_physics_process(false)
	var errors = 0
	var player = g.hero
	var district = g.district
	print("Buildings ",district.buildings.size(),", bridges ",district.paths.size())
	for house in district.buildings:
		var center = house.pos+district.position
		player.position = center+Vector3(0,0.05,6.55)
		for tick in 46:
			g.walk(player,Vector3.FORWARD*7,1.0/60)
			await physics_frame
		if district.location(player.position) != house.name:
			print("Entry failed ",house.name,player.position)
			errors += 1
		for tick in 46:
			g.walk(player,Vector3.BACK*7,1.0/60)
			await physics_frame
		if player.position.z < center.z+5:
			print("Exit failed ",house.name)
			errors += 1
	for pair in district.paths:
		var start = pair[0]
		var end = pair[1]
		var y = district.find_house(start.x,start.z).top+district.position.y
		player.position = start+Vector3.UP*(y+0.04)
		var dir = (end-start).normalized()
		for tick in roundi(start.distance_to(end)*60/8):
			g.walk(player,dir*8,1.0/60)
			await physics_frame
		if player.position.distance_to(end+Vector3.UP*y)>0.35:
			print("Roof failed ",start,end,player.position)
			errors += 1
	for x in [-72,-36,0,36,72]:
		player.position = Vector3(x,2.05,118)
		for tick in 145:
			g.walk(player,Vector3.FORWARD*7,1.0/60)
			await physics_frame
		if player.position.z>102:
			print("River failed ",player.position)
			errors += 1
	print("Failures ",errors)
	quit(1 if errors else 0)
