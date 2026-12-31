extends MultiMeshInstance3D

# One instanced burst per affected vessel. For a spill, detach from the hand
# before integrating gravity. Small vertical splashes instead bead on the lip.
var age=0.
var spill=false
var foam=false
var lip=.052
var radius=.037

static func burst(cup,color:Color,overflow=false,pour=false):
	var spray=new()
	cup.add_child(spray)
	spray.cast_shadow=SHADOW_CASTING_SETTING_OFF
	spray.spill=overflow
	spray.foam=pour
	if overflow:
		spray.top_level=true
		spray.global_position=cup.to_global(Vector3(.03,.05,0))
		spray.lip=0.
	var drop=SphereMesh.new()
	drop.radius=1.
	drop.height=2.
	drop.radial_segments=7
	drop.rings=4
	var mat=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.emission_enabled=true
	mat.emission=color.lightened(.12)
	mat.emission_energy_multiplier=.59
	mat.roughness=.08
	drop.material=mat
	spray.multimesh=MultiMesh.new()
	spray.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	spray.multimesh.mesh=drop
	spray.multimesh.instance_count=17 if overflow or pour else 8
	spray._process(0.)

func _process(dt):
	age+=dt
	if age>1.46:
		queue_free()
		return
	for i in multimesh.instance_count:
		var t=maxf(0.,age-(.034 if foam else .007)*i)
		var heading=Vector3(cos(i*2.39),0.,sin(i*2.39))
		var p=Vector3.UP*lip
		var size=.0019+.0013*absf(sin(i*3.48))
		var stretch=1.
		if spill:
			p+=(Vector3(.32,.23,.03)+heading*.21)*t-Vector3.UP*4.9*t*t
			size*=1.-smoothstep(.19,.42,t)
			stretch=1.+t*7.
		else:
			var speed=.61+.37*absf(cos(i*1.28))
			var u=minf(1.,t*4.9/speed)
			p+=heading*lerpf(.008,radius,u)
			p.y+=maxf(0.,t*(speed-t*4.9))
			stretch=lerpf(1.7,.67,u)
			var cling=smoothstep(.22,1.3,t)
			if i%3==0:
				p.y-=cling*.016
				p-=heading*.002*cling
				size*=1.-cling
			else:size*=1.-smoothstep(.14,.29,t)
		if t<=0.:size=0.
		var scale_xyz=Vector3(1.,stretch,1.)*maxf(.00001,size)
		multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(scale_xyz),p))
