extends Node3D
# Layer 32 is a tabletop world. The inn's movement walls go right through
# the tables, so the little objects use separate, accurate support surfaces.
const LAYER=32
const FACES=[Vector3.UP,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.DOWN]
const MARKS=[[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]]
const PLACE=Vector3(2.586,.832,.294)
const NAMES=["Zar1","Zar2"]
const AIM=["Purcar","Ion","Vasile","Bora","Ancuta","Cipri"]
var h
var props
var dice=[]
var coins={}
var loose=[]
var rng=RandomNumberGenerator.new()
var rolling=false
var timer=0.
var last_roll=[]
var next_throw=-1.
var hits=0
var spinning={}
var toys=[]
var displaced={}
var wood

func nudge(obj):
	if rolling or not obj.freeze or (obj in coins.values() and coins.find_key(obj) in spinning):return
	if obj not in dice and obj not in coins.values():return
	displaced[obj]=h.t+16.
	if obj.has_meta("poked"):obj.remove_meta("poked")
	launch(obj,obj.position,Vector3(-1.64,.52,-.14),Vector3(-.6,3.,7.))
	h.cue("Poc" if obj in dice else "cheie",-13.,1.24)

func setup(game,kit):
	h=game
	wood=kit
	props=h.gestures.props
	h.add_child(self)
	name="Jucarii"
	rng.randomize()
	var table=CylinderShape3D.new()
	table.height=.125
	table.radius=.658
	solid(Vector3(0,.701,.198),table)
	for center in h.details.TABLES:solid(center-Vector3.UP*.082,box(Vector3(1.073,.126,1.694)))
	solid(Vector3(0,-.059,0),box(Vector3(20.,.142,7.15)))
	solid(Vector3(0,.547,-2.16),box(Vector3(3.9,1.13,1.08)))
	# Bumpers on the side table, where the jug, bowls and candle stand.
	for obstacle in [[2.93,.865,.106,.23],[2.93,.002,.048,.22],[2.764,.427,.11,.08],[3.102,.427,.11,.08]]:
		var cylinder=CylinderShape3D.new()
		cylinder.radius=obstacle[2]
		cylinder.height=obstacle[3]
		solid(Vector3(obstacle[0],.78+cylinder.height*.5,obstacle[1]),cylinder)
	for i in 2:
		var die=rigid(box(Vector3.ONE*.083),.029,.37)
		die.position=PLACE+Vector3(.126*i,0,-.048*i)
		die.rotation.y=.23-.47*i
		wood.block(die,Vector3.ZERO,Vector3.ONE*.083,wood.ivory).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for j in 6:
			var face=wood.group(die,Vector3.ZERO)
			face.basis=Basis(Quaternion(Vector3.BACK,FACES[j]))
			for spot in MARKS[j]:
				wood.sphere(face,Vector3((spot%3-1)*.022,(floorf(spot/3.)-1)*.022,.0417),Vector3(.014,.014,.002),wood.felt if j==0 else wood.ink)
		dice.append(die)
		h.TARGETS[NAMES[i]]=[die.position,2.1,""]
	for key in props.coins:
		var chip=CylinderShape3D.new()
		chip.radius=.041
		chip.height=.012
		var body=rigid(chip,.02,.31)
		body.position=props.POINTS[key]
		props.coins[key].reparent(body,false)
		props.coins[key].position=Vector3.ZERO
		coins[key]=body

func box(span):
	var shape=BoxShape3D.new()
	shape.size=span
	return shape

func attach(body,shape):
	var c=CollisionShape3D.new()
	c.shape=shape
	body.add_child(c)
	body.collision_layer=LAYER
	body.collision_mask=LAYER
	add_child(body)

func solid(pos,shape):
	var body=StaticBody3D.new()
	attach(body,shape)
	body.position=pos

func rigid(shape,weight,bounce):
	var obj=RigidBody3D.new()
	obj.mass=weight
	obj.freeze=true
	obj.continuous_cd=true
	obj.linear_damp=.31
	obj.angular_damp=.58
	obj.physics_material_override=PhysicsMaterial.new()
	obj.physics_material_override.friction=.67
	obj.physics_material_override.bounce=bounce
	obj.contact_monitor=true
	obj.max_contacts_reported=3
	attach(obj,shape)
	obj.body_entered.connect(impact.bind(obj))
	return obj

func impact(_surface,obj):
	var speed=obj.linear_velocity.length()
	if speed>.38 and visible and h.mode in ["walk","asezat"] and h.t>obj.get_meta("last_hit",-1.):
		obj.set_meta("last_hit",h.t+.087)
		h.cue("cheie" if obj in coins.values() else ("carte" if obj in loose else "Poc"),clampf(-25.+speed*2.,-24.,-12.),rng.randf_range(1.1,1.52))

func launch(obj,pos,v,w):
	obj.position=pos
	obj.freeze=false
	obj.sleeping=false
	obj.linear_velocity=v
	obj.angular_velocity=w

func roll():
	if rolling:return
	for obj in dice:
		displaced.erase(obj)
		if obj.has_meta("poked"):obj.remove_meta("poked")
		toys.erase(obj)
	rolling=true
	timer=0.
	last_roll=[]
	h.sound("Poc",-14.)
	for i in 2:
		var die=dice[i]
		var at=PLACE+Vector3(.13*i,.081,-.062*i)
		die.rotation=Vector3(rng.randf(),rng.randf(),rng.randf())*TAU
		launch(die,at,Vector3(rng.randf_range(.04,.33),rng.randf_range(1.84,2.32),rng.randf_range(-.74,-.08)),Vector3(rng.randf_range(-17.,17.),rng.randf_range(-16.,16.),rng.randf_range(13.,27.)))

func face_up(body):
	var up=body.basis.inverse()*Vector3.UP
	var best=0
	for i in 6:
		if up.dot(FACES[i])>up.dot(FACES[best]):best=i
	return best+1

func flip(key):
	if spinning.has(key):return
	var body=coins[key]
	displaced.erase(body)
	if body.has_meta("poked"):body.remove_meta("poked")
	toys.erase(body)
	body.rotation=Vector3.ZERO
	var drift=rng.randf_range(-.125,.125)
	launch(body,props.POINTS[key]+Vector3.UP*.026,Vector3(drift,2.86,-.071),Vector3(rng.randf_range(16.,32.),.0,drift*4.))
	spinning[key]=0.
	h.cue("cheie",-10.,1.43)

func settled(obj):
	return obj.sleeping or (obj.linear_velocity.length_squared()<.002 and obj.angular_velocity.length_squared()<.071)

func finish_roll():
	var failed=false
	for i in 2:
		var body=dice[i]
		if body.position.y<.4:
			toy(body)
		elif body.basis.inverse().y.abs()[body.basis.inverse().y.abs().max_axis_index()]<.975:
			failed=true
		last_roll.append(face_up(body))
		body.freeze=true
	rolling=false
	if failed:
		h.say(props.choose("Zar înclinat. Mai aruncă o dată!","Cocked die. Roll again!"))
		return
	h.say(props.choose("Zaruri   ◆   %d + %d = %d","Dice   ◆   %d + %d = %d")%[last_roll[0],last_roll[1],last_roll[0]+last_roll[1]],2.25)

func toy(obj):
	if obj not in toys:toys.append(obj)
	obj.set_meta("retry",h.t+.6)
	if not obj.has_meta("poked") and h.leisure.pet.chase(obj):obj.set_meta("poked",true)

func throw_card():
	if h.t<next_throw:return
	next_throw=h.t+.48
	var start=h.cam.to_global(Vector3(.121,-.143,-.204))
	var forward=-h.cam.global_basis.z
	var target=-1
	var closest=7.4
	var end
	for j in AIM.size():
		var ix=j if j<5 else 6
		var guest=h.gestures.cast[ix]
		if not guest.is_visible_in_tree() or absf(guest.global_position.y-1.)>1.:continue
		var pt=h.TARGETS[AIM[j]][0]
		var diff=pt-h.cam.global_position
		var depth=forward.dot(diff)
		if depth<=.42 or depth>=closest or (diff-forward*depth).length()>.424:continue
		target=ix
		closest=depth
		end=pt
	var body=rigid(box(Vector3(.108,.016,.155)),.013,.16)
	loose.append(body)
	# Printed on both sides. A pale edge keeps a fallen card visible on the rug.
	wood.block(body,Vector3.ZERO,Vector3(.108,.007,.155),wood.ivory).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for side in [1,-1]:
		var card=Sprite3D.new()
		card.texture=load("res://Joc/cupa-"+["A","7","K","3","J"][loose.size()%5]+".png") if side>0 else load("res://Joc/verso.png")
		card.rotation.x=-PI*.5*side
		card.position.y=.004*side
		card.pixel_size=.104/card.texture.get_width()
		card.double_sided=false
		body.add_child(card)
	var v=forward*3.4+Vector3.UP*.32
	if target>=0:
		var seconds=clampf(closest/8.,.18,.86)
		v=(end-start)/seconds+Vector3.UP*4.9*seconds
		body.linear_damp=0.
		body.linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
		body.set_meta("aim",target)
		body.set_meta("end",end)
		body.set_meta("until",h.t+seconds+.12)
	body.set_meta("born",h.t)
	launch(body,start,v,Vector3(.39,15.,.11))
	h.cue("carte",-4.,1.26)
	if loose.size()>7:discard(loose[0])

func discard(obj):
	toys.erase(obj)
	loose.erase(obj)
	obj.queue_free()

func hit(body,ix):
	body.remove_meta("aim")
	hits+=1
	body.linear_velocity=Vector3(rng.randf_range(-.6,.6),.61,.62)
	body.angular_velocity=Vector3(6.,4.,.6)
	var actor=h.gestures.cast[ix]
	var id=h.seats[ix] if ix<4 else ix
	h.gesture(actor,"ras" if id in [0,1,7] else "frunte")
	var line=["Asta se pune la mână?","Nu-mi nimeri părul!","Păstreaz-o pentru dublă!","Crezi că asta mă sperie?","Îți trec și cartea pe caiet.","Am prins-o!","Ia-o de jos, prințe.","Mai dă una!"]
	var english=["Does that count?","Watch the hair!","Save it for a double!","Is that meant to scare me?","That’s going on your tab.","Caught it!","Pick it up, prince.","Another one!"]
	h.say(h.CAST_IDS[id]+"   ·   "+props.choose(line[id],english[id]),2.)
	h.cue("carte",-7.,.82)

func reset_die(i):
	var obj=dice[i]
	displaced.erase(obj)
	toys.erase(obj)
	obj.freeze=true
	obj.position=PLACE+Vector3(.126*i,0,-.048*i)
	obj.rotation=Vector3(0,.23-.47*i,0)
	h.TARGETS[NAMES[i]][0]=obj.position

func reset_coin(key):
	var obj=coins[key]
	displaced.erase(obj)
	obj.freeze=true
	obj.position=props.POINTS[key]
	obj.rotation=Vector3.ZERO
	h.TARGETS[key][0]=obj.position
	toys.erase(obj)

func reset():
	for body in loose.duplicate():discard(body)
	for key in coins:reset_coin(key)
	for i in 2:reset_die(i)
	rolling=false
	spinning.clear()
	toys.clear()

func _physics_process(dt):
	var active=h.mode in ["walk","asezat"] and not h.game_view and not h.data.lost and absf(h.player.position.y)<.2 and h.player.position.z<3.6
	visible=active
	if not active:
		if rolling or spinning or loose or toys or displaced:reset()
		return
	for body in displaced.keys():
		if h.t>displaced[body]:
			if body in dice:reset_die(dice.find(body))
			else:reset_coin(coins.find_key(body))
		elif body.position.y<.14 and settled(body) and body not in toys:toy(body)
	if rolling:
		timer+=dt
		if timer>4. or (timer>.51 and settled(dice[0]) and settled(dice[1])):finish_roll()
	for i in 2:
		var obj=dice[i]
		var offset=obj.position-PLACE
		if obj.position.y<-.12 or (obj not in displaced and not rolling and obj.position.y>.5 and (absf(offset.z)>.94 or offset.x<-.19 or offset.x>.86)):reset_die(i)
		h.TARGETS[NAMES[i]][0]=obj.position
	for key in coins:
		var obj=coins[key]
		h.TARGETS[key][0]=obj.position
		if spinning.has(key):
			spinning[key]+=dt
			if spinning[key]>3. or (spinning[key]>.5 and settled(obj)):
				spinning.erase(key)
				var side=int(obj.basis.y.y<0)
				props.comment(key,side)
				if obj.position.y<.45:
					toy(obj)
				else:
					obj.freeze=true
					obj.rotation=Vector3(PI*side,0,0)
					obj.position=props.POINTS[key]
		if obj.position.y<-.1:reset_coin(key)
	for obj in loose.duplicate():
		if obj.has_meta("aim") and h.t<obj.get_meta("until") and obj.position.distance_squared_to(obj.get_meta("end"))<.079:
			hit(obj,obj.get_meta("aim"))
		var pos=obj.position
		if pos.y<-.1 or absf(pos.x)>6.8 or absf(pos.z)>3.4 or h.t-obj.get_meta("born")>17.:discard(obj)
		elif pos.y<.086 and settled(obj) and obj not in toys:toy(obj)
	for obj in toys.duplicate():
		if obj.position.y>.35:toys.erase(obj)
		elif not obj.has_meta("poked") and h.t>obj.get_meta("retry",0.):
			obj.set_meta("retry",h.t+.6)
			if h.leisure.pet.chase(obj):obj.set_meta("poked",true)
