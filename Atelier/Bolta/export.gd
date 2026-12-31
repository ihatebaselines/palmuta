extends SceneTree
func _init():
	var n=preload("res://Atelier/Bolta/decor.gd").new()
	n.create()
	var packed=PackedScene.new()
	var result=packed.pack(n)
	if result==OK:result=ResourceSaver.save(packed,"res://Atelier/Bolta/components.tscn")
	print("Scene ",result," children ",n.get_child_count())
	n.free()
	quit(result)
