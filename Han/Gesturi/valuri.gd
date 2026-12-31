extends RefCounted
# Displacement slopes of the free surface in the local XZ plane.
# Samples never depend on the gameplay identity or strength of a drink.
var cup
var shader
var last=Vector3.ZERO
var velocity=Vector3.ZERO
var slope=Vector2.ZERO
var rate=Vector2.ZERO
var active=false
var motion=0
const W=12.
const DAMP=.28

func _init(node,material):
	cup=node
	shader=material

func reset():
	active=false
	velocity=Vector3.ZERO
	slope=Vector2.ZERO
	rate=Vector2.ZERO
	shader.set_shader_parameter("slope",slope)

func impact(dir):
	if motion==2:return
	rate.x+=dir*2.24

func update(dt,setting):
	motion=setting
	if not cup.is_visible_in_tree() or setting==2 or dt>.125:
		if active:reset()
		return
	var here=cup.global_position
	if not active or last.distance_squared_to(here)>.09:
		reset()
		active=true
		last=here
		return
	# A filtered velocity avoids jitter from sparse tween and physics samples.
	var instant=(here-last)/maxf(.001,dt)
	last=here
	var delta_v=(instant-velocity)*(1.-exp(-22.*dt))
	velocity+=delta_v
	var down=cup.global_basis.orthonormalized().transposed()*(Vector3.DOWN*9.81-delta_v/maxf(.001,dt))
	var target=(Vector2(down.x,down.z)/maxf(2.,-down.y)).limit_length(.208)
	var step_count=maxi(1,ceili(120.*dt))
	var step=dt/step_count
	for i in step_count:
		rate+=((target-slope)*W*W-2.*DAMP*W*rate)*step
		slope+=rate*step
	# 36.8 mm liquid radius, 6.6 mm headroom at the highest vertex.
	var level=shader.get_shader_parameter("level")
	var limit=clampf(.154+(1.-float(level))*.75,.154,.27) if level!=null else .154
	if slope.length_squared()>limit*limit:
		slope=slope.limit_length(limit)
		var normal=slope.normalized()
		rate-=normal*maxf(0.,rate.dot(normal))
	shader.set_shader_parameter("slope",slope*(.44 if setting==1 else 1.))
