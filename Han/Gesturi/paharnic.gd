extends "res://Han/Gesturi/articulatii.gd"
# World height of the bar in Blender/spatarie.py. Place the towel on top of
# the wood, while the apron and the body stay on the far side of the counter.
const COUNTER_TOP=1.1375
const SHEET=preload("res://Han/Gesturi/PurcarBar.png")

func setup(ch):
	attach(ch,["Corp","CotD","PalmăD","CotS","PalmăS"])
	set_bone_parent(3,0)
	for i in [1,3]:
		var side=-1. if i==1 else 1.
		set_bone_rest(i,Transform3D(Basis.IDENTITY,Vector3(side*.24,-.056,.035)))
		set_bone_rest(i+1,Transform3D(Basis.IDENTITY,Vector3(-side*.108,-.075,.102)))
	reset_bone_poses()

func build_surface(_id,tex):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var scale_factor=tex.get_meta("zoom")
	var size=tex.region.size*unit
	var floor_y=(COUNTER_TOP-actor.global_position.y)/scale_factor
	var cloth=tex.region.position.y>=780.
	var width=32
	for row in 33:
		for col in width+1:
			var uv=Vector2(col/float(width),row/32.)
			var x=uv.x
			var y=uv.y
			var lower=smoothstep(.43,.92,y)
			var hand=1.-smoothstep(.42,.60,x)
			var wrist=smoothstep(.54,.84,y)
			var right=lower*hand
			var left=lower-right
			var palm=maxf(right,left)*wrist
			st.set_bones(PackedInt32Array([0,1,3,2 if right>left else 4]))
			st.set_weights(PackedFloat32Array([1.-lower,right-palm if right>left else right,
				left if right>left else left-palm,palm]))
			st.set_uv((tex.region.position+tex.region.size*uv)/tex.atlas.get_size())
			st.set_normal(Vector3.BACK)
			var dy=(.5-y)*size.y
			var extension=smoothstep(.39,.97,y)
			var rise=floor_y+size.y*.5
			# One sleeve crosses the apron during the long wipe.
			var reach=smoothstep(.55,.95,y)*(1.-smoothstep(.67,.89,x))
			var depth=(.19*extension+.111*reach) if cloth else .124*extension
			dy+=(rise+.008)*pow(extension,1.32)
			if not cloth:dy-=.044*extension
			st.add_vertex(Vector3((x-.5)*size.x,dy,depth))
			if row and col:
				var k=row*(width+1)+col
				for v in [k-width-2,k-width-1,k,k-width-2,k,k-1]:st.add_index(v)
	return finish(st,tex)

func update(camera,motion):
	if not actor.visible or actor.animation not in [&"carpa",&"lustru",&"toarna"]:
		clear()
		return
	var tex=actor.sprite_frames.get_frame_texture(actor.animation,actor.frame)
	if not (tex is AtlasTexture and tex.atlas==SHEET):
		clear()
		return
	if not current:mount(tex.region.position,tex)
	global_rotation=Vector3(0.,camera.global_rotation.y,0.)
	var u=actor.frame_progress
	var speed=[1.,.51,0.][motion]
	var stroke=sin(PI*u)*speed
	var sweep=(smoothstep(.0,1.,u)-.5)*speed
	var a=actor.animation
	var direction=-1. if actor.frame%2 else 1.
	var pivot=get_bone_rest(2).origin
	var contact=a==&"carpa"
	if contact:
		direction=1. if actor.frame%4<2 else -1.
		pivot.x+=direction*.089*sweep
		pivot.z+=.017*stroke
	elif a==&"lustru":
		pivot.y+=.023*sweep*direction
	set_bone_pose_position(2,pivot)
	var twist=.185*stroke if a==&"toarna" and actor.frame==1 else .043*stroke*direction
	set_bone_pose_rotation(1,Quaternion(Vector3.BACK,0. if contact else -.034*stroke))
	set_bone_pose_rotation(2,Quaternion(Vector3.UP if contact else Vector3.BACK,twist))
	set_bone_pose_rotation(4,Quaternion(Vector3.BACK,.025*stroke*direction))
