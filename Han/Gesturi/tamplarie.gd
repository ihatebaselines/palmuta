extends RefCounted
# Small joinery shared by the upright and the door at the end of the landing.
var timber=paint("cf9775","wood_table_worn")
var walnut=paint("945847","rough_wood")
var brass=paint("d19a4c","",.61)
var felt=paint("681e22")
var ink=paint("1f1618")
var ivory=paint("ffe9b8")
var teal=paint("174244")
var cream=paint("ffc977")
var font=SystemFont.new()
var cache={}

func _init():
	font.font_names=["Georgia","Times New Roman"]
	font.font_weight=700
	cream.emission_enabled=true
	cream.emission=Color("f3a448")
	cream.emission_energy_multiplier=.72

func paint(tone,grain="",metal=0.):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(tone)
	mat.roughness=.47
	mat.metallic=metal
	if grain!="":
		mat.albedo_texture=load("res://Decor/Hanul-lui-Purcar_"+grain+"_Diffuse.jpg")
		mat.uv1_triplanar=true
		mat.uv1_scale=Vector3.ONE*.78
	return mat

func group(parent,pos,yaw=0.):
	var node=Node3D.new()
	parent.add_child(node)
	node.position=pos
	node.rotation.y=yaw
	return node

func mesh(parent,shape,pos,mat):
	var obj=MeshInstance3D.new()
	obj.mesh=shape
	obj.material_override=mat
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(obj)
	obj.position=pos
	return obj

func block(parent,pos,span,mat):
	if not cache.has(span):
		var cube=BoxMesh.new()
		cube.size=span
		cache[span]=cube
	return mesh(parent,cache[span],pos,mat)

func sphere(parent,pos,span,mat):
	if not cache.has("orb"):
		var ball=SphereMesh.new()
		ball.radial_segments=12
		ball.rings=6
		cache.orb=ball
	var obj=mesh(parent,cache.orb,pos,mat)
	obj.scale=span
	return obj

func lettering(parent,pos,words,unit,shade=Color("ffd793")):
	var tag=Label3D.new()
	parent.add_child(tag)
	tag.position=pos
	tag.text=words
	tag.font=font
	tag.font_size=64
	tag.pixel_size=unit/64.
	tag.outline_size=3
	tag.modulate=shade
	return tag

func lamp(parent,pos,color,strength,radius):
	var light=OmniLight3D.new()
	parent.add_child(light)
	light.position=pos
	light.light_color=Color(color)
	light.light_energy=strength
	light.omni_range=radius
	return light

func diamond(parent,pos,radius,mat):
	var node=block(parent,pos,Vector3(radius,radius,.009),mat)
	node.rotation.z=PI*.25
	return node
