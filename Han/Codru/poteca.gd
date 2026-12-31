extends "res://Han/Codru/urmarire.gd"

const BLUE=Color("82e4ff")
const IVORY=Color("ffedcb")
const REACH=9.6
const DOOR=Vector3(0.,0.,-154.68)
var state="woods"
var won=false
var linked=false
var light=0.
var distant=false
var cipri
var prince
var gaze=[]
var step_m=0.
var step_c=0.
var flutter=0.
var rear=false
var actor_light
var light_ring
var speech=""
var words=0.
var finish_time=0.
var last_place=0
var near_door=false
var hold=0.
var azimuth=0.
var route=PackedVector3Array()
var ending_start

func start(_id,game):
	h=game
	add_child(cam)
	cam.fov=73.
	cam.far=81.
	cam.near=.042
	cam.current=true
	pitch=-.095
	build_forest()
	crossing()
	sounds()
	hero=at(0.,.1)
	stalker()
	cipri=node(at(-.6,-2.14))
	prince=Sprite3D.new()
	cipri.add_child(prince)
	prince.texture=preload("res://Han/Codru/Cipri.png")
	prince.hframes=3
	prince.frame=1
	prince.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	prince.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	prince.pixel_size=1.891/prince.texture.get_height()
	prince.position.y=.924
	prince.modulate=Color("9eafbf")
	var contact=material("0a0712")
	contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.albedo_color=Color("09071880")
	ball(cipri,Vector3.ZERO,Vector3(.34,.028,.258),contact)
	actor_light=point(cipri.position,COLD,3.8,.29)
	for lamp_side in [-1,1]:
		var lamp=SpotLight3D.new()
		cam.add_child(lamp)
		lamp.position=Vector3(lamp_side*.041,-.015,-.09)
		lamp.light_color=Color("54beff")
		lamp.spot_range=23.
		lamp.spot_angle=28. if lamp_side==1 else 52.
		lamp.spot_angle_attenuation=1.89
		lamp.spot_attenuation=1.34
		lamp.rotation.x=-.14
		lamp.light_energy=0.
		gaze.append(lamp)
	light_ring=point(hero,COLD,4.87,.0)
	route.append(hero)
	speak("Mögötted vagyok. Ne hagyj itt!",4.)
	view()
	beads_tick()

func fight_over():return won
func loss_cost():return 0

func speak(text,seconds=2.8):
	speech=text
	words=seconds

func pause():
	super.pause()
	for s in voices+[wind,player_foot,npc_foot,predator_foot,current_sound]:s.stream_paused=paused

func handle(e):
	if paused:
		super.handle(e)
		return
	if won:return
	if e is InputEventMouseMotion:
		yaw=wrapf(yaw-e.screen_relative.x*.0022*h.sensitivity,-PI,PI)
		pitch=clampf(pitch-e.screen_relative.y*.0021*h.sensitivity,-1.34,1.32)
		view()

var bridge_focus=0.
func view():
	var bob=.028*sin(steps*3.84) if h.motion==0 else .0
	cam.position=hero+Vector3.UP*(1.651+bob)
	if on_bridge(hero) and h.motion==0:cam.rotation.z=-sway*bend(-hero.z)*.65
	cam.rotation=Vector3(pitch,yaw+(PI if rear else 0.),cam.rotation.z if on_bridge(hero) and h.motion==0 else .0)
	# Follow his splash with the camera only. Movement stays relative to player input.
	var follow=h.motion==0 and not rear and final_phase in [2,3] and absf(wrapf(yaw,-PI,PI))<.61
	bridge_focus=lerpf(bridge_focus,1. if follow else 0.,1.-exp(-4.3*get_process_delta_time()))
	if bridge_focus>.003 and not rear:
		var gaze_at=hunter.position+Vector3.UP*(1.9 if final_phase==3 else 1.03)
		var aim=(gaze_at-cam.position).normalized()
		var pan=clampf(atan2(-aim.x,maxf(.08,-aim.z)),-1.19,1.19)
		cam.rotation.y=lerp_angle(yaw,pan,.83*bridge_focus)
		cam.rotation.x=lerpf(pitch,clampf(asin(aim.y),-.97,.29),.81*bridge_focus)
	# The lens and camera follow the inn settings. Don't rotate the walking direction.
	if h.drift>0.:
		var strength=h.drift*h.drift
		cam.rotation+=Vector3(.019*sin(clock*2.39),.034*sin(clock*1.9),.056*sin(clock*1.7))*strength
	h.trip_camera(cam)
	light_ring.position=cam.position
	actor_light.position=cipri.position+Vector3.UP*1.41
	for j in 2:gaze[j].light_energy=light*[2.38,4.2][j]
	light_ring.light_energy=.125+light*.61
	prince.modulate=Color("7c899e").lerp(Color("b7d5e5"),light)

func beads_tick():
	# Small cold motes show the way back to the trail even after a wrong turn.
	var d=clampf(-hero.z,0.,LENGTH-6.)
	var closest=at(trail(d),d)
	var closest_d=d
	for i in range(-18,20):
		var trail_distance=clampf(d+i,0.,LENGTH-6.)
		var p=at(trail(trail_distance),trail_distance)
		if p.distance_squared_to(hero)<closest.distance_squared_to(hero):
			closest=p
			closest_d=trail_distance
	var lateral=hero.distance_to(closest)
	var guide=cipri.position if distant else at(trail(closest_d+5.),closest_d+5.)
	if lateral>6. and not distant:guide=closest
	var head=guide-hero
	azimuth=atan2(cam.basis.x.dot(head),-cam.basis.z.dot(head))
	for i in beads.size():
		var bead=beads[i]
		var along=fposmod(i*.294+clock*1.46,21.16)
		bead.visible=light>.115 and not won and along>1.3
		if not bead.visible:continue
		var m=closest_d+along-lateral
		if distant:
			bead.position=hero.lerp(cipri.position,minf(1.,along/maxf(1.,gap)))
			bead.visible=along<gap
		elif along<lateral:bead.position=hero.lerp(closest,along/maxf(.01,lateral))
		else:
			bead.position=at(trail(m),m)
			bead.visible=m<154.8
		bead.position.x+=.22*sin(i*7.+clock)
		bead.position.y=floor_at(bead.position.x,-bead.position.z)+.151+.102*cos(i+clock*1.26)
		bead.scale=Vector3(.044,.018,.062)*light*(.63+.32*sin(i*1.94+clock))
	for ribbon in signs:ribbon.rotation.z=.503+.17*sin(clock*1.9+ribbon.position.y)

func slide(p,v):
	var a=p+v
	if walkable(a):return at(a.x,-a.z)
	var lateral=Vector3(a.x,0.,p.z)
	if walkable(lateral):return at(lateral.x,-lateral.z)
	var front=Vector3(p.x,0.,a.z)
	return at(front.x,-front.z) if walkable(front) else p

func walk_path(dt,stick,holding,running):
	var before=hero
	var stride_speed=5.84 if running else 3.46
	# Cipri follows the actual footsteps, including the stagger. Keep some footing on planks.
	h.footing(dt,stick.length_squared()>0. and not on_bridge(hero))
	stride_speed*=lerpf(1.,h.stumble_speed,.52)
	var wobble=h.stagger(clock)*(.38 if on_bridge(hero) else .71)
	hero=slide(hero,Vector3(stick.x,0.,stick.y).limit_length().rotated(Vector3.UP,yaw+wobble)*stride_speed*dt)
	var step_size=before.distance_to(hero)
	steps+=step_size
	step_m+=step_size
	if step_m>1.61:
		step_m=0.
		footsteps(player_foot,hero)
	# Retrace sampled footsteps rather than cutting through trunks. Backtracking
	# erases a loop, and the guide waits whenever Cipri is out of sight.
	if route.is_empty() or route[-1].distance_to(hero)>.235:
		for j in maxi(0,route.size()-1):
			if route[j].distance_squared_to(hero)<.16:
				route.resize(j+1)
				break
		route.append(hero)
	gap=hero.distance_to(cipri.position)
	if gap>REACH and not distant:speak("Várj! Nem látlak!")
	distant=gap>(8.95 if distant else REACH)
	linked=holding and not distant
	light=move_toward(light,1. if holding else 0.,dt*3.61)
	var moved=0.
	if gap<1.6:
		route.clear()
		route.append(hero)
	if linked and gap>2.25:
		var budget=dt*clampf(3.66+(gap-2.25)*.37,3.65,5.21)
		while budget>.00001 and not route.is_empty():
			var p=cipri.position
			cipri.position=p.move_toward(route[0],budget)
			var delta=p.distance_to(cipri.position)
			budget-=delta
			moved+=delta
			if cipri.position.distance_to(route[0])<.001:route.remove_at(0)
			else:break
	step_c+=moved
	flutter+=moved
	if step_c>1.62:
		step_c=0.
		footsteps(npc_foot,cipri.position)
	prince.frame=[0,1,2,1][floori(flutter*2.7)%4] if moved>.0001 else 1
	prince.flip_h=prince.frame==2
	if -hero.z>58. and last_place==0:
		last_place=1
		speak("Ez a kerek tisztás. Ne állj meg!")
	if -hero.z>133. and last_place==1:
		last_place=2
		speak("Ott a fogadó! A hátsó ajtó!")
	near_door=hero.distance_to(DOOR)<2.53
	if near_door and linked and cipri.position.distance_to(DOOR)<5.4:
		hold+=dt
		if hold>=.52:
			won=true
			ending_start=cam.transform
			speak("Köszönöm, hogy hazahoztál!",3.)
			h.cue("cheie",-5.,.65)
	else:hold=0.

func reset_trail():
	var d=121. if second_bank else .1
	hero=at(trail(d),d)
	cipri.position=at(trail(d-2.27),d-2.27)
	hunter.position=at(trail(d-6.),d-6.)
	route=PackedVector3Array([hero])
	tracks=PackedVector3Array([hero])
	gap=hero.distance_to(cipri.position)
	hold=0.
	yaw=-atan2(trail(d+1.)-hero.x,1.)
	pitch=-.12
	light=0.
	last_place=1 if second_bank else 0
	distant=false
	speak("Fuss! Itt van mögöttünk!",2.9)
	view()

func tick(dt):
	if paused or finished:return
	clock+=dt
	words-=dt
	river_tick(dt,[hero,cipri.position,hunter.position] if hunter.visible and final_phase==1 else [hero,cipri.position])
	dark(dt,hero,won)
	if h.motion==0:mist.set_shader_parameter("wind",clock)
	if won:
		hunter.hide()
		stalking.light_energy=0.
		finish_time+=dt
		doorway.rotation.y=1.45*smoothstep(.15,1.31,finish_time)
		porch_light.light_energy=.52+4.6*smoothstep(.31,1.73,finish_time)
		var dest=Transform3D(Basis.IDENTITY,Vector3(0.,1.62,-154.43))
		cam.transform=ending_start.interpolate_with(dest,smoothstep(.0,1.87,finish_time))
		if finish_time>2.89:finished=true
		return
	rear=h.binds.held(KEY_C)
	yaw+=dt*1.95*(float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT)))
	var v=Vector2(float(h.binds.held(KEY_D))-float(h.binds.held(KEY_A)),float(h.binds.held(KEY_S))-float(h.binds.held(KEY_W)))
	walk_path(dt,v,h.binds.held(KEY_E),h.binds.held(KEY_SHIFT))
	hero.y=floor_at(hero.x,-hero.z)
	cipri.position.y=floor_at(cipri.position.x,-cipri.position.z)
	view()
	if not second_bank and maxi(ceili(hero.z),ceili(cipri.position.z))<=-119:
		second_bank=true
		speak("Átértünk! Most a fogadóhoz!")
	if not won:
		hunt(dt,cipri.position)
	beads_tick()

func overlay(ui):
	if paused:
		ui.draw_rect(Rect2(0,0,1280,720),Color("060d16db"))
		ui.line("Hoia-Baciu",0,332,1280,39,IVORY)
		ui.line("Esc   ·   Reiau         Enter   ·   Revin la geam",0,389,1280,20,IVORY)
		return
	if clock<4.2:
		var a=1.-smoothstep(3.,4.2,clock)
		ui.line("Hoia-Baciu",0,78,1280,35,Color(IVORY,a))
		ui.line("Du-l pe Cipri la intrarea din spate a hanului",0,108,1280,19,Color(IVORY,a))
	if words>0.:
		var w=h.velvet.serif.get_string_size(speech,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+51.
		ui.box(Rect2(640.-w*.5,553,w,38),Color("071220d3"),Color("84654b"))
		ui.line(speech,0,579,1280,18,IVORY)
	if won:
		ui.line("Înapoi la han   ·   Ați scăpat amândoi",0,650,1280,24,IVORY)
		ui.draw_rect(Rect2(0,0,1280,720),Color(0,0,0,smoothstep(1.95,2.88,finish_time)))
		return
	if light>.01:
		for margin_side in [-1,1]:
			for j in 15:
				var x=4.*j if margin_side<0 else 1276.-4.*j
				ui.draw_rect(Rect2(x,0.,4.,720.),Color(.06,.48,.96,.115*light*pow(1.-j/15.,2.)))
			var eye=Vector2(640+margin_side*14.,663.)
			ui.draw_arc(eye,9.,.25,PI-.25,12,BLUE,1.55,true)
			ui.draw_arc(eye+Vector2.DOWN*3.,9.,PI+.25,TAU-.25,12,BLUE,1.55,true)
			ui.draw_circle(eye+Vector2.DOWN,3.65,BLUE)
		if not near_door and absf(azimuth)>.81:
			var dir=1. if azimuth>0. else -1.
			var anchor=Vector2(640.+dir*54.,664.)
			ui.draw_polyline(PackedVector2Array([anchor+Vector2(-dir*7.,-6.),anchor,anchor+Vector2(-dir*7.,6.)]),BLUE,2.2,true)
	var msg=""
	if distant:msg="Întoarce-te după Cipri   ·   %d m"%ceili(gap)
	elif near_door:msg=h.binds.local("Ține %s apăsat la ușa din spate. Așteaptă-l pe Cipri.","Hold %s at the back door. Wait for Cipri.")%h.binds.text(KEY_E)
	elif not linked:msg=h.binds.local("Ține %s apăsat ca să te urmeze Cipri","Hold %s for Cipri to follow you")%h.binds.text(KEY_E)
	elif rear:msg="Cipri   ·   %d m"%ceili(gap)
	elif clock<6.:msg=h.binds.local("Urmează luminile   ·   %s pentru privit în spate","Follow the lights   ·   %s to look back")%h.binds.text(KEY_C)
	if msg!="":
		ui.line(msg,2,704,1280,19,Color("071016"))
		ui.line(msg,0,702,1280,19,IVORY)
	if clock<.76:ui.draw_rect(Rect2(0,0,1280,720),Color(0,0,0,1.-smoothstep(.0,.76,clock)))
