extends "res://Han/Gesturi/articulatii.gd"
# Arm landmarks in the 410-unit reference square. The right arm is on camera left.
# The static torso has zero weight on the shoulder chain.
const SLEEVE=[0.,-13.,-2.,1.,-11.,-8.,0.,-5.]
var target_side=0.

func setup(ch):
	attach(ch,["Trunchi","Umăr","Cot","Palmă","Degete"])

func point(x,y,z):
	return Vector3(x-205.,410.-y,z)*unit

func prepare(id,texture):
	var dx=SLEEVE[id]
	var joints=[point(98.+dx,193.,6.),point(77.+dx,270.,58.),
		point(119.+dx,292.,135.),point(153.+dx,302.,178.)]
	var parent_pos=Vector3.ZERO
	for i in joints.size():
		set_bone_rest(i+1,Transform3D(Basis.IDENTITY,joints[i]-parent_pos))
		parent_pos=joints[i]
	reset_bone_poses()
	mount(id,texture)

func build_surface(id,texture):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cells=44
	for row in cells+1:
		for col in cells+1:
			var uv=Vector2(col,row)/float(cells)
			var p=uv*410.
			var x=p.x-SLEEVE[id]
			var edge=146.+115.*smoothstep(278.,389.,p.y)
			var arm=(1.-smoothstep(edge-17.,edge+15.,x))*smoothstep(165.,264.,p.y)
			var forearm=arm*smoothstep(222.,304.,p.y)
			var palm=forearm*smoothstep(301.,360.,p.y)
			var tips=palm*smoothstep(354.,398.,p.y)
			var weights=PackedFloat32Array([1.-arm,arm-forearm,forearm-palm,palm-tips])
			if tips>0.:
				# At the cuff, move to the next four influences.
				weights=PackedFloat32Array([1.-arm,arm-palm,palm-tips,tips])
				st.set_bones(PackedInt32Array([0,2,3,4]))
			else:st.set_bones(PackedInt32Array([0,1,2,3]))
			st.set_weights(weights)
			st.set_uv((texture.region.position+texture.region.size*uv)/texture.atlas.get_size())
			st.set_normal(Vector3.BACK)
			var depth=arm*(15.+(p.y-217.)*1.08)
			var lift=arm*maxf(0.,p.y-262.)*.70
			st.add_vertex(point(p.x,p.y-lift,depth))
			if row and col:
				var k=row*(cells+1)+col
				for v in [k-cells-2,k-cells-1,k,k-cells-2,k,k-1]:st.add_index(v)
	return finish(st,texture)

func update(id,camera,motion):
	if not actor.visible or actor.animation not in [&"fenta",&"scapare",&"inchidere"]:
		clear()
		return
	var tex=actor.sprite_frames.get_frame_texture(actor.animation,actor.frame)
	if not tex.has_meta("extended"):
		clear()
		return
	if not current:prepare(id,tex)
	global_rotation=Vector3(0.,camera.global_rotation.y,0.)
	var u=actor.frame_progress
	var thrust=smoothstep(.0,.36,u)*(1.-smoothstep(.59,1.,u))
	var force=[1.,.51,0.][motion]
	var retreat=(1.-thrust)*force
	var miss=actor.animation==&"scapare"
	var impact=actor.animation==&"inchidere"
	var aim=(target_side if miss else .13)*force
	var roll=.12*sin(PI*u)*force if miss else .0
	# Stop above the rim during a feint, make contact only on a finishing blow.
	var drop=.27 if impact else (.12 if miss else .018)
	var brake=force*.05*sin((u-.35)*PI*6.)*smoothstep(.34,.45,u)*(1.-smoothstep(.45,.71,u))
	set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(-.26*retreat,aim*thrust,roll)))
	set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-.34*retreat+drop*thrust+brake,.07*thrust,-roll*.46)))
	set_bone_pose_rotation(3,Quaternion.from_euler(Vector3(.21*retreat-brake*1.3,roll,roll)))
	set_bone_pose_rotation(4,Quaternion(Vector3.RIGHT,-.18*retreat+.11*force*sin(PI*u)))
