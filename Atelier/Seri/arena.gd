extends SceneTree
const Match=preload("res://Han/C1/lupta.gd")
var data={}
var err=0
func cue(_what,_db,_pitch):pass
func check(ok,msg):
	if not ok:
		err+=1
		printerr("FAIL ",msg)

func assist(g,kind,j):
	var f=g.a
	if f.out>0.:return
	var dx=g.b.pos.x-f.pos.x
	var dy=g.b.pos.y-f.pos.y
	var dist=absf(dx)
	var margin=absf(f.pos.x-640.)
	if kind==0:return
	if kind==1:
		if j%11==0:f.queue(2)
		return
	if f.evade>0 or f.hurt>0. or f.move_id:
		f.axis=0.
		return
	if f.floor_id<0 and (margin>385 or f.pos.y>549.):
		f.axis=signf(640.-f.pos.x)
		if f.v.y> -38. and f.pos.y>430.:
			if f.jumps>0 or f.coyote>0.:f.jump=.125
			elif f.recovery:f.queue(3)
		return
	if g.b.out>0.:
		f.axis=signf(640.-f.pos.x) if margin>60 else 0.
		return
	f.axis=signf(dx) if dist>76. else 0.
	if margin>357 and f.axis==signf(f.pos.x-640.):f.axis=0.
	if kind==2:
		if dist<116.:f.queue(1)
		return
	if (dy< -92. and f.v.y>=0. and dist<236.) or (j%161==0 and dist>290. and f.floor_id>=0):f.jump=.14
	if f.floor_id>0 and dy>120.:g.drop(f)
	if absf(dy)<108. and dist<141. and g.b.invul<.12:
		if dist<113. and g.b.move_id==2 and g.b.age<.183 and f.cooldown<=0. and j%4!=3:
			f.slip=.11
			f.axis=signf(dx)
			return
		f.axis=0.
		if dy< -57 and dist<77:f.queue(3)
		elif dy>66 and f.floor_id<0:f.queue(4)
		elif (g.b.damage<40 and dist<88. and j%4!=0) or (g.b.move_id and dist<=85.):f.queue(1)
		else:f.queue(2)

func _init():
	for kind in 4:
		var won=0
		var lost=0
		var hangs=0
		var time=0.
		var strikes=Vector2.ZERO
		var fastest=0
		for i in 50:
			var g=Match.new()
			g.begin(self,.55)
			g.manual_axis=true
			g.waiting=false
			g.rng.seed=i+1
			for j in 3300:
				if j%[4,1,6,4][kind]==0:assist(g,kind,j)
				g.tick(1./30.)
				if g.done or g.lost:break
			if g.done:
				won+=1
				if fastest==0:fastest=i+1
			elif g.lost:lost+=1
			else:hangs+=1
			strikes+=Vector2(g.a.hits,g.b.hits)
			time+=g.elapsed
		print("Style ",kind," wins ",won," lost ",lost," hang ",hangs," mean ",time/50.," hits ",strikes/50.," demo seed ",fastest)
	quit(err)
