extends RefCounted

# A separate pocket of the upper floor. Entry is conditional, return is
# unconditional, including after switching to a test and back.
const ENTRY=Vector3(11.869,3.6,-6.433)
const CENTER=Vector3(26.,3.6,-6.43)
var h
var door
var chamber
var fan=[]
var lamp
var page
var exit_door
var candles={}
var wood

func setup(game,kit):
	h=game
	wood=kit
	door=portal(ENTRY,-PI/2.)
	door.hide()
	h.TARGETS.Noua=[ENTRY+Vector3(-.14,1.31,0),2.34,""]
	chamber=wood.group(h,CENTER)
	chamber.name="Camera9"
	exit_door=portal(CENTER+Vector3(0,0,2.52),PI)
	h.TARGETS.Iesire9=[CENTER+Vector3(0,1.28,2.39),2.68,""]
	h.TARGETS.Jurnal9=[CENTER+Vector3(0,1.26,-1.44),2.42,""]
	var walls=wood.paint("82948d","clay_plaster")
	wood.block(chamber,Vector3(0,-.065,0),Vector3(4.6,.13,5.5),wood.paint("cda998","dark_wooden_planks"))
	wood.block(chamber,Vector3(0,3.2,0),Vector3(4.6,.16,5.5),wood.walnut)
	for side in [-1,1]:
		h.lane(26.+side*2.15,CENTER.z,.18,5.7,3.6,3.)
		h.lane(26.,CENTER.z+side*2.595,4.6,.18,3.6,3.)
		for axis in 2:
			var wall=wood.group(chamber,Vector3.ZERO,axis*PI/2.)
			var offset=side*(2.15 if axis else 2.595)
			wood.block(wall,Vector3(0,1.62,offset),Vector3(5.4,3.26,.15),walls)
			for y in [.146,1.01,2.82]:
				wood.block(wall,Vector3(0,y,offset-side*.081),Vector3(5.25,.126,.084),wood.timber)
			for x in [-1.77,-.94,.94,1.77]:
				wood.block(wall,Vector3(x,1.57,offset-side*.1),Vector3(.126,3.18,.086),wood.walnut)
			if not axis:continue
			for i in 3:
				var mural=wood.group(wall,Vector3((i-1)*1.434,1.88,offset-side*.154),PI if side>0 else 0.)
				wood.block(mural,Vector3.ZERO,Vector3(.78,1.11,.049),wood.brass)
				var picture=Sprite3D.new()
				mural.add_child(picture)
				picture.texture=load("res://Decor/Hanul-lui-Purcar_"+["436524","437397","436840","437658","436965","435809"][i+(3 if side==1 else 0)]+".jpg")
				picture.position.z=.029
				picture.scale=Vector3(.735/picture.texture.get_width(),1.06/picture.texture.get_height(),1.)
				picture.pixel_size=1.
				picture.modulate=Color(.74,.67,.53)
	for k in 3:
		wood.block(chamber,Vector3(0,.01+k*.006,0),Vector3(1.54-k*.078,.012,4.8-k*.078),[wood.felt,wood.brass,wood.teal][k])
	for i in 11:
		wood.diamond(chamber,Vector3(0,.033,i*.4-2.),.25,wood.felt).rotation.x=-PI/2.
	h.lane(26.,CENTER.z-2.03,1.98,1.07,3.6,1.62)
	for x in [-.78,.78]:
		wood.block(chamber,Vector3(x,.429,-1.99),Vector3(.119,.876,.734),wood.walnut)
		var light=wood.lamp(chamber,Vector3(x,1.156,-1.9),"ffac57",1.24,2.08)
		wood.block(chamber,Vector3(x,.96,-1.91),Vector3(.078,.218,.078),wood.ivory)
		var flame=wood.sphere(chamber,Vector3(x,1.108,-1.91),Vector3(.044,.094,.044),wood.cream)
		var key="SfesnicIX"+("L" if x<0 else "R")
		h.TARGETS[key]=[flame.global_position-Vector3.UP*.042,2.05,""]
		candles[key]=[light,flame]
	wood.block(chamber,Vector3(0,.813,-1.99),Vector3(1.92,.1,.79),wood.timber)
	wood.block(chamber,Vector3(0,.871,-1.99),Vector3(1.89,.016,.765),wood.felt)
	page=wood.group(chamber,Vector3(0,1.044,-1.811))
	page.rotation.x=-.704
	wood.block(page,Vector3.ZERO,Vector3(.47,.33,.06),wood.walnut)
	wood.block(page,Vector3(0,0,.033),Vector3(.435,.29,.012),wood.ivory)
	wood.lettering(page,Vector3(0,0,.042),"IX",.134,Color("683525"))
	wood.lettering(chamber,Vector3(0,2.49,-2.459),"◆     I X     ◆",.18)
	for i in 9:
		var card=Sprite3D.new()
		chamber.add_child(card)
		card.texture=load("res://Joc/verso.png")
		card.pixel_size=.171/card.texture.get_width()
		card.position=Vector3((i-4)*.277,1.81,-2.174)
		card.rotation.z=(4-i)*.152
		fan.append(card)
	lamp=wood.lamp(chamber,Vector3(0,2.46,.72),"85cced",2.69,5.)
	chamber.hide()
	exit_door.hide()

func portal(at,yaw):
	var d=wood.group(h,at,yaw)
	wood.block(d,Vector3(0,1.183,0),Vector3(1.34,2.366,.089),wood.ink)
	for s in [-1,1]:
		wood.block(d,Vector3(s*.727,1.235,.006),Vector3(.133,2.47,.226),wood.timber)
		wood.block(d,Vector3(s*.655,1.189,.109),Vector3(.018,2.38,.026),wood.brass)
		for y in [.124,.854,2.263]:
			wood.block(d,Vector3(s*.728,y,.044),Vector3(.168,.063,.193),wood.brass)
	wood.block(d,Vector3(0,2.417,.031),Vector3(1.71,.123,.23),wood.timber)
	for i in 7:wood.block(d,Vector3((i-3)*.18,1.167,.052),Vector3(.176,2.334,.045),wood.walnut)
	for y in [.278,.729,2.133]:wood.block(d,Vector3(0,y,.081),Vector3(1.257,.05,.043),wood.brass)
	for i in 3:wood.diamond(d,Vector3(0,1.466,.085+.014*i),.76-.069*i,[wood.timber,wood.brass,wood.teal][i])
	wood.lettering(d,Vector3(0,1.472,.13),"9",.442)
	wood.sphere(d,Vector3(.52,1.038,.169),Vector3.ONE*.142,wood.brass)
	wood.lamp(d,Vector3(0,1.86,.655),"d78a56",.97,2.26)
	return d

func unlocked():
	return h.breeze.cat.social.trust()>=60 and "Fitil0" in h.data.get("unlit",[]) and not h.data.lost and not h.locked_inside()

func inside():
	return h.player.position.x>22. and h.player.position.distance_squared_to(CENTER)<17.

func tick():
	door.visible=unlocked() and h.cam.position.distance_squared_to(ENTRY)<47.
	var occupied=inside()
	chamber.visible=occupied
	exit_door.visible=occupied
	if not occupied:return
	for key in candles:
		candles[key][0].visible=key not in h.data.unlit
		candles[key][1].visible=candles[key][0].visible
		candles[key][1].scale.y=.095+.017*sin(h.t*12.+candles[key][1].position.x)
	for i in 9:
		fan[i].position.y=1.618+.44*sin(PI*i/8.)+.042*sin(h.t*1.72+i)*[1.,.35,0.][h.motion]
		fan[i].rotation.y=.15*sin(h.t*.83+i)*int(h.motion<2)

func use(key):
	if key=="Jurnal9":
		var enemy=h.CAST_NAMES[h.leisure.pet.dislike()]
		h.say(h.breeze.cat.social.local("În registru, Mița a zgâriat un singur nume.   ◆   ","The guest book has claw marks across just one name.   ◆   ")+enemy,4.5)
		for i in 9:
			var card=fan[i]
			if card.has_meta("flipped"):continue
			card.set_meta("flipped",true)
			var tw=h.create_tween()
			tw.tween_interval(i*.062)
			tw.tween_property(card,"scale:x",.01,.14)
			tw.tween_callback(card.set_texture.bind(load("res://Joc/cupa-"+("A" if i==0 else str(i+1))+".png")))
			tw.tween_property(card,"scale:x",1.,.16)
		h.sound("carte")
		return
	var enter=key=="Noua"
	if enter and not unlocked():return
	h.mode="transition"
	h.prompt.hide()
	h.sound("usa")
	h.fade.show()
	h.fade.modulate.a=0.
	await h.create_tween().tween_property(h.fade,"modulate:a",1.,.26).finished
	if enter:
		for card in fan:
			if card.has_meta("flipped"):card.remove_meta("flipped")
			card.texture=load("res://Joc/verso.png")
			card.scale.x=1.
		h.travel_to(CENTER+Vector3(0,0,1.76),0.,-.017)
		h.say(h.breeze.cat.social.local("Camera 9    ◆    Registrul Miței","Room 9    ◆    Mița’s guest book"))
	else:h.travel_to(Vector3(10.64,3.6,-6.43),PI/2.,-.05)
	tick()
	h.mode="transition"
	await h.create_tween().tween_property(h.fade,"modulate:a",0.,.28).finished
	h.fade.hide()
	h.mode="walk"
