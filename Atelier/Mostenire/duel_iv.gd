extends SceneTree
# Drive the actual table cast, active hand, cup choices and return to the
# next decision. Capture one frame of every apparition for visual inspection.
var h
var errors=0
var photo
var count=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func expect(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		errors+=1
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.fresh_game()
	h.finish_intro()
	h.mute=true
	h.motion=0
	h.lighting.set_quality(2)
	h.data.unlocked=range(31)
	h.data.level=9
	h.data.day=4
	h.data.slots=6
	h.seat_guests(4)
	h.challenge()
	h.table_fx.dismiss()
	h.dialog.hide()
	h.game_view=true
	h.quick_cup=false
	h.prime_scores(false)
	h.mode="transition"
	h.challenge_id=0
	h.duel_no=2
	h.refresh_meter()
	h.refresh_drinks()
	await create_timer(.8).timeout
	for id in 31:
		for branch in [1,2]:
			var index=2*id+branch-1
			if index%16==0:photo=Image.create_empty(1280,720,false,Image.FORMAT_RGB8)
			h.reset_tarot()
			h.legacy=h.Tarot.new_duel()
			h.legacy.last_foe=1
			h.last_win=true
			h.me=80
			h.own_cap=140
			h.rival=40
			h.cap=180
			h.known=[]
			h.table_ids=range(6)
			h.doses=[13,8,2,6,9,10]
			h.data.coins=100
			h.hand=[id]
			h.data.card_levels[id]=4
			h.data.paths[id]=branch
			h.cast=0
			h.tarot_limit=6
			h.fan_only=false
			h.overflow=false
			h.selected=0
			h.mode="dialog"
			h.refresh_drinks()
			var n=h.Tarot.count(h,id)
			if n:h.mode="aim"
			expect(h.Tarot.reason(h,id,true)=="","blocked "+str(index))
			if n:
				for c in n:h.play_leaf(c)
			else:h.play_leaf(-1)
			var seen=false
			for i in 45:
				await process_frame
				var magic=h.room.get_node_or_null("MagieIV")
				if not magic:continue
				seen=true
				expect(magic.id==id and magic.path==branch and magic.apparition!=null,"wrong apparition "+str(index))
				await create_timer(.51).timeout
				if DisplayServer.get_name()!="headless":
					await RenderingServer.frame_post_draw
					var frame=root.get_texture().get_image()
					frame.resize(320,180,Image.INTERPOLATE_BILINEAR)
					frame.convert(Image.FORMAT_RGB8)
					photo.blit_rect(frame,Rect2i(0,0,320,180),Vector2i((index%4)*320,((index%16)/4)*180))
				break
			expect(seen,"missing "+str(index))
			while h.room.get_node_or_null("MagieIV"):await process_frame
			await create_timer(.65).timeout
			expect(h.cast==1 and h.used_tarot and h.me>=0 and h.data.coins>=0,"apply "+str(index))
			if seen:count+=1
			if (index%16==15 or index==61) and DisplayServer.get_name()!="headless":
				photo.save_png("res://Atelier/Mostenire/RangIV-%d.png"%(index/16+1))
				print("Rendered ",count)
			h.picks.hide()
			h.dialog.hide()
			h.reading.hide()
	print("CAST ",count," / 62, ",errors," failures")
	h.queue_free()
	for i in 6:await process_frame
	quit(1 if errors else 0)
