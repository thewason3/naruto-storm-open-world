import bpy, glob, os
from math import radians, sin, cos, pi, acos, atan2, degrees, hypot
from mathutils import Quaternion, Vector, Matrix

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glob.glob("assets/characters/*sasuke*.glb")[0]), bone_heuristic='BLENDER')

rig = bpy.data.objects["Object_5"]
scene = bpy.context.scene
scene.render.fps = 24
bpy.ops.object.select_all(action='DESELECT')
for obj in bpy.data.objects:
    if obj == rig or obj.find_armature() == rig:
        obj.select_set(True)
bpy.context.view_layer.objects.active = rig
bones = {b.name.rsplit('_', 1)[0]: b for b in rig.pose.bones}
base = {k: b.matrix_basis.copy() for k, b in bones.items()}
axes = {k: b.matrix.to_quaternion() for k, b in bones.items()}
rig.animation_data_clear()
for k, b in bones.items():
    b.matrix_basis = base[k]

def turn(name, x=0, y=0, z=0):
    b = bones[name]
    q = Quaternion((1, 0, 0), radians(x)) @ Quaternion((0, 1, 0), radians(y)) @ Quaternion((0, 0, 1), radians(z))
    a = axes[name]
    b.rotation_mode = 'QUATERNION'
    b.rotation_quaternion = base[name].to_quaternion() @ a.inverted() @ q @ a
    b.keyframe_insert('rotation_quaternion', frame=frame)

rest_joint = rig.pose.bones["_rootJoint"].matrix.copy()
pivot = Vector((-0.869, 0.0, -0.4312))

def pose(lean=7, twist=0, drop=.18, left=(18, 52, 20), right=(10, 68, 20),
         legs=((20, 28), (6, 26)), roll=0, fall=0):
    joint = rig.pose.bones['_rootJoint']
    joint.matrix_basis = joint.bone.matrix_local.inverted() @ rest_joint
    rot = Quaternion((1, 0, 0), radians(fall))
    joint.matrix = Matrix.Translation(pivot + Vector((0, -.49 * abs(fall / 87.0) ** 4, 0))) @ rot.to_matrix().to_4x4() @ Matrix.Translation(-pivot) @ rest_joint
    joint.keyframe_insert('rotation_quaternion', frame=frame)
    joint.keyframe_insert('location', frame=frame)
    for key in ('DEF-spine', 'spine_fk.002'):
        turn(key, lean, twist, roll)
    turn('DEF-spine.006', -lean * .68, -twist * .65, -roll * .5)
    for side, sign, arm, leg in zip(('.L', '.R'), (1, -1), (left, right), legs):
        swing, bend, out = arm
        turn('DEF-upper_arm' + side, -swing - lean * .65, 0, sign * (90 - out))
        turn('DEF-forearm' + side, 0, sign * bend, 0)
        thigh, knee = leg
        turn('DEF-thigh' + side, -thigh, 0, -sign * 7)
        turn('DEF-shin' + side, knee)
        turn('DEF-foot' + side, thigh - knee)
        for finger in ('f_index', 'f_middle', 'f_ring', 'f_pinky'):
            for j in ('01', '02', '03'):
                key = 'DEF-' + finger + '.' + j + side
                if key in bones:
                    turn(key, 0, 0, sign * 28)

frame = 1
def clip(length, fn, step=2):
    global frame
    start = frame
    for i in range(0, length + 1, step):
        frame = start + i
        fn(i / length)
    frame += 1

def rest(t):
    # Calm Uchiha ready stance: slightly bladed torso, poised arms
    breath = sin(2 * pi * t)
    pose(4 + breath * 0.9, -12, .08, (-12 + breath, 18, 12), (4 - breath, 26, 14), ((10, 14), (2, 11)))

def step(phase, mode):
    length, contact, lift = [(5.5, .5, .52), (10.8, .22, 1.38), (8.5, .28, 1.04)][mode]
    ankle = length * contact * .5
    height = 2.21 if mode else 2.31
    if phase < contact:
        z = ankle - length * phase
    else:
        u = (phase - contact) / (1 - contact)
        z = -ankle * cos(pi * u) - .52 * sin(2 * pi * u)
        height -= lift * sin(pi * u) ** 2
    distance = min(2.715, hypot(height, z))
    upper, lower = 1.27, 1.46
    thigh = atan2(z, height) + acos((distance ** 2 + upper ** 2 - lower ** 2) / (2 * distance * upper))
    knee = acos((distance ** 2 - upper ** 2 - lower ** 2) / (2 * upper * lower))
    return degrees(thigh) - 8, degrees(knee) - 15

def stride(t, mode):
    wave = cos(2 * pi * t)
    legs = [step((t + offset) % 1, mode) for offset in (0, .5)]
    if mode == 2:
        arms = [(12 - sign * 53 * wave, 48 + sign * 14 * wave, 19) for sign in (1, -1)]
    elif mode == 1:
        arms = [(-54 + sign * wave * 6, 10, 14) for sign in (1, -1)]
    else:
        arms = [(-8 - sign * wave * 22, 18, 11) for sign in (1, -1)]
    pose((7, 33, 23)[mode], 6 * wave, .2, *arms, legs, 2 * wave)

def leap(t):
    tuck = sin(pi * t)
    pose(10 + 18 * tuck, -10 * tuck, .14, (-58 + 78 * t, 18, 24 + 24 * tuck),
         (46 - 80 * t, 28, 28 + 26 * tuck), ((14 + 58 * tuck, 24 + 58 * tuck), (8, 20 + 60 * tuck)))

def land(t):
    a = sin(pi * t) ** 2
    pose(5 + 28 * a, -6 * a, .18, (-8 - 38 * a, 20, 16 + 30 * a), (-6 - 38 * a, 18, 16 + 30 * a),
         ((9 + 34 * a, 12 + 64 * a), (6 + 33 * a, 11 + 60 * a)))

def sasuke_hit(t, i):
    a = sin(pi * t) ** 6
    load = max(0, sin(2*pi*t))
    if i == 0:
        # Crisp left strike
        pose(10 + 14 * a, 16*load -36 * a, .18, (22 + 78 * a, 65 - 60 * a, 20 - 14 * a), (-14, 78, 18), ((24, 34), (8, 28)))
    elif i == 1:
        # Sharp right cross/slash
        pose(12 + 16 * a, 42 * a - 18*load, .18, (-18, 82, 22), (24 + 82 * a, 70 - 66 * a, 24 - 16 * a), ((12, 30), (26, 36)))
    else:
        # Lion's Barrage high snap kick
        pose(8 - 34 * a, -38 * a, .15, (10, 88, 24), (-40, 32, 28), ((18, 32), (10 + 99 * sin(pi*t)**2, 28 + 72*sin(pi*t)**2 - 94*a)))

def chidori(t):
    # Low crouch into explosive right-hand Chidori thrust
    charge_p = min(1.0, t * 2.2)
    thrust = max(0.0, (t - 0.38) / 0.62)
    a = sin(pi * min(1.0, thrust)) ** 2
    pose(28 - 10 * a, -28 + 64 * a, .35,
         (-32 - 18 * a, 38, 28),
         (-25 + 118 * a, 88 - 80 * a, 18 - 10 * a),
         ((36 - 10 * a, 58 - 22 * a), (22 + 18 * a, 48 - 18 * a)))

def guard_pose(t):
    b = sin(2 * pi * t) * 1.5
    pose(12 + b, -14, .24, (52, 108, 6), (48, 112, 8), ((24, 42), (14, 38)))

def launch_pose(t):
    a = sin(pi * t) ** 2
    pose(-18 * a, -26 * a, .12, (24 + 45 * a, 50, 26), (-22, 65, 22), ((16, 28), (18 + 98 * a, 38 - 30 * a)))

def air_hit_pose(t):
    a = sin(pi * t) ** 2
    pose(16 - 24 * a, 44 * a, .15, (-24, 52, 34), (36 + 66 * a, 62 - 56 * a, 26), ((36, 62), (18 + 64 * a, 32)))

def throw_pose(t):
    a = sin(pi * t) ** 2
    pose(10 + 12 * a, 34 * a, .16, (-18, 62, 20), (30 + 74 * a, 76 - 70 * a, 16), ((18, 30), (10, 26)))

def getup_pose(t):
    fall_ang = -84 * (1.0 - t) ** 1.6
    pose(14 * t, 0, .2, (-12 + 32 * t, 45, 22), (-12 + 32 * t, 45, 22), ((26, 48), (18, 42)), 0, fall_ang)

# Exact same clip order & frame lengths as Naruto's CLIPS + 5 Phase 3 combat clips
clip(48, rest, 4)
clip(20, lambda t: stride(t, 0), 1)
clip(16, lambda t: stride(t, 1), 1)
clip(20, leap, 1)
clip(8, land, 1)
for i in range(3):
    clip(8, lambda t, idx=i: sasuke_hit(t, idx), 1)
clip(24, lambda t: pose(22 + 2 * sin(t * 2 * pi), -8, .48, (8, 98, 16), (8, 98, 16), ((36, 56), (26, 56))))
clip(16, chidori, 1)
clip(6, lambda t: pose(26 + 16 * sin(pi * t), 22, .65, (-48, 16, 38), (-64, 16, 38), ((45, 76), (26, 76)), 28 * sin(pi * t)))
clip(8, lambda t: pose(-28 * sin(pi * t), 18, .26, (-29, 41, 50), (-20, 35, 55)))
clip(16, lambda t: stride(t, 2), 1)
clip(24, lambda t: pose(5, 0, 2.84 * t * t, (-10, 15, 36), (-10, 15, 38), ((8, 17), (4, 9)), -6, -87 * t * t))
# Phase 3 clips: guard, launch, air_hit, throw, getup
clip(12, guard_pose, 2)
clip(10, launch_pose, 1)
clip(8, air_hit_pose, 1)
clip(8, throw_pose, 1)
clip(12, getup_pose, 2)

scene.frame_end = frame - 1
scene.frame_set(1)
bpy.ops.export_scene.gltf(
    filepath=os.path.abspath('assets/characters/sasuke_anim.glb'),
    use_selection=True,
    export_animation_mode='SCENE',
    export_frame_range=True,
    export_force_sampling=True,
    export_optimize_animation_size=True
)
print("SASUKE_EXPORT_DONE frames=", scene.frame_end)
