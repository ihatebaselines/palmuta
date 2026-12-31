extends Node3D
# Small props and optional interactions in the inn. All positions are in metres.
const WICKS=preload("res://Han/fitile.gd")
const FLAME=preload("res://Han/flacara.gdshader")
const TABLES=[Vector3(-2.919,.8,.749),Vector3(2.931,.8,.427),Vector3(5.571,.8,-1.017),Vector3(5.481,.8,1.467)]
var h
@onready var dog=$Lupu
@onready var soup=$Ciorba
var lid
var opening=false
var hinge:Tween
var slips={}
var sheet
var front=true
var splash
var drinking=false
var current_seat=0.
var marker=Vector3.INF
var rooms=[]
var balcony_walls=[]
var cellar=[]
var previous_mode=""
var font=SystemFont.new()

func setup(game):
	h=game
	font.font_names=["Georgia","Georgia Pro","Times New Roman"]
	lid=h.room.get_node_or_null("CapacTarot")
	h.TARGETS["Andi"]=[Vector3(-13.38,-3.04,-.11),2.27,"Andi   ·   Vorbește"]
	h.TARGETS["Bere"]=[Vector3(-3.798,1.247,-1.746),1.85,"Beau o bere   ·   +6"]
	h.TARGETS["Ciorba"]=[Vector3(-.69,1.19,-1.824),1.94,"Ciorba lui Matei"]
	h.TARGETS["Banca0"]=[Vector3(-3.65,.69,1.18),1.96,"Mă așez la masă"]
	h.TARGETS["Banca1"]=[Vector3(3.65,.69,.88),1.96,"Mă așez la masă"]
	h.TARGETS["Banca2"]=[Vector3(6.32,.69,-.61),1.96,"Mă așez la masă"]
	h.TARGETS["Banca3"]=[Vector3(4.76,.69,1.47),1.95,"Mă așez la masă"]
	h.TARGETS["Scaun"]=[Vector3(0,.687,.75),1.74,"Mă așez la masa de joc"]
	for key in ["BiletGeam","BiletApa","BiletGrajd"]:
		slips[key]=get_node(key)
		h.TARGETS[key]=[slips[key].position,2.18,"Citesc biletul"]
	for lamp in [$LuminaBaii,$JarCazan1,$LuciuCazan1,$JarCazan2,$LuciuCazan2]:h.nearby.append(lamp)
	for item in h.room.get_children()+h.get_children():
		if not item is MeshInstance3D or not item.mesh:continue
		if item.name.begins_with("Odaia"):balcony_walls.append(item)
		elif item.name.begins_with("Dus") or item.name in ["Arhiva","Registru","Zestre","SocluInel"]:rooms.append(item)
		if item.name in ["Tezaur","Dop","Teasc","Nicovala","SocluOchi","Fierarie"]:cellar.append(item)
		for j in item.mesh.get_surface_count():
			var base=item.get_active_material(j)
			if not base:continue
			if base.resource_name in ["Aramă","Poleială","Opaiț","Postav","Alamă","Lichid verde","Porțelan"]:
				var edited=base.duplicate()
				edited.roughness=clampf(edited.roughness+.14,.29,.88)
				if base.resource_name=="Postav":edited.albedo_color=Color("113c35")
				if edited.emission_enabled:edited.emission_energy_multiplier*=.48
				item.set_surface_override_material(j,edited)

func available(k):
	match k:
		"Andi":return h.player.position.z<1.255 and h.player.position.x< -12.
		"Ciorba":return soup.visible and h.player.position.z> -1.73
		"BiletGrajd":return h.player.position.z>3.64
		"BiletGeam":return h.player.position.z<3.32
		"BiletApa","Bere":return h.player.position.z> -1.71
		"Scaun":return h.player.position.z>.96
	return true

func use_action(k):
	if not available(k):return true
	if k=="Andi":
		h.say("Andi doarme dus. Îl auzi sforăind încet.")
		return true
	if k=="Ciorba":
		h.panel("Ciorba lui Matei","O singură porție în tot jocul. Te trezește cu 12 puncte, dar ai o șansă din trei să pierzi 8 puncte de rezistență până dormi.",[["Gust",consume.bind(k)],["O las lui Matei",h.leave]],"LINGURA DE LEMN")
		return true
	if k=="Bere":
		consume(k)
		return true
	if k in slips:
		h.mode="foaie"
		sheet=slips[k].duplicate()
		h.cam.add_child(sheet)
		sheet.rotation=Vector3.ZERO
		sheet.position=Vector3(0,0,-.38)
		sheet.set_meta("key",k)
		slips[k].hide()
		h.hud.get_node("Centru").hide()
		h.prompt.text="Click   ·   Întoarce      Rotiță   ·   Zoom      Esc   ·   Lasă foaia"
		h.prompt.show()
		front=true
		return true
	if k.begins_with("Banca") or k=="Scaun":
		var center=Vector3(0,.77,.198) if k=="Scaun" else TABLES[int(k.right(1))]
		sit(h.TARGETS[k][0],center)
		return true
	return false

func sit(p,center):
	p.y=1.241
	current_seat=Transform3D(Basis.IDENTITY,p).looking_at(center).basis.get_euler().y
	h.mode="asezat"
	h.player.velocity=Vector3.ZERO
	h.camera_tween=h.look_at_point(p,center,69.,.33 if h.motion==0 else .01)
	h.leisure.pet.seat(p,current_seat)
	h.prompt.text=h.binds.text(KEY_E)+h.binds.local("  ·  Mă ridic","  ·  Stand up")
	if p.distance_to(h.leisure.objects.PLACE)<2.:h.prompt.text+="     "+h.binds.text(KEY_Z)+h.binds.local("  ·  Zaruri","  ·  Dice")
	h.prompt.show()

func consume(k):
	if drinking or (k=="Ciorba" and (h.data.soup or not h.tv.unlocked())):return
	drinking=true
	h.sync_capacity()
	var old=h.data.alcohol
	var previous_heat=h.data.shot_heat
	var change=6 if k=="Bere" else (-12 if k=="Ciorba" else -8)
	var cursed=false
	if k=="Ciorba":
		h.data.soup=true
		cursed=randf()<1./3.
		h.data.curse=cursed
		h.data.night_cap=h.resistance()
	h.data.alcohol=clampi(old+change,0,h.data.night_cap-1)
	if change>0:h.remember_glass(8,change)
	else:h.dilute(old,old+change)
	h.me=h.data.alcohol
	if h.in_campaign():
		if k=="Bere":h.data.totals.beers+=1
		elif k=="Apa":h.History.water(h.data.totals,h.History.GLASS_ML)
	h.commit()
	var name_tag={"Bere":"Bere la halbă","Ciorba":"Ciorba lui Matei","Apa":"Artesia"}[k]
	h.prompt.hide()
	await h.drink_sin(name_tag+"   ◆   %+d"%(h.data.alcohol-old+h.data.shot_heat-previous_heat),finish_drink.bind(cursed),k=="Apa","beer" if k=="Bere" else "")
	
func finish_drink(cursed):
	drinking=false
	h.travel_to(h.player.position,h.yaw,h.pitch)
	if cursed:h.say("Blestemul lingurii   ·   −8 rezistență până dormi",4.)


func _process(_dt):
	if not h:return
	soup.visible=h.tv.unlocked() and not h.data.soup
	$CurentulSomesului.visible=h.data.mocan
	if h.display!=22:$SomesVotka.visible=h.data.mocan
	dog.visible=not h.aftermath.sleep.visible
	dog.position=Vector3(3.612,.70,.918) if h.seats[0]!=1 or h.game_view else Vector3(.69,.218,-.491)
	var wants_open=h.person=="Lada" and h.mode=="dialog"
	if lid and wants_open!=opening:
		opening=wants_open
		if hinge:hinge.kill()
		hinge=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		hinge.tween_property(lid,"rotation:x",-1.744 if opening else 0.,.61 if opening else .42)
		if opening:hinge.tween_property(lid,"rotation:x",-1.69,.122)
		hinge.tween_callback(h.sound.bind("carte"))
	if marker.distance_squared_to(h.cam.position)>.16 or h.mode!=previous_mode:
		previous_mode=h.mode
		marker=h.cam.position
		# Odaia meshes include the back wall of the balcony, visible over the bar.
		var wide=h.mode in ["film","intro"]
		var upstairs=wide or marker.y>1.92 or marker.z< -4.25
		var downstairs=wide or marker.y<1.1 or (marker.x< -1.6 and marker.z>-.7)
		for facade in balcony_walls:facade.visible=wide or marker.y>-.45
		for room in rooms:room.visible=upstairs
		for room in cellar:room.visible=downstairs

func handle(e):
	var key=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed
	if is_instance_valid(splash):return true
	if h.mode=="foaie":
		if (key and e.physical_keycode in [KEY_ESCAPE,KEY_E]) or (click and e.button_index==MOUSE_BUTTON_RIGHT):
			slips[sheet.get_meta("key")].show()
			sheet.queue_free()
			h.travel_to(h.player.position,h.yaw,h.pitch)
		elif click:
			if e.button_index==MOUSE_BUTTON_LEFT:
				front=not front
				var spin=create_tween().set_trans(Tween.TRANS_SINE)
				spin.tween_property(sheet,"rotation:y",0. if front else PI,.31)
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				sheet.position.z=clampf(sheet.position.z+(.032 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.032),-.58,-.267)
		elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			sheet.rotation.z=clampf(sheet.rotation.z-e.relative.x*.004,-.58,.58)
		return true
	if h.mode=="asezat":
		if key and e.physical_keycode in [KEY_ESCAPE,KEY_E,KEY_SPACE,KEY_W,KEY_S,KEY_A,KEY_D]:
			h.travel_to(h.player.position,h.yaw,h.pitch)
		elif e is InputEventMouseMotion:
			h.cam.rotation.y=clampf(h.cam.rotation.y-e.relative.x*.0021*h.sensitivity,current_seat-1.6,current_seat+1.6)
			h.cam.rotation.x=clampf(h.cam.rotation.x-e.relative.y*.0021*h.sensitivity,-1.23,.9)
		return true
	return false

func intro():
	if is_instance_valid(splash):return
	splash=$PLMStudios
	splash.motion=h.motion
	splash.music.bus="MuzicaHan"
	h.get_node("Muzica").stream_paused=true
	splash.finished.connect(end_intro,CONNECT_ONE_SHOT)
	splash.start(not h.skip_sound and h.songs and not h.mute)

func end_intro():
	h.get_node("Muzica").stream_paused=false
	splash=null
