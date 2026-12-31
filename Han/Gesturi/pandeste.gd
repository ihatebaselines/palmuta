extends RefCounted

# A separate side-table visit. The cat can interrupt neither an active roll nor a duel.
var next=34.
var going=false
var air=-1.
var home=Vector3.ZERO
var landing=Vector3.ZERO
var target
var hit=false
var visits=0

func pick(objects):
	if objects.rolling or not objects.visible:return null
	var coin=objects.coins.get("BanDreapta")
	var list=[objects.dice[0],coin]
	if visits%2:list.reverse()
	for item in list:
		if item and item.freeze and item.position.y>.76 and absf(item.position.x-2.57)<.094:
			return item
	return null

func plan(cat):
	var h=cat.h
	if h.t<next or h.motion!=0 or h.lighting.quality<2 or h.mode!="walk" or cat.social.leading or cat.social.waiting:return null
	next=h.t+8.
	target=pick(h.leisure.objects)
	if not target:return null
	var path=cat.mind.decide(cat.position,h.player.position,false,cat.outings,16)
	if not path:return null
	going=true
	return path

func arrive(cat):
	going=false
	if not target or target!=pick(cat.h.leisure.objects) or cat.h.mode!="walk":return false
	home=cat.position
	landing=Vector3(target.position.x+.241,.783,target.position.z+.04)
	cat.player.play("Atenta",.13)
	cat.state=cat.STARTLED
	cat.elapsed=0.
	air=0.
	hit=false
	return true

func cancel(cat):
	going=false
	if air>=0.:
		cat.position=home
		cat.rest()
	air=-1.
	target=null
	cat.poses.tap=0.

func update(cat,dt):
	if air<0.:return false
	var h=cat.h
	if h.mode!="walk" or h.game_view or h.motion!=0 or h.lighting.quality<2:
		cancel(cat)
		return false
	air+=dt
	var rise=smoothstep(.04,.64,air)
	var back=smoothstep(1.87,2.44,air)
	var k=rise-back
	cat.position=home.lerp(landing,k)+Vector3.UP*(.33*sin(k*PI))
	cat.rotation.y=lerp_angle(atan2(home.z-landing.z,landing.x-home.x),PI,smoothstep(.42,.85,air))
	cat.poses.paw=1
	cat.poses.tap=.46*sin(PI*smoothstep(.85,1.22,air))+sin(PI*smoothstep(1.27,1.64,air))
	if air>=1.43 and not hit:
		hit=true
		var ob=h.leisure.objects
		if pick(ob)==target and target.position.distance_to(landing)<.32:
			ob.nudge(target)
			visits+=1
	cat.rotation.y=lerp_angle(cat.rotation.y,atan2(landing.z-home.z,home.x-landing.x),smoothstep(1.67,1.95,air))
	h.TARGETS.Mita[0]=cat.position+Vector3.UP*.13
	if air>=2.44:
		next=h.t+[70.,92.,48.][h.leisure.pet.temper()]
		cancel(cat)
	return true
