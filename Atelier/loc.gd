extends SceneTree
func _init():
	var h=load("res://main.tscn").instantiate()
	var guest=h.get_node("Sala/Hanul/Martor")
	print("Martor ",guest," ",guest.transform)
	for n in guest.get_children():print(n," ",n.position)
	h.free()
	quit()