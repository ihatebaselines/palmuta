extends Skeleton3D
# The underlying sprite still owns its animation clock and input target.
# Only hide its render layers while the attached skinned pose is active.
var actor:AnimatedSprite3D
var layers_before=1
var rigs={}
var current:MeshInstance3D
var unit=0.

func attach(ch,names):
	actor=ch
	actor.add_child(self)
	unit=actor.pixel_size
	for key in names:
		var id=add_bone(key)
		if id:set_bone_parent(id,id-1)
	actor.animation_changed.connect(clear)
	actor.sprite_frames_changed.connect(clear)
	actor.frame_changed.connect(clear)

func clear():
	if not current:return
	current.hide()
	actor.layers=layers_before
	current=null

func mount(id,texture):
	if not rigs.has(id):
		var body=MeshInstance3D.new()
		add_child(body)
		body.mesh=build_surface(id,texture)
		body.skeleton=".."
		body.skin=create_skin_from_rest_transforms()
		body.extra_cull_margin=.54
		rigs[id]=body
	current=rigs[id]
	current.show()
	layers_before=actor.layers
	actor.layers=0

func build_surface(_id,_texture):
	return null

func finish(st,tex):
	var paint=StandardMaterial3D.new()
	paint.albedo_texture=tex.atlas
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.alpha_scissor_threshold=.43
	paint.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	st.set_material(paint)
	return st.commit()

