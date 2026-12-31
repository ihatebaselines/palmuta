extends SceneTree
func _init():call_deferred("go")
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	var h=load("res://main.tscn").instantiate()
	# These detached nodes are normally adopted by _ready. Free them before
	# turning scripts off for this editor-only simulation.
	var extras=h.aftermath
	for item in [extras.sleep,extras.shower,extras.drops,extras.guest,extras]:
		item.free()
	for obj in [h]+h.find_children("*","",true,false):
		if obj.get_script():obj.set_script(null)
		if obj is CanvasLayer:obj.hide()
	root.add_child(h)
	await process_frame
	var cam=h.get_node("Privire")
	cam.make_current()
	var count={}
	var paths={}
	var meshes=0
	var errors=0
	for obj in h.get_node("Sala/Hanul").find_children("*","MeshInstance3D",true,false):
		if not obj.mesh:continue
		meshes+=1
		for i in obj.mesh.get_surface_count():
			if obj.get_surface_override_material(i):errors+=1
			var mat=obj.get_active_material(i)
			if not mat:continue
			var tag=mat.resource_name
			count[tag]=count.get(tag,0)+1
			if tag in ["GeamInterior","GeamExterior","05-Scoarta"]:
				paths[tag]=mat.albedo_texture.resource_path if mat is StandardMaterial3D else mat.shader.resource_path
	print("MESHES ",meshes," CARPETS ",count.get("05-Scoarta",0)," WINDOWS ",count.get("GeamInterior",0)," ",count.get("GeamExterior",0))
	print(paths)
	if meshes<74 or count.get("05-Scoarta",0)<1 or count.get("GeamInterior",0)!=4 or count.get("GeamExterior",0)!=2:errors+=1
	for point in [["EditorCovoare",Vector3(.96,4.76,1.89),Vector3(.29,.26,-.321),71.],["EditorGeamuri",Vector3(-8.37,1.66,1.29),Vector3(-9.9,2.079,1.12),64.],["EditorPendula",Vector3(-10.1,-1.55,7.109),Vector3(-11.92,-1.56,7.109),61.],["EditorBeci",Vector3(-10.96,-1.55,6.777),Vector3(-11.09,-1.72,16.5),67.]]:
		cam.position=point[1]
		cam.look_at(point[2])
		cam.fov=point[3]
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://Preview/Bolta/"+point[0]+".jpg",.97)
	print("EDITOR errors ",errors)
	h.queue_free()
	await process_frame
	quit(errors)
