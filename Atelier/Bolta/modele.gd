extends SceneTree
func _init():call_deferred("go")
func go():
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	var atlas=Image.create(1280,640,false,Image.FORMAT_RGBA8)
	for i in 8:
		var art=h.cast_art[i]
		var tex=art.get_frame_texture("asteptare",0)
		var pic=Image.load_from_file(tex.atlas.resource_path)
		pic=pic.get_region(tex.region)
		pic.convert(Image.FORMAT_RGBA8)
		print("ID ",i," ",pic.get_size()," ",art.get_animation_names())
		pic.resize(320,320,Image.INTERPOLATE_LANCZOS)
		atlas.blit_rect(pic,Rect2i(0,0,320,320),Vector2i(i%4,i>>2)*320)
	atlas.save_png("res://Atelier/Bolta/Masa.png")
	for node in h.room.get_children():
		if not node is MeshInstance3D:continue
		for i in node.mesh.get_surface_count():
			var m=node.get_active_material(i)
			if not m:continue
			var key=m.resource_name+" "+m.resource_path
			if m is StandardMaterial3D and m.albedo_texture:key+=" "+m.albedo_texture.resource_path
			if not ("Drap" in key or "Perdea" in key or "43" in key or "Rub" in key or "Geam" in key or node.name in ["Geamuri","Galerie","Ferestre","Sala"]):continue
			print(node.name," ",i," ",key," ",node.mesh.surface_get_array_len(i))
	h.queue_free()
	await process_frame
	quit()
