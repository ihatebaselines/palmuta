extends RefCounted
# Runner simulated in 120 Hz steps to keep jump windows identical at any FPS.
const FACE=preload("res://Distributie/Matei-Fuga.tres")
const PURCAR=preload("res://Distributie/Purcar-Chip.png")
const FINISH=6560.
const BASE=551.
const LEFT=360.
const INK=Color("091327")
const NEON=Color("7ce2ce")
const FIRE=Color("ff5936")
const PAPER=Color("faedb9")
var h
var done=false
var distance=0.
var lead=1.
var height=0.
var speed_y=0.
var buffered=0.
var invulnerable=0.
var clock=0.
var accumulator=0.
var wait=0.
var hazards=[]
var retries=0
var marker=0.
var running=true
var trail=[]
var trail_tick=0.
var touched=0
var jumps=0

func begin(game,advantage):
	h=game
	lead=.72+.28*advantage
	hazards.clear()
	var p=740.
	var j=0
	while p<FINISH-288.:
		var shape=[0,1,0,2,1,3,2,0][j%8]
		hazards.append(Vector3(p,[44.,86.,64.,105.][shape],shape))
		p+=[443.,397.,335.,468.,405.,482.,373.,424.][j%8]
		j+=1

func press():
	if not done and running:buffered=.115

func tick(dt):
	accumulator+=dt
	while accumulator>=1./120.:
		accumulator-=1./120.
		advance(1./120.)
		
func advance(dt):
	clock+=dt
	if done:return
	if not running:
		wait-=dt
		if wait<=0.:
			running=true
			distance=marker
			lead=1.
			height=0.
			speed_y=0.
			trail.clear()
			buffered=0.
			invulnerable=0.
		return
	if buffered>0. and height<=.001:
		speed_y=713.
		buffered=0.
		jumps+=1
		h.cue("Hus",-12.,1.62)
	buffered-=dt
	invulnerable-=dt
	speed_y-=2060.*dt
	height=maxf(0.,height+dt*speed_y)
	distance+=(339.+96.*distance/FINISH)*dt
	trail_tick-=dt
	if trail_tick<=0.:
		trail_tick=.034
		trail.append(Vector2(distance,height))
		if trail.size()>10:trail.pop_front()
	if distance>3200.:marker=3040.
	lead-=dt*.009
	for block in hazards:
		var rel=distance-block.x
		if rel< -15. or rel>block.y+14. or invulnerable>0.:continue
		var clearance=43. if block.z==0 else (36. if block.z==1 else (61. if block.z==2 else 4.))
		if height<clearance:
			h.cue("Poc",-6.,.76)
			lead-=.384
			touched+=1
			invulnerable=.57
			speed_y=401.
			height=maxf(21.,height)
			if lead<=0.:
				running=false
				retries+=1
				wait=1.28
				return
	if distance>=FINISH:done=true

func poly(ui,points,c):
	ui.draw_colored_polygon(PackedVector2Array(points),c)

func render_gate(ui,x,f,shape):
	var y=BASE
	if shape==3:
		ui.draw_rect(Rect2(x,y,f,100),INK)
		for j in 2:
			ui.draw_line(Vector2(x+f*j,y),Vector2(x+f*j,y+77),FIRE,4.)
		for j in 4:
			var start=Vector2(x+16+23*j,y+18)
			poly(ui,[start,start+Vector2(12,0),start+Vector2(6,7)],FIRE)
	elif shape==2:
		var center=Vector2(x+f*.5,y-30)
		for j in 10:
			var a=j*PI*.2+clock*2.35
			poly(ui,[center+Vector2.from_angle(a)*35.,center+Vector2.from_angle(a-.22)*20.,center+Vector2.from_angle(a+.37)*21.],FIRE)
		ui.draw_circle(center,22.,FIRE)
		ui.draw_circle(center,16.,INK)
		ui.draw_circle(center,6.,PAPER)
	else:
		var n=2 if shape==1 else 1
		for j in n:
			var pt=Vector2(x+j*f/n,y)
			var tip=pt+Vector2(f/(2.*n),-49.+6.*shape)
			poly(ui,[pt,tip,pt+Vector2(f/n,0)],FIRE)
			poly(ui,[pt+Vector2(7,-3),tip+Vector2(0,14),pt+Vector2(f/n-7,-3)],Color("781d28"))
			ui.draw_line(tip,pt,PAPER,2.)

func courier(ui,p):
	var run=sin(distance*.042)
	if height>0.:run=.74
	var hip=p+Vector2(-1,-33-absf(run)*4.)
	var leather=Color("633121")
	var belt=Color("331d1e")
	for k in [-1,1]:
		var foot=p+Vector2(run*k*21,-5.-maxf(0.,k*run*15.))
		var knee=hip+Vector2(7+k*run*10,12)
		ui.draw_polyline([hip,knee,foot],belt,12.,true)
		ui.draw_polyline([hip,knee,foot],leather,7.,true)
		ui.draw_line(foot,foot+Vector2(12,-1),Color("ad6740"),9.)
		ui.draw_line(foot+Vector2(-4,4),foot+Vector2(17,4),INK,3.)
	var top=hip+Vector2(5,-35)
	poly(ui,[hip+Vector2(-26,8),top+Vector2(-18,1),top+Vector2(16,0),hip+Vector2(19,8)],Color("15534a"))
	poly(ui,[hip+Vector2(-12,10),top+Vector2(-11,1),top+Vector2(11,1),hip+Vector2(11,10)],leather)
	for side in [-1,1]:
		var elbow=hip+Vector2(side*22,-18)
		var hand=hip+Vector2(side*33,(-11-run*11) if side<0 else -26.)
		ui.draw_polyline([top+Vector2(side*13,1),elbow,hand],PAPER,10.,true)
		ui.draw_line(hand.lerp(elbow,.31),hand.lerp(elbow,.5),FIRE,11.,true)
		ui.draw_circle(hand,5.3,Color("d69462"))
		ui.draw_line(top+Vector2(side*12,0),hip+Vector2(side*8,-7),Color("c58547"),3.)
		if side==1:
			ui.draw_rect(Rect2(hand.x-5,hand.y-12,14,12),PAPER)
			ui.draw_rect(Rect2(hand.x-5,hand.y-8,14,3),FIRE)
			ui.draw_arc(hand+Vector2(10,-6),4.,-PI/2,PI/2,9,PAPER,2.)
			ui.draw_line(hand+Vector2(-4,-13),hand+Vector2(8,-13),NEON,3.)
	ui.draw_line(hip+Vector2(-13,-6),hip+Vector2(12,-6),belt,5.)
	ui.draw_rect(Rect2(hip.x-1,hip.y-9,7,6),Color("e7ad55"),false,1.6)
	var region=Rect2(157,7,222,242)
	if done:region=Rect2(139,511,250,242)
	elif fmod(clock,3.8)<.115:region=Rect2(637,8,222,242)
	var outline=PackedVector2Array([Vector2(0,0),Vector2(1,0),Vector2(1,.65),Vector2(.73,.89),Vector2(.54,1.),Vector2(.39,.98),Vector2(.172,.821),Vector2(0,.64)])
	var points=PackedVector2Array()
	var coords=PackedVector2Array()
	for f in outline:
		points.append(top+Vector2(-26,-52)+f*Vector2(54,58))
		coords.append((region.position+region.size*f)/PURCAR.get_size())
	ui.draw_polygon(points,PackedColorArray([Color.WHITE]),coords,PURCAR)
	
func paint(ui):
	ui.draw_rect(Rect2(0,0,1280,720),INK)
	ui.draw_rect(Rect2(39,34,1202,652),Color("11283a"))
	for i in 13:
		var c=Vector2(961,268)
		ui.draw_circle(c,169.-6.*i,Color(1.,.51,.19,.021+i*.002))
	ui.draw_circle(Vector2(961,268),90.,Color("f8b25e"))
	for i in 7:ui.draw_line(Vector2(851,272+12*i),Vector2(1060,272+12*i),Color("1d3040"),1.+i)
	for i in 72:
		var p=Vector2(fposmod(i*361.-distance*.063,1280.),122.+(i*117%233))
		ui.draw_circle(p,1.+i%2,Color(.7,.93,.97,.45))
	for j in 2:
		for i in 18:
			var x=fposmod(i*89.-distance*(.14+.24*j),1602.)-134.
			var y=267.+(i*337%149)+76*j
			ui.draw_rect(Rect2(x,y,94,320),[Color("214459"),Color("142937")][j])
			if i%2:ui.draw_line(Vector2(x+47,y),Vector2(x+47,y-41),Color("305467"),3.)
			for k in 6:
				if (k+i)%3:ui.draw_rect(Rect2(x+15+19*(k%3),y+17+27*(floori(k/3.)),8,12),Color("467480" if i%4 else "f4b956"))
	for i in 10:
		var x=fposmod(i*162.-distance*.64,1620.)-171.
		ui.draw_line(Vector2(x,137),Vector2(x,550),INK,9.)
		ui.draw_rect(Rect2(x+26,421,117,78),INK)
		ui.draw_rect(Rect2(x+31,426,107,68),Color("1b454f"))
		for j in 4:ui.draw_line(Vector2(x+41,439+9*j),Vector2(x+73+12*((i+j)%5),439+9*j),Color("3a797d"),2.)
		ui.draw_line(Vector2(x+85,496),Vector2(x+85,536),INK,17.)
		ui.draw_rect(Rect2(x,527,164,9),INK)
	ui.draw_rect(Rect2(0,BASE,1280,170),Color("091a2b"))
	ui.draw_line(Vector2(0,BASE),Vector2(1280,BASE),NEON,5.)
	for i in 23:
		var x=fposmod(i*64.-distance,1472.)-104.
		ui.draw_line(Vector2(x,BASE+9),Vector2(x-43,BASE+55),Color("164256"),2.)
	for obstacle in hazards:
		var x=LEFT+obstacle.x-distance
		if x>=-115 and x<1280:render_gate(ui,x,obstacle.y,int(obstacle.z))
	var exit_x=LEFT+FINISH-distance
	if exit_x<1280:
		ui.draw_rect(Rect2(exit_x,BASE-147,90,145),NEON)
		ui.draw_rect(Rect2(exit_x+7,BASE-140,76,138),Color("32756a"))
		ui.line("HAN",exit_x,BASE-74,90,19)
	if h.motion==0:
		for i in trail.size():
			var a=trail[i]
			ui.draw_circle(Vector2(LEFT-(distance-a.x),BASE-a.y-23),i*.84+1,Color(.36,1.,.87,.02+.029*i))
	var danger=LEFT-60-maxf(0.,lead)*205
	var image=FACE.get_frame_texture("fuga",int(clock*12.)%6)
	ui.draw_texture_rect(image,Rect2(danger-117,BASE-213,250,231),false,Color(1.,.52,.46))
	courier(ui,Vector2(LEFT,BASE-height))
	if invulnerable>.37 and h.motion!=2:ui.draw_rect(Rect2(0,0,1280,720),Color(.76,.042,.016,.16))
	ui.draw_rect(Rect2(0,0,1280,115),INK)
	ui.line("PURCAR   /   ULTIMUL SEMNAL",41,68,366,20,NEON)
	ui.draw_rect(Rect2(438,54,625,7),Color("28525f"))
	ui.draw_rect(Rect2(438,54,625*minf(1.,distance/FINISH),7),NEON)
	ui.line("%02d %%"%int(minf(100.,100.*distance/FINISH)),1090,66,119,24,PAPER)
	var sub="Matei  /  %d m"%maxi(0,ceili(lead*8.))
	if not running:sub="Te-a prins. Reiei de la ultimul semnal."
	if done:sub="Legătură restabilită   ·   Hanul lui Purcar"
	ui.line(sub,0,660,1280,24,PAPER)
	ui.draw_rect(Rect2(11,11,1258,698),Color("336474"),false,2.)
