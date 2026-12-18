extends RefCounted

# Solve each rig in fighter space (+Z forward) once, preserving the Blender
# keys for the spine, feet and fingers. The two rigs have different bone axes.
var sk: Skeleton3D
var space: Transform3D
var bones := {}
var held: Node3D

func grip() -> Vector3:
	var wrist = point(bones["DEF-hand.R"])
	var knuckle = point(bones["DEF-f_middle.01.R"])
	return wrist.lerp(knuckle, 0.93)

func discard():
	if is_instance_valid(held): held.queue_free()
	held = null

func hold(body, effects, star):
	discard()
	held = effects.weapon(star)
	body.add_child(held)
	follow()

func follow():
	if held:
		held.position = grip()
		var dir = point(bones["DEF-f_middle.01.R"]) - point(bones["DEF-hand.R"])
		held.basis = Basis.looking_at(dir.normalized(),Vector3.RIGHT)

func release(player):
	player.seek(player.current_animation_length * 0.60, true)
	follow()
	var weapon = held
	held = null
	return weapon


func point(i: int) -> Vector3:
	return space * sk.get_bone_global_pose(i).origin

func aim(i: int, end: int, direction: Vector3):
	var parent = space * sk.get_bone_global_pose(sk.get_bone_parent(i))
	var inv = parent.basis.inverse()
	var from = (inv * (point(end) - point(i))).normalized()
	var to = (inv * direction).normalized()
	sk.set_bone_pose_rotation(i, Quaternion(from, to) * sk.get_bone_pose_rotation(i))

func solve(side, target, pole, palm):
	var upper = bones["DEF-upper_arm" + side]
	var elbow = bones["DEF-forearm" + side]
	var wrist = bones["DEF-hand" + side]
	var finger = bones["DEF-f_middle.01" + side]
	var start = point(upper)
	var a = start.distance_to(point(elbow))
	var b = point(elbow).distance_to(point(wrist))
	var axis = (target - start).normalized()
	var d = clampf(start.distance_to(target), absf(a-b)+0.01, a+b-0.002)
	var along = (d*d + a*a - b*b)/(2*d)
	var bend = pole.slide(axis).normalized() * sqrt(maxf(a*a-along*along, 0))
	aim(upper, elbow, axis * along + bend)
	aim(elbow, wrist, start + axis * d - point(elbow))
	aim(wrist, finger, palm)

func path(keys: Array, t: float) -> Vector3:
	for i in range(1, keys.size()):
		if t <= keys[i][0]:
			return keys[i-1][1].lerp(keys[i][1], smoothstep(keys[i-1][0], keys[i][0], t))
	return keys.back()[1]

func pose(id, t, sign):
	var side = ".L" if sign > 0 else ".R"
	var guard = Vector3(sign*0.17,1.32,0.27)
	var target = guard
	var pole = Vector3(sign*0.6,-1,-0.4)
	var palm = Vector3(-sign*0.22,0.7,1)
	var forward = Vector3.BACK
	var punch = Vector3(0.04*sign,1.35,0.79)
	if id == "throw":
		if sign < 0:
			target = path([[0,guard],[0.32,Vector3(-0.31,1.57,-0.18)],[0.45,Vector3(-0.38,1.64,0.05)],[0.60,punch],[0.76,Vector3(0.28,1.06,0.45)],[1,guard]],t)
			pole = Vector3(-1,-0.32,-0.3)
			palm = path([[0,palm],[0.32,Vector3(0,1,-0.45)],[0.6,forward],[0.8,Vector3(1,-1,0.25)],[1,palm]],t)
		else:
			target = path([[0,guard],[0.32,Vector3(0.17,1.3,0.54)],[0.6,Vector3(0.39,1.04,-0.1)],[1,guard]],t)
	elif id in ["rasengan","chidori"]:
		var hit = 0.625 if id == "rasengan" else 0.53
		if sign < 0:
			target = path([[0,Vector3(-0.08,1.02,0.32)],[0.19,Vector3(-0.10,1.07,0.33)],[hit-0.17,Vector3(-0.41,0.95,-0.19)],[hit,Vector3(-0.055,1.19,0.8)],[hit+0.10,Vector3(-0.06,1.22,0.74)],[1,guard]],t)
			palm = Vector3(0.1,0.12,1)
		else:
			target = path([[0,Vector3(0.09,1.24,0.34)],[0.20,Vector3(-0.02,1.26,0.39)],[hit-0.17,Vector3(0.18,1.22,0.52)],[hit,Vector3(0.44,1.04,-0.22)],[1,guard]],t)
			palm = Vector3(-0.6,-0.4,1)
	elif (id == "jab") == (sign > 0):
		if id == "launch": punch.y = 1.77
		var load_pos = Vector3(sign*0.32,0.98 if id == "launch" else 1.23,0.02)
		target = path([[0,guard],[0.23,load_pos],[0.5,punch],[0.59,punch],[0.86,guard],[1,guard]],t)
		palm = palm.lerp(forward,smoothstep(0.24,0.5,t)*(1-smoothstep(0.59,0.84,t)))
	else:
		target = guard.lerp(Vector3(sign*0.20,1.34,0.18),sin(PI*t))
	solve(side,target,pole,palm)

func close_fist(side, sign, amount):
	var wrist = point(bones["DEF-hand"+side])
	var front = (point(bones["DEF-f_middle.01"+side])-wrist).normalized()
	var across = point(bones["DEF-f_index.01"+side])-point(bones["DEF-f_pinky.01"+side])
	var inward = across.cross(front).normalized() * -sign
	for digit in ["index","middle","ring","pinky"]:
		var base = "DEF-f_"+digit
		var dirs = [inward+front*0.18, -front+inward*0.42, -inward-front*0.4]
		for j in 3:
			var i = bones[base+".0"+str(j+1)+side]
			var end = bones[base+".0"+str(j+2)+side] if j<2 else sk.get_bone_children(i)[0]
			aim(i,end,front.slerp(dirs[j].normalized(),amount))

func bake(body, player, prefix):
	sk = body.find_children("*","Skeleton3D",true,false)[0]
	space = body.global_transform.affine_inverse() * sk.global_transform
	for i in sk.get_bone_count():
		bones[String(sk.get_bone_name(i)).split("_0")[0]] = i
	for id in ["jab","cross","launch","air_hit","throw","rasengan" if prefix=="ninja" else "chidori"]:
		var key = prefix + "/" + id
		var clip = player.get_animation(key)
		var tracks = {}
		var fists = id in ["jab","cross","launch","air_hit","throw"]
		var sk_path = String(clip.track_get_path(0)).split(":")[0]
		for i in clip.get_track_count():
			if clip.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
			var name = String(clip.track_get_path(i).get_subname(0)).split("_0")[0]
			if name.trim_suffix(".R").trim_suffix(".L") in ["DEF-upper_arm","DEF-forearm","DEF-hand"]:
				tracks[i] = bones[name]
		if fists:
			for name in bones:
				if not name.begins_with("DEF-f_") or name.ends_with("_end"): continue
				var path_to_bone = NodePath(sk_path+":"+sk.get_bone_name(bones[name]))
				var track = clip.find_track(path_to_bone, Animation.TYPE_ROTATION_3D)
				if track < 0:
					track = clip.add_track(Animation.TYPE_ROTATION_3D)
					clip.track_set_path(track,path_to_bone)
					clip.track_insert_key(track,0,sk.get_bone_rest(bones[name]).basis.get_rotation_quaternion())
				tracks[track] = bones[name]
		player.play(key,0)
		var samples = []
		for f in 25:
			var t = f/24.0
			player.seek(t*clip.length,true)
			for idx in tracks.values():
				sk.set_bone_pose_rotation(idx,sk.get_bone_rest(idx).basis.get_rotation_quaternion())
			pose(id,t,1)
			pose(id,t,-1)
			if fists:
				close_fist(".L",1,1.0)
				close_fist(".R",-1,1.0 if id != "throw" else 0.6*(1-smoothstep(0.5,0.61,t)))
			var frame = {}
			for track in tracks:
				frame[track] = sk.get_bone_pose_rotation(tracks[track])
			samples.append(frame)
		player.stop()
		for track in tracks:
			while clip.track_get_key_count(track): clip.track_remove_key(track,0)
			for f in samples.size():
				clip.track_insert_key(track,clip.length*f/24.0,samples[f][track])
	player.play(prefix+"/idle",0)
	player.advance(0)
