import bpy,glob,os
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glob.glob("assets/characters/*sasuke*.glb")[0]),bone_heuristic='BLENDER')
from math import radians, sin, cos, pi, acos, atan2, degrees, hypot
from mathutils import Quaternion, Vector

rig = bpy.data.objects["Object_582"]
scene = bpy.context.scene
scene.render.fps = 24
bpy.ops.object.select_all(action='DESELECT')
for obj in bpy.data.objects:
    if obj == rig or obj.find_armature() == rig:
        obj.select_set(True)
bpy.context.view_layer.objects.active = rig
bones = {b.name.rsplit('_',1)[0]: b for b in rig.pose.bones}
# Preserve the neutral frame, including scale corrections on the imported rig.
base = {k:b.matrix_basis.copy() for k,b in bones.items()}
axes = {k:b.matrix.to_quaternion() for k,b in bones.items()}
rig.animation_data_clear()
for k,b in bones.items():
    b.matrix_basis = base[k]

def turn(name, x=0,y=0,z=0):
    b = bones[name]
    q = Quaternion((1,0,0), radians(x)) @ Quaternion((0,1,0), radians(y)) @ Quaternion((0,0,1), radians(z))
    a = axes[name]
    b.rotation_mode = 'QUATERNION'
    b.rotation_quaternion = base[name].to_quaternion() @ a.inverted() @ q @ a
    b.keyframe_insert('rotation_quaternion',frame=frame)

# Armature coordinates: -Y up, -Z forward. Angles describe flexion from neutral.
def pose(lean=8, twist=0, drop=.18, left=(22,65,24), right=(5,83,24),
         legs=((24,32), (6,32)), roll=0, fall=0, fingers=32, wrists=0):
    # The control and deformation chains share only the top joint.
    joint = rig.pose.bones['_rootJoint']
    joint.matrix_basis = joint.bone.matrix_local.inverted() @ rest_joint
    pivot = Vector((1.4714,0,.72))
    rot = Quaternion((1,0,0), radians(fall))
    from mathutils import Matrix
    joint.matrix = Matrix.Translation(pivot + Vector((0,-.49*abs(fall/87)**4,0))) @ rot.to_matrix().to_4x4() @ Matrix.Translation(-pivot) @ rest_joint
    joint.keyframe_insert('rotation_quaternion',frame=frame)
    joint.keyframe_insert('location',frame=frame)
    for key in ('DEF-spine','spine_fk.002'):
        turn(key,lean,twist,roll)
    turn('DEF-spine.006',-lean*.68,-twist*.65,-roll*.5)
    for side,sign,arm,leg in zip(('.L','.R'),(1,-1),(left,right),legs):
        swing,bend,out = arm
        turn('DEF-upper_arm'+side,-swing-lean*.65,0,sign*(90-out))
        # Elbow hinge rotates about body X after the shoulder swing.
        b = 'DEF-forearm'+side
        turn(b,0,sign*bend,0)
        turn('DEF-hand'+side,0,sign*wrists,0)
        thigh,knee = leg
        turn('DEF-thigh'+side,-thigh,0,-sign*7)
        turn('DEF-shin'+side,knee)
        turn('DEF-foot'+side,thigh-knee)
        for finger in ('f_index','f_middle','f_ring','f_pinky'):
            for j in ('01','02','03'):
                key='DEF-'+finger+'.'+j+side
                if key in bones: turn(key,0,0,sign*(6 if finger in ('f_index','f_middle') and fingers<10 else max(18,fingers)))

rest_joint=rig.pose.bones["_rootJoint"].matrix.copy()
frame=1
def clip(length,fn,step=2):
    global frame
    start=frame
    for i in range(0,length+1,step):
        frame=start+i
        fn(i/length)
    frame+=1

def rest(t):
    breath=sin(2*pi*t)
    pose(3+breath, -3, .06, (-7+breath,12,10),(-9-breath,14,11),((7,10),(1,9)))

def step(phase,mode):
    # Solve each knee from the planted ankle trajectory. Dimensions in rig units.
    length,contact,lift = [(5.5,.5,.52),(10.8,.22,1.38),(8.5,.28,1.04)][mode]
    ankle = length*contact*.5
    height = 2.21 if mode else 2.31
    if phase < contact:
        z = ankle-length*phase
    else:
        u=(phase-contact)/(1-contact)
        z = -ankle*cos(pi*u) - .52*sin(2*pi*u)
        height -= lift*sin(pi*u)**2
    distance = min(2.715,hypot(height,z))
    upper,lower = 1.27,1.46
    thigh = atan2(z,height)+acos((distance**2+upper**2-lower**2)/(2*distance*upper))
    knee = acos((distance**2-upper**2-lower**2)/(2*upper*lower))
    return degrees(thigh)-8, degrees(knee)-15

def stride(t,mode):
    wave=cos(2*pi*t)
    legs=[step((t+offset)%1,mode) for offset in (0,.5)]
    if mode==2:
        arms=[(12-sign*53*wave,48+sign*14*wave,19) for sign in (1,-1)]
    elif mode==1:
        arms=[(-51+sign*wave*8,8,15) for sign in (1,-1)]
    else:
        arms=[(-6-sign*wave*27,22,11) for sign in (1,-1)]
    pose((8,31,23)[mode],7*wave,.2,*arms,legs,2*wave)

def leap(t):
    tuck=sin(pi*t)
    pose(9+18*tuck,-8*tuck,.14,(-64+84*t,16,26+26*tuck),
         (50-86*t,30,31+28*tuck),((12+60*tuck,25+59*tuck),(7,21+63*tuck)))
def land(t):
    a=sin(pi*t)**2
    pose(4+29*a,0,.18,(-5-40*a,18,16+32*a),(-7-40*a,16,16+32*a),
         ((8+35*a,12+65*a),(5+34*a,11+61*a)))
clip(48,rest,4)
clip(20,lambda t:stride(t,0),1)
clip(16,lambda t:stride(t,1),1)
clip(20,leap,1)
clip(8,land,1)
def hit(t,i):
    # Draw back, extend on frame four and fold back into guard.
    load=max(0,sin(2*pi*t))
    snap=sin(pi*t)**6
    weight=sin(pi*t)**2
    guard=(26-14*snap,92,14+9*weight)
    if i==2:
        pose(8-23*weight,12*load-35*weight,.15,guard,(-38*weight,75-45*weight,20+28*weight),
             ((18,30),(8+98*weight,26+76*weight-96*snap)),9*weight)
    else:
        arm=(21-25*load+68*snap,78+16*load-73*snap,19-14*snap)
        pose(8+9*weight,(1 if i else -1)*((35 if i else 23)*weight-18*load),.18,
             arm if not i else guard,guard if not i else arm,((21+9*weight,34),(8,30-15*weight)),3*weight)
def signs(t):
    wave=sin(4*pi*t)
    pose(12,5*wave,.2,(36+12*wave,86-14*wave,4),(36-12*wave,86+14*wave,4),
         ((28,45),(15,36)),fingers=5,wrists=22+16*cos(4*pi*t))
def spiral(t):
    # Gather in the right palm, draw back, then drive through at frame 10.
    gather=min(1,t*6)*max(0,1-t*2)
    drive=max(0,1-abs(t-.625)/.25)**2
    low=sin(pi*t)
    pose(8+20*low,-26*low+58*drive,.2,(23+44*gather-58*drive,82-60*drive,8+27*drive),
         (16+28*gather-40*low+108*drive,76-30*low-39*drive,10+13*low-18*drive),
         ((20+22*low,34+24*low),(8-15*low,26-19*low)),6*low,fingers=14,wrists=16*gather)
for i in range(3):clip(8,lambda t:hit(t,i),1)
clip(24,signs,1)
clip(16,spiral,1)
clip(6,lambda t:pose(28+16*sin(pi*t),21,.69,(-50,14,40),(-66,14,39),((47,80),(28,80)),30*sin(pi*t)))
clip(8,lambda t:pose(-28*sin(pi*t),18,.26,(-29,41,50),(-20,35,55)))
clip(16,lambda t:stride(t,2),1)
clip(24,lambda t:pose(5,0,2.84*t*t,(-10,15,36),(-10,15,38),((8,17),(4,9)),-6,-87*t*t))
# Phase 3 combat clips appended after existing timeline (preserves Beta 04 offsets)
clip(12,lambda t:pose(12+1.5*sin(2*pi*t),-12,.24,(52,108,6),(48,112,8),((24,42),(14,38))),2)
clip(10,lambda t:pose(-18*sin(pi*t)**2,-24*sin(pi*t)**2,.12,(24+48*sin(pi*t)**2,50,24),(-20,65,22),((16,28),(18+98*sin(pi*t)**2,36-28*sin(pi*t)**2))),1)
clip(8,lambda t:pose(16-24*sin(pi*t)**2,42*sin(pi*t)**2,.15,(-24,52,32),(34+66*sin(pi*t)**2,62-56*sin(pi*t)**2,26),((36,60),(18+64*sin(pi*t)**2,32))),1)
clip(8,lambda t:pose(10+12*sin(pi*t)**2,34*sin(pi*t)**2,.16,(-18,62,20),(30+74*sin(pi*t)**2,76-70*sin(pi*t)**2,16),((18,30),(10,26))),1)
clip(12,lambda t:pose(14*t,0,.2,(-12+32*t,45,22),(-12+32*t,45,22),((26,48),(18,42)),0,-84*(1-t)**1.6),2)
scene.frame_end=frame-1
scene.frame_set(1)
print('ROOT',bones['root'].head,rig.matrix_world,bones['DEF-foot.L'].head)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/characters/runner.glb'),use_selection=True,export_animation_mode='SCENE',export_frame_range=True,export_force_sampling=True,export_optimize_animation_size=True)
