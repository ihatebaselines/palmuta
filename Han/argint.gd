extends Node
# The nine oval mirrors share one small camera. Its near plane is the silver.
var h
var vp
var eye
var silver
var centers=[Vector3(-14.232,-1.404,2.46)]
func setup(game):
	h=game
	h.add_child(self)
	var pane=h.room.get_node_or_null("ArgintViu")
	if not pane or DisplayServer.get_name()=="headless":
		set_process(false)
		return
	for k in 8:centers.append(Vector3(-11.735+3*k,5.434,-15.271))
	pane.layers=1<<18
	vp=SubViewport.new()
	vp.size=Vector2i(384,480)
	vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(vp)
	eye=Camera3D.new()
	vp.add_child(eye)
	eye.cull_mask=7
	eye.rotation.y=-PI/2.
	silver=ShaderMaterial.new()
	silver.shader=preload("res://Han/argint.gdshader")
	silver.set_shader_parameter("camera",vp.get_texture())
	pane.material_override=silver
	process_priority=10
func _process(_dt):
	if h.get_viewport().disable_3d or not h.room.get_node("ArgintViu").is_visible_in_tree():return
	var viewer=h.visions.reflection(h.cam.global_position)
	for pos in centers:
		var d=viewer-pos
		if d.x<.065 or d.length_squared()>11.0 or absf(d.z)>1.64:continue
		if not h.cam.is_position_in_frustum(pos) and d.length_squared()>1.4:continue
		eye.position=viewer-Vector3(2*d.x,0,0)
		eye.set_frustum(1.10,Vector2(-d.z,-d.y),d.x+.002,10.)
		silver.set_shader_parameter("origin",pos)
		vp.render_target_update_mode=SubViewport.UPDATE_ONCE
		return
