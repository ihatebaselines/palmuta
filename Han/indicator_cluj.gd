extends Node3D
# Retroreflective split board. Draw the lettering once at print resolution,
# then let the physical panel, poles and snow follow the road perspective.
const WIDTH = 3.34
const HEIGHT = WIDTH*.72

class Face extends Control:
	const INK=Color("111820")
	const WHITE=Color("e9eef0")
	func lettering(word,left,right,baseline,px):
		var font=ThemeDB.fallback_font
		var length=font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		draw_set_transform(Vector2(left,baseline),0.,Vector2((right-left)/length,1.))
		draw_string(font,Vector2.ZERO,word,HORIZONTAL_ALIGNMENT_LEFT,-1,px,INK)
		draw_set_transform(Vector2.ZERO)
	func _draw():
		draw_rect(Rect2(0,0,1600,772),INK)
		draw_rect(Rect2(16,16,1568,356),Color("f1a623"))
		draw_rect(Rect2(16,388,1568,368),WHITE)
		var center=Vector2(257,196)
		draw_circle(center,157,Color("bd2430"),true,-1.,true)
		draw_circle(center,129,WHITE,true,-1.,true)
		lettering("50",172.,342.,276.,214)
		# Steeples, stepped roofs and the town silhouette on the yellow band.
		draw_colored_polygon(PackedVector2Array([
			Vector2(660,310),Vector2(660,141),Vector2(689,96),Vector2(716,141),
			Vector2(716,214),Vector2(755,214),Vector2(755,166),Vector2(824,166),
			Vector2(824,69),Vector2(892,69),Vector2(892,169),Vector2(960,169),
			Vector2(960,258),Vector2(993,258),Vector2(993,222),Vector2(1031,171),
			Vector2(1068,171),Vector2(1068,116),Vector2(1101,116),Vector2(1101,171),
			Vector2(1137,171),Vector2(1178,222),Vector2(1178,259),Vector2(1214,259),
			Vector2(1253,208),Vector2(1293,259),Vector2(1332,208),Vector2(1377,259),
			Vector2(1408,259),Vector2(1428,63),Vector2(1450,259),Vector2(1450,310)
		]),INK)
		lettering("Cluj  Napoca",195.,1380.,677.,286)
		draw_rect(Rect2(0,800,1600,352),WHITE)
		draw_rect(Rect2(668,828,9,292),INK)
		lettering("Kolozsvár",85.,602.,1027.,144)
		lettering("Klausenburg",739.,1486.,1027.,144)
		for x in [45,1555]:
			for y in [43,726,838,1113]:
				draw_circle(Vector2(x,y),6,Color("9ba2a9"))

func build():
	name="IndicatorCluj"
	var vp=SubViewport.new()
	vp.name="Inscris"
	vp.size=Vector2i(1600,1152)
	vp.transparent_bg=true
	vp.disable_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(vp)
	var drawing=Face.new()
	drawing.size=Vector2(vp.size)
	vp.add_child(drawing)
	var plane=MeshInstance3D.new()
	plane.mesh=QuadMesh.new()
	plane.mesh.size=Vector2(WIDTH,HEIGHT)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.albedo_texture=vp.get_texture()
	mat.albedo_color=Color("d8e2ff")
	plane.material_override=mat
	add_child(plane)
	for s in [-1,1]:
		var pole=MeshInstance3D.new()
		var rod=CylinderMesh.new()
		rod.top_radius=.058
		rod.bottom_radius=.064
		rod.height=3.65
		pole.mesh=rod
		pole.position=Vector3(s*.977,-.94,-.116)
		var steel=StandardMaterial3D.new()
		steel.albedo_color=Color("a7b3bf")
		steel.metallic=.55
		steel.roughness=.38
		pole.material_override=steel
		add_child(pole)
