extends RefCounted

var h
var cat
var social
var rng=RandomNumberGenerator.new()
var calm_at=0.
var affection_to=0.
var talk_at=0.
var next_line=0
var lap
var lap_time=-1.
var lap_start
var lap_home
var in_bed=false
var playing=false
var toy
var chasing=0.
var taps=0
var play_until=0.
var last_theft=false
var loot
var bed_room=0

func setup(game,kit):
	h=game
	cat=h.breeze.cat
	social=cat.social
	rng.randomize()
	# A knee silhouette is visible when looking down from a seat.
	lap=kit.group(h,Vector3.ZERO)
	lap.hide()
	var cloth=kit.paint("45405a","clay_plaster")
	for sign_x in [-1,1]:
		kit.sphere(lap,Vector3(.1*sign_x,-.063,-.118),Vector3(.218,.196,.656),cloth)
	loot=Sprite3D.new()
	h.add_child(loot)
	loot.texture=preload("res://Joc/verso.png")
	loot.pixel_size=.115/loot.texture.get_width()
	loot.hide()
	profile()

func profile():
	var book=h.data.friendship
	if not book.has("nemesis"):book.nemesis=rng.randi_range(0,h.CAST_NAMES.size()-1)
	if not book.has("temper"):book.temper=rng.randi_range(0,2)

func dislike():
	return h.data.friendship.get("nemesis",0)

func temper():
	return h.data.friendship.get("temper",0)

func mood():
	if h.t<calm_at:return social.local("speriată","startled")
	if playing:return social.local("la vânătoare","hunting")
	if lap_time>=0. or h.t<affection_to:return social.local("alintată","cuddly")
	if in_bed or cat.state==cat.SLEEP:return social.local("somnoroasă","sleepy")
	return social.local(["curioasă","lipicioasă","pusă pe șotii"][temper()],["curious","affectionate","mischievous"][temper()])

func relax():
	if calm_at>h.t:calm_at=h.t
	affection_to=h.t+32.
	talk_at=h.t+3.1

func spook():
	calm_at=h.t+[6.,4.,8.][temper()]
	affection_to=0.
	playing=false

func chatter():
	if h.alcohol_level()<.8 or h.t<talk_at or h.message_time>0. or not cat.visible:return
	if h.mode!="asezat" and (cat.position.distance_to(h.player.position)>3.2 or not h.cam.is_position_in_frustum(cat.position)):return
	var enemy=h.CAST_NAMES[dislike()]
	var ro=["Ai două fețe. Pe care s-o ling?","Stinge lumânarea de la masa de joc. Sus, după opt, vine nouă.","Dacă întreabă "+enemy+", eu n-am văzut cartea.","Nu ți se pare. Eu vorbesc. Tu torci."]
	var en=["You have two faces. Which one should I lick?","Blow out the candle at the game table. Upstairs, nine follows eight.","If "+enemy+" asks, I never saw that card.","Yes, I’m talking. You’re the one purring."]
	var index=next_line%ro.size()
	h.say("Mița   ·   "+social.local(ro[index],en[index]),3.65)
	h.leisure.pet_voice(.88+.06*index)
	talk_at=h.t+10.
	next_line+=1

func seat(point,angle):
	cancel_play()
	social.halt()
	lap.transform=Transform3D(Basis(Vector3.UP,angle),Vector3(point.x,.582,point.z))
	lap.show()
	lap_time=0.
	lap_home=cat.transform

func stand():
	if lap_time<0.:return
	lap.hide()
	if cat.purr.playing:cat.purr.stop()
	if lap_time>0.:
		cat.transform=lap_home
		cat.rest()
		cat.settle=1.5
	lap_time=-1.

func settle(dt):
	if social.trust()<40 or h.t<calm_at:return
	lap_time+=dt
	var delay=[1.43,.8,1.15][temper()]
	if lap_time<delay:return
	var f=clampf((lap_time-delay)/.58,0.,1.)
	if lap_time-dt<delay:
		cat.visible=true
		cat.player.active=true
		cat.player.play("Goana",.07)
		cat.rotation=Vector3(0,h.details.current_seat,0)
		lap_start=lap.to_global(Vector3(-.72,-.56,-.14))
		h.say(social.local("Mița  ·  Uită-te în poală","Mița  ·  Look down at your lap"),2.)
	var dest=lap.to_global(Vector3(.0,.032,-.164))
	cat.position=lap_start.lerp(dest,f)+Vector3.UP*sin(f*PI)*.322
	if f>=1. and lap_time-dt<delay+.58:
		cat.player.play("Somn",.16)
		if not h.mute and not h.skip_sound:cat.purr.play()

func sleep_on(n):
	if social.trust()<40:return
	cancel_play()
	social.halt()
	in_bed=true
	bed_room=n
	cat.position=h.TARGETS["Pat"+str(n)][0]+Vector3(0,.086,.14)
	cat.rotation=Vector3(0,PI if n%2==1 else 0.,0)
	cat.rest()
	cat.player.active=true
	cat.visible=true

func home():
	in_bed=false
	bed_room=0
	cat.position=cat.HEARTH
	cat.rotation=Vector3(0,-.47,0)
	cat.rest()
	cat.settle=1.

func reset():
	cat.mischief.cancel(cat)
	cat.mischief.next=h.t+34.
	last_theft=false
	cancel_play()
	stand()
	social.halt()
	home()
	loot.hide()
	calm_at=0.
	affection_to=0.
	talk_at=0.
	next_line=0
	play_until=0.

func chase(obj):
	if cat.mischief.going or cat.mischief.air>=0.:return false
	if playing or h.t<maxf(calm_at,play_until) or social.leading or cat.rubbing or h.mode!="walk" or in_bed or social.on_table:return false
	if cat.state in [cat.RUN,cat.STARTLED] or not is_instance_valid(obj):return false
	var p=obj.position
	if p.y>.16 or p.y<-.01:return false
	var id=cat.mind.get_closest_point(p)
	var start=cat.mind.get_point_position(id)
	if p.distance_to(start)>1.77:return false
	# Keep the approach in a clear aisle. Props under furniture are ignored.
	var from=cat.position if id==cat.mind.get_closest_point(cat.position) else start
	var dir=from.direction_to(p)
	var end=p-dir*.222
	end.y=.006
	for distance in [-.125,.125]:
		var shift=Vector3(-dir.z,.12,dir.x)*absf(distance)
		shift.x*=signf(distance)
		shift.z*=signf(distance)
		var ray=PhysicsRayQueryParameters3D.create(from+shift,end+shift,1)
		if not h.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():return false
	var path=cat.mind.decide(cat.position,h.player.position,false,0,id)
	if path==null:
		path=Curve3D.new()
		path.add_point(cat.position)
	path.add_point(end)
	toy=obj
	chasing=0.
	taps=0
	playing=true
	cat.trail=path
	cat.state=cat.RUN
	cat.player.play("Goana",.1)
	return true

func cancel_play():
	if not playing:return
	playing=false
	toy=null
	play_until=h.t+2.6
	cat.rest()
	cat.settle=1.35

func play(dt):
	if not is_instance_valid(toy) or toy.is_queued_for_deletion() or toy.position.y>.22 or h.mode!="walk":
		cancel_play()
		return
	var length=cat.trail.get_baked_length()
	chasing+=dt*(2.5+.23*temper())
	if chasing<length:
		cat.position=cat.trail.sample_baked(chasing)
		var aim=cat.trail.sample_baked(chasing+.103)-cat.position
		cat.rotation.y=rotate_toward(cat.rotation.y,atan2(-aim.z,aim.x),dt*10.)
	else:
		var diff=toy.position-cat.position
		cat.rotation.y=rotate_toward(cat.rotation.y,atan2(-diff.z,diff.x),dt*14.)
		var time=(chasing-length)/(2.5+.23*temper())
		if time>.96 or diff.length()>.57:
			cancel_play()
			return
		if time>=.14+taps*.37 and taps<([2,1,3][temper()]):
			cat.player.play("Pas",.06)
			cat.position+=diff.normalized()*.054
			cat.position.y=.006
			toy.freeze=false
			toy.sleeping=false
			var sideways=Vector3(-diff.z,.0,diff.x).normalized()*(-1. if taps%2 else 1.)
			toy.linear_velocity=sideways*.69+Vector3.UP*.99+diff.normalized()*.27
			toy.angular_velocity=Vector3(5.,7.,3.)
			h.cue("carte",-12.,1.26)
			taps+=1
	h.TARGETS.Mita[0]=cat.position+Vector3.UP*.13

func tick(dt):
	if cat.rubbing or social.on_table:return false
	if h.mode=="walk" and h.player.position.y<1.6 and in_bed:home()
	if lap_time>=0.:
		if h.mode=="asezat":
			settle(dt)
			chatter()
			return true
		stand()
	if in_bed:
		if h.player.position.distance_to(cat.position)>4.4 or h.mode=="menu":home()
		else:
			if h.mode=="walk":chatter()
			return true
	if playing:
		play(dt)
		return true
	if h.mode=="walk":chatter()
	return false

func steal():
	last_theft=false
	if h.war.split or h.war.remaining>0 or h.war.piles[1].size()<2:return
	# Keep all 52 cards, without ever inspecting the stolen card's rank.
	h.war.piles[0].append(h.war.piles[1].pop_front())
	last_theft=true
	var grudge=h.seats[0]==dislike()
	var ro="Mița îi fură o carte și ți-o aduce!"
	var en="Mița steals a card for you!"
	if grudge:
		ro="Mița nu-l suportă pe "+h.short_name()+". Ți-a adus o carte!"
		en="Mița can’t stand "+h.short_name()+". She brought you a card!"
	h.say(social.local(ro,en),2.25)
	h.cue("carte",-5.,1.24)
	loot.show()
	loot.position=h.at_table(Vector3(.29,.807,-.42))
	loot.rotation=Vector3(-1.28,.17,0.)
	var tw=h.create_tween()
	tw.tween_property(loot,"position",cat.position+Vector3(.133,.111,.064),.31)
	tw.tween_interval(.24)
	tw.tween_property(loot,"position",h.at_table(Vector3(-.292,.918,.59)),.36)
	tw.tween_callback(loot.hide)
