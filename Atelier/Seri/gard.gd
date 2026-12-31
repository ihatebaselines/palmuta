extends SceneTree
func _init():
	var d=preload("res://Decor/Fuga.glb").instantiate()
	var s=d.get_node("Serpentine")
	print(s.transform," ",s.get_aabb())
	for j in s.mesh.get_surface_count():
		var surf=s.mesh.surface_get_arrays(j)
		print(j,": ",s.mesh.surface_get_material(j).resource_name," ",surf[0].size())
	d.free()
	quit()
