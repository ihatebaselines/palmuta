extends RefCounted

# A single instanced mesh per glass. Instance red is the local slide distance.
static func drops(parent,foot,rim,height):
	var node=MultiMeshInstance3D.new()
	node.name="Condens"
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	var pearl=SphereMesh.new()
	pearl.radius=1.
	pearl.height=2.
	pearl.radial_segments=7
	pearl.rings=4
	mm.mesh=pearl
	mm.instance_count=64 if height>.1 else 34
	var slope=(rim-foot)/height
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://Han/condens.gdshader")
	mat.set_shader_parameter("slope",slope)
	node.material_override=mat
	for i in mm.instance_count:
		var az=i*2.399963
		var dir=Vector3(cos(az),0,sin(az))
		var y=height*(.26+.61*fposmod(i*.4183,.999))
		var r=lerpf(.00065,.0021,fposmod(.573*i,1.))
		var shift=height*.13 if i%7==0 else .0
		var scale3=Vector3(r,r*1.21+shift*.07,r)
		mm.set_instance_transform(i,Transform3D(Basis.from_scale(scale3),dir*(foot+slope*y+.00025)+Vector3.UP*y))
		mm.set_instance_custom_data(i,Color(shift,fposmod(i*.161,1.),dir.x*.5+.5,dir.z*.5+.5))
	node.multimesh=mm
	parent.add_child(node)
	return node

static func trace(surface,at,radius,tag):
	# A fresh lift rewets the same contact patch, never stacks transparent planes.
	var prev=surface.get_node_or_null(tag)
	if prev:
		prev.name="Veche"+str(prev.get_instance_id())
		prev.hide()
		prev.queue_free()
	var item=MeshInstance3D.new()
	item.name=tag
	item.top_level=true
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.add_child(item)
	item.global_position=at+Vector3.UP*.0017
	item.mesh=PlaneMesh.new()
	item.mesh.size=Vector2.ONE*radius*2.84
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://Han/urma_pahar.gdshader")
	mat.set_shader_parameter("wet",1.)
	item.material_override=mat
	var tween=item.create_tween()
	tween.tween_interval(3.)
	tween.tween_method(func(value):mat.set_shader_parameter("wet",value),1.,0.,7.)
	tween.tween_callback(item.queue_free)
	return item
