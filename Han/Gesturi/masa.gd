extends Node3D
# Table props live outside the duel arena. They never enter either deck.
const POINTS={
	"BanStanga":Vector3(-2.51,.787,1.17),
	"BanDreapta":Vector3(2.56,.787,.89),
	"BanJoc":Vector3(-.25,.772,.49),
	"Bilet":Vector3(.28,.816,.534),
	"BateMasa":Vector3(0,.777,.733)
}
const ITEMS=["BanStanga","BanDreapta","BanJoc","Bilet","BateMasa"]
var h
var coins={}
var busy=false
var timer
var vessel
var note
var light
var gift
var base=Vector3.ZERO
var props_wave
var gold=StandardMaterial3D.new()
var enamel=StandardMaterial3D.new()

func choose(ro,en):
	return en if TranslationServer.get_locale().begins_with("en") else ro

func setup(game):
	h=game
	h.add_child(self)
	name="LaMese"
	gold.albedo_color=Color("f6ae45")
	gold.metallic=.61
	gold.roughness=.29
	gold.emission_enabled=true
	gold.emission=Color("9d5311")
	enamel.albedo_color=Color("90361e")
	for key in ITEMS:
		h.TARGETS[key]=[POINTS[key],1.91,""]
		if key.begins_with("Ban"):
			var obj=coin()
			add_child(obj)
			coins[key]=obj
			obj.position=POINTS[key]
	base=POINTS.Bilet-Vector3.UP*.008
	# A second cup outside the actual tray. It can never become a valid pick.
	vessel=h.tray[0].duplicate()
	add_child(vessel)
	vessel.position=base
	vessel.rotation.y=.72
	vessel.scale=Vector3.ONE*1.22
	for i in vessel.mesh.get_surface_count():
		var mat=vessel.get_active_material(i)
		if mat is ShaderMaterial and mat.shader==h.fills[0].shader:
			var own=mat.duplicate()
			own.set_shader_parameter("liquid",Color("973525"))
			vessel.set_surface_override_material(i,own)
			props_wave=h.gestures.Wave.new(vessel,own)
			h.gestures.waves.append(props_wave)
	note=MeshInstance3D.new()
	add_child(note)
	note.mesh=BoxMesh.new()
	note.mesh.size=Vector3(.092,.002,.121)
	note.position=Vector3(base.x,.766,base.z)
	note.rotation.y=-.14
	var paper=StandardMaterial3D.new()
	paper.albedo_color=Color("efca8f")
	note.material_override=paper
	for i in 5:
		var line=MeshInstance3D.new()
		note.add_child(line)
		line.mesh=BoxMesh.new()
		line.mesh.size=Vector3(.05 if i!=4 else .025,.001,.004)
		line.position=Vector3(-.005,.0015,.014*i-.02)
		line.material_override=enamel
	light=OmniLight3D.new()
	add_child(light)
	light.light_color=Color("ffc973")
	light.omni_range=.32
	light.light_energy=.51
	light.hide()
	hide()

func available():
	return h.mode=="walk" and not h.game_view and not h.secret_fight and absf(h.player.position.y)<.2 and not h.data.lost

func _process(_dt):
	visible=available()
	if not visible and busy:
		timer.kill()
		busy=false
		vessel.position=base
		vessel.rotation=Vector3(0,.72,0)
	if not visible:return
	light.visible=h.target in ITEMS
	if light.visible:light.position=h.TARGETS[h.target][0]+Vector3.UP*.135

func title(key):
	if key=="Bilet":return choose("Ridică ceașca","Lift the cup")
	if key=="BateMasa":return choose("Bate în masă · Cheamă Mița","Tap the table · Call Mița")
	return choose("Aruncă moneda","Flip the coin")

func disc(parent,radius,y,height,mat):
	var d=MeshInstance3D.new()
	parent.add_child(d)
	d.mesh=CylinderMesh.new()
	d.mesh.top_radius=radius
	d.mesh.bottom_radius=radius
	d.mesh.height=height
	d.mesh.radial_segments=32
	d.position.y=y
	d.material_override=mat

func coin():
	var root=Node3D.new()
	disc(root,.041,0.,.008,gold)
	for side in [-1,1]:
		disc(root,.035,side*.004,.001,enamel)
		disc(root,.032,side*.0047,.001,gold)
		var stamp=Label3D.new()
		root.add_child(stamp)
		stamp.text="1" if side==1 else "◆"
		stamp.font_size=64
		stamp.outline_size=0
		stamp.modulate=Color("582613")
		stamp.pixel_size=.00085
		stamp.position.y=side*.0057
		stamp.rotation.x=-side*PI*.5
	return root

func interact(key):
	if busy or not available():return
	if key=="BateMasa":
		if h.t<h.breeze.cat.social.beckon_after:return
		h.breeze.cat.social.call_to_table()
		h.cue("carte",-3.,.78)
		h.say(choose("Mița a auzit bătaia.","Mița heard the knock."),1.6)
		return
	if key in coins:
		h.leisure.objects.flip(key)
		return
	busy=true
	timer=create_tween()
	if key=="Bilet":
		h.cue("ceasca",-6.,.84)
		timer.tween_method(lift,.0,1.,.4)
		timer.tween_callback(read_note)
		timer.tween_interval(2.18)
		timer.tween_method(lift,1.,.0,.38)
		timer.tween_callback(h.cue.bind("ceasca",-8.,.98))
	timer.tween_callback(release)

func release():
	busy=false

func lift(f):
	var w=smoothstep(.0,1.,f)
	vessel.position=base+Vector3(.154,.197,.028)*w
	vessel.rotation.z=-w*.11

func read_note():
	var msg=choose("Sub ceașcă scrie „Soarele de lângă lăutari se rotește după victoria cu Bora.”","The note reads “The sun beside the musicians turns after you beat Bora.”")
	if "Petruț_invins" in h.data.keys:msg=choose("„În baia camerei 1, caută ochiul din perete.”","“Look for the eye in the wall of room 1’s bathroom.”")
	h.say(msg,4.)

func comment(key,side):
	h.cue("cheie",-9.,1.48)
	var ix=1 if key=="BanStanga" else (2 if key=="BanDreapta" else 0)
	var guest=h.gestures.cast[ix]
	if guest.visible:h.gesture(guest,"ras" if side else "vorba")
	var label=h.CAST_NAMES[h.seats[ix]].split(" ")[0]
	if h.seats[ix]==6:label="Cipri"
	var line=choose("Cap! Păstrează-l pentru ultima mână.","Heads! Save it for the last hand.") if side==0 else choose("Pajură! Norocul stă la mine.","Tails! Luck is on my side.")
	h.say((label+"  ·  " if guest.visible else "")+line,2.4)

func present(cat,id):
	if is_instance_valid(gift):gift.queue_free()
	if id<0:
		gift=coin()
		gift.rotation.x=1.14
		h.cue("cheie",-7.,1.38)
	else:
		gift=Sprite3D.new()
		gift.texture=load(h.R.art(id))
		gift.pixel_size=.129/gift.texture.get_width()
		gift.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		h.cue("Carton",-5.,1.)
	add_child(gift)
	gift.position=cat.to_global(Vector3(.226,.14,0.))
	var tween=gift.create_tween()
	tween.tween_property(gift,"position",cat.position+Vector3.UP*.47,.49).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(.64)
	tween.tween_property(gift,"scale",Vector3.ONE*.01,.21)
	tween.tween_callback(gift.queue_free)
