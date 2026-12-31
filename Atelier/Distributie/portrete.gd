extends SceneTree
# Position of the midpoint between eyes in each hand, scale and roll around that point.
const POS=[
[[253,163,.714,0],[735,163,.714,0],[1220,163,.714,0],[242,605,.687,-8],[726,680,.687,-1],[1229,670,.714,0],
 [268,163,.67,0],[787,166,.678,0],[1277,170,.696,2],[268,670,.685,-1],[753,682,.70,7],[1249,678,.707,-11],
 [286,168,.647,-3],[767,161,.68,0],[1286,160,.713,0],[248,680,.695,1],[710,669,.694,-14],[1249,832,.711,-23]],
[[244,122,.57,0],[747,122,.57,0],[1252,126,.593,4],[242,603,.53,-4],[724,674,.566,-2],[1257,632,.57,0],
 [288,148,.539,1],[769,154,.54,1],[1285,161,.53,1],[258,633,.568,-6],[750,644,.536,2],[1259,631,.565,-11],
 [248,162,.518,-5],[734,127,.56,-4],[1263,109,.562,2],[255,670,.541,-1],[703,633,.587,-11],[1260,810,.595,-14]],
[[300,131,.655,-1],[797,131,.655,-1],[1307,136,.655,-1],[289,603,.642,-11],[790,682,.645,-8],[1325,655,.655,-1],
 [351,139,.631,-2],[848,139,.653,-2],[1355,165,.631,-2],[319,636,.653,-1],[827,636,.65,-1],[1311,641,.658,-24]]]
const PIVOTS=[Vector2(706,229),Vector2(747,225),Vector2(1320,223)]
const FG=[[1161,669,39,55],[1188,661,35,65],[1235,659,34,69]]
func _init():call_deferred("build")
func get_tex(f):
	var im=Image.load_from_file(ProjectSettings.globalize_path("res://"+f+".png"))
	return ImageTexture.create_from_image(im)
func build():
	var viewport=SubViewport.new()
	viewport.size=Vector2i(1536,1024)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var canvas=Sprite2D.new()
	canvas.centered=false
	viewport.add_child(canvas)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code=FileAccess.get_file_as_string("res://Atelier/Distributie/chip.gdshader")
	canvas.material=mat
	for role in 3:
		var n=["Matei","Bora","Petrut"][role]
		var ref=get_tex("Referinte/Distributie/"+("01-Nicu-Matei-Purcar" if role==0 else "02-Robi-Bogdan-Bora-Petrut"))
		mat.set_shader_parameter("portrait",ref)
		mat.set_shader_parameter("pivot",PIVOTS[role])
		mat.set_shader_parameter("role",role)
		for j in (2 if role==2 else 3):
			var file=n+"-"+["Chip","Masa","Final"][j]
			canvas.texture=get_tex("Distributie/"+file)
			var coords=PackedVector4Array()
			var fg=PackedVector4Array()
			for i in 6:
				var p=POS[role][j*6+i]
				coords.append(Vector4(p[0],p[1],p[2],p[3]))
				var mask=FG[role] if i==5 and j==1 else [0,0,0,0]
				fg.append(Vector4(mask[0],mask[1],mask[2],mask[3]))
			mat.set_shader_parameter("pose_index",6*j)
			mat.set_shader_parameter("poses",coords)
			mat.set_shader_parameter("foreground",fg)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var out=viewport.get_texture().get_image()
			print(file," ",out.get_pixel(0,0)," ",out.get_size())
			out.save_png("res://Distributie/Portrete/"+file+".png")
	quit()