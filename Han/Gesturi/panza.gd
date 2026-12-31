extends RefCounted
# Displacements in metres, relative to the stitched pleats. The tie stays
# anchored. The lighter hem lags the upper panel and loses energy to drag.
var upper=Vector2.ZERO
var hem=Vector2.ZERO
var speed=Vector2.ZERO
var lower_speed=Vector2.ZERO
var normal:Vector3
var along:Vector3
var anchor:Vector3
var edge:Vector3
var phase:float
var bone:int
var previous_amount=1.

func _init(rig,index,broad):
	bone=index*2+1
	anchor=rig.get_bone_rest(bone).origin
	edge=rig.get_bone_rest(bone+1).origin
	along=Vector3.RIGHT if broad else Vector3.BACK
	normal=Vector3.UP.cross(along)
	phase=anchor.x*.79+anchor.z*.6

func move_cloth(rig,dt,seconds,amount,player,air):
	if amount==0.:
		if previous_amount!=0.:
			upper=Vector2.ZERO
			hem=Vector2.ZERO
			speed=Vector2.ZERO
			lower_speed=Vector2.ZERO
			rig.set_bone_pose_position(bone,anchor)
			rig.set_bone_pose_position(bone+1,edge)
		previous_amount=0.
		return
	previous_amount=amount
	var breeze=.67+.31*sin(.86*seconds+phase)
	var target=Vector2(.046*sin(2.94*seconds+phase),.021*cos(3.2*seconds+phase))*breeze
	var passing=rig.to_global(edge)-player.global_position-Vector3.UP*1.12
	var wake=(1.-smoothstep(.26,1.58,passing.length()))*player.velocity
	var drift=rig.global_basis.inverse()*(air+wake*.013)
	target=(target+Vector2(drift.dot(normal),drift.dot(along))).limit_length(.076)*amount
	# Limit the substep even after a freeze or window resize.
	var steps=maxi(1,ceili(dt*90.))
	var step=dt/steps
	for i in steps:
		speed+=((target-upper)*81.-speed*9.1)*step
		upper+=speed*step
		lower_speed+=((.64*upper+.22*target-hem)*45.-lower_speed*5.7)*step
		hem+=lower_speed*step
	rig.set_bone_pose_position(bone,anchor+normal*upper.x+along*upper.y)
	rig.set_bone_pose_position(bone+1,edge+normal*hem.x+along*hem.y)
