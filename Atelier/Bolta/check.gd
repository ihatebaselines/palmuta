extends SceneTree
func _init():call_deferred("go")
func go():
	var h=preload("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	print(h.details.get_node("Fitile1").multimesh.get_instance_transform(0))
	for x in h.room.get_children():
		if x is MeshInstance3D:print(x.name," ",x.position.snapped(Vector3.ONE*.1)," ",x.mesh.get_surface_count())
	h.queue_free()
	await process_frame
	quit()