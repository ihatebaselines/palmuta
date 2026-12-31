extends SceneTree
func _init():call_deferred("go")
func go():
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	for n in h.weather+h.sprint.get_child(0).get_children()+[h.get_node("Orizont"),h.get_node("Poarta")]:
		if not n is MeshInstance3D:
			print(n.name," ",n.get_class()," ",n.get_child_count())
			continue
		var m=[]
		for surf in n.mesh.get_surface_count():
			var mat=n.get_active_material(surf)
			if not mat:continue
			m.append(mat.resource_name)
		print(n.name," ",n.get_aabb()," ",m)
	for art in h.cast_art:print(art.get_animation_names())
	print(h.get_node("Exterior/Ploaie").get_class())
	h.queue_free()
	await create_timer(.2).timeout
	quit()