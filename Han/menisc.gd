extends MeshInstance3D

func attach(bottle,id,color):
	mesh=bottle.mesh
	name="Menisc"+str(id)
	cast_shadow=SHADOW_CASTING_SETTING_OFF
	var m=ShaderMaterial.new()
	m.shader=preload("res://Han/menisc.gdshader")
	m.set_shader_parameter("tint",color)
	m.set_shader_parameter("height",maxf(.001,mesh.get_aabb().size.y))
	m.set_shader_parameter("low",mesh.get_aabb().position.y)
	material_override=m
	bottle.add_child(self)

func wave(time,roll,sway):
	material_override.set_shader_parameter("clock",time)
	material_override.set_shader_parameter("tilt",roll)
	material_override.set_shader_parameter("impulse",sway)
