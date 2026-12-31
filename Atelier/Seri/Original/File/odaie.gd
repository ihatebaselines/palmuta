extends Node3D
const SAH=Vector3(1.84,0,3.09)
const BOOK=Vector3(-4.44,3.6,-4.93)
var h
var chess
var board
var ghost
var puzzles
var glow
var audience=AudioStreamPlayer.new()
var plaque_node
var guest
var prepared=false

func setup(game):
	h=game
	h.TARGETS["Sah"]=[SAH+Vector3(0,1.14,-.38),2.65,"Răzvan  ·  Șah"]
	h.TARGETS["File"]=[BOOK+Vector3.UP*1.07,2.52,"vr  ·  Trei probe"]
	var old=h.storey
	h.storey=0.
	h.wall(SAH.x,SAH.z-.45,1.11,1.48)
	h.storey=3.6
	h.wall(BOOK.x,BOOK.z,1.32,.82)
	h.storey=old
	var furniture=h.get_node("Mobilier")
	guest=furniture.get_node("Razvan")
	plaque_node=furniture.get_node("Firma/Titlu")
	ghost=furniture.get_node("vr")
	glow=furniture.get_node("Luna")
	board=furniture.get_node("Tabla")
	chess=preload("res://Han/Sah/partida.gd").new()
	h.hud.add_child(chess)
	chess.setup(h,board)
	puzzles=preload("res://Han/File/probe.gd").new()
	h.hud.add_child(puzzles)
	puzzles.setup(h,self)
	audience.bus="MuzicaHan"
	audience.stream=preload("res://Sunete/Livada.ogg")
	audience.volume_db=-9.
	add_child(audience)
	audience.finished.connect(func():
		if prepared:audience.play())

func _process(dt):
	if not ghost:return
	ghost.position.y=BOOK.y+.796+.026*sin(h.t*1.76)
	ghost.modulate.a=.79+.08*sin(h.t*2.)
	glow.light_energy=.94+.15*sin(h.t*1.93)
	var song=null
	if h.mode=="file" or (h.mode=="dialog" and h.person=="File"):song=preload("res://Sunete/Vr.ogg")
	if h.mode=="sah" or (h.mode=="dialog" and h.person=="Sah"):song=preload("res://Sunete/Rocada.ogg")
	if h.mode=="film" and h.cutscene and h.cutscene.index==9:song=preload("res://Sunete/Livada.ogg")
	if song and song!=audience.stream:
		audience.stream=song
		prepared=false
	var listen=song!=null
	listen=listen and not h.mute and h.songs and not h.skip_sound
	if listen!=prepared:
		prepared=listen
		if listen:audience.play()
	if audience.playing:
		audience.volume_db=move_toward(audience.volume_db,-8. if listen else -65.,dt*42)
		if not listen and audience.volume_db<=-61:audience.stop()
	if listen or h.mode=="tv":
		h.get_node("HanAudio").volume_db=-55
		h.get_node("Mister").volume_db=-55

func approach(k):
	h.person=k
	h.cinematic=true
	h.walk_return=h.cam.global_transform
	h.hud.get_node("Benzi/Sub").text=""
	h.hud.get_node("Benzi/Pas").hide()
	h.hud.get_node("Benzi").show()
	h.meter.hide()
	var at=SAH if k=="Sah" else BOOK
	h.camera_tween=h.look_at_point(at+Vector3(0,1.34,-2.16),at+Vector3.UP*1.018,44.,.45)
	if k=="Sah":chess_menu()
	else:story()

func chess_menu():
	h.panel("Răzvan","Încep la Maestru. Cine mută bea un gin roz cu o picătură de Bora. La trei pahare cobor o treaptă. Te bagi?",[["Joc partida  ·  Maestru",chess.start.bind(5,0,true)],["Antrenament  ·  6 trepte",levels],["Cele trei scene cu cămașa",screenings],["Ce-i cu omul de sus?",hint],["Mă ridic",h.leave]],"ȘAH   ·   %d ELO"%h.data.elo)

func screenings():
	h.panel("Răzvan","La 81% începe spectacolul. Alege o scenă ca s-o vezi fără să joci partida.",[["Nasturii",chess.preview.bind(0)],["Cu ochii închiși",chess.preview.bind(1)],["Sacrificiul",chess.preview.bind(2)],["Înapoi",chess_menu]],"ȘAH   ·   PROBE")

func hint():
	h.panel("Răzvan","A pus un cal în fața unei uși încuiate și a scos din ea o livadă. Întreabă-l la etaj, pe hol.",[["La tablă",chess_menu],["Plec",h.leave]],"ȘAH")

func levels():
	var opts=[]
	for i in 6:opts.append([chess.Motor.NAMES[i]+("    ✓" if i in h.data.chess else "   ·   %d lei"%(15+i*5)),chess.start.bind(i,0)])
	h.panel("Șase trepte","Click pe piesă, apoi pe destinație. Joci cu albele. Prima victorie pe fiecare treaptă aduce lei. Esc te ridică de la masă.",opts,"ȘAH")

func story():
	var options=[]
	for j in 3:options.append([puzzles.TITLES[j]+("    ✓" if j in h.data.pages else ""),puzzles.start.bind(j)])
	options.append(["Păcatele poveștii",gifts])
	if h.data.pages.size()==3:options.append(["Deschid livada",dawn])
	options.append(["Las cartea aici",h.leave])
	var line=["ce vrei coaie?\nlike daca ma bati la astea 3 jocuri ig o sa ti dau ceva\nAi două încercări a câte 20 s. La fiecare amestec tabla.","ok, unu l-ai luat. vezi că ți-am lăsat ceva la păcate.","încă unu și-ți arăt ce-am ascuns pe ultima pagină.","bro, le-ai făcut pe toate? ia deschide cartea. auzi și tu păsările?"][h.data.pages.size()]
	h.panel("vr",line,options,"MANUSCRIS   ·   %d / 3"%h.data.pages.size())

func gifts():
	var s=""
	for j in 3:s+=("●    " if j in h.data.pages else "○    ")+puzzles.GIFTS[j]+"\n"
	h.panel("vr","ia uite ce-ți pică la fiecare joc.\n"+s,[["hai înapoi",story],["Plec",h.leave]],"MANUSCRIS")

func dawn():
	h.cinematic=false
	h.person=""
	h.theatre.hide()
	h.end_story(9)

func _exit_tree():
	audience.stop()