extends SkeletonModifier3D
# Add turn lag and a swinging bell after the authored gait. Skeleton3D restores
# the clip pose after skinning, so this never changes the imported animations.
var joints=PackedInt32Array()
var bell:int
var previous:Transform3D
var last_velocity=Vector3.ZERO
var turn=0.
var swing=0.
var speed=0.
var velocity=0.
var strength=1.
var moving=false

func setup(rig,body):
	previous=body
	for i in 10:joints.append(rig.find_bone("Coada"+str(i)))
	bell=rig.find_bone("Clopot")
	rig.add_child(self)

func sample(body,dt,walking,intensity):
	if dt<=0.:return
	var forward=body.basis.x
	var spin=previous.basis.x.signed_angle_to(forward,Vector3.UP)/dt
	var travel=(body.origin-previous.origin)/dt
	previous=body
	strength=intensity
	moving=walking
	var change=(travel-last_velocity).dot(forward)
	last_velocity=travel
	if dt>.15 or strength==0.:
		turn=0.
		swing=0.
		speed=0.
		velocity=0.
		return
	# Angular response in radians. The impulse is proportional to the change
	# of speed on takeoff and landing, independent of the frame interval.
	var target=clampf(-spin*.107,-.79,.79) if moving else .0
	velocity+=clampf(change,-3.,3.)*2.7
	var steps=maxi(1,ceili(120.*dt))
	var step=dt/steps
	for i in steps:
		speed+=((target-turn)*115.-speed*13.)*step
		turn+=speed*step
		velocity-=step*(213.*sin(swing)+velocity*6.8)
		swing+=velocity*step

func _process_modification_with_delta(_dt):
	if strength==0. or (absf(turn)<.001 and absf(swing)<.001):return
	var rig=get_skeleton()
	# The Blender rig's local Z is vertical and its Y runs across the chest.
	for i in joints.size():
		var joint=joints[i]
		var angle=turn*strength*(.058+.0093*i)
		rig.set_bone_pose_rotation(joint,Quaternion(Vector3.BACK,angle)*rig.get_bone_pose_rotation(joint))
	var tilt=clampf(swing,-.48,.48)*strength
	rig.set_bone_pose_rotation(bell,Quaternion(Vector3.UP,tilt)*rig.get_bone_pose_rotation(bell))
