extends RefCounted
const COAT=preload("res://Han/omat.gdshader")

static func decorate(game):
	var mats=[]
	for k in 5:
		var material=ShaderMaterial.new()
		material.shader=COAT
		material.set_shader_parameter("deposition",float(k))
		mats.append(material)
	for model in game.weather+game.sprint.get_child(0).get_children():
		if not model is MeshInstance3D or model.name=="Berlina":continue
		for surf in model.mesh.get_surface_count():
			var base=model.get_active_material(surf)
			if not base:continue
			var label=base.resource_name
			var k=-1
			if label=="Uliță":k=3
			elif label=="Baltă":k=4
			elif label=="Pământ frunze" and model.name!="Codrul":k=2
			elif label in ["Șiță","Stuf","Pământ frunze","Iarbă","Frunza"]:k=1
			elif label.begins_with("Stejar") or label in ["Lemn cioplit","Nuc afumat","Piatră","Coajă","Temelie"]:k=0
			if k<0:continue
			if k>=2 and model.name=="Ulita":
				# The original square of snow extended over the new river.
				var bank=mats[k].duplicate()
				bank.set_shader_parameter("river_bank",true)
				model.set_surface_override_material(surf,bank)
			elif k>=2:model.set_surface_override_material(surf,mats[k])
			else:
				var copy=base.duplicate()
				copy.next_pass=mats[k]
				model.set_surface_override_material(surf,copy)
	var flakes=game.get_node("Exterior/Ploaie")
	flakes.emitting=false
	flakes.amount=1770
	flakes.lifetime=5.4
	flakes.preprocess=5.4
	flakes.local_coords=true
	flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents=Vector3(10,1.3,11)
	flakes.direction=Vector3(.32,-1,.12)
	flakes.spread=19.
	flakes.gravity=Vector3(-.09,-.055,0)
	flakes.initial_velocity_min=1.42
	flakes.initial_velocity_max=1.87
	flakes.scale_amount_min=.41
	flakes.scale_amount_max=1.3
	flakes.color=Color.WHITE
	flakes.color_ramp=null
	flakes.material_override=null
	var dot=SphereMesh.new()
	dot.radial_segments=5
	dot.rings=2
	dot.radius=.012
	dot.height=.027
	var bright=StandardMaterial3D.new()
	bright.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	bright.albedo_color=Color(.81,.914,1.)
	dot.material=bright
	flakes.mesh=dot
	# Uneven banks use one surface on each road, not separate physics bodies.
	for is_run in [false,true]:
		var drifts=MeshInstance3D.new()
		drifts.name="Troiene"
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var prev=[]
		for side in [-1,1]:
			for i in (413 if is_run else 104):
				var z=11.+i*.41
				var x=game.sprint.center(z) if is_run else game.road(z)
				var offset=(3.31 if is_run else 1.94)+.16*sin(z*1.14+side)
				var height=.19+.081*cos(z*1.5+side)+.047*sin(z*3.)
				var pts=[]
				for v in [Vector2(-.76,-.07),Vector2(-.28,height*.59),Vector2(.035,height),Vector2(.45,height*.83),Vector2(.94,-.09)]:
					pts.append(Vector3(x+side*(offset+v.x),v.y,z))
				if i>0:
					for k in 4:
						for pt in [prev[k],pts[k],prev[k+1],prev[k+1],pts[k],pts[k+1]]:
							st.set_normal(Vector3.UP)
							st.add_vertex(pt)
				prev=pts
		drifts.mesh=st.commit()
		drifts.material_override=mats[2]
		if is_run:game.sprint.add_child(drifts)
		else:
			game.add_child(drifts)
			game.weather.append(drifts)
			drifts.hide()
