extends SceneTree
func _init():call_deferred("go")
func label(s,p,w,size,c):
	var l=Label.new()
	l.text=s
	l.position=p
	l.size=Vector2(w,36)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",c)
	root.add_child(l)
func go():
	root.content_scale_size=Vector2i(1280,920)
	var board=ColorRect.new()
	board.color=Color("110b0a")
	board.size=Vector2(1280,920)
	root.add_child(board)
	var names=["Matei","Petrut","Bora"]
	var pivots=[Vector2(706,229),Vector2(1320,223),Vector2(747,225)]
	var eyes=[Vector2(253,163)+Vector2(44,44),Vector2(300,131),Vector2(244,122)+Vector2(44,44)]
	var gold=Color("f1c994")
	label("P Ă L M U Ț A      ◆      P O R T R E T E",Vector2(0,8),1280,19,gold)
	for c in 3:
		var col=10+c*422
		label(["MATEI CIORBARU","PETRUȚ","BOGDAN BORA"][c],Vector2(col,49),413,21,Color("ffeccd"))
		for j in 2:
			var clip=Control.new()
			clip.size=Vector2(413,364)
			clip.position=Vector2(col,88+j*413)
			clip.clip_contents=true
			root.add_child(clip)
			var sp=Sprite2D.new()
			clip.add_child(sp)
			sp.centered=false
			var factor=[.86,.89,.92][c]
			var center=Vector2(206,195)
			if not j:
				sp.texture=ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://Referinte/Distributie/"+("01-Nicu-Matei-Purcar" if c==0 else "02-Robi-Bogdan-Bora-Petrut")+".png")))
				sp.position=center-pivots[c]*factor
				sp.scale=Vector2.ONE*factor
			else:
				var f=load("res://Distributie/"+names[c]+".tres")
				sp.texture=f.get_frame_texture("asteptare",0)
				var pivot=eyes[c]-sp.texture.region.position+sp.texture.margin.position
				sp.scale=Vector2.ONE*factor/[.714,.655,.57][c]
				sp.position=center-pivot*sp.scale
			label("REFERINȚĂ" if not j else "GODOT   /   ÎN REPAUS",Vector2(col,459+j*413),413,16,gold)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Preview/Personaje/Comparatie.png")
	quit()