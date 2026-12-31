extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
func check(v,n):
	if not v:
		printerr("FAIL ",n)
		errors+=1
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=false
	h.songs=true
	h.mute=false
	var o=h.orchestra
	var menu=h.velvet
	var score=h.get_node("Muzica")
	check(menu.TRACKS.size()==65 and menu.NAMES.size()==menu.TRACKS.size(),"album")
	for name in menu.TRACKS:
		var file=load("res://Sunete/"+name+".ogg")
		check(file and file.get_length()>5.,name)
	for i in o.DUELS.size():
		var row=o.DUELS[i]
		var songs=["Zale","Cerdac","Fugar","Sarba","HangiuJoc","Spuma","Pinten","","Viitura"]
		for j in songs.size():
			if j==7:continue
			check(row.count(songs[j])==int(i==j),"rotation "+str(i)+" "+songs[j])
		if i!=7:check(row[1]==songs[i],"duel "+str(i))
		for name in row:
			var drum=load("res://Sunete/Ritm"+name+".ogg")
			check(drum and absf(drum.get_length()-o.tune(name).get_length())<.05,"layer "+name)
	menu.page("player")
	menu.toggle_shuffle()
	var seen={}
	for i in menu.TRACKS.size():
		check(menu.tracks not in seen,"song repeated")
		seen[menu.tracks]=true
		menu.change(1)
	print("Tracks ",seen.size())
	menu.page("main")
	h.travel_to(Vector3(0,0,2.52),0.,-.1)
	for pair in [[Vector3(0,0,1),"taproom"],[Vector3(-7.85,1.,-1.),"stairs"],[Vector3(-7.85,3.6,-5.),"landing"],[Vector3(-7.,-3.2,19.),"hidden"],[Vector3(-10.,-3.2,3.),"cellar"]]:
		h.player.position=pair[0]
		o.tick(.3)
		check(o.room==pair[1] and o.rooms[o.current].playing,pair)
		print("Place ",o.room," ",o.playing)
	var cellar=o.rooms[o.current]
	var track=cellar.stream
	var n=o.counters.cellar
	h.player.position=Vector3(-8.2,-2.36,2.46)
	o.tick(.09)
	check(o.room=="stairs","stairs in")
	h.player.position=Vector3(-10.,-3.2,3.)
	o.tick(.08)
	check(o.rooms[o.current]==cellar and cellar.stream==track and o.counters.cellar==n,"stairs reversal without restart")
	var prev=-1.
	for j in 17:
		h.player.position=Vector3(-4.1-j*.35,-.2*j,2.46)
		o.tick(.6)
		check(o.presence>prev,"steps")
		prev=o.presence
	h.player.position=Vector3(-11.,-3.2,15.)
	o.tick(2.)
	check(o.presence>.99 and h.lowpass.cutoff_hz>18000. and o.band.playing,"live")
	print("Lautari ",o.band.stream.resource_path," ",h.lowpass.cutoff_hz)
	for mode in ["sah","file","fuga","walk"]:
		h.mode=mode
		o.tick(.2)
		print(mode," ",o.playing)
	h.play_room("Robi")
	o.tick(1.)
	check(o.band.playing and o.requested,"dedication")
	h.game_view=true
	h.quick_cup=false
	h.seat_guests(0)
	h.cap=60
	h.rival=10
	h.battle_music(0)
	await create_timer(.45).timeout
	check(not h.get_node("Semne").playing and not h.get_node("Ecou").playing and o.band.stream_paused and not o.rooms[0].playing and not o.rooms[1].playing,"first bars alone")
	h.battle_music(1)
	check(not h.get_node("Semne").playing,"no second melody at half")
	check(score.stream.resource_path.ends_with("Scantei.ogg") and o.drive<.01,"Matei")
	h.rival=36
	await create_timer(.85).timeout
	check(o.drum.playing and o.drive>.2,"buildup")
	print("Build ",o.drive)
	h.rival=55
	await create_timer(1.3).timeout
	print("Intense ",o.drive," sync ",absf(o.drum.get_playback_position()-score.get_playback_position()))
	check(o.drive>.94 and absf(o.drum.get_playback_position()-score.get_playback_position())<.09,"finale")
	score.seek(score.stream.get_length()-1.28)
	await create_timer(.36).timeout
	print(score.stream.resource_path," tail ",h.get_node("Ecou").playing)
	check(score.stream.resource_path.ends_with("Fugar.ogg") and h.get_node("Ecou").playing,"crossfade")
	h.game_view=false
	await create_timer(.15).timeout
	check(not o.drum.playing,"stop")
	check(o.band.playing and not o.band.stream_paused and o.band.stream.resource_path.ends_with("Robi.ogg"),"dedication resumes")
	print("SCORE errors ",errors)
	h.queue_free()
	await process_frame
	await create_timer(.5).timeout
	quit(errors)
