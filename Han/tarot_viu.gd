extends SubViewport

# Render at card scale, independently of the 3D camera (which also moves
# during deals). Both paths share a single, normally dormant render target.
var pile
var page
var paper
var relief
var emboss
var elixir
var active=""
var camera

func _init():
	size=Vector2i(444,444)
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=UPDATE_DISABLED
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=444.
	camera.far=800.
	camera.position.z=360
	add_child(camera)
	var key=DirectionalLight3D.new()
	add_child(key)
	key.rotation=Vector3(-.41,-.52,.08)
	key.light_energy=2.

func rest():
	render_target_update_mode=UPDATE_DISABLED
	active=""
	if paper:
		paper.set_shader_parameter("picture",null)
		emboss.set_shader_parameter("picture",null)
		elixir.mesh=null

func make_stack(back):
	var model=QuadMesh.new()
	model.size=Vector2(79.,108.)
	model.subdivide_width=14
	var sh=ShaderMaterial.new()
	sh.shader=preload("res://Han/rasfirare.gdshader")
	sh.set_shader_parameter("back_art",back)
	model.material=sh
	pile=MultiMeshInstance3D.new()
	pile.multimesh=MultiMesh.new()
	pile.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	pile.multimesh.use_custom_data=true
	pile.multimesh.mesh=model
	pile.multimesh.instance_count=52
	add_child(pile)

func shuffle(w,time,back):
	if not pile:make_stack(back)
	if page:page.hide()
	if relief:relief.hide()
	if elixir:elixir.hide()
	pile.show()
	active="deal"
	render_target_update_mode=UPDATE_ONCE
	var cut=smoothstep(.0,w.CUT_END,time)
	var drop=clampf((time-w.CUT_END)/(w.WEAVE_END-w.CUT_END),0.,1.)
	var tap=sin(PI*smoothstep(w.WEAVE_END,w.DEAL_AT,time))
	for i in 52:
		var left=w.left_used[i+1]>w.left_used[i]
		var side=-1. if left else 1.
		var index=w.left_used[i] if left else i-w.left_used[i]
		var land=smoothstep(float(i),i+8.,drop*59.)
		var arc=sin(PI*land)
		var fan=cut*(1.-land)
		var x=side*fan*(118.-drop*47.)
		var z=lerpf((i*.37)*(1.-cut)+(index*.52+37.)*cut,i*.37,land)
		var y=z*.42+arc*27.+tap*5.
		var pose=Basis.from_euler(Vector3(-.41,.18*side*fan,-side*(.21*fan+.16*arc)))
		pile.multimesh.set_instance_transform(i,Transform3D(pose,Vector3(x,y,z+arc*27.)))
		pile.multimesh.set_instance_custom_data(i,Color(.39*fan+.61*arc+.16*tap,.66+.34*i/51.,0.,1.))

func prepare_art(game,id,face,legend):
	if not page:
		page=MeshInstance3D.new()
		page.mesh=QuadMesh.new()
		page.mesh.size=Vector2(111.,144.)
		page.mesh.subdivide_depth=42
		page.mesh.subdivide_width=30
		paper=ShaderMaterial.new()
		paper.shader=preload("res://Han/carte_vie.gdshader")
		page.material_override=paper
		add_child(page)
		relief=MeshInstance3D.new()
		relief.mesh=page.mesh
		emboss=ShaderMaterial.new()
		emboss.shader=preload("res://Han/relief.gdshader")
		relief.material_override=emboss
		add_child(relief)
		elixir=MeshInstance3D.new()
		add_child(elixir)
	if pile:pile.hide()
	active="cast"
	page.show()
	elixir.show()
	var crop=Vector4(0.,0.,1.,1.)
	if face is AtlasTexture:
		var start=face.region.position/face.atlas.get_size()
		var extent=face.region.size/face.atlas.get_size()
		crop=Vector4(start.x,start.y,extent.x,extent.y)
		face=face.atlas
	paper.set_shader_parameter("picture",face)
	paper.set_shader_parameter("crop",crop)
	paper.set_shader_parameter("gilded",legend)
	emboss.set_shader_parameter("picture",face)
	emboss.set_shader_parameter("crop",crop)
	emboss.set_shader_parameter("pigment",Color(game.BREWS[id]).lightened(.31))
	emboss.set_shader_parameter("direction",1. if id%2==0 else -1.)
	elixir.mesh=game.bottle_at(id).mesh
	burn(0.)

func burn(v):
	render_target_update_mode=UPDATE_ONCE
	var lift=sin(PI*clampf(v*1.52,0.,1.))
	paper.set_shader_parameter("seconds",v*.72)
	paper.set_shader_parameter("lift",lift)
	paper.set_shader_parameter("consumed",smoothstep(.19,1.,v))
	page.rotation=Vector3(-.18-lift*.41,sin(v*TAU)*.47,.07)
	var life=sin(PI*smoothstep(0.,.66,v))
	relief.visible=life>.01
	relief.rotation=page.rotation+Vector3(-.33,.16,.09)*life
	relief.position=Vector3(-26.*life,49.*life,51.*life)
	relief.scale=Vector3.ONE*(1.+life*.52)
	emboss.set_shader_parameter("age",v)
	var rise=smoothstep(.18,.46,v)
	var height=rise*(1.-smoothstep(.63,.98,v))
	elixir.visible=height>.015
	elixir.scale=Vector3.ONE*maxf(.001,114.*height/maxf(.01,elixir.mesh.get_aabb().size.y))
	elixir.rotation=Vector3(-.1,1.8*(v-.52),sin(6.*v)*.16)
	elixir.position=Vector3(32.*life,89.*v-13.*life,92.)-elixir.basis*elixir.mesh.get_aabb().get_center()
