extends SceneTree
func _init():
	for m in ClassDB.class_get_method_list("Translation",true):
		if str(m.name).begins_with("_"):print(m)
	quit()
