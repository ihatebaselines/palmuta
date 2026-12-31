extends SceneTree
func _init():
	for opt in ProjectSettings.get_property_list():
		if opt.name.begins_with("debug/gdscript/warnings/") and typeof(ProjectSettings.get_setting(opt.name))==TYPE_INT and ProjectSettings.get_setting(opt.name)==1:
			ProjectSettings.set_setting(opt.name,2)
	for x in ["Han/han.gd","Han/Codru/poteca.gd","Han/Sah/partida.gd"]:
		var s=load("res://"+x)
		print("RELOAD ",x," ",s.reload())
	quit()
