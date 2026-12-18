import bpy,glob,os
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(glob.glob("assets/characters/*sasuke*.glb")[0]),bone_heuristic='BLENDER')
from math import radians, sin, cos, pi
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
         legs=((24,32), (6,32)), roll=0, fall=0):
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
        thigh,knee = leg
        turn('DEF-thigh'+side,-thigh,0,-sign*7)
        turn('DEF-shin'+side,knee)
        turn('DEF-foot'+side,thigh-knee)
        for finger in ('f_index','f_middle','f_ring','f_pinky'):
            for j in ('01','02','03'):
                key='DEF-'+finger+'.'+j+side
                if key in bones: turn(key,0,0,sign*32)

rest_joint=rig.pose.bones["_rootJoint"].matrix.copy()
frame=1
def clip(length,fn,step=2):
    global frame
    start=frame
    for i in range(0,length+1,step):
        frame=start+i
        fn(i/length)
    frame+=1

clip(48,lambda t:pose(8+2*sin(t*2*pi),-9,.18+.045*cos(t*2*pi)),4)
def stride(t,run):
    s=sin(2*pi*t)
    c=cos(2*pi*t)
    legs=[]
    for sign in (1,-1):
        flex=max(0,-sign*c)
        legs.append((12+sign*s*(46 if run else 29)+flex*18,14+flex*(86 if run else 48)))
    arms=[(-50+sign*s*8,9,22) if run else (4-sign*s*32,24,14) for sign in (1,-1)]
    pose(36 if run else 10,9*s,.12+.17*c*c,*arms,legs,4*s)
clip(20,lambda t:stride(t,False))
clip(12,lambda t:stride(t,True),1)
clip(12,lambda t:pose(14+14*t,-12,.16,(-42+24*t,20,50),(42-42*t,58,26),((65-36*t,85-22*t),(2+25*t,59))))
clip(8,lambda t:pose(10+25*sin(pi*t),0,.18+.63*sin(pi*t),legs=((45,77),(43,78))))
def hit(t,i):
    a=sin(pi*t)**2
    arm=(15+78*a,72-68*a,22-16*a)
    guard=(0,95,20)
    if i==2:
        pose(8-30*a,-32*a,.15,guard,(-35,30,26),((18,31),(8+103*a,26-21*a)))
    else:
        pose(8+13*a,(1 if i else -1)*32*a,.18,arm if not i else guard,guard if not i else arm)
for i in range(3):clip(8,lambda t:hit(t,i),1)
clip(24,lambda t:pose(23+2*sin(t*2*pi),0,.52,(4,105,16),(4,105,16),((39,61),(27,61))))
clip(16,lambda t:hit(t,1))
clip(6,lambda t:pose(28+16*sin(pi*t),21,.69,(-50,14,40),(-66,14,39),((47,80),(28,80)),30*sin(pi*t)))
clip(8,lambda t:pose(-28*sin(pi*t),18,.26,(-29,41,50),(-20,35,55)))
clip(24,lambda t:pose(5,0,2.84*t*t,(-10,15,36),(-10,15,38),((8,17),(4,9)),-6,-87*t*t))
scene.frame_end=frame-1
# Ground each stance using the lower ankle, retaining flight during jumps.
joint=rig.pose.bones['_rootJoint']
for f in range(1,scene.frame_end-24):
    scene.frame_set(f)
    if 84 <= f <= 96: continue
    height = -max(bones['DEF-foot'+side].head.y for side in ('.L','.R'))
    joint.location = base[''].translation + joint.bone.matrix_local.to_quaternion().inverted() @ Vector((0,height-.305,0))
    joint.keyframe_insert('location',frame=f)

scene.frame_set(1)
print('ROOT',bones['root'].head,rig.matrix_world,bones['DEF-foot.L'].head)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/characters/runner.glb'),use_selection=True,export_animation_mode='SCENE',export_frame_range=True,export_force_sampling=True,export_optimize_animation_size=True)
