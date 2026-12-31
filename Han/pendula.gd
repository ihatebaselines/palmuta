extends Skeleton3D

# Clock face points along +X. Each rigid part follows its own local axle.
const START_SECONDS := 11 * 3600 + 10 * 60
const SWING := 0.187
var elapsed := 0.0

func _process(dt: float) -> void:
	elapsed = fmod(elapsed + dt, 43200.0)
	if not is_visible_in_tree():
		return
	var seconds := START_SECONDS + elapsed
	# Release the escapement on each beat, with a slight spring return.
	var fraction := elapsed - floorf(elapsed)
	var tick := floorf(seconds) + 1.055 * smoothstep(0.0, 0.092, fraction) - 0.055 * smoothstep(0.092, 0.155, fraction)
	set_bone_pose_rotation(0, Quaternion(Vector3.RIGHT, -TAU * fmod(seconds, 43200.0) / 43200.0))
	set_bone_pose_rotation(1, Quaternion(Vector3.RIGHT, -TAU * fmod(seconds, 3600.0) / 3600.0))
	set_bone_pose_rotation(2, Quaternion(Vector3.RIGHT, -TAU * fmod(tick, 60.0) / 60.0))
	set_bone_pose_rotation(3, Quaternion(Vector3.RIGHT, SWING * sin(PI * elapsed)))
