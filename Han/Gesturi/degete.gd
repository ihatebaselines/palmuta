extends "res://Han/Gesturi/articulatii.gd"
# Wrist, knuckle and distal joint in pixels on each opponent's watch pose.
# The knuckle rolls forward over the table. The index follows independently.
const PIVOTS=[
	[Vector2(154,391),Vector2(215,339),Vector2(247,332)],
	[Vector2(83,388),Vector2(125,336),Vector2(151,324)],
	[Vector2(82,385),Vector2(130,332),Vector2(162,320)],
	[Vector2(80,386),Vector2(120,337),Vector2(148,327)],
	[Vector2(108,393),Vector2(151,350),Vector2(180,340)],
	[Vector2(110,393),Vector2(150,349),Vector2(179,340)],
	[Vector2(127,392),Vector2(191,337),Vector2(222,332)],
	[Vector2(137,392),Vector2(182,340),Vector2(209,333)]
]
func setup(ch):
	attach(ch,["Cot","Carp","Arătător","Vârf"])

func point(p,z):
	return Vector3(p.x-206.,413.6-p.y,z)*unit

func prepare(id):
	var pivots=PIVOTS[id]
	var base=Vector3.ZERO
	for i in 3:
		var joint=point(pivots[i],[1.,11.,14.][i])
		set_bone_rest(i+1,Transform3D(Basis.IDENTITY,joint-base))
		base=joint
	reset_bone_poses()
	mount(id,actor.sprite_frames.get_frame_texture("pandeste",0))

func build_surface(id,tex):
	var pivots=PIVOTS[id]
	# A raised palm and curved fingers, with the original glove/cuff as the
	# diffuse map. Only the hand needs close rings. Face and torso stay rigid.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wrist=pivots[0]
	var knuckle=pivots[1]
	var tip=pivots[2]
	var cols=[0.,wrist.x-48.]
	for i in 39:cols.append(wrist.x-41.+i*5.)
	cols.append(412.)
	var rows=[0.,234.,260.,274.]
	for i in 28:rows.append(279.+i*5.)
	var width=cols.size()
	for j in rows.size():
		for i in width:
			var p=Vector2(cols[i],rows[j])
			var edge=Geometry2D.get_closest_point_to_segment(p,wrist,knuckle)
			var finger=Geometry2D.get_closest_point_to_segment(p,knuckle,tip+Vector2(21.,10.))
			var palm=(1.-smoothstep(27.,62.,p.distance_to(edge)))*smoothstep(-36.,12.,p.x-wrist.x)
			var index=(1.-smoothstep(11.,31.,p.distance_to(finger)))*smoothstep(-14.,19.,p.x-knuckle.x)
			var nail=index*smoothstep(-10.,10.,p.x-tip.x)
			var hand=palm*(1.-index)
			st.set_bones(PackedInt32Array([0,1,2,3]))
			st.set_weights(PackedFloat32Array([1.-index-hand,hand,index-nail,nail]))
			st.set_uv((tex.region.position+p)/tex.atlas.get_size())
			st.set_normal(Vector3.BACK)
			st.add_vertex(point(p,hand*11.+index*15.))
			if i and j:
				var q=j*width+i
				for v in [q-width-1,q-width,q,q-width-1,q,q-1]:st.add_index(v)
	return finish(st,tex)

func tap(id,camera,amount):
	if not current:prepare(id)
	global_rotation=Vector3(0.,camera.global_rotation.y,0.)
	set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(-.14,0.,-.107)*amount))
	set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-.36,.086,-.27)*amount))
	set_bone_pose_rotation(3,Quaternion.from_euler(Vector3(-.45,0.,-.13)*amount))
