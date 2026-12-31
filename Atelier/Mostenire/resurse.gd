extends SceneTree
var textures=[]
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func scan(dir):
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".import"):continue
		var path=dir.path_join(f.trim_suffix(".import"))
		if not ResourceLoader.has_cached(path):continue
		var t=load(path)
		if t is Texture2D and t.get_width()*t.get_height()>=512*512:textures.append([t.get_width()*t.get_height(),path,t.get_width(),t.get_height()])
	for f in DirAccess.get_directories_at(dir):
		if f not in ["Atelier",".godot",".git"]:scan(dir.path_join(f))
func go():
	var h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	var cat=h.breeze.cat
	for rig in cat.model.find_children("*","Skeleton3D",true,false):
		for b in rig.get_bone_count():print(rig.get_bone_name(b)," ",rig.get_bone_global_rest(b).origin)
	print(cat.player.get_animation_list())
	for i in 31:print(i," ",h.bottle_at(i).mesh.get_aabb().size)
	scan("res://")
	textures.sort_custom(func(a,b):return a[0]>b[0])
	for t in textures:print(t)
	h.queue_free()
	for j in 5:await process_frame
	quit()
