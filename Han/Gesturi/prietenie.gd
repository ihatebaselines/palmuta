extends RefCounted

var h
var cat
var on_table=false
var leading=false
var goal=-1
var clue=""
var waiting=false
var stayed=0.
var lead_after=0.
var beckon_after=0.
var reward_rng=RandomNumberGenerator.new()
var last_hint=-1
var paused=false
var decoy=false

func setup(animal,game):
	cat=animal
	h=game
	reward_rng.randomize()

func local(ro,en):
	return en if TranslationServer.get_locale().begins_with("en") else ro

func trust():
	return clampi(h.data.friendship.get("trust",20),0,100)

func day_key():
	# Going to bed advances the day. Winning before sleep doesn't give a second gift.
	var run=h.data.losses if h.data.hard else 0
	return "%d-%d"%[run,mini(h.ORDER.size()-1,h.current_day())]

func halt():
	leading=false
	waiting=false
	goal=-1
	lead_after=0.
	clue=""
	stayed=0.
	paused=false

func reward():
	var state=h.data.friendship
	if state.get("day","")!=day_key():
		state.day=day_key()
		state.pets=0
		state.given=false
	var old=trust()
	if state.get("pets",0)<2:
		state.pets=state.get("pets",0)+1
		state.trust=mini(100,old+10)
	var line=local("Mița  ·  Încredere %d/100","Mița  ·  Trust %d/100")%trust()
	if trust()>old:line+="   +10"
	var gift=-2
	if trust()>=40 and not state.get("given",false):
		state.given=true
		if trust()>=60 and state.get("tarot",-1)<0 and reward_rng.randf()<.20:
			gift=h.data.unlocked[reward_rng.randi_range(0,h.data.unlocked.size()-1)]
			state.tarot=gift
			line+=local("   ◆   Tarot la următoarea tragere","   ◆   Tarot with your next draw")
		else:
			gift=-1
			h.data.coins+=1
			line+=local("   ◆   1 leu","   ◆   1 coin")
	h.commit()
	if gift>=-1:h.gestures.props.present(cat,gift)
	h.say(line,2.7)
	if not h.leisure.pet.in_bed and trust()>=60 and state.pets<=2 and h.t>=beckon_after:
		lead_after=2.9
		beckon_after=h.t+8.

func claim():
	var id=h.data.friendship.get("tarot",-1)
	if id<0 or h.quick_cup or h.sparring>=0 or h.test_day>=0 or h.dizzy_test:return -1
	h.data.friendship.tarot=-1
	h.commit()
	return id if id in h.data.unlocked else h.NEW.unlocked[0]

func call_to_table():
	if on_table or cat.rubbing or cat.mischief.air>=0. or h.t<beckon_after:return
	beckon_after=h.t+3.
	halt()
	cat.settle=2.2
	if trust()>=40:
		start_path(9,"")
	elif cat.state in [cat.SLEEP,cat.HIDE]:
		cat.player.play("Atenta",.18)
		cat.rotation.y=atan2(cat.position.z, -cat.position.x)

func guide():
	var choices=[]
	# Distinct routes to the bar, the stair landing and the table.
	if h.data.day==0 and not h.data.lost and h.held_item=="":
		choices.append([5,local("Mița miroase sticla fără etichetă de lângă bar.","Mița sniffs the unlabelled bottle beside the bar.")])
		choices.append([0,local("Mița privește găleata cu jar. Ce-ar încălzi în beci?","Mița watches the embers. What could they warm in the cellar?")])
	if "secret_Aur" not in h.data.keys:
		choices.append([8,local("Mița ascultă sub scară. Caută soarele de lângă lăutari.","Mița listens by the steps. Find the sun beside the musicians.")])
	choices.append([9,local("Mița atinge masa. Ridică ceașca din dreapta.","Mița paws at the table. Lift the cup on the right.")])
	if h.data.day>=h.ORDER.size() and "secret_Carte" not in h.data.keys:
		choices.append([11,local("Mița privește spre etaj. Caută ochiul din baia camerei 1.","Mița looks upstairs. Find the eye in the bathroom of room 1.")])
	var from=cat.mind.get_closest_point(cat.position)
	var best=-INF
	var pick=[]
	for entry in choices:
		var id=entry[0]
		if id==from or (id==8 and h.doors.get("Dop",false)):continue
		var distance=cat.position.distance_to(cat.mind.get_point_position(id))
		var novelty=0. if last_hint==id else 1.
		var score=.35*(1. if id!=9 else .72)+.30*trust()*.01+.20*novelty-.25*minf(1.,distance/10.)
		if score>best:
			best=score
			pick=entry
	if pick and start_path(pick[0],pick[1]):
		last_hint=pick[0]
		h.say(local("Mița te cheamă. Urmeaz-o!","Mița wants you to follow her!"),2.5)

func start_path(id,hint):
	if cat.mischief.air>=0.:return false
	var curve=cat.mind.decide(cat.position,h.player.position,false,cat.outings,id)
	if not curve:return false
	cat.mischief.going=false
	goal=id
	clue=hint
	leading=true
	waiting=false
	cat.state=cat.WANDER
	cat.hurry=false
	cat.trail=curve
	cat.travelled=0.
	cat.elapsed=0.
	cat.player.play("Pas",.14)
	return true

func arrived():
	waiting=true
	cat.player.play("Atenta",.22)
	cat.settle=3.

func update(dt,active):
	if not active:
		if leading:
			halt()
			cat.rest()
		lead_after=0.
		return false
	if lead_after>0.:
		lead_after-=dt
		if lead_after<=0. and trust()>=60:guide()
	if not leading:return false
	var gap=cat.position.distance_to(h.player.position)
	if gap<1.46 and h.player.velocity.length()>3.1:
		cat.depart(h.player.position,true)
		return true
	if waiting or (clue!="" and gap>(2.9 if paused else 3.8)):
		if not paused:
			cat.player.play("Atenta",.15)
			paused=true
		var dir=h.player.position-cat.position
		cat.rotation.y=rotate_toward(cat.rotation.y,atan2(-dir.z,dir.x),dt*6.)
		stayed+=dt
		if waiting and gap<3.05:
			if clue!="":h.say(clue,4.7)
			halt()
			cat.rest()
			cat.settle=3.
		elif stayed>14.:
			halt()
			cat.rest()
		return true
	if paused:
		paused=false
		stayed=0.
		cat.player.play("Pas",.15)
	return false

func can_jump():
	var grudge=h.seats[0]==h.leisure.pet.dislike()
	return trust()>=(60 if grudge else 80) and h.duel_no==2 and h.game_view and not h.quick_cup and (not h.secret_fight or grudge) and h.motion<2 and not on_table

# Move the rig through take-off, landing, a curious step and the jump down.
# The play area remains locked until the cat is off the table.
func interrupt():
	h.leisure.pet.cancel_play()
	on_table=true
	h.mode="transition"
	h.dialog.hide()
	h.table_fx.dismiss()
	h.labels_off()
	h.picks.hide()
	h.cards.hide()
	halt()
	var old=cat.transform
	cat.visible=true
	cat.player.active=true
	cat.player.play("Goana",.09)
	cat.rotation.y=0.
	var start=h.at_table(Vector3(-1.07,.008,-.15))
	var top=h.at_table(Vector3(-.292,.766,-.146))
	cat.position=start
	var tw=h.create_tween()
	tw.tween_method(jump.bind(start,top),0.,1.,.486)
	tw.tween_callback(surprise)
	tw.tween_interval(.96)
	tw.tween_property(cat,"rotation:y",PI,.27)
	tw.tween_callback(cat.player.play.bind("Goana",.08))
	tw.tween_method(jump.bind(top,start),0.,1.,.44)
	await tw.finished
	cat.transform=old
	cat.rest()
	cat.visible=h.cam.global_position.distance_squared_to(cat.position)<225.
	on_table=false

func jump(f,a,b):
	cat.position=a.lerp(b,f)+Vector3.UP*(.33*4.*f*(1.-f))
	cat.rotation.z=cos(f*PI)*.27

func surprise():
	cat.rotation.z=0.
	cat.player.play("Atenta",.1)
	h.gesture(h.actor,"ras" if h.seats[0] in [0,1,4,7] else "frunte")
	h.cue("ceasca",-7.,1.16)
	var lines=["Ușor, Mița, că-mi verși ceașca!","Hai, stai la mine!","Măi, unde mi-e cartea?","Ești cu el, așa-i?","Iar îmi ceri lapte?","Și tu cauți cheia?","Mița, nu acum!","Pe pod ai fi mai cuminte?"]
	var english=["Easy, you'll spill it!","Come sit with me!","Where did my card go?","You're on their side, huh?","More milk?","Looking for the key too?","Not now, Mița!","Would you behave on the bridge?"]
	decoy=true
	h.leisure.pet.steal()
	if not h.leisure.pet.last_theft:h.say(h.short_name()+" · "+local(lines[h.seats[0]],english[h.seats[0]]),1.65)
