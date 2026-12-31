extends RefCounted

# State uses feet as the pivot, in the coordinates of the 1280 × 720 game view.
const DECKS=[
	Vector3(210.,1070.,538.),
	Vector3(204.,464.,379.),
	Vector3(816.,1076.,379.),
	Vector3(510.,770.,246.)]
const STEP=1./120.
enum {JAB=1, PALM, LIFT, DIVE}
# Time to impact, active frames in seconds, end of recovery, damage, horizontal reach.
const MOVES=[
	[],
	[.075,.088,.29,9,96.],
	[.236,.116,.61,20,129.],
	[.104,.147,.48,13,78.],
	[.106,.198,.49,15,80.]]
class Fighter:
	var id:int
	var pos:Vector2
	var v=Vector2.ZERO
	var floor_id=0
	var ignore=-1
	var face=1.
	var axis=0.
	var coyote=0.
	var jumps=1
	var jump=0.
	var slip=0.
	var evade=0.
	var cooldown=0.
	var invul=0.
	var recovery=true
	var hurt=0.
	var damage=0
	var lives=2
	var returned=0
	var out=0.
	var move_id=0
	var queued=0
	var buffer=0.
	var age=0.
	var struck=false
	var landed=0.
	var stride=0.
	var hits=0
	var flurry=0
	var decay=0.

	func _init(side):
		id=side
		face=1. if side==0 else -1.
		pos=Vector2(640.-face*278.,DECKS[0].z)
	func queue(action):
		queued=action
		buffer=.155

var h
var a:Fighter
var b:Fighter
var done=false
var elapsed=0.
var clock=0.
var freeze=0.
var accumulator=0.
var intro=0.
var ko=0.
var lost=false
const LOSS_FEE=10

func loss_cost():
	return clampi(h.data.coins,0,LOSS_FEE) if lost else 0

var think=0.
var plan=0.
var rng=RandomNumberGenerator.new()
var cues=[]
var rush=false
var difficulty=0.
var waiting=true
var manual_axis=false
var help=0.
var last_ko=-1
var prev_move=0
var predict=0
var fall_count=0
var perfect=0.

func begin(game,advantage):
	h=game
	rng.randomize()
	difficulty=.12 if game.data.get("hard",false) else 0.
	reset_match()
	# The time gained in the lab gives Purcar a head start on the opening exchange.
	plan=.32+advantage*.54

func reset_match():
	perfect=0.
	a=Fighter.new(0)
	b=Fighter.new(1)
	think=0.
	plan=.3
	ko=0.
	lost=false
	last_ko=-1
	intro=1.5
	elapsed=0.
	freeze=0.
	rush=false
	waiting=true
	predict=0
	prev_move=0
	cues.clear()
	help=0.

func handle(e):
	if lost or done or (e is InputEventKey and e.echo):return
	var k=e.physical_keycode if e is InputEventKey else KEY_NONE
	var btn=e.button_index if e is InputEventMouseButton else 0
	if not (k or btn) or not e.pressed:return
	if k==KEY_TAB:
		help=0. if help>0. else 5.
		return
	if waiting:
		if k in [KEY_SPACE,KEY_UP,KEY_ENTER,KEY_KP_ENTER,KEY_J,KEY_K,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT] or btn in [1,2]:
			waiting=false
			intro=.45
		return
	if intro>.155 or a.out>0.:return
	if k in [KEY_SPACE,KEY_UP]:a.jump=.14
	if k==KEY_SHIFT:a.slip=.12
	if k in [KEY_S,KEY_DOWN]:drop(a)
	if k==KEY_J or btn==1:a.queue(JAB)
	if k==KEY_K or btn==2:
		if h.binds.held(KEY_W) or Input.is_physical_key_pressed(KEY_UP):a.queue(LIFT)
		elif a.floor_id<0 and (h.binds.held(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)):a.queue(DIVE)
		else:a.queue(PALM)

func drop(f):
	if f.floor_id>0 and f.hurt<=0. and not f.move_id:
		f.ignore=f.floor_id
		f.floor_id=-1
		f.pos.y+=5.
		f.v.y=210.
		f.coyote=0.

func tick(dt):
	if not manual_axis:
		a.axis=float(h.binds.held(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(h.binds.held(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	accumulator+=dt
	while accumulator>=STEP:
		accumulator-=STEP
		advance(STEP)

func advance(dt):
	clock+=dt
	perfect=maxf(0.,perfect-dt)
	help-=dt
	ko-=dt
	for c in cues:
		c.t+=dt
	while cues and cues[0].t>1.:cues.pop_front()
	if lost or done or waiting:return
	if intro>0.:
		intro-=dt
		if intro<=0.:h.cue("Dop",-7.,.94)
		return
	if freeze>0.:
		freeze-=dt
		return
	elapsed+=dt
	rush=elapsed>=70.
	think-=dt
	plan-=dt
	if think<=0. and b.out<=0.:decide()
	step_fighter(a,b,dt)
	step_fighter(b,a,dt)
	# Bodies stop short on a platform, but a dodge or an air pass can cross through.
	if a.floor_id>=0 and a.floor_id==b.floor_id and a.out<=0. and b.out<=0. and a.hurt<=0. and b.hurt<=0. and a.evade<=0. and b.evade<=0.:
		var spacing=absf(a.pos.x-b.pos.x)
		if spacing<54.:
			var push=(54.-spacing)*.5*(1. if a.pos.x<=b.pos.x else -1.)
			a.pos.x-=push
			b.pos.x+=push
	# Resolve simultaneous active frames in a single step.
	# Reward a dodge only when the incoming strike would actually have landed.
	if a.evade>.075 and a.invul>0. and touches(b,a,true):
		b.struck=true
		perfect=.64
		a.cooldown=minf(a.cooldown,.36)
		burst(a.pos+Vector2.UP*58,0,"parry",a.face)
		freeze=.043
		h.cue("Cal",-7.,1.62)
	var hit_a=touches(a,b)
	var hit_b=touches(b,a)
	if hit_a and hit_b and a.move_id==JAB and b.move_id==JAB:
		a.struck=true
		b.struck=true
		a.v.x=-a.face*323.
		b.v.x=-b.face*323.
		burst((a.pos+b.pos)*.5+Vector2.UP*55,0,"clash",1)
		h.cue("Ciob",-9.,1.4)
		freeze=.06
	elif hit_a and hit_b:
		# A strong attack beats a jab. Equal weight attacks trade.
		var ma=a.move_id
		var mb=b.move_id
		if ma!=JAB:strike(a,b,ma)
		if mb!=JAB:strike(b,a,mb)
	elif hit_a:strike(a,b,a.move_id)
	elif hit_b:strike(b,a,b.move_id)
	for f in [a,b]:
		if f.out<=0. and (f.pos.x< -24. or f.pos.x>1304. or f.pos.y>778. or (f.pos.y< -34. and f.hurt>0.)):
			ring_out(f)
	# On a double last-stock knockout replay the last life.
	if a.lives==0 and b.lives==0:
		a.lives=1
		b.lives=1
	elif a.lives==0:lost=true
	elif b.lives==0:done=true

func burst(point,owner,kind,direction):
	cues.append({"p":point,"id":owner,"kind":kind,"face":direction,"t":0.})

func ring_out(f):
	fall_count+=1
	f.lives-=1
	f.out=1.2
	f.axis=0.
	f.move_id=0
	f.jump=0.
	f.buffer=0.
	f.slip=0.
	ko=1.
	last_ko=f.id
	burst(f.pos.clamp(Vector2(24,56),Vector2(1256,684)),f.id,"ko",f.face)
	h.cue("Gheata",-6.,.76)
	h.cue("Poc",-5.,.53)
	freeze=.103

func decide():
	# Sample the last visible positions only on reaction ticks. Never poll player input.
	var skill=clampf(difficulty+.07*(2-b.lives),-.16,.19)
	think=rng.randf_range(.123,.207)-.24*skill
	b.axis=0.
	if b.hurt>0.:return
	var under=b.pos.x<230. or b.pos.x>1050.
	var recover=under and b.floor_id<0
	var dx=a.pos.x-b.pos.x
	var dy=a.pos.y-b.pos.y
	var dist=absf(dx)
	var sign_to=signf(dx)
	if recover or b.pos.y>549.:
		b.axis=signf(640.-b.pos.x)
		if b.v.y> -64. and (b.pos.y>425. or absf(b.pos.x-640.)>528.):
			if b.jumps>0 or b.coyote>0.:b.jump=.11
			elif b.recovery:b.queue(LIFT)
			elif b.cooldown<=0. and b.pos.y<510.:b.slip=.1
		think=.063
		return
	if a.out>0.:
		if absf(b.pos.x-640.)>92.:b.axis=signf(640.-b.pos.x)
		return
	if b.move_id or b.evade>0.:return
	# Retreat from a visible wind-up, especially after repeated attacks of the same kind.
	if a.move_id and a.age<MOVES[a.move_id][0] and dist<151. and absf(dy)<103. and b.cooldown<=0. and rng.randf()<.36+skill+.15*predict:
		b.axis=sign_to if absf(b.pos.x-640.)>281. else -sign_to
		b.slip=.106
		plan=.16
		return
	if dy< -108. and dist<232. and b.v.y>=0. and b.pos.y>224.:b.jump=.125
	if dy>100. and dist<172. and b.floor_id>0:drop(b)
	if dist>79.:
		b.axis=sign_to
		if dist>244. and b.floor_id>=0 and rng.randf()<.13:b.jump=.12
	elif dist<35. and not under:
		b.axis=-sign_to
	if b.pos.x<264. and b.axis<0 or b.pos.x>1016. and b.axis>0:b.axis=0.
	if predict>=2 and prev_move==PALM and a.move_id==PALM and a.age<.33 and dist<196. and b.floor_id>=0 and rng.randf()<.59:
		b.jump=.125
		plan=.21
		return
	if plan>0. or a.invul>.15 or dist>132. or absf(dy)>122.:return
	if rng.randf()<.13-skill*.43:
		plan=.16
		return
	b.face=sign_to if sign_to else b.face
	b.axis=0.
	var move=JAB
	if dy< -65. and dist<72.:move=LIFT
	elif dy>67. and b.floor_id<0:move=DIVE
	elif dist>92. or rng.randf()<(.47 if a.damage>43 else .27):move=PALM
	b.queue(move)
	plan=MOVES[move][2]+rng.randf_range(.07,.31)-skill*.45

func step_fighter(f,rival,dt):
	if f.out>0.:
		f.out-=dt
		if f.out<=0.:
			var fresh=Fighter.new(f.id)
			fresh.lives=f.lives
			fresh.hits=f.hits
			fresh.returned=f.returned+1
			fresh.pos=Vector2(640.,148.)
			fresh.floor_id=-1
			fresh.invul=1.45
			if f==a:a=fresh
			else:b=fresh
		return
	f.invul-=dt
	f.hurt-=dt
	f.cooldown-=dt
	f.evade-=dt
	f.coyote-=dt
	f.decay-=dt
	f.landed-=dt
	if f.decay<=0.:f.flurry=0
	if f.move_id:
		var m=MOVES[f.move_id]
		if f.age<m[0] and f.age+dt>=m[0]:
			h.cue("Hus",-11.,1.53 if f.move_id==JAB else .83)
			if f.move_id==LIFT:
				f.v.y=-748.
				f.floor_id=-1
				f.recovery=false
				f.coyote=0.
			elif f.move_id==DIVE:
				f.v.y=889.
			elif f.move_id==PALM:
				f.v.x=332.*f.face
		f.age+=dt
		if f.age>=m[2]:f.move_id=0
	var mobile=f.hurt<=0. and f.evade<=0. and not f.move_id
	if mobile:
		if f.axis!=0.:f.face=signf(f.axis)
		elif rival.out<=0. and absf(rival.pos.x-f.pos.x)>4.:f.face=signf(rival.pos.x-f.pos.x)
		if f.jump>0. and (f.floor_id>=0 or f.coyote>0. or f.jumps>0):
			var air=f.floor_id<0 and f.coyote<=0.
			if air:f.jumps-=1
			f.jump=0.
			f.coyote=0.
			f.v.y=-766. if not air else -713.
			f.floor_id=-1
			burst(f.pos,f.id,"air" if air else "snow",f.face)
			h.cue("Hus",-14.,1.79 if air else 1.42)
		if f.slip>0. and f.cooldown<=0.:
			f.slip=0.
			f.evade=.16
			f.invul=.147
			f.cooldown=.88
			f.v=Vector2(f.face*787.,-32. if f.floor_id<0 else 0.)
			h.cue("Aripi",-11.,1.55)
		elif f.buffer>0.:
			f.buffer=0.
			f.move_id=f.queued
			if f.move_id==LIFT and not f.recovery:f.move_id=JAB
			f.age=0.
			f.struck=false
			f.invul=0.
			if f==a:
				predict=mini(3,predict+1) if prev_move==f.move_id else 0
				prev_move=f.move_id
	f.jump-=dt
	f.buffer-=dt
	f.slip-=dt
	if f.evade<=0.:
		var accel=3120. if f.floor_id>=0 else 2030.
		var run=f.axis*374.
		if f.hurt>0.:
			accel=219.
			run=0.
		elif f.move_id:
			accel=1250.
			run*=.28
		f.v.x=move_toward(f.v.x,run,accel*dt)
		f.v.y=minf(f.v.y+1790.*dt,982.)
	f.stride+=absf(f.v.x)*dt
	var old=f.pos
	f.pos+=f.v*dt
	if f.pos.y<102. and f.v.y<0. and f.hurt<=0.:f.v.y=0.
	var prev=f.floor_id
	f.floor_id=-1
	if f.v.y>=0.:
		for i in DECKS.size():
			var deck=DECKS[i]
			if i==f.ignore:continue
			if f.pos.x<deck.x or f.pos.x>deck.y:continue
			if old.y<=deck.z+.001 and f.pos.y>=deck.z:
				f.pos.y=deck.z
				f.v.y=0.
				f.floor_id=i
				f.jumps=1
				f.recovery=true
				if prev<0:
					f.landed=.089
					burst(f.pos,f.id,"snow",f.face)
				break
	if f.ignore>=0 and (f.pos.y>DECKS[f.ignore].z+16. or f.v.y<0.):f.ignore=-1
	if prev>=0 and f.floor_id<0:f.coyote=.09

func touches(f,target,dodging=false):
	if f.out>0. or not f.move_id or f.struck or (target.invul>0. and not dodging) or target.out>0.:return false
	var move=MOVES[f.move_id]
	if f.age<move[0] or f.age>=move[0]+move[1]:return false
	var delta=target.pos-f.pos
	if delta.x*f.face< -24. or delta.x*f.face>move[4]:return false
	if f.move_id==LIFT:return delta.y>=-155. and delta.y<=30.
	if f.move_id==DIVE:return delta.y>=-27. and delta.y<=132.
	return absf(delta.y)<(77. if f.move_id==PALM else 64.)

func strike(f,victim,which):
	f.struck=true
	f.hits+=1
	f.flurry+=1
	f.decay=1.19
	var power=MOVES[which][3]
	victim.damage+=power
	var severity=float(victim.damage)+(49. if rush else 0.)
	var speed=315.+4.94*severity
	var lift=259.+2.67*severity
	var stun=.155+.00196*severity
	if which==PALM:
		speed*=1.24
		lift*=1.1
		stun+=.074
	elif which==JAB:
		speed*=.81
		lift*=.86
	elif which==LIFT:
		speed*=.57
		lift=660.+4.27*severity
	elif which==DIVE:
		lift=-718. if victim.floor_id<0 else 646.
	victim.v=Vector2(speed*f.face,-lift)
	victim.floor_id=-1
	victim.hurt=minf(.59,stun)
	victim.coyote=0.
	victim.move_id=0
	victim.buffer=0.
	victim.jump=0.
	victim.evade=0.
	victim.slip=0.
	freeze=.048 if which==JAB else .09
	burst(victim.pos-Vector2(0,55),f.id,"jab" if which==JAB else "heavy",f.face)
	h.cue("palma" if which==PALM else "Poc",-6.,1.24 if which==JAB else .84)
