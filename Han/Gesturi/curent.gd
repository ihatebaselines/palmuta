extends Node3D
const RIGS={
	"Spatarie":preload("res://Han/Gesturi/VantSpatarie.scn"),
	"Bai":preload("res://Han/Gesturi/VantBai.scn"),
	"Bolta":preload("res://Han/Gesturi/VantBolta.scn"),
	"Șură":preload("res://Han/Gesturi/VantȘură.scn")
}
# Canvas pixel coordinates of the foreground subjects.
const FACES={
	"437397":[Vector4(229.,229.,278.,229.),11.],
	"437881":[Vector4(245.,194.,262.,198.),4.6],
	"436965":[Vector4(343.,131.,350.,132.),2.5],
	"436840":[Vector4(210.,251.,224.,251.),4.5]
}
var h
var cat=preload("res://Han/Gesturi/mita.gd").new()
var drapes=[]
var paintings=[]
var elapsed=0.
const PanelMotion=preload("res://Han/Gesturi/panza.gd")
var gust=0.
var gust_origin=Vector3.ZERO
var dust={}
var awake=0.
func setup(game):
	h=game
	h.add_child(self)
	name="Curent"
	add_child(cat)
	cat.setup(h)
	# The source is shared with the static inn. Cull only its old cloth batch.
	var hidden=ShaderMaterial.new()
	hidden.shader=Shader.new()
	hidden.shader.code="shader_type spatial;void vertex(){ POSITION=vec4(2.,2.,2.,1.); }"
	for node in h.room.get_children():
		if not node is MeshInstance3D or not node.mesh:continue
		if not (str(node.name) in RIGS or node.name.begins_with("Odaia")):continue
		for i in node.mesh.get_surface_count():
			var base=node.get_active_material(i)
			if not base:continue
			var key=base.resource_name
			if key=="Draperie" and str(node.name) in RIGS:
				var rig=RIGS[str(node.name)].instantiate()
				node.add_child(rig)
				node.set_surface_override_material(i,hidden)
				var panels=[]
				var turns=rig.get_meta("turns")
				for k in turns.size():panels.append(PanelMotion.new(rig,k,turns[k]))
				drapes.append([rig,panels])
			elif key in FACES:
				var gaze=ShaderMaterial.new()
				gaze.shader=preload("res://Han/Gesturi/ulei.gdshader")
				gaze.set_shader_parameter("canvas",base.albedo_texture)
				gaze.set_shader_parameter("pupils",FACES[key][0])
				gaze.set_shader_parameter("span",FACES[key][1])
				var v=node.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
				var center=node.to_global((v[0]+v[1])*.5)
				var axis=(v[2]-v[0]).normalized()
				paintings.append([node,i,base,gaze,center,axis,false])

func draft(origin):
	gust_origin=origin
	gust=1.

func powder(id):
	if h.motion==2:return
	if dust.has(id):
		dust[id].restart()
		return
	var cloud=CPUParticles3D.new()
	add_child(cloud)
	dust[id]=cloud
	cloud.name="Praf"+id
	cloud.emitting=false
	cloud.one_shot=true
	cloud.lifetime=1.61
	cloud.explosiveness=.84
	cloud.amount=94 if h.motion==0 else 37
	cloud.randomness=.6
	cloud.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	cloud.emission_box_extents=Vector3(.83,.036,.089)
	cloud.position=Vector3(-7.,-3.15,17.526) if id=="Dop" else Vector3(-11.907,-3.15,2.46)
	cloud.rotation.y=-PI*.5 if id=="Baie" else 0.
	cloud.direction=Vector3(.17,1.,-.51)
	cloud.spread=57.
	cloud.initial_velocity_min=.19
	cloud.initial_velocity_max=.91
	cloud.gravity=Vector3(.034,-.205,-.05)
	cloud.scale_amount_min=.16
	cloud.scale_amount_max=1.2
	cloud.color_ramp=Gradient.new()
	cloud.color_ramp.colors=PackedColorArray([Color(.91,.712,.49,0.),Color(.83,.59,.36,.38),Color(.6,.44,.28,0.)])
	cloud.color_ramp.offsets=PackedFloat32Array([0.,.09,1.])
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://Han/Gesturi/praf.gdshader")
	cloud.mesh=QuadMesh.new()
	cloud.mesh.size=Vector2(.146,.146)
	cloud.mesh.material=mat
	cloud.restart()

func _process(dt):
	gust=move_toward(gust,0.,dt*.71)
	elapsed+=dt
	if elapsed<.033:return
	var step=minf(elapsed,.10)
	var weight=1.-exp(-elapsed*4.)
	elapsed=0.
	var here=h.cam.global_position
	var haze=smoothstep(.72,.955,h.alcohol_level()) if h.mode=="walk" and h.motion!=2 else 0.
	awake=lerpf(awake,haze,weight)
	for pic in paintings:
		var v=here-pic[4]
		var live=awake>.004 and v.length_squared()<15. and pic[0].visible
		if live!=pic[6]:
			pic[6]=live
			pic[0].set_surface_override_material(pic[1],pic[3] if live else pic[2])
		if not live:continue
		var aim=Vector2(v.dot(pic[5]),.22-v.y)/maxf(.39,absf(v.x)*.69)
		pic[3].set_shader_parameter("glance",aim.limit_length())
		pic[3].set_shader_parameter("waking",awake)
	if h.mode=="vis" or h.mode=="film":return
	for batch in drapes:
		var rig=batch[0]
		if not rig.is_visible_in_tree() or absf(here.y-rig.global_position.y)>5.2:continue
		for panel in batch[1]:
			var point=rig.to_global(panel.edge)
			if here.distance_squared_to(point)>220.:continue
			var air=Vector3.ZERO
			if gust>0.:
				var flow=point-gust_origin
				air=flow.normalized()*(.094*gust*(1.-smoothstep(.5,6.8,flow.length())))
			panel.move_cloth(rig,step,h.t,[1.,.48,0.][h.motion],h.player,air)
