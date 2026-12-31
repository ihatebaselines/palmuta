extends SceneTree
func _init():call_deferred("go")
func go():
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	for c in h.room.get_children():
		if not c is MeshInstance3D:continue
		if c.name in ["Dop","Baie","Zavor"]:print(c.name," ",c.global_transform," ",c.get_aabb())
		for j in c.mesh.get_surface_count():
			var base=c.get_active_material(j)
			if not base:continue
			if base.resource_name=="Draperie":
				var a=c.mesh.surface_get_arrays(j)
				var v=a[0]
				var n=a[Mesh.ARRAY_INDEX]
				print(c.name," ",v.size()," ",n.size()," ",v[0]," ",v[35]," ",v[146 if v.size()>146 else -1]," ",c.global_position, " ", n.slice(0,6))
			if base.resource_name.begins_with("43") and base is StandardMaterial3D:
				var a=c.mesh.surface_get_arrays(j)
				print(c.name," ",base.resource_name," ",a[0]," ",a[4]," ",base.uv1_scale,base.cull_mode)
	h.queue_free()
	await process_frame
	quit()
